#include <stdio.h>
#include "pico/stdlib.h"
#include "hardware/gpio.h"

// ピン定義 (PinAssign.mdより)
#define BUTTON1_PIN 23
#define BUTTON2_PIN 24
#define LED_RUN_PIN 27
#define LED1_PIN 25
#define LED2_PIN 26
#define GPIO_IN1_PIN 41

// ボタンの前回の状態を保持
static bool button1_last_state = false;
static bool button2_last_state = false;
static bool gpio_in1_last_state = false;

// LEDの状態を管理
static bool led1_state = false;
static bool led2_state = false;
static bool led_run_state = false;

// ボタンの状態を読み取り（チャタリング対策付き）
bool read_button(uint pin) {
    static uint32_t last_time[32] = {0};
    static bool last_state[32] = {false};
    
    bool current_state = !gpio_get(pin); // ボタンは通常プルアップなので、押下時はLOW
    
    uint32_t now = to_us_since_boot(get_absolute_time());
    
    // チャタリング対策: 50ms以内の状態変化は無視
    if (current_state != last_state[pin]) {
        if (now - last_time[pin] > 50000) { // 50ms
            last_state[pin] = current_state;
            last_time[pin] = now;
            return current_state;
        }
    }
    
    return last_state[pin];
}

// LEDを点灯/消灯
void set_led(uint pin, bool state) {
    gpio_put(pin, state);
}

// LEDをトグル
void toggle_led(uint pin) {
    gpio_put(pin, !gpio_get(pin));
}

int main() {
    // 標準入出力の初期化（USBシリアル）
    stdio_init_all();
    
    // 初期化完了まで少し待機
    sleep_ms(2000);
    
    printf("\n=== CoreInterface 動作確認ファームウェア ===\n");
    printf("初期化中...\n");
    
    // ボタンの初期化（プルアップ有効）
    gpio_init(BUTTON1_PIN);
    gpio_set_dir(BUTTON1_PIN, GPIO_IN);
    gpio_pull_up(BUTTON1_PIN);
    
    gpio_init(BUTTON2_PIN);
    gpio_set_dir(BUTTON2_PIN, GPIO_IN);
    gpio_pull_up(BUTTON2_PIN);
    
    // GPIO_IN1の初期化（プルアップ有効）
    gpio_init(GPIO_IN1_PIN);
    gpio_set_dir(GPIO_IN1_PIN, GPIO_IN);
    gpio_pull_up(GPIO_IN1_PIN);
    
    // LEDの初期化（出力、初期状態はOFF）
    gpio_init(LED_RUN_PIN);
    gpio_set_dir(LED_RUN_PIN, GPIO_OUT);
    gpio_put(LED_RUN_PIN, false);
    
    gpio_init(LED1_PIN);
    gpio_set_dir(LED1_PIN, GPIO_OUT);
    gpio_put(LED1_PIN, false);
    
    gpio_init(LED2_PIN);
    gpio_set_dir(LED2_PIN, GPIO_OUT);
    gpio_put(LED2_PIN, false);
    
    printf("初期化完了\n");
    printf("ピン割り当て:\n");
    printf("  Button1: GPIO%d\n", BUTTON1_PIN);
    printf("  Button2: GPIO%d\n", BUTTON2_PIN);
    printf("  LED_RUN: GPIO%d\n", LED_RUN_PIN);
    printf("  LED1: GPIO%d\n", LED1_PIN);
    printf("  LED2: GPIO%d\n", LED2_PIN);
    printf("  GPIO_IN1: GPIO%d\n", GPIO_IN1_PIN);
    printf("\n動作確認開始...\n");
    printf("  - Button1を押すとLED1がトグル\n");
    printf("  - Button2を押すとLED2がトグル\n");
    printf("  - LED_RUNは1秒間隔で点滅\n");
    printf("  - GPIO_IN1の状態を監視\n");
    printf("==========================================\n\n");
    
    // 動作確認用のカウンタ
    uint32_t run_led_counter = 0;
    uint32_t status_counter = 0;
    
    while (true) {
        // Button1の状態を読み取り
        bool button1_state = read_button(BUTTON1_PIN);
        if (button1_state && !button1_last_state) {
            // ボタンが押された（エッジ検出）
            led1_state = !led1_state;
            set_led(LED1_PIN, led1_state);
            printf("[Button1] 押下検出 - LED1: %s\n", led1_state ? "ON" : "OFF");
        }
        button1_last_state = button1_state;
        
        // Button2の状態を読み取り
        bool button2_state = read_button(BUTTON2_PIN);
        if (button2_state && !button2_last_state) {
            // ボタンが押された（エッジ検出）
            led2_state = !led2_state;
            set_led(LED2_PIN, led2_state);
            printf("[Button2] 押下検出 - LED2: %s\n", led2_state ? "ON" : "OFF");
        }
        button2_last_state = button2_state;
        
        // GPIO_IN1の状態を読み取り
        bool gpio_in1_state = !gpio_get(GPIO_IN1_PIN); // プルアップなので反転
        if (gpio_in1_state != gpio_in1_last_state) {
            printf("[GPIO_IN1] 状態変化: %s\n", gpio_in1_state ? "HIGH" : "LOW");
            gpio_in1_last_state = gpio_in1_state;
        }
        
        // LED_RUNを1秒間隔で点滅
        run_led_counter++;
        if (run_led_counter >= 100) { // 10ms * 100 = 1秒
            led_run_state = !led_run_state;
            set_led(LED_RUN_PIN, led_run_state);
            run_led_counter = 0;
        }
        
        // 5秒ごとに状態を表示
        status_counter++;
        if (status_counter >= 500) { // 10ms * 500 = 5秒
            printf("\n[状態レポート]\n");
            printf("  Button1: %s\n", button1_state ? "押下" : "解放");
            printf("  Button2: %s\n", button2_state ? "押下" : "解放");
            printf("  GPIO_IN1: %s\n", gpio_in1_state ? "HIGH" : "LOW");
            printf("  LED1: %s\n", led1_state ? "ON" : "OFF");
            printf("  LED2: %s\n", led2_state ? "ON" : "OFF");
            printf("  LED_RUN: %s\n", led_run_state ? "ON" : "OFF");
            printf("\n");
            status_counter = 0;
        }
        
        sleep_ms(10); // 10ms間隔でループ
    }
    
    return 0;
}
