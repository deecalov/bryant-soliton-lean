#!/usr/bin/env python3
"""Widen the two global tail endpoints to contain exact 1/400 and 1/12.

The original seed file inherited rounded binary64 endpoints from a CSV.  Its
smallest z was above 1/400 and its largest z was below 1/12, leaving tiny gaps
in the mathematical compact domain.  This rewrite preserves every interior
boundary and changes only leaves touching the two global tail boundaries.
"""
from __future__ import annotations

import argparse
import math
import struct
from pathlib import Path


REC = struct.Struct("<5i4d")


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("source", type=Path)
    parser.add_argument("target", type=Path)
    args = parser.parse_args()

    with args.source.open("rb") as handle:
        if handle.read(8) != b"BMBOX001":
            raise ValueError("unexpected seed-box magic")
        count = struct.unpack("<Q", handle.read(8))[0]
        rows = [list(REC.unpack(handle.read(REC.size))) for _ in range(count)]
        if handle.read(1):
            raise ValueError("trailing seed-box data")

    tail = [row for row in rows if row[0] == 2]
    old_lo = min(row[7] for row in tail)
    old_hi = max(row[8] for row in tail)
    new_lo = math.nextafter(1.0 / 400.0, -math.inf)
    new_hi = math.nextafter(1.0 / 12.0, math.inf)
    if not (new_lo < 1 / 400 < old_lo or new_lo < 1 / 400 <= old_lo):
        raise ValueError("lower endpoint does not bracket exact 1/400")
    if not (old_hi < 1 / 12 < new_hi):
        raise ValueError("upper endpoint does not bracket exact 1/12")

    lower_changes = upper_changes = 0
    for row in rows:
        if row[0] != 2:
            continue
        if row[7] == old_lo:
            row[7] = new_lo
            lower_changes += 1
        if row[8] == old_hi:
            row[8] = new_hi
            upper_changes += 1

    args.target.parent.mkdir(parents=True, exist_ok=True)
    with args.target.open("wb") as handle:
        handle.write(b"BMBOX001")
        handle.write(struct.pack("<Q", count))
        for row in rows:
            handle.write(REC.pack(*row))

    print({
        "boxes": count,
        "lower_changes": lower_changes,
        "upper_changes": upper_changes,
        "old_lower_hex": old_lo.hex(),
        "new_lower_hex": new_lo.hex(),
        "old_upper_hex": old_hi.hex(),
        "new_upper_hex": new_hi.hex(),
    })
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
