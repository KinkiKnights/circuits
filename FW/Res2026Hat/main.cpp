#include <stdio.h>
#include "pico/stdlib.h"
#include "pico/multicore.h"
#include "pico/stdio_uart.h"
#include "hardware/uart.h"
#include "hardware/gpio.h"
#include "hardware/pwm.h"
#include "hardware/pio.h"
#include "ws2812.pio.h"
#include "subCore.hpp"

// この基板が担当する先頭サーボ番号（0: CAN 0x0200 / 8: CAN 0x0201）
#ifndef M1
#define M1 0
#endif

#if (M1 != 0) && (M1 != 8)
#error "M1 must be 0 (servos 0-7) or 8 (servos 8-15)"
#endif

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

// WS2812 LED テープ
#define WS2812_PIN       19
#define WS2812_LED_COUNT 50

#define NUM_SERVOS        8u
#define SERVO_PWM_FIRST_PIN 4u

// --- サーボ PWM 定数（周波数・パルス幅をここで調整） ---
// f_pwm = 125MHz / (SERVO_PWM_CLKDIV * (SERVO_PWM_WRAP + 1))
#define SERVO_PWM_CLKDIV     25u
#define SERVO_PWM_WRAP       99999u
#define SERVO_FRAME_US       20000u   // 50 Hz
#define SERVO_PULSE_MIN_US   600u    // 最小 ON 時間 [us]
#define SERVO_PULSE_MAX_US   2500u    // 最大 ON 時間 [us]

#define CAN_ID_SERVO_0       0x200u
#define CAN_ID_SERVO_1       0x201u
#define CAN_ID_SERVO_FB_0    0x210u
#define CAN_ID_SERVO_FB_1    0x211u
#define CAN_ID_LED2_TRIGGER  0x010u
#define CAN_ID_WS2812        0x025u  // data[0]: 0=消灯, 1=白20s/消灯5s, 2=エクストリーム(虹)
#define CAN_ID_HEARTBEAT     0x220u

#define CAN_ID_SERVO_CMD     ((M1) < 8 ? CAN_ID_SERVO_0 : CAN_ID_SERVO_1)
#define CAN_ID_SERVO_FB      ((M1) < 8 ? CAN_ID_SERVO_FB_0 : CAN_ID_SERVO_FB_1)

#define LED_RUN_PERIOD_MS    200u
#define STATUS_PRINT_MS      500u
#define SERVO_FB_PERIOD_MS   200u
#define BUTTON_STEP          1u
#define BUTTON_STEP_MS       50u
#define SERVO_ANGLE_CENTER   127u
#define WS2812_WHITE_ON_MS   20000u  // 白点灯時間
#define WS2812_WHITE_OFF_MS  5000u   // 消灯時間
#define WS2812_WHITE_CYCLE_MS (WS2812_WHITE_ON_MS + WS2812_WHITE_OFF_MS)

/** 押下時 HIGH（基板のボタン回路） */
static inline bool button_pressed(uint gpio) {
    return gpio_get(gpio);
}

typedef struct {
    uint pin;
    uint slice;
    uint chan;
} servo_pwm_t;

static servo_pwm_t servos[NUM_SERVOS];
static uint8_t servo_angle[NUM_SERVOS];  // 0=未設定(Duty0), 1~255=角度指令
static bool servo_engaged[NUM_SERVOS];   // ボタン/CAN で一度でも指令済み

// WS2812 用ステート
static PIO ws2812_pio = pio0;
static uint ws2812_sm = 0;
static uint ws2812_offset = 0;
static uint8_t ws2812_pattern_index = 1;  // 起動時: 白20s/消灯5s 繰り返し

static inline void ws2812_put_pixel(uint32_t pixel_grb) {
    pio_sm_put_blocking(ws2812_pio, ws2812_sm, pixel_grb << 8u);
}

static inline uint32_t ws2812_rgb(uint8_t r, uint8_t g, uint8_t b) {
    // WS2812 は GRB 順
    return ((uint32_t)g << 16) | ((uint32_t)r << 8) | b;
}

static uint16_t pulse_us_to_level(uint32_t pulse_us) {
    return (uint16_t)((uint64_t)pulse_us * (SERVO_PWM_WRAP + 1u) / SERVO_FRAME_US);
}

