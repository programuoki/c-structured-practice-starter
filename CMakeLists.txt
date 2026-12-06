# The game. In M1 you split it into modules: the code that knows the game
# goes into the library game_core, and main.c only starts it. Every new .c
# file (game.c, input.c, level.c, scores.c) is added to game_core here.

cmake_minimum_required(VERSION 3.21)
project(game LANGUAGES C)

# Pure C17, as in the course: no GNU extensions.
set(CMAKE_C_STANDARD 17)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

# Every warning is an error.
add_compile_options(-Wall -Wextra -Werror -pedantic -Wvla)

# AddressSanitizer + UndefinedBehaviorSanitizer. MinGW (CLion on Windows)
# has no sanitizers, so they are on only in GitHub CI (the "ci" preset,
# Linux).
option(COURSE_SANITIZE "Build with ASan + UBSan" OFF)
if(COURSE_SANITIZE)
    add_compile_options(-fsanitize=address,undefined -fno-sanitize-recover=all
                        -fno-omit-frame-pointer -g)
    add_link_options(-fsanitize=address,undefined)
endif()

add_executable(game src/main.c)

enable_testing()

# The checks CI runs on every push: they feed the game some input and fail
# when it crashes, hangs or a sanitizer reports something. Don't change them.
add_subdirectory(checks)
