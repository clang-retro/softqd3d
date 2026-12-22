#!/bin/sh
# build.sh - build softqd3d (QuickDraw 3D over OpenGL) for the classic
# Mac OS with clang-retro, for PowerPC or for 68k.
#
# Usage: Development/Projects/Classic/build.sh SYSROOT OUT [ppc|68k]
#
# SYSROOT is the classic Mac OS sysroot of clang-retro/mac-sdk (the
# macos-classic sysroot of the clang-retro toolchain, or a mac-sdk tree
# with its libraries built). It must have a C++ library. OUT is the
# directory for the results:
#   OUT/ppc/libsoftqd3d.a   the library for PowerPC (the default)
#   OUT/m68k/libsoftqd3d.a  the library for 68k (with 68k)
#   OUT/include/            the headers (Quesa*.h, and QD3D*.h names)
# On PowerPC the library draws with Apple OpenGL. On 68k it draws with
# softgl (clang-retro/softgl): link libsoftgl-mac.a and libsoftgl.a
# after it.
# CLANG names the compiler (default: clang). STDLIB selects the C++
# library (libc++ or libstdc++), as macapp.py --stdlib does. Refer to
# docs/build.md.
set -e
if [ $# -lt 2 ] || [ $# -gt 3 ]; then
  echo "usage: $0 SYSROOT OUT [ppc|68k]" >&2
  exit 2
fi
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=$(cd "$HERE/../../.." && pwd)
SYSROOT=$(cd "$1" && pwd)
mkdir -p "$2"
OUT=$(cd "$2" && pwd)
CLANG=${CLANG:-clang}
case "${3:-ppc}" in
  ppc) TARGET=powerpc-apple-macos9; ARCH=ppc; CPUFLAGS="" ;;
  # softqd3d and softgl are larger than the 16-bit references of the
  # 68k: compile with the large code model.
  68k) TARGET=m68k-apple-macos; ARCH=m68k; CPUFLAGS="-mcmodel=large" ;;
  *) echo "build.sh: the CPU is ppc or 68k, not $3" >&2; exit 2 ;;
esac

# The sysroot is either the toolchain's (include/, lib/, tools/) or a
# mac-sdk tree, where the libraries are in a directory of their own
# (LIB, default SYSROOT/lib).
LIB=${LIB:-$SYSROOT/lib}
if [ ! -f "$SYSROOT/tools/macapp.py" ] || [ ! -d "$SYSROOT/include" ]; then
  echo "build.sh: $SYSROOT is not a classic Mac OS sysroot" >&2
  exit 1
fi

# The headers of the C++ library that macapp.py selects, so that the
# library and the program agree.
CXXINC=$(python3 - "$SYSROOT/tools" "$LIB" "$TARGET" "${STDLIB:-}" <<'PY'
import sys
sys.path.insert(0, sys.argv[1])
from macapp import cxx_library
library = cxx_library(sys.argv[2], sys.argv[3], sys.argv[4] or None)
print(" ".join(library.include(sys.argv[3])) if library else "")
PY
)
if [ -z "$CXXINC" ]; then
  echo "build.sh: no C++ library in $LIB" >&2
  exit 1
fi

# Every source directory is on the include path, as in the CodeWarrior
# project, except those of the other platforms.
INC=""
for d in $(cd "$SRC" && find Development/Source -type d |
           grep -v 'Platform/\(Windows\|Unix\|Cocoa\)\|Resources\|Gestalt' |
           sort); do
  INC="$INC -I$SRC/$d"
done
INC="$INC -I$SRC/SDK/Includes/Quesa -I$HERE/compat"

FLAGS="--target=$TARGET $CPUFLAGS -Os -ffunction-sections -fdata-sections
  -x c++ -std=gnu++98 $CXXINC
  -isystem $LIB/include -I$SYSROOT/include -include $HERE/compat/quesa-classic.h
  $INC -w"

WORK=$(mktemp -d "${TMPDIR:-/tmp}/softqd3d.XXXXXX")
trap 'rm -rf "$WORK"' EXIT

# Each line of files.txt is compiled into WORK, in parallel. The
# object's name is the source's path with "_" for "/".
JOBS=$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 2)
export CLANG FLAGS WORK SRC
# files-68k.txt has the files that only the 68k build needs.
LISTS="$HERE/files.txt"
[ "$ARCH" = ppc ] || LISTS="$LISTS $HERE/files-68k.txt"
FILES=$(cat $LISTS | grep -v '^#' | grep .)
echo "$FILES" |
  xargs -P "$JOBS" -n 1 sh -c \
    '$CLANG $FLAGS -c "$SRC/$1" -o "$WORK/$(echo "$1" | tr / _).o"' sh

n=$(echo "$FILES" | grep -c .)
got=$(ls "$WORK" | grep -c '\.o$')
if [ "$got" -ne "$n" ]; then
  echo "build.sh: $got of $n files compiled" >&2
  exit 1
fi

AR=${AR:-$(dirname "$(command -v "$CLANG")")/llvm-ar}
[ -x "$AR" ] || AR=llvm-ar
mkdir -p "$OUT/$ARCH" "$OUT/include"
rm -f "$OUT/$ARCH/libsoftqd3d.a"
"$AR" rcs "$OUT/$ARCH/libsoftqd3d.a" "$WORK"/*.o

# The headers, and the names that QuickDraw 3D programs include.
cp "$SRC/SDK/Includes/Quesa/"*.h "$OUT/include/"
for h in "$OUT/include/"Quesa*.h; do
  b=$(basename "$h" .h)
  q="QD3D${b#Quesa}"
  printf '/* %s.h - the QuickDraw 3D name of %s.h. */\n#include "%s.h"\n' \
    "$q" "$b" "$b" > "$OUT/include/$q.h"
done
echo "softqd3d: $n files, $OUT/$ARCH/libsoftqd3d.a"
