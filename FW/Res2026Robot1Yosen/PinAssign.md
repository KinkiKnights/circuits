# ピンアサイン
- UART1 TX : GPIO20
- UART1 RX : GPIO21
- Button1 : GPIO23
- Button2 : GPIO24
- LED_RUN : GPIO27
- LED1 : GPIO25
- LED2 : GPIO26

- Motor1FWD : GPIO4
- Motor1BWD : GPIO5
- Motor2FWD : GPIO6
- Motor2BWD : GPIO7
- Motor3FWD : GPIO14
- Motor3BWD : GPIO15
- Motor4FWD : GPIO16
- Motor4BWD : GPIO17

# 基板概要
PWM制御でモータードライバ4子を制御する基板です。
FWDにPWMを出力すると正転、BWDに出力すると逆転します。

# 基板詳細
LED_RUNを200ms周期で明滅させてください。

Button1が押されるとモーター0がDuty0.2で正転します。
Button2が押されるとモーター0がDuty-0.2で逆転します。

100ms毎にupdate_control関数が呼び出され、その中で各モータの出力を計算します。
update_control関数はこちらで実装するので仮としてモーターを動かすサンプルコードのみ入れておいてください。