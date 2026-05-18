#include <stdio.h>
#include "pico/stdlib.h"
#include "hardware/pwm.h"
#include "subCore.hpp"

// ピン定義（PinAssign.mdより）
#define BUTTON1_PIN 23
#define BUTTON2_PIN 24
#define LED_RUN_PIN 27
#define LED1_PIN 25
#define LED2_PIN 26

#define RELAY1 3
#define RELAY2 1
#define RELAY3 43
#define RELAY4 42



void relay_init(void) {
    gpio_init(RELAY1);
    gpio_set_dir(RELAY1, GPIO_OUT);
    gpio_init(RELAY2);
    gpio_set_dir(RELAY2, GPIO_OUT);
    gpio_init(RELAY3);
    gpio_set_dir(RELAY3, GPIO_OUT);
    gpio_init(RELAY4);
    gpio_set_dir(RELAY4, GPIO_OUT);

    gpio_put(RELAY1, 0);
    gpio_put(RELAY2, 0);
    gpio_put(RELAY3, 0);
    gpio_put(RELAY4, 0);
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
    initSubCore();
    printf("\n=== IR2302 Motor Driver Test Program ===\n");
    printf("Initializing...\n");
    
    // GPIO初期化
    gpio_init_buttons_leds();
    relay_init();
    printf("Ready!\n\n");
    
    // 起動確認：LED点滅
    for (int i = 0; i < 3; i++) {
        gpio_put(LED_RUN_PIN, 1);
        sleep_ms(200);
        gpio_put(LED_RUN_PIN, 0);
        sleep_ms(200);
    }
    gpio_put(LED_RUN_PIN, 1);  // 常時点灯
    
    can_frame msg;
    bool is_safety=true;
    bool is_runled=false;
    bool is_can_rx=false;
    while (true) {
        
        while (canBufferRx.getMsg(&msg))
        {
            if (msg.can_id != 0x000)continue;
            is_can_rx = !is_can_rx;
            gpio_put(LED2_PIN, is_can_rx);
            if (msg.data[0] == 0x01){
                is_safety = true;
            }
            else{
                is_safety = false;
            }
        }
        
        if (is_safety) {
            gpio_put(RELAY1, 1);
            gpio_put(RELAY2, 1);
            gpio_put(RELAY3, 1);
            gpio_put(RELAY4, 1);
        }
        else{
            gpio_put(RELAY1, 0);
            gpio_put(RELAY2, 0);
            gpio_put(RELAY3, 0);
            gpio_put(RELAY4, 0);
        }

        // ループ待機処理
        sleep_ms(200);
        gpio_put(LED_RUN_PIN, is_runled);
        is_runled = !is_runled;
    }
    
    return 0;
}
