# run_game.cmake - one check from checks/CMakeLists.txt.
#
# Runs the game with INPUT instead of the keyboard, in WORKDIR (a fresh,
# empty folder), and fails with a readable message when the game crashes,
# doesn't end within 5 seconds or a sanitizer reports a bug.
#
#   -DPROGRAM=<the game> -DINPUT=<file> -DWHAT=<text> -DWORKDIR=<folder>
#   -DLEVELS=<the project's levels/>  copied into WORKDIR, if it exists
#   -DCASES=<folder>  instead: runs once with no levels/ folder, then once
#                     with each file of the folder as levels/1.txt; the
#                     game may end with 0 or 1 (EXIT_FAILURE) but must not
#                     crash

set(failed 0)

function(fresh_workdir)
    file(REMOVE_RECURSE "${WORKDIR}")
    file(MAKE_DIRECTORY "${WORKDIR}")
endfunction()

# The last part of a long text: a game that never ends prints a lot.
function(tail var size)
    string(LENGTH "${${var}}" n)
    if(n GREATER size)
        math(EXPR start "${n} - ${size}")
        string(SUBSTRING "${${var}}" ${start} ${size} t)
        set(${var} "...${t}" PARENT_SCOPE)
    endif()
endfunction()

# The first part of a long text: a sanitizer report starts with what
# happened and where.
function(head var size)
    string(LENGTH "${${var}}" n)
    if(n GREATER size)
        string(SUBSTRING "${${var}}" 0 ${size} t)
        set(${var} "${t}..." PARENT_SCOPE)
    endif()
endfunction()

# run_case(<what the game got> <allowed exit codes>)
function(run_case what allowed)
    execute_process(COMMAND "${PROGRAM}"
                    INPUT_FILE "${INPUT}"
                    WORKING_DIRECTORY "${WORKDIR}"
                    RESULT_VARIABLE rc
                    OUTPUT_VARIABLE out
                    ERROR_VARIABLE err
                    TIMEOUT 5)
    set(why "")
    set(fix "")
    set(size 2000)
    if(err MATCHES "Sanitizer|runtime error:")
        set(why "a sanitizer found a bug in your code.")
        set(fix "Read the report below: its first line says what happened (e.g. heap-buffer-overflow, memory leaks, signed integer overflow), and the first line \"#0 ... in <function> <file>:<line>\" says where.")
    elseif(err MATCHES "Assertion")
        set(why "an assert failed: a function got values its precondition (Pre:) forbids.")
        set(fix "The assert's line below names the condition, the file and the line. Find which call broke it: usually a check before the call is missing.")
    elseif(rc MATCHES "timeout")
        set(why "the game did not end within 5 seconds.")
        set(fix "When the input ends, reading a line must say so (fgets returns NULL) and the game must stop, not ask again forever.")
        set(size 300)
    elseif(NOT rc MATCHES "^[0-9]+$")
        set(why "the game crashed (${rc}).")
        set(fix "Usually an index outside an array or a NULL pointer: run the same input in CLion's debugger, or read the sanitizer report in CI.")
    else()
        list(FIND allowed "${rc}" i)
        if(i EQUAL -1)
            string(REPLACE ";" " or " codes "${allowed}")
            set(why "the game ended with exit code ${rc}, expected ${codes}.")
            set(fix "main should return 0 when the player quits or the input ends.")
        endif()
    endif()
    if(why)
        tail(out ${size})
        head(err 4000)
        message("FAILED: ${what}")
        message("  Problem: ${why}")
        message("  How to fix: ${fix}")
        message("---- the last lines the game printed ----\n${out}")
        if(NOT err STREQUAL "")
            message("---- what it printed to stderr (sanitizer reports go here) ----\n${err}")
        endif()
        set(failed 1 PARENT_SCOPE)
    endif()
endfunction()

if(CASES)
    fresh_workdir()
    run_case("${WHAT}: no levels/ folder" "0;1")
    file(GLOB cases "${CASES}/*.txt")
    list(SORT cases)
    foreach(c ${cases})
        get_filename_component(name "${c}" NAME)
        fresh_workdir()
        file(MAKE_DIRECTORY "${WORKDIR}/levels")
        configure_file("${c}" "${WORKDIR}/levels/1.txt" COPYONLY)
        run_case("${WHAT}: levels/1.txt = checks/broken-levels/${name}" "0;1")
    endforeach()
else()
    fresh_workdir()
    if(IS_DIRECTORY "${LEVELS}")
        file(COPY "${LEVELS}" DESTINATION "${WORKDIR}")
    endif()
    run_case("${WHAT}" "0")
endif()

if(failed)
    message(FATAL_ERROR "The game did not pass this check.")
endif()
message("ok: ${WHAT}")
