# RP系基板・ファームウェア 現状まとめ

調査日: 2026-12-05
対象: `RP_Board/`（Archive を除く現行プロジェクト）と `FW/` の RP2350 向けプロジェクト

> 基板とFWの対応は、部品構成とピンアサインから推定したものです。ビルドや実機での確認はしていません。

## 1. KiCadプロジェクト（`RP_Board/`）

現行は11プロジェクトで、旧世代17件は `RP_Board/Archive/` に移されています。
すべて RP2350B（QFN80）＋ MCP25625（CANコントローラとトランシーバを1チップにしたもの）＋ AZ1084 レギュレータを共通コアにした2層基板で、同じテンプレートから派生しています。

| プロジェクト | 主な搭載部品・用途 | 部品数 | 最終更新 | 発注データ |
|---|---|---|---|---|
| **RP23_2026Template** | 2026年用の新テンプレート（最小構成＋CAN） | 53 | 2026-11-23 | – |
| **RP23_VNH7070AY** | VNH7070AY モータードライバ、TLP291-4 で絶縁 | 95 | 2026-11-23 | – |
| RP23_CANHAT2 | RaspberryPi4 用 CAN HAT（TLP785、AO3400A） | 84 | 2026-09-05 | BOM/CPL あり |
| RP23_Odometer | エンコーダ入力（SN74LVC14）、LED×5 | 75 | 2026-08-04 | BOM/CPL あり |
| RP23_PWM | PWM出力（TLP291-4×4程度で絶縁） | 97 | 2026-08-04 | BOM/CPL あり |
| RP23_MinimalV4 | 最小構成コア基板（28pinヘッダ、CANポート多数） | 60 | 2026-06-18 | BOM/CPL＋gerbers |
| RP23_MinimalV3 | 最小構成コア基板（V4 の前版） | 59 | 2026-05-18 | – |
| RP23_SingleMD_V2 | IR2302 と NMOS で組んだ FET 式モータードライバ | 106 | 2026-05-18 | – |
| RP23_Relay | SRD リレーと AO3400A、モーターポート | 73 | 2026-05-18 | – |
| RP23_Pico | エンコーダ入力（Odometer とほぼ同じ構成） | 62 | 2026-05-18 | – |
| RP23_WirelessCAN | XIAO ESP32-S3 を載せた無線→CAN ブリッジ | 67 | 2026-05-18 | BOM/CPL あり |

部品数は PCB 上のフットプリント数、最終更新は git の最終コミット日、発注データは `order/` 配下の有無です。

### 気になった点
- **KiCad のバージョンが混在しています。** KiCad 10 形式のファイルになっているのは `RP23_2026Template` だけで、ほかは KiCad 9 形式です。`RP23_VNH7070AY` は「KiCad 10 でのプロジェクト設定更新」をコミット済みですが、変わったのは `.kicad_pro`/`.kicad_prl` だけで、回路図と基板ファイルは KiCad 9 形式のままです。
- **タイトル欄が全基板で更新されていません。** どれも元テンプレートの "RP2350B QFN80 Minimal Design Example" / REV2 / 2024-01-03 のままです。
- **ロックファイルが残っています。** `~*.lck` が CANHAT2、Odometer、VNH7070AY、SingleMD_V2 にあります。KiCad で開いている途中か、異常終了の残りです。CANHAT2 には `3DxService.log` もあります。
- 古い `.sch`、`MCU_RaspberryPi_RP2350.lib`、`.step` が全プロジェクトに複製されています。
- 部品数が最も多いのは SingleMD_V2（106）、配線が最も多いのは VNH7070AY（990セグメント）です。

## 2. ファームウェア（`FW/`）

RP2350 向けはすべて Pico SDK と CMake で書かれていて、約26プロジェクトあります。ESP32、STM32 向けは PlatformIO で書かれた別系統です。

### 基板とFWの対応（推定）

| 基板 | 対応するとみられるFW | 状況 |
|---|---|---|
| VNH7070AY | **Res2026MotorANY**（2モーター、FWD/REV/PWM、`BOARD_ID` で M1/M2 を切替） | 11/23 に更新。最も活発 |
| WirelessCAN | **WirelessCan**（ESP-NOW ゲームパッドの UART 入力を CAN に流す。COBS＋CRC-8 に移行済み） | 11/23 に更新 |
| PWM | Res2026ServoPWM（サーボ8ch、`0x200`/`0x201` で指令、`0x210`/`0x211` でフィードバック） | 9/5 に更新 |
| CANHAT2 | Res2026Hat（WS2812 制御とサーボ） | 9/5 に更新 |
| Odometer / Pico | RescueOdometry（エンコーダと BNO055。自己位置の計算は未実装） | 8/4 |
| Relay | Res2026Relay、Res2026MainRelay4Motor2、Core2026Emergency | 6月 |
| SingleMD_V2 | FetMD、Core2026Motor、Res2026MotorPWM、Res2026Robot1Yosen | 6月 |
| MinimalV3/V4 | Core2026Interface、Core2026Gyro、Core2026ADCTest | 5月 |

- 共通ライブラリが `FW/include/` にあります（`protocol/can`、`serial`、`dev`、`util`、`control`）。
- CAN の仕様書は `FW/DOCS/can_bus_spec.md` と `can_protocol.md` です。
- ローカルに `.uf2` が残っているのは MotorANY と ServoPWM の2つだけです。

### FW側の課題
1. **`PICO_BOARD` の設定が基板と合っていない可能性があります（要確認）。** 基板はすべて RP2350B（80pin）ですが、Res2026 系や Core2026Motor、Core2026Emergency は `pico2`（RP2350A＝60pin 版）でビルドされています。特に Core2026Emergency は GPIO42〜45 を使っているので、GPIO30以降を扱えない設定のままでは正しく動かない恐れがあります。`rp2350_80pin` を使っているのは Core 系、RescueOdometry、WirelessCan だけです。
2. **CAN ID が衝突しています。** この2件は `can_bus_spec.md` にも既に書かれています。
   - `0x010` に、モーター Duty 配列とゲームパッド入力の2種類のデータが乗っています。
   - ハートビート `0x220` を全基板が同じ ID で送っていて、`data[0]` の識別子も基板間で重複しています。
   - また Res2026MotorPWM は `0x0100` を見ている疑いがあり、未確定のままです。
3. **コピーの残骸があります。**
   - `FetMD - コピー`、`＿＿＿Core2026_Interface`、`Core2026Interface_20260321`、`main copy.cpp` などの複製が残っています。
   - Res2026Temp は Relay をコピーしたもので、起動時に "Res2026Relay Ready" と表示します。ハートビートもコメントは「1秒」ですが、実装は100msです。
   - 各プロジェクトの `Manual.md` の多くは「IR2302テストプログラム」の雛形のままです。

## 3. 全体の見立て
- 今の主戦場は、**新テンプレート（KiCad 10）・VNH7070AY 基板と MotorANY・WirelessCAN の3本**です。
- 発注まで進んでいるのは MinimalV4、PWM、CANHAT2、Odometer、WirelessCAN の5基板です。
- 次の作業候補:
  - 残りの基板を KiCad 10 形式にそろえる
  - `PICO_BOARD` を `rp2350_80pin` に統一できるか確認する
  - CAN ID を整理する（ゲームパッドを別 ID に移す、ハートビート ID を基板ごとに分ける）
