#!/bin/sh
# test.sh - build softqd3d, link tests/classic/qd3dtest.cpp and run it in
# a simulator of the sysroot.
#
# Usage: Development/Projects/Classic/test.sh SYSROOT OUT [ppc|68k]
#
# ppc (the default): the test runs in the PowerPC simulator
# (tools/simppc.py), over the fake OpenGL of the sysroot
# (tools/fakegl.py).
# 68k: the test draws with softgl and runs in the 68k simulator
# (tools/sim68k.py), as a 68000 and as a 68020. SOFTGL names the
# directory that has libsoftgl-mac.a and libsoftgl.a (the build
# directory of clang-retro/softgl for 68k Macs).
#
# The simulators need the unicorn Python package. Without it, the script
# only links the test. Refer to docs/build.md.
set -e
if [ $# -lt 2 ] || [ $# -gt 3 ]; then
  echo "usage: $0 SYSROOT OUT [ppc|68k]" >&2
  exit 2
fi
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=$(cd "$HERE/../../.." && pwd)
SYSROOT=$(cd "$1" && pwd)
CPU=${3:-ppc}
CLANG=${CLANG:-clang}
LIB=${LIB:-$SYSROOT/lib}
export CLANG LIB
"$HERE/build.sh" "$SYSROOT" "$2" "$CPU"
OUT=$(cd "$2" && pwd)
case "$CPU" in
  ppc)
    BIN="$OUT/qd3dtest-ppc.bin"
    python3 "$SYSROOT/tools/macapp.py" --cpu ppc --lib "$LIB" -o "$BIN" -- \
      -Wall -Werror -Wno-pragma-pack -I"$OUT/include" \
      "$SRC/tests/classic/qd3dtest.cpp" "$OUT/ppc/libsoftqd3d.a"
    ;;
  68k)
    if [ -z "$SOFTGL" ] || [ ! -f "$SOFTGL/libsoftgl.a" ] ||
       [ ! -f "$SOFTGL/libsoftgl-mac.a" ]; then
      echo "test.sh: set SOFTGL to the softgl build for 68k Macs" >&2
      exit 1
    fi
    BIN="$OUT/qd3dtest-68k.bin"
    python3 "$SYSROOT/tools/macapp.py" --cpu 68k --large --lib "$LIB" -o "$BIN" -- \
      -mcmodel=large -Wall -Werror -Wno-pragma-pack -I"$OUT/include" \
      "$SRC/tests/classic/qd3dtest.cpp" "$OUT/m68k/libsoftqd3d.a" \
      "$SOFTGL/libsoftgl-mac.a" "$SOFTGL/libsoftgl.a"
    ;;
  *) echo "test.sh: the CPU is ppc or 68k, not $CPU" >&2; exit 2 ;;
esac
if ! python3 -c "import unicorn" 2>/dev/null; then
  echo "qd3dtest: linked (install unicorn to run it)"
  exit 0
fi

# Runs the test in the simulator with the arguments "$@" and stops when
# the test does not print "all ok" or prints FAILED.
run() {
  python3 "$@" "$BIN" >"$OUT/sim.txt" 2>&1 || { cat "$OUT/sim.txt"; exit 1; }
  if grep -q FAILED "$OUT/sim.txt" || ! grep -q "^all ok" "$OUT/sim.txt"; then
    cat "$OUT/sim.txt"; exit 1
  fi
}
if [ "$CPU" = ppc ]; then
  run "$SYSROOT/tools/simppc.py" --files
  echo "qd3dtest on PowerPC: ok"
else
  # The renderer uses soft float on a 68000: give the simulator enough
  # steps.
  for cpu in 68000 68020; do
    run "$SYSROOT/tools/sim68k.py" --cpu "$cpu" --os --files --exit-anywhere \
      --steps 2000000000
    echo "qd3dtest on a $cpu: ok"
  done
fi
