# Build and test

## Requirements

- clang of clang-retro (`CLANG`, default `clang`). `llvm-ar` must be in
  the same directory.
- The classic Mac OS sysroot of clang-retro, with a C++ library. Get it
  with `get-toolchain.sh -s macos-classic DIR` of clang-retro/toolchain.
  A mac-sdk tree with its libraries is also correct: then set `LIB` to
  the directory of the libraries.
- Python 3. The test also needs the `unicorn` Python package.
- For 68k: softgl (clang-retro/softgl), built for 68k Macs. Refer to
  `docs/mac.md` of softgl. The build gives `libsoftgl.a` and
  `libsoftgl-mac.a`.

## Build the library

```sh
CLANG=/path/to/clang Development/Projects/Classic/build.sh SYSROOT OUT [ppc|68k]
```

The third argument selects the CPU. The default is `ppc`.

The script compiles the files of `Development/Projects/Classic/files.txt`
as C++98. For 68k, it also compiles the files of `files-68k.txt`, with
`-mcmodel=large`. `files.txt` is the file list of the "Classic ShLib Release" target of
the CodeWarrior project of Quesa, without two files (see below).
CodeWarrior also compiled these `.c` files as C++. The script writes:

| File | Contents |
| --- | --- |
| `OUT/ppc/libsoftqd3d.a` | The library for PowerPC |
| `OUT/m68k/libsoftqd3d.a` | The library for 68k |
| `OUT/include/Quesa*.h` | The headers |
| `OUT/include/QD3D*.h` | The QuickDraw 3D names of the headers. Each one includes its `Quesa*.h` header. |

The script does not change the source tree. `STDLIB=libstdc++` selects
libstdc++; the default is the default of `macapp.py`. Link the program
with the same C++ library.

These files of the CodeWarrior target are not compiled:

- `E3MacMemory.c`: it needs the MSL library of CodeWarrior. The library
  uses the memory calls of the C library.
- `E3MacCFMStackCrawl.c`: it is CodeWarrior assembler, for debug builds
  only.

## Link a program

```sh
CLANG=/path/to/clang python3 SYSROOT/tools/macapp.py --cpu ppc -o App.bin \
  -- -IOUT/include app.cpp OUT/ppc/libsoftqd3d.a
```

The program imports `OpenGLLibrary` and `OpenGLUtility`. It needs Apple
OpenGL 1.1 or later (Mac OS 8.6 to 9.2.2).

For 68k, compile with `-mcmodel=large` and put the two softgl libraries
after the library, `libsoftgl-mac.a` first:

```sh
CLANG=/path/to/clang python3 SYSROOT/tools/macapp.py --cpu 68k --large -o App.bin \
  -- -mcmodel=large -IOUT/include app.cpp OUT/m68k/libsoftqd3d.a \
  SOFTGL/libsoftgl-mac.a SOFTGL/libsoftgl.a
```

The 68k program draws with softgl. It does not need Apple OpenGL. It
operates on a 68000 without an FPU. With 32-Bit QuickDraw, softgl copies
32-bit pixels to the window. Without it, softgl copies a dithered black
and white image. The test operates in a 4 MB partition.

## Test

```sh
CLANG=/path/to/clang Development/Projects/Classic/test.sh SYSROOT OUT
CLANG=/path/to/clang SOFTGL=/path/to/softgl/build \
  Development/Projects/Classic/test.sh SYSROOT OUT 68k
```

The script builds the library and links `tests/classic/qd3dtest.cpp`.
The test starts the library, makes a box, gets its bounds through a
view, renders it into a pixmap and checks the clear color.

- PowerPC: the test runs in the PowerPC simulator of the sysroot
  (`tools/simppc.py`). The simulator gives a fake OpenGL
  (`tools/fakegl.py`).
- 68k: the test runs in the 68k simulator of the sysroot
  (`tools/sim68k.py`), as a 68000 and as a 68020. softgl draws.

Without `unicorn`, the script only links the test.

The CI (`.github/workflows/ci.yml`) runs the test with the nightly
toolchain and sysroot.
