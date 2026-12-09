#!/usr/bin/env bash
#
# run_unit_tests.sh BIN [CMAKE_FILE]
#
# Runs VENT's unit tests in the erf_unit_tests binary BIN.
#
# VENT's suites are read from the test files that CMAKE_FILE (default
# Coolers/ERFStructureModel.cmake) builds into erf_unit_tests, so a new VENT test file or suite
# is run without editing this script.
#
# Before running, it lists the tests the filter selects and fails if any VENT suite is missing:
# googletest exits 0 when a filter selects nothing, so a VENT test file that stops being linked
# into erf_unit_tests would otherwise pass unnoticed.

set -eu -o pipefail

if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
    echo "usage: $0 BIN [CMAKE_FILE]" >&2
    exit 2
fi
bin=$1
cmake_file=${2:-Coolers/ERFStructureModel.cmake}
vent_src=$(dirname "${cmake_file}")/Tests/Unit

suites_in() {
    # TEST(Suite, Name), TEST (Suite, Name) and TEST_F(Suite, Name), one suite per line
    grep -hoE '^[[:space:]]*TEST(_F)?[[:space:]]*\([[:space:]]*[A-Za-z_][A-Za-z0-9_]*' "$@" \
        | sed -E 's/.*\([[:space:]]*//' | sort -u
}

vent_files=$(grep -oE '\$\{_dir\}/VENT_GTest[A-Za-z0-9_]+\.cpp' "${cmake_file}" \
    | sed "s|^\${_dir}|${vent_src}|" | sort -u)
if [ -z "${vent_files}" ]; then
    echo "::error::No unit-test files found in ${cmake_file}"
    exit 1
fi
# shellcheck disable=SC2086  # one file name per word
vent_suites=$(suites_in ${vent_files})
if [ -z "${vent_suites}" ]; then
    echo "::error::No unit-test suites found in the files ${cmake_file} lists"
    exit 1
fi

filter=$(printf '%s\n' "${vent_suites}" | sed '/^$/d' | sort -u | sed 's/$/.*/' | paste -sd: -)
echo "Filter: ${filter}"

# "Suite." lines name the selected suites; strip the CR of a Windows console
listed=$("${bin}" --gtest_list_tests --gtest_filter="${filter}" | tr -d '\r' \
    | sed -nE 's/^([A-Za-z_][A-Za-z0-9_]*)\.$/\1/p' | sort -u)

missing=""
for s in ${vent_suites}; do
    if ! printf '%s\n' "${listed}" | grep -qx "${s}"; then
        missing="${missing} ${s}"
    fi
done
if [ -n "${missing}" ]; then
    echo "::error::VENT unit-test suites not linked into ${bin}:${missing}"
    exit 1
fi
echo "VENT suites found: $(printf '%s\n' "${vent_suites}" | wc -l | tr -d ' ')"

"${bin}" --gtest_filter="${filter}"
