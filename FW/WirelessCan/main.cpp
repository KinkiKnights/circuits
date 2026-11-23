/**
 * RP2350 — ロボット側 ESP の UART 出力を CAN にブリッジするファームウェア
 *
 * ESP-NOW Gamepad Bridge (https://g2e.s-phere.dev/docs) の device 側 MCU として動作する。
 *   UART 115200 8N1 / ESP 側は UART1（ESP32-C3: TX=GPIO21, RX=GPIO20）
 *   payload 10B + CRC-8 1B を COBS 符号化し 0x00 区切りで送受信する。
 *
 *   payload: [0]=kind [1..2]=ボタン16bit [3]=左X [4]=左Y [5]=右X [6]=右Y(int8)
 *            [7]=LT [8]=RT(u8) [9]=seq
 *   kind 0xA1 = USB(PC)側入力＝ゲームパッド → CAN ID 0x10
 *   kind 0xA2 = UART 側入力（device→PC のテレメトリ折り返し） → CAN ID 0x11
 *   いずれも payload[1..8] の 8 バイトをそのまま CAN データとして送出する。
 *
 * フェイルセーフ（仕様書「フェイルセーフ」節）:
 *   - 有効フレームが FAILSAFE_TIMEOUT_MS 来なければ中立を送出（LED4 点灯）
 *   - seq の停滞・重複は「新しい入力なし」として扱い、タイムアウトへ落とす
 *   - CRC 不一致 / COBS 不正 / 長さ・種別不正のフレームは破棄
 *
 * PinAssign.md 準拠:
 *   Debug UART TX: GPIO20 (stdio printf)
 *   ESP UART:      GPIO0 TX / GPIO1 RX（115200 8N1）
 *   LED_RUN 27, LED1 25, LED2 26, LED3(RX) 3, LED4(Failsafe) 4
 *   Button 23/24, HIT_IO 14
 *
 * 起動時に Button1+Button2 を同時押下しているとオフライン実行モード:
 *   payload[3],[5]（左/右スティック X, int8）をモーター 0,1 へ
 *   CAN 0x010 で送出（最大 Duty 0.2）。通常の 0x10/0x11 ブリッジは行わない。
 */

#include <stdint.h>
#include <stdio.h>
#include <string.h>

#include "pico/stdlib.h"
#include "hardware/gpio.h"
#include "hardware/irq.h"
#include "hardware/uart.h"
#include "include/bridge/cobs_crc8.hpp"
#include "subCore.hpp"

#define DEBUG_PRINTF

/* PinAssign.md */
#define BUTTON1_PIN        23
#define BUTTON2_PIN        24
#define LED_RUN_PIN        27
#define LED1_PIN           25
#define LED2_PIN           26
#define LED_ESP_RX_PIN     3   /* LED3: ESP 受信でトグル */
#define LED_FAILSAFE_PIN   4   /* LED4: フェイルセーフ作動中に点灯 */
#define HIT_IO_PIN         14

/* ESP 用 UART0: GP0=TX(ESP側RXへ), GP1=RX(ESP側TXから) */
#define ESP_UART           uart0
#define ESP_UART_TX_PIN    0
#define ESP_UART_RX_PIN    1
#define ESP_UART_BAUD      115200

/* ---- ESP-NOW Gamepad Bridge プロトコル ---- */
#define ESP_KIND_GAMEPAD   0xA1u  /* USB(PC)側から入った入力 */
#define ESP_KIND_UPLINK    0xA2u  /* UART 側から入った入力 */
#define ESP_PAYLOAD_LEN    10u    /* kind + ボタン2 + スティック4 + トリガ2 + seq */
#define ESP_FRAME_LEN      11u    /* payload + CRC-8 */

/* payload 内オフセット */
#define P_KIND    0u
#define P_BTN_LO  1u
#define P_BTN_HI  2u
#define P_STICK_LX 3u
#define P_STICK_LY 4u
#define P_STICK_RX 5u
#define P_STICK_RY 6u
#define P_LT      7u
#define P_RT      8u
#define P_SEQ     9u

