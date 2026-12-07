"""タグからのリリース作成と、サイトに載せるリリース履歴の取得。

タグの形式:
  fw/<FW id>/v<版数>        例: fw/Res2026ServoPWM/v1.2.0
  hw/<基板 id>/<リビジョン>   例: hw/RP23_MinimalV4/V4.0

流れ:
  1. タグを push → release.yml が `release-plan` でタグを検証し、FW / 基板の生成物を作る
  2. `release-package` で Release に添付するファイル・release.json・リリースノートを dist/ にまとめる
  3. gh release create で GitHub Release を作り、site.yml を master で再実行する
  4. site.yml の `releases` が保持ルールに合う Release の添付ファイルを取得し、サイトに載せる
"""
from __future__ import annotations

import datetime as dt
import hashlib
import json
import os
import re
import shutil
import subprocess
import zipfile
from dataclasses import dataclass, field
from pathlib import Path

from .collect import Catalog
from .firmware import fw_build_dir, git_commit
from .kicad import board_build_dir
from .paths import BUILD_DIR, REPO_ROOT

FW_VERSION_RE = re.compile(r"^v?(\d+)\.(\d+)(?:\.(\d+))?(?:[-+][0-9A-Za-z.-]+)?$")
HW_VERSION_RE = re.compile(r"^[0-9A-Za-z][0-9A-Za-z._-]*$")
RELEASES_DIR = BUILD_DIR / "releases"


class ReleaseError(Exception):
    pass


# ---------------------------------------------------------------- タグ

@dataclass
class Tag:
    kind: str     # fw / hw
    id: str
    version: str  # タグに書かれた版数（fw は先頭の v を除く）
    name: str     # タグ名そのもの

    @property
    def prefix(self) -> str:
        return f"{self.kind}/{self.id}/"


def parse_tag(tag: str) -> Tag:
    tag = tag.removeprefix("refs/tags/")
    parts = tag.split("/")
    if len(parts) != 3 or parts[0] not in ("fw", "hw"):
        raise ReleaseError(f"タグ '{tag}' は fw/<FW id>/v<版数> または hw/<基板 id>/<リビジョン> の形式にしてください")
    kind, ident, ver = parts
    if kind == "fw":
        if not FW_VERSION_RE.match(ver):
            raise ReleaseError(f"FW の版数 '{ver}' は v1.2.0 のような形式にしてください")
        ver = ver.removeprefix("v")
    elif not HW_VERSION_RE.match(ver):
        raise ReleaseError(f"基板のリビジョン '{ver}' に使えない文字があります")
    return Tag(kind, ident, ver, tag)


def release_plan(catalog: Catalog, tag_name: str) -> dict:
    """タグを検証し、ワークフローで使う情報を返す。"""
    tag = parse_tag(tag_name)
    if tag.kind == "fw":
        fw = catalog.fw(tag.id)
        if not fw:
            raise ReleaseError(f"FW '{tag.id}' の firmware.yml が見つかりません（タグ {tag.name}）")
        matrix = [{"fw": fw.id, "variant": v.slug, "system": fw.system, "key": f"{fw.id}--{v.slug}"}
                  for v in fw.variants]
        title = f"{fw.name} v{tag.version}"
    else:
        b = catalog.board(tag.id)
        if not b:
            raise ReleaseError(f"基板 '{tag.id}' の board.yml が見つかりません（タグ {tag.name}）")
        matrix = []
        title = f"{b.name} {tag.version}"
    return {"kind": tag.kind, "id": tag.id, "version": tag.version, "title": title,
            "firmware": json.dumps(matrix, ensure_ascii=False)}


# ---------------------------------------------------------------- パッケージ

def _sha256(path: Path) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def _git(*args: str) -> str:
    p = subprocess.run(["git", *args], cwd=REPO_ROOT, capture_output=True, text=True)
    return p.stdout.strip()


