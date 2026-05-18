#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <math.h>

#include "pico/stdlib.h"
#include "pico/multicore.h"
#include "hardware/gpio.h"
#include "hardware/i2c.h"
#include "hardware/pio.h"
#include "hardware/dma.h"

#include "pins.hpp"
#include "include/encoder/encoder.hpp"
#include "include/bno055/bno055.hpp"
#include "subCore.hpp"

// =========================================================
// オドメトリ基板 メインファームウェア
//
//  - Core1 : MCP25625 経由の CAN 送受信ループ（subCore.hpp）
//  - Core0 : エンコーダ 2 軸（PIO + DMA スナップショット）と
//            BNO055 (I2C, NDOF) を読み出し、周期的に CAN へ載せる。
//
// CAN 送信 ID/レイアウトはプレースホルダ。仕様確定後に
// CAN_ID_* 定数と pack_*_frame() を差し替えること。
// =========================================================

// ---- CAN プレースホルダ仕様 ----
// 0x100: エンコーダ累積カウント (DLC=8, little-endian int32 x2)
//        bytes[0..3] = ENC1, bytes[4..7] = ENC2
#define CAN_ID_ENCODER          0x100
// 0x101: 姿勢（オイラー角, deg * 16, signed int16 x3）
//        bytes[0..1] = heading, [2..3] = roll, [4..5] = pitch, [6..7] = predef 0
#define CAN_ID_EULER            0x101
// 0x102: 角速度（dps * 16, signed int16 x3）
//        bytes[0..1] = gx, [2..3] = gy, [4..5] = gz, [6..7] = calib(sys,gyr,acc,mag)
#define CAN_ID_GYRO             0x102
// 0x200: 生存通知（1Hz） data[0]=0x10
#define CAN_ID_HEARTBEAT        0x200

// 送信周期 [ms]
#define ENCODER_TX_PERIOD_MS    20
#define IMU_TX_PERIOD_MS        20
#define HEARTBEAT_PERIOD_MS     1000
#define LED_BLINK_PERIOD_MS     500

// PIO / DMA リソース割当て
//   PIO0 を 2 SM 占有、DMA 0..3 を 2 エンコーダ x 2 ch ping-pong に割当て。
static PIO        s_enc_pio = pio0;
static QuadEncoder s_enc1(pio0, 0, ENC1_PIN_AB, 200000, 0, 1);
static QuadEncoder s_enc2(pio0, 1, ENC2_PIN_AB, 200000, 2, 3);

// BNO055 (I2C0, 0x28)
static BNO055 s_imu(BNO055_I2C_INST, BNO055_I2C_ADDR);

// 状態
static bool s_imu_ok = false;
static bool s_led1_state = false;

static inline void pack_i32_le(uint8_t* dst, int32_t v) {
    dst[0] = (uint8_t)(v >>  0);
    dst[1] = (uint8_t)(v >>  8);
    dst[2] = (uint8_t)(v >> 16);
    dst[3] = (uint8_t)(v >> 24);
}

static inline void pack_i16_le(uint8_t* dst, int16_t v) {
    dst[0] = (uint8_t)(v >> 0);
    dst[1] = (uint8_t)(v >> 8);
}

static void encoder_init_all() {
    uint offset = pio_add_program(s_enc_pio, &quadrature_encoder_program);
    s_enc1.init(offset);
    s_enc2.init(offset);
}

static void send_encoder_frame() {
    int32_t c1 = s_enc1.get_count();
    int32_t c2 = s_enc2.get_count();
    can_frame f;
    f.can_id  = CAN_ID_ENCODER;
    f.can_dlc = 8;
    pack_i32_le(&f.data[0], c1);
    pack_i32_le(&f.data[4], c2);
    canBufferTx.putMsg(&f);
}

