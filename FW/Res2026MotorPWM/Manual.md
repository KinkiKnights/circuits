# 2ch モーター PWM 出力 FW（Res2026MotorPWM）

## 概要

外付けのモータードライバ向けに、モーター 2 台分の PWM 信号（各モーター A / B の 2 本）を出力する FW です。
CAN ID `0x100` のモーター指令のうち、`#define M1` / `M2` で決めたバイト位置の 2 台分を担当します。
基板上のボタンで手動の正転・逆転もできます。

> コード中のコメントと PinAssign.md は受信 ID を `0x010` と書いていますが、`main.cpp` の判定は `msg.can_id == 0x0100`（= `0x100`）です。

## 対応基板

- RP23_MinimalV4
  - PWM 出力: J5（PWM1 / PWM2）、J9（PWM3 / PWM4）。どちらも 1 番ピン = 3.3V、4 番ピン = GND
  - CAN: J2 / J4（XH4: 1 = VCC、2 = CAN_L、3 = CAN_H、4 = GND）。終端抵抗は J6
  - デバッグ: J3（1 = SWCLK、2 = SWDIO、3 = GND、4 = UART_TX、5 = UART_RX）

## ピンアサイン

| 機能 | GPIO | 基板上の名前 | 備考 |
|---|---|---|---|
| モーター1 PWM A（正転側） | GPIO14 | `PWM1`（J5-2） | PWM スライス 7 ch A |
| モーター1 PWM B（逆転側） | GPIO15 | `PWM2`（J5-3） | PWM スライス 7 ch B |
| モーター2 PWM A（正転側） | GPIO16 | `PWM3`（J9-2） | PWM スライス 0 ch A |
| モーター2 PWM B（逆転側） | GPIO17 | `PWM4`（J9-3） | PWM スライス 0 ch B |
| ボタン1（`BUTTON1_PIN`） | GPIO23 | `SW1` | 内蔵プルアップ有効。HIGH を押下と判定 |
| ボタン2（`BUTTON2_PIN`） | GPIO24 | `SW2` | 内蔵プルアップ有効。HIGH を押下と判定 |
| LED_RUN（`LED_RUN_PIN`） | GPIO27 | `LED3` | |
| LED1（`LED1_PIN`） | GPIO25 | `LED2` | FW の LED1 は基板のネット名 LED2 |
| LED2（`LED2_PIN`） | GPIO26 | `LED1` | FW の LED2 は基板のネット名 LED1 |
| デバッグ UART TX / RX | GPIO20 / GPIO21 | `UART_TX` / `UART_RX` | UART1、115200bps（J3） |
| CAN (MCP25625) SPI | GPIO28 / 29 / 30 / 31 | `CAN_SPIRX` / `CAN_SPICS` / `CAN_SPISCK` / `CAN_SPITX` | SPI1: MISO=28, CS=29, SCK=30, MOSI=31 |
| CAN (MCP25625) リセット | GPIO32 | `CAN_RST`（R14 経由） | 起動時に HIGH にする |

## 動作

### 起動時

1. 標準入出力（UART1 / USB）を初期化し、コア1 で CAN 処理を開始します（MCP25625、1Mbps、16MHz 発振子、全 ID 受信）。CAN の初期化に失敗すると `CAN reset failed` などを出力し、CAN 処理は止まります。
2. ボタン・LED・PWM を初期化します。LED はすべて消灯。
3. `Core2026Interface2 Ready (2 motors)` を出力します（テストモード時は別メッセージ）。
4. 両モーターの指令は停止（128）から始まります。

PWM の設定は `PWM_WRAP` = 1952、分周 12 + 205/256（≒ 12.8）です。sys_clk が RP2350 の SDK 既定値 150MHz の場合は約 6kHz になります（コード中のコメントは 125MHz 前提で約 5kHz と記載）。

### ボタン操作

| 操作 | 動作 |
|---|---|
| ボタン1 を押している間 | 両モーター A = Duty 51/255（約 20%）、B = 0（正転） |
| ボタン2 を押している間 | 両モーター A = 0、B = Duty 51/255（逆転） |
| 押していない | CAN の指令（または停止）を出力 |

ボタンは CAN 指令とタイムアウトより優先されます（両方押した場合はボタン1 が優先）。
ボタンを押している間も CAN は受信し、指令値は更新されます。

### LED 表示

| LED（FW 名 / 基板名） | 表示 |
|---|---|
| LED_RUN / LED3 | 200ms ごとに反転（点灯 200ms・消灯 200ms） |
| LED1 / LED2 | CAN フレームを 1 つ取り出すたびに反転（ID を問わない） |
| LED2 / LED1 | `0x100`（DLC 4 以上）を受信するたびに反転 |

### 安全動作（タイムアウトなど）

