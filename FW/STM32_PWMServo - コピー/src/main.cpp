#include <stm32f3xx_hal.h>
#include "board.hpp"
#include "./servo_control.hpp"
#include "../../include/protocol/_protocol.hpp"
#include "../../include/control/live_control.hpp"
asm(".global _printf_float");
const uint16_t CONTROL_TERM_MS = 10;

int main()
{
    Board board(PwmServo::BASE_CAN_ID);
    /*================================
    ロジックの初期化
    ==================================*/
    HAL_Delay(100);
    printf("PWM Servo V2.0 :: CAN ID = %d (TEU-105KB)\n", board.can_id);
    // TEU-105KB: パルス幅 1000=逆転, 1500=中立, 2000=正転 (単位: タイマカウント≒μs)
    const uint16_t PULSE_NEUTRAL = 1500;   // 中立（停止）
    const uint16_t PULSE_REVERSE = 1100;   // 逆転（弱め）
    const uint16_t PULSE_FORWARD = 1900;   // 正転（弱め）
    uint16_t period = PULSE_NEUTRAL;

    if (board.buttons[0]->getState()) {
        while(1){
            board.leds[0]->flash(20);
            HAL_Delay(5);
        }
    }

    HAL_Delay(10000);

    for (uint8_t i = 0; i < 8; i++) {
        board.pwms[i]->setPeriod(0);
    }
    HAL_Delay(2000);

    bool rev = false;

    
    for (uint8_t i = 0; i < 8; i++) {
        board.pwms[i]->setPeriod(PULSE_NEUTRAL / 2);
    }
    HAL_Delay(2000);

    while (true)
    {
        // ボタン0: 正転 / ボタン1: 逆転 / なし: 中立
        if (1){//board.buttons[0]->getState()) {
            board.pwms[0]->setPeriod(PULSE_FORWARD / 2);
            board.pwms[1]->setPeriod(PULSE_FORWARD / 2);
            board.pwms[2]->setPeriod(PULSE_REVERSE / 2);
            board.pwms[3]->setPeriod(PULSE_REVERSE / 2);
        } else {
            for (uint8_t i = 0; i < 8; i++) {
                board.pwms[i]->setPeriod(PULSE_NEUTRAL / 2);
            }
        }

        // 実行点滅
        board.leds[0]->flash(20);
        int32_t margin_ms = board.waitInterval(CONTROL_TERM_MS);

        

        // CanMessage rcv_msg;
        // while (GlobalInterface::can_buff.get(rcv_msg)){
        //     board.leds[1]->flash(6);
        //     if (servo_control.setControl(rcv_msg)){
        //         board.leds[2]->flash(6);
        //     }
        // }

        printf("margin: %dms\n", margin_ms);
    }
    return 0;
}
