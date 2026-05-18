#ifndef BNO055_HPP
#define BNO055_HPP

#include <cstdint>
#include "hardware/i2c.h"

// =========================================================
// BNO055 (Bosch) I2C 最小ドライバ
// 秋月 AE-BNO055-BO モジュール（PS0=PS1=GND -> I2C モード）想定。
// 既定アドレス: 0x28 (ADR ピンを HIGH にすると 0x29)。
// =========================================================

class BNO055 {
public:
    // 動作モード（OPR_MODE レジスタの下位 4bit）
    enum OperationMode : uint8_t {
        OP_CONFIG       = 0x00,
        OP_ACCONLY      = 0x01,
        OP_MAGONLY      = 0x02,
        OP_GYRONLY      = 0x03,
        OP_ACCMAG       = 0x04,
        OP_ACCGYRO      = 0x05,
        OP_MAGGYRO      = 0x06,
        OP_AMG          = 0x07,
        OP_IMU          = 0x08,  // 加速度+ジャイロのフュージョン（磁気不要）
        OP_COMPASS      = 0x09,
        OP_M4G          = 0x0A,
        OP_NDOF_FMC_OFF = 0x0B,
        OP_NDOF         = 0x0C,  // 9 軸フルフュージョン
    };

    BNO055(i2c_inst_t* i2c, uint8_t address) : i2c_(i2c), addr_(address) {}

    // 起動 + チップ ID 確認 + 既定モード設定。
    // 戻り値: true = OK, false = チップ未応答／ID 不一致。
    bool init(OperationMode mode = OP_NDOF);

    bool set_mode(OperationMode mode);

    // フュージョン結果（モードに依存。CONFIG では未定義）
    // オイラー角は LSB = 1/16 degree。
    bool read_euler_deg(float& heading, float& roll, float& pitch);
    // クォータニオン LSB = 1/2^14
    bool read_quaternion(float& w, float& x, float& y, float& z);
    // 線形加速度 [m/s^2] (重力除去後)
    bool read_linear_accel(float& x, float& y, float& z);
    // 角速度 [deg/s]
    bool read_gyro_dps(float& x, float& y, float& z);

    // キャリブレーション状態。各値 0..3（3 が完全キャリブ）。
    bool read_calib_status(uint8_t& sys, uint8_t& gyr, uint8_t& acc, uint8_t& mag);

    bool read_chip_id(uint8_t& id);

private:
    bool write_reg(uint8_t reg, uint8_t value);
    bool read_regs(uint8_t reg, uint8_t* dst, size_t len);

    i2c_inst_t* i2c_;
    uint8_t     addr_;
};

#endif // BNO055_HPP