- `0x100` を 2 秒以上受信しないと、両モーターの指令を 128 に戻します。128 は「121〜135」の範囲に入るため、A / B とも Duty 255 として出力されます（下の表を参照）。
- 起動直後もタイマーは起動時刻から数えます（指令は初期値 128）。

### PWM 出力の極性

`set_motor_duty()` は Duty をそのまま設定せず、反転した値（level = `PWM_WRAP` − Duty × `PWM_WRAP` / 255）を設定します。
そのため実際のピンは **Duty が大きいほど LOW の時間が長く** なります。

| コード上の Duty | ピンの出力 |
|---|---|
| 0 | ほぼ常時 HIGH（1 周期 1953 カウント中 1 カウントだけ LOW） |
| 1〜254 | LOW の割合 ≒ Duty / 255 |
| 255 | 常時 LOW |

## CAN 通信

1Mbps、標準 ID。受信フィルタは全 ID 通過です。メインループ（約 5ms ごと）で受信バッファから 1 フレームずつ取り出します。

### 受信

| CAN ID | DLC | 内容 |
|---|---|---|
| `0x100` | 4 以上 | モーター指令。`data[M1]`（既定 `data[2]`）がモーター1、`data[M2]`（既定 `data[3]`）がモーター2 |

DLC の条件は `can_dlc >= M1+1` かつ `can_dlc >= M2+1` です（既定値では 4 以上）。各バイトの意味は次のとおりです。

| 値 | コード上の動作 | Duty A | Duty B | A ピン | B ピン |
|---|---|---|---|---|---|
| 0 | 停止扱い（無視ではない） | 0 | 0 | ほぼ常時 HIGH | ほぼ常時 HIGH |
| 1 | 逆転 最大 | 0 | 255 | ほぼ常時 HIGH | 常時 LOW |
| 2〜120 | 逆転。Duty B = (128 − 値) × 2（252〜16） | 0 | 252〜16 | ほぼ常時 HIGH | PWM |
| 121〜135（128 を含む） | 両方 255 | 255 | 255 | 常時 LOW | 常時 LOW |
| 136〜254 | 正転。Duty A = (値 − 128) × 2（16〜252） | 16〜252 | 0 | PWM | ほぼ常時 HIGH |
| 255 | 正転 最大 | 255 | 0 | 常時 LOW | ほぼ常時 HIGH |

### 送信

| CAN ID | 周期 | DLC | 内容 |
|---|---|---|---|
| `0x220` | 1 秒 | 1 | 生存通知。`data[0] = 0x02 + M1`（既定 `0x04`） |

## ビルド時パラメータ

CMake 引数はありません。`main.cpp` の `#define` を書き換えます。

| 定数 | 既定値 | 説明 |
|---|---|---|
| `M1` | 2 | モーター1 が使う受信データのバイト位置（0〜7） |
| `M2` | 3 | モーター2 が使う受信データのバイト位置（0〜7） |
| `PWM_WRAP` | 1952 | PWM の周期（分周 12 + 205/256 と合わせて周波数が決まる） |
| `BUTTON_DUTY` | 51（`255 * 2 / 10`） | ボタン操作時の Duty |
| `test` | 無効（コメントアウト） | 有効にするとテストモード。ボタンと CAN 指令を使わず、両モーターを 正転（Duty 51）→ 逆転（Duty 51）→ 停止（Duty 0）を `TEST_PHASE_MS` = 2000ms ごとに繰り返す |

## ビルドと書き込み

```bash
cmake -S . -B build -G Ninja
cmake --build build
```

- Pico SDK 2.2.0（`PICO_BOARD=pico2`）。SDK の場所は `PICO_SDK_PATH`（または VS Code の Raspberry Pi Pico 拡張）で指定します。
- 出力は `build/FWProgram.uf2` / `build/FWProgram.elf` などです。
- ビルド済みのバイナリはリリースサイトからダウンロードできます。
- RP23_MinimalV4 は RP2350 の USB（USB_DP / USB_DM）が未接続のため、USB の BOOTSEL での .uf2 コピーはこの基板ではできません。J3 の SWD（SWCLK / SWDIO / GND）に CMSIS-DAP のデバッグプローブをつないで書き込みます。VS Code では `Flash` タスク、コマンドでは次のとおりです。

  ```bash
  openocd -f interface/cmsis-dap.cfg -f target/rp2350.cfg \
    -c "adapter speed 5000; program build/FWProgram.elf verify reset exit"
  ```

- デバッグ出力: CMakeLists.txt で `pico_enable_stdio_uart` と `pico_enable_stdio_usb` の両方が有効です。この基板で使えるのは UART1（GPIO20 TX / GPIO21 RX、115200bps、J3）です。
- 通常モードではメインループ（約 5ms）ごとに `motor1_cmd: <値>, motor2_cmd: <値>` を出力します（ボタンを押していないとき）。
