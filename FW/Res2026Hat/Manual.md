# WS2812 LED テープ制御 FW（Res2026Hat）

## 概要

WS2812（WS2812B）LED テープ 50 個分を点灯させる FW です。
点灯パターンは 3 種類（消灯 / 白 20 秒・消灯 5 秒の繰り返し / 流れる虹）で、CAN ID `0x025` の指令で切り替えます。起動時は「白 20 秒・消灯 5 秒」です。

Res2026ServoPWM をもとにしているため、サーボ PWM 出力（GPIO4〜11）と CAN のサーボ指令・指令値送信の処理もそのまま残っています（RP23_CANHAT2 ではサーボ用の GPIO は未接続）。
ボタンの GPIO は初期化だけされていて、**ボタン操作の処理はありません。**

## 対応基板

- RP23_CANHAT2（WS2812 出力 J13、デバッグ J3）

WS2812 の出力 GPIO19 が基板の `LED_SIG`（J13）につながっています。
FW のボタン / LED / サーボ用の GPIO の多くは、この基板では未接続か別の用途です（下表の備考）。

## ピンアサイン

| 機能 | GPIO | 基板上の名前 | 備考 |
|---|---|---|---|
| WS2812 データ | GPIO19 | `LED_SIG` | J13（1: +5VP、2: LED_SIG、3: GND）。PIO0、800kHz |
| サーボ PWM 1〜8 | GPIO4〜11 | （未接続） | この基板では未接続。FW は PWM を出力する（指令値 0 の間はパルスなし） |
| ボタン1 | GPIO23 | （未接続） | この基板では未接続。FW は入力・内蔵プルアップに設定するだけで、読み取りはしない |
| ボタン2 | GPIO24 | `relay1` | この基板では別用途（1kΩ 経由で MOSFET Q1 のゲート → リレー J7。ゲートは 10kΩ でプルダウン）。FW は入力・内蔵プルアップに設定するだけで、読み取りもリレー駆動もしない |
| LED1 | GPIO25 | `SW1` | この基板では別用途（スイッチ SW2。10kΩ プルダウン、押下で 1kΩ 経由 3.3V）。FW はここを出力にして CAN 受信のたびに反転させる |
| LED2 | GPIO26 | `SW2` | この基板では別用途（スイッチ SW3。回路は SW1 と同じ）。FW はここを出力にして CAN ID `0x010` 受信のたびに反転させる |
| LED_RUN | GPIO27 | （未接続） | この基板では未接続。FW は 200ms ごとに反転させる |
| デバッグ UART TX / RX | GPIO20 / GPIO21 | `UART_TX` / `UART_RX` | UART1、115200bps（J3-4 / J3-5） |
| CAN SPI MISO | GPIO28 | `CAN_SPIRX` | MCP25625 (U3) SO。SPI1 |
| CAN SPI CS | GPIO29 | `CAN_SPICS` | MCP25625 ~CS |
| CAN SPI SCK | GPIO30 | `CAN_SPISCK` | MCP25625 SCK |
| CAN SPI MOSI | GPIO31 | `CAN_SPITX` | MCP25625 SI |
| CAN リセット | GPIO32 | `CAN_RST`（10kΩ 経由） | 起動時に HIGH を出力 |

この基板にあるが FW で使っていないピン:

| GPIO | 基板上の名前 |
|---|---|
| GPIO1 / GPIO2 / GPIO3 | `LED_EPBFB` / `LED_EPBSOFT` / `LED_Battery` |
| GPIO18 | `EPB_FB` |
| GPIO40 | （ADC0、抵抗分圧につながるネット） |
| GPIO45 / GPIO46 / GPIO47 | `LED1` / `LED2` / `LED3` |
| GPIO33 / GPIO34 / GPIO35 | `CAN_INT` / `CAN_RX0BF_INT` / `CAN_RX1BF_INT`（CAN は割り込みを使わずポーリングで受信） |

基板上の LED（`LED1`〜`LED3`、GPIO45〜47）は FW の LED1 / LED2 / LED_RUN とは別のピンなので、この基板では FW の LED 表示は見えません。目で見て分かる表示は WS2812 だけです。

## 動作

### 起動時

1. 標準入出力（UART1 と USB）を初期化します。
2. コア1 で CAN（MCP25625）を初期化します: リセットピン HIGH → 200ms 待ち → 1Mbps（16MHz 発振子）、受信フィルタは全 ID 受信、ノーマルモード。
3. ボタン・LED の GPIO を初期化します（LED 出力はすべて LOW）。
4. サーボ PWM を初期化します（全サーボ指令値 0 = パルスなし）。
5. WS2812 を初期化して全 LED を消灯します。その後、パターン 1（白 20 秒・消灯 5 秒）で動き始めます。
6. 次のメッセージをデバッグ出力に出します。

