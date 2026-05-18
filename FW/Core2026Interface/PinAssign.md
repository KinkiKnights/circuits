# ピンアサイン
- UART1 TX : GPIO20
- Button1 : GPIO23
- Button2 : GPIO24
- LED_RUN : GPIO27
- LED1 : GPIO25
- LED2 : GPIO26

- HIT_IO：GPIO16
- CTRL_UART_RX：GPIO17

# 基板詳細
HIT_IOがOFFの時はLED_RUNを1000ms周期で明滅させてください。
HIT_IOがONの時はLED_RUNを200ms周期で明滅させてください。

他の基板から情報を取得・集約して発信する基板です。

基板の生存情報を送信するため、0x220で[0x10]を1秒おきに送信します。
LED1はCANのメッセージを受信するたびに切り替わります。
LED2はHP_UARTもしくはCTRL_UARTを受信すると切り替わります。

受け取ったメッセージはCRLF毎に、UART1_TXに出力してください。

HIT_IOはプルアップ・プルダウン不要です。
