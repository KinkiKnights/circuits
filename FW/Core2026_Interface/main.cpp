#include <stdio.h>
#include <string.h>
#include "pico/stdlib.h"
#include "pico/stdio_uart.h"
#include "hardware/uart.h"
#include "hardware/gpio.h"
#include "subCore.hpp"

// PinAssign.md に基づくピン定義
#define UART1_TX_PIN      20   // UART1 TX 出力
#define UART1_RX_PIN      21   // stdio用（未使用可）
#define BUTTON1_PIN       23
#define BUTTON2_PIN       24
#define LED_RUN_PIN       27
#define LED1_PIN          25
#define LED2_PIN          26
#define GPIO_HIT_PIN      43   // HIT検知入力
#define CONTROLLER_UART_RX_PIN  45   // Controller受信 (UART0 RX)
#define HP_UART_RX_PIN    41   // HP受信 (UART1 RX)

#define UART_BAUD         115200
#define CONTROLLER_UART   uart0
#define OUTPUT_UART       uart1  // 出力先は UART1 TX

#define RX_BUF_SIZE       256

static uint8_t controller_rx_buf[RX_BUF_SIZE];
static uint16_t controller_rx_tail = 0;

/**
 * GPIO初期化（ボタン・LED・GPIO_HIT）
 */
static void gpio_init_all(void) {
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

    gpio_init(GPIO_HIT_PIN);
    gpio_set_dir(GPIO_HIT_PIN, GPIO_IN);
    //gpio_pull_down(GPIO_HIT_PIN);  // 必要に応じてプル変更

    gpio_put(LED_RUN_PIN, 0);
    gpio_put(LED1_PIN, 0);
    gpio_put(LED2_PIN, 0);
}

/**
 * UART初期化
 * - UART0: Controller受信 (RX=GPIO45)
 * - UART1: 出力 (TX=GPIO20), stdio も UART1
 */
static void uart_init_all(void) {
    stdio_init_all();

    uart_init(CONTROLLER_UART, UART_BAUD);
    gpio_set_function(CONTROLLER_UART_RX_PIN, GPIO_FUNC_UART);
    // UART0 TX は本基板では未使用（Controller は RX のみ）

    uart_init(OUTPUT_UART, UART_BAUD);
    gpio_set_function(UART1_TX_PIN, GPIO_FUNC_UART);
    gpio_set_function(UART1_RX_PIN, GPIO_FUNC_UART);

    stdio_uart_init_full(OUTPUT_UART, 115200, UART1_TX_PIN, UART1_RX_PIN);
}

/**
 * Controller UART0 から1行（改行まで）読み取り、buf に格納。
 * 改行は '\0' に置換。取得したら true、まだなら false。
 */
static bool controller_read_line(char *buf, size_t buf_size) {
    while (uart_is_readable(CONTROLLER_UART)) {
        char c = (char)uart_getc(CONTROLLER_UART);
        if (c == '\n' || c == '\r') {
            controller_rx_buf[controller_rx_tail] = '\0';
            controller_rx_tail = 0;
            if (buf_size > 0) {
                strncpy(buf, (char *)controller_rx_buf, buf_size - 1);
                buf[buf_size - 1] = '\0';
            }
            return true;
        }
        if (controller_rx_tail < RX_BUF_SIZE - 1) {
            controller_rx_buf[controller_rx_tail++] = c;
        }
    }
    return false;
}

/**
 * GPIO_HIT の状態と Controller の文字列を UART1 TX から出力する。
 * フォーマット: "HIT=%d,%s\n"
 */
static void output_hit_and_controller(bool hit, const char *controller_str) {
    printf("HIT=%d,%s\n", hit ? 1 : 0, controller_str ? controller_str : "");
}

int main() {
    initSubCore();
    uart_init_all();
    gpio_init_all();

    printf("Core2026 Interface Ready.\n");
    printf("GPIO_HIT + Controller -> UART1 TX\n\n");

    // 起動確認：LED点滅
    for (int i = 0; i < 3; i++) {
        gpio_put(LED_RUN_PIN, 1);
        sleep_ms(200);
        gpio_put(LED_RUN_PIN, 0);
        sleep_ms(200);
    }
    gpio_put(LED_RUN_PIN, 1);

    char controller_line[RX_BUF_SIZE] = {0};
    uint32_t last_output_ms = 0;
    const uint32_t output_interval_ms = 50;  // 20Hz 程度で出力
    
    can_frame msg;
    uint8_t count_test = 0;

    while (true) {
        bool hit = gpio_get(GPIO_HIT_PIN);
        bool btn1 = !gpio_get(BUTTON1_PIN);  // プルアップなので押下=LOW
        bool btn2 = !gpio_get(BUTTON2_PIN);

        gpio_put(LED1_PIN, btn1 ? 1 : 0);
        gpio_put(LED2_PIN, btn2 ? 1 : 0);

        controller_read_line(controller_line, sizeof(controller_line));

        uint32_t now = to_ms_since_boot(get_absolute_time());
        if (now - last_output_ms >= output_interval_ms) {
            last_output_ms = now;
            output_hit_and_controller(hit, controller_line);
        }

        sleep_ms(5);

        // 接続確認用データ送信
        count_test = (count_test + 1) % 250;
        msg.can_id = 0x101;
        msg.can_dlc = 2;
        msg.data[0] = 100;
        msg.data[1] = count_test;
        canBufferTx.putMsg(&msg);
        sleep_ms(10);
    }
    return 0;
}
