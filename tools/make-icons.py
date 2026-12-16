#!/usr/bin/env python3
"""Writes the thirteen ring icons for the Storage row, ring-00.svg (empty)
to ring-12.svg (full), on Folio's 24-unit square: a thin circle with a thick
arc growing clockwise from the top.

    make-icons.py OUT_DIR
"""
import math
import os
import sys

STEPS, RADIUS = 12, 8.2
HEAD = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">\n'
OUTLINE = 'fill="none" stroke="#000" stroke-width="%g"'


def ring(step):
    out = '  <circle cx="12" cy="12" r="%g" %s/>\n' % (RADIUS, OUTLINE % 0.9)
    if step >= STEPS:
        return out + '  <circle cx="12" cy="12" r="%g" %s/>\n' % (RADIUS, OUTLINE % 3.6)
    if step > 0:
        angle = 2 * math.pi * step / STEPS
        x, y = 12 + RADIUS * math.sin(angle), 12 - RADIUS * math.cos(angle)
        out += '  <path %s d="M12 %gA%g %g 0 %d 1 %.3f %.3f"/>\n' % (
            OUTLINE % 3.6, 12 - RADIUS, RADIUS, RADIUS, step > STEPS / 2, x, y)
    return out


def main():
    out = sys.argv[1]
    os.makedirs(out, exist_ok=True)
    for step in range(STEPS + 1):
        with open(os.path.join(out, "ring-%02d.svg" % step), "w") as fh:
            fh.write(HEAD + ring(step) + "</svg>\n")
    print("wrote %d icons to %s" % (STEPS + 1, out))


if __name__ == "__main__":
    main()
