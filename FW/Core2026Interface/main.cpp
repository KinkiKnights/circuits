#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include <math.h>
#include "pico/stdlib.h"
#include "pico/multicore.h"
#include "hardware/gpio.h"
#include "hardware/irq.h"
#include "hardware/uart.h"
#include "subCore.hpp"
#define DEBUG_PRINTF

// 標準出力: UART1 TX = GPIO20（PinAssign.md）
#define STDIO_UART_TX_PIN 20
#define STDIO_UART_BAUD   115200

// ピン定義（PinAssign.md 準拠）
#define BUTTON1_PIN       23
#define BUTTON2_PIN       24
#define LED_RUN_PIN       27
#define LED1_PIN          25
#define LED2_PIN          26
#define HIT_IO_PIN        14   // PinAssign.md: HIT_IO
#define CTRL_UART_RX_PIN  17   // PinAssign.md: CTRL_UART_RX

#define CTRL_UART_LINE_MAX 256

// CTRL_UART コマンド先頭識別子（この出現でコマンド区切りとしても認識）
#define CTRL_CMD_ID       "4501"
#define CTRL_CMD_ID_LEN   4   // strlen("4501")
#define CTRL_CMD_HEAD    "," CTRL_CMD_ID ","
// 有効な 1 コマンドの文字数（CR/LF は含めない。例: "4501,E5:01,A4,A1,9E,A2,00,00,00" = 30）
#define CTRL_CMD_EXPECTED_LEN  31
// 有効コマンドの先頭から 8 文字目が ':' であること（0-based で index 7）
#define CTRL_CMD_COLON_POS     7
// 9 文字目以降: カンマ区切り 2 桁 16 進数 7 個（0x00～0xFF）
#define CTRL_CMD_DATA_COUNT    8
#define CTRL_CMD_DATA_START    8   // 0-based index（9 文字目）
// ctrl_cmd_data を CAN 送信するときの ID（0x220 は生存通知で使用）
#define CTRL_CMD_CAN_ID        0x020
#define CTRL_CMD_CAN_PERIOD_MS 50

// 制御ループ周期 [ms]
#define CONTROL_LOOP_PERIOD_MS 20

static bool led1_state = false;
static bool led2_state = false;

// CTRL_UART: IRQ で受信 FIFO → リングバッファ、メインループで行組み立て（ポーリング時の取りこぼし対策）
#define CTRL_UART_RING_SIZE 512
static uint8_t ctrl_uart_ring[CTRL_UART_RING_SIZE];
static volatile uint32_t ctrl_ring_w;
static volatile uint32_t ctrl_ring_r;
static volatile uint32_t ctrl_uart_ring_overflows;

static void ctrl_uart_output_line(char *line);

static bool ctrl_uart_ring_push(uint8_t c) {
    uint32_t w = ctrl_ring_w;
    uint32_t r = ctrl_ring_r;
    uint32_t next = (w + 1u) % CTRL_UART_RING_SIZE;
    if (next == r) {
        ctrl_uart_ring_overflows++;
        return false;
    }
    ctrl_uart_ring[w] = c;
    ctrl_ring_w = next;
    return true;
}

static bool ctrl_uart_ring_pop(uint8_t *c) {
    uint32_t w = ctrl_ring_w;
    uint32_t r = ctrl_ring_r;
    if (r == w)
        return false;
    *c = ctrl_uart_ring[r];
    ctrl_ring_r = (r + 1u) % CTRL_UART_RING_SIZE;
    return true;
}

// CTRL_UART 行バッファ（CR / LF / CRLF のいずれかで 1 行ずつ処理）
static char ctrl_uart_line[CTRL_UART_LINE_MAX];
static int ctrl_uart_len = 0;
static bool ctrl_uart_saw_cr = false;  // \r\n で二重出力しない用

