# pymunk

pymunk is the part of OmniPython that moves and collides 2D rigid bodies, on
Chipmunk2D, with desktop pymunk's API, on MicroPython-compatible and
CircuitPython-compatible boards. A script written for pymunk runs here.

OmniPython firmware can build pymunk in. On stock MicroPython 1.29:

```python
import omip
omip.install("pymunk")
```

`omip` installs the native `.mpy` that fits your board. Run
`mip.install("github:PyDevices/omnipython/lib/omip.py")` once to put it on the
board. Plain `mip` can't choose a native file.

See [pymunk in the native module catalogue](https://pydevices.github.io/native-modules/#pymunk)
for the boards and platforms it has been tested on.

```python
import pymunk

space = pymunk.Space()
space.gravity = (0, 900)

floor = pymunk.Segment(space.static_body, (0, 200), (320, 200), 1)
floor.elasticity = 0.6
space.add(floor)

ball = pymunk.Body(1, pymunk.moment_for_circle(1, 0, 10))
ball.position = (160, 20)
shape = pymunk.Circle(ball, 10)
shape.elasticity = 0.6
space.add(ball, shape)

for tick in range(121):
    if tick % 20 == 0:
        print("t=%.2fs  y=%.1f" % (tick / 60, ball.position.y))
    space.step(1 / 60)
```

```text
t=0.00s  y=20.0
t=0.33s  y=67.5
t=0.67s  y=188.4
t=1.00s  y=179.3
t=1.33s  y=189.3
t=1.67s  y=189.1
t=2.00s  y=189.1
```

[API](#what-it-has) · [Examples](examples/) · [Roadmap](ROADMAP.md)

The ball falls, bounces once and comes to rest on the floor. Collision
callbacks, filters and queries work like pymunk's:

```python
space.on_collision(1, 2, begin=lambda arbiter, space, data: print("hit"))
hit = space.point_query_nearest((160, 190), 20)       # a PointQueryInfo, or None
```

## What it has

`Vec2d`, `Body`, `Circle`, `Segment`, `Poly` (and `Poly.create_box`),
`ShapeFilter`, `PinJoint`, `SlideJoint`, `PivotJoint`, `DampedSpring`,
`SimpleMotor`, `Space` (`add`, `remove`, `step`, `point_query_nearest`,
`segment_query_first`, `on_collision`, `add_collision_handler`) and the four
`moment_for_*` helpers. [`pymunk.pyi`](pymunk.pyi) lists every property and
argument. The numbers are single precision.

It leaves out `Body.velocity_func` and `position_func`, `Body.shapes` and
`constraints`, `contact_point_set`, reversed operators such as `2 * v`, the
groove, gear, ratchet and rotary joints, transform objects (pass a six-number
tuple), and `ShapeFilter.ALL_MASKS()`. You can't subclass its types in Python.

A callback that raises stops nothing mid-step: the exception comes out of
`space.step()` once the step is done.

## Speed

On the unix port, one `step()` of 50 falling bodies took 27 to 29 µs on the
build machine. [`tests/test_pymunk.py`](tests/test_pymunk.py) prints it. On an
ESP32-P4-WIFI6-Touch-LCD-4B, one step took 0.8 ms with 50 falling balls and
4.2 ms with 200.

## Memory

Dropping a space, its bodies, shapes and constraints in any order, or a soft
reset, frees them safely: the test makes and discards 50 spaces.

When a reservation raises `MemoryError`, the space remains usable. A failed
step reservation leaves the bodies where they were before the step. Adding
or removing several objects processes them in argument order. Changes to
earlier objects stay in effect if a later object fails.

If memory runs out while the collision tree records a shape's neighbours,
adding the shape can still succeed. The next step finds those neighbours
again. Contacts can then be solved in a different order, which can change
rounding.

Each step selects collision candidates before running callbacks. If a callback
changes a shape's filter or cached bounding box, or enables collision through
a constraint, a pair excluded at the start can first collide on the next
step. Exceptions from Python callbacks are raised after the step or removal
finishes.

## A native .mpy for stock MicroPython

[`natmod/`](natmod) builds `pymunk.mpy` from this repository's C and
Chipmunk2D. It uses the
[native module build kit](https://github.com/PyDevices/micropython-natmod),
which the first build clones into `natmod/` (set `NATMOD_DIR` to use your own
checkout). Point `MPY_DIR` at a checkout of the MicroPython release the board
runs, with `mpy-cross` built, since a native file's format is tied to it:

```bash
git clone --branch v1.29.0 https://github.com/micropython/micropython
make -C micropython/mpy-cross
make -C natmod MPY_DIR="$PWD/micropython" ARCH=xtensawin
```

Copy `natmod/pymunk.mpy` onto the board as `/lib/pymunk.mpy`.

| `ARCH` | Chips | Size |
|---|---|---|
| `xtensawin` | ESP32-S3 (an earlier build tested on a Feather S3 with stock v1.29.0), classic ESP32 (unproven) | 77.3 KB |
| `rv32imc` | ESP32-P4 (an earlier build tested on stock v1.30.0-preview), ESP32-C3 and ESP32-C6 (unproven) | 111.0 KB |
| `armv6m` | RP2040 (unproven) | 88.2 KB |
| `armv7emsp` | STM32 with single-precision hard-float firmware, such as the STM32F405 on the Pyboard v1.1 (unproven) | 75.5 KB |
| `x64` | the unix port on a PC, tested on stock v1.29.0 | 99.8 KB |

The build needs pyelftools and `ar` in the Python that Make runs, and that
architecture's GCC on `PATH`: Espressif's `xtensa-esp-elf` for `xtensawin`,
`riscv64-unknown-elf-gcc` with picolibc for `rv32imc`, and `arm-none-eabi-gcc`
with newlib for `armv6m` and `armv7emsp`.

Import on ESP32 and ESP32-S3 needs a contiguous block of executable memory.
On a Feather S3, loading an earlier build reduced the largest free executable
block by 64 KiB. Classic ESP32 has little instruction RAM, so import can
raise `MemoryError` even when the Python heap has room. ESP32-S2 lacks the
floating-point instructions this file uses. Stock v1.29.0 for RP2350 in Arm
mode uses `-mfloat-abi=softfp`, and the `armv7emsp` file, which needs the
hard-float calling convention, raises `ImportError` when it finds the
mismatch.

Chipmunk allocates bodies, shapes and contacts on the Python heap. A native
module can use a different maths library from the firmware's, so results can
differ from a firmware build's in the last bits.

On MicroPython a package folder, or a `.py`, wins over a `.mpy` of the same
name in the same folder, so remove any other `pymunk` from that folder.

## Build it into firmware

pymunk is a MicroPython user C module, and this repository is its folder.
Clone it, then name it in `USER_C_MODULES`:

```bash
make -C micropython/ports/unix submodules
make -C micropython/ports/unix USER_C_MODULES="$PWD/pymunk"
```

The ports that build with CMake, such as `rp2` and `esp32`, take the same
setting:

```bash
make -C micropython/ports/rp2 submodules
make -C micropython/ports/rp2 USER_C_MODULES="$PWD/pymunk"
```

## Tests

[`tests/test_pymunk.py`](tests/test_pymunk.py) runs on any MicroPython with
pymunk: the API, joints, queries and callbacks, and the time one step of 50
bodies takes.
[`tests/test_pymunk_pressure.py`](tests/test_pymunk_pressure.py) runs out of
memory on purpose. With `--heap-lock` it works inside a locked heap; on a
build made with `PYMUNK_FAULT_INJECT=1` and `--require-fault-hook` it fails
each allocation in turn and checks the space is still usable.

```bash
micropython -X heapsize=16M pymunk/tests/test_pymunk.py
make -C micropython/ports/unix USER_C_MODULES="$PWD/pymunk" BUILD=build-fault PYMUNK_FAULT_INJECT=1
micropython/ports/unix/build-fault/micropython -X heapsize=16M pymunk/tests/test_pymunk_pressure.py --require-fault-hook
```

Chipmunk2D is MIT-licensed; its licence is in [`vendor/chipmunk/`](vendor/chipmunk/LICENSE.txt).

OmniPython is made by [PyDevices](https://pydevices.com).
