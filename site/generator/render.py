"""カタログと生成物から静的サイトを出力する。"""
from __future__ import annotations

import datetime as dt
import json
import shutil
import urllib.parse
import zipfile
from dataclasses import dataclass, field
from pathlib import Path

from jinja2 import Environment, FileSystemLoader, select_autoescape
from markdown_it import MarkdownIt

from .collect import Board, Catalog, Firmware
from .firmware import fw_build_dir, git_commit
from .kicad import board_build_dir
from .netlist import Netlist
from .paths import OUT_DIR, REPO_ROOT, STATIC_DIR, TEMPLATE_DIR
from .releases import load_releases

ASSET_EXTS = {".pdf", ".png", ".jpg", ".jpeg", ".gif", ".svg", ".webp"}

FLASH_GUIDES = {
    "swd": {
        "title": "SWD（CMSIS-DAP + OpenOCD）",
        "steps": [
            "基板のデバッグコネクタ（SWCLK / SWDIO / GND）に CMSIS-DAP 対応のデバッガ（Raspberry Pi Debug Probe など）をつなぐ",
            "基板に電源を入れる",
            'ダウンロードした .elf を書き込む: openocd -f interface/cmsis-dap.cfg -f target/rp2350.cfg -c "adapter speed 5000; program <ファイル>.elf verify reset exit"',
        ],
        "note": "VS Code の Raspberry Pi Pico 拡張の Flash タスクと同じコマンドです。デバッグ出力はデバッグコネクタの UART（GPIO20 TX / GPIO21 RX、115200bps）に出ます。",
        "prefer": [".elf", ".uf2", ".bin", ".hex"],
    },
    "uf2": {
        "title": "UF2 ドラッグ＆ドロップ",
        "steps": [
            "基板の BOOTSEL（BOOT）ボタンを押しながら USB を接続する（またはボタンを押しながらリセット）",
            "PC に「RP2350」「RPI-RP2」などの USB ドライブが現れる",
            "ダウンロードした .uf2 ファイルをドライブにコピーすると、自動で再起動して書き込みが完了する",
        ],
        "note": "USB が配線された基板でのみ使えます。",
        "prefer": [".uf2", ".elf", ".bin", ".hex"],
    },
    "platformio": {
        "title": "PlatformIO / 書き込みツール",
        "steps": [
            "STM32: ST-Link と STM32CubeProgrammer で .bin / .hex を書き込む",
            "ESP32: esptool.py write_flash 0x10000 firmware.bin などで書き込む",
        ],
        "note": "ソースからビルドする場合は FW ディレクトリで pio run -t upload を実行します。",
        "prefer": [".bin", ".hex", ".elf"],
    },
}

SYSTEM_LABEL = {"pico-sdk": "Raspberry Pi Pico SDK", "platformio": "PlatformIO"}


def human_size(n: int) -> str:
    for unit in ("B", "KB", "MB"):
        if n < 1024 or unit == "MB":
            return f"{n:.0f} {unit}" if unit == "B" else f"{n:.1f} {unit}"
        n /= 1024
    return f"{n} B"