def release_notes(tag: Tag, directory: Path) -> str:
    """注釈付きタグのメッセージと、前回リリースからのコミット一覧。"""
    lines: list[str] = []
    message = _git("tag", "-l", "--format=%(contents)", tag.name)
    # 軽量タグの場合はコミットメッセージが返るので、注釈付きタグのときだけ使う
    if _git("cat-file", "-t", tag.name) == "tag" and message:
        lines += [message.strip(), ""]

    previous = ""
    for t in _git("tag", "-l", f"{tag.prefix}*", "--sort=-creatordate").splitlines():
        if t != tag.name and subprocess.run(
                ["git", "merge-base", "--is-ancestor", t, tag.name], cwd=REPO_ROOT).returncode == 0:
            previous = t
            break
    rng = f"{previous}..{tag.name}" if previous else tag.name
    # 最初のリリースは履歴が長くなるので直近 30 件まで
    limit = [] if previous else ["--max-count=30"]
    log = _git("log", "--no-merges", *limit, "--format=- %s (%h)", rng, "--", str(directory))
    lines.append(f"## 変更内容（{previous or '最初のリリース'} から）" if previous else "## 変更内容")
    lines.append(log or "- （このディレクトリの変更はありません）")
    return "\n".join(lines).strip() + "\n"


