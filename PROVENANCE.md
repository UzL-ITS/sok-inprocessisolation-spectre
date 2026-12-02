# Provenance of the Proof-of-Concept Code

The Spectre PoCs of this artifact are derived from publicly available PoCs. This file lists, for every PoC, the upstream code it is based on and how we changed it. The licenses of the upstream code are reproduced in [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md); every derived source file names its origin in a header comment.

## Upstream code

| Name | Repository | Commit | License |
| --- | --- | --- | --- |
| transientfail [CBS+19] | <https://github.com/isec-tugraz/transientfail> | [`43947508`](https://github.com/isec-tugraz/transientfail/tree/43947508d8ba9ffc3066ae6781174de8ac5c6de1) | zlib |
| Google SafeSide [Goo21] | <https://github.com/google/safeside> | [`31dca2d`](https://github.com/google/safeside/tree/31dca2da9e111e501dc996bb0f90fe3765fec06a) | BSD 3-Clause |
| ERIM | <https://github.com/vahldiek/erim> | [`7232f47`](https://github.com/vahldiek/erim/tree/7232f4762c5ff51035116f9664ec6e7af3b236af) | CC BY 4.0 |
| Intel SGX SDK, SampleEnclave | <https://github.com/intel/linux-sgx> (`SampleCode/SampleEnclave`) | — | BSD 3-Clause |

transientfail and SafeSide are the current versions of their repositories. Note that transientfail's PoCs include `libcache/cacheutils.h`, which only exists after `make -C pocs/libcache`, and that its top-level Makefile also builds the Meltdown PoCs and kernel modules, which fails on Linux newer than 5.7 ([issue #17](https://github.com/isec-tugraz/transientfail/issues/17)). To run a single upstream PoC, build `pocs/libcache` first and then run `make` in the PoC's directory.

## ERIM (`erim/`)

All ERIM PoCs share the following changes, which only add the isolation:

* `create_secret()` initializes ERIM (`erim_init`, `erim_memScan`) and allocates the secret with `erim_malloc` in the trusted domain. With `SCENARIO=0` (no isolation, the baseline), the secret is allocated with `malloc` and all domain switches are no-ops (see `spex.h`).
* Depending on `SCENARIO`, the PoC switches between the domains (`Switch_T`, `Switch_U`) so that the attack primitives run in the domains of the scenario class (SCCA, TCA, STB).
* For STB, the code that the victim executes speculatively is placed on its own page (`__attribute__((aligned(4096)))`, followed by the padding function `offset_further_code`), so that `EXEC_PREV=1` can make it non-executable with `mprotect` (`spex.h`).
* The attack loop is bounded, and the PoC prints one line `scenario, attempts, leaked bytes` per execution instead of running until the whole secret has leaked.

The variant-specific changes:

| File | Based on | Changes for the PoC itself (also present in the baseline) |
| --- | --- | --- |
| `test_application_pht.c` | transientfail `pocs/spectre/PHT/sa_ip/main.c`; the helpers `erim_pkru_failure`, `set_var`, `read_var`, `set_var_mon` and `read_var_mon` come from ERIM's `src/erim/testinlined/test_application.c` | The secret has its own allocation instead of following the public data in one array, so the out-of-bounds index is `j - (public - secret)`. As this offset can be negative, the bounds check also compares against a flushed lower bound (`x >= zero`). Access and transmit are split (`c = data[x]; cache_encode(c);`) so that a transition can be placed between them. Mistraining uses 100 instead of 10 calls. At most 50,000 attempts. For STB, the transmit is called through a function pointer (`dummy_func` during training, `func` for the attack). |
| `test_application_btb.cpp` | transientfail `pocs/spectre/BTB/sa_ip/main.cpp` (speculative type confusion with `Animal`, `Bird`, `Fish`) and SafeSide `demos/spectre_v1_btb_sa.cc` | The virtual function takes SafeSide's interface `move(index, read_from_private_data)` with SafeSide's branchless `GetDataPtr`. The leaked secret is a separate buffer instead of a member of `Bird`. The transmit is moved out of the virtual function into `move_animal`. Mistraining uses 1,024 calls (SafeSide's `kAccessorArrayLength`). At most 50,000 attempts; only hits on the secret letter count. |
| `test_application_ret2spec.c` | SafeSide `demos/ret2spec_sa.cc`, `demos/ret2spec_common.cc`, `demos/utils.cc` | Ported from C++ to C (fixed-size stack-mark array instead of `std::vector`). SafeSide's side channel is replaced with transientfail's Flush+Reload (`libcache`). The dead code is a separate, page-aligned function. Recursion depth 128 instead of 64. Per secret byte, the first hit on an uppercase letter is taken, with at most 5,000 tries. |
| `test_application_stl.c` | transientfail `pocs/spectre/STL/main.c` | The bypassed store overwrites a pointer (public → secret) instead of the secret itself, and its address is delayed by a chain of divisions by flushed values. Separate allocations for secret and public data. At most 50,000 attempts. For STB, the transmit is called through a function pointer and skips the architectural value. |
| `libcache/` | transientfail `pocs/libcache` | `cache.h` and `Makefile` unchanged. `cache.c`: the progress output in `cache_decode_pretty()` is disabled. `cacheutils.h` is generated from both by `make`. |
| `spex.h`, `micro_bench.c`, scripts | — | Written for this artifact (`micro_bench.c` uses the ERIM API). |

## SGX (`sgx/`)

Every experiment is an SGX SDK project whose structure (`Makefile`, `App/App.{cpp,h}`, `Enclave/Enclave.{cpp,h,edl,lds,config.xml}`) is based on the SampleEnclave of the Intel SGX SDK. The Spectre attacks are split between host app and enclave according to the scenario (see [sgx/README.md](sgx/README.md)); in the `TESTING` variant, the whole attack runs in one domain.

| Experiments | Based on | Changes |
| --- | --- | --- |
| `Spectre_PHT_Scenario_{1,2,3}` | The ERIM PHT PoC above (transientfail `pocs/spectre/PHT/sa_ip/main.c`) | The length and the lower bound of the bounds check are read through flushed arrays (`slow_len`, `slow_zero`). Mistraining cycles through the valid indices. Every attempt is scored individually; the number of attempts per scenario is listed in the [README](README.md#experiment-repetitions). |
| `Spectre_BTB_Scenario_{1,2}` | — | Written for this artifact: an indirect call through a mistrained branch with a slowly computed target (`speculate()`). |
| `Spectre_RSB_Scenario_{1,2}` | Ideas from SafeSide `UnwindStackAndSlowlyReturnTo()` (`demos/instr.cc`) and transientfail `pocs/spectre/RSB/sa_oop/main.c` | Written for this artifact: `slow_return()` unwinds the stack to a target return address, like SafeSide's function, and then delays the return with a chain of divisions. The call structure (`call_start`) follows transientfail's PoC. |
| `Spectre_RSB_Scenario_3` | The ERIM ret2spec PoC above (SafeSide `demos/ret2spec_sa.cc`) | Split between host app and enclave via ecalls/ocalls. |
| `MeasureBench` | — | Written for this artifact: times ecalls and ocalls with `rdtsc`. |
| `*/libcache/` | transientfail `pocs/libcache` | `cache.c`, `cache.h` and `Makefile` unchanged. `cacheutils.h` is modified to build inside an enclave: the perf-counter code, the signal-based exception handling (`try_start`/`try_end`) and `cpuid` are commented out, and a few casts are added. |

## TME-Box (`tme-box/`)

The provenance of the TME-Box PoCs is described in [tme-box/README.md](tme-box/README.md#provenance). The upstream TME-Box code in `tme-box/TME-MK-Fine-Grained-Encryption-Integrity/` keeps its own license.
