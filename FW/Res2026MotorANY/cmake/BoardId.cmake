# 基板番号 BOARD_ID（0〜3）。CAN 0x010 のうち M1 = BOARD_ID*2, M2 = M1+1 番のモーターを担当する。
# 変更例: cmake -S . -B build -DBOARD_ID=2
set(BOARD_ID "0" CACHE STRING "Board index (0-3): drives motors BOARD_ID*2 and BOARD_ID*2+1 of CAN 0x010")

if(NOT BOARD_ID MATCHES "^[0-3]$")
    message(FATAL_ERROR "BOARD_ID must be 0-3, got '${BOARD_ID}'")
endif()

math(EXPR MOTOR_M1 "${BOARD_ID} * 2")
math(EXPR MOTOR_M2 "${BOARD_ID} * 2 + 1")
message(STATUS "BOARD_ID=${BOARD_ID} (CAN 0x010 motor index M1=${MOTOR_M1}, M2=${MOTOR_M2})")
