# リリースサイト

基板とファームウェア（FW）の情報を、このリポジトリの KiCad データ・FW ソースと
小さな YAML ファイルから自動生成し、GitHub Pages で公開する仕組みです。

- 基板ごとに **回路図 PDF の閲覧**、**ペリフェラル・ピン割り当て**、**コネクタのピン配置**、
  **部品表**、**製造データ（ガーバー / BOM / CPL）のダウンロード** ができます
- 基板と FW を紐づけ、**対応 FW をビルド済みバイナリ（.uf2 など）でダウンロード** できます
- master に push すると GitHub Actions が自動でビルドしてサイトを更新します

## 仕組み

```
board.yml / firmware.yml ─┐
KiCad (.kicad_sch/.kicad_pcb) ─┼─▶ GitHub Actions ─▶ site/_site ─▶ GitHub Pages
FW ソース (pico-sdk / PlatformIO) ─┘
```

| ジョブ | 内容 |
|---|---|
| メタデータ検証 | board.yml / firmware.yml の書式・紐づけを検証 |
| KiCad 生成物 | `kicad-cli`（公式 Docker イメージ `kicad/kicad:9.0`）で回路図 PDF・3D レンダ・ネットリストを生成 |
| FW ビルド | firmware.yml ごと・バリアントごとに並列ビルド（.uf2 / .elf / .bin / .hex と SHA256） |
| サイト生成 | 上記をまとめて HTML を生成。ネットリストから MCU のピン表・コネクタ・BOM を自動作成 |
| デプロイ | master のときだけ GitHub Pages に公開。PR ではビルド確認とプレビュー用アーティファクトのみ |

## 基板を掲載する（board.yml）

基板ディレクトリ（`.kicad_pro` がある場所）に `board.yml` を置くと掲載されます。
**必須は `name` / `status` / `category` の 3 つだけ** です。

```yaml
name: RP2350 最小構成基板 V4      # 必須: 表示名
status: active                    # 必須: active（現役）/ deprecated（非推奨）/ archived（アーカイブ）
category: mcu                     # 必須: site/config.yml の categories のキー
revision: V4.0
mcu: { part: RP2350B, ref: U1 }   # ref を書くとそのシンボルのピン表を出す（省略時は自動検出）
summary: 一覧に出る短い説明
tags: [CAN, MCP25625, I2C]

# 以下は任意
peripherals:                      # 人が整理したペリフェラル概要（カードで表示）
  - name: CAN
    ic: MCP25625
    bus: SPI1
    note: J2 / J4 に CAN_H / CAN_L
    pins: { SCK: GPIO30, MOSI: GPIO31, MISO: GPIO28, CS: GPIO29, INT: GPIO33 }
connectors:                       # コネクタに名前・注記を付ける（ピンとネットは自動）
  - { ref: J2, name: CAN }
  - { ref: J4, name: 電源入力, note: 7〜24V }
```

| 項目 | 説明 |
|---|---|
| `id` | 省略時はディレクトリ名。URL と firmware.yml からの参照に使う |
| `project` | `.kicad_pro` のファイル名。省略時はディレクトリ名と同じものを自動検出 |
| `description` | 説明文（Markdown）。省略時は同じディレクトリの `README.md` を使う |
| `manufacturing.gerber` / `bom` / `cpl` | 製造データのパス。省略時は `jlcpcb/gerber`・`jlcpcb/production_files/BOM-*.csv`・`CPL-*.csv` を自動検出。`jlcpcb/gerber` が無い基板はガーバーを `kicad-cli` で自動生成する。`false` を書くと掲載しない |

**自動で作られるもの**（YAML に書かなくてよい）: 回路図 PDF、表裏の 3D 画像、
MCU の全 GPIO とネットの対応表、全コネクタのピン配置、部品表、最終更新日。

## FW を掲載して基板に紐づける（firmware.yml）

FW ディレクトリ（`CMakeLists.txt` または `platformio.ini` がある場所）に `firmware.yml` を置きます。
**基板との紐づけは FW 側の `boards` に書きます。** 基板ページの「対応ファームウェア」と対応表は自動で作られます。

```yaml
name: PWM サーボ 8ch FW           # 必須
status: active                    # 必須
boards:                           # 必須: 対応する基板の id
  - id: RP23_PWM
    revisions: [V1.0]             # 任意: 対応リビジョン（省略時はすべて）
    note: 任意の注記
summary: 一覧に出る短い説明
docs: [PinAssign.md]              # ページに表示する Markdown（省略時は README.md / PinAssign.md / Manual.md）

build:
  system: pico-sdk                # 省略時は自動判定（pico-sdk / platformio）
  cmake_args: [-DFOO=1]           # 全バリアント共通の CMake 引数
  variants:                       # コンパイル時パラメータ違いを別バイナリとして配布
    - name: M1=0
      description: サーボ 0〜7 を担当
      cmake_args: [-DM1=0]
    - name: M1=8
      cmake_args: [-DM1=8]
flash:
  method: uf2                     # 書き込み手順の表示: uf2 / picotool / platformio
```

PlatformIO の場合は `variants[].pio_env` で環境名を指定できます（省略時は default_envs）。

## ローカルで確認する

リポジトリのルートで実行します。

```bash
pip install -r site/requirements.txt

python site/build.py check      # YAML の検証と紐づけ一覧（まずはこれ）
python site/build.py kicad      # KiCad 生成物（kicad-cli 9 か docker が必要）
python site/build.py firmware   # FW ビルド（PICO_SDK_PATH と arm-none-eabi-gcc が必要）
python site/build.py render     # HTML を site/_site に出力

python -m http.server -d site/_site 8000   # http://localhost:8000 で確認
```

- `kicad-cli` が PATH に無く docker がある場合は `site/scripts/kicad-cli-docker.sh` を自動で使います
- 特定の基板・FW だけ: `python site/build.py kicad --board RP23_PWM` / `python site/build.py firmware --fw Res2026ServoPWM --variant M1-8`
- `kicad` / `firmware` を実行していなくても `render` はできます（その場合は画像・ダウンロードが空になります）

## 初回セットアップ（リポジトリ管理者）

1. Settings → Pages → Build and deployment → Source を **GitHub Actions** にする
2. master に push するか、Actions タブの「Release site」→「Run workflow」で実行する

## ファイル構成

```
site/
  build.py            エントリポイント
  config.yml          全体設定（走査対象、除外パターン、カテゴリ、共通ドキュメント）
  generator/          生成器（collect / kicad / netlist / firmware / render）
  templates/          ページテンプレート（Jinja2）
  static/             CSS / JS / アイコン
  scripts/            kicad-cli の Docker ラッパー
.github/workflows/site.yml   ビルドとデプロイのワークフロー
```
