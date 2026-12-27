#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.10"
# dependencies = ["easyeda2kicad>=1.0.1"]
# ///
"""lcsc2kicad の GUI 版。

LCSC番号 (JLCPCB/LCSC の URL や BOM の貼り付けも可) を入力して「取り込み」を押すと、
KiCad のシンボル・フットプリント・3Dモデルを生成してライブラリに追加する。
KiCad (kicad-cli) が入っていれば、結果の行を選ぶとシンボル/フットプリントをプレビューできる。

起動:
    uv run Tools/lcsc2kicad/lcsc2kicad_gui.py
"""

from __future__ import annotations

import json
import queue
import re
import shutil
import subprocess
import sys
import tempfile
import threading
import webbrowser
from pathlib import Path

import tkinter as tk
from tkinter import filedialog, messagebox, ttk

sys.path.insert(0, str(Path(__file__).resolve().parent))
import lcsc2kicad as core  # noqa: E402

CONFIG_PATH = Path.home() / ".config" / "lcsc2kicad" / "gui.json"
KICAD_CLI_CANDIDATES = [
    "/Applications/KiCad/KiCad.app/Contents/MacOS/kicad-cli",
    r"C:\Program Files\KiCad\10.0\bin\kicad-cli.exe",
    r"C:\Program Files\KiCad\9.0\bin\kicad-cli.exe",
    r"C:\Program Files\KiCad\8.0\bin\kicad-cli.exe",
]


def find_kicad_cli() -> str | None:
    found = shutil.which("kicad-cli")
    if found:
        return found
    return next((c for c in KICAD_CLI_CANDIDATES if Path(c).exists()), None)


def open_path(path: Path) -> None:
    if sys.platform == "darwin":
        subprocess.Popen(["open", str(path)])
    elif sys.platform.startswith("win"):
        subprocess.Popen(["explorer", str(path)])
    else:
        subprocess.Popen(["xdg-open", str(path)])


