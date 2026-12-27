# lcsc2kicad

JLCPCB Parts Library / LCSC の部品番号（`C2040` など）から、KiCad の
**シンボル・フットプリント・3Dモデル（STEP/WRL）** を生成してライブラリに追加するツールです。

変換には [easyeda2kicad](https://github.com/uPesy/easyeda2kicad.py) を使っています。
部品データの出典は JLCEDA/EasyEDA 公式ライブラリ（<https://lceda.cn/> / <https://easyeda.com>）です。

## 必要なもの

- [uv](https://docs.astral.sh/uv/)（`brew install uv`）
  - 依存パッケージ（easyeda2kicad）と Python は初回実行時に自動で用意されます。

## GUI で使う

```bash
uv run Tools/lcsc2kicad/lcsc2kicad_gui.py
```

macOS なら Finder で `lcsc2kicad_gui.command` をダブルクリックしても起動できます。

1. 左の欄に LCSC番号を入力します。JLCPCB / LCSC の URL や BOM の中身をそのまま貼っても、`C+数字` を自動で拾います（「ファイル読込…」で BOM CSV も読めます）。
2. 必要なら「登録先プロジェクト」に KiCad プロジェクトのフォルダを指定します（lib-table に自動登録）。
3. 「取り込み」を押すと、結果の表に部品ごとの成功・既存・失敗が表示されます。
4. 結果の行を選ぶと、シンボルとフットプリントのプレビューが表示されます（KiCad の `kicad-cli` を使用）。ダブルクリックで JLCPCB の部品ページを開きます。

出力フォルダなどの設定は `~/.config/lcsc2kicad/gui.json` に保存され、次回起動時に復元されます。

## コマンドラインで使う

リポジトリのルートで実行します。

```bash
# 部品を追加（既定の出力先: download_lib/JLCPCB）
uv run Tools/lcsc2kicad/lcsc2kicad.py C2040 C25804

# JLCPCB / LCSC の商品ページURLをそのまま貼っても OK
uv run Tools/lcsc2kicad/lcsc2kicad.py https://jlcpcb.com/partdetails/C16581

# BOM（CSV/txt）に含まれる LCSC番号をまとめて取り込み、プロジェクトにライブラリ登録
uv run Tools/lcsc2kicad/lcsc2kicad.py -f bom.csv --project RP_Board/RP23_VNH7070AY
```

### 出力

```
download_lib/JLCPCB/
├── JLCPCB.kicad_sym      シンボル（全部品が1ファイルに追記される）
├── JLCPCB.pretty/        フットプリント (*.kicad_mod)
└── JLCPCB.3dshapes/      3Dモデル (*.step, *.wrl)
```

- シンボルには `Footprint`（`JLCPCB:<名前>`）、`Datasheet`、`Manufacturer`、`MPN`、`LCSC Part` が入ります。
- フットプリントの3Dモデルは `../JLCPCB.3dshapes/xxx.step`（`.pretty` からの相対パス）で設定されます。
  KiCad はフットプリントライブラリの場所を基準に解決するため、PC やプロジェクトの場所が違っても3D表示されます。
- すでにライブラリにある部品は `SKIP` になります。データを取り直すには `--overwrite` を付けてください。

### KiCad への登録

`--project <プロジェクトディレクトリ>` を付けると、そのプロジェクトの `sym-lib-table` / `fp-lib-table` に
`JLCPCB` ライブラリが `${KIPRJMOD}` からの相対パスで登録されます（KiCad 全体の設定は変更しません）。
KiCad を開いている場合は、プロジェクトを開き直すと反映されます。

手動で登録する場合は、KiCad の「設定 → シンボルライブラリーの管理 / フットプリントライブラリーの管理」で
`download_lib/JLCPCB/JLCPCB.kicad_sym` と `download_lib/JLCPCB/JLCPCB.pretty` を追加してください。

### オプション

| オプション | 説明 |
|---|---|
| `-f, --file FILE` | LCSC番号を含むファイル（BOM CSV など）。複数指定可 |
| `-o, --out DIR` | 出力ディレクトリ（既定 `download_lib/JLCPCB`） |
| `-n, --lib-name NAME` | ライブラリ名（既定は出力ディレクトリ名） |
| `--project DIR` | プロジェクトの lib-table に自動登録 |
| `--overwrite` | 既存の部品を上書き |
| `--no-3d` | 3Dモデルを取得しない |
| `--model-path` | 3Dパス形式：`relative`（既定）/ `project`（`${KIPRJMOD}`基準）/ `var`（`${JLCPCB_LIB}`）/ `absolute` |
| `--prefer step\|wrl` | フットプリントに設定する3D形式（既定 `step`） |

## 注意

- 生成されるシンボル・フットプリントは EasyEDA のデータを自動変換したものです。
  発注前には、データシートと照らしてピン配置・パッド寸法・1番ピンの位置を必ず確認してください。
- easyeda2kicad が出力するファイルは古いフォーマットです。KiCad で編集・保存すると、新しいフォーマットに自動で更新されます。
