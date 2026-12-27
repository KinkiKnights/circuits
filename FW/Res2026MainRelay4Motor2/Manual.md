# メインリレー 4ch / モーター 2 台 FW（Res2026MainRelay4Motor2）

## 概要

FWD / BWD の出力 4 本（リレー 4 個分）を ON / OFF して、モーター 2 台を正転・逆転・停止させる FW です。
CAN ID `0x011` の指令（`data[0]` = モーター1、`data[1]` = モーター2）で動きます。
基板上のボタンで手動の正転・逆転もできます。指令が 500ms 途切れると停止します。

## 対応基板

- RP23_MinimalV4
  - FWD / BWD 出力: J5（PWM1 / PWM2）、J9（PWM3 / PWM4）。どちらも 1 番ピン = 3.3V、4 番ピン = GND
  - CAN: J2 / J4（XH4: 1 = VCC、2 = CAN_L、3 = CAN_H、4 = GND）。終端抵抗は J6
  - デバッグ: J3（1 = SWCLK、2 = SWDIO、3 = GND、4 = UART_TX、5 = UART_RX）

## ピンアサイン

| 機能 | GPIO | 基板上の名前 | 備考 |
|---|---|---|---|
| モーター1 FWD | GPIO14 | `PWM1`（J5-2） | デジタル出力。HIGH = ON |
| モーター1 BWD | GPIO15 | `PWM2`（J5-3） | デジタル出力。HIGH = ON |
| モーター2 FWD | GPIO16 | `PWM3`（J9-2） | デジタル出力。HIGH = ON |
| モーター2 BWD | GPIO17 | `PWM4`（J9-3） | デジタル出力。HIGH = ON |
| ボタン1（`BUTTON1_PIN`） | GPIO23 | `SW1` | 内蔵プルアップ有効。HIGH を押下と判定 |
| ボタン2（`BUTTON2_PIN`） | GPIO24 | `SW2` | 内蔵プルアップ有効。HIGH を押下と判定 |
| LED_RUN（`LED_RUN_PIN`） | GPIO27 | `LED3` | |
| LED1（`LED1_PIN`） | GPIO25 | `LED2` | FW の LED1 は基板のネット名 LED2 |
| LED2（`LED2_PIN`） | GPIO26 | `LED1` | FW の LED2 は基板のネット名 LED1 |
| デバッグ UART TX / RX | GPIO20 / GPIO21 | `UART_TX` / `UART_RX` | UART1、115200bps（J3） |
| CAN (MCP25625) SPI | GPIO28 / 29 / 30 / 31 | `CAN_SPIRX` / `CAN_SPICS` / `CAN_SPISCK` / `CAN_SPITX` | SPI1: MISO=28, CS=29, SCK=30, MOSI=31 |
| CAN (MCP25625) リセット | GPIO32 | `CAN_RST`（R14 経由） | 起動時に HIGH にする |

出力の状態は次のとおりです。

| 状態 | FWD ピン | BWD ピン |
|---|---|---|
| 正転 | HIGH | LOW |
| 逆転 | LOW | HIGH |
| 停止 | LOW | LOW |

## 動作

### 起動時

1. 標準入出力（UART1 / USB）を初期化し、コア1 で CAN 処理を開始します（MCP25625、1Mbps、16MHz 発振子、全 ID 受信）。CAN の初期化に失敗すると `CAN reset failed` などを出力し、CAN 処理は止まります。
2. ボタン・LED を初期化し、FWD / BWD 出力 4 本をすべて LOW（停止）にします。LED はすべて消灯。
3. `Res2026MainRelay4Motor2 Ready (2 motors, relay)` を出力します。
4. 両モーターの状態は停止から始まります。

### ボタン操作

コード上はボタン入力を **HIGH で押下** と判定します（`gpio_get()` の値をそのまま使用）。

| 操作 | 動作 |
|---|---|
| ボタン1 を押している間 | 両モーター正転 |
| ボタン2 を押している間 | 両モーター逆転 |
| 押していない | CAN の指令（タイムアウト中は停止）を出力 |

ボタンは CAN 指令とタイムアウトより優先されます（両方押した場合はボタン1 が優先）。
ボタンを押している間も CAN は受信し、指令は更新されます。

### LED 表示

| LED（FW 名 / 基板名） | 表示 |
|---|---|
| LED_RUN / LED3 | 200ms ごとに反転（点灯 200ms・消灯 200ms） |
| LED1 / LED2 | CAN フレームを 1 つ取り出すたびに反転（ID を問わない） |
| LED2 / LED1 | `0x011`（DLC 2 以上）を受信するたびに反転 |

### 安全動作（タイムアウトなど）

- `0x011`（DLC 2 以上）を 500ms（`CAN_TIMEOUT_MS`）以上受信せず、ボタンも押していないとき、両モーターを停止にします。
- タイムアウト中も最後に受信した状態は保持されます。再び `0x011` を受信すると、その内容で更新されます。
- 起動直後もタイマーは起動時刻から数えます（状態は初期値の停止）。

## CAN 通信

1Mbps、標準 ID。受信フィルタは全 ID 通過です。メインループ（約 5ms ごと）で受信バッファから 1 フレームずつ取り出します。

### 受信

| CAN ID | DLC | 内容 |
|---|---|---|
| `0x011` | 2 以上 | `data[0]` = モーター1 の指令、`data[1]` = モーター2 の指令。`data[2]` 以降は使わない |

各バイトの意味は次のとおりです。

| 値 | 意味 |
|---|---|
| 1 | 正転 |
| 2 | 逆転 |
| 0、3〜255 | 停止（0 も停止。無視ではない） |

### 送信

| CAN ID | 周期 | DLC | 内容 |
|---|---|---|---|
| `0x220` | 1 秒 | 1 | 生存通知。`data[0] = 0x11` |

## ビルド時パラメータ

なし（CMake 引数はありません）。

`main.cpp` の定数: 受信 ID（`CAN_ID_CMD` = `0x011`）、生存通知の ID と値（`CAN_ID_HEARTBEAT` = `0x220`、`HEARTBEAT_VALUE` = `0x11`）、LED_RUN の反転間隔（`LED_RUN_PERIOD_MS` = 200）、タイムアウト（`CAN_TIMEOUT_MS` = 500）。

`cmake/MotorIndex.cmake` と `scripts/configure.ps1`（M1 を指定する仕組み）がありますが、CMakeLists.txt から読み込まれておらず、`main.cpp` も M1 を使わないため、この FW の動作には影響しません。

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
- メインループ（約 5ms）ごとに出力状態を `M1:<F|R|S> M2:<F|R|S>` の形で出力します（F = 正転、R = 逆転、S = 停止）。
