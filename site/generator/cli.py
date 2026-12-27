"""コマンドライン。"""
from __future__ import annotations

import argparse
import json
import sys

from .collect import MetadataError, collect


def _catalog(strict: bool = True):
    try:
        return collect(strict=strict)
    except MetadataError as e:
        print("メタデータにエラーがあります:\n" + str(e), file=sys.stderr)
        raise SystemExit(1)


def cmd_check(args) -> int:
    cat = _catalog()
    for w in cat.warnings:
        print(f"警告: {w}")
    print(f"基板 {len(cat.boards)} 件 / FW {len(cat.firmware)} 件")
    for b in cat.boards:
        fws = ", ".join(l.firmware.id for l in b.firmware) or "-"
        print(f"  [{b.status}] {b.id:<24} {b.dir.as_posix():<36} FW: {fws}")
    return 0


def cmd_matrix(args) -> int:
    from .firmware import matrix
    print(json.dumps(matrix(_catalog()), ensure_ascii=False))
    return 0


def cmd_kicad(args) -> int:
    from .kicad import export_all
    failed = export_all(_catalog(), args.board)
    return 1 if failed and args.strict else 0


def cmd_firmware(args) -> int:
    from .firmware import build
    cat = _catalog()
    targets = []
    if args.fw:
        fw = cat.fw(args.fw)
        if not fw:
            print(f"FW '{args.fw}' が見つかりません", file=sys.stderr)
            return 1
        targets = [(fw.id, v.slug) for v in fw.variants if not args.variant or v.slug == args.variant]
        if not targets:
            print(f"バリアント '{args.variant}' が見つかりません", file=sys.stderr)
            return 1
    else:
        targets = [(f.id, v.slug) for f in cat.firmware for v in f.variants]
    ok = all([build(cat, fid, vs, version=args.version) for fid, vs in targets])
    return 0 if ok else 1


def cmd_release_plan(args) -> int:
    from .releases import ReleaseError, release_plan
    try:
        plan = release_plan(_catalog(), args.tag)
    except ReleaseError as e:
        print(f"::error::{e}", file=sys.stderr)
        return 1
    # GITHUB_OUTPUT にそのまま追記できる key=value 形式
    for k, v in plan.items():
        print(f"{k}={v}")
    return 0


def cmd_release_package(args) -> int:
    from pathlib import Path
    from .releases import ReleaseError, package
    try:
        package(_catalog(), args.tag, Path(args.out).resolve())
    except ReleaseError as e:
        print(f"::error::{e}", file=sys.stderr)
        return 1
    return 0


def cmd_releases(args) -> int:
    from .releases import fetch
    return fetch(_catalog())


def cmd_render(args) -> int:
    from .paths import OUT_DIR
    from .render import render_site
    cat = _catalog()
    r = render_site(cat)
    for w in cat.warnings:
        print(f"警告: {w}")
    print(f"[render] {OUT_DIR} に出力しました（基板 {len(cat.boards)} / FW {len(cat.firmware)}）")
    return 0


def cmd_all(args) -> int:
    rc = cmd_kicad(argparse.Namespace(board=None, strict=False))
    args.fw, args.variant, args.version = None, None, None
    rc |= cmd_firmware(args)
    rc |= cmd_render(args)
    return rc


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(prog="site/build.py", description="基板・FW リリースサイト生成")
    sub = ap.add_subparsers(dest="cmd", required=True)
    sub.add_parser("check", help="board.yml / firmware.yml を検証").set_defaults(func=cmd_check)
    sub.add_parser("matrix", help="FW ビルドマトリクスを JSON で出力").set_defaults(func=cmd_matrix)
    p = sub.add_parser("kicad", help="KiCad から生成物を作る")
    p.add_argument("--board", action="append", help="対象の基板 id（複数指定可）")
    p.add_argument("--strict", action="store_true", help="失敗があれば終了コード 1")
    p.set_defaults(func=cmd_kicad)
    p = sub.add_parser("firmware", help="FW をビルド")
    p.add_argument("--fw", help="FW id（省略時は全部）")
    p.add_argument("--variant", help="バリアント（省略時は全部）")
    p.add_argument("--version", help="埋め込む版数（省略時は dev-<コミット>）")
    p.set_defaults(func=cmd_firmware)
    p = sub.add_parser("release-plan", help="リリースタグを検証し、ワークフロー用の情報を出力")
    p.add_argument("--tag", required=True, help="fw/<FW id>/v<版数> または hw/<基板 id>/<リビジョン>")
    p.set_defaults(func=cmd_release_plan)
    p = sub.add_parser("release-package", help="GitHub Release に添付するファイルをまとめる")
    p.add_argument("--tag", required=True)
    p.add_argument("--out", default="dist", help="出力先（既定 dist/。リリースノートはその親に出力）")
    p.set_defaults(func=cmd_release_package)
    sub.add_parser("releases", help="保持ルールに合う GitHub Release を取得（サイト生成前に実行）").set_defaults(func=cmd_releases)
    sub.add_parser("render", help="HTML を出力").set_defaults(func=cmd_render)
    sub.add_parser("all", help="kicad → firmware → render をまとめて実行").set_defaults(func=cmd_all)
    args = ap.parse_args(argv)
    return args.func(args)
