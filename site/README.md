# リリースサイト

基板とファームウェア（FW）の情報を、このリポジトリの KiCad データ・FW ソースと
小さな YAML ファイルから自動生成し、GitHub Pages で公開する仕組みです。

- 基板ごとに **回路図 PDF の閲覧**、**ペリフェラル・ピン割り当て**、**コネクタのピン配置**、
  **部品表**、**製造データ（ガーバー / BOM / CPL）のダウンロード** ができます
- 基板と FW を紐づけ、**対応 FW をビルド済みバイナリ（.elf / .uf2 など）でダウンロード** できます
- タグを push すると **GitHub Release が作られ、版数付きのリリース履歴** がサイトに載ります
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
| KiCad 生成物 | `kicad-cli`（公式 Docker イメージ `kicad/kicad:10.0`）で回路図 PDF・3D レンダ・ネットリストを生成 |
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
  method: swd                     # 書き込み手順の表示: swd / uf2 / platformio
                                  # 省略時は pico-sdk → swd、platformio → platformio
```

RP23 系の基板は USB が未接続なので、書き込みは SWD（CMSIS-DAP + OpenOCD）で .elf を書きます。

PlatformIO の場合は `variants[].pio_env` で環境名を指定できます（省略時は default_envs）。

## リリースを作る（タグ）

master の最新ビルドは「開発版」として常に載ります。配布する版を固定したいときはタグを push します。

| 対象 | タグ | 例 |
|---|---|---|
| FW | `fw/<FW id>/v<版数>` | `fw/Res2026MotorANY/v1.2.0`（`v1.2.0-rc1` はプレリリース） |
| 基板 | `hw/<基板 id>/<リビジョン>` | `hw/RP23_VNH7070AY/V2.0` |

```bash
git tag -a fw/Res2026MotorANY/v1.2.0 -m "PWM 周波数を修正"   # メッセージはリリースノートの先頭に入る
git push origin fw/Res2026MotorANY/v1.2.0
```

`.github/workflows/release.yml` が次を行います。

1. タグを検証（FW id / 基板 id が存在するか、版数の形式）
2. FW: 全バリアントを版数入りでビルド（`picotool info` の version と `FW_VERSION_STRING` マクロに入る）。
   1 つでも失敗したら Release は作りません
   基板: その基板の回路図 PDF・ガーバー ZIP・BOM/CPL・基板画像を生成
3. GitHub Release を作成（添付ファイル、`SHA256SUMS.txt`、前回の同じ FW / 基板のタグからのコミット一覧）
4. `site.yml` を master で実行してサイトを更新

FW のソースで版数を使う場合は `FW_VERSION_STRING`（文字列マクロ。タグなしのビルドでは `dev-<コミット>`）を参照してください。
FW のソースを変更する必要はありません。

### サイトに載せる範囲（config.yml の `releases`）

```yaml
releases:
  firmware:
    keep_latest: 10   # 新しい方から 10 件より前
    keep_days: 365    # かつ 365 日以上前
  boards: {}          # 基板はすべて載せる
```

**両方の条件に当てはまる** FW リリースだけをサイトから外します（10 件より前でも 1 年以内なら載せる、
1 年以上前でも新しい方から 10 件以内なら載せる）。GitHub Release 自体は削除しません。
古くなったリリースが外れるよう、`site.yml` は毎週月曜にも実行されます。

## Debug Probe 接続テスト（試作）

`tools/probe/` のページから、Chrome / Edge の WebUSB で Raspberry Pi Debug Probe（CMSIS-DAP v2）に接続し、
RP2350 のチップ情報と、書き込まれている FW（binary_info のプログラム名・版数）を読み出せます。
「照合する」でフラッシュの内容をサイトの .bin と SHA-256 で比べ、どの FW・版が書かれているかを調べます。
書き込みはまだできません。

| ファイル | 内容 |
|---|---|
| `static/probe/cmsis-dap.js` | WebUSB 上の CMSIS-DAP コマンド |
| `static/probe/adi.js` | SWD 接続、ADIv6（DPv3）の AP アクセス、ROM テーブル、MEM-AP |
| `static/probe/rp2350.js` | チップ ID・コアの状態・binary_info・照合 |
| `tests/probe-mock.js` / `tests/probe_test.cjs` | 模擬プローブでの動作確認（`node site/tests/probe_test.cjs`、render 後に実行） |

模擬プローブのテストはパケットの組み立てや解析の確認用で、実機の確認の代わりにはなりません。

## ローカルで確認する

リポジトリのルートで実行します。

```bash
pip install -r site/requirements.txt

python site/build.py check      # YAML の検証と紐づけ一覧（まずはこれ）
python site/build.py kicad      # KiCad 生成物（kicad-cli 9 か docker が必要）
python site/build.py firmware   # FW ビルド（PICO_SDK_PATH と arm-none-eabi-gcc が必要）
python site/build.py releases   # GitHub Release を取得（gh コマンドとログインが必要。無ければスキップ）
python site/build.py render     # HTML を site/_site に出力

python -m http.server -d site/_site 8000   # http://localhost:8000 で確認
```

- `kicad-cli` が PATH に無く docker がある場合は `site/scripts/kicad-cli-docker.sh` を自動で使います
- 特定の基板・FW だけ: `python site/build.py kicad --board RP23_PWM` / `python site/build.py firmware --fw Res2026ServoPWM --variant M1-8`
- `kicad` / `firmware` を実行していなくても `render` はできます（その場合は画像・ダウンロードが空になります）
- リリースの動作確認: `git tag -a fw/<id>/v0.0.1 -m test`（push しない）→ `release-plan --tag ...` →
  `firmware --fw <id> --version 0.0.1` → `release-package --tag ... --out dist`。終わったら `git tag -d` で消す

## 初回セットアップ（リポジトリ管理者）

1. Settings → Pages → Build and deployment → Source を **GitHub Actions** にする
2. master に push するか、Actions タブの「Release site」→「Run workflow」で実行する

## ファイル構成

```
site/
  build.py            エントリポイント
  config.yml          全体設定（走査対象、除外パターン、カテゴリ、共通ドキュメント）
  generator/          生成器（collect / kicad / netlist / firmware / releases / render）
  templates/          ページテンプレート（Jinja2）
  static/             CSS / JS / アイコン
  cmake/              版数を埋め込む CMake フック（fw_version.cmake）
  scripts/            kicad-cli の Docker ラッパー
.github/workflows/site.yml      サイトのビルドとデプロイ
.github/workflows/release.yml   タグから GitHub Release を作成
.github/actions/fw-toolchain/   Pico SDK / PlatformIO の準備（両ワークフロー共通）
```