/* CAN へ転送するのは payload[1..8] の 8 バイト */
#define P_CAN_DATA 1u
#define CAN_DATA_LEN 8u

#define CAN_ID_CONTROLLER  0x10u
#define CAN_ID_UPLINK      0x11u
#define CAN_ID_MOTOR_CMD   0x010u
#define CAN_ID_HEARTBEAT   0x220u

/**
 * 有効フレームが途切れたと判断するまでの時間。
 * 仕様書の推奨は「送信周期の 3 倍」。送信周期はツール側の設定次第だが
 * ゲームパッドは 50Hz(20ms) 前後のため、余裕を見て 250ms とする。
 */
#define FAILSAFE_TIMEOUT_MS   250u
/** フェイルセーフ中に中立指令を再送する周期 */
#define FAILSAFE_REPEAT_MS    100u

/** モーター FW (Res2026MotorANY) の apply_cmd: duty = |val-128|*2 → 0.2 で上限 ≈51 */
#define MOTOR_NEUTRAL          128u
#define OFFLINE_MAX_DUTY_NUM   2
#define OFFLINE_MAX_DUTY_DEN   10

static bool g_offline_mode;

/* ---- リンク状態 / フェイルセーフ ---- */
static bool            g_link_ok;            /**< 有効フレームを受信できている */
static bool            g_seq_valid;          /**< g_last_seq が有効 */
static uint8_t         g_last_seq;
static absolute_time_t g_last_valid_frame;
static absolute_time_t g_last_failsafe_tx;

/* ---- 統計（デバッグ出力用） ---- */
static uint32_t g_stat_forwarded;
static uint32_t g_stat_crc_err;
static uint32_t g_stat_len_err;
static uint32_t g_stat_kind_err;
static uint32_t g_stat_seq_dup;
static uint32_t g_stat_seq_gap;

static bool led2_state;

/** 押下時 HIGH（Res2026MotorANY と同じボタン回路） */
static inline bool button_pressed(uint gpio) {
    return gpio_get(gpio);
}

/*==============================================
  ESP UART 受信（IRQ → リングバッファ）
===============================================*/
#define ESP_UART_RING_SIZE 512
static uint8_t esp_uart_ring[ESP_UART_RING_SIZE];
static volatile uint32_t esp_ring_w;
static volatile uint32_t esp_ring_r;
static volatile uint32_t esp_ring_overflows;

static bool esp_uart_ring_push(uint8_t c) {
    uint32_t w = esp_ring_w;
    uint32_t r = esp_ring_r;
    uint32_t next = (w + 1u) % ESP_UART_RING_SIZE;
    if (next == r) {
        esp_ring_overflows++;
        return false;
    }
    esp_uart_ring[w] = c;
    esp_ring_w = next;
    return true;
}

static bool esp_uart_ring_pop(uint8_t *c) {
    uint32_t w = esp_ring_w;
    uint32_t r = esp_ring_r;
    if (r == w)
        return false;
    *c = esp_uart_ring[r];
    esp_ring_r = (r + 1u) % ESP_UART_RING_SIZE;
    return true;
}

static void esp_uart_irq_handler(void) {
    while (uart_is_readable(ESP_UART)) {
        uint8_t b = (uint8_t)uart_getc(ESP_UART);
        (void)esp_uart_ring_push(b);
        gpio_xor_mask(1u << LED_ESP_RX_PIN);
    }
}

/** COBS ストリームリーダ。11B ペイロードの符号化本体は最大 12B なので 32B で十分 */
static bridge::cobs::Reader<32> esp_reader;

/*==============================================
  UART → CAN 転送
===============================================*/
static void can_put(uint32_t id, const uint8_t *data, uint8_t dlc) {
    can_frame msg;
    memset(&msg, 0, sizeof(msg));
    msg.can_id  = id;
    msg.can_dlc = dlc;
    memcpy(msg.data, data, dlc);
    (void)canBufferTx.putMsg(&msg);
}

