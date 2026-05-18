# Generated Cmake Pico project file

cmake_minimum_required(VERSION 3.13)

set(CMAKE_C_STANDARD 11)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

# Initialise pico_sdk from installed location
# (note this can come from environment, CMake cache etc)

# == DO NOT EDIT THE FOLLOWING LINES for the Raspberry Pi Pico VS Code Extension to work ==
if(WIN32)
    set(USERHOME $ENV{USERPROFILE})
else()
    set(USERHOME $ENV{HOME})
endif()
set(sdkVersion 2.2.0)
set(toolchainVersion 14_2_Rel1)
set(picotoolVersion 2.2.0-a4)
set(picoVscode ${USERHOME}/.pico-sdk/cmake/pico-vscode.cmake)
if (EXISTS ${picoVscode})
    include(${picoVscode})
endif()
# ====================================================================================
# 80ピン(RP2350B)基板用: GPIO30-47 を使用するため 48GPIO のボード定義を使用する。
set(PICO_BOARD rp2350_80pin CACHE STRING "Board type")
set(PICO_BOARD_HEADER_DIRS "${CMAKE_CURRENT_SOURCE_DIR}/boards")

# Pull in Raspberry Pi Pico SDK (must be before project)
include(pico_sdk_import.cmake)

project(FWProgram C CXX ASM)

# Initialise the Raspberry Pi Pico SDK
pico_sdk_init()

add_executable(FWProgram
    main.cpp
    include/mcp25625/mcp25625.cpp
    include/bno055/bno055.cpp
)

pico_set_program_name(FWProgram "FWProgram")
pico_set_program_version(FWProgram "0.1")

# PIO ヘッダ生成（quadrature_encoder.pio -> quadrature_encoder.pio.h）
pico_generate_pio_header(FWProgram
    ${CMAKE_CURRENT_LIST_DIR}/include/encoder/quadrature_encoder.pio
)

# QFN80(48 GPIO) を強制 + デバッグ stdio を UART1(GPIO20 TX) に固定。
target_compile_definitions(FWProgram PRIVATE
    PICO_RP2350A=0
    PICO_DEFAULT_UART=1
    PICO_DEFAULT_UART_TX_PIN=20
    PICO_STDIO_UART_NO_RX=1
)
pico_enable_stdio_uart(FWProgram 1)
pico_enable_stdio_usb(FWProgram 1)

target_link_libraries(FWProgram
        hardware_spi
        hardware_i2c
        hardware_pio
        hardware_dma
        hardware_irq
        hardware_pwm
        pico_stdlib
        pico_multicore)

target_include_directories(FWProgram PRIVATE
        ${CMAKE_CURRENT_LIST_DIR}
        ${CMAKE_CURRENT_LIST_DIR}/include
)

pico_add_extra_outputs(FWProgram)
