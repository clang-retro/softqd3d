#!/bin/sh
# test.sh - build softqd3d for PowerPC, link tests/classic/qd3dtest.cpp
# and run it in the PowerPC simulator of the sysroot (tools/simppc.py),
# over the fake OpenGL of the sysroot (tools/fakegl.py).
#
# Usage: Development/Projects/Classic/test.sh SYSROOT OUT
#
# The simulator needs the unicorn Python package. Without it, the script
# only links the test. Refer to docs/build.md.
set -e
if [ $# -ne 2 ]; then
  echo "usage: $0 SYSROOT OUT" >&2
  exit 2
fi
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=$(cd "$HERE/../../.." && pwd)
SYSROOT=$(cd "$1" && pwd)
CLANG=${CLANG:-clang}
LIB=${LIB:-$SYSROOT/lib}
export CLANG LIB
"$HERE/build.sh" "$SYSROOT" "$2"
OUT=$(cd "$2" && pwd)
python3 "$SYSROOT/tools/macapp.py" --cpu ppc --lib "$LIB" \
  -o "$OUT/qd3dtest-ppc.bin" -- -Wall -Werror -Wno-pragma-pack \
  -I"$OUT/include" "$SRC/tests/classic/qd3dtest.cpp" "$OUT/ppc/libsoftqd3d.a"
if ! python3 -c "import unicorn" 2>/dev/null; then
  echo "qd3dtest: linked (install unicorn to run it)"
  exit 0
fi
python3 "$SYSROOT/tools/simppc.py" --files "$OUT/qd3dtest-ppc.bin" >"$OUT/sim.txt" || {
  cat "$OUT/sim.txt"; exit 1; }
if grep -q FAILED "$OUT/sim.txt" || ! grep -q "^all ok" "$OUT/sim.txt"; then
  cat "$OUT/sim.txt"; exit 1
fi
echo "qd3dtest on PowerPC: ok"
