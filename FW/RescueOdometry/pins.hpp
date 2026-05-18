#ifndef PINS_HPP
#define PINS_HPP

// =========================================================
// RP2350B オドメトリ基板ピンアサイン
// 回路図ラベル基準（GPIO 番号は回路図のピン番号と一致）。
// 信号系統ごとにこのヘッダ 1 か所で管理する。
// =========================================================

// ---- BNO055 (9軸センサーフュージョン / I2C) ----
// 回路図ラベル: GYR_RX=GPIO0, GYR_RUN=GPIO1
// I2C で配線する想定（GPIO0=SDA, GPIO1=SCL は RP2350 の I2C0 機能ピン）。
// GYR_RUN を BNO055 の RESET/BOOT 制御に使う設計の場合は BNO055_RESET_PIN
// を別 GPIO へ振り替えること。
#define BNO055_I2C_INST     i2c0
#define BNO055_I2C_SDA_PIN  0
#define BNO055_I2C_SCL_PIN  1
#define BNO055_I2C_BAUDRATE 400000
#define BNO055_I2C_ADDR     0x28  // ADR=GND のときの 7bit アドレス

// ---- エンコーダ (PIO 四分同期 + DMA スナップショット) ----
// 回路図ラベル: ENC2A=GPIO4, ENC2B=GPIO5, ENC1A=GPIO6, ENC1B=GPIO7
// quadrature_encoder.pio は A/B が連続 GPIO であることを前提とする。
#define ENC1_PIN_AB         6   // ENC1A=6, ENC1B=7
#define ENC2_PIN_AB         4   // ENC2A=4, ENC2B=5

// FWD/REV ラベル（オプション信号、未使用）
#define ENC1_FWD_PIN        8
#define ENC1_REV_PIN        9
#define ENC2_FWD_PIN        2
#define ENC2_REV_PIN        3

// ---- デバッグ UART (stdio) ----
// 回路図ラベル: UART_TX=GPIO20, UART_RX=GPIO21
#define DEBUG_UART_INST     uart1
#define DEBUG_UART_TX_PIN   20
#define DEBUG_UART_RX_PIN   21
#define DEBUG_UART_BAUD     115200

// ---- スイッチ / LED ----
// 回路図ラベル: SW1=GPIO23, SW2=GPIO25
#define SW1_PIN             23
#define SW2_PIN             25
// 回路図ラベル: LED2=GPIO26, LED1=GPIO27, LED3=GPIO28
#define LED1_PIN            27
#define LED2_PIN            26
#define LED3_PIN            28

// ---- CAN (MCP25625, SPI0) ----
// 回路図ラベル:
//   CAN_SPIRX=GPIO36 (MISO), CAN_SPICS=GPIO37,
//   CAN_SPISCK=GPIO38, CAN_SPITX=GPIO39 (MOSI),
//   CAN_RST=GPIO40, CAN_INT=GPIO42,
//   CAN_RX0BF_INT=GPIO43, CAN_RX1BF_INT=GPIO44
#define CAN_SPI_INST        spi0
#define CAN_PIN_MISO        36
#define CAN_PIN_CS          37
#define CAN_PIN_SCK         38
#define CAN_PIN_MOSI        39
#define CAN_PIN_RST         40
#define CAN_PIN_INT         42
#define CAN_PIN_RX0BF       43
#define CAN_PIN_RX1BF       44

#endif // PINS_HPP