// === WS2812 パターン制御 ===
static void ws2812_show_all(uint8_t r, uint8_t g, uint8_t b) {
    for (uint i = 0; i < WS2812_LED_COUNT; i++) {
        ws2812_put_pixel(ws2812_rgb(r, g, b));
    }
}

static void ws2812_clear(void) {
    ws2812_show_all(0, 0, 0);
}

static void ws2812_pattern_update(uint32_t tick_ms) {
    // tick_ms: おおよその経過時間 [ms]
    // pattern: 0=消灯, 1=白20s/消灯5s繰り返し, 2=エクストリーム（先端から左へ流れる虹）
    switch (ws2812_pattern_index) {
    default:
    case 0:
        ws2812_clear();
        break;
    case 1: {
        // 20秒白点灯 → 5秒消灯 を繰り返す
        uint32_t phase = tick_ms % WS2812_WHITE_CYCLE_MS;
        if (phase < WS2812_WHITE_ON_MS) {
            ws2812_show_all(32, 32, 32);
        } else {
            ws2812_clear();
        }
        break;
    }
    case 2: {
        // 先端(i=0)から根元側へ虹が流れる
        uint base = (tick_ms / 20) % 256;
        for (uint i = 0; i < WS2812_LED_COUNT; i++) {
            uint8_t phase = (uint8_t)((base + i * 5) & 0xFF);
            uint8_t r, g, b;
            if (phase < 85) {
                r = phase * 3;
                g = 255 - phase * 3;
                b = 0;
            } else if (phase < 170) {
                phase -= 85;
                r = 255 - phase * 3;
                g = 0;
                b = phase * 3;
            } else {
                phase -= 170;
                r = 0;
                g = phase * 3;
                b = 255 - phase * 3;
            }
            ws2812_put_pixel(ws2812_rgb(r >> 2, g >> 2, b >> 2));
        }
        break;
    }
    }
}

static uint32_t angle_to_pulse_us(uint8_t angle) {
    if (angle == 0) {
        return 0;
    }
    return SERVO_PULSE_MIN_US +
        (uint32_t)(angle - 1u) * (SERVO_PULSE_MAX_US - SERVO_PULSE_MIN_US) / 254u;
}

static uint16_t angle_to_level(uint8_t angle) {
    return pulse_us_to_level(angle_to_pulse_us(angle));
}

static void servo_apply(uint8_t idx) {
    pwm_set_chan_level(servos[idx].slice, servos[idx].chan, angle_to_level(servo_angle[idx]));
}

static void servo_pwm_init(void) {
    pwm_config cfg = pwm_get_default_config();
    pwm_config_set_wrap(&cfg, SERVO_PWM_WRAP);
    pwm_config_set_clkdiv_int_frac(&cfg, SERVO_PWM_CLKDIV, 0);

    bool slice_init[8] = {false};

    for (uint8_t i = 0; i < NUM_SERVOS; i++) {
        uint pin = SERVO_PWM_FIRST_PIN + i;
        servos[i].pin = pin;
        servos[i].slice = pwm_gpio_to_slice_num(pin);
        servos[i].chan = pwm_gpio_to_channel(pin);
        gpio_set_function(pin, GPIO_FUNC_PWM);

        if (!slice_init[servos[i].slice]) {
            pwm_init(servos[i].slice, &cfg, true);
            slice_init[servos[i].slice] = true;
        }

        servo_angle[i] = 0;
        servo_engaged[i] = false;
        servo_apply(i);
    }
}

static void ws2812_init(void) {
    ws2812_offset = pio_add_program(ws2812_pio, &ws2812_program);
    ws2812_sm = pio_claim_unused_sm(ws2812_pio, true);
    ws2812_program_init(ws2812_pio, ws2812_sm, ws2812_offset, WS2812_PIN, 800000.0f, false);
    ws2812_clear();
}

static void apply_can_servo_byte(uint8_t local_idx, uint8_t val) {
    if (val == 0) {
        return;
    }
    servo_angle[local_idx] = val;
    servo_engaged[local_idx] = true;
    servo_apply(local_idx);
}

static void print_servo_outputs(void) {
    printf("angle:");
    for (uint8_t i = 0; i < NUM_SERVOS; i++) {
        printf(" P%d=%u", (int)(M1 + i), (unsigned)servo_angle[i]);
    }
    printf("\n");
}

