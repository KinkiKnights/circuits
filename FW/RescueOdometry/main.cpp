#include <stdint.h>
#include <stdio.h>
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

// PinAssign.md
#define BOARD_TYPE              0x09
#define BOARD_NUMBER            0x00
#define CAN_ID_DATA_TX          0x20
#define CAN_ID_CALC_DATA_TX    0x21
#define CAN_ID_HEARTBEAT        0x200

#define SENSOR_TX_PERIOD_MS     10
#define ENCODER_DEBUG_PERIOD_MS 200
#define HEARTBEAT_PERIOD_MS     2000
#define LED_RUN_BLINK_PERIOD_MS 200
#define ENC_LED_BLINK_PERIOD_MS 200

#define IMU_FAIL_REINIT_COUNT   10
#define IMU_REINIT_COOLDOWN_MS  3000
#define IMU_BOOT_RETRY_MS       5000
#define GYRO_RUN_TOGGLE_DEG     5.0f

static PIO s_enc_pio = pio0;
static QuadEncoder s_enc1(pio0, 0, ENC1_PIN_AB, 200000, 0, 1);
static QuadEncoder s_enc2(pio0, 1, ENC2_PIN_AB, 200000, 2, 3);
static Bno055 s_imu(BNO055_I2C_INST, BNO055_I2C_SDA_PIN, BNO055_I2C_SCL_PIN, BNO055_RST_PIN);

static int32_t s_enc_prev[2] = {0, 0};
static bool s_led1_on = false;
static bool s_led2_on = false;
static bool s_imu_ok = false;
static bool s_gyro_rx_led_on = false;
static bool s_gyro_run_led_on = false;
static uint8_t s_imu_fail_streak = 0;
static absolute_time_t s_imu_last_reinit = {0};

/********************************************************
 * ここから各種初期化用関数
 * *******************************************************/

/**
 * @brief GPIO出力の初期化
 * @param pin 初期化するピン番号
 */
static void gpio_out_init(uint pin) {
    gpio_init(pin);
    gpio_set_dir(pin, GPIO_OUT);
    gpio_put(pin, 0);
}

/**
 * @brief 基板用GPIOの初期化
 */
static void board_gpio_init() {
    gpio_out_init(LED_RUN_PIN);
    gpio_out_init(LED1_PIN);
    gpio_out_init(LED2_PIN);
    gpio_out_init(ENC1_FWD_LED_PIN);
    gpio_out_init(ENC1_BWD_LED_PIN);
    gpio_out_init(ENC2_FWD_LED_PIN);
    gpio_out_init(ENC2_BWD_LED_PIN);
    gpio_out_init(BNO055_RX_LED_PIN);
    gpio_out_init(BNO055_RUN_LED_PIN);

    gpio_init(BUTTON1_PIN);
    gpio_set_dir(BUTTON1_PIN, GPIO_IN);
    gpio_pull_up(BUTTON1_PIN);
    gpio_init(BUTTON2_PIN);
    gpio_set_dir(BUTTON2_PIN, GPIO_IN);
    gpio_pull_up(BUTTON2_PIN);
}

/**
 * @brief エンコーダーの初期化
 */
static void encoder_init_all() {
    uint offset = pio_add_program(s_enc_pio, &quadrature_encoder_program);
    s_enc1.init(offset);
    s_enc2.init(offset);
}

/**
 * @brief ジャイロ用I2Cバスの初期化・ジャイロリセットピンの初期化
 */
static void bno055_i2c_bus_init() {
    i2c_init(BNO055_I2C_INST, BNO055_I2C_HZ);
    gpio_set_function(BNO055_I2C_SDA_PIN, GPIO_FUNC_I2C);
    gpio_set_function(BNO055_I2C_SCL_PIN, GPIO_FUNC_I2C);
    gpio_pull_up(BNO055_I2C_SDA_PIN);
    gpio_pull_up(BNO055_I2C_SCL_PIN);

    gpio_init(BNO055_RST_PIN);
    gpio_set_dir(BNO055_RST_PIN, GPIO_OUT);
    gpio_put(BNO055_RST_PIN, 1);
}

/**
 * @brief ジャイロ通信失敗時のリトライ
 */
static bool bno055_try_init() {
    s_imu_ok = s_imu.init(BNO055_I2C_ADDR);
    s_imu_fail_streak = 0;
    s_imu_last_reinit = get_absolute_time();
    return s_imu_ok;
}


/********************************************************
 * ここまで各種初期化用関数
 * *******************************************************/

// CAN通信関連
static void send_heartbeat() {
    can_frame f;
    f.can_id  = CAN_ID_HEARTBEAT;
    f.can_dlc = 2;
    f.data[0] = BOARD_TYPE;
    f.data[1] = BOARD_NUMBER;
    canBufferTx.putMsg(&f);
}

