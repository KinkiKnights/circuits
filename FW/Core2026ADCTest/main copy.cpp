#include <stdio.h>
#include "pico/stdlib.h"
#include "hardware/adc.h"

#define ADC_FIRST_GPIO 40
#define ADC_CHANNELS   8

int main() {
    stdio_init_all();
    sleep_ms(2000); // USBシリアル待ち

    printf("RP2350 ADC scan start\n");

    // ADC初期化
    adc_init();

    // GPIO40〜47をADC化
    for (int i = 0; i < ADC_CHANNELS; i++) {
        adc_gpio_init(ADC_FIRST_GPIO + i);
    }

    while (true) {
        int ch = 5;
        adc_select_input(ch);

        sleep_us(5); // MUX安定待ち（重要）

        uint16_t raw = adc_read();

        printf("GPIO%d (ADC%d) = %4u\n", 
            ADC_FIRST_GPIO + ch, ch, raw);

        2900

        sleep_ms(20);
    }
}