// 基板番号（0〜3）。CAN 0x010 のうち担当するモーター番号が決まる（M1 = BOARD_ID*2, M2 = M1+1）
// ビルド時に cmake -DBOARD_ID=<n> で指定する（未指定なら 0）
#ifndef BOARD_ID
#define BOARD_ID 0
#endif
#if (BOARD_ID < 0) || (BOARD_ID > 3)
#error "BOARD_ID must be 0-3 (M2 = BOARD_ID*2+1 must be <= 7)"
#endif

#include <stdio.h>
#include "pico/stdlib.h"

#include "pico/multicore.h"
#include "pico/stdio_uart.h"
#include "hardware/uart.h"
#include "hardware/gpio.h"
#include "hardware/pwm.h"
#include "hardware/clocks.h"
#include "subCore.hpp"

const uint8_t M1 = BOARD_ID * 2;
const uint8_t M2 = BOARD_ID * 2 + 1;

// UART1: GPIO20=TX, GPIO21=RX
#define STDIO_UART_TX_PIN 20
#define STDIO_UART_RX_PIN 21
#define STDIO_UART_BAUD   115200

// ピン定義（RP23_VNH7070AY 基板）
#define BUTTON1_PIN  23
#define BUTTON2_PIN  24
#define LED_RUN_PIN  27
#define LED1_PIN     25
#define LED2_PIN     26

#define MOTOR1_PWM_PIN  4
#define MOTOR1_FWD_PIN  5
#define MOTOR1_REV_PIN  6
#define MOTOR2_PWM_PIN  7
#define MOTOR2_FWD_PIN  8
#define MOTOR2_REV_PIN  9

// PWM 周期: 1kHz
// f_pwm = clk_sys / (clkdiv * (wrap + 1))。clkdiv は実際の clk_sys から計算する
// （RP2350 + Pico SDK 2.x の既定 clk_sys は 150MHz。125MHz 決め打ちだと約 1.2kHz になる）
#define PWM_FREQ_HZ  1000u
#define PWM_WRAP     1952u
#define BUTTON_DUTY  (255 * 2 / 10)   // 約 20% Duty

#define CAN_ID_MOTOR_COMMAND 0x010
#define CAN_ID_BOARD_STATUS 0x220

/** 押下時 HIGH（基板側で 10kΩ プルダウン、押すと 3.3V） */
static inline bool button_pressed(uint gpio) {
    return gpio_get(gpio);
}

typedef struct {
    uint pwm_pin;
    uint fwd_pin;
    uint rev_pin;
    uint slice;
    uint chan;
} motor_t;

static motor_t motor1;
static motor_t motor2;

static void motor_stop(const motor_t *m) {
    gpio_put(m->fwd_pin, 0);
    gpio_put(m->rev_pin, 0);
    pwm_set_chan_level(m->slice, m->chan, 0);
}

/** forward=true で正転、false で逆転。duty は 0～255 */
static void motor_drive(const motor_t *m, bool forward, uint16_t duty) {
    if (duty == 0) {
        motor_stop(m);
        return;
    }
    gpio_put(m->fwd_pin, forward ? 1 : 0);
    gpio_put(m->rev_pin, forward ? 0 : 1);
    uint16_t level = (uint32_t)duty * PWM_WRAP / 255;
    pwm_set_chan_level(m->slice, m->chan, level);
}

static void motor_pwm_init(void) {
    motor1 = (motor_t){ MOTOR1_PWM_PIN, MOTOR1_FWD_PIN, MOTOR1_REV_PIN, 0, 0 };
    motor2 = (motor_t){ MOTOR2_PWM_PIN, MOTOR2_FWD_PIN, MOTOR2_REV_PIN, 0, 0 };

    gpio_init(MOTOR1_FWD_PIN);
    gpio_set_dir(MOTOR1_FWD_PIN, GPIO_OUT);
    gpio_init(MOTOR1_REV_PIN);
    gpio_set_dir(MOTOR1_REV_PIN, GPIO_OUT);
    gpio_init(MOTOR2_FWD_PIN);
    gpio_set_dir(MOTOR2_FWD_PIN, GPIO_OUT);
    gpio_init(MOTOR2_REV_PIN);
    gpio_set_dir(MOTOR2_REV_PIN, GPIO_OUT);
    gpio_put(MOTOR1_FWD_PIN, 0);
    gpio_put(MOTOR1_REV_PIN, 0);
    gpio_put(MOTOR2_FWD_PIN, 0);
    gpio_put(MOTOR2_REV_PIN, 0);

    gpio_set_function(MOTOR1_PWM_PIN, GPIO_FUNC_PWM);
    gpio_set_function(MOTOR2_PWM_PIN, GPIO_FUNC_PWM);

    motor1.slice = pwm_gpio_to_slice_num(MOTOR1_PWM_PIN);
    motor1.chan = pwm_gpio_to_channel(MOTOR1_PWM_PIN);
    motor2.slice = pwm_gpio_to_slice_num(MOTOR2_PWM_PIN);
    motor2.chan = pwm_gpio_to_channel(MOTOR2_PWM_PIN);

    pwm_config c = pwm_get_default_config();
    pwm_config_set_wrap(&c, PWM_WRAP);
    pwm_config_set_clkdiv(&c, (float)clock_get_hz(clk_sys) / ((float)PWM_FREQ_HZ * (PWM_WRAP + 1)));
    pwm_init(motor1.slice, &c, true);
    pwm_init(motor2.slice, &c, true);

    motor_stop(&motor1);
    motor_stop(&motor2);
}

