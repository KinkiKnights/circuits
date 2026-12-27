# リリースサイトのビルドでバージョン文字列を埋め込むためのフック。
# FW の CMakeLists.txt は変更せず、次のように外から読み込ませる:
#   cmake -DCMAKE_PROJECT_INCLUDE=<このファイル> -DKK_FW_VERSION=1.2.0 ...
# CMakeLists.txt の処理がすべて終わった後で、実行ファイルのターゲットに対して
#   - pico_set_program_version()（picotool info で見える版数）を上書き
#   - FW_VERSION_STRING="1.2.0" をコンパイル定義に追加（コードから参照可能）
# を行う。
if(NOT DEFINED KK_FW_VERSION OR KK_FW_VERSION STREQUAL "")
    return()
endif()

get_property(_kk_hooked GLOBAL PROPERTY KK_FW_VERSION_HOOKED)
if(_kk_hooked)
    return()
endif()
set_property(GLOBAL PROPERTY KK_FW_VERSION_HOOKED TRUE)

function(_kk_apply_fw_version)
    get_property(_targets DIRECTORY "${CMAKE_SOURCE_DIR}" PROPERTY BUILDSYSTEM_TARGETS)
    foreach(_t IN LISTS _targets)
        get_target_property(_type ${_t} TYPE)
        if(_type STREQUAL "EXECUTABLE")
            if(COMMAND pico_set_program_version)
                pico_set_program_version(${_t} "${KK_FW_VERSION}")
            endif()
            target_compile_definitions(${_t} PRIVATE FW_VERSION_STRING="${KK_FW_VERSION}")
            message(STATUS "FW version for ${_t}: ${KK_FW_VERSION}")
        endif()
    endforeach()
endfunction()

cmake_language(DEFER DIRECTORY "${CMAKE_SOURCE_DIR}" CALL _kk_apply_fw_version)
