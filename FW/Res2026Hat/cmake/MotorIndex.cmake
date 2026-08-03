# 先頭サーボ番号 M1（0: CAN 0x0200 / 8: CAN 0x0201）
# 変更例: cmake -DM1=8 ..
set(M1 "" CACHE STRING "First servo index on this board (0 or 8)")

if(NOT M1 MATCHES "^(0|8)$")
    if(NOT M1 STREQUAL "")
        message(WARNING "Invalid M1 in cache ('${M1}'); resetting to 0")
    endif()
    set(M1 "0" CACHE STRING "First servo index on this board (0 or 8)" FORCE)
endif()

message(STATUS "Servo base index: M1=${M1} (compile-time)")