class MarkdownRenderer:
    """Markdown を HTML にし、相対リンクを公開用に書き換える。"""

    def __init__(self, cfg: dict):
        site = cfg.get("site") or {}
        self.repo_url = (site.get("repo_url") or "").rstrip("/")
        self.branch = site.get("branch") or "master"
        self.md = MarkdownIt("commonmark", {"html": True, "linkify": False, "typographer": False})
        self.md.enable(["table", "strikethrough"])

    def repo_link(self, rel: Path, is_dir: bool) -> str:
        kind = "tree" if is_dir else "blob"
        return f"{self.repo_url}/{kind}/{self.branch}/{urllib.parse.quote(rel.as_posix())}"

    def render(self, text: str, src: Path, page_dir: Path) -> str:
        """src: Markdown ファイル（リポジトリ相対）, page_dir: 出力ページのディレクトリ。"""
        tokens = self.md.parse(text)
        base = (REPO_ROOT / src).parent

        def fix(url: str) -> str:
            if not url or url.startswith(("#", "/", "mailto:")) or "://" in url:
                return url
            path_part, _, frag = url.partition("#")
            target = (base / urllib.parse.unquote(path_part)).resolve()
            try:
                rel = target.relative_to(REPO_ROOT)
            except ValueError:
                return url
            if target.is_file() and target.suffix.lower() in ASSET_EXTS:
                dest = page_dir / "assets" / rel.as_posix().replace("/", "__")
                dest.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(target, dest)
                return "assets/" + urllib.parse.quote(dest.name)
            if target.exists():
                return self.repo_link(rel, target.is_dir()) + (f"#{frag}" if frag else "")
            return url

        for tok in tokens:
            for child in [tok, *(tok.children or [])]:
                if child.type == "link_open":
                    child.attrSet("href", fix(child.attrGet("href") or ""))
                elif child.type == "image":
                    child.attrSet("src", fix(child.attrGet("src") or ""))
        return self.md.renderer.render(tokens, self.md.options, {})


@dataclass
class FwBuild:
    variant: str
    variant_name: str
    description: str
    ok: bool | None  # None = 未ビルド
    files: list[dict] = field(default_factory=list)
    commit: str = ""
    built_at: str = ""
    log_url: str = ""
    version: str = ""
    prefer: tuple = (".elf", ".uf2", ".bin", ".hex")

    @property
    def primary(self) -> dict | None:
        for ext in self.prefer:
            for f in self.files:
                if f["name"].endswith(ext):
                    return f
        return None


