# 無線 CAN ブリッジ FW（WirelessCan）

## 概要

基板上の XIAO ESP32-S3 から UART で届く 9 バイトのシリアルフレームを、CAN フレームに変換して送信するファームウェアです。

- 通常モード: 種別 `0x01`（コントローラ）→ CAN ID `0x10`、種別 `0x02`（コマンド）→ CAN ID `0x11`。ペイロード 8 バイトをそのまま送ります。
- オフライン実行モード（起動時に Button1 + Button2 を押したまま）: コントローラフレームのスティック値からモーター指令を作り、CAN ID `0x010` で送ります（最大 Duty 約 0.2 相当に制限）。
- 1 秒ごとにハートビート（ID `0x220`、`[0x10]`）を送信します。
- RP2350 から ESP32 への送信はありません（UART は受信のみ使用）。
- CAN 制御（MCP25625）はコア 1、UART 受信の解析と LED 制御はコア 0 で動きます。

## 対応基板

- **RP23_WirelessCAN**
  - RP2350 QFN-80（U4）
  - XIAO ESP32-S3（U3）: UART で U4 と接続
  - CAN コントローラ: MCP25625（U5、16 MHz 発振子 Y2）

ESP32-S3 側の FW はこのディレクトリには含まれていません。

## ピンアサイン

| 機能 | GPIO | 基板上の名前 | 備考 |
|------|------|--------------|------|
| ESP UART TX（RP2350 → ESP） | GPIO0 | `ESP<UART` | UART0。XIAO の GPIO44（D7 / RX）へ接続。FW からは送信しない |
| ESP UART RX（ESP → RP2350） | GPIO1 | `ESP>UART` | UART0、115200 bps 8N1。XIAO の GPIO43（D6 / TX）から |
| （ESP 設定） | GPIO2 | `ESP_CONFIG` | 1 kΩ 経由で XIAO の GPIO3（D2）へ。FW では未使用 |
| LED3（ESP 受信表示、FW: `LED_ESP_RX`） | GPIO3 | `Net-(U4-GPIO3)`（名前なし、D8） | |
| LED4（非常停止表示、FW: `LED_EMERG`） | GPIO4 | `Net-(U4-GPIO4)`（名前なし、D9） | |
| （LED） | GPIO5 | `Net-(U4-GPIO5)`（名前なし、D10） | FW では未使用 |
| HIT_IO | GPIO14 | 未接続（`unconnected-(U4-GPIO14-Pad13)`） | 入力。プルアップ/プルダウンは FW で設定しない |
| デバッグ UART TX | GPIO20 | `UART_TX` | UART1（stdio）。J6-4 |
| （デバッグ UART RX） | GPIO21 | `UART_RX` | J6-5。FW では未使用（`PICO_STDIO_UART_NO_RX=1`） |
| Button1 | GPIO23 | `SW1` | 押下時 HIGH として読む。基板は 10 kΩ プルダウン＋押下で 3.3V。FW は内部プルアップも有効にしている |
| Button2 | GPIO24 | `SW2` | 同上 |
| LED_RUN（FW 名） | GPIO27 | `LED3` | FW の LED_RUN は基板の LED3 |
| LED1（FW 名） | GPIO25 | `LED2` | **FW の LED1 は基板の LED2** |
| LED2（FW 名） | GPIO26 | `LED1` | **FW の LED2 は基板の LED1** |
| CAN SPI MISO | GPIO28 | `CAN_SPIRX` | SPI1、10 MHz |
| CAN SPI CS | GPIO29 | `CAN_SPICS` | |
| CAN SPI SCK | GPIO30 | `CAN_SPISCK` | |
| CAN SPI MOSI | GPIO31 | `CAN_SPITX` | |
| CAN リセット | GPIO32 | `Net-(U4-GPIO32)` → 10 kΩ → `CAN_RST` | 起動時に HIGH を出力 |
| （CAN 割り込み） | GPIO33 | `CAN_INT` | FW では未使用（ポーリング） |
| （CAN RX0BF） | GPIO34 | `CAN_RX0BF_INT` | FW では未使用 |
| （CAN RX1BF） | GPIO35 | `CAN_RX1BF_INT` | FW では未使用 |

