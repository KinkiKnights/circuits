#ifndef PINS_HPP
#define PINS_HPP

// =========================================================
// RescueOdometry 基板ピンアサイン（PinAssign.md）
// =========================================================

// ---- エンコーダ (PIO 四分同期 + DMA) ----
#define ENC1_PIN_AB         6   // ENC1A=6, ENC1B=7
#define ENC2_PIN_AB         4   // ENC2A=4, ENC2B=5

#define ENC1_FWD_LED_PIN    8
#define ENC1_BWD_LED_PIN    9
#define ENC2_FWD_LED_PIN    2
#define ENC2_BWD_LED_PIN    3

// ---- BNO055 ジャイロ (I2C1: GPIO46/47, RST=GPIO45) ----
#define BNO055_I2C_INST     i2c1
#define BNO055_I2C_SDA_PIN  46
#define BNO055_I2C_SCL_PIN  47
#define BNO055_RST_PIN      45
#define BNO055_I2C_ADDR     0x28
#define BNO055_I2C_HZ       100000
#define BNO055_RX_LED_PIN   0
#define BNO055_RUN_LED_PIN  1

// ---- デバッグ UART (stdio) ----
#define DEBUG_UART_INST     uart1
#define DEBUG_UART_TX_PIN   20
#define DEBUG_UART_BAUD     115200

// ---- 各基板共通: スイッチ / LED ----
#define BUTTON1_PIN         23
#define BUTTON2_PIN         24
#define LED_RUN_PIN         27
#define LED1_PIN            25
#define LED2_PIN            26

// ---- CAN (MCP25625, SPI1) ----
// Res2026MotorPWM と同一の SPI 構成（SPI1: MISO=28, CS=29, SCK=30, MOSI=31, RST=32）
#define CAN_SPI_INST        spi1
#define CAN_PIN_MISO        28
#define CAN_PIN_CS          29
#define CAN_PIN_SCK         30
#define CAN_PIN_MOSI        31
#define CAN_PIN_RST         32

#endif // PINS_HPP
