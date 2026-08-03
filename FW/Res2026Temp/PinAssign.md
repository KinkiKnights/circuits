# ピンアサイン
- UART1 TX : GPIO20
- UART1 RX : GPIO21
- Button1 : GPIO23
- Button2 : GPIO24
- LED_RUN : GPIO27
- LED1 : GPIO25
- LED2 : GPIO26

- Motor1Relay_A : GPIO14
- Motor1Relay_B : GPIO15
- Motor2Relay_A : GPIO16
- Motor2Relay_B : GPIO17

# 基板詳細
LED_RUNを200ms周期で明滅させてください。
モーター2台をリレー制御する基板です。

Button1が押されるとモーターが正転します。
Button2が押されるとモーターが逆転します。
基板の生存情報を送信するため、0x220で[0x010]を1秒おきに送信します。


LED1はCANのメッセージを受信するたびに切り替わります。
LED2はID 0x010のメッセージを受信すると切り替わります。
0x010にはDLC=8でモーター8台分の回転情報が入っています。
該当するモーター番号は0~7の範囲で#defineでM1,M2について設定します。

0で無視、1で正転、2で逆転、その他で停止します。
2秒以上メッセージを受信しないかつボタン操作がない場合停止状態になります。