def package(catalog: Catalog, tag_name: str, out: Path) -> Path:
    """Release に添付するファイルを out/ にまとめる。"""
    tag = parse_tag(tag_name)
    if out.exists():
        shutil.rmtree(out)
    out.mkdir(parents=True)
    meta: dict = {"kind": tag.kind, "id": tag.id, "version": tag.version, "tag": tag.name,
                  "commit": git_commit(),
                  "created_at": dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds")}

    if tag.kind == "fw":
        fw = catalog.fw(tag.id)
        if not fw:
            raise ReleaseError(f"FW '{tag.id}' が見つかりません")
        meta["name"] = fw.name
        meta["variants"] = []
        for v in fw.variants:
            bdir = fw_build_dir(fw, v)
            mpath = bdir / "meta.json"
            if not mpath.exists():
                raise ReleaseError(f"{fw.id} ({v.name}) のビルド結果がありません")
            bm = json.loads(mpath.read_text(encoding="utf-8"))
            if not bm.get("ok"):
                raise ReleaseError(f"{fw.id} ({v.name}) のビルドに失敗しています。リリースを中止します")
            if bm.get("version") != tag.version:
                raise ReleaseError(f"{fw.id} ({v.name}) の埋め込み版数 {bm.get('version')} がタグ {tag.version} と違います")
            files = []
            for f in bm["files"]:
                ext = Path(f["name"]).suffix
                name = f"{fw.id}-v{tag.version}" + ("" if v.slug == "default" else f"-{v.slug}") + ext
                shutil.copy2(bdir / f["name"], out / name)
                files.append({"name": name, "size": f["size"], "sha256": f["sha256"]})
            meta["variants"].append({"slug": v.slug, "name": v.name, "description": v.description, "files": files})
        directory = fw.dir
    else:
        b = catalog.board(tag.id)
        if not b:
            raise ReleaseError(f"基板 '{tag.id}' が見つかりません")
        meta["name"] = b.name
        bdir = board_build_dir(b)
        base = f"{b.id}-{tag.version}"
        files = []

        def add(src: Path, name: str, label: str):
            shutil.copy2(src, out / name)
            files.append({"name": name, "label": label, "size": src.stat().st_size, "sha256": _sha256(out / name)})

        if (bdir / "schematic.pdf").exists():
            add(bdir / "schematic.pdf", f"{base}-schematic.pdf", "回路図 PDF")
        gsrc = (REPO_ROOT / b.gerber_dir) if b.gerber_dir else (bdir / "gerber")
        if gsrc.is_dir() and any(gsrc.iterdir()):
            zpath = out / f"{base}-gerber.zip"
            with zipfile.ZipFile(zpath, "w", zipfile.ZIP_DEFLATED) as z:
                for f in sorted(gsrc.iterdir()):
                    if f.is_file():
                        z.write(f, f.name)
            files.append({"name": zpath.name, "label": "ガーバー ZIP", "size": zpath.stat().st_size, "sha256": _sha256(zpath)})
        if b.bom_csv:
            add(REPO_ROOT / b.bom_csv, f"{base}-BOM.csv", "BOM (JLCPCB)")
        if b.cpl_csv:
            add(REPO_ROOT / b.cpl_csv, f"{base}-CPL.csv", "部品配置 CPL (JLCPCB)")
        for side in ("top", "bottom"):
            if (bdir / f"{side}.png").exists():
                add(bdir / f"{side}.png", f"{base}-{side}.png", "基板画像（" + ("表" if side == "top" else "裏") + "）")
        if not files:
            raise ReleaseError(f"{b.id} の生成物がありません（kicad を先に実行してください）")
        meta["files"] = files
        directory = b.dir

    notes = release_notes(tag, directory)
    (out / "release.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2), encoding="utf-8")
    (out.parent / "release-notes.md").write_text(notes, encoding="utf-8")
    sums = "".join(f"{_sha256(p)}  {p.name}\n" for p in sorted(out.iterdir()) if p.name != "release.json")
    (out / "SHA256SUMS.txt").write_text(sums, encoding="utf-8")
    print(f"[release] {tag.name}: {len(list(out.iterdir()))} ファイルを {out} にまとめました")
    return out


# ---------------------------------------------------------------- 保持ルール

def keep_release(index: int, published: dt.datetime, now: dt.datetime,
                 keep_latest: int | None, keep_days: int | None) -> bool:
    """index は新しい順で 0 始まり。

    「keep_latest 個より前」かつ「keep_days 日より前」の両方を満たすものだけを捨てる。
    どちらかが None のときは、その条件は常に満たさない（＝残す）扱い。
    """
    too_many = keep_latest is not None and index >= keep_latest
    too_old = keep_days is not None and (now - published) >= dt.timedelta(days=keep_days)
    return not (too_many and too_old)


def _repo_slug(cfg: dict) -> str:
    env = os.environ.get("GITHUB_REPOSITORY")
    if env:
        return env
    url = (cfg.get("site") or {}).get("repo_url", "")
    m = re.search(r"github\.com/([^/]+/[^/]+?)(?:\.git)?/?$", url)
    if not m:
        raise ReleaseError("リポジトリを特定できません（GITHUB_REPOSITORY か site.repo_url を設定）")
    return m.group(1)


def _list_github_releases(repo: str) -> list[dict]:
    releases: list[dict] = []
    page = 1
    while True:
        p = subprocess.run(["gh", "api", f"repos/{repo}/releases?per_page=100&page={page}"],
                           capture_output=True, text=True)
        if p.returncode != 0:
            raise ReleaseError("GitHub Release の一覧を取得できません: " + p.stderr.strip()[:300])
        batch = json.loads(p.stdout or "[]")
        releases += batch
        if len(batch) < 100:
            return releases
        page += 1


def _parse_time(s: str) -> dt.datetime:
    return dt.datetime.fromisoformat(s.replace("Z", "+00:00"))


def select_releases(releases: list[dict], cfg: dict, now: dt.datetime | None = None) -> tuple[list[dict], list[dict]]:
    """保持ルールに従って (残す, 捨てる) に分ける。"""
    now = now or dt.datetime.now(dt.timezone.utc)
    rules = cfg.get("releases") or {}
    groups: dict[tuple[str, str], list[dict]] = {}
    for r in releases:
        if r.get("draft"):
            continue
        try:
            tag = parse_tag(r["tag_name"])
        except ReleaseError:
            continue
        r["_tag"] = tag
        r["_published"] = _parse_time(r.get("published_at") or r["created_at"])
        groups.setdefault((tag.kind, tag.id), []).append(r)

    keep, drop = [], []
    for (kind, _), items in groups.items():
        rule = rules.get("firmware" if kind == "fw" else "boards") or {}
        items.sort(key=lambda r: r["_published"], reverse=True)
        for i, r in enumerate(items):
            (keep if keep_release(i, r["_published"], now, rule.get("keep_latest"), rule.get("keep_days")) else drop).append(r)
    return keep, drop


def fetch(catalog: Catalog) -> int:
    """保持対象の Release の添付ファイルを site/_build/releases に取得する。"""
    if not shutil.which("gh"):
        print("[releases] gh コマンドが無いのでリリース履歴の取得をスキップします")
        return 0
    repo = _repo_slug(catalog.config)
    try:
        releases = _list_github_releases(repo)
    except ReleaseError as e:
        print(f"[releases] {e}\n[releases] リリース履歴なしでサイトを生成します")
        return 0
    keep, drop = select_releases(releases, catalog.config)
    if RELEASES_DIR.exists():
        shutil.rmtree(RELEASES_DIR)
    for r in keep:
        tag: Tag = r["_tag"]
        dest = RELEASES_DIR / tag.kind / tag.id / tag.version
        dest.mkdir(parents=True, exist_ok=True)
        p = subprocess.run(["gh", "release", "download", tag.name, "--repo", repo, "--dir", str(dest), "--clobber"],
                           capture_output=True, text=True)
        if p.returncode != 0:
            print(f"[releases] {tag.name} の取得に失敗: {p.stderr.strip()[:200]}")
            shutil.rmtree(dest, ignore_errors=True)
            continue
        (dest / "github.json").write_text(json.dumps({
            "tag": tag.name, "title": r.get("name") or tag.name, "notes": r.get("body") or "",
            "published_at": r["_published"].isoformat(timespec="seconds"),
            "url": r.get("html_url", ""), "prerelease": bool(r.get("prerelease")),
        }, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"[releases] {len(keep)} 件を取得（保持ルールにより {len(drop)} 件はサイトに載せません）")
    for r in drop:
        print(f"           対象外: {r['tag_name']} ({r['_published']:%Y-%m-%d})")
    return 0


# ---------------------------------------------------------------- 表示用

@dataclass
class ReleaseEntry:
    kind: str
    id: str
    version: str
    tag: str
    title: str
    published_at: str
    notes: str
    url: str
    prerelease: bool
    commit: str
    variants: list[dict] = field(default_factory=list)  # fw
    files: list[dict] = field(default_factory=list)     # hw
    dir: Path | None = None

    @property
    def date(self) -> str:
        return self.published_at[:10]


def load_releases() -> dict[tuple[str, str], list[ReleaseEntry]]:
    res: dict[tuple[str, str], list[ReleaseEntry]] = {}
    if not RELEASES_DIR.exists():
        return res
    for meta_path in RELEASES_DIR.glob("*/*/*/release.json"):
        d = meta_path.parent
        meta = json.loads(meta_path.read_text(encoding="utf-8"))
        gh = json.loads((d / "github.json").read_text(encoding="utf-8")) if (d / "github.json").exists() else {}
        e = ReleaseEntry(
            kind=meta["kind"], id=meta["id"], version=meta["version"], tag=meta["tag"],
            title=gh.get("title") or meta.get("name", ""), published_at=gh.get("published_at") or meta.get("created_at", ""),
            notes=gh.get("notes", ""), url=gh.get("url", ""), prerelease=gh.get("prerelease", False),
            commit=meta.get("commit", ""), variants=meta.get("variants", []), files=meta.get("files", []), dir=d,
        )
        res.setdefault((e.kind, e.id), []).append(e)
    for items in res.values():
        items.sort(key=lambda e: e.published_at, reverse=True)
    return res