```
Res2026Hat Ready (M1=0, cmd=0x200, fb=0x210, led=0x025)
PWM period=20000us min_on=600us max_on=2500us
WS2812 CAN 0x025: 0=off, 1=white(20s)/off(5s), 2=extreme(rainbow)
```

CAN の初期化に失敗した場合は `CAN reset failed` / `CAN bitrate failed` / `CAN filter mask failed` / `CAN filter failed` / `CAN Normal mode failed` のいずれかを出力し、CAN の送受信は行われません（WS2812 はパターン 1 のまま動き続けます）。

### ボタン操作

ありません。ボタン用の GPIO23 / GPIO24 は入力に設定されますが、コード中で読み取っていません（RP23_CANHAT2 では GPIO23 は未接続、GPIO24 はリレー駆動用）。
点灯パターンの切り替えは CAN（`0x025`）だけです。

### LED 表示

#### WS2812

- LED 数 50、GRB 順 24bit、800kHz。LED 番号はデータ入力側から 0, 1, 2, … です。
- パターンにかかわらず、約 20ms ごとに 50 個分のデータを送り直します。

| パターン（`0x025` の `data[0]`） | 名前 | 点灯内容 |
|---|---|---|
| `0` | 消灯 | 全 LED 消灯 |
| `1`（起動時） | 白 20 秒 / 消灯 5 秒 | 全 LED を白（R=G=B=32 / 255）で 20 秒点灯 → 5 秒消灯 を繰り返す。25 秒の周期は起動時刻から数えるため、途中でパターン 1 に切り替えても白点灯の最初からは始まらない |
| `2` | エクストリーム（虹） | 色相を LED 1 個ごとに 5 / 256 ずらした虹。20ms ごとに 1 / 256 進み、5.12 秒で一巡する。色は番号の大きい側から 0 番側へ流れる。各色の最大値は 63 / 255（明るさ約 1/4） |

#### GPIO の LED 出力（RP23_CANHAT2 では見えない）

| LED（FW 名） | GPIO | 表示 |
|---|---|---|
| LED_RUN | GPIO27 | 200ms ごとに反転 |
| LED1 | GPIO25 | CAN フレームを 1 つ処理するたびに反転（ID は問わない） |
| LED2 | GPIO26 | CAN ID `0x010` を処理するたびに反転（DLC・内容は問わない） |

### 安全動作

- **受信タイムアウトはありません。** CAN が途絶えても、WS2812 は最後に指定されたパターンを続け、サーボ PWM も最後の値を出し続けます。
- CAN の受信フレームはメインループ 1 周（5ms 待ちを含む）につき 1 フレームずつ処理します。

## CAN 通信

- 1Mbps、標準 ID（11bit）。拡張 ID のフレームは ID が一致しないため処理されません。
- 受信フィルタは全 ID 受信です。

### 受信

| CAN ID | DLC | 内容 |
|---|---|---|
| `0x025` | 1 以上 | WS2812 の点灯パターン指定 |
| `0x200` | 8 | サーボ 0〜7 の角度指令（`M1=0` の場合。`M1=8` なら `0x201`） |
| `0x010` | 任意 | 内容は使わない。受信のたびに GPIO26（FW の LED2）を反転 |

`0x025`（点灯パターン）:

| バイト | 値 | 意味 |
|---|---|---|
| `data[0]` | `0` | 消灯 |
| | `1` | 白 20 秒 / 消灯 5 秒 の繰り返し |
| | `2` | エクストリーム（虹） |
| | `3`〜`255` | 無視（パターンは変わらない） |
| `data[1]`〜 | — | 使わない |

`0x200` / `0x201`（サーボ角度指令。RP23_CANHAT2 ではサーボ用 GPIO が未接続なので出力先はありません）:

- DLC が 8 未満のフレームは無視します。
- `data[i]`（i = 0〜7）がサーボ番号 `M1 + i`（GPIO`4+i`）の指令値です。`0` = 無視（前の値のまま）、`1`〜`255` = 位置。
- パルス幅 [us] = 600 + (値 − 1) × 1900 / 254（整数演算）。詳細は Res2026ServoPWM の Manual.md と同じです。

### 送信

| CAN ID | 周期 | DLC | 内容 |
|---|---|---|---|
| `0x210`（`M1=0`）/ `0x211`（`M1=8`） | 200ms | 8 | サーボの現在の指令値。`data[i]` = サーボ `M1 + i` の値（0 = パルスなし、1〜255） |
| `0x220` | 1 秒 | 1 | 生存通知。`data[0]` = `0x10 + M1`（`M1=0` → `0x10`） |