static void ctrl_uart_on_rx_byte(uint8_t c) {
    if (c == '\r') {
        ctrl_uart_line[ctrl_uart_len] = '\0';
        led2_state = !led2_state;
        gpio_put(LED2_PIN, led2_state ? 1 : 0);
        ctrl_uart_output_line(ctrl_uart_line);
        ctrl_uart_len = 0;
        ctrl_uart_saw_cr = true;
        return;
    }
    if (c == '\n') {
        if (ctrl_uart_saw_cr) {
            ctrl_uart_saw_cr = false;
            ctrl_uart_len = 0;
            return;
        }
        ctrl_uart_line[ctrl_uart_len] = '\0';
        led2_state = !led2_state;
        gpio_put(LED2_PIN, led2_state ? 1 : 0);
        ctrl_uart_output_line(ctrl_uart_line);
        ctrl_uart_len = 0;
        return;
    }
    ctrl_uart_saw_cr = false;
    if (ctrl_uart_len >= CTRL_UART_LINE_MAX - 1) {
        ctrl_uart_len = 0;
        return;
    }
    ctrl_uart_line[ctrl_uart_len++] = (char)c;
}

static void ctrl_uart_drain_ring_to_line(void) {
    uint8_t c;
    while (ctrl_uart_ring_pop(&c))
        ctrl_uart_on_rx_byte(c);
}

static void ctrl_uart_irq_handler(void) {
    while (uart_is_readable(uart0)) {
        uint8_t c = (uint8_t)uart_getc(uart0);
        (void)ctrl_uart_ring_push(c);
    }
}

// 有効コマンドの 9 文字目以降をパースした 7 バイト（直前に ctrl_uart_output_line で有効と判定したコマンドで更新される）
static uint8_t ctrl_cmd_data[CTRL_CMD_DATA_COUNT];
// ctrl_cmd_data を最後に更新した時刻（未更新時は false）
static absolute_time_t ctrl_cmd_last_update_time;
static bool ctrl_cmd_has_data = false;
can_frame control_frame;
bool joy_epb = true;

// 文字列 s の pos 以降を "xx,xx,...,xx"（2桁16進数 CTRL_CMD_DATA_COUNT 個）としてパースし、out に格納。成功で true。
static bool ctrl_parse_hex7(const char *s, size_t pos, uint8_t out[CTRL_CMD_DATA_COUNT]) {
    const char *p = s + pos;
    for (int i = 0; i < CTRL_CMD_DATA_COUNT; i++) {
        if (p[0] == '\0' || p[1] == '\0')
            return false;
        if (!isxdigit((unsigned char)p[0]) || !isxdigit((unsigned char)p[1]))
            return false;
        char buf[3] = { p[0], p[1], '\0' };
        unsigned long v = strtoul(buf, NULL, 16);
        if (v > 0xFF)
            return false;
        out[i] = (uint8_t)v;
        p += 2;
        if (i < CTRL_CMD_DATA_COUNT - 1) {
            if (*p != ',')
                return false;
            p++;
        }
    }
    return true;
}

// 行末の CR/LF を除去（CTRL_CMD_EXPECTED_LEN 判定に含めないため）
static void ctrl_trim_crlf(char *s) {
    size_t n = strlen(s);
    while (n > 0 && (s[n - 1] == '\r' || s[n - 1] == '\n')) {
        s[n - 1] = '\0';
        n--;
    }
}

// ctrl_cmd_data を CAN（ID=CTRL_CMD_CAN_ID, DLC=7）で送信する。記録時および 50ms 周期で呼ぶ。
static void ctrl_cmd_send_can(void) {
    control_frame.can_id  = CTRL_CMD_CAN_ID;
    control_frame.can_dlc = CTRL_CMD_DATA_COUNT;
    for (int i = 0; i < CTRL_CMD_DATA_COUNT; i++)
        control_frame.data[i] = ctrl_cmd_data[i];

    // 最終更新時刻の判定
    if (ctrl_cmd_has_data) {
        absolute_time_t now = get_absolute_time();
        int64_t diff_ms = absolute_time_diff_us(ctrl_cmd_last_update_time, now) / 1000;
        control_frame.data[0] = (diff_ms >> 8) ? 0x01 : 0x00;
    } else {
        control_frame.data[0] = 0x00;
    }
    canBufferTx.putMsg(&control_frame);
}

