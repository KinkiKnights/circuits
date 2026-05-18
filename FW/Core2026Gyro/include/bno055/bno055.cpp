#include "bno055.hpp"

namespace {

constexpr uint8_t REG_CHIP_ID = 0x00;
constexpr uint8_t REG_EUL_HEADING_LSB = 0x1A;
constexpr uint8_t REG_CALIB_STAT = 0x35;
constexpr uint8_t REG_PAGE_ID = 0x07;
constexpr uint8_t REG_PWR_MODE = 0x3E;
constexpr uint8_t REG_OPR_MODE = 0x3D;

constexpr uint8_t PWR_NORMAL = 0x00;

constexpr uint8_t MODE_CONFIG = 0x00;
constexpr uint8_t MODE_NDOF = 0x0C;

constexpr uint8_t EXPECTED_CHIP_ID = 0xA0;

constexpr uint32_t I2C_TIMEOUT_BASE_US = 100'000u;

} // namespace

bool Bno055::writeRegRaw(uint8_t reg, uint8_t val) {
    uint8_t buf[2] = {reg, val};
    int r = i2c_write_timeout_us(i2c_, addr_, buf, 2, false, I2C_TIMEOUT_BASE_US);
    return r == 2;
}

bool Bno055::ensurePage0() {
    return writeRegRaw(REG_PAGE_ID, 0);
}

Bno055::Bno055(i2c_inst_t *i2c, uint8_t sda_pin, uint8_t scl_pin, uint8_t rst_pin)
    : i2c_(i2c), sda_pin_(sda_pin), scl_pin_(scl_pin), rst_pin_(rst_pin), addr_(ADDR_PRIM),
      chip_id_(0) {}

void Bno055::pulseResetPin() {
    gpio_init(rst_pin_);
    gpio_set_dir(rst_pin_, GPIO_OUT);
    /* アイドルは High（リセット解除）。その後 Low パルスでソフトリセット */
    gpio_put(rst_pin_, 1);
    sleep_ms(5);
    gpio_put(rst_pin_, 0);
    sleep_ms(10);
    gpio_put(rst_pin_, 1);
    sleep_ms(650);
}

bool Bno055::writeReg(uint8_t reg, uint8_t val) {
    if (reg != REG_PAGE_ID && !ensurePage0()) {
        return false;
    }
    return writeRegRaw(reg, val);
}

bool Bno055::readRegsSamePage(uint8_t reg, uint8_t *buf, size_t len) {
    uint32_t t_read = I2C_TIMEOUT_BASE_US + (uint32_t)len * 50'000u;
    int w = i2c_write_timeout_us(i2c_, addr_, &reg, 1, true, I2C_TIMEOUT_BASE_US);
    if (w != 1) {
        return false;
    }
    int rd = i2c_read_timeout_us(i2c_, addr_, buf, len, false, t_read);
    return rd == (int)len;
}

bool Bno055::readRegs(uint8_t reg, uint8_t *buf, size_t len) {
    if (!ensurePage0()) {
        return false;
    }
    return readRegsSamePage(reg, buf, len);
}

bool Bno055::setOperationMode(uint8_t mode) {
    return writeReg(REG_OPR_MODE, mode);
}

bool Bno055::init(uint8_t i2c_addr) {
    addr_ = i2c_addr;
    pulseResetPin();

    uint8_t id = 0;
    if (!readRegs(REG_CHIP_ID, &id, 1) || id != EXPECTED_CHIP_ID) {
        uint8_t alt = (i2c_addr == ADDR_PRIM) ? ADDR_SEC : ADDR_PRIM;
        addr_ = alt;
        if (!readRegs(REG_CHIP_ID, &id, 1) || id != EXPECTED_CHIP_ID) {
            return false;
        }
    }
    chip_id_ = id;

    if (!setOperationMode(MODE_CONFIG)) {
        return false;
    }
    sleep_ms(20);
    if (!writeReg(REG_PWR_MODE, PWR_NORMAL)) {
        return false;
    }
    sleep_ms(10);
    if (!setOperationMode(MODE_NDOF)) {
        return false;
    }
    sleep_ms(50);
    return true;
}

bool Bno055::readEulerDegRaw(int16_t *heading, int16_t *roll, int16_t *pitch) {
    uint8_t b[6];
    if (!readRegs(REG_EUL_HEADING_LSB, b, sizeof b)) {
        return false;
    }
    *heading = (int16_t)(b[0] | ((uint16_t)b[1] << 8));
    *roll = (int16_t)(b[2] | ((uint16_t)b[3] << 8));
    *pitch = (int16_t)(b[4] | ((uint16_t)b[5] << 8));
    return true;
}

bool Bno055::readCalibStat(uint8_t *calib_stat) {
    return readRegs(REG_CALIB_STAT, calib_stat, 1);
}

bool Bno055::readEulerDegRawAndCalib(int16_t *heading, int16_t *roll, int16_t *pitch, uint8_t *calib_stat,
                                     bool *calib_ok) {
    *calib_ok = false;
    if (!ensurePage0()) {
        return false;
    }
    uint8_t b[6];
    if (!readRegsSamePage(REG_EUL_HEADING_LSB, b, sizeof b)) {
        return false;
    }
    *heading = (int16_t)(b[0] | ((uint16_t)b[1] << 8));
    *roll = (int16_t)(b[2] | ((uint16_t)b[3] << 8));
    *pitch = (int16_t)(b[4] | ((uint16_t)b[5] << 8));
    uint8_t c = 0;
    if (readRegsSamePage(REG_CALIB_STAT, &c, 1)) {
        *calib_stat = c;
        *calib_ok = true;
    }
    return true;
}
