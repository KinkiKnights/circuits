# PWM サーボ 8ch FW（Res2026ServoPWM）

## 概要

RC サーボ 8 台に PWM パルスを出力する FW です。
CAN の角度指令（8 台分 / 1 フレーム）を受けて各サーボのパルス幅を設定し、現在の指令値を CAN で返します。
サーボは全体で 16 台（番号 0〜15）を想定しており、ビルド時の `M1` で「0〜7 を担当（CAN `0x200`）」か「8〜15 を担当（CAN `0x201`）」かを選びます。
基板上のボタンで全サーボを少しずつ動かすこともできます。

## 対応基板

- RP23_PWM（サーボ出力 J4〜J7、CAN J1 / J2、デバッグ J9）

サーボ 16 台を使う場合は、`M1=0` と `M1=8` でビルドした FW をそれぞれ書き込んだ RP23_PWM を 2 枚使います。

## ピンアサイン

| 機能 | GPIO | 基板上の名前 | 備考 |
|---|---|---|---|
| サーボ PWM 1 | GPIO4 | `PWM1` | サーボ番号 `M1+0`。フォトカプラ U3 経由で `PWMO1`（J4-1） |
| サーボ PWM 2 | GPIO5 | `PWM2` | サーボ番号 `M1+1`。`PWMO2`（J4-2） |
| サーボ PWM 3 | GPIO6 | `PWM3` | サーボ番号 `M1+2`。`PWMO3`（J5-1） |
| サーボ PWM 4 | GPIO7 | `PWM4` | サーボ番号 `M1+3`。`PWMO4`（J5-2） |
| サーボ PWM 5 | GPIO8 | `PWM5` | サーボ番号 `M1+4`。フォトカプラ U4 経由で `PWMO5`（J6-1） |
| サーボ PWM 6 | GPIO9 | `PWM6` | サーボ番号 `M1+5`。`PWMO6`（J6-2） |
| サーボ PWM 7 | GPIO10 | `PWM7` | サーボ番号 `M1+6`。`PWMO7`（J7-1） |
| サーボ PWM 8 | GPIO11 | `PWM8` | サーボ番号 `M1+7`。`PWMO8`（J7-2） |
| ボタン1 | GPIO23 | `SW1` | 押下で HIGH（基板は 10kΩ プルダウン、押下で 1kΩ 経由 3.3V）。FW は内蔵プルアップを有効にしている |
| ボタン2 | GPIO24 | `SW2` | 同上 |
| LED_RUN | GPIO27 | `LED3` | FW の LED_RUN は基板のネット名 LED3 |
| LED1 | GPIO25 | `LED2` | FW の LED1 は基板のネット名 LED2 |
| LED2 | GPIO26 | `LED1` | FW の LED2 は基板のネット名 LED1 |
| デバッグ UART TX / RX | GPIO20 / GPIO21 | `UART_TX` / `UART_RX` | UART1、115200bps（J9-4 / J9-5） |
| CAN SPI MISO | GPIO28 | `CAN_SPIRX` | MCP25625 (U7) SO。SPI1 |
| CAN SPI CS | GPIO29 | `CAN_SPICS` | MCP25625 ~CS |
| CAN SPI SCK | GPIO30 | `CAN_SPISCK` | MCP25625 SCK |
| CAN SPI MOSI | GPIO31 | `CAN_SPITX` | MCP25625 SI |
| CAN リセット | GPIO32 | `CAN_RST`（10kΩ 経由） | 起動時に HIGH を出力 |

GPIO の PWM スライスは GPIO4/5 = スライス 2、GPIO6/7 = 3、GPIO8/9 = 4、GPIO10/11 = 5 です。

この FW で使っていない基板上のピン: `GPIO1`〜`GPIO4`（GPIO12〜15、J10 / J11）、`PowerON`（GPIO16）、`CAN_INT` / `CAN_RX0BF_INT` / `CAN_RX1BF_INT`（GPIO33〜35。CAN は割り込みを使わずポーリングで受信）。

## 動作

### 起動時

1. 標準入出力（UART1 と USB）を初期化します。
2. コア1 で CAN（MCP25625）を初期化します: リセットピン HIGH → 200ms 待ち → 1Mbps（16MHz 発振子）、受信フィルタは全 ID 受信、ノーマルモード。
3. ボタン・LED の GPIO を初期化し、LED はすべて消灯します。
4. サーボ PWM を初期化します。全サーボの指令値は `0`（パルス出力なし、Duty 0）です。
5. 次のメッセージをデバッグ出力に出します。

