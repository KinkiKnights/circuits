#include "bno055.hpp"

#include "pico/stdlib.h"

// ---- BNO055 レジスタ定義（PAGE 0 のみ使用） ----
namespace {
constexpr uint8_t REG_CHIP_ID      = 0x00;  // 期待値 0xA0
constexpr uint8_t REG_PAGE_ID      = 0x07;
constexpr uint8_t REG_ACC_DATA_X_L = 0x08;
constexpr uint8_t REG_GYR_DATA_X_L = 0x14;
constexpr uint8_t REG_EUL_HEAD_L   = 0x1A;
constexpr uint8_t REG_QUA_DATA_W_L = 0x20;
constexpr uint8_t REG_LIA_DATA_X_L = 0x28;
constexpr uint8_t REG_CALIB_STAT   = 0x35;
constexpr uint8_t REG_UNIT_SEL     = 0x3B;
constexpr uint8_t REG_OPR_MODE     = 0x3D;
constexpr uint8_t REG_PWR_MODE     = 0x3E;
constexpr uint8_t REG_SYS_TRIGGER  = 0x3F;
constexpr uint8_t PWR_MODE_NORMAL  = 0x00;
constexpr uint8_t EXPECTED_CHIP_ID = 0xA0;

// データシート規定の遷移時間
constexpr uint32_t CONFIG_TO_FUSION_MS = 7;
constexpr uint32_t FUSION_TO_CONFIG_MS = 19;
constexpr uint32_t RESET_DELAY_MS      = 650;
}

bool BNO055::write_reg(uint8_t reg, uint8_t value) {
    uint8_t buf[2] = { reg, value };
    int ret = i2c_write_blocking(i2c_, addr_, buf, 2, false);
    return ret == 2;
}

bool BNO055::read_regs(uint8_t reg, uint8_t* dst, size_t len) {
    int ret = i2c_write_blocking(i2c_, addr_, &reg, 1, true);
    if (ret != 1) return false;
    ret = i2c_read_blocking(i2c_, addr_, dst, len, false);
    return ret == (int)len;
}

bool BNO055::read_chip_id(uint8_t& id) {
    return read_regs(REG_CHIP_ID, &id, 1);
}

bool BNO055::init(OperationMode mode) {
    // PAGE 0 を選択
    if (!write_reg(REG_PAGE_ID, 0x00)) return false;

    uint8_t id = 0;
    if (!read_chip_id(id)) return false;
    if (id != EXPECTED_CHIP_ID) return false;

    // 一度 CONFIG モードへ
    if (!write_reg(REG_OPR_MODE, OP_CONFIG)) return false;
    sleep_ms(FUSION_TO_CONFIG_MS);

    // ソフトリセット
    if (!write_reg(REG_SYS_TRIGGER, 0x20)) return false;
    sleep_ms(RESET_DELAY_MS);

    // リセット後は ID 再確認
    for (int i = 0; i < 10; i++) {
        if (read_chip_id(id) && id == EXPECTED_CHIP_ID) break;
        sleep_ms(10);
    }
    if (id != EXPECTED_CHIP_ID) return false;

    // 通常電力 / PAGE 0 / 単位設定 (Android, m/s^2, deg, dps, Celsius)
    if (!write_reg(REG_PWR_MODE, PWR_MODE_NORMAL)) return false;
    sleep_ms(10);
    if (!write_reg(REG_PAGE_ID, 0x00)) return false;
    if (!write_reg(REG_UNIT_SEL, 0x00)) return false;
    if (!write_reg(REG_SYS_TRIGGER, 0x00)) return false;
    sleep_ms(10);

    return set_mode(mode);
}

bool BNO055::set_mode(OperationMode mode) {
    if (!write_reg(REG_OPR_MODE, (uint8_t)mode)) return false;
    sleep_ms(mode == OP_CONFIG ? FUSION_TO_CONFIG_MS : CONFIG_TO_FUSION_MS);
    return true;
}

static inline int16_t le_i16(const uint8_t* p) {
    return (int16_t)((uint16_t)p[0] | ((uint16_t)p[1] << 8));
}

bool BNO055::read_euler_deg(float& heading, float& roll, float& pitch) {
    uint8_t b[6];
    if (!read_regs(REG_EUL_HEAD_L, b, sizeof(b))) return false;
    heading = le_i16(&b[0]) / 16.0f;
    roll    = le_i16(&b[2]) / 16.0f;
    pitch   = le_i16(&b[4]) / 16.0f;
    return true;
}

bool BNO055::read_quaternion(float& w, float& x, float& y, float& z) {
    uint8_t b[8];
    if (!read_regs(REG_QUA_DATA_W_L, b, sizeof(b))) return false;
    constexpr float SCALE = 1.0f / (1 << 14);
    w = le_i16(&b[0]) * SCALE;
    x = le_i16(&b[2]) * SCALE;
    y = le_i16(&b[4]) * SCALE;
    z = le_i16(&b[6]) * SCALE;
    return true;
}

bool BNO055::read_linear_accel(float& x, float& y, float& z) {
    uint8_t b[6];
    if (!read_regs(REG_LIA_DATA_X_L, b, sizeof(b))) return false;
    // UNIT_SEL=0 のとき LSB = 1/100 m/s^2
    x = le_i16(&b[0]) / 100.0f;
    y = le_i16(&b[2]) / 100.0f;
    z = le_i16(&b[4]) / 100.0f;
    return true;
}

bool BNO055::read_gyro_dps(float& x, float& y, float& z) {
    uint8_t b[6];
    if (!read_regs(REG_GYR_DATA_X_L, b, sizeof(b))) return false;
    // UNIT_SEL=0 のとき LSB = 1/16 dps
    x = le_i16(&b[0]) / 16.0f;
    y = le_i16(&b[2]) / 16.0f;
    z = le_i16(&b[4]) / 16.0f;
    return true;
}

bool BNO055::read_calib_status(uint8_t& sys, uint8_t& gyr, uint8_t& acc, uint8_t& mag) {
    uint8_t v;
    if (!read_regs(REG_CALIB_STAT, &v, 1)) return false;
    sys = (v >> 6) & 0x03;
    gyr = (v >> 4) & 0x03;
    acc = (v >> 2) & 0x03;
    mag = (v >> 0) & 0x03;
    return true;
}
