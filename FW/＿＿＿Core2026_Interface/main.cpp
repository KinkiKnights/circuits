#include <stdio.h>
#include <string.h>
#include "pico/stdlib.h"
#include "pico/stdio_uart.h"
#include "hardware/uart.h"
#include "hardware/gpio.h"

#define UART1_TX_PIN    20
#define UART1_RX_PIN    41
#define LED_PIN         25   // 点滅用
#define GPIO23_IN       23   // 入力 → GPIO26に反映
#define GPIO26_OUT      26   // GPIO23の状態を出力
#define GPIO_HIT_PIN    43
#define CONTROLLER_RX   45
#define UART_BAUD       115200
#define LINE_MAX        256

static char line_buf[LINE_MAX];
static uint16_t line_len;
static char uart1_line_buf[LINE_MAX];
static uint16_t uart1_line_len;

static void uart_setup(void) {
    stdio_init_all();
    uart_init(uart0, UART_BAUD);
    gpio_set_function(CONTROLLER_RX, GPIO_FUNC_UART);
    uart_init(uart1, UART_BAUD);
    gpio_set_function(UART1_TX_PIN, GPIO_FUNC_UART);
    gpio_set_function(UART1_RX_PIN, GPIO_FUNC_UART);
    stdio_uart_init_full(uart1, UART_BAUD, UART1_TX_PIN, UART1_RX_PIN);
}

static void gpio_setup(void) {
    gpio_init(LED_PIN);
    gpio_set_dir(LED_PIN, GPIO_OUT);
    gpio_put(LED_PIN, 0);
    gpio_init(GPIO23_IN);
    gpio_set_dir(GPIO23_IN, GPIO_IN);
    gpio_pull_up(GPIO23_IN);
    gpio_init(GPIO26_OUT);
    gpio_set_dir(GPIO26_OUT, GPIO_OUT);
    gpio_put(GPIO26_OUT, 0);
    gpio_init(GPIO_HIT_PIN);
    gpio_set_dir(GPIO_HIT_PIN, GPIO_IN);
    gpio_pull_up(GPIO_HIT_PIN);
}

static bool read_controller_line(char *out, size_t out_size) {
    while (uart_is_readable(uart0)) {
        char c = (char)uart_getc(uart0);
        if (c == '\n' || c == '\r') {
            line_buf[line_len] = '\0';
            line_len = 0;
            strncpy(out, line_buf, out_size - 1);
            out[out_size - 1] = '\0';
            return true;
        }
        if (line_len < LINE_MAX - 1)
            line_buf[line_len++] = c;
    }
    return false;
}

static bool read_uart1_line(char *out, size_t out_size) {
    while (uart_is_readable(uart1)) {
        char c = (char)uart_getc(uart1);
        if (c == '\n' || c == '\r') {
            uart1_line_buf[uart1_line_len] = '\0';
            uart1_line_len = 0;
            strncpy(out, uart1_line_buf, out_size - 1);
            out[out_size - 1] = '\0';
            return true;
        }
        if (uart1_line_len < LINE_MAX - 1)
            uart1_line_buf[uart1_line_len++] = c;
    }
    return false;
}

int main() {
    uart_setup();
    gpio_setup();
    line_len = 0;
    line_buf[0] = '\0';
    uart1_line_len = 0;
    uart1_line_buf[0] = '\0';

    char last_line[LINE_MAX] = {0};
    char last_uart1_line[LINE_MAX] = {0};

    while (true) {
        gpio_put(GPIO26_OUT, gpio_get(GPIO_HIT_PIN));  // GPIO43の状態をGPIO26に出力
        gpio_put(LED_PIN, !gpio_get(LED_PIN));      // GPIO25 点滅
        read_controller_line(last_line, sizeof(last_line));
        read_uart1_line(last_uart1_line, sizeof(last_uart1_line));
        bool gpio43 = gpio_get(GPIO_HIT_PIN);
        printf("%d,%s,%s\n", gpio43 ? 1 : 0, last_line, last_uart1_line);
        sleep_ms(50);
    }
    return 0;
}
