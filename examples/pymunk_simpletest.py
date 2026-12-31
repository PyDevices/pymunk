# SPDX-FileCopyrightText: 2026 Brad Barnett
#
# SPDX-License-Identifier: MIT
"""Drop a ball on a floor and watch it bounce.

Makes a pymunk space with gravity, a static floor and a bouncy ball, steps
it 60 times a second for two seconds, and prints the ball's height every
third of a second. The ball falls, bounces once and comes to rest at
y=189.1.

Needs: a MicroPython firmware built with pymunk, or ``pymunk.mpy`` on a
stock one.

Run it:

    mpremote run pymunk_simpletest.py

Tested on: the MicroPython unix port, with pymunk built in and with
``pymunk.mpy``.
"""

import pymunk

# A space whose gravity pulls down the screen, 900 pixels per second squared.
space = pymunk.Space()
space.gravity = (0, 900)

# A static floor across a 320-pixel screen, 200 pixels down.
floor = pymunk.Segment(space.static_body, (0, 200), (320, 200), 1)
floor.elasticity = 0.6
space.add(floor)

# A ball of mass 1 and radius 10, dropped from near the top.
ball = pymunk.Body(1, pymunk.moment_for_circle(1, 0, 10))
ball.position = (160, 20)
shape = pymunk.Circle(ball, 10)
shape.elasticity = 0.6
space.add(ball, shape)

# Step the world 60 times a second and print the height three times a second.
for tick in range(121):
    if tick % 20 == 0:
        print("t=%.2fs  y=%.1f" % (tick / 60, ball.position.y))
    space.step(1 / 60)