/** int8 のスティック値(-127..127) → モーター指令値。最大 Duty 0.2 に制限 */
static uint8_t stick_to_motor_cmd(int8_t stick) {
    int scaled = ((int)stick * OFFLINE_MAX_DUTY_NUM) / OFFLINE_MAX_DUTY_DEN;
    int cmd = (int)MOTOR_NEUTRAL + scaled;
    if (cmd < 0)
        cmd = 0;
    if (cmd > 255)
        cmd = 255;
    return (uint8_t)cmd;
}

static void offline_send_motor(uint8_t m0, uint8_t m1) {
    uint8_t data[CAN_DATA_LEN] = {0};
    data[0] = m0;
    data[1] = m1;
    can_put(CAN_ID_MOTOR_CMD, data, CAN_DATA_LEN);
}

static void offline_send_motor_from_payload(const uint8_t *p) {
    uint8_t m0 = stick_to_motor_cmd((int8_t)p[P_STICK_LX]);
    uint8_t m1 = stick_to_motor_cmd((int8_t)p[P_STICK_RX]);
    offline_send_motor(m0, m1);

#ifdef DEBUG_PRINTF
    printf("OFFLINE ESP->CAN id=0x%03x m0=%u m1=%u (stick %d,%d)\r\n",
           (unsigned)CAN_ID_MOTOR_CMD, (unsigned)m0, (unsigned)m1,
           (int)(int8_t)p[P_STICK_LX], (int)(int8_t)p[P_STICK_RX]);
#endif
}

/** CRC 検証済みの 10 バイトペイロードを CAN へ流す */
static void esp_forward_payload(const uint8_t *p) {
    if (g_offline_mode) {
        if (p[P_KIND] == ESP_KIND_GAMEPAD)
            offline_send_motor_from_payload(p);
        return;
    }

    uint32_t can_id = (p[P_KIND] == ESP_KIND_GAMEPAD) ? CAN_ID_CONTROLLER : CAN_ID_UPLINK;
    can_put(can_id, p + P_CAN_DATA, CAN_DATA_LEN);

    led2_state = !led2_state;
    gpio_put(LED2_PIN, led2_state ? 1 : 0);

#ifdef DEBUG_PRINTF
    printf("ESP->CAN id=0x%03x dlc=8", (unsigned)can_id);
    for (uint8_t i = 0; i < CAN_DATA_LEN; i++)
        printf(" %02x", p[P_CAN_DATA + i]);
    printf(" seq=%u\r\n", (unsigned)p[P_SEQ]);
#endif
}

/**
 * COBS 復号済みの 1 フレーム。長さ・CRC・kind を検証し、
 * ゲームパッドフレームは seq で停滞/重複/欠落を判定してから転送する。
 */
static void esp_on_frame(const uint8_t *f, size_t n) {
    if (n != ESP_FRAME_LEN) {
        g_stat_len_err++;
        return;
    }
    if (bridge::crc8(f, ESP_PAYLOAD_LEN) != f[ESP_PAYLOAD_LEN]) {
        g_stat_crc_err++;
        return;
    }

    const uint8_t kind = f[P_KIND];
    if (kind != ESP_KIND_GAMEPAD && kind != ESP_KIND_UPLINK) {
        g_stat_kind_err++;
        return;
    }

    if (kind == ESP_KIND_GAMEPAD) {
        const uint8_t seq = f[P_SEQ];
        if (g_seq_valid) {
            const uint8_t delta = (uint8_t)(seq - g_last_seq);
            if (delta == 0) {
                /* 停滞・重複: 新しい入力ではないので鮮度を更新せず、
                   続けばタイムアウトしてフェイルセーフへ落ちる */
                g_stat_seq_dup++;
                return;
            }
            if (delta > 1)
                g_stat_seq_gap += (uint32_t)(delta - 1u);
        }
        g_last_seq  = seq;
        g_seq_valid = true;

        /* ゲームパッドフレームのみがリンクの鮮度を決める */
        g_last_valid_frame = get_absolute_time();
        if (!g_link_ok) {
            g_link_ok = true;
            gpio_put(LED_FAILSAFE_PIN, 0);
#ifdef DEBUG_PRINTF
            printf("LINK UP (seq=%u)\r\n", (unsigned)seq);
#endif
        }
    }

    g_stat_forwarded++;
    esp_forward_payload(f);
}

