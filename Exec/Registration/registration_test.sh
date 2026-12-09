#!/usr/bin/env bash
#
# registration_test.sh MODE DECK FCOMPARE -- LAUNCH...
#
# The CTests of this case (see README.md). LAUNCH is the command that runs erf_exec
# (for example "mpiexec -n 2 /path/erf_exec"); MODE is one of
#
#   run             the deck as it is; checks the model's log lines and checkpoint record
#   no_effect       the deck without its erf.structures.model line; its plt00008 must be
#                   identical to the one "run" wrote, also when it restarts from the
#                   chk00004 "run" wrote (a checkpoint that holds the model's record)
#   restart_parity  restart from the chk00004 "run" wrote; plt00008 must be identical
#   restart_abort   restarts that must stop: no vent/Header, a Header of another version,
#                   one with another number of units, and ones that are not a record (another
#                   title, a misspelt key, a missing value, an empty file)
#
# "run" writes into ./run; the other modes read it (CTest fixture VentRegistrationRun) and write
# into a folder of their own. fcompare without tolerances fails on any difference.

set -eu -o pipefail

if [ "$#" -lt 5 ] || [ "$4" != "--" ]; then
    echo "usage: $0 MODE DECK FCOMPARE -- LAUNCH..." >&2
    exit 2
fi
mode=$1
deck=$2
fcompare=$3
shift 4

need_line() {
    # need_line FILE TEXT: FILE must hold a line equal to TEXT
    if ! grep -qxF -- "$2" "$1"; then
        echo "FAIL: $1 has no line '$2'" >&2
        echo "---- $1 (VENT lines) ----" >&2
        grep -F "VENT" "$1" >&2 || true
        exit 1
    fi
}

need_abort() {
    # need_abort LOG TEXT -- COMMAND...: COMMAND must fail and LOG must then hold TEXT
    local log=$1 text=$2
    shift 3
    if "$@" > "${log}" 2>&1; then
        echo "FAIL: the run did not stop; see ${log}" >&2
        exit 1
    fi
    if ! grep -qF -- "${text}" "${log}"; then
        echo "FAIL: the run stopped without '${text}'" >&2
        tail -n 30 "${log}" >&2
        exit 1
    fi
}

header_ok() {
    # header_ok CHECKPOINT: its vent/Header must be the version-1 record of zero units
    local want
    want=$(printf 'VENT checkpoint\nversion 1\nunits 0')
    if [ ! -f "$1/vent/Header" ] || [ "$(cat "$1/vent/Header")" != "${want}" ]; then
        echo "FAIL: $1/vent/Header is missing or not the version-1 record" >&2
        exit 1
    fi
}

case "${mode}" in
run)
    rm -rf run
    mkdir run
    cd run
    "$@" "${deck}" amrex.call_addr2line=0 > run.log 2>&1 || { tail -n 30 run.log >&2; exit 1; }
    need_line run.log "VENT: structure model vent on level 0, 0 cooler units"
    need_line run.log "VENT: finished at t = 0.0008 after 8 steps of this run"
    header_ok chk00004
    header_ok chk00008
    ;;
no_effect)
    rm -rf no_effect
    mkdir no_effect
    cd no_effect
    grep -v '^erf\.structures\.model' "${deck}" > inputs_no_model
    if grep -q '^[^#]*erf\.structures' inputs_no_model; then
        echo "FAIL: inputs_no_model still selects a structure model" >&2
        exit 1
    fi
    "$@" inputs_no_model amrex.call_addr2line=0 > run.log 2>&1 || { tail -n 30 run.log >&2; exit 1; }
    if grep -qF "VENT: " run.log; then
        echo "FAIL: the reference run still ran the model" >&2
        exit 1
    fi
    "${fcompare}" ../run/plt00008 plt00008
    # the same deck, restarted from a checkpoint written with the model
    mkdir from_model_chk
    cd from_model_chk
    "$@" ../inputs_no_model erf.restart=../../run/chk00004 amrex.call_addr2line=0 > run.log 2>&1 \
        || { tail -n 30 run.log >&2; exit 1; }
    if grep -qF "VENT: " run.log; then
        echo "FAIL: the restarted reference run still ran the model" >&2
        exit 1
    fi
    "${fcompare}" ../../run/plt00008 plt00008
    ;;
restart_parity)
    rm -rf restart_parity
    mkdir restart_parity
    cd restart_parity
    "$@" "${deck}" erf.restart=../run/chk00004 amrex.call_addr2line=0 > run.log 2>&1 \
        || { tail -n 30 run.log >&2; exit 1; }
    need_line run.log "VENT: structure model vent on level 0, 0 cooler units, restarted from ../run/chk00004"
    need_line run.log "VENT: finished at t = 0.0008 after 4 steps of this run"
    "${fcompare}" ../run/plt00008 plt00008
    ;;
restart_abort)
    rm -rf restart_abort
    mkdir restart_abort
    cd restart_abort
    cp -R ../run/chk00004 chk_no_record
    rm -rf chk_no_record/vent
    need_abort no_record.log "holds no state of this model (no chk_no_record/vent/Header)" -- \
        "$@" "${deck}" erf.restart=chk_no_record amrex.call_addr2line=0
    cp -R ../run/chk00004 chk_version
    printf 'VENT checkpoint\nversion 2\nunits 0\n' > chk_version/vent/Header
    need_abort version.log "chk_version/vent/Header has version 2; this executable reads version 1" -- \
        "$@" "${deck}" erf.restart=chk_version amrex.call_addr2line=0
    cp -R ../run/chk00004 chk_units
    printf 'VENT checkpoint\nversion 1\nunits 3\n' > chk_units/vent/Header
    need_abort units.log "chk_units/vent/Header holds 3 cooler units; this run has 0" -- \
        "$@" "${deck}" erf.restart=chk_units amrex.call_addr2line=0
    cp -R ../run/chk00004 chk_title
    printf 'Another checkpoint\nversion 1\nunits 0\n' > chk_title/vent/Header
    need_abort title.log "cannot read chk_title/vent/Header" -- \
        "$@" "${deck}" erf.restart=chk_title amrex.call_addr2line=0
    cp -R ../run/chk00004 chk_key
    printf 'VENT checkpoint\nrevision 1\nunits 0\n' > chk_key/vent/Header
    need_abort key.log "cannot read chk_key/vent/Header" -- \
        "$@" "${deck}" erf.restart=chk_key amrex.call_addr2line=0
    cp -R ../run/chk00004 chk_no_value
    printf 'VENT checkpoint\nversion 1\nunits\n' > chk_no_value/vent/Header
    need_abort no_value.log "cannot read chk_no_value/vent/Header" -- \
        "$@" "${deck}" erf.restart=chk_no_value amrex.call_addr2line=0
    cp -R ../run/chk00004 chk_empty
    : > chk_empty/vent/Header
    need_abort empty.log "cannot read chk_empty/vent/Header" -- \
        "$@" "${deck}" erf.restart=chk_empty amrex.call_addr2line=0
    ;;
*)
    echo "$0: unknown MODE '${mode}'" >&2
    exit 2
    ;;
esac
echo "PASS: ${mode}"
