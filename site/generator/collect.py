"""board.yml / firmware.yml を走査して、サイトのデータモデルを組み立てる。"""
from __future__ import annotations

import fnmatch
import re
import subprocess
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any

import yaml

from .paths import REPO_ROOT, SITE_DIR

BOARD_FILE = "board.yml"
FIRMWARE_FILE = "firmware.yml"
ID_RE = re.compile(r"^[A-Za-z0-9][A-Za-z0-9_.-]*$")


class MetadataError(Exception):
    pass


@dataclass
class Board:
    id: str
    dir: Path  # リポジトリルートからの相対パス
    name: str
    status: str
    category: str
    summary: str = ""
    revision: str = ""
    mcu_part: str = ""
    mcu_ref: str = ""
    tags: list[str] = field(default_factory=list)
    peripherals: list[dict[str, Any]] = field(default_factory=list)
    connectors: dict[str, dict[str, Any]] = field(default_factory=dict)
    description: str = ""  # Markdown 本文
    sch: Path | None = None
    pcb: Path | None = None
    gerber_dir: Path | None = None
    bom_csv: Path | None = None
    cpl_csv: Path | None = None
    last_updated: str = ""
    firmware: list["FirmwareLink"] = field(default_factory=list)

    @property
    def abs_dir(self) -> Path:
        return REPO_ROOT / self.dir


@dataclass
class Variant:
    name: str
    slug: str
    cmake_args: list[str] = field(default_factory=list)
    pio_env: str = ""
    description: str = ""


@dataclass
class FirmwareLink:
    """FW と基板の対応（FW 側の firmware.yml に書かれたもの）。"""
    firmware: "Firmware"
    board: Board
    revisions: list[str]
    note: str = ""


@dataclass
class Firmware:
    id: str
    dir: Path
    name: str
    status: str
    summary: str = ""
    system: str = ""  # pico-sdk / platformio
    variants: list[Variant] = field(default_factory=list)
    docs: list[Path] = field(default_factory=list)
    flash: str = ""
    boards: list[FirmwareLink] = field(default_factory=list)
    last_updated: str = ""

    @property
    def abs_dir(self) -> Path:
        return REPO_ROOT / self.dir


@dataclass
class Catalog:
    config: dict[str, Any]
    boards: list[Board]
    firmware: list[Firmware]
    warnings: list[str] = field(default_factory=list)

    def board(self, board_id: str) -> Board | None:
        return next((b for b in self.boards if b.id == board_id), None)

    def fw(self, fw_id: str) -> Firmware | None:
        return next((f for f in self.firmware if f.id == fw_id), None)


def load_config() -> dict[str, Any]:
    with open(SITE_DIR / "config.yml", encoding="utf-8") as f:
        return yaml.safe_load(f) or {}


def _excluded(rel: Path, patterns: list[str]) -> bool:
    s = rel.as_posix()
    for p in patterns:
        if fnmatch.fnmatch(s, p) or fnmatch.fnmatch(s + "/", p):
            return True
    return False


def _find_meta(roots: list[str], filename: str, exclude: list[str]) -> list[Path]:
    found = []
    for root in roots:
        base = REPO_ROOT / root
        if not base.is_dir():
            continue
        for path in sorted(base.rglob(filename)):
            rel = path.relative_to(REPO_ROOT)
            if not _excluded(rel.parent, exclude):
                found.append(path)
    return found


def _read_yaml(path: Path) -> dict[str, Any]:
    try:
        with open(path, encoding="utf-8") as f:
            data = yaml.safe_load(f) or {}
    except yaml.YAMLError as e:
        raise MetadataError(f"{path.relative_to(REPO_ROOT)}: YAML の構文エラー: {e}") from e
    if not isinstance(data, dict):
        raise MetadataError(f"{path.relative_to(REPO_ROOT)}: トップレベルはマッピングにしてください")
    return data


def _git_last_updated(rel_dir: Path) -> str:
    try:
        out = subprocess.run(
            ["git", "log", "-1", "--format=%cs", "--", str(rel_dir)],
            cwd=REPO_ROOT, capture_output=True, text=True, check=False,
        )
        return out.stdout.strip()
    except OSError:
        return ""


def _pick_one(directory: Path, pattern: str, preferred_stem: str | None) -> Path | None:
    cands = sorted(p for p in directory.glob(pattern) if not p.name.startswith(("_autosave", "~")))
    if not cands:
        return None
    if preferred_stem:
        for c in cands:
            if c.stem == preferred_stem:
                return c
    return cands[0]


def slugify(text: str) -> str:
    s = re.sub(r"[^A-Za-z0-9_.-]+", "-", text).strip("-")
    return s or "default"


def _rel(p: Path | None) -> Path | None:
    return p.relative_to(REPO_ROOT) if p else None


