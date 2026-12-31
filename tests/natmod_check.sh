#!/bin/bash
# pymunk's tests against a native .mpy on a stock Unix port: the example, the
# API test, a locked heap, then a build that fails each allocation in turn.
# MICROPYTHON is the port and NATMOD_RUN the folder holding pymunk.mpy; the
# release workflow sets both. The fault build needs MPY_DIR, which defaults to
# the MicroPython checkout MICROPYTHON was built in.
set -euo pipefail
export MICROPYPATH="$NATMOD_RUN"
timeout 60 "$MICROPYTHON" examples/pymunk_simpletest.py | tee "$NATMOD_RUN/example.out"
grep -q '^t=2.00s  y=189.1$' "$NATMOD_RUN/example.out"
timeout 300 "$MICROPYTHON" -X heapsize=16M tests/test_pymunk.py
timeout 120 "$MICROPYTHON" -X heapsize=256K tests/test_pymunk_pressure.py --heap-lock

MPY_DIR="${MPY_DIR:-$(cd "$(dirname "$MICROPYTHON")/../../.." && pwd)}"
make -C natmod -j4 MPY_DIR="$MPY_DIR" ARCH=x64 PYMUNK_FAULT_INJECT=1
mkdir -p "$NATMOD_RUN/fault"
cp natmod/pymunk.mpy "$NATMOD_RUN/fault/pymunk.mpy"
MICROPYPATH="$NATMOD_RUN/fault" timeout 600 "$MICROPYTHON" -X heapsize=16M tests/test_pymunk_pressure.py --require-fault-hook
