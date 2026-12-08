#!/usr/bin/env python3
"""Prepare the exact binary inputs consumed by the MPFI C++ evaluator.

This is the parameterized form of the original preparation step.  It reads
the frozen atlas coefficient NPZ and the ball-box CSV.GZ, validates their
schema, and writes the two little-endian binary files with documented magic
headers.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import struct
from pathlib import Path

import numpy as np
import pandas as pd

ATLAS_MAGIC = b"BMSPLN01"
SEED_MAGIC = b"BMBOX001"
ATLAS_KEYS = ("n", "xt", "z", "ct", "cq")
BOX_COLUMNS = (
    "chart", "n_index", "coord_index", "coord_index_2", "depth",
    "n_lo", "n_hi", "coord_lo", "coord_hi",
)
CHART_MAP = {"tip": 0, "blend": 1, "tail": 2}
SEED_RECORD = struct.Struct("<5i4d")


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for block in iter(lambda: handle.read(1 << 20), b""):
            digest.update(block)
    return digest.hexdigest()


def write_atlas(source: Path, target: Path) -> None:
    with np.load(source, allow_pickle=False) as loaded:
        missing = set(ATLAS_KEYS).difference(loaded.files)
        if missing:
            raise ValueError(f"atlas NPZ lacks arrays: {sorted(missing)}")
        arrays = {
            key: np.ascontiguousarray(loaded[key], dtype="<f8")
            for key in ATLAS_KEYS
        }
    if any(arrays[key].ndim != 1 for key in ("n", "xt", "z")):
        raise ValueError("n, xt and z arrays must be one-dimensional")
    target.parent.mkdir(parents=True, exist_ok=True)
    with target.open("wb") as handle:
        handle.write(ATLAS_MAGIC)
        handle.write(struct.pack(
            "<5Q",
            len(arrays["n"]),
            len(arrays["xt"]),
            len(arrays["z"]),
            arrays["ct"].size,
            arrays["cq"].size,
        ))
        for key in ATLAS_KEYS:
            handle.write(arrays[key].tobytes(order="C"))


def write_seeds(source: Path, target: Path) -> int:
    boxes = pd.read_csv(source)
    missing = set(BOX_COLUMNS).difference(boxes.columns)
    if missing:
        raise ValueError(f"ball-box CSV lacks columns: {sorted(missing)}")
    if boxes[list(BOX_COLUMNS)].isnull().any().any():
        raise ValueError("ball-box CSV contains null values")
    unknown = set(boxes["chart"]).difference(CHART_MAP)
    if unknown:
        raise ValueError(f"unknown chart labels: {sorted(unknown)}")
    target.parent.mkdir(parents=True, exist_ok=True)
    with target.open("wb") as handle:
        handle.write(SEED_MAGIC)
        handle.write(struct.pack("<Q", len(boxes)))
        for row in boxes.itertuples(index=False):
            handle.write(SEED_RECORD.pack(
                CHART_MAP[row.chart],
                int(row.n_index),
                int(row.coord_index),
                int(row.coord_index_2),
                int(row.depth),
                float(row.n_lo),
                float(row.n_hi),
                float(row.coord_lo),
                float(row.coord_hi),
            ))
    return len(boxes)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--atlas-npz", type=Path, required=True)
    parser.add_argument("--boxes-csv", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()

    atlas = args.output / "atlas_data.bin"
    seeds = args.output / "seed_boxes.bin"
    write_atlas(args.atlas_npz, atlas)
    count = write_seeds(args.boxes_csv, seeds)
    print(json.dumps({
        "boxes": count,
        "atlas_data.bin": sha256(atlas),
        "seed_boxes.bin": sha256(seeds),
    }, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

