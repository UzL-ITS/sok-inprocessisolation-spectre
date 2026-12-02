# Third-Party Licenses

Besides the TME-Box code of this repository (see [LICENSE](LICENSE)), the Spectre PoCs contain code derived from the following third-party code, which keeps its original license.

## transientfail

* Source: <https://github.com/isec-tugraz/transientfail>, commit `43947508d8ba9ffc3066ae6781174de8ac5c6de1`
* Used in: `spectre_pht.c` (from `pocs/spectre/PHT/sa_ip/main.c`), `spectre_stl.c` (from `pocs/spectre/STL/main.c`), and `cacheutils.h` (generated from `pocs/libcache`). All three are altered versions of the original software; the modified parts are marked in the files.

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
