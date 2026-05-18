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
    printf("PWM Servo V2.0 :: CAN ID = %d\n", board.can_id);
    uint16_t period = 500; // 0~1000

    while (true)
    {

        // 手動で出力変更
        if (board.buttons[0]->getState()){
            period--;
        } else if (board.buttons[1]->getState()){
            period++;
        }
        //  else {
        //     period = 750;
        // }

        // 実行点滅
        board.leds[0]->flash(20);
        int32_t margin_ms = board.waitInterval(CONTROL_TERM_MS);

        for (uint8_t i = 0; i < 8; i++){
            uint32_t time = 1100 + 800 * period / 1000;
            printf("time: %d\n", time);
            board.pwms[i]->setPeriod(period);
        }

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
