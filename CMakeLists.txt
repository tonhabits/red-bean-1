cmake_minimum_required(VERSION 3.20)

project(
    RedBean1
    VERSION 0.90.0
    LANGUAGES CXX
)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_executable(rb1
    src/main.cpp
)

target_compile_definitions(rb1 PRIVATE RB1_VERSION="${PROJECT_VERSION}")

if(MSVC)
    target_compile_options(rb1 PRIVATE
        /W4
        /permissive-
        /EHsc
    )
else()
    target_compile_options(rb1 PRIVATE
        -Wall
        -Wextra
        -Wpedantic
    )
    target_link_options(rb1 PRIVATE -s)
endif()

include(CTest)

if(BUILD_TESTING)
    add_test(
        NAME rb1_selftest
        COMMAND rb1 selftest
    )
endif()
