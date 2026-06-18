#include <stdio.h>
#include "pico/stdlib.h"
#include "pico/multicore.h"
#include "pico/stdio_uart.h"
#include "hardware/uart.h"
#include "hardware/gpio.h"
#include "subCore.hpp"

// UART1: GPIO20=TX, GPIO21=RX（PinAssign.md）
#define STDIO_UART_TX_PIN 20
#define STDIO_UART_RX_PIN 21
#define STDIO_UART_BAUD   115200

// ピン定義（PinAssign.md）
#define BUTTON1_PIN  23
#define BUTTON2_PIN  24
#define LED_RUN_PIN  27
#define LED1_PIN     25
#define LED2_PIN     26

#define MOTOR1_RELAY_A_PIN  14
#define MOTOR1_RELAY_B_PIN  15
#define MOTOR2_RELAY_A_PIN  16
#define MOTOR2_RELAY_B_PIN  17

// 0x010 の 8 バイト中、この基板が使うモーター番号（0～7）
#define M1  0
#define M2  1

typedef enum {
    MOTOR_STOP = 0,
    MOTOR_FWD  = 1,
    MOTOR_REV  = 2,
} motor_state_t;

static motor_state_t motor1_state = MOTOR_STOP;
static motor_state_t motor2_state = MOTOR_STOP;

/** @return true: 状態を更新, false: 0（無視） */
static bool decode_can_byte(uint8_t val, motor_state_t* out) {
    if (val == 0) {
        return false;
    }
    if (val == 1) {
        *out = MOTOR_FWD;
        return true;
    }
    if (val == 2) {
        *out = MOTOR_REV;
        return true;
    }
    *out = MOTOR_STOP;
    return true;
}

static void set_motor_relays(uint pin_a, uint pin_b, motor_state_t state) {
    switch (state) {
    case MOTOR_FWD:
        gpio_put(pin_a, 1);
        gpio_put(pin_b, 0);
        break;
    case MOTOR_REV:
        gpio_put(pin_a, 0);
        gpio_put(pin_b, 1);
        break;
    default:
        gpio_put(pin_a, 0);
        gpio_put(pin_b, 0);
        break;
    }
}

static void motor_relay_init(void) {
    const uint motor_pins[] = {
        MOTOR1_RELAY_A_PIN, MOTOR1_RELAY_B_PIN,
        MOTOR2_RELAY_A_PIN, MOTOR2_RELAY_B_PIN,
    };
    for (uint pin : motor_pins) {
        gpio_init(pin);
        gpio_set_dir(pin, GPIO_OUT);
        gpio_put(pin, 0);
    }
}

static void gpio_init_buttons_leds(void) {
    gpio_init(BUTTON1_PIN);
    gpio_set_dir(BUTTON1_PIN, GPIO_IN);
    gpio_pull_up(BUTTON1_PIN);
    gpio_init(BUTTON2_PIN);
    gpio_set_dir(BUTTON2_PIN, GPIO_IN);
    gpio_pull_up(BUTTON2_PIN);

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
    motor_relay_init();

    printf("Res2026Relay Ready (2 motors, relay)\n\n");

    can_frame msg;
    absolute_time_t last_can_sec = get_absolute_time();
    absolute_time_t last_led_run = get_absolute_time();
    absolute_time_t last_0x010_rx = get_absolute_time();
    const uint32_t led_run_period_ms = 200;
    bool led_run_on = false;
    bool led1_on = false;
    bool led2_on = false;

    while (true) {
        absolute_time_t now = get_absolute_time();

        // プルアップ: 押下時 LOW
        bool btn1 = !gpio_get(BUTTON1_PIN);
        bool btn2 = !gpio_get(BUTTON2_PIN);

        bool can_timeout = absolute_time_diff_us(last_0x010_rx, now) >= 2000000;

        if (btn1) {
            set_motor_relays(MOTOR1_RELAY_A_PIN, MOTOR1_RELAY_B_PIN, MOTOR_FWD);
            set_motor_relays(MOTOR2_RELAY_A_PIN, MOTOR2_RELAY_B_PIN, MOTOR_FWD);
        } else if (btn2) {
            set_motor_relays(MOTOR1_RELAY_A_PIN, MOTOR1_RELAY_B_PIN, MOTOR_REV);
            set_motor_relays(MOTOR2_RELAY_A_PIN, MOTOR2_RELAY_B_PIN, MOTOR_REV);
        } else {
            motor_state_t m1 = motor1_state;
            motor_state_t m2 = motor2_state;
            if (can_timeout) {
                m1 = MOTOR_STOP;
                m2 = MOTOR_STOP;
            }
            set_motor_relays(MOTOR1_RELAY_A_PIN, MOTOR1_RELAY_B_PIN, m1);
            set_motor_relays(MOTOR2_RELAY_A_PIN, MOTOR2_RELAY_B_PIN, m2);
        }

        // LED_RUN: 200ms 周期で明滅
        if (absolute_time_diff_us(last_led_run, now) >= (int64_t)led_run_period_ms * 1000) {
            last_led_run = now;
            led_run_on = !led_run_on;
            gpio_put(LED_RUN_PIN, led_run_on ? 1 : 0);
        }

        // CAN 受信処理
        if (canBufferRx.getMsg(&msg)) {
            led1_on = !led1_on;
            gpio_put(LED1_PIN, led1_on ? 1 : 0);

            if (msg.can_id == 0x010 && msg.can_dlc == 8) {
                last_0x010_rx = now;
                led2_on = !led2_on;
                gpio_put(LED2_PIN, led2_on ? 1 : 0);

                motor_state_t s;
                if (decode_can_byte(msg.data[M1], &s)) {
                    motor1_state = s;
                }
                if (decode_can_byte(msg.data[M2], &s)) {
                    motor2_state = s;
                }
            }
        }

        // 1秒ごと: 0x220 で [0x010] を送信（生存情報）
        if (absolute_time_diff_us(last_can_sec, now) >= 1000000) {
            last_can_sec = now;
            msg.can_id = 0x220;
            msg.can_dlc = 1;
            msg.data[0] = 0x10;
            canBufferTx.putMsg(&msg);
        }

        sleep_ms(5);
    }
    return 0;
}
