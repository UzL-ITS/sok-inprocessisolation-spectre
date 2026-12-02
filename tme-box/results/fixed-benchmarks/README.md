# Transition Costs with the Fixed Benchmark

`performance.csv` contains the TME-Box transition costs (cycles of the time-stamp counter: number of retained samples, mean, standard deviation, and five-number summary) measured on 2026-12-02 on the TME-Box machine described in the [top-level README](../../../README.md#tme-box) with the fixed `benchmarking.c` of this version of the artifact, run through `build.sh` with the core clock fixed (Turbo Boost disabled, `performance` governor) on `PINNED_CORE`.

The `TME-Box-ExecPrev` values replace those in Figure 3 of the submitted paper, which were measured with a benchmark that protected pages that had never been touched (see the [TME-Box README](../../README.md#benchmark) and the [top-level README](../../../README.md#transition-overhead)).
