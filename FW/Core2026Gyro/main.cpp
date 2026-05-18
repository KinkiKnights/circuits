/**
 * BNO055 9軸センサーフュージョン → CAN 送信（500 Hz）
 *
 * 配線: SDA=GPIO46, SCL=GPIO47, RST=GPIO45（RST は出力High、モジュールのRSTへ）
 * 【重要】RP2350B の IO_BANK0 では GPIO46=I2C1_SDA、GPIO47=I2C1_SCL（FUNCSEL=I2C）。
 *   i2c0 を使うとペリフェラルとパッドが一致せず通信できない。必ず i2c1 を使用すること。
 * LED1=GPIO26 動作点滅 / LED2=GPIO25 BNO055 からジャイロを正常読み取り中のみ点滅
 * UART: オイラー角（度）を 2 Hz で printf
 * 起動後: メイン無限ループの前に LED1 で Lチカ（while(true)）。既定は数秒で抜ける
 * CAN: Core2026 既存の subCore（MCP25625 / Core1）経由で送信
 *
 * ---------------------------------------------------------------------------
 * プルアップ等・電気的条件（ファームで実施していること / 基板で要確認のこと）
 * ---------------------------------------------------------------------------
 * I2C（GPIO46=SDA, GPIO47=SCL → ハード上は I2C1）
 *   - 実施済み: `i2c_init(i2c1, ...)`、`gpio_set_function(..., GPIO_FUNC_I2C)`、
 *     `gpio_pull_up(SDA/SCL)` で **内蔵プルアップ（弱め）** を有効（main 内）。
 *   - 内蔵プルだけでは配線容量・ノイズ・速度によっては不十分なことがある。
 *   - 推奨: 基板側で SDA/SCL に **外部プルアップ（例 4.7kΩ〜10kΩ → 3.3V）**。
 *     多くの BNO055 ブレークアウトは既に 4.7k 付き → MCU 内蔵プルと並列になりがちだが、
 *     通常は問題にならない（実効抵抗がやや下がるだけ）。
 *   - I2C は **3.3V 論理**。BNO055 の VDD も **3.3V**、**MCU とセンサで GND 共通**を必須とする。
 *
 * RST（GPIO45 → モジュール nRST）
 *   - 実施済み: **プルアップではなくプッシュプル出力**。起動時およびアイドルで **High（リセット解除）**、
 *     ドライバ内でソフトリセット時のみ Low パルス。
 *   - モジュールの RST がオープンドレイン＋外部プル構成でも、MCU が High/Low を駆動できる配線なら可。
 *
 * CAN（MCP25625 / 別コア）
 *   - 本ファイルではピン初期化しない。**終端抵抗・CAN トランシーバー・バス配線**は基板設計側の措置。
 *
 * LED（GPIO26/25）
 *   - 実施済み: プッシュプル出力。LED＋限流抵抗は基板側前提。
 *
 * UART（stdio / CMakeLists の PICO_DEFAULT_UART_*）
 *   - 本ファイルでは明示初期化しない。RX のフローティング防止は **基板上のプルアップ** 推奨。
 *
 * CAN ID 0x2B0 DLC 8（リトルエンディアン）:
 *   data[0..1] heading (int16, 1 LSB = 1/16°)
 *   data[2..3] roll
 *   data[4..5] pitch
 *   data[6]     CALIB_STAT
 *   data[7]     status（bit7=1 でオイラー読み取り失敗。校正のみ失敗時は bit7=0）
 */

#include <stdio.h>
#include "pico/stdlib.h"
#include "hardware/i2c.h"
#include "hardware/gpio.h"
#include "subCore.hpp"
#include "include/bno055/bno055.hpp"

#define BNO055_I2C       i2c1
/** 配線が長い・ノイズがある場合は 100000u 推奨 */
#define BNO055_I2C_HZ    100000u
#define BNO055_SDA_PIN   46u
#define BNO055_SCL_PIN   47u
#define BNO055_RST_PIN   45u

/** センサーデータフレーム周期 [µs] → 500 Hz */
#define CAN_TX_PERIOD_US 2000u

/** 融合オイラー + 校正状態（8バイト） */
#define CAN_ID_BNO055_EULER 0x2B0u

/** 動作表示・ジャイロ取得表示 LED（基板指定） */
#define LED1_RUN_PIN   26u
#define LED2_GYRO_PIN  25u
#define LED1_BLINK_MS  250u
#define LED2_BLINK_MS  200u

/** UART へオイラー角を表示する周期（2 Hz） */
#define PRINT_ANGLE_MS 500u

/** メインループ前 Lチカ: 半周期 [ms] / この時間[µs]経過で break（真の無限にする場合は break ブロックを削除） */
#define LCHIKA_PRE_MAIN_HALF_MS   200u
#define LCHIKA_PRE_MAIN_MAX_US    3'000'000ll

