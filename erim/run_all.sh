#!/bin/bash

# Runs all ERIM PoCs and benchmarks and collects the results into CSV files.
# Usage: ./run_all.sh [CPU]  (CPU core to pin the experiments to, default: 1)
CPU=${1:-1}

cd "$(dirname "$0")" || exit 1

./run_pht.sh "$CPU" || exit 1
./run_btb.sh "$CPU" || exit 1
./run_rsb.sh "$CPU" || exit 1
./run_stl.sh "$CPU" || exit 1

./micro_bench.sh 64 "$CPU" || exit 1
./micro_bench.sh 4096 "$CPU" || exit 1

python3 parse_evaluation.py || exit 1
python3 make_leakage_matrix.py
