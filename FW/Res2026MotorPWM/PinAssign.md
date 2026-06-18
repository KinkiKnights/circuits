# ピンアサイン
- UART1 TX : GPIO20
- UART1 RX : GPIO21
- Button1 : GPIO23
- Button2 : GPIO24
- LED_RUN : GPIO27
- LED1 : GPIO25
- LED2 : GPIO26

- Motor1PWM : GPIO4
- Motor1FWD : GPIO5
- Motor1REV : GPIO6
- Motor2PWM : GPIO7
- Motor2FWD : GPIO8
- Motor2REV : GPIO9

# 基板概要
PWMを16ポート出力する基板です。




# 基板詳細
LED_RUNを200ms周期で明滅させてください。

モーター2台を制御する基板です。
Button1が押されるとモーターがDuty0.2で正転します。
Button2が押されるとモーターがDuty0.2で逆転します。



基板の生存情報を送信するため、0x220で[0x02+M1]を1秒おきに送信します。
LED1はCANのメッセージを受信するたびに切り替わります。
LED2はID 0x010のメッセージを受信すると切り替わります。
0x010にはDLC=8でモーター8台分の回転情報が入っています。
該当するモーター番号は0~7の範囲で#defineでM1,M2について設定します。

128で停止、255でDuty1で正転、1でDuty-1で逆転します。
0ならメッセージを無視します。
モーターはFWDピンをONすると正転、REVピンをONすると逆転します。PWMピンでデューティーを調整します。
2秒以上メッセージを受信しない場合、Dutyは強制的に0になります。