/** リングバッファを空にしてリーダへ流す */
static void esp_drain_and_parse(void) {
    uint8_t chunk[64];
    size_t  n;
    do {
        n = 0;
        uint8_t c;
        while (n < sizeof(chunk) && esp_uart_ring_pop(&c))
            chunk[n++] = c;
        if (n)
            esp_reader.feed(chunk, n, esp_on_frame);
    } while (n == sizeof(chunk));
}

/** 中立指令を送る（リンク断・停滞時） */
static void failsafe_send_neutral(void) {
    if (g_offline_mode) {
        offline_send_motor(MOTOR_NEUTRAL, MOTOR_NEUTRAL);
    } else {
        /* ボタン全解放・スティック中立(0)・トリガ 0 */
        const uint8_t neutral[CAN_DATA_LEN] = {0};
        can_put(CAN_ID_CONTROLLER, neutral, CAN_DATA_LEN);
    }
}

/** タイムアウト判定とフェイルセーフ出力 */
static void failsafe_update(absolute_time_t now) {
    bool fresh = g_seq_valid &&
                 absolute_time_diff_us(g_last_valid_frame, now) <
                     (int64_t)FAILSAFE_TIMEOUT_MS * 1000;

    if (fresh)
        return;

    if (g_link_ok) {
        g_link_ok = false;
        gpio_put(LED_FAILSAFE_PIN, 1);
#ifdef DEBUG_PRINTF
        printf("FAILSAFE: no valid frame for %ums (dup=%lu gap=%lu crc=%lu cobs=%lu)\r\n",
               (unsigned)FAILSAFE_TIMEOUT_MS,
               (unsigned long)g_stat_seq_dup, (unsigned long)g_stat_seq_gap,
               (unsigned long)g_stat_crc_err, (unsigned long)esp_reader.cobs_errors);
#endif
        failsafe_send_neutral();
        g_last_failsafe_tx = now;
        return;
    }

    gpio_put(LED_FAILSAFE_PIN, 1);
    if (absolute_time_diff_us(g_last_failsafe_tx, now) >= (int64_t)FAILSAFE_REPEAT_MS * 1000) {
        g_last_failsafe_tx = now;
        failsafe_send_neutral();
    }
}

/** 起動直後に Button1+2 が押されたままならオフラインモード */
static bool detect_offline_boot(void) {
    const uint32_t sample_ms = 200u;
    absolute_time_t t0 = get_absolute_time();
    while (absolute_time_diff_us(t0, get_absolute_time()) < (int64_t)sample_ms * 1000) {
        if (!button_pressed(BUTTON1_PIN) || !button_pressed(BUTTON2_PIN))
            return false;
        sleep_ms(1);
    }
    return button_pressed(BUTTON1_PIN) && button_pressed(BUTTON2_PIN);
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

    gpio_init(LED_RUN_PIN);
    gpio_set_dir(LED_RUN_PIN, GPIO_OUT);
    gpio_init(LED1_PIN);
    gpio_set_dir(LED1_PIN, GPIO_OUT);
    gpio_init(LED2_PIN);
    gpio_set_dir(LED2_PIN, GPIO_OUT);
    gpio_init(LED_ESP_RX_PIN);
    gpio_set_dir(LED_ESP_RX_PIN, GPIO_OUT);
    gpio_init(LED_FAILSAFE_PIN);
    gpio_set_dir(LED_FAILSAFE_PIN, GPIO_OUT);

    gpio_put(LED_RUN_PIN, 0);
    gpio_put(LED1_PIN, 0);
    gpio_put(LED2_PIN, 0);
    gpio_put(LED_ESP_RX_PIN, 0);
    gpio_put(LED_FAILSAFE_PIN, 1);  /* 起動直後はリンク未確立 = フェイルセーフ */

    /* ESP UART */
    gpio_set_function(ESP_UART_TX_PIN, GPIO_FUNC_UART);
    gpio_set_function(ESP_UART_RX_PIN, GPIO_FUNC_UART);
    uart_init(ESP_UART, ESP_UART_BAUD);
    uart_set_format(ESP_UART, 8, 1, UART_PARITY_NONE);
    uart_set_fifo_enabled(ESP_UART, true);
    irq_set_exclusive_handler(UART_IRQ_NUM(ESP_UART), esp_uart_irq_handler);
    irq_set_enabled(UART_IRQ_NUM(ESP_UART), true);
    uart_set_irqs_enabled(ESP_UART, true, false);
}

