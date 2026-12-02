#!/bin/bash

# Builds and runs one ERIM PoC in all configurations and writes the results to
# leaks_<variant>.txt. Called by run_pht.sh, run_btb.sh, run_rsb.sh and run_stl.sh.
#
# Usage: ./run_poc.sh <variant> <binary> [CPU]  (CPU core to pin the PoC to, default: 1)
#
# Every configuration is rebuilt and executed ITER times. The script stops at the
# first failing build or run, so a missing result can never show up as "no leakage".

VARIANT=$1
BIN=$2
CPU=${3:-1}
ITER=10
OUT=leaks_${VARIANT}.txt

if [ -z "$VARIANT" ] || [ -z "$BIN" ]; then
    echo "Usage: $0 <variant> <binary> [CPU]" >&2
    exit 1
fi

cd "$(dirname "$0")" || exit 1

fail() {
    echo "ERROR: $*" >&2
    echo "ERROR: $*" >> "$OUT"
    exit 1
}

# run_config <header> <make arguments...>
run_config() {
    local header=$1
    shift
    echo "" >> "$OUT"
    echo "$header" >> "$OUT"
    { make clean && make "$@"; } || fail "building $BIN with '$*' failed"
    for ((i = 1; i <= ITER; i++)); do
        taskset -c "$CPU" "./$BIN" >> "$OUT" || fail "run $i of $BIN with '$*' failed"
    done
}

: > "$OUT"
# Baseline without any isolation: the PoC has to leak here
run_config "Plain: Should leak!"              SCENARIO=0
run_config "SCCA: Should not leak"            SCENARIO=1
run_config "TCA: Should not leak"             SCENARIO=2
run_config "STB: Should leak!"                SCENARIO=3
run_config "STB + exec prev: Should not leak" SCENARIO=3 EXEC_PREV=1

cat "$OUT"