// CAN通信関連
static void process_can_rx() {
    can_frame rx;
    while (canBufferRx.getMsg(&rx)) {
        s_led1_on = !s_led1_on;
        gpio_put(LED1_PIN, s_led1_on ? 1 : 0);

        if (rx.can_id == CAN_ID_DATA_TX) {
            s_led2_on = !s_led2_on;
            gpio_put(LED2_PIN, s_led2_on ? 1 : 0);
        }
    }
}

static void update_encoder_led(uint fwd_pin, uint bwd_pin, int32_t delta, bool blink_on) {
    if (delta > 0) {
        gpio_put(fwd_pin, blink_on ? 1 : 0);
        gpio_put(bwd_pin, 0);
    } else if (delta < 0) {
        gpio_put(fwd_pin, 0);
        gpio_put(bwd_pin, blink_on ? 1 : 0);
    } else {
        gpio_put(fwd_pin, 0);
        gpio_put(bwd_pin, 0);
    }
}

/********************************************************
 * ここからセンサ取得用関数
 * *******************************************************/
/**
 * @brief エンコーダーの値を取得する
 * @param index エンコーダーのインデックス (0 or 1)
 * @return エンコーダーの値
 * @note エンコーダーの値は32ビットの整数型で返される
 * @note エンコーダーの値はオーバーフロー・アンダーフローした場合は0にリセットされる
 */
int32_t getEncoder(uint8_t index) {
    if (index == 0) {
        return s_enc1.get_count();
    }
    if (index == 1) {
        return s_enc2.get_count();
    }
    return 0;
}

/** I2C タイムアウト付き読み取り。連続失敗時はクールダウン後に再 init */
static bool read_yaw_deg(float* yaw_deg) {
    if (!s_imu_ok) {
        return false;
    }

    int16_t heading = 0;
    int16_t roll = 0;
    int16_t pitch = 0;
    if (!s_imu.readEulerDegRaw(&heading, &roll, &pitch)) {
        if (++s_imu_fail_streak >= IMU_FAIL_REINIT_COUNT) {
            absolute_time_t now = get_absolute_time();
            if (absolute_time_diff_us(s_imu_last_reinit, now) >=
                (int64_t)IMU_REINIT_COOLDOWN_MS * 1000) {
                printf("BNO055: read fail, reinit...\n");
                s_imu_ok = s_imu.init(BNO055_I2C_ADDR);
                s_imu_fail_streak = 0;
                s_imu_last_reinit = now;
            }
        }
        return false;
    }

    s_imu_fail_streak = 0;
    *yaw_deg = heading / 16.0f;
    return true;
}

static float yaw_delta_deg(float current, float reference) {
    float d = current - reference;
    while (d > 180.0f) d -= 360.0f;
    while (d < -180.0f) d += 360.0f;
    return d;
}

static inline void pack_i16_le(uint8_t* dst, int16_t v) {
    dst[0] = (uint8_t)(v >> 0);
    dst[1] = (uint8_t)(v >> 8);
}

static inline int16_t clamp_i32_to_i16(int32_t v) {
    if (v > 32767) return (int16_t)32767;
    if (v < -32768) return (int16_t)-32768;
    return (int16_t)v;
}
/********************************************************
 * ここまでセンサ取得用関数
 * *******************************************************/

