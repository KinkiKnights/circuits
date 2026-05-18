#include <stdio.h>
#include "pico/stdlib.h"
#include "pico/multicore.h"
#include "pico/stdio_uart.h"
#include "hardware/uart.h"
#include "hardware/spi.h"
#include "hardware/gpio.h"
#include "hardware/pwm.h"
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

// ハーフブリッジドライバ（PinAssign.md）
// AH, BH = PWM 10kHz / AL, BL = 回転方向 ON/OFF
// 【重要】AL+AH または BL+BH を同時ONにするとショートする。必ず AL+BH または BL+AH の組み合わせのみ使用すること。
#define MOTOR_AH_PIN 3   // PWM
#define MOTOR_AL_PIN 4   // 方向
#define MOTOR_BH_PIN 5   // PWM
#define MOTOR_BL_PIN 6   // 方向

#define PWM_FREQ_HZ  10000
#define PWM_WRAP_MAX 12499  // 125MHz / (12499+1) = 10kHz

static uint pwm_slice_ah;  // GPIO3 のスライス
static uint pwm_slice_bh;  // GPIO5 のスライス

/** 現在PWMを出力するピン（MOTOR_AH_PIN or MOTOR_BH_PIN）。motor_set_directionで切り替え */
static uint active_pwm_pin;

/** 回転方向 */
typedef enum { MOTOR_DIR_STOP = 0, MOTOR_DIR_FWD, MOTOR_DIR_REV } motor_dir_t;

/**
 * PWMデューティ設定（active_pwm_pin のピンのみ変更・0～PWM_WRAP_MAX）
 */
static void motor_set_duty(uint16_t level) {
    if (level > PWM_WRAP_MAX) level = PWM_WRAP_MAX;
    uint slice = pwm_gpio_to_slice_num(active_pwm_pin);
    pwm_set_chan_level(slice, PWM_CHAN_B, level);
}

/**
 * モータ方向設定（AL, BL の ON/OFF）と active_pwm_pin の切り替え
 * 正転: AL=ON, BL=OFF → AHをPWM / 逆転: AL=OFF, BL=ON → BHをPWM / 停止: 両方OFF
 */
motor_dir_t last_dir;
static void motor_set_direction(motor_dir_t dir) {
    // 同じ回転方向の場合はスキップ
    if (last_dir == dir) {return;}
    last_dir = dir;
    // 出力OFF
    gpio_put(MOTOR_AL_PIN, 0);
    gpio_put(MOTOR_BL_PIN, 0);
    pwm_set_chan_level(pwm_slice_ah, PWM_CHAN_B, 0);
    pwm_set_chan_level(pwm_slice_bh, PWM_CHAN_B, 0);
    sleep_ms(1000);
    // 出力ON
    switch (dir) {
        case MOTOR_DIR_FWD:
            active_pwm_pin = MOTOR_BH_PIN;
            gpio_put(MOTOR_AL_PIN, 1);
            break;
        case MOTOR_DIR_REV:
            active_pwm_pin = MOTOR_AH_PIN;
            gpio_put(MOTOR_BL_PIN, 1);
            break;
        default:
            active_pwm_pin = MOTOR_BH_PIN;  // 停止時はどちらでもよい（duty=0）
            gpio_put(MOTOR_AL_PIN, 0);
            gpio_put(MOTOR_BL_PIN, 0);
            break;
    }
}

/**
 * GPIO入力初期化
 */
static void initIn(uint pin) {
    gpio_init(pin);
    gpio_set_dir(pin, GPIO_IN);
    gpio_pull_up(pin);
}

/**
 * GPIO出力初期化
 */
static void initOut(uint pin) {
    gpio_init(pin);
    gpio_set_dir(pin, GPIO_OUT);
    gpio_put(pin, 0);
}

/**
 * PWM初期化
 */
static uint initPwm(uint pin) {
    gpio_set_function(pin, GPIO_FUNC_PWM);
    uint slice = pwm_gpio_to_slice_num(pin);
    pwm_set_wrap(slice, PWM_WRAP_MAX);
    pwm_set_chan_level(slice, PWM_CHAN_B, 0);
    pwm_set_clkdiv(slice, 1.f);
    pwm_set_enabled(slice, true);
    return slice;
}

/**
 * ハーフブリッジ初期化
 */
void motor_halfbridge_init(void) {
    initOut(MOTOR_AL_PIN);
    initOut(MOTOR_BL_PIN);
    // PWM初期化
    pwm_slice_ah = initPwm(MOTOR_AH_PIN);
    pwm_slice_bh = initPwm(MOTOR_BH_PIN);

    motor_set_direction(MOTOR_DIR_STOP);
    motor_set_duty(0);
}

/**
 * GPIO初期化（ボタンとLED）
 */
void gpio_init_buttons_leds(void) {
    // ボタン入力設定（プルアップ）
    initIn(BUTTON1_PIN);
    initIn(BUTTON2_PIN);
    
    // LED出力設定
    initOut(LED_RUN_PIN);
    initOut(LED1_PIN);
    initOut(LED2_PIN);
}

int main() {
    stdio_init_all();
    // UART1: GPIO20 TX, GPIO21 RX, 115200 baud（基板の割り当て）
    initSubCore();
    
    // GPIO初期化
    gpio_init_buttons_leds();
    motor_halfbridge_init();

    printf("Ready! HalfBridge: Button1=FWD, Button2=REV, PWM 10kHz\n\n");
    
    // 起動確認：LED点滅
    for (int i = 0; i < 3; i++) {
        gpio_put(LED_RUN_PIN, 1);
        sleep_ms(200);
        gpio_put(LED_RUN_PIN, 0);
        sleep_ms(200);
    }
    gpio_put(LED_RUN_PIN, 1);  // 常時点灯
    
    can_frame msg;
    uint8_t count_test = 0;

    while (true) {
        // ボタン読み取り（プルアップのため押下=LOW）
        bool btn1 = gpio_get(BUTTON1_PIN);  // 押しているとき true
        bool btn2 = gpio_get(BUTTON2_PIN);
        motor_dir_t dir = MOTOR_DIR_STOP;
        if (!btn1 && btn2) dir = MOTOR_DIR_FWD;   // Button1 のみ押下
        else if (btn1 && !btn2) dir = MOTOR_DIR_REV; // Button2 のみ押下
        else dir = MOTOR_DIR_STOP;
        
        // モータ制御
        motor_set_direction(dir);
        uint16_t duty = (dir != MOTOR_DIR_STOP) ? (PWM_WRAP_MAX / 4) : 0;
        motor_set_duty(duty);

        // LEDで押下状態表示（押下=LOW なので反転）
        gpio_put(LED1_PIN, btn1 ? 1 : 0);
        gpio_put(LED2_PIN, btn2 ? 1 : 0);

        /*
        if (canBufferRx.getMsg(&msg)) {
            if (msg.can_id == 0x100) {
                printf("CAN 0x100: %02X %02X %02X %02X\n", msg.data[0], msg.data[1], msg.data[2], msg.data[3]);
            }
        }

        // 接続確認用データ送信
        count_test = (count_test + 1) % 250;
        msg.can_id = 0x101;
        msg.can_dlc = 2;
        msg.data[0] = 100;
        msg.data[1] = count_test;
        canBufferTx.putMsg(&msg);
        */
        sleep_ms(10);
    }
    return 0;
}
