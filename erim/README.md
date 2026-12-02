# ERIM Artifact
This directory contains the artifact for all experiments conducted for ERIM.

## Requirements
* An x86-64 CPU with memory protection keys (PKU). Check with `grep -m1 -o pku /proc/cpuinfo`.
* Linux 4.9 or newer (protection-key system calls).
* `git`, `make`, `gcc` and `g++`, `taskset` (util-linux), and `python3` (for the result scripts). Tested with GCC 13.3 (Ubuntu 24.04) and GCC 16.2, which, like all versions since GCC 14, treats incompatible pointer and integer conversions as errors.
* No root privileges, except for the optional IBPB experiment (see [IBPB for Spectre-BTB](#ibpb-for-spectre-btb)).

## Setup
Run `make` in this folder:
```bash
make
```
If [ERIM](https://github.com/vahldiek/erim) is not present in `./erim`, the Makefile clones it automatically. It then builds the required ERIM libraries and compiles our programs.

If you already have ERIM cloned somewhere else, point the Makefile to it:
```bash
make ERIM_DIR=/path/to/erim
```
You can test if ERIM works on your machine by running `make` in `erim/src/erim/testinlined`.

Use `make clean` to remove our binaries and `make distclean` to additionally clean the ERIM build output.

## Running everything
`run_all.sh` runs all PoCs and the benchmark (64 and 4096 pages) and then collects the results into CSV files. Like the other scripts, it takes the CPU core as the first argument (default: 1):
```bash
./run_all.sh      # runs on core 1
./run_all.sh 3    # runs on core 3
```
This produces:
* `leakage.csv`: one row per variant and configuration. `score` is the number of runs with leakage, `total` the number of runs, and `leakage` is 1 if any run leaked. The `Plain` rows are the baseline without isolation (see [PoCs](#pocs)).
* `leakage_matrix.csv`: the leakage flags as a matrix (configurations × variants), in the same format as for TME-Box. Configurations not measured for ERIM (TCA + Serialization) are marked with `-`.
* `performance.csv`: mean, standard deviation and five-number summary (in cycles) per switch type and page count.

The CSV files can also be regenerated from existing result files with `python3 parse_evaluation.py` followed by `python3 make_leakage_matrix.py`. `parse_evaluation.py` prints a warning if a PoC does not leak in the `Plain` baseline, and it exits with an error if a configuration has no results.

All scripts stop with an `ERROR` message at the first failing build or run, so a failed configuration cannot show up as "no leakage".

## PoCs
Each Spectre variant has its own run script:

| Script       | Attack           | Output file      |
|--------------|------------------|------------------|
| `run_pht.sh` | Spectre-PHT      | `leaks_pht.txt`  |
| `run_btb.sh` | Spectre-BTB      | `leaks_btb.txt`  |
| `run_rsb.sh` | Spectre-RSB      | `leaks_rsb.txt`  |
| `run_stl.sh` | Spectre-STL      | `leaks_stl.txt`  |

The scripts pin the PoC to a CPU core with `taskset`. The core can be passed as the first argument and defaults to core 1:
```bash
./run_pht.sh      # runs on core 1
./run_pht.sh 3    # runs on core 3
```

All four call `run_poc.sh`, which rebuilds and runs the PoC 10 times in each of five configurations. The configurations are separated by an empty line and a header in the output file:

| Header | Build | Description |
|--------|-------|-------------|
| `Plain: Should leak!` | `SCENARIO=0` | Baseline without any isolation: ERIM is not initialized, the secret is allocated with `malloc`, and all domain switches are no-ops. The PoC has to leak here; otherwise its other results are not meaningful on this machine. |
| `SCCA: Should not leak` | `SCENARIO=1` | Scenario class 1 |
| `TCA: Should not leak` | `SCENARIO=2` | Scenario class 2 |
| `STB: Should leak!` | `SCENARIO=3` | Scenario class 3 |
| `STB + exec prev: Should not leak` | `SCENARIO=3 EXEC_PREV=1` | Scenario class 3 with execution prevention |

Each line contains three numbers per program execution:
1. Scenario
2. Number of iterations the Spectre primitive was used
3. Number of leaked symbols

Lines with leakage are marked with `<--`. A configuration without leakage should show 0 leaked symbols over all runs.

[PROVENANCE.md](../PROVENANCE.md) describes which upstream PoCs the ERIM PoCs are based on and how we changed them.

### Reference results
[`results/paper/`](results/paper/) contains the raw results of the ERIM evaluation on the machine of the paper, measured with this version of the artifact, for comparison, and [`results/fixed-benchmarks/`](results/fixed-benchmarks/) the transition costs measured with the fixed benchmark on the same machine.

### IBPB for Spectre-BTB
Testing IBPB for Spectre-BTB requires a change in our ERIM wrapper header `spex.h`: in `switchU` and `switchT`, comment in the `write_msr` call and comment out the `mprotect` call. Then Scenario 3 should also show no leakage. `write_msr` issues IBPB on the core the PoC runs on by writing `/dev/cpu/<core>/msr`, which requires root privileges and the `msr` kernel module (`sudo modprobe msr`). Run the PoC with `sudo` in this case, e.g. `sudo taskset -c 1 ./test_application_btb`.

## Benchmark
Run `micro_bench.sh` to measure the ERIM switches, both for plain ERIM and for ERIM extended with execution prevention. The first argument is the number of pages protected by execution prevention (default: 4096), the second the CPU core (default: 1). The results are written to `context_switch_meas_<SIZE>.txt`:
```bash
./micro_bench.sh          # 4096 pages on core 1 -> context_switch_meas_4096.txt
./micro_bench.sh 64 3     # 64 pages on core 3   -> context_switch_meas_64.txt
```
The size can also be set directly when building: `make BENCHMARK_SIZE=64`.

With execution prevention, every switch calls `mprotect` on the protected region: `ERIM+exec:U->T` makes it non-executable, `ERIM+exec:T->U` executable again. The region is populated (every page is written once) and backed by 4 KiB pages, like regular code; with transparent huge pages, `mprotect` would only update a few page-directory entries. A failing `mprotect` aborts the benchmark.

> **Note:** Earlier versions of `micro_bench.c` passed the size of the region instead of its end address to `setupTAndU`, so every `mprotect` failed with `ENOMEM` and the `ERIM+exec` timings only measured a failing system call, independent of the number of pages. The `ERIM+` values in Figure 3 of the submitted paper were measured with that version. With the fix, the cost of `mprotect` grows with the number of protected pages: on the Ice Lake machine of the paper, the median `ERIM+exec` switch takes 4,204 (`U->T`) and 3,536 cycles (`T->U`) for 64 pages and 160,010 and 134,748 cycles for 4096 pages (see [`results/fixed-benchmarks/`](results/fixed-benchmarks/)). The leakage experiments were not affected: their `mprotect` calls protect a single page and succeeded.
