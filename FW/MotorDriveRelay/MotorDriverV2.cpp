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

// モーター1～4 PWMピン（PinAssign.md: 4個のモータードライバ駆動基板）
#define RELAY1_PIN 1
#define RELAY2_PIN 2
#define RELAY3_PIN 3
#define RELAY4_PIN 4

// PWM設定
// 125MHz / ((PWM_WRAP + 1) * CLKDIV) = PWM_FREQ_HZ
// → PWM_FREQ_HZ=1kHz, PWM_WRAP=999, CLKDIV=125 でちょうど1kHz
#define PWM_FREQ_HZ 1000   // 1kHz
#define PWM_WRAP 999       // 125MHz / (1000Hz * 125) - 1 = 999
#define MOTOR_MAX_SPEED 1000  // 最大速度（0-1000）

// 指定スライスが既に初期化済みかチェック用
static bool slice_initialized[8] = { false };

static void pwm_init_slice_if_needed(uint slice, pwm_config* pconfig) {
    if (slice < 8 && !slice_initialized[slice]) {
        pwm_init(slice, pconfig, true);
        slice_initialized[slice] = true;
    }
}


/**
 * PWM初期化（4モーター対応）
 * PWMAとPWMBは別のPWMスライスであることを前提とする
 */
void pwm_init_relay(void) {
    gpio_init(RELAY1_PIN);
    gpio_set_dir(RELAY1_PIN, GPIO_OUT);
    gpio_init(RELAY2_PIN);
    gpio_set_dir(RELAY2_PIN, GPIO_OUT);
    gpio_init(RELAY3_PIN);
    gpio_set_dir(RELAY3_PIN, GPIO_OUT);
    gpio_init(RELAY4_PIN);
    gpio_set_dir(RELAY4_PIN, GPIO_OUT);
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
    // UART1: GPIO20 TX, GPIO21 RX, 115200 baud（基板の割り当て）
    initSubCore();
    
    // GPIO初期化
    gpio_init_buttons_leds();
    // PWM初期化
    pwm_init_relay();

    printf("Ready! (4 motors)\n\n");
    
    // 起動確認：LED点滅
    for (int i = 0; i < 3; i++) {
        gpio_put(LED_RUN_PIN, 1);
        sleep_ms(200);
        gpio_put(LED_RUN_PIN, 0);
        sleep_ms(200);
    }
    gpio_put(LED_RUN_PIN, 1);  // 常時点灯
    
    int16_t order_duty[4] = {0, 0, 0, 0};
    
    can_frame msg;
    uint8_t count_test = 0;
    uint8_t can_rx_led = 0;
    uint8_t can_rxall_led = 0;

    uint8_t RelayPins[4] = {1, 2, 3, 4};

    while (true) {
        if (canBufferRx.getMsg(&msg)) {
            can_rxall_led = 1 - can_rxall_led;
            gpio_put(LED1_PIN, can_rxall_led);
            if (msg.can_id != 0x102)continue;
            // 自基板宛データ受信時にLED点滅
            can_rx_led = 1 - can_rx_led;
            gpio_put(LED2_PIN, can_rx_led);

            // 制御対象モーターに対して速度Dutyを送信
            printf("Received data: %02X %02X %02X %02X\n", msg.data[0], msg.data[1], msg.data[2], msg.data[3]);
            for (int i = 0; i < 4; i++) {

                if (msg.data[i] == 1) {        
                    gpio_put(RelayPins[i], 1);
                }
                else if (msg.data[i] == 0) {
                    gpio_put(RelayPins[i], 0);
                }
            }
        }
        else{
            printf("No CAN message received %d\n", count_test_run);
            
        }
        // 接続確認用データ送信
        count_test = (count_test + 1) % 250;
        msg.can_id = 0x101;
        msg.can_dlc = 2;
        msg.data[0] = 100;
        msg.data[1] = count_test;
        canBufferTx.putMsg(&msg); 
        sleep_ms(100);
    }
    return 0;
}
