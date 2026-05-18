/*
 * RP2350 QFN-80（RP2350B ピンアウト: 48 本のユーザー GPIO）用カスタムボード定義
 * Core2026Interface / Core2026ADCTest 基板用。
 *
 * 【重要】プロジェクト構成は Raspberry Pi Pico 2（`boards/pico2.h` = RP2350A / 30 GPIO）を
 * ベースにしつつ、本基板の配線は **RP2350B（QFN-80）にのみ存在する GPIO（例: GPIO30〜47）**
 * を使用します。
 *
 * Pico SDK ではパッケージ別に次のマクロで GPIO 数・ADC マッピングが切り替わります:
 *   - PICO_RP2350A=1 : NUM_BANK0_GPIOS=30, ADC は GPIO26〜29 + 温度(ch4)
 *   - PICO_RP2350A=0 : NUM_BANK0_GPIOS=48, ADC は GPIO40〜47 + 温度(ch8)
 * よって本基板では **PICO_RP2350A=0（RP2350B として扱う）** が必須です。
 *
 * 【I2C と GPIO 番号】pico2.h（RP2350A）由来の「デフォルト I2C ピン」は GPIO4/5 のままだが、
 * ピン番号と I2C 番号の対応は **シリコンのパッドマルチプレクサで固定**される。
 * 例（RP2350B / io_bank0）: GPIO46=I2C1_SDA, GPIO47=I2C1_SCL。GPIO46/47 で I2C を使う場合は **i2c1**。
 * （誤って i2c0 を初期化しても SDA/SCL 信号はそのパッドに出ない）
 * （「RP2350A をベースにした CMake」= pico2 由来の設定ファイル、という意味であり、
 *   誤って PICO_RP2350A=1 のままビルドすると GPIO41/43/45 や ADC(G40-47) が無効になります）
 */
#ifndef _BOARDS_RP2350_80PIN_H
#define _BOARDS_RP2350_80PIN_H

pico_board_cmake_set(PICO_PLATFORM, rp2350)

// --- RP2350 QFN-80 / RP2350B: 48 GPIO (GPIO0-47)、ADC0-7 は GPIO40-47（SDK の ADC_BASE_PIN=40）---
#define PICO_RP2350A 0
// SDK が #ifndef で上書き可能にしている場合、48 を明示して GPIO40 番台を有効にする。
#ifndef NUM_BANK0_GPIOS
#define NUM_BANK0_GPIOS 48
#endif

// --- UART (CMakeLists で GPIO20/21 等に上書き可能) ---
#ifndef PICO_DEFAULT_UART
#define PICO_DEFAULT_UART 0
#endif
#ifndef PICO_DEFAULT_UART_TX_PIN
#define PICO_DEFAULT_UART_TX_PIN 0
#endif
#ifndef PICO_DEFAULT_UART_RX_PIN
#define PICO_DEFAULT_UART_RX_PIN 1
#endif

// --- LED ---
#ifndef PICO_DEFAULT_LED_PIN
#define PICO_DEFAULT_LED_PIN 25
#endif

// --- I2C ---
#ifndef PICO_DEFAULT_I2C
#define PICO_DEFAULT_I2C 0
#endif
#ifndef PICO_DEFAULT_I2C_SDA_PIN
#define PICO_DEFAULT_I2C_SDA_PIN 4
#endif
#ifndef PICO_DEFAULT_I2C_SCL_PIN
#define PICO_DEFAULT_I2C_SCL_PIN 5
#endif

// --- SPI ---
#ifndef PICO_DEFAULT_SPI
#define PICO_DEFAULT_SPI 0
#endif
#ifndef PICO_DEFAULT_SPI_SCK_PIN
#define PICO_DEFAULT_SPI_SCK_PIN 18
#endif
#ifndef PICO_DEFAULT_SPI_TX_PIN
#define PICO_DEFAULT_SPI_TX_PIN 19
#endif
#ifndef PICO_DEFAULT_SPI_RX_PIN
#define PICO_DEFAULT_SPI_RX_PIN 16
#endif
#ifndef PICO_DEFAULT_SPI_CSN_PIN
#define PICO_DEFAULT_SPI_CSN_PIN 17
#endif

// --- FLASH ---
#define PICO_BOOT_STAGE2_CHOOSE_W25Q080 1
#ifndef PICO_FLASH_SPI_CLKDIV
#define PICO_FLASH_SPI_CLKDIV 2
#endif
pico_board_cmake_set_default(PICO_FLASH_SIZE_BYTES, (4 * 1024 * 1024))
#ifndef PICO_FLASH_SIZE_BYTES
#define PICO_FLASH_SIZE_BYTES (4 * 1024 * 1024)
#endif

#ifndef PICO_VBUS_PIN
#define PICO_VBUS_PIN 24
#endif
#ifndef PICO_VSYS_PIN
#define PICO_VSYS_PIN 29
#endif

pico_board_cmake_set_default(PICO_RP2350_A2_SUPPORTED, 1)
#ifndef PICO_RP2350_A2_SUPPORTED
#define PICO_RP2350_A2_SUPPORTED 1
#endif

#endif
