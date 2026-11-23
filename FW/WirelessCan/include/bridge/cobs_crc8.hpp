#ifndef BRIDGE_COBS_CRC8_HPP
#define BRIDGE_COBS_CRC8_HPP

/**
 * ESP-NOW Gamepad Bridge の device 側 UART コーデック（COBS + CRC-8）
 *   仕様: https://g2e.s-phere.dev/docs
 *
 * 公式リファレンス (device-cobs-reference.hpp, C++20/std::span) と同一のアルゴリズムを
 * C++17・ポインタ + 長さの API に書き直したもの。
 *
 *   payload 10 byte + CRC-8 1 byte = 11 byte を COBS 符号化し、0x00 で区切って送受信する。
 *   CRC-8 は payload 10 byte に対して計算する（poly 0x07 / init 0x00 / 非反転）。
 */

#include <stddef.h>
#include <stdint.h>

namespace bridge {

/** CRC-8 (poly 0x07, init 0x00) */
inline uint8_t crc8(const uint8_t *data, size_t len) {
    uint8_t c = 0;
    for (size_t i = 0; i < len; i++) {
        c ^= data[i];
        for (int b = 0; b < 8; b++)
            c = (c & 0x80u) ? (uint8_t)((c << 1) ^ 0x07u) : (uint8_t)(c << 1);
    }
    return c;
}

namespace cobs {

/** n バイトを符号化した際の最大長（末尾の 0x00 区切りを含む） */
inline constexpr size_t max_encoded_len(size_t n) { return n + n / 254u + 2u; }

/**
 * @brief COBS 符号化。末尾に 0x00 区切りまで書き込む。
 * @return 書き込んだバイト数。out_cap 不足なら 0。
 */
inline size_t encode(const uint8_t *in, size_t n, uint8_t *out, size_t out_cap) {
    if (out_cap < max_encoded_len(n))
        return 0;
    size_t w = 0, code_idx = 0;
    out[w++] = 0;
    uint8_t code = 1;
    for (size_t i = 0; i < n; i++) {
        const uint8_t b = in[i];
        if (b != 0) {
            out[w++] = b;
            if (++code == 0xFFu) {
                out[code_idx] = code;
                code_idx      = w;
                out[w++]      = 0;
                code          = 1;
            }
        } else {
            out[code_idx] = code;
            code_idx      = w;
            out[w++]      = 0;
            code          = 1;
        }
    }
    out[code_idx] = code;
    out[w++]      = 0;
    return w;
}

/**
 * @brief COBS 復号（区切りの 0x00 を含まない 1 フレーム分を渡す）。
 * @return 復号できたら true（*out_len に長さ）。不正な COBS / 容量超過は false。
 */
inline bool decode(const uint8_t *in, size_t n, uint8_t *out, size_t out_cap, size_t *out_len) {
    size_t r = 0, w = 0;
    while (r < n) {
        const size_t code = in[r++];
        if (code == 0)
            return false;
        const size_t copy = code - 1u;
        if (r + copy > n)
            return false;
        for (size_t k = 0; k < copy; k++) {
            const uint8_t b = in[r++];
            if (b == 0 || w >= out_cap)
                return false;
            out[w++] = b;
        }
        if (code != 0xFFu && r < n) {
            if (w >= out_cap)
                return false;
            out[w++] = 0;
        }
    }
    *out_len = w;
    return true;
}

/**
 * @brief ストリームリーダ。UART から読んだバイトを feed() に流すと、
 *        0x00 区切りの完全な 1 フレームごとに sink(payload, len) を呼ぶ。
 *        COBS 不正・Cap 超過のフレームは捨てて次の 0x00 まで再同期する。
 * @tparam Cap 符号化本体（区切り 0x00 を除く）の最大長以上
 */
template<size_t Cap>
class Reader {
public:
    template<class Sink>
    void feed(const uint8_t *in, size_t n, Sink &&sink) {
        for (size_t i = 0; i < n; i++) {
            const uint8_t b = in[i];
            if (b == 0) {
                if (!discarding_ && len_ > 0) {
                    uint8_t out[Cap];
                    size_t  dn = 0;
                    if (decode(acc_, len_, out, Cap, &dn))
                        sink(out, dn);
                    else
                        cobs_errors++;
                }
                len_        = 0;
                discarding_ = false;
            } else if (discarding_) {
                /* 次の 0x00 まで読み飛ばす */
            } else if (len_ < Cap) {
                acc_[len_++] = b;
            } else {
                overruns++;
                discarding_ = true;
                len_        = 0;
            }
        }
    }

    uint32_t cobs_errors = 0; /**< COBS 復号に失敗して捨てたフレーム数 */
    uint32_t overruns    = 0; /**< Cap 超過で捨てたフレーム数 */

private:
    uint8_t acc_[Cap];
    size_t  len_        = 0;
    bool    discarding_ = false;
};

}  // namespace cobs
}  // namespace bridge

#endif  // BRIDGE_COBS_CRC8_HPP
