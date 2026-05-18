# ピンアサイン
- UART1 TX : GPIO20
- Button1 : GPIO23
- Button2 : GPIO24
- LED_RUN : GPIO27
- LED1 : GPIO25
- LED2 : GPIO26

- HIT_IO：GPIO16
- CTRL_UART_RX：GPIO17

- ADC6 / GPIO46（アナログ入力）
- ADC7 / GPIO47（アナログ入力）

# ボード設定（ビルド / SDK）
- プロジェクトは Pico2 系をベースにしているが、本基板は **RP2350B（QFN-80）向けの GPIO/ADC マッピング** を使う（`PICO_BOARD=rp2350_80pin`、`PICO_RP2350A=0`）。
- Pico SDK 上では **PICO_RP2350A=0** のときのみ `GPIO30`〜`GPIO47` と **ADC0〜7（GPIO40〜GPIO47）** が有効になる。

# ADC（RP2350B / PICO_RP2350A=0）
- ADC0〜ADC7 → GPIO40〜GPIO47（`adc_gpio_init`。**GPIO46/47 は ADC6/7**）
- ADC 入力番号 8 → **内部温度センサ**（GPIO ではない）

# 基板詳細
HIT_IOがOFFの時はLED_RUNを1000ms周期で明滅させてください。
HIT_IOがONの時はLED_RUNを200ms周期で明滅させてください。

他の基板から情報を取得・集約して発信する基板です。

基板の生存情報を送信するため、0x220で[0x10]を1秒おきに送信します。
LED1はCANのメッセージを受信するたびに切り替わります。
LED2はHP_UARTもしくはCTRL_UARTを受信すると切り替わります。

受け取ったメッセージはCRLF毎に、UART1_TXに出力してください。

HIT_IOはプルアップ・プルダウン不要です。
