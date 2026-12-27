#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.10"
# dependencies = ["easyeda2kicad>=1.0.1"]
# ///
"""LCSC番号から KiCad のシンボル・フットプリント・3Dモデルを生成する。

JLCPCB Parts Library / LCSC の部品データ (EasyEDA 公式ライブラリ) を
easyeda2kicad で変換し、共有ライブラリ (既定: download_lib/JLCPCB) に追記する。

使い方:
    uv run Tools/lcsc2kicad/lcsc2kicad.py C2040 C25804
    uv run Tools/lcsc2kicad/lcsc2kicad.py -f parts.txt --project RP_Board/RP23_VNH7070AY
"""

from __future__ import annotations

import argparse
import os
import re
import subprocess
import sys
from pathlib import Path
from typing import Callable

REPO_ROOT = Path(__file__).resolve().parents[2]
DEFAULT_OUT = REPO_ROOT / "download_lib" / "JLCPCB"
LCSC_RE = re.compile(r"\bC\d{1,9}\b", re.IGNORECASE)
MODEL_RE = re.compile(r'\(model\s+"([^"]+)"')


def parse_ids(text: str) -> list[str]:
    """テキスト (番号の羅列・URL・BOM など) から LCSC番号を重複なしで取り出す。"""
    ids: list[str] = []
    for m in LCSC_RE.findall(text):
        m = m.upper()
        if m not in ids:
            ids.append(m)
    return ids


def collect_ids(args: argparse.Namespace) -> list[str]:
    raw: list[str] = list(args.ids)
    for f in args.file or []:
        raw.append(Path(f).read_text(encoding="utf-8", errors="ignore"))
    return parse_ids("\n".join(raw))


def run_easyeda2kicad(lcsc: str, lib_base: Path, overwrite: bool, no_3d: bool) -> tuple[bool, dict]:
    cmd = [sys.executable, "-m", "easyeda2kicad", "--lcsc_id", lcsc, "--output", str(lib_base)]
    cmd += ["--symbol", "--footprint"] if no_3d else ["--full"]
    if overwrite:
        cmd.append("--overwrite")
    proc = subprocess.run(cmd, capture_output=True, text=True)
    out = proc.stdout + proc.stderr
    info: dict = {}
    for key, pat in (("symbol", r"Symbol name\s*:\s*(.+)"), ("footprint", r"Footprint name\s*:\s*(.+)"),
                     ("model", r"3D model name\s*:\s*(.+)")):
        m = re.search(pat, out)
        if m:
            info[key] = m.group(1).strip()
    errors = [l.strip() for l in out.splitlines() if "[ERROR]" in l or "[WARNING]" in l]
    info["messages"] = errors
    info["exists"] = "already exists" in out
    ok = proc.returncode == 0 and not any("[ERROR]" in e for e in errors)
    return ok or bool(info.get("symbol") or info.get("footprint")), info


def model_ref(step_or_wrl: Path, out_dir: Path, lib: str, mode: str, path_var: str, project: Path | None) -> str:
    name = step_or_wrl.name
    if mode == "absolute":
        return str(step_or_wrl)
    if mode == "var":
        return f"${{{path_var}}}/{lib}.3dshapes/{name}"
    if mode == "project":
        rel = os.path.relpath(out_dir / f"{lib}.3dshapes" / name, project).replace(os.sep, "/")
        return f"${{KIPRJMOD}}/{rel}"
    # relative: footprint ライブラリ (.pretty) からの相対パス
    return f"../{lib}.3dshapes/{name}"


def fix_model_paths(out_dir: Path, lib: str, mode: str, path_var: str, project: Path | None, prefer: str) -> int:
    """フットプリントの (model "絶対パス") を共有可能な形に書き換える。"""
    shapes = out_dir / f"{lib}.3dshapes"
    changed = 0
    for fp in sorted((out_dir / f"{lib}.pretty").glob("*.kicad_mod")):
        text = fp.read_text(encoding="utf-8")

        def repl(m: re.Match) -> str:
            stem = Path(m.group(1).replace("\\", "/")).stem
            exts = [".step", ".wrl"] if prefer == "step" else [".wrl", ".step"]
            target = next((shapes / f"{stem}{e}" for e in exts if (shapes / f"{stem}{e}").exists()), None)
            if target is None:
                return m.group(0)
            return f'(model "{model_ref(target, out_dir, lib, mode, path_var, project)}"'

        new = MODEL_RE.sub(repl, text)
        # フットプリント内部名のライブラリ接頭辞を実際のライブラリ名に合わせる
        new = re.sub(r"^\(module easyeda2kicad:", f"(module {lib}:", new, count=1)
        if new != text:
            fp.write_text(new, encoding="utf-8")
            changed += 1
    return changed