int main(void) {
    stdio_init_all();
    initSubCore();

    gpio_init_all();

    g_offline_mode = detect_offline_boot();

    led2_state         = false;
    g_link_ok          = false;
    g_seq_valid        = false;
    g_last_valid_frame = get_absolute_time();
    g_last_failsafe_tx = get_absolute_time();

    if (g_offline_mode) {
        printf("WirelessCAN: OFFLINE mode (Btn1+2 at boot) -> CAN 0x%03x motors 0,1 max duty 0.2\r\n",
               (unsigned)CAN_ID_MOTOR_CMD);
    } else {
        printf("WirelessCAN: ESP UART (GP0/1) %u baud, COBS+CRC8 10B payload"
               " -> CAN 0x%02x(0xA1) / 0x%02x(0xA2), heartbeat 0x%03x, failsafe %ums\r\n",
               (unsigned)ESP_UART_BAUD,
               (unsigned)CAN_ID_CONTROLLER,
               (unsigned)CAN_ID_UPLINK,
               (unsigned)CAN_ID_HEARTBEAT,
               (unsigned)FAILSAFE_TIMEOUT_MS);
    }

    absolute_time_t last_can_sec = get_absolute_time();
    absolute_time_t last_led_run_toggle = get_absolute_time();
    can_frame msg;

    while (true) {
        absolute_time_t now = get_absolute_time();

        bool hit_level = gpio_get(HIT_IO_PIN);
        uint32_t led_run_period_ms = hit_level ? 200u : 1000u;
        if (absolute_time_diff_us(last_led_run_toggle, now) >= (int64_t)led_run_period_ms * 1000) {
            last_led_run_toggle = now;
            gpio_put(LED_RUN_PIN, gpio_get(LED_RUN_PIN) ? 0 : 1);
        }

        while (canBufferRx.getMsg(&msg)) {
            static bool led1_state = false;
            led1_state = !led1_state;
            gpio_put(LED1_PIN, led1_state ? 1 : 0);
        }

        esp_drain_and_parse();
        failsafe_update(now);

        if (absolute_time_diff_us(last_can_sec, now) >= 1000000) {
            last_can_sec = now;
            memset(&msg, 0, sizeof(msg));
            msg.can_id  = CAN_ID_HEARTBEAT;
            msg.can_dlc = 1;
            msg.data[0] = 0x10;
            (void)canBufferTx.putMsg(&msg);
#ifdef DEBUG_PRINTF
            printf("HB CAN 0x%03x [10] link=%d fwd=%lu crc=%lu len=%lu kind=%lu"
                   " dup=%lu gap=%lu cobs=%lu ovf=%lu\r\n",
                   (unsigned)CAN_ID_HEARTBEAT, (int)g_link_ok,
                   (unsigned long)g_stat_forwarded, (unsigned long)g_stat_crc_err,
                   (unsigned long)g_stat_len_err, (unsigned long)g_stat_kind_err,
                   (unsigned long)g_stat_seq_dup, (unsigned long)g_stat_seq_gap,
                   (unsigned long)esp_reader.cobs_errors,
                   (unsigned long)esp_ring_overflows);
#endif
        }

        sleep_ms(2);
    }
}
