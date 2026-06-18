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

#define MOTOR1_FWD_PIN  14
#define MOTOR1_BWD_PIN  15
#define MOTOR2_FWD_PIN  16
#define MOTOR2_BWD_PIN  17

#define CAN_ID_CMD        0x011u
#define CAN_ID_HEARTBEAT  0x220u
#define HEARTBEAT_VALUE   0x11u

#define LED_RUN_PERIOD_MS  200u
#define CAN_TIMEOUT_MS     500u

typedef enum {
    MOTOR_STOP = 0,
    MOTOR_FWD  = 1,
    MOTOR_REV  = 2,
} motor_state_t;

static motor_state_t motor1_state = MOTOR_STOP;
static motor_state_t motor2_state = MOTOR_STOP;

static motor_state_t decode_can_byte(uint8_t val) {
    if (val == 1) {
        return MOTOR_FWD;
    }
    if (val == 2) {
        return MOTOR_REV;
    }
    return MOTOR_STOP;
}

static void set_motor_relays(uint pin_fwd, uint pin_bwd, motor_state_t state) {
    switch (state) {
    case MOTOR_FWD:
        gpio_put(pin_fwd, 1);
        gpio_put(pin_bwd, 0);
        break;
    case MOTOR_REV:
        gpio_put(pin_fwd, 0);
        gpio_put(pin_bwd, 1);
        break;
    default:
        gpio_put(pin_fwd, 0);
        gpio_put(pin_bwd, 0);
        break;
    }
}

static void motor_relay_init(void) {
    const uint motor_pins[] = {
        MOTOR1_FWD_PIN, MOTOR1_BWD_PIN,
        MOTOR2_FWD_PIN, MOTOR2_BWD_PIN,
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

static void apply_motor_outputs(motor_state_t m1, motor_state_t m2) {
    set_motor_relays(MOTOR1_FWD_PIN, MOTOR1_BWD_PIN, m1);
    set_motor_relays(MOTOR2_FWD_PIN, MOTOR2_BWD_PIN, m2);
}

static char motor_state_char(motor_state_t state) {
    switch (state) {
    case MOTOR_FWD: return 'F';
    case MOTOR_REV: return 'R';
    default:        return 'S';
    }
}

static void print_motor_states(motor_state_t m1, motor_state_t m2) {
    printf("M1:%c M2:%c\n", motor_state_char(m1), motor_state_char(m2));
}

int main() {
    stdio_init_all();
    initSubCore();

    gpio_init_buttons_leds();
    motor_relay_init();

    printf("Res2026MainRelay4Motor2 Ready (2 motors, relay)\n\n");

    can_frame msg;
    absolute_time_t last_heartbeat = get_absolute_time();
    absolute_time_t last_led_run = get_absolute_time();
    absolute_time_t last_cmd_rx = get_absolute_time();
    bool led_run_on = false;
    bool led1_on = false;
    bool led2_on = false;

    while (true) {
        absolute_time_t now = get_absolute_time();

        bool btn1 = gpio_get(BUTTON1_PIN);
        bool btn2 = gpio_get(BUTTON2_PIN);
        bool can_timeout = absolute_time_diff_us(last_cmd_rx, now) >= (int64_t)CAN_TIMEOUT_MS * 1000;

        motor_state_t out_m1;
        motor_state_t out_m2;
        if (btn1) {
            out_m1 = MOTOR_FWD;
            out_m2 = MOTOR_FWD;
        } else if (btn2) {
            out_m1 = MOTOR_REV;
            out_m2 = MOTOR_REV;
        } else {
            out_m1 = can_timeout ? MOTOR_STOP : motor1_state;
            out_m2 = can_timeout ? MOTOR_STOP : motor2_state;
        }
        apply_motor_outputs(out_m1, out_m2);
        print_motor_states(out_m1, out_m2);

        if (absolute_time_diff_us(last_led_run, now) >= (int64_t)LED_RUN_PERIOD_MS * 1000) {
            last_led_run = now;
            led_run_on = !led_run_on;
            gpio_put(LED_RUN_PIN, led_run_on ? 1 : 0);
        }

        if (canBufferRx.getMsg(&msg)) {
            led1_on = !led1_on;
            gpio_put(LED1_PIN, led1_on ? 1 : 0);

            if (msg.can_id == CAN_ID_CMD && msg.can_dlc >= 2) {
                last_cmd_rx = now;
                led2_on = !led2_on;
                gpio_put(LED2_PIN, led2_on ? 1 : 0);

                motor1_state = decode_can_byte(msg.data[0]);
                motor2_state = decode_can_byte(msg.data[1]);
            }
        }

        if (absolute_time_diff_us(last_heartbeat, now) >= 1000000) {
            last_heartbeat = now;
            msg.can_id = CAN_ID_HEARTBEAT;
            msg.can_dlc = 1;
            msg.data[0] = HEARTBEAT_VALUE;
            canBufferTx.putMsg(&msg);
        }

        sleep_ms(5);
    }
    return 0;
}
