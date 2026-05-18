#include <stdio.h>
#include "pico/stdlib.h"
#include "hardware/pwm.h"

// ピン定義（PinAssign.mdより）
#define BUTTON1_PIN 23
#define BUTTON2_PIN 24
#define LED_RUN_PIN 27
#define LED1_PIN 25
#define LED2_PIN 26

// モーター1 PWMピン
#define MOTOR1_PWMA_PIN 38
#define MOTOR1_PWMB_PIN 41

// モーター2 PWMピン
#define MOTOR2_PWMA_PIN 39
#define MOTOR2_PWMB_PIN 37

// PWM設定
// 125MHz / ((PWM_WRAP + 1) * CLKDIV) = PWM_FREQ_HZ
// → PWM_FREQ_HZ=1kHz, PWM_WRAP=999, CLKDIV=125 でちょうど1kHz
#define PWM_FREQ_HZ 1000   // 1kHz
#define PWM_WRAP 999       // 125MHz / (1000Hz * 125) - 1 = 999
#define MOTOR_MAX_SPEED 1000  // 最大速度（0-1000）

// モーター番号
#define MOTOR1 0
#define MOTOR2 1

// グローバル変数：PWMスライス番号とチャンネル（各ピンごとに独立）
static uint motor1_pwma_slice;
static uint motor1_pwma_channel;
static uint motor1_pwmb_slice;
static uint motor1_pwmb_channel;
static uint motor2_pwma_slice;
static uint motor2_pwma_channel;
static uint motor2_pwmb_slice;
static uint motor2_pwmb_channel;

/**
 * モーター速度設定
 * @param motor モーター番号 (0=Motor1, 1=Motor2)
 * @param speed 速度 (-1000～+1000, 負の値=後進, 正の値=前進, 0=停止)
 */
void motor_set_speed(uint motor, int16_t speed) {
    uint pwma_slice, pwma_channel;
    uint pwmb_slice, pwmb_channel;
    
    if (motor == MOTOR1) {
        pwma_slice = motor1_pwma_slice;
        pwma_channel = motor1_pwma_channel;
        pwmb_slice = motor1_pwmb_slice;
        pwmb_channel = motor1_pwmb_channel;
    } else if (motor == MOTOR2) {
        pwma_slice = motor2_pwma_slice;
        pwma_channel = motor2_pwma_channel;
        pwmb_slice = motor2_pwmb_slice;
        pwmb_channel = motor2_pwmb_channel;
    } else {
        return;  // 無効なモーター番号
    }
    
    // 速度を制限
    if (speed > MOTOR_MAX_SPEED) speed = MOTOR_MAX_SPEED;
    if (speed < -MOTOR_MAX_SPEED) speed = -MOTOR_MAX_SPEED;
    
    // フルブリッジ制御（PWMAとPWMBは別のスライス）
    if (speed > 0) {
        // 前進: PWMA = PWM, PWMB = 0
        uint16_t level = (speed * PWM_WRAP) / MOTOR_MAX_SPEED;
        pwm_set_chan_level(pwma_slice, pwma_channel, level);
        pwm_set_chan_level(pwmb_slice, pwmb_channel, 0);
    } else if (speed < 0) {
        // 後進: PWMA = 0, PWMB = PWM
        uint16_t level = (-speed * PWM_WRAP) / MOTOR_MAX_SPEED;
        pwm_set_chan_level(pwma_slice, pwma_channel, 0);
        pwm_set_chan_level(pwmb_slice, pwmb_channel, level);
    } else {
        // 停止: PWMA = 0, PWMB = 0
        pwm_set_chan_level(pwma_slice, pwma_channel, 0);
        pwm_set_chan_level(pwmb_slice, pwmb_channel, 0);
    }
}

/**
 * モーター停止
 * @param motor モーター番号 (0=Motor1, 1=Motor2)
 */
void motor_stop(uint motor) {
    motor_set_speed(motor, 0);
}

/**
 * PWM初期化
 * PWMAとPWMBは別のPWMスライスであることを前提とする
 */
