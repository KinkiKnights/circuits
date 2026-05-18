#pragma once

#include "hardware/i2c.h"
#include "pico/stdlib.h"
#include <stdint.h>

/** Bosch BNO055（I2C）。融合オイラー角はレジスタ値＝1/16° の int16。 */
class Bno055 {
public:
    static constexpr uint8_t ADDR_PRIM = 0x28;
    static constexpr uint8_t ADDR_SEC = 0x29;

    Bno055(i2c_inst_t *i2c, uint8_t sda_pin, uint8_t scl_pin, uint8_t rst_pin);

    /** RST をパルスして再起動後、チップIDを確認して NDOF へ。成功で true */
    bool init(uint8_t i2c_addr = ADDR_PRIM);

    /** 融合オイラー（Heading / Roll / Pitch）。単位: レジスタ生値（1 LSB = 1/16°） */
    bool readEulerDegRaw(int16_t *heading, int16_t *roll, int16_t *pitch);

    /** CALIB_STAT（0x35）。システム/ジョイ/加速度/磁力の各校正レベル（上位4ニブルが多いがデータシート通り1バイトそのまま） */
    bool readCalibStat(uint8_t *calib_stat);

    /** ページ0を1回だけ選び、オイラー→校正の順で読む（高速ループ向け） */
    bool readEulerDegRawAndCalib(int16_t *heading, int16_t *roll, int16_t *pitch, uint8_t *calib_stat,
                                 bool *calib_ok);

    uint8_t chipId() const { return chip_id_; }

private:
    bool writeRegRaw(uint8_t reg, uint8_t val);
    bool writeReg(uint8_t reg, uint8_t val);
    bool readRegs(uint8_t reg, uint8_t *buf, size_t len);
    /** 既にページ0にある前提（ensurePage0 済み） */
    bool readRegsSamePage(uint8_t reg, uint8_t *buf, size_t len);
    bool setOperationMode(uint8_t mode);
    void pulseResetPin();
    /** レジスタ 0x00〜0x7F はページ0。ページ1のままだとオイラー等が読めない */
    bool ensurePage0();

    i2c_inst_t *i2c_;
    uint8_t sda_pin_;
    uint8_t scl_pin_;
    uint8_t rst_pin_;
    uint8_t addr_;
    uint8_t chip_id_;
};
