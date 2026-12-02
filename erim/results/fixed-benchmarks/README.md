# Transition Costs with the Fixed Benchmark

`performance.csv` summarizes the ERIM transition benchmark (`micro_bench.sh 64` and `micro_bench.sh 4096`, 100 executions with 10,000 transitions per switch type each) measured on 2026-12-02 on the ERIM/SGX machine of the paper (Intel Xeon Silver 4309Y, Ice Lake, see the [top-level README](../../../README.md#erim-and-sgx)) with the fixed `micro_bench.c` of this version of the artifact. It was produced by `parse_evaluation.py` and contains the mean, standard deviation, and five-number summary (in cycles of the time-stamp counter) per switch type and page count.

The `ERIM+exec` values replace those in Figure 3 of the submitted paper, which were measured with a broken benchmark in which every `mprotect` failed (see the [ERIM README](../../README.md#benchmark)). The ERIM harness does not fix the core clock, so absolute numbers depend on the frequency the core runs at.