/** 現在の PWM 制御値（指令値）を CAN 送信。0=無出力, 1~255=制御位置 */
static void send_servo_feedback(can_frame *msg) {
    msg->can_id = CAN_ID_SERVO_FB;
    msg->can_dlc = 8;
    for (uint8_t i = 0; i < NUM_SERVOS; i++) {
        msg->data[i] = servo_angle[i];
    }
    canBufferTx.putMsg(msg);
}

static void nudge_all_servos(int8_t delta) {
    for (uint8_t i = 0; i < NUM_SERVOS; i++) {
        int16_t current = servo_angle[i];
        if (!servo_engaged[i] && current == 0) {
            current = SERVO_ANGLE_CENTER;
        }
        servo_engaged[i] = true;
        int16_t next = current + delta;
        if (next < 0) {
            next = 0;
        } else if (next > 255) {
            next = 255;
        }
        servo_angle[i] = (uint8_t)next;
        servo_apply(i);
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
    servo_pwm_init();
    ws2812_init();

    printf("Res2026Hat Ready (M1=%d, cmd=0x%03X, fb=0x%03X, led=0x%03X)\n",
           M1, (unsigned)CAN_ID_SERVO_CMD, (unsigned)CAN_ID_SERVO_FB,
           (unsigned)CAN_ID_WS2812);
    printf("PWM period=%luus min_on=%luus max_on=%luus\n",
           (unsigned long)SERVO_FRAME_US,
           (unsigned long)SERVO_PULSE_MIN_US,
           (unsigned long)SERVO_PULSE_MAX_US);
    printf("WS2812 CAN 0x%03X: 0=off, 1=white(20s)/off(5s), 2=extreme(rainbow)\n\n",
           (unsigned)CAN_ID_WS2812);

    can_frame msg;
    absolute_time_t last_heartbeat = get_absolute_time();
    absolute_time_t last_servo_fb = get_absolute_time();
    absolute_time_t last_led_run = get_absolute_time();
    absolute_time_t last_ws2812_update = get_absolute_time();
    absolute_time_t last_status_print = get_absolute_time();
    bool led_run_on = false;
    bool led1_on = false;
    bool led2_on = false;

    while (true) {
        absolute_time_t now = get_absolute_time();

        // WS2812 パターン更新（おおよそ 20ms 周期）
        if (absolute_time_diff_us(last_ws2812_update, now) >= 20000) {
            last_ws2812_update = now;
            uint32_t tick_ms = to_ms_since_boot(now);
            ws2812_pattern_update(tick_ms);
        }

        if (absolute_time_diff_us(last_led_run, now) >= (int64_t)LED_RUN_PERIOD_MS * 1000) {
            last_led_run = now;
            led_run_on = !led_run_on;
            gpio_put(LED_RUN_PIN, led_run_on ? 1 : 0);
        }

        if (canBufferRx.getMsg(&msg)) {
            led1_on = !led1_on;
            gpio_put(LED1_PIN, led1_on ? 1 : 0);

            if (msg.can_id == CAN_ID_LED2_TRIGGER) {
                led2_on = !led2_on;
                gpio_put(LED2_PIN, led2_on ? 1 : 0);
            }

            if (msg.can_id == CAN_ID_WS2812 && msg.can_dlc >= 1) {
                uint8_t mode = msg.data[0];
                if (mode <= 2) {
                    ws2812_pattern_index = mode;
                }
            }

            if (msg.can_id == CAN_ID_SERVO_CMD && msg.can_dlc >= 8) {
                for (uint8_t i = 0; i < NUM_SERVOS; i++) {
                    apply_can_servo_byte(i, msg.data[i]);
                }
            }
        }

        if (absolute_time_diff_us(last_heartbeat, now) >= 1000000) {
            last_heartbeat = now;
            msg.can_id = CAN_ID_HEARTBEAT;
            msg.can_dlc = 1;
            msg.data[0] = (uint8_t)(0x010u + M1);
            canBufferTx.putMsg(&msg);
        }

        if (absolute_time_diff_us(last_servo_fb, now) >= (int64_t)SERVO_FB_PERIOD_MS * 1000) {
            last_servo_fb = now;
            send_servo_feedback(&msg);
        }

        if (absolute_time_diff_us(last_status_print, now) >= (int64_t)STATUS_PRINT_MS * 1000) {
            last_status_print = now;
            print_servo_outputs();
        }

        sleep_ms(5);
    }
    return 0;
}
