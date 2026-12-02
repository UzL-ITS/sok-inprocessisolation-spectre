#!/bin/bash

# Measures the ERIM transitions with and without execution prevention.
# Usage: ./micro_bench.sh [SIZE] [CPU]
#   SIZE: number of pages protected by execution prevention (default: 4096)
#   CPU:  CPU core to pin the benchmark to (default: 1)
SIZE=${1:-4096}
CPU=${2:-1}
OUT=context_switch_meas_${SIZE}.txt
N=100  # number of executions

cd "$(dirname "$0")" || exit 1

# rebuild
{ make clean && make EXEC_PREV=1 SCENARIO=3 BENCHMARK_SIZE="$SIZE"; } || { echo "ERROR: building micro_bench failed" >&2; exit 1; }

# clear output file
echo "" > "$OUT"

echo "Running..."
for i in $(seq 1 $N); do
    taskset -c "$CPU" ./micro_bench >> "$OUT" 2>&1 || { echo "ERROR: run $i of micro_bench failed, see $OUT" >&2; exit 1; }
done
