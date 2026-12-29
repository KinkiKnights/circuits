"""kicad-cli を使って基板ごとの生成物を作る。

出力先: site/_build/boards/<board id>/
  schematic.pdf   回路図（全シート）
  netlist.xml     ネットリスト（ピン表・BOM の元データ）
  top.png         3D レンダ（表）
  bottom.png      3D レンダ（裏）
  gerber/         ガーバー（jlcpcb/gerber が無い基板のみ生成）
  status.json     各生成物の成否

kicad-cli のコマンドは環境変数 KICAD_CLI で差し替えられます。
kicad-cli が PATH に無く docker がある場合は site/scripts/kicad-cli-docker.sh を使います。
"""
from __future__ import annotations

import json
import os
import shlex
import shutil
import subprocess
import time
from pathlib import Path

from .collect import Board, Catalog
from .paths import BUILD_DIR, REPO_ROOT, SITE_DIR


def kicad_cli_command() -> list[str]:
    env = os.environ.get("KICAD_CLI")
    if env:
        return shlex.split(env)
    if shutil.which("kicad-cli"):
        return ["kicad-cli"]
    if shutil.which("docker"):
        return [str(SITE_DIR / "scripts" / "kicad-cli-docker.sh")]
    raise SystemExit("kicad-cli が見つかりません。KiCad 10 をインストールするか docker を用意してください。")


def _run(cli: list[str], args: list[str], log: list[str]) -> bool:
    cmd = cli + args
    log.append("$ kicad-cli " + " ".join(shlex.quote(a) for a in args))
    p = subprocess.run(cmd, cwd=REPO_ROOT, capture_output=True, text=True)
    out = (p.stdout + p.stderr).strip()
    if out:
        log.append(out[-2000:])
    return p.returncode == 0


def board_build_dir(board: Board) -> Path:
    return BUILD_DIR / "boards" / board.id


def export_board(board: Board, cfg: dict, cli: list[str]) -> dict:
    out = board_build_dir(board)
    if out.exists():
        shutil.rmtree(out)
    out.mkdir(parents=True)
    os.chmod(out, 0o777)  # docker 内の別ユーザーからも書けるように
    log: list[str] = []
    status: dict[str, bool] = {}
    t0 = time.time()

    render = (cfg.get("kicad") or {}).get("render") or {}
    w, h = str(render.get("width", 1600)), str(render.get("height", 1200))
    quality = str(render.get("quality", "basic"))

    if board.sch:
        sch = str(REPO_ROOT / board.sch)
        status["schematic"] = _run(cli, ["sch", "export", "pdf", "-o", str(out / "schematic.pdf"), sch], log)
        status["netlist"] = _run(cli, ["sch", "export", "netlist", "--format", "kicadxml",
                                       "-o", str(out / "netlist.xml"), sch], log)
    if board.pcb:
        pcb = str(REPO_ROOT / board.pcb)
        for side in ("top", "bottom"):
            status[f"render_{side}"] = _run(cli, [
                "pcb", "render", "--side", side, "--background", "transparent",
                "--quality", quality, "-w", w, "-h", h, "-o", str(out / f"{side}.png"), pcb], log)
        if not board.gerber_dir:
            gdir = out / "gerber"
            gdir.mkdir()
            os.chmod(gdir, 0o777)
            ok = _run(cli, ["pcb", "export", "gerbers", "--board-plot-params", "-o", str(gdir) + "/", pcb], log)
            ok = _run(cli, ["pcb", "export", "drill", "-o", str(gdir) + "/", pcb], log) and ok
            status["gerber"] = ok

    # 失敗した生成物の残骸を消す
    for name, ok in status.items():
        if not ok:
            for f in {"schematic": ["schematic.pdf"], "netlist": ["netlist.xml"],
                      "render_top": ["top.png"], "render_bottom": ["bottom.png"]}.get(name, []):
                (out / f).unlink(missing_ok=True)

    result = {"board": board.id, "status": status, "seconds": round(time.time() - t0, 1)}
    (out / "status.json").write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding="utf-8")
    (out / "kicad.log").write_text("\n".join(log), encoding="utf-8")
    return result


def export_all(catalog: Catalog, board_ids: list[str] | None = None) -> int:
    cli = kicad_cli_command()
    failed = 0
    for b in catalog.boards:
        if board_ids and b.id not in board_ids:
            continue
        r = export_board(b, catalog.config, cli)
        bad = [k for k, v in r["status"].items() if not v]
        mark = "NG" if bad else "OK"
        print(f"[kicad] {mark} {b.id} ({r['seconds']}s)" + (f"  失敗: {', '.join(bad)}" if bad else ""))
        if bad:
            failed += 1
            print("        詳細: " + str((board_build_dir(b) / "kicad.log").relative_to(REPO_ROOT)))
    return failed