class SiteRenderer:
    def __init__(self, catalog: Catalog):
        self.catalog = catalog
        self.cfg = catalog.config
        self.md = MarkdownRenderer(self.cfg)
        self.env = Environment(
            loader=FileSystemLoader(str(TEMPLATE_DIR)),
            autoescape=select_autoescape(["html"]),
            trim_blocks=True, lstrip_blocks=True,
        )
        self.env.filters["size"] = human_size
        self.env.filters["urlq"] = lambda s: urllib.parse.quote(str(s))
        self.commit = git_commit()
        self.generated_at = dt.datetime.now(dt.timezone(dt.timedelta(hours=9))).strftime("%Y-%m-%d %H:%M JST")
        self.fw_builds: dict[str, list[FwBuild]] = {}
        self.fw_releases: dict[str, list[dict]] = {}
        self.board_releases: dict[str, list[dict]] = {}
        self.board_info: dict[str, dict] = {}
        self.releases = load_releases()

    # ---------- 共通 ----------
    def write(self, rel_dir: str, template: str, **ctx):
        out_dir = OUT_DIR / rel_dir if rel_dir else OUT_DIR
        out_dir.mkdir(parents=True, exist_ok=True)
        depth = len(Path(rel_dir).parts) if rel_dir else 0
        root = "../" * depth
        html = self.env.get_template(template).render(
            root=root, site=self.cfg.get("site") or {}, cfg=self.cfg, catalog=self.catalog,
            commit=self.commit, generated_at=self.generated_at,
            statuses=self.cfg.get("statuses") or {}, categories=self.cfg.get("categories") or {},
            docs=self.docs_index, **ctx)
        (out_dir / "index.html").write_text(html, encoding="utf-8")

    def source_url(self, rel: Path, is_dir: bool = True) -> str:
        return self.md.repo_link(rel, is_dir)

    # ---------- FW ----------
    def collect_fw(self, fw: Firmware) -> list[FwBuild]:
        builds = []
        files_root = OUT_DIR / "firmware" / fw.id / "files"
        for v in fw.variants:
            bdir = fw_build_dir(fw, v)
            meta_path = bdir / "meta.json"
            if not meta_path.exists():
                builds.append(FwBuild(v.slug, v.name, v.description, None, prefer=self._prefer(fw)))
                continue
            meta = json.loads(meta_path.read_text(encoding="utf-8"))
            fb = FwBuild(v.slug, v.name, v.description, bool(meta.get("ok")),
                         meta.get("files") or [], meta.get("commit", ""), meta.get("built_at", ""),
                         version=meta.get("version", ""), prefer=self._prefer(fw))
            dest = files_root / v.slug
            dest.mkdir(parents=True, exist_ok=True)
            for f in fb.files:
                shutil.copy2(bdir / f["name"], dest / f["name"])
                f["url"] = f"firmware/{fw.id}/files/{v.slug}/{urllib.parse.quote(f['name'])}"
            log = bdir / "build.log"
            if log.exists():
                shutil.copy2(log, dest / "build.log")
                fb.log_url = f"firmware/{fw.id}/files/{v.slug}/build.log"
            builds.append(fb)
        return builds

    @staticmethod
    def _prefer(fw: Firmware) -> tuple:
        return tuple((FLASH_GUIDES.get(fw.flash) or {}).get("prefer") or (".elf", ".uf2", ".bin", ".hex"))

    def _release_notes_html(self, notes: str, src_dir: Path, page_dir: Path) -> str:
        return self.md.render(notes, src_dir / "RELEASE_NOTES.md", page_dir) if notes.strip() else ""

    def collect_fw_releases(self, fw: Firmware) -> list[dict]:
        res = []
        page_dir = OUT_DIR / "firmware" / fw.id
        for e in self.releases.get(("fw", fw.id), []):
            rel_dir = f"firmware/{fw.id}/releases/{e.version}"
            dest = OUT_DIR / rel_dir
            dest.mkdir(parents=True, exist_ok=True)
            builds = []
            for v in e.variants:
                files = []
                for f in v.get("files", []):
                    if (e.dir / f["name"]).exists():
                        shutil.copy2(e.dir / f["name"], dest / f["name"])
                        files.append({**f, "url": f"{rel_dir}/{urllib.parse.quote(f['name'])}"})
                builds.append(FwBuild(v["slug"], v.get("name", v["slug"]), v.get("description", ""), bool(files),
                                      files, e.commit, e.published_at, version=e.version, prefer=self._prefer(fw)))
            sums = e.dir / "SHA256SUMS.txt"
            if sums.exists():
                shutil.copy2(sums, dest / sums.name)
            res.append({"version": e.version, "tag": e.tag, "date": e.date, "title": e.title, "url": e.url,
                        "prerelease": e.prerelease, "commit": e.commit, "builds": builds,
                        "notes_html": self._release_notes_html(e.notes, fw.dir, page_dir)})
        return res

    def collect_board_releases(self, b: Board) -> list[dict]:
        res = []
        page_dir = OUT_DIR / "boards" / b.id
        for e in self.releases.get(("hw", b.id), []):
            rel_dir = f"releases/{e.version}"
            dest = page_dir / rel_dir
            dest.mkdir(parents=True, exist_ok=True)
            files = []
            for f in e.files:
                if (e.dir / f["name"]).exists():
                    shutil.copy2(e.dir / f["name"], dest / f["name"])
                    files.append({**f, "url": f"{rel_dir}/{urllib.parse.quote(f['name'])}"})
            res.append({"version": e.version, "tag": e.tag, "date": e.date, "title": e.title, "url": e.url,
                        "commit": e.commit, "files": files,
                        "notes_html": self._release_notes_html(e.notes, b.dir, page_dir)})
        return res

    # ---------- 基板 ----------
    def collect_board(self, b: Board) -> dict:
        bdir = board_build_dir(b)
        out_files = OUT_DIR / "boards" / b.id / "files"
        out_files.mkdir(parents=True, exist_ok=True)
        info: dict = {"downloads": [], "images": {}, "schematic": None,
                      "mcus": [], "connectors": [], "bom": [], "kicad_ok": bdir.exists()}

        def publish(src: Path, name: str) -> str:
            shutil.copy2(src, out_files / name)
            return f"files/{urllib.parse.quote(name)}"

        sch = bdir / "schematic.pdf"
        if sch.exists():
            info["schematic"] = publish(sch, f"{b.id}-schematic.pdf")
            info["downloads"].append({"label": "回路図 PDF", "url": info["schematic"], "size": sch.stat().st_size, "icon": "pdf"})
        for side in ("top", "bottom"):
            img = bdir / f"{side}.png"
            if img.exists():
                info["images"][side] = publish(img, f"{b.id}-{side}.png")

        # ガーバー ZIP
        gsrc = (REPO_ROOT / b.gerber_dir) if b.gerber_dir else (bdir / "gerber")
        if gsrc.is_dir() and any(gsrc.iterdir()):
            zpath = out_files / f"{b.id}-gerber.zip"
            with zipfile.ZipFile(zpath, "w", zipfile.ZIP_DEFLATED) as z:
                for f in sorted(gsrc.iterdir()):
                    if f.is_file():
                        z.write(f, f.name)
            info["downloads"].append({"label": "ガーバー ZIP" + ("（発注時データ）" if b.gerber_dir else "（自動生成）"),
                                      "url": f"files/{zpath.name}", "size": zpath.stat().st_size, "icon": "zip"})
        for label, src in (("BOM (JLCPCB)", b.bom_csv), ("部品配置 CPL (JLCPCB)", b.cpl_csv)):
            if src:
                url = publish(REPO_ROOT / src, src.name)
                info["downloads"].append({"label": label, "url": url, "size": (REPO_ROOT / src).stat().st_size, "icon": "csv"})

        net_path = bdir / "netlist.xml"
        if net_path.exists():
            nl = Netlist(net_path)
            refs = [b.mcu_ref] if b.mcu_ref else [c.ref for c in nl.detect_mcus()]
            for ref in refs:
                comp = nl.components.get(ref)
                if not comp:
                    self.catalog.warnings.append(f"{b.id}: mcu.ref '{ref}' がネットリストにありません")
                    continue
                pins = nl.mcu_pins(ref)
                info["mcus"].append({"ref": ref, "part": comp.part or comp.value, "value": comp.value,
                                     "pins": pins, "used": sum(1 for p in pins if not p.unconnected)})
            conns = nl.connectors()
            for c in conns:
                meta = b.connectors.get(c.ref, {})
                info["connectors"].append({"ref": c.ref, "value": c.value, "footprint": c.footprint.split(":")[-1],
                                           "name": meta.get("name", ""), "note": meta.get("note", ""), "pins": c.pins})
            info["bom"] = nl.bom()
        self.board_info[b.id] = info
        return info

    # ---------- ドキュメント ----------
    @property
    def docs_index(self) -> list[dict]:
        res = []
        for i, d in enumerate(self.cfg.get("docs") or []):
            p = REPO_ROOT / d["path"]
            if p.exists():
                slug = Path(d["path"]).stem
                if any(x["slug"] == slug for x in res):
                    slug = f"{slug}-{i}"
                res.append({"slug": slug, "title": d.get("title") or slug, "path": Path(d["path"])})
        return res

    # ---------- 出力 ----------
    def render_all(self) -> None:
        if OUT_DIR.exists():
            shutil.rmtree(OUT_DIR)
        OUT_DIR.mkdir(parents=True)
        shutil.copytree(STATIC_DIR, OUT_DIR / "assets")
        (OUT_DIR / ".nojekyll").write_text("")

        for fw in self.catalog.firmware:
            self.fw_builds[fw.id] = self.collect_fw(fw)
            self.fw_releases[fw.id] = self.collect_fw_releases(fw)
        for b in self.catalog.boards:
            self.collect_board(b)
            self.board_releases[b.id] = self.collect_board_releases(b)

        # 基板ページ
        for b in self.catalog.boards:
            info = self.board_info[b.id]
            page_dir = OUT_DIR / "boards" / b.id
            desc_html = self.md.render(b.description, b.dir / "README.md", page_dir) if b.description else ""
            self.write(f"boards/{b.id}", "board.html", board=b, info=info, desc_html=desc_html,
                       fw_builds=self.fw_builds, fw_releases=self.fw_releases,
                       hw_releases=self.board_releases[b.id], source_url=self.source_url(b.dir),
                       page_title=b.name)

        # FW ページ
        for fw in self.catalog.firmware:
            page_dir = OUT_DIR / "firmware" / fw.id
            docs = []
            for d in fw.docs:
                text = (REPO_ROOT / d).read_text(encoding="utf-8", errors="replace")
                docs.append({"name": d.name, "html": self.md.render(text, d, page_dir),
                             "url": self.source_url(d, is_dir=False)})
            self.write(f"firmware/{fw.id}", "firmware.html", fw=fw, builds=self.fw_builds[fw.id],
                       releases=self.fw_releases[fw.id], retention=(self.cfg.get("releases") or {}).get("firmware") or {},
                       docs_html=docs, flash=FLASH_GUIDES.get(fw.flash), system_label=SYSTEM_LABEL.get(fw.system, fw.system),
                       source_url=self.source_url(fw.dir), board_info=self.board_info, page_title=fw.name)

        # 一覧・対応表・ドキュメント
        self.write("", "index.html", board_info=self.board_info, page_title=None)
        self.write("firmware", "firmware_list.html", fw_builds=self.fw_builds, fw_releases=self.fw_releases,
                   page_title="ファームウェア")
        self.write("matrix", "matrix.html", page_title="対応表")
        self.write("tools/probe", "probe.html", page_title="Debug Probe 接続テスト")
        for d in self.docs_index:
            page_dir = OUT_DIR / "docs" / d["slug"]
            page_dir.mkdir(parents=True, exist_ok=True)
            text = (REPO_ROOT / d["path"]).read_text(encoding="utf-8", errors="replace")
            html = self.md.render(text, d["path"], page_dir)
            self.write(f"docs/{d['slug']}", "doc.html", doc=d, html=html,
                       source_url=self.source_url(d["path"], is_dir=False), page_title=d["title"])
        self.write("docs", "docs_list.html", page_title="ドキュメント")

        self.write_catalog_json()

    def write_catalog_json(self) -> None:
        data = {
            "generated_at": self.generated_at,
            "commit": self.commit,
            "boards": [{
                "id": b.id, "name": b.name, "status": b.status, "category": b.category,
                "revision": b.revision, "summary": b.summary, "tags": b.tags,
                "dir": b.dir.as_posix(), "url": f"boards/{b.id}/",
                "firmware": [l.firmware.id for l in b.firmware],
            } for b in self.catalog.boards],
            "firmware": [{
                "id": f.id, "name": f.name, "status": f.status, "summary": f.summary,
                "dir": f.dir.as_posix(), "url": f"firmware/{f.id}/",
                "boards": [{"id": l.board.id, "revisions": l.revisions} for l in f.boards],
                "builds": [{"variant": x.variant, "ok": x.ok, "version": x.version, "files": x.files, "commit": x.commit}
                           for x in self.fw_builds.get(f.id, [])],
                "releases": [{"version": r["version"], "tag": r["tag"], "date": r["date"],
                              "variants": [{"variant": x.variant, "files": x.files} for x in r["builds"]]}
                             for r in self.fw_releases.get(f.id, [])],
            } for f in self.catalog.firmware],
        }
        (OUT_DIR / "catalog.json").write_text(json.dumps(data, ensure_ascii=False, indent=2), encoding="utf-8")


def render_site(catalog: Catalog) -> SiteRenderer:
    r = SiteRenderer(catalog)
    r.render_all()
    return r