/** CAN 指令値をモーターに反映。0 は無視 */
static void apply_cmd(const motor_t *m, uint8_t val) {
    if (val == 0) {
        return;
    }
    if (val == 128) {
        motor_stop(m);
        return;
    }
    if (val == 255) {
        motor_drive(m, true, 255);
        return;
    }
    if (val == 1) {
        motor_drive(m, false, 255);
        return;
    }
    if (val < 128) {
        motor_drive(m, false, (uint16_t)(128 - val) * 2);
        return;
    }
    if (val > 128) {
        motor_drive(m, true, (uint16_t)(val - 128) * 2);
        return;
    }
}

static void gpio_init_buttons_leds(void) {
    gpio_init(BUTTON1_PIN);
    gpio_set_dir(BUTTON1_PIN, GPIO_IN);
    gpio_pull_down(BUTTON1_PIN);   // 外付けプルダウンと同じ向き（プルアップだと非押下時の電圧が浮く）
    gpio_init(BUTTON2_PIN);
    gpio_set_dir(BUTTON2_PIN, GPIO_IN);
    gpio_pull_down(BUTTON2_PIN);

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
    motor_pwm_init();

    printf("Res2026MotorANY Ready (M1=%d, M2=%d)\n\n", M1, M2);

    can_frame msg;
    absolute_time_t last_can_sec = get_absolute_time();
    absolute_time_t led_run_cycle_start = get_absolute_time();
    absolute_time_t last_led_run_toggle = get_absolute_time();
    absolute_time_t last_0x010_rx = get_absolute_time();
    const uint32_t led_run_half_period_ms = 75;   // 0.15秒周期 → ON/OFF 各75ms
    const uint32_t led_run_cycle_ms = 1000;
    const uint32_t led_run_blink_phase_ms = (uint32_t)(BOARD_ID + 1) * 150;
    bool led_run_on = false;
    bool led1_on = false;
    bool led2_on = false;
    uint8_t motor1_cmd = 128;  // 停止
    uint8_t motor2_cmd = 128;

    bool prev_btn1 = false;
    bool prev_btn2 = false;

    while (true) {
        absolute_time_t now = get_absolute_time();

        bool btn1 = button_pressed(BUTTON1_PIN);
        bool btn2 = button_pressed(BUTTON2_PIN);
        if (btn1 && !prev_btn1) {
            printf("Button1 pressed (forward, duty %u/255)\n", (unsigned)BUTTON_DUTY);
        }
        if (btn2 && !prev_btn2) {
            printf("Button2 pressed (reverse, duty %u/255)\n", (unsigned)BUTTON_DUTY);
        }
        if (!btn1 && prev_btn1) {
            printf("Button1 released\n");
        }
        if (!btn2 && prev_btn2) {
            printf("Button2 released\n");
        }
        prev_btn1 = btn1;
        prev_btn2 = btn2;

        if (btn1) {
            motor_drive(&motor1, true, BUTTON_DUTY);
            motor_drive(&motor2, true, BUTTON_DUTY);
        } else if (btn2) {
            motor_drive(&motor1, false, BUTTON_DUTY);
            motor_drive(&motor2, false, BUTTON_DUTY);
        } else {
            apply_cmd(&motor1, motor1_cmd);
            apply_cmd(&motor2, motor2_cmd);
        }

        int64_t led_run_cycle_us = absolute_time_diff_us(led_run_cycle_start, now);
        if (led_run_cycle_us >= (int64_t)led_run_cycle_ms * 1000) {
            led_run_cycle_start = now;
            last_led_run_toggle = now;
            led_run_on = false;
            gpio_put(LED_RUN_PIN, 0);
            led_run_cycle_us = 0;
        }

        if (led_run_cycle_us < (int64_t)led_run_blink_phase_ms * 1000) {
            if (absolute_time_diff_us(last_led_run_toggle, now) >= (int64_t)led_run_half_period_ms * 1000) {
                last_led_run_toggle = now;
                led_run_on = !led_run_on;
                gpio_put(LED_RUN_PIN, led_run_on ? 1 : 0);
            }
        } else if (led_run_on) {
            led_run_on = false;
            gpio_put(LED_RUN_PIN, 0);
        }

        // 受信バッファを毎ループ空になるまで全ドレインする。
        // 単発 if だと 1 ループ(=5ms)につき 1 フレームしか消化できず、
        // バス生成レート(>=200 frame/s)に対して滞留 → 最新の 0x010 指令が
        // 古いフレームの後ろに並び最大 ~200ms の反映遅延が発生していた。
        // while で全て取り出し、同一 ID が複数あっても最新値で
        // motor1_cmd/motor2_cmd を上書きすることで、反映はループ周期内に収まる。
        while (canBufferRx.getMsg(&msg)) {
            led1_on = !led1_on;
            gpio_put(LED1_PIN, led1_on ? 1 : 0);

            if (msg.can_id == CAN_ID_MOTOR_COMMAND && msg.can_dlc >= 8) {
                last_0x010_rx = now;
                led2_on = !led2_on;
                gpio_put(LED2_PIN, led2_on ? 1 : 0);

                uint8_t v1 = msg.data[M1];
                uint8_t v2 = msg.data[M2];
                if (v1 != 0) {
                    motor1_cmd = v1;
                }
                if (v2 != 0) {
                    motor2_cmd = v2;
                }
            }
        }

        if (absolute_time_diff_us(last_0x010_rx, now) >= 2000000) {
            motor1_cmd = 128;
            motor2_cmd = 128;
        }

        if (absolute_time_diff_us(last_can_sec, now) >= 1000000) {
            last_can_sec = now;
            msg.can_id = CAN_ID_BOARD_STATUS;
            msg.can_dlc = 2;
            msg.data[0] = 0x08;
            msg.data[1] = (uint8_t)(M1 / 2);
            canBufferTx.putMsg(&msg);
        }

        sleep_ms(5);
    }
    return 0;
}
