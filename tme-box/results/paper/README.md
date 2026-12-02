# Reference Results

`leakage.csv` contains the leakage results of our TME-Box evaluation (`make`, i.e., `build.sh` in Docker) on the TME-Box machine described in the [top-level README](../../../README.md#tme-box), as produced by `parse_evaluation.py`. `score` is the number of attempts with a correctly leaked byte, `total` the number of attempts. The `Plain` rows are the baseline without TME-Box; the other rows correspond to the TME-Box part of Table 4 of the paper, which `leakage_matrix.csv` (produced by `make_leakage_matrix.py`) shows as a matrix. The rows with `Return` are the additional Spectre-RSB variants that enter the transient path via `ret` and are not part of the table (see the [TME-Box README](../../README.md#pocs)).

The PoCs of this version of the artifact differ from the evaluated one only in comments, so these results also apply to this version.