```
Res2026ServoPWM Ready (M1=0, cmd=0x200, fb=0x210)
PWM period=20000us min_on=600us max_on=2500us
```

（`M1=8` の場合は `cmd=0x201, fb=0x211`）

CAN の初期化に失敗した場合は `CAN reset failed` / `CAN bitrate failed` / `CAN filter mask failed` / `CAN filter failed` / `CAN Normal mode failed` のいずれかを出力し、CAN の送受信は行われません（サーボ・ボタン・LED_RUN の処理は続きます）。

### ボタン操作

| 操作 | 動作 |
|---|---|
| ボタン1 を押している間 | 50ms ごとに全 8 台の指令値を +1（最大 255） |
| ボタン2 を押している間 | 50ms ごとに全 8 台の指令値を −1（最小 0） |
| 両方押す | ボタン1 が優先（+1） |

- まだ一度も指令を受けていない（CAN・ボタンとも）サーボは、中央値 `127` から増減を始めます（最初の 1 ステップで 128 または 126）。
- 一度指令を受けたサーボは現在値から増減します。ボタン2 で `0` まで下げるとそのサーボのパルス出力は止まります。
- 1 ステップ 50ms なので、0〜255 の全範囲を動かすのに約 13 秒かかります。
- ボタンで変えた値は CAN の指令（値 1〜255）が来れば上書きされます。

### LED 表示

| LED（FW 名 / 基板名） | 表示 |
|---|---|
| LED_RUN / `LED3` | 200ms ごとに反転（周期 400ms の点滅）。動作中の目印 |
| LED1 / `LED2` | CAN フレームを 1 つ受信するたびに反転（ID は問わない） |
| LED2 / `LED1` | CAN ID `0x010` を受信するたびに反転（DLC・内容は問わない） |

### 安全動作

- **受信タイムアウトはありません。** CAN の指令が途絶えても、各サーボは最後の指令値のパルスを出し続けます。
- 起動直後、指令を受けるまでは全サーボともパルスを出しません（Duty 0）。
- 一度パルスを出し始めたサーボを CAN から止める（指令値 0 に戻す）方法はありません（CAN の値 0 は「変更しない」の意味）。ボタン2 で 0 まで下げるか、リセットします。

## CAN 通信

- 1Mbps、標準 ID（11bit）。拡張 ID のフレームは ID が一致しないため処理されません。
- 受信フィルタは全 ID 受信です。

### 受信

| CAN ID | DLC | 内容 |
|---|---|---|
| `0x200` | 8 | サーボ 0〜7 の角度指令（`M1=0` でビルドした基板のみ処理） |
| `0x201` | 8 | サーボ 8〜15 の角度指令（`M1=8` でビルドした基板のみ処理） |
| `0x010` | 任意 | 内容は使わない。受信のたびに LED2（基板 `LED1`）を反転 |

角度指令（`0x200` / `0x201`）:

- DLC が 8 未満のフレームは無視します。
- `data[i]`（i = 0〜7）がサーボ番号 `M1 + i`（基板の `PWM(i+1)`）の指令値です。

| 値 | 意味 |
|---|---|
| `0` | 無視（そのサーボは前の値のまま） |
| `1`〜`255` | 位置指令。1 が最小パルス幅、255 が最大パルス幅 |

パルス幅への換算（整数演算、小数点以下切り捨て）:

```
パルス幅[us] = 600 + (値 - 1) × (2500 - 600) / 254
PWM レベル   = パルス幅[us] × 100000 / 20000   （= パルス幅 × 5、WRAP = 99999）
```

| 値 | 設定上のパルス幅 |
|---|---|
| 1 | 600us |
| 127 | 1542us |
| 255 | 2500us |

※ 実際に出るパルス幅と周期は「ビルド時パラメータ」の注記を参照してください。

### 送信

| CAN ID | 周期 | DLC | 内容 |
|---|---|---|---|
| `0x210`（`M1=0`）/ `0x211`（`M1=8`） | 200ms | 8 | 現在の指令値。`data[i]` = サーボ `M1 + i` の値（0 = パルス出力なし、1〜255 = 位置） |
| `0x220` | 1 秒 | 1 | 生存通知。`data[0]` = `0x10 + M1`（`M1=0` → `0x10`、`M1=8` → `0x18`） |

- 周期はメインループ（1 周ごとに 5ms 待つ）で計っているため、目安です。
- 送信時に MCP25625 の送信バッファ 3 つがすべて使用中だと、そのフレームは再送されずに捨てられます。

## ビルド時パラメータ

### CMake 引数

