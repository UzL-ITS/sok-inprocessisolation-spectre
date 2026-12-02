# Reference Results

Raw output of the ERIM evaluation (`run_all.sh`) of this version of the artifact on the ERIM/SGX machine of the paper (Intel Xeon Silver 4309Y, Ice Lake, microcode `0xd0003e7`, Ubuntu 24.04, see the [top-level README](../../../README.md#erim-and-sgx)), measured on 2026-12-02:

* `leaks_pht.txt`, `leaks_btb.txt`, `leaks_rsb.txt`, `leaks_stl.txt`: the raw output of `run_pht.sh`, `run_btb.sh`, `run_rsb.sh`, and `run_stl.sh`, in the format described in the [ERIM README](../../README.md#pocs). Each line is one execution of the PoC: scenario, number of attempts, and number of correctly leaked secret bytes (`<--` marks leakage).
* `leakage.csv`: the leakage per variant and configuration, produced from these files by `parse_evaluation.py`. `score` is the number of executions (out of `total`) with leakage.
* `leakage_matrix.csv`: the leakage flags as a matrix, produced by `make_leakage_matrix.py`.

Every PoC leaks in all 10 executions of the baseline without isolation (`Plain`), and the leakage matrix is identical to the ERIM part of Table 4 of the paper.

For Spectre-RSB, the PoC targets 20 bytes (19 secret characters and the string terminator) and gives up on a byte after 5,002 failed attempts, so `100040` means that no byte was found. In the `Plain` and STB rows (`5002, 18`), every secret character leaked at the first attempt; only the terminator, which is never scored, timed out. The paper's original run with the evaluated version of the artifact gave the same STB rows (`3, 5002, 18` in all 10 executions).

To compare with your own run, re-parse these files with `python3 parse_evaluation.py --dir results/paper --leakage-csv <file> --performance-csv <file>`.
