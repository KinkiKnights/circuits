#include <stdio.h>
#include "pico/stdlib.h"
#include "hardware/gpio.h"
#include "hardware/pwm.h"

// ピン定義（PinAssign.md）
#define BUTTON1_PIN  23
#define BUTTON2_PIN  24
#define LED_RUN_PIN  27
#define LED1_PIN     25
#define LED2_PIN     26

#define MOTOR1_FWD_PIN  4
#define MOTOR1_BWD_PIN  5
#define MOTOR2_FWD_PIN  6
#define MOTOR2_BWD_PIN  7
#define MOTOR3_FWD_PIN  14
#define MOTOR3_BWD_PIN  15
#define MOTOR4_FWD_PIN  16
#define MOTOR4_BWD_PIN  17

#define NUM_MOTORS  4

// PWM: 約 5kHz
#define PWM_WRAP  1952u

#define CONTROL_PERIOD_MS  100u
#define LED_RUN_PERIOD_MS  200u

struct MotorPwm {
    uint slice;
    uint fwd_chan;
    uint bwd_chan;
};

static MotorPwm motors[NUM_MOTORS];
static float motor_duty[NUM_MOTORS];

static void set_motor_pwm(uint motor, uint16_t fwd_level, uint16_t bwd_level) {
    pwm_set_chan_level(motors[motor].slice, motors[motor].fwd_chan, fwd_level);
    pwm_set_chan_level(motors[motor].slice, motors[motor].bwd_chan, bwd_level);
}

static void apply_motor_duty(uint motor, float duty) {
    if (duty > 0.0f) {
        uint16_t level = (uint16_t)(duty * PWM_WRAP);
        set_motor_pwm(motor, level, 0);
    } else if (duty < 0.0f) {
        uint16_t level = (uint16_t)(-duty * PWM_WRAP);
        set_motor_pwm(motor, 0, level);
    } else {
        set_motor_pwm(motor, 0, 0);
    }
}

static void apply_all_motors(void) {
    for (uint i = 0; i < NUM_MOTORS; i++) {
        apply_motor_duty(i, motor_duty[i]);
    }
}

static void motor_pwm_init(void) {
    const uint fwd_pins[NUM_MOTORS] = {
        MOTOR1_FWD_PIN, MOTOR2_FWD_PIN, MOTOR3_FWD_PIN, MOTOR4_FWD_PIN
    };
    const uint bwd_pins[NUM_MOTORS] = {
        MOTOR1_BWD_PIN, MOTOR2_BWD_PIN, MOTOR3_BWD_PIN, MOTOR4_BWD_PIN
    };

    pwm_config cfg = pwm_get_default_config();
    pwm_config_set_wrap(&cfg, PWM_WRAP);
    pwm_config_set_clkdiv_int_frac(&cfg, 12, 205);

    bool slice_init[8] = {};

    for (uint i = 0; i < NUM_MOTORS; i++) {
        gpio_set_function(fwd_pins[i], GPIO_FUNC_PWM);
        gpio_set_function(bwd_pins[i], GPIO_FUNC_PWM);

        motors[i].slice = pwm_gpio_to_slice_num(fwd_pins[i]);
        motors[i].fwd_chan = pwm_gpio_to_channel(fwd_pins[i]);
        motors[i].bwd_chan = pwm_gpio_to_channel(bwd_pins[i]);

        if (!slice_init[motors[i].slice]) {
            pwm_init(motors[i].slice, &cfg, true);
            slice_init[motors[i].slice] = true;
        }

        motor_duty[i] = 0.0f;
        apply_motor_duty(i, 0.0f);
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

/**
 * 100ms 毎に呼び出され、各モータの出力 duty を計算する。
 * 本関数はユーザー側で実装する想定。現状はサンプルコードのみ。
 * duty: -1.0（全速逆転）～ +1.0（全速正転）
 */
uint32_t loop_count = 0;
void update_control(void) {
    loop_count++;
    if (loop_count == 1){
        motor_duty[0] = 0.0f;
        motor_duty[1] = 0.0f;
        motor_duty[2] = 0.0f;
        motor_duty[3] = 0.0f;
    }
    if (loop_count == 100){
        motor_duty[0] = 0.0f;
        motor_duty[1] = 0.3f;
        motor_duty[2] = -0.3f;
        motor_duty[3] = 0.0f;
    }
    if (loop_count == 120){
        motor_duty[0] = 0.8f;
    }
    if (loop_count == 140){
        motor_duty[0] = 0.8f;
        motor_duty[1] = -0.1f;
        motor_duty[2] = -0.1f;
        motor_duty[3] = 0.2f;
    }
    if (loop_count == 155){
        motor_duty[0] = 0.8f;
        motor_duty[1] = 0.0f;
        motor_duty[2] = 0.0f;
        motor_duty[3] = 0.0f;
    }
    if (loop_count == 180){
        motor_duty[0] = 0.0f;
        motor_duty[1] = 0.0f;
        motor_duty[2] = 0.0f;
        motor_duty[3] = 0.0f;
    }
    
    

    if (gpio_get(BUTTON1_PIN)) {
        motor_duty[0] = -0.5f;
    }

}

int main(void) {
    stdio_init_all();

    gpio_init_buttons_leds();
    motor_pwm_init();

    printf("Res2026Robot1Yosen Ready (%d motors)\n", NUM_MOTORS);

    absolute_time_t last_control = get_absolute_time();
    absolute_time_t last_led_run = get_absolute_time();
    bool led_run_on = false;

    while (true) {
        absolute_time_t now = get_absolute_time();

        if (absolute_time_diff_us(last_control, now) >= (int64_t)CONTROL_PERIOD_MS * 1000) {
            last_control = now;
            update_control();
            apply_all_motors();
        }

        if (absolute_time_diff_us(last_led_run, now) >= (int64_t)LED_RUN_PERIOD_MS * 1000) {
            last_led_run = now;
            led_run_on = !led_run_on;
            gpio_put(LED_RUN_PIN, led_run_on);
        }

        sleep_ms(1);
    }

    return 0;
}