def register_in_project(project: Path, out_dir: Path, lib: str) -> list[str]:
    """プロジェクトの sym-lib-table / fp-lib-table にライブラリを登録する。"""
    rel = os.path.relpath(out_dir, project).replace(os.sep, "/")
    entries = {
        "sym-lib-table": ("sym_lib_table", f"${{KIPRJMOD}}/{rel}/{lib}.kicad_sym"),
        "fp-lib-table": ("fp_lib_table", f"${{KIPRJMOD}}/{rel}/{lib}.pretty"),
    }
    done = []
    for fname, (root, uri) in entries.items():
        path = project / fname
        line = f'  (lib (name "{lib}")(type "KiCad")(uri "{uri}")(options "")(descr "LCSC/JLCPCB parts (lcsc2kicad)"))\n'
        if path.exists():
            text = path.read_text(encoding="utf-8")
            if re.search(rf'\(name\s+"{re.escape(lib)}"\)', text):
                continue
            idx = text.rstrip().rfind(")")
            text = text[:idx].rstrip() + "\n" + line + ")\n"
        else:
            text = f"({root}\n  (version 7)\n{line})\n"
        path.write_text(text, encoding="utf-8")
        done.append(fname)
    return done


def convert(ids: list[str], out: Path, *, lib: str | None = None, project: Path | None = None,
            overwrite: bool = False, no_3d: bool = False, model_path: str = "relative",
            path_var: str = "JLCPCB_LIB", prefer: str = "step",
            log: Callable[[str], None] = print,
            on_result: Callable[[str, str, dict], None] | None = None) -> dict:
    """LCSC番号のリストを変換してライブラリに追加する。CLI と GUI の共通処理。

    on_result(lcsc, status, info) は1部品ごとに呼ばれる (status: OK / SKIP / NG)。
    """
    out_dir = Path(out).resolve()
    lib = lib or out_dir.name
    out_dir.mkdir(parents=True, exist_ok=True)
    project = Path(project).resolve() if project else None
    if model_path == "project" and not project:
        raise ValueError("model_path='project' には project の指定が必要です")

    log(f"出力先: {out_dir}  (ライブラリ名: {lib})")
    res: dict[str, list[str]] = {"ok": [], "skip": [], "ng": []}
    for lcsc in ids:
        ok, info = run_easyeda2kicad(lcsc, out_dir / lib, overwrite, no_3d)
        if not ok and info["exists"]:
            status = "SKIP"
            log(f"  [SKIP] {lcsc:<10} 既にライブラリにあります (更新するには上書きを有効に)")
        else:
            status = "OK" if ok else "NG"
            detail = ", ".join(f"{k}={info[k]}" for k in ("symbol", "footprint", "model") if k in info)
            log(f"  [{status:<4}] {lcsc:<10} {detail}")
            for msg in info["messages"]:
                log(f"         {msg}")
        res[status.lower()].append(lcsc)
        if on_result:
            on_result(lcsc, status, info)

    n = fix_model_paths(out_dir, lib, model_path, path_var, project, prefer)
    if n:
        log(f"3Dモデルパスを修正: {n} ファイル")
    if project:
        reg = register_in_project(project, out_dir, lib)
        log(f"プロジェクトに登録: {', '.join(reg)}" if reg else "プロジェクトには登録済み")

    log(f"\n完了: 成功 {len(res['ok'])} / スキップ {len(res['skip'])} / 失敗 {len(res['ng'])}"
        + (f"  失敗: {' '.join(res['ng'])}" if res["ng"] else ""))
    log("出典: JLCEDA/EasyEDA 公式ライブラリ (https://lceda.cn/ , https://easyeda.com)")
    return res


def main() -> int:
    p = argparse.ArgumentParser(description="LCSC番号から KiCad ライブラリ (シンボル/フットプリント/3D) を生成")
    p.add_argument("ids", nargs="*", help="LCSC番号 (例: C2040)。JLCPCB/LCSC の URL を貼っても可")
    p.add_argument("-f", "--file", action="append", help="LCSC番号を含むファイル (BOM CSV, txt など)。複数指定可")
    p.add_argument("-o", "--out", type=Path, default=DEFAULT_OUT, help=f"出力ディレクトリ (既定: {DEFAULT_OUT.relative_to(REPO_ROOT)})")
    p.add_argument("-n", "--lib-name", default=None, help="ライブラリ名 (既定: 出力ディレクトリ名)")
    p.add_argument("--project", type=Path, help="KiCad プロジェクトディレクトリ。sym/fp-lib-table に自動登録する")
    p.add_argument("--overwrite", action="store_true", help="同じ部品が既にあれば上書きする")
    p.add_argument("--no-3d", action="store_true", help="3Dモデルを取得しない")
    p.add_argument("--model-path", choices=["relative", "project", "var", "absolute"], default="relative",
                   help="3Dモデルのパス形式 (既定 relative: .pretty からの相対パス)")
    p.add_argument("--path-var", default="JLCPCB_LIB", help="--model-path var で使うパス変数名")
    p.add_argument("--prefer", choices=["step", "wrl"], default="step", help="フットプリントに設定する3D形式")
    args = p.parse_args()

    ids = collect_ids(args)
    if not ids:
        p.error("LCSC番号が指定されていません")

    project = args.project.resolve() if args.project else None
    if args.model_path == "project" and not project:
        p.error("--model-path project には --project が必要です")
    res = convert(ids, args.out, lib=args.lib_name, project=project, overwrite=args.overwrite,
                  no_3d=args.no_3d, model_path=args.model_path, path_var=args.path_var, prefer=args.prefer)
    return 0 if not res["ng"] else 1


if __name__ == "__main__":
    sys.exit(main())
