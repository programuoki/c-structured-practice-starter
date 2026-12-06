#!/bin/bash
# summary.sh - the CI run's Summary: what passed, and for what failed, the
# first lines that say why. Reads the logs of the CI steps (in $LOGS) and
# their outcomes (CONFIGURE, BUILD, TESTS: success, failure or skipped).
# Writes Markdown into $GITHUB_STEP_SUMMARY, or to the terminal. On GitHub it
# also prints it into the log between "::group::programuoki summary" and
# "::endgroup::": the teacher's page on programuoki.lt reads it from there
# (GitHub's API doesn't return a run's Summary).

out="${GITHUB_STEP_SUMMARY:-/dev/stdout}"
logs="${LOGS:-.}"
ctest_log="$logs/ctest.log"
build_log="$logs/build.log"

# result <outcome> <text when it passed> [<text when it failed>]
result() {
    case "$1" in
    success) echo "PASS: $2" ;;
    failure) echo "**FAIL**${3:+: $3}" ;;
    *) echo "not run (an earlier step failed)" ;;
    esac
}

# The sanitizer lines of the test log: what happened, and where.
sanitizer_lines() {
    [ -f "$ctest_log" ] || return
    grep -E 'ERROR: (Address|Leak)Sanitizer|runtime error:|SUMMARY: (Address|UndefinedBehavior)Sanitizer|^ *#[0-9]+ .* in [a-z_]+ .*/(src|tests)/' "$ctest_log" | head -n 20
}

tests_text="none failed"
if [ -f "$ctest_log" ]; then
    tests_text=$(grep -oE '[0-9]+% tests passed(, [0-9]+ tests failed)? out of [0-9]+' "$ctest_log" | tail -n 1)
fi
if [ -n "$(sanitizer_lines)" ]; then
    san="**reported a bug** (below)"
elif [ "$TESTS" = "success" ] || [ "$TESTS" = "failure" ]; then
    san="PASS: nothing reported"
else
    san="not run (an earlier step failed)"
fi

tmp=$(mktemp)
all_ok=0
[ "$TESTS" = "success" ] && all_ok=1

{
    if [ "$GITHUB_REF_TYPE" = "tag" ]; then
        if [ $all_ok = 1 ]; then
            echo "## Milestone $GITHUB_REF_NAME: CI is green, ready to hand in"
        else
            echo "## Milestone $GITHUB_REF_NAME: NOT ready, CI failed"
            echo
            echo "Fix it, commit, push, then move the tag:"
            echo "\`git tag -f $GITHUB_REF_NAME\` and \`git push -f origin $GITHUB_REF_NAME\`."
        fi
    else
        echo "## Commit ${GITHUB_SHA:0:7}${GITHUB_REF_NAME:+ on $GITHUB_REF_NAME}"
    fi
    echo
    echo "| Step | Result |"
    echo "| --- | --- |"
    echo "| Configure (CMake, preset ci) | $(result "$CONFIGURE" "ok") |"
    echo "| Build: gcc -std=c17 -Wall -Wextra -Werror -pedantic -Wvla | $(result "$BUILD" "no errors, no warnings") |"
    echo "| Tests: the checks in checks/ and your tests in tests/ | $(result "$TESTS" "$tests_text" "$tests_text") |"
    echo "| Sanitizers: AddressSanitizer + UndefinedBehaviorSanitizer | $san |"
    echo

    if [ "$CONFIGURE" = "failure" ]; then
        echo "### CMake could not configure the project"
        echo
        echo "Usually a mistake in CMakeLists.txt, e.g. a .c file listed that doesn't exist."
        echo
        echo '```'
        grep -A 6 -m 1 'CMake Error' "$logs/configure.log" 2>/dev/null
        echo '```'
    fi

    if [ "$BUILD" = "failure" ]; then
        echo "### The code does not compile"
        echo
        echo "The first error (a warning counts as an error: -Werror). Fix it first:"
        echo "the errors after it are often caused by this one."
        echo
        echo '```'
        grep -E -m 1 -A 8 'error:|undefined reference' "$build_log" 2>/dev/null
        echo '```'
    fi

    if [ "$TESTS" = "failure" ]; then
        echo "### Failed tests"
        echo
        echo '```'
        sed -n '/The following tests FAILED:/,/Errors while running CTest/p' "$ctest_log" | grep -v 'Errors while running CTest'
        echo '```'
        problems=$(grep -E -A 2 '^FAILED: ' "$ctest_log" | grep -v '^--$' | head -n 30)
        if [ -n "$problems" ]; then
            echo
            echo "What the checks say:"
            echo
            echo '```'
            echo "$problems"
            echo '```'
        fi
        asserts=$(grep -E 'Assertion .*failed|Assertion failed' "$ctest_log" | head -n 5)
        if [ -n "$asserts" ]; then
            echo
            echo "Failed asserts (the condition, the file and the line):"
            echo
            echo '```'
            echo "$asserts"
            echo '```'
        fi
    fi

    if [ -n "$(sanitizer_lines)" ]; then
        echo "### What the sanitizer reported"
        echo
        echo "The first line says what happened; the first \"#0 ... in <function> <file>:<line>\""
        echo "in your src/ or tests/ says where. The whole report is in the \"Tests (ctest)\" step's log."
        echo
        echo '```'
        sanitizer_lines
        echo '```'
    fi
} > "$tmp"

cat "$tmp" >> "$out"
if [ "$GITHUB_ACTIONS" = "true" ]; then
    # Lines of the summary come from the build and test output, so workflow
    # commands are switched off while it is printed.
    token="summary-$RANDOM$RANDOM$RANDOM"
    echo "::group::programuoki summary"
    echo "::stop-commands::$token"
    cat "$tmp"
    echo "::$token::"
    echo "::endgroup::"
fi
rm -f "$tmp"