def _load_board(path: Path, cfg: dict[str, Any], errors: list[str], warnings: list[str]) -> Board | None:
    rel_dir = path.parent.relative_to(REPO_ROOT)
    where = (rel_dir / BOARD_FILE).as_posix()
    d = _read_yaml(path)
    n_err = len(errors)

    board_id = str(d.get("id") or path.parent.name)
    if not ID_RE.match(board_id):
        errors.append(f"{where}: id '{board_id}' に使えない文字があります（英数字と _ . - のみ）")
        return None
    for key in ("name", "status", "category"):
        if not d.get(key):
            errors.append(f"{where}: 必須項目 '{key}' がありません")
    if len(errors) > n_err:
        return None

    status = str(d["status"])
    if status not in (cfg.get("statuses") or {}):
        errors.append(f"{where}: status '{status}' は不正です（{', '.join(cfg.get('statuses', {}))}）")
    category = str(d["category"])
    if category not in (cfg.get("categories") or {}):
        warnings.append(f"{where}: category '{category}' は config.yml に未定義です")

    # KiCad ファイルの自動検出
    pro = d.get("project")
    stem = Path(pro).stem if pro else None
    if pro and not (path.parent / pro).exists():
        errors.append(f"{where}: project '{pro}' が見つかりません")
    if not stem:
        p = _pick_one(path.parent, "*.kicad_pro", path.parent.name)
        stem = p.stem if p else None
    sch = (path.parent / f"{stem}.kicad_sch") if stem else None
    pcb = (path.parent / f"{stem}.kicad_pcb") if stem else None
    sch = sch if sch and sch.exists() else _pick_one(path.parent, "*.kicad_sch", stem)
    pcb = pcb if pcb and pcb.exists() else _pick_one(path.parent, "*.kicad_pcb", stem)
    if not sch:
        warnings.append(f"{where}: 回路図 (.kicad_sch) が見つかりません")

    mcu = d.get("mcu") or {}
    if isinstance(mcu, str):
        mcu = {"part": mcu}

    # 製造データ
    mfg = d.get("manufacturing") or {}

    def opt_path(key: str, default: Path | None) -> Path | None:
        if key in mfg:
            if not mfg[key]:
                return None
            p = path.parent / mfg[key]
            if not p.exists():
                errors.append(f"{where}: manufacturing.{key} '{mfg[key]}' が見つかりません")
                return None
            return p
        return default if default and default.exists() else None

    jlc = path.parent / "jlcpcb"
    gerber_dir = opt_path("gerber", jlc / "gerber")
    bom_csv = opt_path("bom", _pick_one(jlc / "production_files", "BOM-*.csv", f"BOM-{stem}") if jlc.exists() else None)
    cpl_csv = opt_path("cpl", _pick_one(jlc / "production_files", "CPL-*.csv", f"CPL-{stem}") if jlc.exists() else None)

    # 説明文（description: に直接書くか、README.md を自動で読む）
    desc = d.get("description") or ""
    readme = path.parent / "README.md"
    if not desc and readme.exists():
        desc = readme.read_text(encoding="utf-8")

    connectors: dict[str, dict[str, Any]] = {}
    for c in d.get("connectors") or []:
        if isinstance(c, dict) and c.get("ref"):
            connectors[str(c["ref"])] = c
        else:
            errors.append(f"{where}: connectors の各要素には ref が必要です")

    peripherals = d.get("peripherals") or []
    if not isinstance(peripherals, list):
        errors.append(f"{where}: peripherals はリストで書いてください")
        peripherals = []

    return Board(
        id=board_id,
        dir=rel_dir,
        name=str(d["name"]),
        status=status,
        category=category,
        summary=str(d.get("summary") or ""),
        revision=str(d.get("revision") or ""),
        mcu_part=str(mcu.get("part") or ""),
        mcu_ref=str(mcu.get("ref") or ""),
        tags=[str(t) for t in d.get("tags") or []],
        peripherals=peripherals,
        connectors=connectors,
        description=desc,
        sch=_rel(sch),
        pcb=_rel(pcb),
        gerber_dir=_rel(gerber_dir),
        bom_csv=_rel(bom_csv),
        cpl_csv=_rel(cpl_csv),
        last_updated=_git_last_updated(rel_dir),
    )


def _detect_system(directory: Path) -> str:
    if (directory / "platformio.ini").exists():
        return "platformio"
    cm = directory / "CMakeLists.txt"
    if cm.exists() and "pico_sdk" in cm.read_text(encoding="utf-8", errors="ignore"):
        return "pico-sdk"
    return ""


DEFAULT_FLASH = {"pico-sdk": "swd", "platformio": "platformio"}  # RP23 系基板は USB 未配線のため SWD


