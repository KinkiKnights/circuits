# CAN 0x010 ペイロード内のモーター番号 M1（0～7）。M2 は M1+1。
set(M1 "" CACHE STRING "Motor1 index in CAN 0x010 payload byte (0-7)")
option(MOTOR_INDEX_PROMPT "Prompt for M1 at cmake configure when M1 is unset" ON)

function(_prompt_motor_m1)
    if(WIN32)
        execute_process(
            COMMAND powershell -NoProfile -Command
                "[Console]::Write('Motor index M1 (0-7) [0]: '); $v = [Console]::In.ReadLine(); if ($v -eq '') { $v = '0' }; Write-Output $v"
            OUTPUT_VARIABLE _m1_in
            OUTPUT_STRIP_TRAILING_WHITESPACE
        )
    else()
        execute_process(
            COMMAND bash -c "printf 'Motor index M1 (0-7) [0]: '; read -r v; echo \"${v:-0}\""
            OUTPUT_VARIABLE _m1_in
            OUTPUT_STRIP_TRAILING_WHITESPACE
        )
    endif()
    set(M1 "${_m1_in}" CACHE STRING "Motor1 index in CAN 0x010 payload byte (0-7)" FORCE)
endfunction()

if(M1 STREQUAL "")
    if(MOTOR_INDEX_PROMPT)
        message(STATUS "M1 is not set; prompting (disable with -DMOTOR_INDEX_PROMPT=OFF)")
        _prompt_motor_m1()
    endif()
    if(M1 STREQUAL "")
        set(M1 "0" CACHE STRING "Motor1 index in CAN 0x010 payload byte (0-7)" FORCE)
        message(STATUS "M1 not set (non-interactive configure); using default M1=0")
    endif()
endif()

if(NOT M1 MATCHES "^[0-7]$")
    message(FATAL_ERROR "M1 must be 0-7, got '${M1}'")
endif()

math(EXPR MOTOR_M2 "${M1} + 1")
if(MOTOR_M2 GREATER 7)
    message(FATAL_ERROR "M1=${M1} gives M2=${MOTOR_M2}; use M1 <= 6 on this 2-motor board.")
endif()

set(MOTOR_M1 "${M1}")
message(STATUS "CAN motor indices: M1=${MOTOR_M1}, M2=${MOTOR_M2} (compile-time)")
