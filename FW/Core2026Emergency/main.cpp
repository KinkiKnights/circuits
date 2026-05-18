#include <stdio.h>
#include "pico/stdlib.h"
#include "pico/multicore.h"
#include "hardware/gpio.h"
#include "subCore.hpp"

// UART1: GPIO20=TX, GPIO21=RX（PinAssign.md）
#define STDIO_UART_TX_PIN 20
#define STDIO_UART_RX_PIN 21
#define STDIO_UART_BAUD   115200

// ピン定義（PinAssign.md）
#define BUTTON1_PIN    23
#define BUTTON2_PIN    24
#define LED_RUN_PIN    27
#define LED1_PIN       25
#define LED2_PIN       26
#define EMERGENCY_INPUT_PIN 15

#define LED_FB_PIN     36
#define LED_EPBCAN_PIN 38
#define LED_REMOTE_PIN 4
#define LED_ALL_PIN    41

#define N_RELAYS 4
static const uint8_t ledRelayPins[N_RELAYS] = { 45, 2, 44, 6 };   // LedFor Relay
static const uint8_t relayOutPins[N_RELAYS] = { 3, 1, 43, 42 };   // Relay Out

// LED_Remote の状態（Button/CANで更新）
static volatile bool led_remote_on = true;
// LED1 は CAN 受信のたびにトグル用
static bool led1_state = false;
// LED2 は 0x001 受信のたびにトグル用
static bool led2_state = false;
// LED_ALL 50ms 点滅用
static bool led_all_blink = false;
static absolute_time_t last_led_all_toggle;

bool is_timeout_prev = false;
bool is_joy_epb = true;
bool is_joy_epb_prev = true;

/**
 * LED_Remote 状態をリレー出力と LedFor Relay に反映
 */
static void apply_remote_state(void) {
    gpio_put(LED_REMOTE_PIN, led_remote_on ? 1 : 0);
    for (int i = 0; i < N_RELAYS; i++) {
        gpio_put(relayOutPins[i], led_remote_on ? 1 : 0);
        gpio_put(ledRelayPins[i], led_remote_on ? 1 : 0);
    }
}

static void relay_init(void) {
    for (int i = 0; i < N_RELAYS; i++) {
        gpio_init(relayOutPins[i]);
        gpio_set_dir(relayOutPins[i], GPIO_OUT);
        gpio_put(relayOutPins[i], 0);
        gpio_init(ledRelayPins[i]);
        gpio_set_dir(ledRelayPins[i], GPIO_OUT);
        gpio_put(ledRelayPins[i], 0);
    }
}

static void gpio_init_all(void) {
    gpio_init(BUTTON1_PIN);
    gpio_set_dir(BUTTON1_PIN, GPIO_IN);
    gpio_pull_up(BUTTON1_PIN);

    gpio_init(BUTTON2_PIN);
    gpio_set_dir(BUTTON2_PIN, GPIO_IN);
    gpio_pull_up(BUTTON2_PIN);

    gpio_init(EMERGENCY_INPUT_PIN);
    gpio_set_dir(EMERGENCY_INPUT_PIN, GPIO_IN);
    gpio_pull_up(EMERGENCY_INPUT_PIN);

    gpio_init(LED_RUN_PIN);
    gpio_set_dir(LED_RUN_PIN, GPIO_OUT);
    gpio_init(LED1_PIN);
    gpio_set_dir(LED1_PIN, GPIO_OUT);
    gpio_init(LED2_PIN);
    gpio_set_dir(LED2_PIN, GPIO_OUT);
    gpio_init(LED_FB_PIN);
    gpio_set_dir(LED_FB_PIN, GPIO_OUT);
    gpio_init(LED_EPBCAN_PIN);
    gpio_set_dir(LED_EPBCAN_PIN, GPIO_OUT);
    gpio_init(LED_REMOTE_PIN);
    gpio_set_dir(LED_REMOTE_PIN, GPIO_OUT);
    gpio_init(LED_ALL_PIN);
    gpio_set_dir(LED_ALL_PIN, GPIO_OUT);

    gpio_put(LED_RUN_PIN, 0);
    gpio_put(LED1_PIN, 0);
    gpio_put(LED2_PIN, 0);
    gpio_put(LED_FB_PIN, 0);
    gpio_put(LED_EPBCAN_PIN, 0);
    gpio_put(LED_REMOTE_PIN, 0);
    gpio_put(LED_ALL_PIN, 0);
}