def _load_firmware(path: Path, cfg: dict[str, Any], boards: dict[str, Board],
                   errors: list[str], warnings: list[str]) -> Firmware | None:
    rel_dir = path.parent.relative_to(REPO_ROOT)
    where = (rel_dir / FIRMWARE_FILE).as_posix()
    d = _read_yaml(path)
    n_err = len(errors)

    fw_id = str(d.get("id") or path.parent.name)
    if not ID_RE.match(fw_id):
        errors.append(f"{where}: id '{fw_id}' に使えない文字があります（英数字と _ . - のみ）")
    for key in ("name", "status", "boards"):
        if not d.get(key):
            errors.append(f"{where}: 必須項目 '{key}' がありません")
    if len(errors) > n_err:
        return None
    if d["status"] not in (cfg.get("statuses") or {}):
        errors.append(f"{where}: status '{d['status']}' は不正です")

    build = d.get("build") or {}
    system = build.get("system") or _detect_system(path.parent)
    if system not in ("pico-sdk", "platformio"):
        errors.append(f"{where}: ビルド方式を判定できません（build.system に pico-sdk / platformio を指定）")

    variants: list[Variant] = []
    for v in build.get("variants") or []:
        if not isinstance(v, dict) or not v.get("name"):
            errors.append(f"{where}: build.variants の各要素には name が必要です")
            continue
        variants.append(Variant(
            name=str(v["name"]),
            slug=slugify(str(v.get("slug") or v["name"])),
            cmake_args=[str(a) for a in v.get("cmake_args") or []],
            pio_env=str(v.get("pio_env") or ""),
            description=str(v.get("description") or ""),
        ))
    if not variants:
        variants.append(Variant(name="default", slug="default",
                                cmake_args=[str(a) for a in build.get("cmake_args") or []],
                                pio_env=str(build.get("pio_env") or "")))
    common_args = [str(a) for a in build.get("cmake_args") or []]
    if build.get("variants") and common_args:
        for v in variants:
            v.cmake_args = common_args + v.cmake_args
    slugs = [v.slug for v in variants]
    if len(set(slugs)) != len(slugs):
        errors.append(f"{where}: バリアント名が重複しています")

    docs_spec = d.get("docs")
    if docs_spec is None:
        docs = [p for p in (path.parent / n for n in ("README.md", "PinAssign.md", "Manual.md")) if p.exists()]
    else:
        docs = []
        for name in docs_spec:
            p = path.parent / name
            if p.exists():
                docs.append(p)
            else:
                errors.append(f"{where}: docs '{name}' が見つかりません")

    fw = Firmware(
        id=fw_id,
        dir=rel_dir,
        name=str(d["name"]),
        status=str(d["status"]),
        summary=str(d.get("summary") or ""),
        system=system,
        variants=variants,
        docs=[p.relative_to(REPO_ROOT) for p in docs],
        flash=str((d.get("flash") or {}).get("method") or DEFAULT_FLASH.get(system, "")),
        last_updated=_git_last_updated(rel_dir),
    )

    for entry in d["boards"]:
        if isinstance(entry, str):
            entry = {"id": entry}
        bid = str(entry.get("id") or "")
        board = boards.get(bid)
        if not board:
            errors.append(f"{where}: 対応基板 '{bid}' の board.yml が見つかりません")
            continue
        revs = entry.get("revisions") or []
        if isinstance(revs, str):
            revs = [revs]
        link = FirmwareLink(firmware=fw, board=board, revisions=[str(r) for r in revs],
                            note=str(entry.get("note") or ""))
        fw.boards.append(link)
        board.firmware.append(link)
    return fw


def collect(strict: bool = True) -> Catalog:
    cfg = load_config()
    scan = cfg.get("scan") or {}
    exclude = scan.get("exclude") or []
    errors: list[str] = []
    warnings: list[str] = []

    boards: dict[str, Board] = {}
    for path in _find_meta(scan.get("boards") or [], BOARD_FILE, exclude):
        try:
            b = _load_board(path, cfg, errors, warnings)
        except MetadataError as e:
            errors.append(str(e))
            continue
        if not b:
            continue
        if b.id in boards:
            errors.append(f"基板 id '{b.id}' が重複しています: {boards[b.id].dir} と {b.dir}")
            continue
        boards[b.id] = b

    firmware: dict[str, Firmware] = {}
    for path in _find_meta(scan.get("firmware") or [], FIRMWARE_FILE, exclude):
        try:
            f = _load_firmware(path, cfg, boards, errors, warnings)
        except MetadataError as e:
            errors.append(str(e))
            continue
        if not f:
            continue
        if f.id in firmware:
            errors.append(f"FW id '{f.id}' が重複しています: {firmware[f.id].dir} と {f.dir}")
            continue
        firmware[f.id] = f

    if errors and strict:
        raise MetadataError("\n".join(errors))
    warnings.extend(errors)

    cat_order = list((cfg.get("categories") or {}).keys())
    status_order = list((cfg.get("statuses") or {}).keys())

    def board_key(b: Board):
        return (status_order.index(b.status) if b.status in status_order else 99,
                cat_order.index(b.category) if b.category in cat_order else 99, b.id.lower())

    return Catalog(
        config=cfg,
        boards=sorted(boards.values(), key=board_key),
        firmware=sorted(firmware.values(), key=lambda f: (
            status_order.index(f.status) if f.status in status_order else 99, f.id.lower())),
        warnings=warnings,
    )