int main() {
    // 各種初期化
    stdio_init_all();
    initSubCore();
    board_gpio_init();
    encoder_init_all();
    bno055_i2c_bus_init();
    if (!bno055_try_init()) {
        printf("BNO055 init failed (retry every %d ms)\n", IMU_BOOT_RETRY_MS);
    } else {
        printf("BNO055 OK chip_id=0x%02X I2C1 SDA=%d SCL=%d RST=%d\n",
               s_imu.chipId(), BNO055_I2C_SDA_PIN, BNO055_I2C_SCL_PIN, BNO055_RST_PIN);
    }
    printf("RescueOdometry boot: enc1=GPIO%d/%d enc2=GPIO%d/%d CAN TX=0x%02X\n",
           ENC1_PIN_AB, ENC1_PIN_AB + 1,
           ENC2_PIN_AB, ENC2_PIN_AB + 1,
           CAN_ID_DATA_TX);

    // 各種処理の実行タイミングを初期化
    absolute_time_t t_sensor_tx  = get_absolute_time();
    absolute_time_t t_enc_debug   = get_absolute_time();
    absolute_time_t t_heartbeat   = get_absolute_time();
    absolute_time_t t_enc_led       = get_absolute_time();
    absolute_time_t t_led_run       = get_absolute_time();
    absolute_time_t t_imu_boot_retry = get_absolute_time();
    bool enc_led_blink_on = false;
    bool led_run_on = false;
    bool yaw_ref_valid = false;
    float yaw_ref_deg = 0.0f;

    // メインループ
    while (true) {
        // 現在時刻を取得
        absolute_time_t now = get_absolute_time();

        // ジャイロと通信できずにIMU_BOOT_RETRY_MS経過したらジャイロのリセットを試行
        if (!s_imu_ok &&
            absolute_time_diff_us(t_imu_boot_retry, now) >= (int64_t)IMU_BOOT_RETRY_MS * 1000) {
            t_imu_boot_retry = now;
            if (bno055_try_init()) {
                printf("BNO055 init OK chip_id=0x%02X\n", s_imu.chipId());
            }
        }

        // エンコーダーの値を取得
        int32_t c0 = getEncoder(0);
        int32_t c1 = getEncoder(1);
        int32_t d0 = c0 - s_enc_prev[0];
        int32_t d1 = c1 - s_enc_prev[1];
        s_enc_prev[0] = c0;
        s_enc_prev[1] = c1;
        // ジャイロのYAW軸方向の角度を取得
        float yaw = 0.0f;
        bool yaw_ok = read_yaw_deg(&yaw);
        if (yaw_ok) {
            s_gyro_rx_led_on = !s_gyro_rx_led_on;
            gpio_put(BNO055_RX_LED_PIN, s_gyro_rx_led_on ? 1 : 0);

            if (!yaw_ref_valid) {
                yaw_ref_valid = true;
                yaw_ref_deg = yaw;
            } else if (fabsf(yaw_delta_deg(yaw, yaw_ref_deg)) >= GYRO_RUN_TOGGLE_DEG) {
                s_gyro_run_led_on = !s_gyro_run_led_on;
                gpio_put(BNO055_RUN_LED_PIN, s_gyro_run_led_on ? 1 : 0);
                yaw_ref_deg = yaw;
            }
        }

        // センサデータ（enc0, enc1, yaw×100）を10ms周期で送信
        if (absolute_time_diff_us(t_sensor_tx, now) >= (int64_t)SENSOR_TX_PERIOD_MS * 1000) {
            t_sensor_tx = now;

            int16_t enc0_i16 = (int16_t)c0;
            int16_t enc1_i16 = (int16_t)c1;

            int16_t yaw_x100 = 0;
            if (yaw_ok) {
                int32_t scaled = (int32_t)lrintf(yaw * 10.0f);
                yaw_x100 = clamp_i32_to_i16(scaled);
            }

            can_frame f = {};
            f.can_id  = CAN_ID_DATA_TX;
            f.can_dlc = 8;
            pack_i16_le(&f.data[0], enc0_i16);
            pack_i16_le(&f.data[2], enc1_i16);
            pack_i16_le(&f.data[4], yaw_x100);
            f.data[6] = 0;
            f.data[7] = 0;
            canBufferTx.putMsg(&f);

        }

        // uint8型の値を8個送れるサンプル
        // can_frame f;
        // f.can_id  = CAN_ID_CALC_DATA_TX;
        // f.can_dlc = 8;
        // f.data[0] = (uint8_t)(c0 >>  0);
        // f.data[1] = (uint8_t)(c0 >>  8);
        // f.data[2] = (uint8_t)(c0 >> 16);
        // f.data[3] = (uint8_t)(c0 >> 24);
        // f.data[4] = (uint8_t)(c1 >>  0);
        // f.data[5] = (uint8_t)(c1 >>  8);
        // f.data[6] = (uint8_t)(c1 >> 16);
        // f.data[7] = (uint8_t)(c1 >> 24);
        // // 送信
        // canBufferTx.putMsg(&f);


        // ループ毎(2ミリ秒)だと重いので、200ms毎にエンコーダーの値をデバッグ出力
        if (absolute_time_diff_us(t_enc_debug, now) >= (int64_t)ENCODER_DEBUG_PERIOD_MS * 1000) {
            t_enc_debug = now;
            if (yaw_ok) {
                printf("enc0=%ld enc1=%ld yaw=%.2f\n", (long)c0, (long)c1, (double)yaw);
            } else {
                printf("enc0=%ld enc1=%ld yaw=(read err)\n", (long)c0, (long)c1);
            }
        }


        // CAN通信受信処理
        process_can_rx();

        // ハードビート送信処理
        if (absolute_time_diff_us(t_heartbeat, now) >= (int64_t)HEARTBEAT_PERIOD_MS * 1000) {
            t_heartbeat = now;
            send_heartbeat();
        }

        // 各種LEDの点滅処理(LED_RUN_BLINK_PERIOD_MSミリ秒毎に実行)
        if (absolute_time_diff_us(t_led_run, now) >= (int64_t)LED_RUN_BLINK_PERIOD_MS * 1000) {
            t_led_run = now;
            led_run_on = !led_run_on;
            gpio_put(LED_RUN_PIN, led_run_on ? 1 : 0);
        }
        if (absolute_time_diff_us(t_enc_led, now) >= (int64_t)ENC_LED_BLINK_PERIOD_MS * 1000) {
            t_enc_led = now;
            enc_led_blink_on = !enc_led_blink_on;
        }
        update_encoder_led(ENC1_FWD_LED_PIN, ENC1_BWD_LED_PIN, d0, enc_led_blink_on);
        update_encoder_led(ENC2_FWD_LED_PIN, ENC2_BWD_LED_PIN, d1, enc_led_blink_on);
        // 2ミリ秒待機
        sleep_ms(2);
    }
    return 0;
}