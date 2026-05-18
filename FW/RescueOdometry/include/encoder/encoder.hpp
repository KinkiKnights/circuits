#ifndef ENCODER_HPP
#define ENCODER_HPP

#include <cstdint>
#include "hardware/pio.h"
#include "hardware/dma.h"
#include "pico/stdlib.h"

#include "quadrature_encoder.pio.h"

// =========================================================
// QuadEncoder: PIO 四分同期 + DMA スナップショット
// ---------------------------------------------------------
//  - PIO ステートマシンが A/B を 4 倍デコードし、現在の 32bit
//    カウントを RX FIFO へ常時 non-blocking PUSH する。
//  - 2 本の DMA チャネルをチェイン（ping-pong）させ、
//    RX FIFO → 単一メモリ位置 へ無限に書き続ける。
//  - 結果として CPU は volatile int32_t の値を読むだけで
//    常に「最新カウント」が得られ、FIFO 溢れ・取りこぼしが
//    起きない構成になる。
// =========================================================

class QuadEncoder {
public:
    // dma_chan_a / dma_chan_b は ping-pong に使う 2 本の DMA チャネル番号。
    // 連続した 2 GPIO (pin_ab, pin_ab+1) を A/B として使う。
    // max_step_rate は 1 秒間に想定する最大ステップ数（0 なら sysclk フル）。
    QuadEncoder(PIO pio, uint sm, uint pin_ab, int max_step_rate,
                int dma_chan_a, int dma_chan_b)
        : pio_(pio), sm_(sm), pin_ab_(pin_ab), max_step_rate_(max_step_rate),
          dma_a_(dma_chan_a), dma_b_(dma_chan_b) {
        latest_count_ = 0;
    }

    // 同一 PIO に load 済みのプログラム offset を渡す（複数 SM で共有可）。
    void init(uint program_offset) {
        (void)program_offset; // .origin 0 のため常に 0
        quadrature_encoder_program_init(pio_, sm_, pin_ab_, max_step_rate_);

        // DMA: PIO RX FIFO -> &latest_count_  (read_inc=no, write_inc=no)
        // 2 本をチェインさせて事実上無限に転送し続ける。
        dma_channel_config ca = dma_channel_get_default_config(dma_a_);
        channel_config_set_transfer_data_size(&ca, DMA_SIZE_32);
        channel_config_set_read_increment(&ca, false);
        channel_config_set_write_increment(&ca, false);
        channel_config_set_dreq(&ca, pio_get_dreq(pio_, sm_, false));
        channel_config_set_chain_to(&ca, dma_b_);

        dma_channel_config cb = dma_channel_get_default_config(dma_b_);
        channel_config_set_transfer_data_size(&cb, DMA_SIZE_32);
        channel_config_set_read_increment(&cb, false);
        channel_config_set_write_increment(&cb, false);
        channel_config_set_dreq(&cb, pio_get_dreq(pio_, sm_, false));
        channel_config_set_chain_to(&cb, dma_a_);

        // 最大転送数で構成（チェインにより到達後は相手側が再起動）。
        dma_channel_configure(dma_b_, &cb,
                              (void *)&latest_count_,
                              &pio_->rxf[sm_],
                              0xFFFFFFFFu,
                              false);
        dma_channel_configure(dma_a_, &ca,
                              (void *)&latest_count_,
                              &pio_->rxf[sm_],
                              0xFFFFFFFFu,
                              true);  // A 側を即起動
    }

    // 最新カウント（符号付き 32bit）。
    int32_t get_count() const {
        return (int32_t)latest_count_;
    }

private:
    PIO  pio_;
    uint sm_;
    uint pin_ab_;
    int  max_step_rate_;
    int  dma_a_;
    int  dma_b_;
    // DMA 書き込み先。volatile かつ aligned 32bit。
    volatile uint32_t latest_count_ __attribute__((aligned(4)));
};

#endif // ENCODER_HPP
