"""FW のビルドと成果物の収集。

出力先: site/_build/firmware/<fw id>/<variant slug>/
  <fw id>[-<variant>].uf2 / .elf / .bin / .hex
  meta.json   ビルド結果（成否・ファイル・SHA256・コミット）
  build.log   ビルドログ
"""
from __future__ import annotations

import datetime as dt
import hashlib
import json
import os
import shutil
import subprocess
import tempfile
from pathlib import Path

from .collect import Catalog, Firmware, Variant
from .paths import BUILD_DIR, REPO_ROOT, SITE_DIR

VERSION_HOOK = SITE_DIR / "cmake" / "fw_version.cmake"
OUTPUT_EXTS = (".uf2", ".elf", ".bin", ".hex")


def fw_build_dir(fw: Firmware, variant: Variant) -> Path:
    return BUILD_DIR / "firmware" / fw.id / variant.slug


def matrix(catalog: Catalog) -> list[dict]:
    """GitHub Actions のビルドマトリクス。"""
    rows = []
    for fw in catalog.firmware:
        for v in fw.variants:
            rows.append({
                "fw": fw.id,
                "variant": v.slug,
                "system": fw.system,
                "key": f"{fw.id}--{v.slug}",
            })
    return rows


def git_commit() -> str:
    sha = os.environ.get("GITHUB_SHA")
    if sha:
        return sha
    p = subprocess.run(["git", "rev-parse", "HEAD"], cwd=REPO_ROOT, capture_output=True, text=True)
    return p.stdout.strip()


def _sha256(path: Path) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def _run(cmd: list[str], cwd: Path, log: list[str], env: dict | None = None) -> bool:
    log.append("$ " + " ".join(cmd))
    p = subprocess.run(cmd, cwd=cwd, capture_output=True, text=True, env=env)
    log.append((p.stdout + p.stderr).rstrip())
    return p.returncode == 0


def default_version() -> str:
    """リリース以外のビルドに埋め込む版数（開発版）。"""
    return f"dev-{git_commit()[:7]}"


def _build_pico(fw: Firmware, v: Variant, work: Path, log: list[str], version: str) -> list[Path]:
    if not os.environ.get("PICO_SDK_PATH"):
        log.append("PICO_SDK_PATH が設定されていません")
        return []
    gen = ["-G", "Ninja"] if shutil.which("ninja") else []
    ok = _run(["cmake", "-S", str(fw.abs_dir), "-B", str(work), *gen,
               "-DCMAKE_BUILD_TYPE=Release",
               f"-DCMAKE_PROJECT_INCLUDE={VERSION_HOOK}", f"-DKK_FW_VERSION={version}",
               *v.cmake_args], REPO_ROOT, log)
    ok = ok and _run(["cmake", "--build", str(work), "--parallel"], REPO_ROOT, log)
    if not ok:
        return []
    return [p for p in sorted(work.iterdir()) if p.suffix in OUTPUT_EXTS]


def _build_pio(fw: Firmware, v: Variant, work: Path, log: list[str], version: str) -> list[Path]:
    pio = shutil.which("pio") or shutil.which("platformio")
    if not pio:
        log.append("PlatformIO (pio) が見つかりません")
        return []
    env = dict(os.environ, PLATFORMIO_BUILD_DIR=str(work),
               PLATFORMIO_BUILD_FLAGS=f'-DFW_VERSION_STRING=\\"{version}\\"')
    cmd = [pio, "run", "-d", str(fw.abs_dir)]
    if v.pio_env:
        cmd += ["-e", v.pio_env]
    if not _run(cmd, REPO_ROOT, log, env=env):
        return []
    files = []
    for envdir in sorted(p for p in work.iterdir() if p.is_dir()):
        if v.pio_env and envdir.name != v.pio_env:
            continue
        files += [p for p in sorted(envdir.iterdir()) if p.name.startswith("firmware") and p.suffix in OUTPUT_EXTS]
    return files


def build(catalog: Catalog, fw_id: str, variant_slug: str, version: str | None = None) -> bool:
    fw = catalog.fw(fw_id)
    if not fw:
        raise SystemExit(f"FW '{fw_id}' が見つかりません")
    v = next((x for x in fw.variants if x.slug == variant_slug), None)
    if not v:
        raise SystemExit(f"FW '{fw_id}' にバリアント '{variant_slug}' はありません")

    version = version or default_version()
    out = fw_build_dir(fw, v)
    if out.exists():
        shutil.rmtree(out)
    out.mkdir(parents=True)
    log: list[str] = []
    started = dt.datetime.now(dt.timezone.utc)

    with tempfile.TemporaryDirectory(prefix=f"fw-{fw.id}-") as tmp:
        work = Path(tmp)
        if fw.system == "pico-sdk":
            produced = _build_pico(fw, v, work, log, version)
        elif fw.system == "platformio":
            produced = _build_pio(fw, v, work, log, version)
        else:
            log.append(f"未対応のビルド方式: {fw.system}")
            produced = []

        base = fw.id if v.slug == "default" else f"{fw.id}-{v.slug}"
        files = []
        for p in produced:
            dest = out / f"{base}{p.suffix}"
            shutil.copy2(p, dest)
            files.append({"name": dest.name, "size": dest.stat().st_size, "sha256": _sha256(dest)})

    ok = bool(files)
    meta = {
        "fw": fw.id,
        "variant": v.slug,
        "variant_name": v.name,
        "variant_description": v.description,
        "version": version,
        "ok": ok,
        "files": files,
        "commit": git_commit(),
        "built_at": started.isoformat(timespec="seconds"),
        "system": fw.system,
        "cmake_args": v.cmake_args,
    }
    (out / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2), encoding="utf-8")
    (out / "build.log").write_text("\n".join(log), encoding="utf-8")
    print(f"[firmware] {'OK' if ok else 'NG'} {fw.id} ({v.name}) {version}" + ("" if ok else "  ログ: " + str(out / "build.log")))
    if not ok:
        print("\n".join(log)[-4000:])
    return ok