FW 内の LED3 / LED4 という呼び名（GPIO3 / GPIO4）は、基板のネット名 `LED3`（GPIO27）とは別物です。

## 動作

### 起動時

1. `stdio_init_all()`（デバッグ出力用 UART1 を初期化）
2. コア 1 を起動（CAN 初期化とループ。詳細は「通信」）
3. ボタン・HIT_IO 入力、LED 出力（すべて LOW）、ESP 用 UART0（115200 bps 8N1、FIFO 有効、受信割り込み有効）を初期化
4. オフライン実行モードの判定（「ボタン操作」参照）
5. モードに応じて次のどちらかをデバッグ出力し、メインループへ
   - 通常: `WirelessCAN: ESP UART (GP0/1) 115200 baud -> CAN 0x10 / 0x11, heartbeat 0x220`
   - オフライン: `WirelessCAN: OFFLINE mode (Btn1+2 at boot) -> CAN 0x010 motors 0,1 max duty 0.2`

メインループは「処理 + `sleep_ms(2)`」で回り、毎ループ次を行います。

- HIT_IO の状態に応じて LED_RUN をトグル
- CAN 受信バッファを空にする（LED1 をトグル）
- UART 受信リングバッファからバイトを取り出してフレームを解析し、CAN 送信
- 1000 ms 以上経過していればハートビート送信

### ボタン操作

起動時（初期化直後）に **Button1 と Button2 が 200 ms の間ずっと押されている**と、オフライン実行モードになります。途中で片方でも離れていると通常モードです。モードは電源を切る（リセットする）まで変わりません。

起動後のボタン操作による動作はありません。

### LED 表示

| LED（FW 名 / 基板名） | GPIO | 表示 |
|------|------|------|
| LED_RUN / `LED3` | GPIO27 | HIT_IO が HIGH なら 200 ms ごと、LOW なら 1000 ms ごとにトグル |
| LED1 / `LED2` | GPIO25 | CAN フレームを 1 つ受信するたびにトグル（ID を問わない） |
| LED2 / `LED1` | GPIO26 | ESP からのフレームを 1 つ CAN 送信用に処理するたびにトグル（通常モード: `0x01`/`0x02`、オフライン: `0x01` のみ） |
| LED3（ESP 受信）/ D8 | GPIO3 | ESP UART で 1 バイト受信するたびにトグル（割り込み内） |
| LED4（非常停止）/ D9 | GPIO4 | 種別 `0x01` のフレームを受けたとき、ペイロード先頭バイトの bit7 が 0 なら点灯、1 なら消灯。次の `0x01` フレームまで状態を保持 |

### 安全動作・タイムアウト

- ESP からの受信が途絶えたときのタイムアウト処理はありません。CAN へはフレームを受信したときだけ送信し、最後のフレームを繰り返し送ることもありません（受信が止まると CAN 送信も止まり、LED4 は最後の状態のままです）。
- 非常停止の判定（`0x01` ペイロード先頭バイトの bit7 = 0）は、通常モードでは LED4 の表示のみで、CAN へはペイロードをそのまま送ります。オフライン実行モードでは、非常停止時に両モーターの指令を中立（128）にします。

## 通信

### UART（ESP32 とのシリアルフレーム）

| 項目 | 値 |
|------|----|
| UART | UART0（RX = GPIO1、TX = GPIO0） |
| 設定 | 115200 bps、8 bit、パリティなし、ストップ 1 bit |
| 方向 | ESP32 → RP2350 のみ（RP2350 からは送信しない） |

**フレーム形式**（9 バイト固定、チェックサム・終端なし）

| バイト | 内容 |
|--------|------|
| 0 | 種別: `0x01` = コントローラ、`0x02` = コマンド |
| 1–8 | ペイロード 8 バイト（以下 `payload[0]`〜`payload[7]`） |