// 先頭の "00," を削除し、CTRL_CMD_ID を区切りにコマンドごとに 1 行ずつ出力（line は一時的に書き換える）
// 文字数（CR/LF 除く）・8文字目':'・9文字目以降7バイトhex のバリデーション通過時のみ出力し、ctrl_cmd_data を更新
static void ctrl_uart_output_line(char *line) {
    char *p = line;
    ctrl_trim_crlf(p);
    if (strncmp(p, "00,", 3) == 0)
        p += 3;
    if (*p == '\0')
        return;
    bool is_first = true;
    while (1) {
        char *q = strstr(p, CTRL_CMD_HEAD);
        if (q == NULL) {
            size_t len = strlen(p);
            size_t data_start = is_first ? (size_t)CTRL_CMD_DATA_START : (size_t)(CTRL_CMD_DATA_START - CTRL_CMD_ID_LEN - 1);
            if (is_first) {
                if (len == (size_t)CTRL_CMD_EXPECTED_LEN && (len > (size_t)CTRL_CMD_COLON_POS && p[CTRL_CMD_COLON_POS] == ':') &&
                    ctrl_parse_hex7(p, data_start, ctrl_cmd_data)) {
                    ctrl_cmd_last_update_time = get_absolute_time();
                    ctrl_cmd_has_data = true;
                    ctrl_cmd_send_can();
#ifdef DEBUG_PRINTF
                    printf("%s\r\n", p);
#endif
                }
            } else {
                size_t seg_len = (size_t)(CTRL_CMD_EXPECTED_LEN - CTRL_CMD_ID_LEN - 1);
                if (len == seg_len && (len > (size_t)(CTRL_CMD_COLON_POS - CTRL_CMD_ID_LEN - 1) && p[CTRL_CMD_COLON_POS - CTRL_CMD_ID_LEN - 1] == ':') &&
                    ctrl_parse_hex7(p, data_start, ctrl_cmd_data)) {
                    ctrl_cmd_last_update_time = get_absolute_time();
                    ctrl_cmd_has_data = true;
                    ctrl_cmd_send_can();
#ifdef DEBUG_PRINTF
                    printf("%s,%s\r\n", CTRL_CMD_ID, p);
#endif
                }
            }
            break;
        }
        *q = '\0';
        size_t len = strlen(p);
        size_t data_start = is_first ? (size_t)CTRL_CMD_DATA_START : (size_t)(CTRL_CMD_DATA_START - CTRL_CMD_ID_LEN - 1);
        if (is_first) {
            if (len == (size_t)CTRL_CMD_EXPECTED_LEN && (len > (size_t)CTRL_CMD_COLON_POS && p[CTRL_CMD_COLON_POS] == ':') &&
                ctrl_parse_hex7(p, data_start, ctrl_cmd_data)) {
                ctrl_cmd_last_update_time = get_absolute_time();
                ctrl_cmd_has_data = true;
                ctrl_cmd_send_can();
#ifdef DEBUG_PRINTF
                printf("%s\r\n", p);
#endif
            }
        } else {
            size_t seg_len = (size_t)(CTRL_CMD_EXPECTED_LEN - CTRL_CMD_ID_LEN - 1);
            if (len == seg_len && (len > (size_t)(CTRL_CMD_COLON_POS - CTRL_CMD_ID_LEN - 1) && p[CTRL_CMD_COLON_POS - CTRL_CMD_ID_LEN - 1] == ':') &&
                ctrl_parse_hex7(p, data_start, ctrl_cmd_data)) {
                ctrl_cmd_last_update_time = get_absolute_time();
                ctrl_cmd_has_data = true;
                ctrl_cmd_send_can();
#ifdef DEBUG_PRINTF
                printf("%s,%s\r\n", CTRL_CMD_ID, p);
#endif
            }
        }
        *q = ',';
        p = q + (sizeof(CTRL_CMD_HEAD) - 1);
        is_first = false;
    }
}