- 周期はメインループで計っているため目安です。
- この 2 つは Res2026ServoPWM（`M1=0`）と **同じ CAN ID・同じ形式** です。同じバス上に RP23_PWM（`M1=0`）があると、どちらの基板が送ったフレームか区別できません。
- 送信時に MCP25625 の送信バッファ 3 つがすべて使用中だと、そのフレームは再送されずに捨てられます。

## ビルド時パラメータ

### CMake 引数

| 引数 | 値 | 内容 |
|---|---|---|
| `-DM1=` | `0`（既定）/ `8` | サーボの先頭番号。受信するサーボ指令 ID（`0x200` / `0x201`）と送信 ID（`0x210` / `0x211`）、生存通知の値が変わる。0 / 8 以外は警告を出して 0 にする（`cmake/MotorIndex.cmake`） |

リリースサイトでは引数なし（`M1=0`）のビルドだけを配布しています。

### main.cpp の定数

| 定数 | 値 | 内容 |
|---|---|---|
| `WS2812_PIN` | 19 | WS2812 データ出力 GPIO |
| `WS2812_LED_COUNT` | 50 | LED 数 |
| `WS2812_WHITE_ON_MS` | 20000 | パターン 1 の白点灯時間 [ms] |
| `WS2812_WHITE_OFF_MS` | 5000 | パターン 1 の消灯時間 [ms] |
| `CAN_ID_WS2812` | `0x025` | 点灯パターン指定の CAN ID |
| `ws2812_pattern_index` の初期値 | 1 | 起動時のパターン |
| `SERVO_PWM_FIRST_PIN` / `NUM_SERVOS` | 4 / 8 | サーボ PWM の先頭 GPIO / 台数 |
| `SERVO_PWM_CLKDIV` / `SERVO_PWM_WRAP` | 25 / 99999 | サーボ PWM の分周比 / カウンタ最大値 |
| `SERVO_FRAME_US` | 20000 | パルス幅→レベル換算に使う周期 [us] |
| `SERVO_PULSE_MIN_US` / `SERVO_PULSE_MAX_US` | 600 / 2500 | 値 1 / 値 255 のパルス幅 [us] |
| `LED_RUN_PERIOD_MS` | 200 | LED_RUN の反転間隔 [ms] |
| `SERVO_FB_PERIOD_MS` | 200 | 指令値送信の周期 [ms] |
| `STATUS_PRINT_MS` | 500 | デバッグ出力の周期 [ms] |
| `CAN_ID_LED2_TRIGGER` / `CAN_ID_HEARTBEAT` | `0x010` / `0x220` | LED2 反転用 / 生存通知の CAN ID |

サーボ PWM の周波数は、コメントでは 125MHz 前提の 50Hz ですが、システムクロックは Pico SDK 2.2.0 の RP2350 既定（150MHz）のままなので、実際は約 60Hz・パルス幅は設定値の 5/6 になります（Res2026ServoPWM と同じ）。WS2812 の 800kHz は実際のシステムクロックから分周比を計算しているので影響ありません。

## ビルドと書き込み

- Pico SDK 2.2.0（`PICO_BOARD=pico2`）。`ws2812.pio` から PIO ヘッダを生成します。

```
cmake -S . -B build -G Ninja [-DM1=8]
cmake --build build
```

- 出力は `build/FWProgram.elf`（ほかに `.uf2` / `.bin` / `.hex`）。

### 書き込み

RP23_CANHAT2 は RP2350 の `USB_DP` / `USB_DM` が未接続なので、BOOTSEL + .uf2 コピーによる書き込みはできません。
デバッグコネクタ J3（1: SWCLK、2: SWDIO、3: GND、4: UART_TX、5: UART_RX）に CMSIS-DAP（Raspberry Pi Debug Probe など）をつなぎ、OpenOCD で .elf を書き込みます（VS Code の Pico 拡張の Flash タスクと同じ）。

```
openocd -f interface/cmsis-dap.cfg -f target/rp2350.cfg -c "adapter speed 5000; program build/FWProgram.elf verify reset exit"
```

リリースサイトからビルド済み .elf（`M1=0`）をダウンロードできます。

### デバッグ出力

- UART1（TX = GPIO20、RX = GPIO21、115200bps）だけが使えます（J3-4 = UART_TX、J3-5 = UART_RX、J3-3 = GND）。
- CMakeLists.txt では `pico_enable_stdio_usb` も有効ですが、この基板は USB が未接続なので USB CDC は使えません。
- 起動メッセージのほか、500ms ごとにサーボの指令値を出力します。

```
angle: P0=0 P1=0 P2=0 P3=0 P4=0 P5=0 P6=0 P7=0
```