- 受信は割り込みで 512 バイトのリングバッファに入れ、メインループで最大 384 バイトの解析バッファへ移します。リングバッファが満杯の間に届いたバイトは捨てます。解析バッファが満杯になると古い側の 192 バイトを捨てます。
- 解析バッファの先頭が `0x01` または `0x02` で 9 バイト以上たまっていれば 1 フレームとして処理し、それ以外の先頭バイトは 1 バイトずつ捨てて再同期します（ASCII 文字などの読み飛ばし用）。
- ペイロードの中身は FW では解釈せず、次の 2 点だけを使います。
  - `payload[0]` の bit7: 1 = 通常、0 = 非常停止（LED4 とオフラインモードで使用）
  - オフラインモードでのみ `payload[4]`、`payload[6]` をスティック値として使用（「CAN 送信」参照）
- `main.cpp` のコメントでは `docs/WebESPシリアルフォーマット.md` を参照していますが、このファイルはリポジトリにありません。

### CAN 共通

- コントローラ: MCP25625（SPI1、10 MHz）、ビットレート **1 Mbps**（発振子 16 MHz 設定）
- 標準 ID（11 bit）で送信
- 受信フィルタ: マスク 0 / フィルタ 0 を 0 に設定（全 ID 受信）
- コア 1 がポーリングで送受信します（割り込みピンは未使用）。エラーフラグ検出時は RXnOVR / MERR / ERRIF をクリアします。
- 送受信はそれぞれ 100 段のリングバッファ経由（実際に格納できるのは 99 件）。バッファが満杯のとき、また MCP25625 の送信バッファ 3 つがすべて使用中のときは、そのフレームを捨てます。
- CAN 初期化（リセット・ビットレート・フィルタ・ノーマルモード）のいずれかに失敗すると、`CAN reset failed` などを出力してコア 1 が終了し、以後 CAN の送受信は行われません。

### CAN 送信

#### 通常モード

ESP からフレームを 1 つ受け取るたびに 1 フレーム送信します（周期は ESP 側の送信に従います）。

| シリアル種別 | CAN ID | DLC | data[0..7] |
|--------------|--------|-----|------------|
| `0x01` コントローラ | `0x10`（`CAN_ID_CONTROLLER`） | 8 | `payload[0..7]` をそのまま |
| `0x02` コマンド | `0x11`（`CAN_ID_COMMAND`） | 8 | `payload[0..7]` をそのまま |

#### オフライン実行モード

種別 `0x01` のフレームを受け取るたびに 1 フレーム送信します。種別 `0x02` は無視します（ID `0x11` は送りません）。

| 項目 | 値 |
|------|----|
| ID | `0x010`（`CAN_ID_MOTOR_CMD`。通常モードのコントローラ ID `0x10` と同じ値） |
| DLC | 8 |

| バイト | 内容 | 型 |
|--------|------|----|
| 0 | モーター 0 指令（`payload[4]` から変換） | uint8（128 = 停止） |
| 1 | モーター 1 指令（`payload[6]` から変換） | uint8（128 = 停止） |
| 2–7 | 0 固定 | — |

変換式（整数演算、除算は 0 方向への切り捨て）:

```
指令 = 128 + (スティック − 128) × 2 / 10
```

- スティック 0 → 103、128 → 128、255 → 153（出力範囲 103〜153）
- `payload[0]` の bit7 が 0（非常停止）のときは、スティック値に関係なく両方 128
- コード内コメントでは、受け側のモーター FW（Res2026MotorANY）が `duty = |値 − 128| × 2`（最大 255）と解釈する前提で、最大 Duty を約 0.2 に制限する設計とされています。

#### ハートビート（ID `0x220`）

通常モード・オフラインモードとも送信します。

| 項目 | 値 |
|------|----|
| ID | `0x220`（`CAN_ID_HEARTBEAT`） |
| DLC | 1 |
| 周期 | 1000 ms |
| data[0] | `0x10` 固定 |

### CAN 受信

