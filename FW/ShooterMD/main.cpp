#include <stdio.h>
#include "pico/stdlib.h"
#include "pico/multicore.h"
#include "pico/stdio_uart.h"
#include "hardware/uart.h"
#include "hardware/spi.h"
#include "hardware/gpio.h"
#include "subCore.hpp"

// printf 出力用 UART1: GPIO20 = TX, GPIO21 = RX, 115200 baud（基板の割り当て）
#define STDIO_UART_TX_PIN 20
#define STDIO_UART_RX_PIN 21
#define STDIO_UART_BAUD   115200

// ピン定義（PinAssign.mdより）
#define BUTTON1_PIN 23
#define BUTTON2_PIN 24
#define LED_RUN_PIN 27
#define LED1_PIN 25
#define LED2_PIN 26

// モーター駆動ピン（GPIO ON/OFF）
#define SHOOTER1_PIN 14
#define SHOOTER2_PIN 20
#define BELT_PIN    15

// 基板仕様（PinAssign.md）
#define CAN_ADDR_SURVIVAL  0x220u
#define CAN_ADDR_BOARD_CMD 0x30u
#define DUTY_TIMEOUT_MS    3000   // 3秒で全OFF
#define LED_RUN_BLINK_MS   200    // LED_RUN 200msごとに明滅

// 疑似PWM: 0～10の11段階、1周期を10分割してON/OFFでデューティー表現
#define PSEUDO_PWM_LEVELS  10    // 1周期の分割数（phase 0～9）
#define PSEUDO_PWM_DUTY_MAX 10   // デューティー段階 0=0%, 10=100%
#define PSEUDO_PWM_TICK_US  100  // 1区間の長さ [us] → 周期 = 1ms (1kHz)

/**
 * モーター出力ピン初期化（GPIO出力）
 */
static void motor_gpio_init(void) {
    gpio_init(SHOOTER1_PIN);
    gpio_set_dir(SHOOTER1_PIN, GPIO_OUT);
    gpio_put(SHOOTER1_PIN, 0);

    gpio_init(SHOOTER2_PIN);
    gpio_set_dir(SHOOTER2_PIN, GPIO_OUT);
    gpio_put(SHOOTER2_PIN, 0);

    gpio_init(BELT_PIN);
    gpio_set_dir(BELT_PIN, GPIO_OUT);
    gpio_put(BELT_PIN, 0);
}

/**
 * GPIO初期化（ボタンとLED）
 */
static void gpio_init_buttons_leds(void) {
    gpio_init(BUTTON1_PIN);
    gpio_set_dir(BUTTON1_PIN, GPIO_IN);

    gpio_init(BUTTON2_PIN);
    gpio_set_dir(BUTTON2_PIN, GPIO_IN);

    gpio_init(LED_RUN_PIN);
    gpio_set_dir(LED_RUN_PIN, GPIO_OUT);
    gpio_init(LED1_PIN);
    gpio_set_dir(LED1_PIN, GPIO_OUT);
    gpio_init(LED2_PIN);
    gpio_set_dir(LED2_PIN, GPIO_OUT);

    gpio_put(LED_RUN_PIN, 0);
    gpio_put(LED1_PIN, 0);
    gpio_put(LED2_PIN, 0);
}

int main() {
    stdio_init_all();
    initSubCore();

    gpio_init_buttons_leds();
    motor_gpio_init();

    printf("Ready! Shooter1/2, Belt (Pseudo-PWM 0～10, CAN 0x%02X)\n\n", (unsigned)CAN_ADDR_BOARD_CMD);

    can_frame msg;
    uint8_t can_duty1 = 0, can_duty2 = 0, can_duty_belt = 0;  // CAN: 0～255
    uint8_t out1 = 0, out2 = 0, out_belt = 0;  // 疑似PWM用 0～10
    uint8_t phase = 0;  // 0～9
    absolute_time_t last_activity = get_absolute_time();
    bool led_run_state = false;
    absolute_time_t next_led_run_toggle = make_timeout_time_ms(LED_RUN_BLINK_MS);
    bool led1_state = false;
    bool led2_state = false;

    while (true) {
        bool btn1 = gpio_get(BUTTON1_PIN);
        bool btn2 = gpio_get(BUTTON2_PIN);

        if (btn1 || btn2)
            last_activity = get_absolute_time();

        // CAN受信処理
        if (canBufferRx.getMsg(&msg)) {
            last_activity = get_absolute_time();
            led1_state = !led1_state;
            gpio_put(LED1_PIN, led1_state ? 1 : 0);

            if (msg.can_id == CAN_ADDR_BOARD_CMD && msg.can_dlc >= 3) {
                led2_state = !led2_state;
                gpio_put(LED2_PIN, led2_state ? 1 : 0);
                can_duty1 = msg.data[0];
                can_duty2 = msg.data[1];
                can_duty_belt = msg.data[2];
            }
        }

        // 3秒間 受信もボタンもなければ全OFF
        int64_t elapsed_us = absolute_time_diff_us(last_activity, get_absolute_time());
        if (elapsed_us > (int64_t)DUTY_TIMEOUT_MS * 1000) {
            can_duty1 = 0;
            can_duty2 = 0;
            can_duty_belt = 0;
        }

        // デューティー 0～10: ボタン押下中はボタン優先(20%=2, 30%=3)、それ以外はCAN(0～255→0～10)
        out1 = btn1 ? 5u : (uint8_t)((can_duty1 * PSEUDO_PWM_DUTY_MAX + 127) / 255);
        out2 = btn1 ? 5u : (uint8_t)((can_duty2 * PSEUDO_PWM_DUTY_MAX + 127) / 255);
        out_belt = btn2 ? 3u : (uint8_t)((can_duty_belt * PSEUDO_PWM_DUTY_MAX + 127) / 255);

        // 疑似PWM: 周期を10分割し phase < duty の区間でON
        gpio_put(SHOOTER1_PIN, (phase < out1) ? 1 : 0);
        gpio_put(SHOOTER2_PIN, (phase < out2) ? 1 : 0);
        gpio_put(BELT_PIN, (phase < out_belt) ? 1 : 0);
        phase = (phase + 1) % (PSEUDO_PWM_LEVELS);

        // LED_RUN: 200msごとに明滅
        if (time_reached(next_led_run_toggle)) {
            next_led_run_toggle = make_timeout_time_ms(LED_RUN_BLINK_MS);
            led_run_state = !led_run_state;
            gpio_put(LED_RUN_PIN, led_run_state ? 1 : 0);
        }

        // 生存確認送信（アドレス 0x220）
        msg.can_id = CAN_ADDR_SURVIVAL;
        msg.can_dlc = 2;
        msg.data[0] = 0;
        msg.data[1] = 0;
        canBufferTx.putMsg(&msg);

        sleep_us(PSEUDO_PWM_TICK_US);
    }
    return 0;
}