int main() {
    stdio_init_all();
    initSubCore();

    gpio_init_all();
    relay_init();
    apply_remote_state();
    last_led_all_toggle = get_absolute_time();

    printf("Core2026Emergency (Button1=Remote ON, Button2=Remote OFF, CAN 0x220/0x002)\n\n");

    can_frame msg;
    absolute_time_t last_can_sec = get_absolute_time();
    absolute_time_t last_led_run_toggle = get_absolute_time();
    const uint32_t led_run_period_ms = 200;
    const uint32_t led_all_period_ms = 50;

    while (true) {
        absolute_time_t now = get_absolute_time();

        // Button1 → LED_Remote ON / Button2 → LED_Remote OFF
        bool btn1 = gpio_get(BUTTON1_PIN);
        bool btn2 = gpio_get(BUTTON2_PIN);
        if (btn1) led_remote_on = true;
        if (btn2) led_remote_on = false;
        if (!is_joy_epb && is_joy_epb_prev) led_remote_on = false;
        if (is_joy_epb && !is_joy_epb_prev) led_remote_on = true;
        is_joy_epb_prev = is_joy_epb;
        apply_remote_state();

        // EmergencyInput → LED_FB
        bool emergency = gpio_get(EMERGENCY_INPUT_PIN);
        gpio_put(LED_FB_PIN, emergency ? 1 : 0);

        // LED_ALL = LED_FB AND LED_Remote、50ms 周期で点滅
        if (absolute_time_diff_us(last_led_all_toggle, now) >= (int64_t)led_all_period_ms * 1000) {
            last_led_all_toggle = now;
            led_all_blink = !led_all_blink;
        }
        bool led_all_val = (emergency && led_remote_on) ? (led_all_blink ? 1 : 0) : 0;
        gpio_put(LED_ALL_PIN, led_all_val);

        // LED_RUN 200ms 周期で明滅
        if (absolute_time_diff_us(last_led_run_toggle, now) >= (int64_t)led_run_period_ms * 1000) {
            last_led_run_toggle = now;
            gpio_put(LED_RUN_PIN, gpio_get(LED_RUN_PIN) ? 0 : 1);
        }

        // CAN 受信: 受信するたびに LED1 トグル。0x001 DLC1 → data[0] で LED_Remote、LED2 トグル
        while (canBufferRx.getMsg(&msg)) {
            led1_state = !led1_state;
            gpio_put(LED1_PIN, led1_state ? 1 : 0);
            printf("msg.can_id, msg.can_dlc: %d, %d\n", msg.can_id, msg.can_dlc);
            if (msg.can_id == 0x5 && msg.can_dlc >= 3) {
                is_joy_epb = 0x01 &msg.data[0] & msg.data[1] & msg.data[2];
                led2_state = !led2_state;
                gpio_put(LED2_PIN, led2_state ? 1 : 0);
                printf("is_joy_epb: %d, msg.data[0]: %d, msg.data[1]: %d, msg.data[2]: %d\n", is_joy_epb, msg.data[0], msg.data[1], msg.data[2]);
            }
        }

        // 1秒ごと: 0x220 [0x01]、0x002 [LED_ALL, LED_FB, RelayOut]
        if (absolute_time_diff_us(last_can_sec, now) >= 1000000) {
            last_can_sec = now;
            msg.can_id = 0x220;
            msg.can_dlc = 1;
            msg.data[0] = 0x00;
            canBufferTx.putMsg(&msg);

            msg.can_id = 0x002;
            msg.can_dlc = 3;
            msg.data[0] = led_all_val ? 1 : 0;
            msg.data[1] = emergency ? 1 : 0;
            msg.data[2] = led_remote_on ? 1 : 0;
            canBufferTx.putMsg(&msg);
        }

        sleep_ms(5);
    }
    return 0;
}