全 ID を受信しますが、内容は使いません。受信するたびに LED1（GPIO25）をトグルするだけです。

### I2C

使用していません。

## ビルド時パラメータ

`main.cpp` の `#define`:

| 名前 | 値 | 意味 |
|------|----|------|
| `DEBUG_PRINTF` | 定義あり | 定義されているとフレームごと・ハートビートごとにデバッグ出力する |
| `ESP_UART_BAUD` | 115200 | ESP との UART ボーレート |
| `ESP_HDR_CONTROLLER` / `ESP_HDR_COMMAND` | `0x01` / `0x02` | シリアルフレームの種別 |
| `CAN_ID_CONTROLLER` | `0x10` | コントローラフレームの送信 ID |
| `CAN_ID_COMMAND` | `0x11` | コマンドフレームの送信 ID |
| `CAN_ID_MOTOR_CMD` | `0x010` | オフラインモードのモーター指令 ID |
| `CAN_ID_HEARTBEAT` | `0x220` | ハートビート ID |
| `CTRL_IDX_STICK_LX` / `CTRL_IDX_STICK_RX` | 4 / 6 | オフラインモードで使うペイロード位置 |
| `CTRL_STICK_CENTER` | 128 | スティック・モーター指令の中立値 |
| `OFFLINE_MAX_DUTY_NUM` / `OFFLINE_MAX_DUTY_DEN` | 2 / 10 | オフラインモードの指令スケール（2/10） |
| `ESP_UART_RING_SIZE` | 512 | UART 受信リングバッファサイズ |
| `PARSE_BUF_MAX` | 384 | フレーム解析バッファサイズ |

CMake 引数: なし（基板ごとに切り替えるパラメータはありません）。

## ビルドと書き込み

- Pico SDK 2.2.0（toolchain 14_2_Rel1）
- `PICO_BOARD=rp2350_80pin`。`boards/rp2350_80pin.h` のカスタムボード定義（RP2350B / 48 GPIO、`PICO_BOARD_HEADER_DIRS` で指定）を使います。さらに `PICO_RP2350A=0` をコンパイル定義で強制しています。
- ビルド:

  ```
  cmake -S . -B build -G Ninja
  cmake --build build
  ```

  生成物は `build/FWProgram.elf`（プロジェクト名 `FWProgram`。.uf2 なども同時に生成されます）。`old/` 以下のファイルはビルドに含まれません。
- 書き込み: RP23 系の基板は RP2350 の USB_DP / USB_DM が未接続のため、BOOTSEL での .uf2 コピーはできません。基板のデバッグコネクタ J6（1: SWCLK、2: SWDIO、3: GND、4: UART_TX、5: UART_RX）に CMSIS-DAP（Raspberry Pi Debug Probe など）をつなぎ、OpenOCD で .elf を書き込みます（VS Code の Pico 拡張の Flash タスクと同じ内容です）。

  ```
  openocd -f interface/cmsis-dap.cfg -f target/rp2350.cfg -c "adapter speed 5000; program build/FWProgram.elf verify reset exit"
  ```

  ビルド済みの .elf はリリースサイトからダウンロードできます。
- デバッグ出力（printf）は UART のみです: UART1 TX = GPIO20（J6-4）、ボーレートは SDK 既定（115200 bps）。受信は無効（`PICO_STDIO_UART_NO_RX=1`）。CMakeLists.txt では USB CDC（`pico_enable_stdio_usb`）も有効になっていますが、この基板では USB が未接続のため使えません。
- デバッグ出力の内容（`DEBUG_PRINTF` 有効時、行末 CRLF）:

  ```
  ESP->CAN id=0x010 dlc=8 xx xx xx xx xx xx xx xx      ← 通常モードでフレームを送るたび（id は 0x010 / 0x011 と表示）
  OFFLINE ESP->CAN id=0x010 m0=<指令0> m1=<指令1> (stick <payload[4]>,<payload[6]>)   ← オフラインモード
  HB CAN 0x220 [10]                                    ← ハートビート送信ごと
  ```