void pwm_init_motors(void) {
    // PWM設定（全スライス共通）
    pwm_config config = pwm_get_default_config();
    pwm_config_set_clkdiv(&config, 12.0f);  // 分周して1kHzに設定
    pwm_config_set_wrap(&config, PWM_WRAP);
    pwm_config_set_phase_correct(&config, false);  // 通常モード
    
    // Motor1 PWMA初期化（GPIO41）
    gpio_set_function(MOTOR1_PWMA_PIN, GPIO_FUNC_PWM);
    motor1_pwma_slice = pwm_gpio_to_slice_num(MOTOR1_PWMA_PIN);
    motor1_pwma_channel = pwm_gpio_to_channel(MOTOR1_PWMA_PIN);
    pwm_init(motor1_pwma_slice, &config, true);
    
    // Motor1 PWMB初期化（GPIO38）
    gpio_set_function(MOTOR1_PWMB_PIN, GPIO_FUNC_PWM);
    motor1_pwmb_slice = pwm_gpio_to_slice_num(MOTOR1_PWMB_PIN);
    motor1_pwmb_channel = pwm_gpio_to_channel(MOTOR1_PWMB_PIN);
    // PWMBが別のスライスの場合のみ初期化
    if (motor1_pwmb_slice != motor1_pwma_slice) {
        pwm_init(motor1_pwmb_slice, &config, true);
    }
    
    // Motor2 PWMA初期化（GPIO39）
    gpio_set_function(MOTOR2_PWMA_PIN, GPIO_FUNC_PWM);
    motor2_pwma_slice = pwm_gpio_to_slice_num(MOTOR2_PWMA_PIN);
    motor2_pwma_channel = pwm_gpio_to_channel(MOTOR2_PWMA_PIN);
    // まだ初期化されていないスライスの場合のみ初期化
    if (motor2_pwma_slice != motor1_pwma_slice && 
        motor2_pwma_slice != motor1_pwmb_slice) {
        pwm_init(motor2_pwma_slice, &config, true);
    }
    
    // Motor2 PWMB初期化（GPIO37）
    gpio_set_function(MOTOR2_PWMB_PIN, GPIO_FUNC_PWM);
    motor2_pwmb_slice = pwm_gpio_to_slice_num(MOTOR2_PWMB_PIN);
    motor2_pwmb_channel = pwm_gpio_to_channel(MOTOR2_PWMB_PIN);
    // まだ初期化されていないスライスの場合のみ初期化
    if (motor2_pwmb_slice != motor1_pwma_slice && 
        motor2_pwmb_slice != motor1_pwmb_slice &&
        motor2_pwmb_slice != motor2_pwma_slice) {
        pwm_init(motor2_pwmb_slice, &config, true);
    }
    
    // 初期状態：停止
    motor_stop(MOTOR1);
    motor_stop(MOTOR2);
}

/**
 * GPIO初期化（ボタンとLED）
 */
void gpio_init_buttons_leds(void) {
    // ボタン入力設定（プルアップ）
    gpio_init(BUTTON1_PIN);
    gpio_set_dir(BUTTON1_PIN, GPIO_IN);
    gpio_pull_up(BUTTON1_PIN);
    
    gpio_init(BUTTON2_PIN);
    gpio_set_dir(BUTTON2_PIN, GPIO_IN);
    gpio_pull_up(BUTTON2_PIN);
    
    // LED出力設定
    gpio_init(LED_RUN_PIN);
    gpio_set_dir(LED_RUN_PIN, GPIO_OUT);
    
    gpio_init(LED1_PIN);
    gpio_set_dir(LED1_PIN, GPIO_OUT);
    
    gpio_init(LED2_PIN);
    gpio_set_dir(LED2_PIN, GPIO_OUT);
    
    // 初期状態：LED消灯
    gpio_put(LED_RUN_PIN, 0);
    gpio_put(LED1_PIN, 0);
    gpio_put(LED2_PIN, 0);
}

