# ピンアサイン
- UART1 TX : GPIO20
- UART1 RX : GPIO21
- Button1 : GPIO23
- Button2 : GPIO24
- LED_RUN : GPIO27
- LED1 : GPIO25
- LED2 : GPIO26

- MotorAH : GPIO3  (PWM 10kHz)
- MotorAL : GPIO4  (回転方向・ON/OFF)
- MotorBH : GPIO5  (PWM 10kHz)
- MotorBL : GPIO6  (回転方向・ON/OFF)

# モータ駆動（ハーフブリッジドライバ）
- **AL, BL** : 回転方向に応じて ON/OFF（正転時と逆転時で組み合わせを切り替え）
- **AH, BH** : PWM 10kHz で駆動（デューティでトルク・速度制御）

# 基板詳細
- 制御対象：FET
- 受信CAN_ID：0x100