| 引数 | 値 | 内容 |
|---|---|---|
| `-DM1=` | `0`（既定）/ `8` | 担当する先頭サーボ番号。`0`: サーボ 0〜7・受信 `0x200`・送信 `0x210`。`8`: サーボ 8〜15・受信 `0x201`・送信 `0x211`。0 / 8 以外を指定すると警告を出して 0 にします（`cmake/MotorIndex.cmake`） |

### main.cpp の定数

| 定数 | 値 | 内容 |
|---|---|---|
| `SERVO_PWM_FIRST_PIN` | 4 | サーボ 1 台目の GPIO（以降 8 本連続） |
| `NUM_SERVOS` | 8 | サーボ台数 |
| `SERVO_PWM_CLKDIV` | 25 | PWM クロック分周比 |
| `SERVO_PWM_WRAP` | 99999 | PWM カウンタの最大値 |
| `SERVO_FRAME_US` | 20000 | パルス幅→レベル換算に使う周期 [us]（50Hz 想定） |
| `SERVO_PULSE_MIN_US` | 600 | 値 1 のパルス幅 [us] |
| `SERVO_PULSE_MAX_US` | 2500 | 値 255 のパルス幅 [us] |
| `SERVO_ANGLE_CENTER` | 127 | ボタン操作を始めるときの初期値 |
| `BUTTON_STEP` / `BUTTON_STEP_MS` | 1 / 50 | ボタン 1 ステップの増減量 / 間隔 [ms] |
| `LED_RUN_PERIOD_MS` | 200 | LED_RUN の反転間隔 [ms] |
| `SERVO_FB_PERIOD_MS` | 200 | 指令値（`0x210` / `0x211`）の送信周期 [ms] |
| `STATUS_PRINT_MS` | 500 | デバッグ出力の周期 [ms] |
| `CAN_ID_LED2_TRIGGER` | `0x010` | LED2 を反転させる CAN ID |
| `CAN_ID_HEARTBEAT` | `0x220` | 生存通知の CAN ID |

**PWM 周波数についての注記:** コード中のコメントは「125MHz / (25 × 100000) = 50Hz」として書かれています。
しかしこの FW はシステムクロックを設定しておらず、Pico SDK 2.2.0 の RP2350 の既定システムクロックは 150MHz です。
そのため実際の出力は **周期約 16.7ms（60Hz）**、パルス幅は設定値の **5/6**（600us → 500us、1542us → 約 1285us、2500us → 約 2083us）になります。
周波数・パルス幅を変えるときは、`SERVO_PWM_CLKDIV`・`SERVO_PWM_WRAP`・`SERVO_FRAME_US` の関係（`SERVO_FRAME_US` = 実際の PWM 周期）が合うように変更してください。

## ビルドと書き込み

- Pico SDK 2.2.0（`PICO_BOARD=pico2`）

```
cmake -S . -B build -G Ninja            # サーボ 0〜7 担当（M1=0）
cmake -S . -B build -G Ninja -DM1=8     # サーボ 8〜15 担当
cmake --build build
```

- 出力は `build/FWProgram.elf`（ほかに `.uf2` / `.bin` / `.hex`）。

### 書き込み

RP23_PWM は RP2350 の `USB_DP` / `USB_DM` が未接続なので、BOOTSEL + .uf2 コピーによる書き込みはできません。
デバッグコネクタ J9（1: SWCLK、2: SWDIO、3: GND、4: UART_TX、5: UART_RX）に CMSIS-DAP（Raspberry Pi Debug Probe など）をつなぎ、OpenOCD で .elf を書き込みます（VS Code の Pico 拡張の Flash タスクと同じ）。

```
openocd -f interface/cmsis-dap.cfg -f target/rp2350.cfg -c "adapter speed 5000; program build/FWProgram.elf verify reset exit"
```

リリースサイトから `M1=0` 用と `M1=8` 用の 2 種類のビルド済み .elf をダウンロードできます。基板の担当範囲に合わせて選んでください。

### デバッグ出力

- UART1（TX = GPIO20、RX = GPIO21、115200bps）だけが使えます（J9-4 = UART_TX、J9-5 = UART_RX、J9-3 = GND）。
- CMakeLists.txt では `pico_enable_stdio_usb` も有効ですが、この基板は USB が未接続なので USB CDC は使えません。
- 起動メッセージのほか、500ms ごとに全サーボの指令値を出力します。

```
angle: P0=0 P1=0 P2=0 P3=0 P4=0 P5=0 P6=0 P7=0
```

（`P` の番号はサーボ番号 `M1 + i`。`M1=8` なら `P8`〜`P15`）
