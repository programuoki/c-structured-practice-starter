# The checks CI runs on every push, from M1 to M6. They don't know your game:
# each one starts it in a fresh, empty folder, feeds it some input instead of
# the keyboard and fails when the game crashes, doesn't end when the input
# ends, or AddressSanitizer / UndefinedBehaviorSanitizer reports a bug.
# Don't change this folder: your own tests go into tests/ (M6).
#
# Locally (CLion, MinGW) they run without sanitizers: All CTest -> Run.

set(RUN_GAME ${CMAKE_CURRENT_SOURCE_DIR}/run_game.cmake)

# game_check(NAME <name> INPUT <file> WHAT <text> [CASES <folder>])
function(game_check)
    cmake_parse_arguments(C "" "NAME;INPUT;WHAT;CASES" "" ${ARGN})
    add_test(NAME ${C_NAME}
             COMMAND ${CMAKE_COMMAND}
                     -DPROGRAM=$<TARGET_FILE:game>
                     -DINPUT=${CMAKE_CURRENT_SOURCE_DIR}/${C_INPUT}
                     "-DWHAT=${C_WHAT}"
                     -DLEVELS=${PROJECT_SOURCE_DIR}/levels
                     "-DCASES=${C_CASES}"
                     -DWORKDIR=${CMAKE_CURRENT_BINARY_DIR}/${C_NAME}
                     -P ${RUN_GAME})
    set_tests_properties(${C_NAME} PROPERTIES LABELS checks TIMEOUT 120)
endfunction()

game_check(NAME quits_on_q INPUT quit.txt
           WHAT "the command q")
game_check(NAME ends_when_input_ends INPUT empty.txt
           WHAT "no input at all (as if the player pressed Ctrl+D at once)")
game_check(NAME survives_bad_input INPUT junk.txt
           WHAT "checks/junk.txt: empty lines, unknown commands, a 5000-character line, huge and negative numbers, then the input ends")
game_check(NAME survives_broken_levels INPUT quit.txt
           WHAT "no levels/ folder, then each file of checks/broken-levels/ as levels/1.txt, then q"
           CASES ${CMAKE_CURRENT_SOURCE_DIR}/broken-levels)
