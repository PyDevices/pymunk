# AGENTS.md

- Tests need a MicroPython with pymunk in it, built from v1.29.0 with `USER_C_MODULES=<this folder>` ([README](README.md#build-it-into-firmware)). Run `tests/test_pymunk.py` with `-X heapsize=16M`. `tests/test_pymunk_pressure.py --require-fault-hook` needs a build made with `PYMUNK_FAULT_INJECT=1` (use `BUILD=build-fault` so it doesn't replace the normal one).
- `tests/test_pymunk.py` also runs on CPython against desktop pymunk, the API this module copies: check a behaviour there before changing it here.
- A folder named `pymunk` in the current directory imports as an empty package, so run tests from somewhere that has none.
- `src/mod_pymunk.c` is both the firmware binding and the native module's: keep the module tables that only firmware uses under `#if !MICROPY_ENABLE_DYNRUNTIME`, and see the [kit's traps](https://github.com/PyDevices/micropython-natmod) before adding statics.
- `vendor/chipmunk/` is Chipmunk2D with a few changes: list any change in its `ORIGIN.txt`. `micropython.cmake` wraps each of its sources so its flags stay out of the rest of a firmware; a new Chipmunk source needs nothing more.
- The native build needs `MPY_DIR`, pyelftools and `ar`; `NATMOD_KIT_REF` in `natmod/Makefile` pins the kit.
- On a board, a frozen `pymunk` wins over `/lib` on MicroPython.
- Releases are tagged `vX.Y.Z` and each new one is marked latest.
- Examples follow one style. Start a file under `examples/` with the three REUSE licence lines, then a docstring: a one-line imperative summary, a short paragraph on what it shows, then `Needs:`, `Run it:` and `Tested on:` in that order, naming only where it ran. Put settings under `# Change these to match your setup.` and a full-sentence comment above each step. Leave out issue numbers, bench port names and session history. A style-only rewrite never changes behaviour.
