#include <stm32f3xx_hal.h>
#include "board.hpp"
#include "./servo_control.hpp"
#include "../../include/protocol/_protocol.hpp"
#include "../../include/control/live_control.hpp"
asm(".global _printf_float");
const uint16_t CONTROL_TERM_MS = 10;

// デバッグモード選択
#define NORMAL_RUN
#define DEBUG_STANDALONE
// #define DEBUG_CAN_RECEIVER
// #define DEBUG_CAN_SENDER

int main()
{
    Board board(PwmServo::BASE_CAN_ID);
    LiveControl ping(CONTROL_TERM_MS, board.can_id, &GlobalInterface::can1);
    PwmServoModel servo_control(board.pwms, board.child_id);
    PwmServoTest servo_test(board.buttons, board.can_id);
    /*================================
    ロジックの初期化
    ==================================*/
    HAL_Delay(100);
    printf("PWM Servo MD V1.0 :: CAN ID = %d\n", board.can_id);

    uint8_t duty_out[4] = {128, 128, 128, 128};
    uint16_t timeout_counter = 0;
    const uint16_t TIMEOUT_COUNT = 200;
    

    while (1)
    {
        // 実行点滅
        board.leds[0]->flash(20);
        int16_t margin_ms = board.waitInterval(CONTROL_TERM_MS);

        if (board.power->getState()){
            // オフの時復帰後500msカウンタリセット
            servo_control.pwm_dark_hold_count = 0;
        }

        // CAN受信メッセージ処理
        CanMessage rcv_msg;
        const uint16_t MD_CAN_ID = 0x100;
        while (GlobalInterface::can_buff.get(rcv_msg)){
            board.leds[1]->flash(6);
            if (rcv_msg.id == MD_CAN_ID){
                board.leds[2]->flash(6);
                timeout_counter = 0;
                // CAN IDの更新
                for (uint8_t idx = 0; idx < 4; idx++){
                    if (rcv_msg.data[idx] != 0){
                        duty_out[idx] = rcv_msg.data[idx];
                    }
                }
            }
        }
        // タイムアウト処理
        if (timeout_counter > TIMEOUT_COUNT) {
            for (uint8_t idx = 0; idx < 4; idx++){
                board.pwms[idx * 2]->setPeriod(0);
                board.pwms[idx * 2 + 1]->setPeriod(0);
            }
            continue;
        }
        timeout_counter++;

        // デューティー比反映
        const int16_t DUTY_MAX = 127;
        const int16_t COUNT_MAX = 555; /// 999から安全マージン
        for (uint8_t idx = 0; idx < 4; idx++){
            const int16_t duty = duty_out[idx] - DUTY_MAX;
            if (duty > 0){
                board.pwms[idx * 2]->setPeriod(duty * COUNT_MAX / DUTY_MAX);
                board.pwms[idx * 2 + 1]->setPeriod(0);
            }else{
                board.pwms[idx * 2]->setPeriod(0);
                board.pwms[idx * 2 + 1]->setPeriod(-duty * COUNT_MAX / DUTY_MAX);
            }
        }

    }
    return 0;
}