// 制御用ループ（20ms 周期で main から呼ばれる）
static void controlLoop(void) {
    /* ==========================
    制御実行箇所   
    ========================== */
    // 制御処理をここに記述
    // Xは右側正、Yは上側正 範囲は-1~1
    float ctrl_rx =  (control_frame.data[5] - 0x80 ) * 1.f / 0x80;
    float ctrl_ry =  (control_frame.data[6] - 0x80 ) * 1.f / 0x80;
    float ctrl_lx =  (control_frame.data[3] - 0x80 ) * 1.f / 0x80;
    float ctrl_ly =  (control_frame.data[4] - 0x80 ) * 1.f / 0x80;
    float ctrl_tr =  (control_frame.data[7] >> 4 )  * 1.f / 0x0f;
    float ctrl_tl =  (control_frame.data[7] & 0x0F ) * 1.f / 0x0f;
    // printf("ctrl_rx: %f, ctrl_ry: %f, ctrl_lx: %f, ctrl_ly: %f, ctrl_tr: %f, ctrl_tl: %f =>  0x%02x\r\n", ctrl_rx, ctrl_ry, ctrl_lx, ctrl_ly, ctrl_tr, ctrl_tl, control_frame.data[7]);

    bool trigger = ((1<<4) & control_frame.data[1]);
    bool trigger_boost = (1<< 5) & control_frame.data[2];

    // ロボット/フィールド座標: (ctrl_rx, ctrl_ry) を原点周りに deg [deg] 反時計回りで回転
    float deg = 225.f;
    float rad = deg * (3.14159265f / 180.f);
    float cr = cosf(rad), sr = sinf(rad);
    float ctrl_x = ctrl_rx * cr - ctrl_ry * sr;
    float ctrl_y = ctrl_rx * sr + ctrl_ry * cr;

    float mtr[8] = {0};
    float xy_speed = ((1<<5) & control_frame.data[1]) ? 0.9f : 0.5f;
    float theta_speed = ((1<<5) & control_frame.data[1]) ? 0.7f : 0.45f;
    // ctrl_x, ctrl_y（旋回後の平移ベクトル）から4モーター用逆運動学を計算
    // 例: 全方向移動オムニ・メカナム
    // mtr[0]~[3]: 各輪に割当
    // 前提: X(右+) Y(上+) 回転成分なし (欲しければctrl_lx/lyやctrl_tr/tlで追記)
    mtr[0] =  (+ctrl_y + ctrl_x) * xy_speed + ctrl_lx * theta_speed; // front right
    mtr[1] =  (+ctrl_y - ctrl_x) * xy_speed + ctrl_lx * theta_speed; // front left
    mtr[2] =  (-ctrl_y + ctrl_x) * xy_speed + ctrl_lx * theta_speed; // rear right
    mtr[3] =  (-ctrl_y - ctrl_x) * xy_speed + ctrl_lx * theta_speed; // rear left
    float lr_shooter =(ctrl_tr - ctrl_tl);
    mtr[4] =  ((1<<5) & control_frame.data[1]) ? lr_shooter * 0.9f :  lr_shooter * 0.3f ; // rear left

    // MtR補正処理
    mtr[0] = mtr[0] * 1.f;
    mtr[1] = mtr[1] * 1.f;
    mtr[2] = mtr[2] * 1.f;
    mtr[3] = mtr[3] * 1.f;
    mtr[4] = mtr[4] * 1.f;

    can_frame mtr_msg;
    mtr_msg.can_id = 0x10;
    mtr_msg.can_dlc = 8;
    mtr_msg.data[0] = (uint8_t)(mtr[0] * 0x7f + 0x80);
    mtr_msg.data[1] = (uint8_t)(mtr[1] * 0x7f + 0x80);
    mtr_msg.data[2] = (uint8_t)(mtr[2] * 0x7f + 0x80);
    mtr_msg.data[3] = (uint8_t)(mtr[3] * 0x7f + 0x80);
    mtr_msg.data[4] = (uint8_t)(mtr[4] * 0x7f + 0x80);
    mtr_msg.data[5] = (uint8_t)(mtr[5] * 0x7f + 0x80);
    mtr_msg.data[6] = (uint8_t)(mtr[6] * 0x7f + 0x80);
    mtr_msg.data[7] = (uint8_t)(mtr[7] * 0x7f + 0x80);
    canBufferTx.putMsg(&mtr_msg);

    can_frame  shooter_msg;
    shooter_msg.can_id = 0x12;
    shooter_msg.can_dlc = 2;
    shooter_msg.data[0] = trigger ? 0x01 : 0x00;
    shooter_msg.data[1] = trigger_boost ? 160 : 80;
    canBufferTx.putMsg(&shooter_msg);
    
    absolute_time_t now = get_absolute_time();
    int64_t diff_ms = absolute_time_diff_us(ctrl_cmd_last_update_time, now) / 1000;
    if(control_frame.data[2] & (0x01 << 6)) {
        joy_epb = true;
    }
    if(control_frame.data[2] & (0x01 << 7)) {
        joy_epb = false;
    }
    
    can_frame epb_msg;
    epb_msg.can_id = 0x5;
    epb_msg.can_dlc = 3;
    epb_msg.data[0] = (diff_ms > 6000) ? 0x00 : 0x01; // 通信断絶
    epb_msg.data[1] = gpio_get(HIT_IO_PIN) ? 0x00 : 0x01; // HIT
    epb_msg.data[2] = joy_epb?0x01:0x00; // コントローラ
    canBufferTx.putMsg(&epb_msg);
}