static void send_imu_frames() {
    if (!s_imu_ok) return;

    float heading, roll, pitch;
    if (s_imu.read_euler_deg(heading, roll, pitch)) {
        can_frame f;
        f.can_id  = CAN_ID_EULER;
        f.can_dlc = 8;
        pack_i16_le(&f.data[0], (int16_t)lrintf(heading * 16.0f));
        pack_i16_le(&f.data[2], (int16_t)lrintf(roll    * 16.0f));
        pack_i16_le(&f.data[4], (int16_t)lrintf(pitch   * 16.0f));
        f.data[6] = 0;
        f.data[7] = 0;
        canBufferTx.putMsg(&f);
    }

    float gx, gy, gz;
    if (s_imu.read_gyro_dps(gx, gy, gz)) {
        uint8_t cs, cg, ca, cm;
        s_imu.read_calib_status(cs, cg, ca, cm);
        can_frame f;
        f.can_id  = CAN_ID_GYRO;
        f.can_dlc = 8;
        pack_i16_le(&f.data[0], (int16_t)lrintf(gx * 16.0f));
        pack_i16_le(&f.data[2], (int16_t)lrintf(gy * 16.0f));
        pack_i16_le(&f.data[4], (int16_t)lrintf(gz * 16.0f));
        f.data[6] = (uint8_t)((cs << 6) | (cg << 4) | (ca << 2) | cm);
        f.data[7] = 0;
        canBufferTx.putMsg(&f);
    }
}

static void send_heartbeat() {
    can_frame f;
    f.can_id  = CAN_ID_HEARTBEAT;
    f.can_dlc = 1;
    f.data[0] = 0x10;
    canBufferTx.putMsg(&f);
}

static void board_gpio_init() {
    gpio_init(LED1_PIN);
    gpio_set_dir(LED1_PIN, GPIO_OUT);
    gpio_init(LED2_PIN);
    gpio_set_dir(LED2_PIN, GPIO_OUT);
    gpio_init(LED3_PIN);
    gpio_set_dir(LED3_PIN, GPIO_OUT);
    gpio_put(LED1_PIN, 0);
    gpio_put(LED2_PIN, 0);
    gpio_put(LED3_PIN, 0);

    gpio_init(SW1_PIN);
    gpio_set_dir(SW1_PIN, GPIO_IN);
    gpio_pull_up(SW1_PIN);
    gpio_init(SW2_PIN);
    gpio_set_dir(SW2_PIN, GPIO_IN);
    gpio_pull_up(SW2_PIN);
}

static void i2c_init_all() {
    i2c_init(BNO055_I2C_INST, BNO055_I2C_BAUDRATE);
    gpio_set_function(BNO055_I2C_SDA_PIN, GPIO_FUNC_I2C);
    gpio_set_function(BNO055_I2C_SCL_PIN, GPIO_FUNC_I2C);
    gpio_pull_up(BNO055_I2C_SDA_PIN);
    gpio_pull_up(BNO055_I2C_SCL_PIN);
}

int main() {
    stdio_init_all();
    initSubCore();

    board_gpio_init();
    i2c_init_all();
    encoder_init_all();

    // BNO055 起動には電源投入後 ~650ms 必要。stdio 初期化分も加味して待つ。
    sleep_ms(800);
    s_imu_ok = s_imu.init(BNO055::OP_NDOF);

    printf("Odometry FW boot: enc1=GPIO%d/%d enc2=GPIO%d/%d imu=%s\n",
           ENC1_PIN_AB, ENC1_PIN_AB + 1,
           ENC2_PIN_AB, ENC2_PIN_AB + 1,
           s_imu_ok ? "OK" : "NG");

    absolute_time_t t_enc       = get_absolute_time();
    absolute_time_t t_imu       = get_absolute_time();
    absolute_time_t t_heartbeat = get_absolute_time();
    absolute_time_t t_led       = get_absolute_time();

    can_frame rx;
    while (true) {
        absolute_time_t now = get_absolute_time();

        if (absolute_time_diff_us(t_enc, now) >= (int64_t)ENCODER_TX_PERIOD_MS * 1000) {
            t_enc = now;
            send_encoder_frame();
        }

        if (absolute_time_diff_us(t_imu, now) >= (int64_t)IMU_TX_PERIOD_MS * 1000) {
            t_imu = now;
            send_imu_frames();
        }

        if (absolute_time_diff_us(t_heartbeat, now) >= (int64_t)HEARTBEAT_PERIOD_MS * 1000) {
            t_heartbeat = now;
            send_heartbeat();
        }

        if (absolute_time_diff_us(t_led, now) >= (int64_t)LED_BLINK_PERIOD_MS * 1000) {
            t_led = now;
            gpio_put(LED3_PIN, gpio_get(LED3_PIN) ? 0 : 1);
        }

        // CAN RX: 受信ごとに LED1 をトグル。受信メッセージは現状未使用。
        while (canBufferRx.getMsg(&rx)) {
            s_led1_state = !s_led1_state;
            gpio_put(LED1_PIN, s_led1_state ? 1 : 0);
        }

        sleep_ms(2);
    }
    return 0;
}
