# ピンアサイン
- UART for Debug : GPIO20,21（stdio: TX=GPIO20 のみ使用可。ビルドは `PICO_STDIO_UART_NO_RX`）
- UART for ESP : GPIO0(TX), GPIO1(RX) — **115200 8N1**。ロボット側 ESP の **UART1** と接続
  （ESP32-C3: ESP TX=GPIO21→本基板 RX=GP1 / ESP RX=GPIO20←本基板 TX=GP0。ESP32-S3 は TX=GPIO43 / RX=GPIO44）
- Button1 : GPIO23
- Button2 : GPIO24
- LED_RUN : GPIO27
- LED1 : GPIO25
- LED2 : GPIO26（CRC 検証を通ったフレームを 1 つ CAN 送信するたびにトグル）
- LED3(RXfromESP) : GPIO3（ESP UART でバイト受信のたびにトグル）
- LED4(Failsafe) : GPIO4（**フェイルセーフ作動中**＝有効フレームが途切れている間 点灯）

- HIT_IO : GPIO14（プルアップ・プルダウン不要）

# ESP シリアルフォーマット
[ESP-NOW Gamepad Bridge](https://g2e.s-phere.dev/docs) の device 側 UART 仕様に準拠する。
詳細は `docs/ESP-NOW_Gamepad_Bridge.md`、実装は `include/bridge/cobs_crc8.hpp`。

- payload **10 byte** + CRC-8 **1 byte** を **COBS** 符号化し、**0x00** で区切って送受信する
- CRC-8 は payload 10 byte に対して計算（poly `0x07` / init `0x00`）

| payload | 内容 |
|---------|------|
| `[0]` | kind（`0xA1`=USB(PC)側入力＝ゲームパッド / `0xA2`=UART 側入力） |
| `[1..2]` | ボタン 16bit（`[1]`=bit0-7, `[2]`=bit8-15） |
| `[3][4]` | 左スティック X / Y（int8, -127..127） |
| `[5][6]` | 右スティック X / Y（int8, -127..127） |
| `[7][8]` | LT / RT（u8, 0..255） |
| `[9]` | seq（フレーム毎に +1） |

ボタンビット: 0=左 1=上 2=右 3=下 4=X 5=Y 6=B 7=A 8=LB 9=RB 10=L3 11=R3 12=View 13=Menu 14=Home 15=予約

# CAN マッピング（ESP フレーム → CAN）
payload の `[1..8]` 8 バイトをそのまま CAN データとして送出する。

| kind | CAN ID | DLC | データ |
|------|--------|-----|--------|
| `0xA1` ゲームパッド | **0x10** | 8 | payload `[1..8]` |
| `0xA2` UART 側入力 | **0x11** | 8 | payload `[1..8]` |

CRC 不一致・COBS 不正・長さ不正・未知の kind のフレームは破棄する（次の `0x00` まで再同期）。

# フェイルセーフ
仕様書「フェイルセーフ」節に従い、device 側（本基板）で実装する。

- `0xA1` の有効フレームが **250ms**（`FAILSAFE_TIMEOUT_MS`）来なければ中立指令を送出し、LED4 を点灯
- seq が **停滞・重複**（前回と同じ値）したフレームは新しい入力として扱わない → 続けばタイムアウトへ
- seq の**欠落**はカウントして 1 秒ごとのデバッグ出力に載せる
- 中立指令は復帰まで **100ms** ごとに再送する
  - 通常時: CAN `0x10` に全 0（ボタン解放・スティック中立・トリガ 0）
  - オフラインモード時: CAN `0x010` に `128,128`

# 基板詳細
HIT_IOがOFFの時はLED_RUNを1000ms周期で明滅させてください。
HIT_IOがONの時はLED_RUNを200ms周期で明滅させてください。

他の基板から情報を取得・集約して発信する基板です。

基板の生存情報を送信するため、**0x220** で **[0x10]** を1秒おきに送信します。
LED1はCANのメッセージを受信するたびに切り替わります。

ESP から解釈した各フレームは、デバッグ用に **UART TX(GPIO20)** へ CRLF 終端の 1 行で出力します（`DEBUG_PRINTF` 有効時）。
1 秒ごとの生存情報の行には、リンク状態と各種エラーカウンタ（CRC/長さ/kind/seq 重複/seq 欠落/COBS/リング溢れ）も出力します。

HIT_IOはプルアップ・プルダウン不要です。

# オフライン実行モード
起動時に Button1+Button2 を同時押下していると、通常の 0x10/0x11 ブリッジを行わず、
payload `[3]`(左X) / `[5]`(右X) を CAN `0x010` のモーター 0,1 指令（中心 128・最大 Duty 0.2）として送出します。
