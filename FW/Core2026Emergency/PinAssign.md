# ピンアサイン
- UART1 TX : GPIO20
- UART1 RX : GPIO21
- Button1 : GPIO23
- Button2 : GPIO24
- LED_RUN : GPIO27
- LED1 : GPIO25
- LED2 : GPIO26

- LedFor Relay : [45,2,44,6]
- Relay Out：[3,1,43,42]
- Emergency Input：GPIO15
- LED_FB：36
- LED EPBCAN:38
- LED_Remote:4
- LED_ALL：41

# 基板詳細
LED_RUNを200ms周期で明滅させてください。

非常停止回路を制御する基板です。
Button1が押されるとLED_RemoteをONします
Button2が押されるとLED_RemoteをOFFします
EmergencyInputの状態に合わせてLED_FBをON・OFFします。
RelayOutにLED_Remoteの状態を出力します。
LED_ALLにLED_FBとLED_RemoteのANDを出力します。
LED_ALLは50ms周期で点滅させてください

基板の生存情報を送信するため、0x220で[0x01]を1秒おきに送信します。
また、0x002で[LED_ALL, LED_FB, RelayOut]を1秒おきに送信してください。(各値0 or 1)


LED1はCANのメッセージを受信するたびに切り替わります。
0x001でDLC1のデータを受信します。
LED2はID 0x001のメッセージを受信すると切り替わります。
受信したデータが0ならLED_RemoteをOFFします。
受信したデータが1ならLED_RemoteをONします。