int main() {
    stdio_init_all();
    
    printf("\n=== IR2302 Motor Driver Test Program ===\n");
    printf("Initializing...\n");
    
    // GPIO初期化
    gpio_init_buttons_leds();
    
    // PWM初期化
    pwm_init_motors();
    
    printf("PWM initialized: %d Hz (Wrap: %d)\n", PWM_FREQ_HZ, PWM_WRAP);
    printf("Motor1 PWMA: Slice %d, Channel %d\n", motor1_pwma_slice, motor1_pwma_channel);
    printf("Motor1 PWMB: Slice %d, Channel %d\n", motor1_pwmb_slice, motor1_pwmb_channel);
    printf("Motor2 PWMA: Slice %d, Channel %d\n", motor2_pwma_slice, motor2_pwma_channel);
    printf("Motor2 PWMB: Slice %d, Channel %d\n", motor2_pwmb_slice, motor2_pwmb_channel);
    printf("Ready!\n\n");
    
    // 起動確認：LED点滅
    for (int i = 0; i < 3; i++) {
        gpio_put(LED_RUN_PIN, 1);
        sleep_ms(200);
        gpio_put(LED_RUN_PIN, 0);
        sleep_ms(200);
    }
    gpio_put(LED_RUN_PIN, 1);  // 常時点灯
    
    // 自動テストモード
    bool auto_test_mode = true;
    uint32_t test_start_time = 0;
    int test_phase = 0;  // 0:前進, 1:停止, 2:後進, 3:停止
    uint motor_under_test = MOTOR1;
    
    // ボタン状態
    bool button1_pressed = false;
    bool button2_pressed = false;
    bool button1_last = true;
    bool button2_last = true;
    
    printf("Starting test sequence...\n");
    printf("Press Button1 to control Motor1 manually\n");
    printf("Press Button2 to control Motor2 manually\n\n");
    
    while (true) {
        // ボタン読み取り（プルアップなので、押下時はLOW）
        bool button1_current = !gpio_get(BUTTON1_PIN);
        bool button2_current = !gpio_get(BUTTON2_PIN);
        
        // ボタン押下検出（エッジ検出）
        if (button1_current && !button1_last) {
            button1_pressed = !button1_pressed;
            auto_test_mode = false;
            if (button1_pressed) {
                printf("Button1: Motor1 Forward\n");
                motor_set_speed(MOTOR1, 800);
                gpio_put(LED1_PIN, 1);
            } else {
                printf("Button1: Motor1 Stop\n");
                motor_stop(MOTOR1);
                gpio_put(LED1_PIN, 0);
            }
        }
        
        if (button2_current && !button2_last) {
            button2_pressed = !button2_pressed;
            auto_test_mode = false;
            if (button2_pressed) {
                printf("Button2: Motor2 Forward\n");
                motor_set_speed(MOTOR2, 500);
                gpio_put(LED2_PIN, 1);
            } else {
                printf("Button2: Motor2 Stop\n");
                motor_stop(MOTOR2);
                gpio_put(LED2_PIN, 0);
            }
        }
        
        button1_last = button1_current;
        button2_last = button2_current;
        
        // 自動テストモード
        if (auto_test_mode) {
            uint32_t current_time = to_ms_since_boot(get_absolute_time());
            
            if (test_start_time == 0) {
                test_start_time = current_time;
            }
            
            uint32_t elapsed = (current_time - test_start_time);
            
            switch (test_phase) {
                case 0:  // 前進（2秒）
                    if (elapsed < 2000) {
                        motor_set_speed(motor_under_test, 500);
                        if (motor_under_test == MOTOR1) {
                            gpio_put(LED1_PIN, 1);
                        } else {
                            gpio_put(LED2_PIN, 1);
                        }
                    } else {
                        test_phase = 1;
                        test_start_time = current_time;
                        motor_stop(motor_under_test);
                        if (motor_under_test == MOTOR1) {
                            gpio_put(LED1_PIN, 0);
                        } else {
                            gpio_put(LED2_PIN, 0);
                        }
                    }
                    break;
                    
                case 1:  // 停止（1秒）
                    if (elapsed >= 1000) {
                        test_phase = 2;
                        test_start_time = current_time;
                    }
                    break;
                    
                case 2:  // 後進（2秒）
                    if (elapsed < 2000) {
                        motor_set_speed(motor_under_test, -500);
                        if (motor_under_test == MOTOR1) {
                            gpio_put(LED1_PIN, 1);
                        } else {
                            gpio_put(LED2_PIN, 1);
                        }
                    } else {
                        test_phase = 3;
                        test_start_time = current_time;
                        motor_stop(motor_under_test);
                        if (motor_under_test == MOTOR1) {
                            gpio_put(LED1_PIN, 0);
                        } else {
                            gpio_put(LED2_PIN, 0);
                        }
                    }
                    break;
                    
                case 3:  // 停止（1秒）
                    if (elapsed >= 1000) {
                        // 次のモーターに切り替え
                        if (motor_under_test == MOTOR1) {
                            motor_under_test = MOTOR2;
                            printf("Testing Motor2...\n");
                        } else {
                            motor_under_test = MOTOR1;
                            printf("Testing Motor1...\n");
                        }
                        test_phase = 0;
                        test_start_time = current_time;
                    }
                    break;
            }
        }
        
        sleep_ms(10);  // 10msループ
    }
    
    return 0;
}
