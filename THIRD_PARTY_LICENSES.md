# Third-Party Licenses

Our own code is licensed under the MIT License ([LICENSE](LICENSE)). Parts of the PoCs are derived from the third-party code listed below, which keeps its original license. [PROVENANCE.md](PROVENANCE.md) describes which files are derived from which upstream code and how we modified them; every derived file names its origin in a header comment.

The upstream TME-Box code in `tme-box/TME-MK-Fine-Grained-Encryption-Integrity/` keeps its own license. The TME-Box PoCs `spectre_pht.c`, `spectre_stl.c`, and `cacheutils.h` in that folder are also derived from transientfail; see [its THIRD_PARTY_LICENSES.md](tme-box/TME-MK-Fine-Grained-Encryption-Integrity/THIRD_PARTY_LICENSES.md) and the [TME-Box README](tme-box/README.md#provenance).

## transientfail

* Source: <https://github.com/isec-tugraz/transientfail>, commit `43947508d8ba9ffc3066ae6781174de8ac5c6de1`
* Used in: `erim/test_application_pht.c`, `erim/test_application_btb.cpp`, `erim/test_application_stl.c`, `erim/libcache/`, `sgx/*/Spectre_PHT_*`, `sgx/*/Spectre_RSB_Scenario_{1,2}`, `sgx/**/libcache/`
* Altered source versions: all of the files above are modified versions of the original software (see [PROVENANCE.md](PROVENANCE.md)), except the unchanged `libcache/cache.h` and `libcache/Makefile`.

```
zlib License

(C) 2020 Graz University of Technology

This software is provided 'as-is', without any express or implied
warranty.  In no event will the authors be held liable for any damages
arising from the use of this software.

Permission is granted to anyone to use this software for any purpose,
including commercial applications, and to alter it and redistribute it
freely, subject to the following restrictions:

1. The origin of this software must not be misrepresented; you must not
   claim that you wrote the original software. If you use this software
   in a product, an acknowledgment in the product documentation would be
   appreciated but is not required.
2. Altered source versions must be plainly marked as such, and must not be
   misrepresented as being the original software.
3. This notice may not be removed or altered from any source distribution. 
```

## Google SafeSide

* Source: <https://github.com/google/safeside>, commit `31dca2da9e111e501dc996bb0f90fe3765fec06a`
* Used in: `erim/test_application_btb.cpp`, `erim/test_application_ret2spec.c`, `sgx/*/Spectre_RSB_*`

```
BSD 3-Clause License

Copyright (c) 2020, Google LLC
All rights reserved.

Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions are met:

1. Redistributions of source code must retain the above copyright notice, this
   list of conditions and the following disclaimer.

2. Redistributions in binary form must reproduce the above copyright notice,
   this list of conditions and the following disclaimer in the documentation
   and/or other materials provided with the distribution.

3. Neither the name of the copyright holder nor the names of its
   contributors may be used to endorse or promote products derived from
   this software without specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE
FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR
SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
```

## Intel SGX SDK (SampleEnclave)

* Source: <https://github.com/intel/linux-sgx>, `SampleCode/SampleEnclave`
* Used in: the project structure of every experiment in `sgx/` (`Makefile`, `App/App.{cpp,h}`, `Enclave/Enclave.{cpp,h,edl,lds,config.xml}`)

```
Copyright (C) 2011-2021 Intel Corporation. All rights reserved.

Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions
are met:

  * Redistributions of source code must retain the above copyright
    notice, this list of conditions and the following disclaimer.
  * Redistributions in binary form must reproduce the above copyright
    notice, this list of conditions and the following disclaimer in
    the documentation and/or other materials provided with the
    distribution.
  * Neither the name of Intel Corporation nor the names of its
    contributors may be used to endorse or promote products derived
    from this software without specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
"AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR
A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT
OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL,
SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT
LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,
DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY
THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
(INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
```

## ERIM

* Source: <https://github.com/vahldiek/erim>, commit `7232f4762c5ff51035116f9664ec6e7af3b236af`
* Authors: Anjo Vahldiek-Oberwagner, Eslam Elnikety, Nuno O. Duarte, Michael Sammler, Peter Druschel, and Deepak Garg
* License: Creative Commons Attribution 4.0 International (CC BY 4.0), <https://creativecommons.org/licenses/by/4.0/>
* Used in: `erim/test_application_pht.c` (the helper functions `erim_pkru_failure`, `set_var`, `read_var`, `set_var_mon` and `read_var_mon`, taken unchanged from `src/erim/testinlined/test_application.c`). The ERIM library itself is not part of this repository; `erim/makefile` clones it.