static void gpio_init_all(void) {
    gpio_init(BUTTON1_PIN);
    gpio_set_dir(BUTTON1_PIN, GPIO_IN);
    gpio_pull_up(BUTTON1_PIN);

    gpio_init(BUTTON2_PIN);
    gpio_set_dir(BUTTON2_PIN, GPIO_IN);
    gpio_pull_up(BUTTON2_PIN);

    gpio_init(HIT_IO_PIN);
    gpio_set_dir(HIT_IO_PIN, GPIO_IN);

    // UART0: CTRL_UART RX = GPIO17（PinAssign.md）
    gpio_set_function(CTRL_UART_RX_PIN, GPIO_FUNC_UART);
    uart_init(uart0, STDIO_UART_BAUD);
    uart_set_format(uart0, 8, 1, UART_PARITY_NONE);
    uart_set_fifo_enabled(uart0, true);
    irq_set_exclusive_handler(UART_IRQ_NUM(uart0), ctrl_uart_irq_handler);
    irq_set_enabled(UART_IRQ_NUM(uart0), true);
    uart_set_irqs_enabled(uart0, true, false);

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

    gpio_init_all();

    printf("Core2026Interface: CAN + CTRL_UART -> UART1_TX(GPIO20)\n\n");

    can_frame msg;
    absolute_time_t last_can_sec = get_absolute_time();
    absolute_time_t last_led_run_toggle = get_absolute_time();
    absolute_time_t last_ctrl_can_50ms = get_absolute_time();
    absolute_time_t last_control_loop = get_absolute_time();

    while (true) {
        absolute_time_t now = get_absolute_time();

        if (absolute_time_diff_us(last_control_loop, now) >= (int64_t)CONTROL_LOOP_PERIOD_MS * 1000) {
            last_control_loop = now;
            controlLoop();
        }

        bool hit_level = gpio_get(HIT_IO_PIN);
        uint32_t led_run_period_ms = hit_level ? 200 : 1000;

        if (absolute_time_diff_us(last_led_run_toggle, now) >= (int64_t)led_run_period_ms * 1000) {
            last_led_run_toggle = now;
            gpio_put(LED_RUN_PIN, gpio_get(LED_RUN_PIN) ? 0 : 1);
        }

        // CAN 受信 -> LED1 トグル & 標準出力(GPIO20)へ
        while (canBufferRx.getMsg(&msg)) {
            led1_state = !led1_state;
            gpio_put(LED1_PIN, led1_state ? 1 : 0);
            // printf("CAN RX: ID=0x%03x DLC=%d DATA=", msg.can_id, msg.can_dlc);
            // for (int i = 0; i < msg.can_dlc; i++)
                // printf("%02x ", msg.data[i]);
            // printf("\r\n");
        }
        static absolute_time_t last_ctrl_can_100ms = get_absolute_time();
        if (absolute_time_diff_us(last_ctrl_can_100ms, now) >= 100000) {
            last_ctrl_can_100ms = now;
            ctrl_cmd_send_can();
        }

        // CTRL_UART: IRQ が FIFO→リングに積む。ここで行組み立て・パース。
        ctrl_uart_drain_ring_to_line();

        if (absolute_time_diff_us(last_can_sec, now) >= 1000000) {
            last_can_sec = now;
            msg.can_id  = 0x220;
            msg.can_dlc = 1;
            msg.data[0] = 0x10;
            canBufferTx.putMsg(&msg);
        }

        if (ctrl_cmd_has_data && absolute_time_diff_us(last_ctrl_can_50ms, now) >= (int64_t)CTRL_CMD_CAN_PERIOD_MS * 1000) {
            last_ctrl_can_50ms = now;
            ctrl_cmd_send_can();
        }

        sleep_ms(5);
    }
    return 0;
}
