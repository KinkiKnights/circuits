# 2ch モータードライバ FW（Res2026MotorANY）

## 概要

VNH7070AY を 2 個搭載したモータードライバ基板で、DC モーター 2 台を制御する FW です。
CAN ID `0x010` のモーター指令（8 台分）のうち、`BOARD_ID` で決まる 2 台分を担当します。
基板上のボタンで手動の正転・逆転もできます。

## 対応基板

- RP23_VNH7070AY（モーター出力 J5 / J6、CAN J1 / J2、デバッグ J3）

## ピンアサイン

| 機能 | GPIO | 基板上の名前 | 備考 |
|---|---|---|---|
| モーター1 PWM | GPIO4 | `_PWM1` | VNH7070AY (U5) の PWM。1kHz |
| モーター1 INA（正転） | GPIO5 | `_INA1` | |
| モーター1 INB（逆転） | GPIO6 | `_INB1` | |
| モーター2 PWM | GPIO7 | `_PWM2` | VNH7070AY (U7) の PWM。1kHz |
| モーター2 INA（正転） | GPIO8 | `_INA2` | |
| モーター2 INB（逆転） | GPIO9 | `_INB2` | |
| ボタン1 | GPIO23 | `SW1` | 押下で HIGH（内蔵プルダウン併用） |
| ボタン2 | GPIO24 | `SW2` | 押下で HIGH（内蔵プルダウン併用） |
| LED_RUN | GPIO27 | `LED3` | |
| LED1 | GPIO25 | `LED2` | FW の LED1 は基板のネット名 LED2 |
| LED2 | GPIO26 | `LED1` | FW の LED2 は基板のネット名 LED1 |
| デバッグ UART TX / RX | GPIO20 / GPIO21 | `UART_TX` / `UART_RX` | UART1、115200bps（J3） |
| CAN (MCP25625) | GPIO28〜32 | `CAN_SPI*` | SPI1: MISO=28, CS=29, SCK=30, MOSI=31, RST=32 |

エンコーダ入力（GPIO10〜13）はこの FW では使っていません。

## 動作

### 起動時

1. UART1 の標準入出力と CAN（MCP25625、1Mbps、16MHz 水晶）を初期化します。
2. 両モーターを停止状態にします。
3. `Res2026MotorANY Ready (M1=<n>, M2=<n>)` を出力します。

### ボタン操作

| 操作 | 動作 |
|---|---|
| ボタン1 を押している間 | 両モーターを Duty 約 20%（51/255）で正転 |
| ボタン2 を押している間 | 両モーターを Duty 約 20% で逆転 |
| 離す | CAN の指令に戻る |

ボタンは CAN 指令より優先されます（ボタン1 が優先）。

### LED 表示

| LED | 表示 |
|---|---|
| LED_RUN | 1 秒周期で `BOARD_ID + 1` 回点滅（150ms 周期の点滅）。点滅回数で基板番号が分かる |
| LED1 | CAN フレームを 1 つ受信するたびに反転 |
| LED2 | `0x010`（DLC 8）を受信するたびに反転 |

### 安全動作

`0x010` を 2 秒以上受信しないと、両モーターの指令を停止（128）に戻します。

## CAN 通信

1Mbps。受信バッファは毎ループ（約 5ms）すべて読み出し、同じ ID が複数あれば最新の値を使います。

### 受信

| CAN ID | DLC | 内容 |
|---|---|---|
| `0x010` | 8 | モーター 8 台分の指令。`data[M1]` がモーター1、`data[M2]` がモーター2 |

`M1 = BOARD_ID × 2`、`M2 = BOARD_ID × 2 + 1` です。各バイトの意味は次のとおりです。

| 値 | 意味 |
|---|---|
| 0 | 無視（直前の指令を維持） |
| 1 | 逆転 Duty 100% |
| 2〜127 | 逆転。Duty = (128 − 値) × 2 / 255 |
| 128 | 停止（INA = INB = 0、PWM 0） |
| 129〜254 | 正転。Duty = (値 − 128) × 2 / 255 |
| 255 | 正転 Duty 100% |

### 送信

| CAN ID | 周期 | DLC | 内容 |
|---|---|---|---|
| `0x220` | 1 秒 | 2 | 生存通知。`data[0] = 0x08`（基板種別）、`data[1] = BOARD_ID` |

## ビルド時パラメータ

| パラメータ | 値 | 説明 |
|---|---|---|
| `BOARD_ID` | 0〜3（既定 0） | 担当するモーター番号を決める。CMake の `-DBOARD_ID=<n>` で指定 |

| BOARD_ID | 担当モーター（`0x010` のバイト位置） | LED_RUN の点滅回数 |
|---|---|---|
| 0 | 0, 1 | 1 回 |
| 1 | 2, 3 | 2 回 |
| 2 | 4, 5 | 3 回 |
| 3 | 6, 7 | 4 回 |

`main.cpp` の定数: PWM 周波数（`PWM_FREQ_HZ` = 1000。分周比は実際の clk_sys から計算）、PWM 分解能（`PWM_WRAP` = 1952）、ボタン操作時の Duty（`BUTTON_DUTY`）。

## ビルドと書き込み

```bash
cmake -S . -B build -G Ninja -DBOARD_ID=0
cmake --build build
```

- Pico SDK 2.2.0（`PICO_BOARD=pico2`）
- Windows では `scripts/configure.ps1` を実行すると、BOARD_ID を対話で入力して構成できます。
- 書き込み: RP23_VNH7070AY は USB が配線されていないので、BOOTSEL での .uf2 コピーは使えません。デバッグコネクタ J3（1: SWCLK、2: SWDIO、3: GND、4: UART_TX、5: UART_RX）に CMSIS-DAP（Raspberry Pi Debug Probe など）をつなぎ、OpenOCD で書き込みます。VS Code の Pico 拡張の Flash タスクと同じコマンドです。

  ```bash
  openocd -f interface/cmsis-dap.cfg -f target/rp2350.cfg -c "adapter speed 5000; program build/FWProgram.elf verify reset exit"
  ```

- ビルド済みの .elf は、リリースサイトから BOARD_ID ごとにダウンロードできます。
- デバッグ出力は UART1（GPIO20 TX / GPIO21 RX、115200bps、J3 の 4・5 番ピン）に出ます。CMakeLists.txt では USB CDC も有効ですが、この基板では使えません。
