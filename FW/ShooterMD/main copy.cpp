#include <stdio.h>
#include "pico/stdlib.h"
#include "pico/multicore.h"
#include "pico/stdio_uart.h"
#include "hardware/uart.h"
#include "hardware/pwm.h"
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

// モーター駆動ピン（PWM）
#define SHOOTER1_PIN 8
#define SHOOTER2_PIN 9
#define BELT_PIN    10

// 基板仕様（PinAssign.md）
#define CAN_ADDR_SURVIVAL  0x220u
#define CAN_ADDR_BOARD_CMD 0x30u
#define DUTY_TIMEOUT_MS    3000   // 3秒でデューティー0
#define LED_RUN_BLINK_MS   200    // LED_RUN 200msごとに明滅

// PWM: 0～255 が 0%～100% に対応するよう WRAP=255
#define PWM_WRAP 255

static uint shooter1_slice, shooter1_channel;
static uint shooter2_slice, shooter2_channel;
static uint belt_slice, belt_channel;

/**
 * デューティー比設定（0～255 → 0%～100%）
 */
static void motor_set_duty(uint slice, uint channel, uint8_t duty) {
    pwm_set_chan_level(slice, channel, duty);
}

/**
 * PWM初期化（Shooter1, Shooter2, Belt）
 */
static void pwm_init_motors(void) {
    gpio_set_function(SHOOTER1_PIN, GPIO_FUNC_PWM);
    shooter1_slice = pwm_gpio_to_slice_num(SHOOTER1_PIN);
    shooter1_channel = pwm_gpio_to_channel(SHOOTER1_PIN);
    pwm_config c = pwm_get_default_config();
    pwm_config_set_wrap(&c, PWM_WRAP);
    pwm_init(shooter1_slice, &c, true);

    gpio_set_function(SHOOTER2_PIN, GPIO_FUNC_PWM);
    shooter2_slice = pwm_gpio_to_slice_num(SHOOTER2_PIN);
    shooter2_channel = pwm_gpio_to_channel(SHOOTER2_PIN);
    pwm_init(shooter2_slice, &c, true);

    gpio_set_function(BELT_PIN, GPIO_FUNC_PWM);
    belt_slice = pwm_gpio_to_slice_num(BELT_PIN);
    belt_channel = pwm_gpio_to_channel(BELT_PIN);
    pwm_init(belt_slice, &c, true);

    motor_set_duty(shooter1_slice, shooter1_channel, 0);
    motor_set_duty(shooter2_slice, shooter2_channel, 0);
    motor_set_duty(belt_slice, belt_channel, 0);
}

/**
 * GPIO初期化（ボタンとLED）
 */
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
    pwm_init_motors();

    printf("Ready! Shooter1/2, Belt (Button1=20%%, Button2=Belt30%%, CAN 0x%02X)\n\n", (unsigned)CAN_ADDR_BOARD_CMD);

    can_frame msg;
    uint8_t can_duty1 = 0, can_duty2 = 0, can_duty_belt = 0;  // CANで受信したデューティー
    absolute_time_t last_activity = get_absolute_time();
    bool led_run_state = false;
    absolute_time_t next_led_run_toggle = make_timeout_time_ms(LED_RUN_BLINK_MS);
    bool led1_state = false;
    bool led2_state = false;

    while (true)
    {
        /* code */    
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

        // 3秒間 受信もボタンもなければ全デューティー0
        int64_t elapsed_us = absolute_time_diff_us(last_activity, get_absolute_time());
        if (elapsed_us > (int64_t)DUTY_TIMEOUT_MS * 1000) {
            can_duty1 = 0;
            can_duty2 = 0;
            can_duty_belt = 0;
        }
        printf("can_duty1: %d, can_duty2: %d, can_duty_belt: %d\n", can_duty1, can_duty2, can_duty_belt);

        // 出力デューティー: ボタン押下中はボタン優先、それ以外はCAN値
        uint8_t out1 = btn1 ? (uint8_t)((255 * 20) / 100) : can_duty1;
        uint8_t out2 = btn1 ? (uint8_t)((255 * 20) / 100) : can_duty2;
        uint8_t out_belt = btn2 ? (uint8_t)((255 * 30) / 100) : can_duty_belt;

        printf("out1: %d, out2: %d, out_belt: %d , btn1: %d, btn2: %d\n", out1, out2, out_belt, btn1, btn2);

        motor_set_duty(shooter1_slice, shooter1_channel, out1);
        motor_set_duty(shooter2_slice, shooter2_channel, out2);
        motor_set_duty(belt_slice, belt_channel, out_belt);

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

        sleep_ms(10);
    }
    return 0;
}