int main() {
    stdio_init_all();

    gpio_init(LED1_RUN_PIN);
    gpio_set_dir(LED1_RUN_PIN, GPIO_OUT);
    gpio_init(LED2_GYRO_PIN);
    gpio_set_dir(LED2_GYRO_PIN, GPIO_OUT);
    gpio_put(LED1_RUN_PIN, 0);
    gpio_put(LED2_GYRO_PIN, 0);

    /* BNO055 nRST: Low=リセット状態。I2C 開始前に High を出してチップを動作させる */
    gpio_init(BNO055_RST_PIN);
    gpio_set_dir(BNO055_RST_PIN, GPIO_OUT);
    gpio_put(BNO055_RST_PIN, 1);
    sleep_ms(20);

    i2c_init(BNO055_I2C, BNO055_I2C_HZ);
    gpio_set_function(BNO055_SDA_PIN, GPIO_FUNC_I2C);
    gpio_set_function(BNO055_SCL_PIN, GPIO_FUNC_I2C);
    gpio_pull_up(BNO055_SDA_PIN);
    gpio_pull_up(BNO055_SCL_PIN);


    /* 起動時 Lチカ（無限ループ形式）。break 無し＋後段の while を止めると配線試験用の永久点滅のみになる */
    {
        absolute_time_t t_lchika = get_absolute_time();
        bool led_on = false;
        for (int i = 0; i < 10; i++) {
            led_on = !led_on;
            gpio_put(LED1_RUN_PIN, led_on ? 1 : 0);
            sleep_ms(LCHIKA_PRE_MAIN_HALF_MS);
            if (absolute_time_diff_us(t_lchika, get_absolute_time()) >= LCHIKA_PRE_MAIN_MAX_US) {
                break;
            }
        }
        gpio_put(LED1_RUN_PIN, 0);
    }


    Bno055 imu(BNO055_I2C, BNO055_SDA_PIN, BNO055_SCL_PIN, BNO055_RST_PIN);
    if (!imu.init()) {
        printf("BNO055 init failed (I2C addr 0x28/0x29, chip ID 0xA0)\n");
        // CAN は起動のみ続行（受信側で欠落検知可能にするため）
    } else {
        printf("BNO055 OK, chip_id=0x%02X, CAN euler @0x%03X %u Hz\n",
               imu.chipId(), CAN_ID_BNO055_EULER, 1000000u / CAN_TX_PERIOD_US);
    }

    initSubCore();
    absolute_time_t tw = get_absolute_time();
    while (!is_subcore_running &&
           absolute_time_diff_us(tw, get_absolute_time()) < 2'000'000) {
        tight_loop_contents();
    }
    if (!is_subcore_running) {
        printf("WARN: CAN subcore did not start; TX may fail\n");
    }


    absolute_time_t t_next = delayed_by_us(get_absolute_time(), CAN_TX_PERIOD_US);
    absolute_time_t t_led1 = get_absolute_time();
    absolute_time_t t_led2 = get_absolute_time();
    absolute_time_t t_print_angle = get_absolute_time();
    bool led1_run = false;
    bool led2_gyro = false;
    uint8_t seq = 0;

    while (true) {
        busy_wait_until(t_next);
        t_next = delayed_by_us(t_next, CAN_TX_PERIOD_US);

        absolute_time_t now = get_absolute_time();

        if (absolute_time_diff_us(t_led1, now) >= (int64_t)LED1_BLINK_MS * 1000) {
            t_led1 = now;
            led1_run = !led1_run;
            gpio_put(LED1_RUN_PIN, led1_run ? 1 : 0);
        }

        int16_t h = 0, r = 0, p = 0;
        uint8_t calib = 0;
        bool ok_c = false;
        bool ok_e = imu.readEulerDegRawAndCalib(&h, &r, &p, &calib, &ok_c);
        bool ok = ok_e;

        if (ok) {
            if (absolute_time_diff_us(t_led2, now) >= (int64_t)LED2_BLINK_MS * 1000) {
                t_led2 = now;
                led2_gyro = !led2_gyro;
                gpio_put(LED2_GYRO_PIN, led2_gyro ? 1 : 0);
            }
        } else {
            gpio_put(LED2_GYRO_PIN, 0);
            led2_gyro = false;
            t_led2 = now;
        }

        if (absolute_time_diff_us(t_print_angle, now) >= (int64_t)PRINT_ANGLE_MS * 1000) {
            t_print_angle = now;
            if (ok_e) {
                if (ok_c) {
                    printf("euler deg: H=%.2f R=%.2f P=%.2f  cal=0x%02X\n",
                           h / 16.0f, r / 16.0f, p / 16.0f, calib);
                } else {
                    printf("euler deg: H=%.2f R=%.2f P=%.2f  cal=(read err)\n",
                           h / 16.0f, r / 16.0f, p / 16.0f);
                }
            } else {
                printf("euler deg: (euler read error)\n");
            }
        }

        can_frame msg = {};
        msg.can_id = CAN_ID_BNO055_EULER;
        msg.can_dlc = 8;
        msg.data[0] = (uint8_t)(h & 0xFF);
        msg.data[1] = (uint8_t)((uint16_t)h >> 8);
        msg.data[2] = (uint8_t)(r & 0xFF);
        msg.data[3] = (uint8_t)((uint16_t)r >> 8);
        msg.data[4] = (uint8_t)(p & 0xFF);
        msg.data[5] = (uint8_t)((uint16_t)p >> 8);
        msg.data[6] = ok_c ? calib : 0;
        msg.data[7] = (uint8_t)((ok_e ? 0 : 0x80) | (seq & 0x7F));
        seq++;

        if (!canBufferTx.putMsg(&msg)) {
            // TX リング満杯ときはドロップ（次周期で再試行）
        }
    }
}