class App(tk.Tk):
    COLS = ("lcsc", "status", "symbol", "footprint", "model")

    def __init__(self) -> None:
        super().__init__()
        self.title("LCSC → KiCad ライブラリ生成")
        self.geometry("1100x760")
        self.minsize(900, 600)

        self.q: queue.Queue = queue.Queue()
        self.worker: threading.Thread | None = None
        self.rows: dict[str, dict] = {}
        self.kicad_cli = find_kicad_cli()
        self.preview_dir = Path(tempfile.mkdtemp(prefix="lcsc2kicad_"))
        self.preview_images: list[tk.PhotoImage] = []

        cfg = self._load_config()
        self.var_out = tk.StringVar(value=cfg.get("out", str(core.DEFAULT_OUT)))
        self.var_lib = tk.StringVar(value=cfg.get("lib", ""))
        self.var_project = tk.StringVar(value=cfg.get("project", ""))
        self.var_3d = tk.BooleanVar(value=cfg.get("with_3d", True))
        self.var_overwrite = tk.BooleanVar(value=False)
        self.var_prefer = tk.StringVar(value=cfg.get("prefer", "step"))
        self.var_count = tk.StringVar(value="検出: 0 件")
        self.var_status = tk.StringVar(value="LCSC番号を入力して「取り込み」を押してください")

        self._build()
        self.protocol("WM_DELETE_WINDOW", self._on_close)
        self.after(100, self._poll_queue)

    # ---------- UI ----------
    def _build(self) -> None:
        pad = {"padx": 6, "pady": 4}
        root = ttk.Frame(self, padding=8)
        root.pack(fill="both", expand=True)
        root.columnconfigure(0, weight=1)
        root.columnconfigure(1, weight=2)
        root.rowconfigure(1, weight=1)

        # --- 入力 ---
        inp = ttk.LabelFrame(root, text="LCSC番号（URL・BOMの貼り付けも可）", padding=6)
        inp.grid(row=0, column=0, rowspan=2, sticky="nsew", **pad)
        inp.rowconfigure(0, weight=1)
        inp.columnconfigure(0, weight=1)
        self.txt_ids = tk.Text(inp, width=28, height=10, undo=True, font=("Menlo", 12))
        self.txt_ids.grid(row=0, column=0, columnspan=3, sticky="nsew")
        self.txt_ids.bind("<<Modified>>", self._on_ids_modified)
        ttk.Label(inp, textvariable=self.var_count).grid(row=1, column=0, sticky="w", pady=(4, 0))
        ttk.Button(inp, text="ファイル読込…", command=self._load_file).grid(row=1, column=1, pady=(4, 0))
        ttk.Button(inp, text="クリア", command=lambda: self.txt_ids.delete("1.0", "end")).grid(row=1, column=2, pady=(4, 0))

        # --- 設定 ---
        st = ttk.LabelFrame(root, text="設定", padding=6)
        st.grid(row=0, column=1, sticky="nsew", **pad)
        st.columnconfigure(1, weight=1)

        ttk.Label(st, text="出力フォルダ").grid(row=0, column=0, sticky="w")
        ttk.Entry(st, textvariable=self.var_out).grid(row=0, column=1, sticky="ew", padx=4)
        ttk.Button(st, text="参照…", command=self._browse_out).grid(row=0, column=2)

        ttk.Label(st, text="ライブラリ名").grid(row=1, column=0, sticky="w")
        ttk.Entry(st, textvariable=self.var_lib, width=20).grid(row=1, column=1, sticky="w", padx=4)
        ttk.Label(st, text="空欄なら出力フォルダ名", foreground="gray").grid(row=1, column=1, sticky="e")

        ttk.Label(st, text="登録先プロジェクト").grid(row=2, column=0, sticky="w")
        ttk.Entry(st, textvariable=self.var_project).grid(row=2, column=1, sticky="ew", padx=4)
        pbtn = ttk.Frame(st)
        pbtn.grid(row=2, column=2)
        ttk.Button(pbtn, text="参照…", command=self._browse_project).pack(side="left")
        ttk.Button(pbtn, text="×", width=2, command=lambda: self.var_project.set("")).pack(side="left")
        ttk.Label(st, text="指定すると sym-lib-table / fp-lib-table に自動登録（空欄なら登録しない）",
                  foreground="gray").grid(row=3, column=1, columnspan=2, sticky="w", padx=4)

        opt = ttk.Frame(st)
        opt.grid(row=4, column=0, columnspan=3, sticky="w", pady=(6, 0))
        ttk.Checkbutton(opt, text="3Dモデルも取得", variable=self.var_3d).pack(side="left")
        ttk.Label(opt, text="  形式").pack(side="left")
        ttk.Combobox(opt, textvariable=self.var_prefer, values=("step", "wrl"), width=6,
                     state="readonly").pack(side="left", padx=4)
        ttk.Checkbutton(opt, text="既存の部品を上書き", variable=self.var_overwrite).pack(side="left", padx=(16, 0))

        run = ttk.Frame(st)
        run.grid(row=5, column=0, columnspan=3, sticky="ew", pady=(8, 0))
        run.columnconfigure(1, weight=1)
        self.btn_run = ttk.Button(run, text="取り込み", command=self._start)
        self.btn_run.grid(row=0, column=0)
        self.progress = ttk.Progressbar(run, mode="determinate")
        self.progress.grid(row=0, column=1, sticky="ew", padx=8)
        ttk.Button(run, text="出力フォルダを開く", command=self._open_out).grid(row=0, column=2)

        # --- 結果 + プレビュー ---
        res = ttk.Frame(root)
        res.grid(row=1, column=1, sticky="nsew", **pad)
        res.columnconfigure(0, weight=1)
        res.rowconfigure(0, weight=1)
        res.rowconfigure(1, weight=1)

        tv_frame = ttk.LabelFrame(res, text="結果（ダブルクリックで JLCPCB の部品ページを開く）", padding=4)
        tv_frame.grid(row=0, column=0, sticky="nsew")
        tv_frame.columnconfigure(0, weight=1)
        tv_frame.rowconfigure(0, weight=1)
        self.tv = ttk.Treeview(tv_frame, columns=self.COLS, show="headings", height=8)
        for c, label, w in zip(self.COLS, ("LCSC", "状態", "シンボル", "フットプリント", "3Dモデル"),
                               (80, 60, 160, 220, 200)):
            self.tv.heading(c, text=label)
            self.tv.column(c, width=w, anchor="w", stretch=c != "lcsc" and c != "status")
        self.tv.tag_configure("OK", foreground="#1a7f37")
        self.tv.tag_configure("SKIP", foreground="#9a6700")
        self.tv.tag_configure("NG", foreground="#cf222e")
        self.tv.tag_configure("WAIT", foreground="gray")
        sb = ttk.Scrollbar(tv_frame, orient="vertical", command=self.tv.yview)
        self.tv.configure(yscrollcommand=sb.set)
        self.tv.grid(row=0, column=0, sticky="nsew")
        sb.grid(row=0, column=1, sticky="ns")
        self.tv.bind("<<TreeviewSelect>>", self._on_select)
        self.tv.bind("<Double-1>", self._on_double)

        pv = ttk.LabelFrame(res, text="プレビュー" + ("" if self.kicad_cli else "（kicad-cli が見つからないため無効）"),
                            padding=4)
        pv.grid(row=1, column=0, sticky="nsew", pady=(6, 0))
        pv.columnconfigure(0, weight=1)
        pv.columnconfigure(1, weight=1)
        pv.rowconfigure(1, weight=1)
        ttk.Label(pv, text="シンボル").grid(row=0, column=0)
        ttk.Label(pv, text="フットプリント").grid(row=0, column=1)
        self.cv_sym = tk.Canvas(pv, bg="white", highlightthickness=0)
        self.cv_fp = tk.Canvas(pv, bg="#001023", highlightthickness=0)
        self.cv_sym.grid(row=1, column=0, sticky="nsew", padx=(0, 3))
        self.cv_fp.grid(row=1, column=1, sticky="nsew", padx=(3, 0))

        # --- ログ ---
        lg = ttk.LabelFrame(root, text="ログ", padding=4)
        lg.grid(row=2, column=0, columnspan=2, sticky="nsew", **pad)
        lg.columnconfigure(0, weight=1)
        self.txt_log = tk.Text(lg, height=8, state="disabled", font=("Menlo", 11))
        lsb = ttk.Scrollbar(lg, orient="vertical", command=self.txt_log.yview)
        self.txt_log.configure(yscrollcommand=lsb.set)
        self.txt_log.grid(row=0, column=0, sticky="nsew")
        lsb.grid(row=0, column=1, sticky="ns")

        ttk.Label(root, textvariable=self.var_status).grid(row=3, column=0, columnspan=2, sticky="w", padx=6)
        ttk.Label(root, text="出典: JLCEDA/EasyEDA 公式ライブラリ（lceda.cn / easyeda.com）",
                  foreground="gray").grid(row=3, column=1, sticky="e", padx=6)

    # ---------- 入力 ----------
    def _ids(self) -> list[str]:
        return core.parse_ids(self.txt_ids.get("1.0", "end"))

    def _on_ids_modified(self, _e=None) -> None:
        self.txt_ids.edit_modified(False)
        self.var_count.set(f"検出: {len(self._ids())} 件")

    def _load_file(self) -> None:
        f = filedialog.askopenfilename(title="LCSC番号を含むファイル",
                                       filetypes=[("BOM / テキスト", "*.csv *.txt *.tsv"), ("すべて", "*")])
        if not f:
            return
        text = Path(f).read_text(encoding="utf-8", errors="ignore")
        ids = core.parse_ids(text)
        if not ids:
            messagebox.showwarning("読込", "ファイルに LCSC番号（C+数字）が見つかりませんでした")
            return
        cur = self.txt_ids.get("1.0", "end").strip()
        self.txt_ids.insert("end", ("\n" if cur else "") + "\n".join(ids))

    def _browse_out(self) -> None:
        d = filedialog.askdirectory(title="出力フォルダ", initialdir=self.var_out.get() or str(core.REPO_ROOT))
        if d:
            self.var_out.set(d)

    def _browse_project(self) -> None:
        d = filedialog.askdirectory(title="KiCad プロジェクトのフォルダ", initialdir=self.var_project.get() or str(core.REPO_ROOT))
        if not d:
            return
        if not list(Path(d).glob("*.kicad_pro")):
            if not messagebox.askyesno("確認", "このフォルダに .kicad_pro がありません。登録先にしますか？"):
                return
        self.var_project.set(d)

    def _open_out(self) -> None:
        p = Path(self.var_out.get())
        if p.exists():
            open_path(p)
        else:
            messagebox.showinfo("出力フォルダ", "まだ作成されていません")

    # ---------- 実行 ----------
    def _start(self) -> None:
        if self.worker and self.worker.is_alive():
            return
        ids = self._ids()
        if not ids:
            messagebox.showwarning("取り込み", "LCSC番号（例: C2040）を入力してください")
            return
        out = self.var_out.get().strip()
        if not out:
            messagebox.showwarning("取り込み", "出力フォルダを指定してください")
            return
        project = self.var_project.get().strip() or None
        if project and not Path(project).is_dir():
            messagebox.showerror("取り込み", f"プロジェクトフォルダが見つかりません:\n{project}")
            return
        self._save_config()

        for lcsc in ids:
            if lcsc in self.rows:
                self.tv.delete(self.rows[lcsc]["iid"])
            iid = self.tv.insert("", "end", values=(lcsc, "待機", "", "", ""), tags=("WAIT",))
            self.rows[lcsc] = {"iid": iid}
        self.progress.configure(maximum=len(ids), value=0)
        self.btn_run.configure(state="disabled")
        self.var_status.set(f"取り込み中… (0/{len(ids)})")

        kwargs = dict(lib=self.var_lib.get().strip() or None, project=project,
                      overwrite=self.var_overwrite.get(), no_3d=not self.var_3d.get(),
                      model_path="relative", prefer=self.var_prefer.get())
        self.worker = threading.Thread(target=self._run, args=(ids, Path(out), kwargs), daemon=True)
        self.worker.start()

    def _run(self, ids: list[str], out: Path, kwargs: dict) -> None:
        try:
            res = core.convert(ids, out, log=lambda s: self.q.put(("log", s)),
                               on_result=lambda l, st, info: self.q.put(("result", l, st, info)), **kwargs)
            self.q.put(("done", res))
        except Exception as e:  # noqa: BLE001
            self.q.put(("error", str(e)))

    def _poll_queue(self) -> None:
        try:
            while True:
                msg = self.q.get_nowait()
                kind = msg[0]
                if kind == "log":
                    self._log(msg[1])
                elif kind == "result":
                    _, lcsc, status, info = msg
                    row = self.rows.setdefault(lcsc, {})
                    row.update(info=info, status=status)
                    label = {"OK": "成功", "SKIP": "既存", "NG": "失敗"}[status]
                    self.tv.item(row["iid"], values=(lcsc, label, info.get("symbol", ""),
                                                      info.get("footprint", ""), info.get("model", "")),
                                 tags=(status,))
                    self.progress.step(1)
                    done = int(self.progress["value"])
                    self.var_status.set(f"取り込み中… ({done}/{int(self.progress['maximum'])})")
                elif kind == "done":
                    r = msg[1]
                    self.btn_run.configure(state="normal")
                    self.var_status.set(f"完了: 成功 {len(r['ok'])} / 既存 {len(r['skip'])} / 失敗 {len(r['ng'])}")
                    if r["ng"]:
                        messagebox.showwarning("取り込み", "取得できなかった部品があります:\n" + " ".join(r["ng"]))
                elif kind == "error":
                    self.btn_run.configure(state="normal")
                    self.var_status.set("エラー")
                    self._log(f"エラー: {msg[1]}")
                    messagebox.showerror("エラー", msg[1])
                elif kind == "preview":
                    self._show_preview(*msg[1:])
        except queue.Empty:
            pass
        self.after(100, self._poll_queue)

    def _log(self, s: str) -> None:
        self.txt_log.configure(state="normal")
        self.txt_log.insert("end", s + "\n")
        self.txt_log.see("end")
        self.txt_log.configure(state="disabled")

    # ---------- 結果操作 ----------
    def _selected_lcsc(self) -> str | None:
        sel = self.tv.selection()
        return self.tv.item(sel[0], "values")[0] if sel else None

    def _on_double(self, _e=None) -> None:
        lcsc = self._selected_lcsc()
        if lcsc:
            webbrowser.open(f"https://jlcpcb.com/partdetails/{lcsc}")

    def _on_select(self, _e=None) -> None:
        lcsc = self._selected_lcsc()
        if not lcsc or not self.kicad_cli:
            return
        info = self.rows.get(lcsc, {}).get("info") or {}
        sym, fp = info.get("symbol"), info.get("footprint")
        if not (sym or fp):
            return
        out = Path(self.var_out.get()).resolve()
        lib = self.var_lib.get().strip() or out.name
        threading.Thread(target=self._render_preview, args=(lcsc, out, lib, sym, fp), daemon=True).start()

    def _render_preview(self, lcsc: str, out: Path, lib: str, sym: str | None, fp: str | None) -> None:
        d = self.preview_dir / lcsc
        shutil.rmtree(d, ignore_errors=True)
        d.mkdir(parents=True)
        sym_svg = fp_svg = None
        if sym:
            subprocess.run([self.kicad_cli, "sym", "export", "svg", str(out / f"{lib}.kicad_sym"),
                            "--symbol", sym, "-o", str(d)], capture_output=True)
            sym_svg = next(iter(sorted(d.glob("*_unit1.svg"))), None) or next(iter(sorted(d.glob("*.svg"))), None)
        if fp:
            fpd = d / "fp"
            fpd.mkdir()
            subprocess.run([self.kicad_cli, "fp", "export", "svg", str(out / f"{lib}.pretty"), "--fp", fp,
                            "-o", str(fpd)], capture_output=True)
            fp_svg = next(iter(fpd.glob("*.svg")), None)
        self.q.put(("preview", lcsc, sym_svg, fp_svg))

    def _show_preview(self, lcsc: str, sym_svg: Path | None, fp_svg: Path | None) -> None:
        if self._selected_lcsc() != lcsc:
            return
        self.preview_images.clear()
        for cv, svg in ((self.cv_sym, sym_svg), (self.cv_fp, fp_svg)):
            cv.delete("all")
            w, h = max(cv.winfo_width(), 50), max(cv.winfo_height(), 50)
            if not svg:
                cv.create_text(w / 2, h / 2, text="（なし）", fill="gray")
                continue
            try:
                img = self._load_svg(svg, w - 16, h - 16)
            except tk.TclError as e:
                cv.create_text(w / 2, h / 2, text=f"表示できません: {e}", fill="gray", width=w - 20)
                continue
            self.preview_images.append(img)
            cv.create_image(w / 2, h / 2, image=img)

    @staticmethod
    def _load_svg(svg: Path, max_w: int, max_h: int) -> tk.PhotoImage:
        text = svg.read_text(encoding="utf-8", errors="ignore")
        m = re.search(r'viewBox="[\d.\-]+ [\d.\-]+ ([\d.]+) ([\d.]+)"', text)
        aspect = float(m.group(1)) / float(m.group(2)) if m else 1.0
        if max_w / max_h < aspect:
            fmt = f"svg -scaletowidth {max_w}"
        else:
            fmt = f"svg -scaletoheight {max_h}"
        return tk.PhotoImage(file=str(svg), format=fmt)

    # ---------- 設定保存 ----------
    def _load_config(self) -> dict:
        try:
            return json.loads(CONFIG_PATH.read_text(encoding="utf-8"))
        except (OSError, ValueError):
            return {}

    def _save_config(self) -> None:
        try:
            CONFIG_PATH.parent.mkdir(parents=True, exist_ok=True)
            CONFIG_PATH.write_text(json.dumps({
                "out": self.var_out.get(), "lib": self.var_lib.get(), "project": self.var_project.get(),
                "with_3d": self.var_3d.get(), "prefer": self.var_prefer.get(),
            }, ensure_ascii=False, indent=2), encoding="utf-8")
        except OSError:
            pass

    def _on_close(self) -> None:
        self._save_config()
        shutil.rmtree(self.preview_dir, ignore_errors=True)
        self.destroy()


def main() -> None:
    App().mainloop()


if __name__ == "__main__":
    main()
