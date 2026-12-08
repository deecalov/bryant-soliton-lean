#!/usr/bin/env python3
"""Audit concrete classical-Grönwall shadowing parameters for the frozen atlas.

The audit is deliberately diagnostic.  It uses the exact binary64 rationals
stored in the MPFI CSV and the frozen NPZ coefficients, constructs the
piecewise path for n = 3, 4, 5, 6 with half-open ownership, computes:

* the closed-form Jacobian bound formalized in
  ``BryantExplicitLipschitz.lean``;
* the correctly scaled residual defect formalized in
  ``AtlasScaledResidual.lean``;
* exact value jumps between successive frozen PPoly pieces;
* the piecewise recurrence
  ``B_next = Gronwall(B + entering_jump,K,eps,dt)``.

The exponential recurrence is evaluated with high-precision Decimal and an
extra upward ulp.  This execution remains outside the Lean kernel.  In
particular, a failed budget is not a proof that every possible weighted or
Newton tube fails; it says that the present standard max-norm Grönwall
certificate, with these explicit conservative bounds, does not close.
"""

from __future__ import annotations

import argparse
import csv
import gzip
import hashlib
import json
from decimal import Decimal, ROUND_CEILING, getcontext, localcontext
from fractions import Fraction
from functools import lru_cache
from pathlib import Path
from typing import Any

import numpy as np


DIMENSIONS = (3, 4, 5, 6)
STARTS = (Fraction(1, 40), Fraction(1, 2), Fraction(1), Fraction(2),
          Fraction(4), Fraction(8), Fraction(12), Fraction(20),
          Fraction(50), Fraction(100))
TUBE_RADIUS = Fraction(1, 1_000_000)
DECIMAL_PRECISION = 100


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for block in iter(lambda: handle.read(1 << 20), b""):
            digest.update(block)
    return digest.hexdigest()


def dyadic(text: str) -> Fraction:
    return Fraction.from_float(float.fromhex(text))


def frac_text(x: Fraction) -> str:
    return f"{x.numerator}/{x.denominator}"


def decimal_up(x: Fraction) -> Decimal:
    with localcontext() as ctx:
        ctx.prec = DECIMAL_PRECISION
        ctx.rounding = ROUND_CEILING
        return +(Decimal(x.numerator) / Decimal(x.denominator))


def decimal_text(x: Decimal, digits: int = 36) -> str:
    if not x.is_finite():
        return str(x)
    with localcontext() as ctx:
        ctx.prec = digits
        ctx.rounding = ROUND_CEILING
        return str(+x)


def exp_up(x: Decimal) -> Decimal:
    with localcontext() as ctx:
        ctx.prec = DECIMAL_PRECISION
        ctx.rounding = ROUND_CEILING
        # Decimal.exp is correctly rounded; next_plus makes the direction
        # explicit even if a different conforming Python is used.
        return (+x.exp()).next_plus()


def ln_up(x: Decimal) -> Decimal:
    if x <= 0:
        raise ValueError("ln_up requires a positive argument")
    with localcontext() as ctx:
        ctx.prec = DECIMAL_PRECISION
        ctx.rounding = ROUND_CEILING
        return (+x.ln()).next_plus()


def log10_up(x: Decimal) -> Decimal:
    if x <= 0:
        raise ValueError("log10_up requires a positive argument")
    with localcontext() as ctx:
        ctx.prec = DECIMAL_PRECISION
        ctx.rounding = ROUND_CEILING
        return (+x.log10()).next_plus()


def logsumexp_up(terms: list[Decimal]) -> Decimal:
    maximum = max(terms)
    with localcontext() as ctx:
        ctx.prec = DECIMAL_PRECISION
        ctx.rounding = ROUND_CEILING
        total = sum((exp_up(term - maximum) for term in terms), Decimal(0))
        return +(maximum + ln_up(total))


def owns_n(lo: Fraction, hi: Fraction, n: int) -> bool:
    q = Fraction(n)
    if n == DIMENSIONS[-1]:
        return lo < q <= hi
    return lo <= q < hi


def parse_paths(csv_path: Path) -> dict[int, list[dict[str, Any]]]:
    paths: dict[int, list[dict[str, Any]]] = {n: [] for n in DIMENSIONS}
    int_fields = {"root_id", "chart", "n_index", "coord_index",
                  "coord_index_2", "depth"}
    rat_fields = {"n_lo", "n_hi", "coord_lo", "coord_hi", "res_lo",
                  "res_hi", "invariant_lo", "invariant_hi", "h_lo",
                  "h_hi", "hp_lo", "hp_hi"}
    with gzip.open(csv_path, "rt", newline="") as handle:
        for raw in csv.DictReader(handle):
            nlo, nhi = dyadic(raw["n_lo"]), dyadic(raw["n_hi"])
            owners = [n for n in DIMENSIONS if owns_n(nlo, nhi, n)]
            if not owners:
                continue
            row: dict[str, Any] = {}
            for key in int_fields:
                row[key] = int(raw[key])
            for key in rat_fields:
                row[key] = dyadic(raw[key])
            chart = row["chart"]
            if chart in (0, 1):
                xlo, xhi = row["coord_lo"], row["coord_hi"]
            else:
                xlo, xhi = 1 / row["coord_hi"], 1 / row["coord_lo"]
            domain_lo = (Fraction(0), Fraction(8), Fraction(12))[chart]
            domain_hi = (Fraction(8), Fraction(12), Fraction(400))[chart]
            xlo, xhi = max(xlo, domain_lo), min(xhi, domain_hi)
            if xlo >= xhi:
                continue
            row["x_lo"], row["x_hi"] = xlo, xhi
            for n in owners:
                paths[n].append(dict(row))
    for n, rows in paths.items():
        rows.sort(key=lambda row: (row["x_lo"], row["x_hi"], row["root_id"]))
        if not rows or rows[0]["x_lo"] != 0 or rows[-1]["x_hi"] != 400:
            raise ValueError(f"n={n}: path does not have endpoints 0 and 400")
        for left, right in zip(rows, rows[1:]):
            if left["x_hi"] != right["x_lo"]:
                raise ValueError(
                    f"n={n}: gap/overlap between roots {left['root_id']} and "
                    f"{right['root_id']}: {left['x_hi']} vs {right['x_lo']}"
                )
    return paths


class ExactAtlas:
    def __init__(self, path: Path):
        self.data = np.load(path, allow_pickle=False)

    @lru_cache(maxsize=None)
    def number(self, array: str, index: tuple[int, ...]) -> Fraction:
        return Fraction.from_float(float(self.data[array][index]))

    def n_knot(self, i: int) -> Fraction:
        return self.number("n", (i,))

    def x_knot(self, i: int) -> Fraction:
        return self.number("xt", (i,))

    def z_knot(self, i: int) -> Fraction:
        return self.number("z", (i,))

    def coefficient(self, tail: bool, a: int, ni: int, k: int,
                    ci: int) -> Fraction:
        return self.number("cq" if tail else "ct", (a, ni, k, ci))

    def coefficients(self, tail: bool, ni: int, ci: int,
                     n: Fraction) -> list[Fraction]:
        dn = n - self.n_knot(ni)
        result: list[Fraction] = []
        for k in range(6):
            value = self.coefficient(tail, 0, ni, k, ci)
            for a in range(1, 4):
                value = value * dn + self.coefficient(tail, a, ni, k, ci)
            result.append(value)
        return result

    @staticmethod
    def quintic(coeffs: list[Fraction], d: Fraction) -> tuple[Fraction, Fraction, Fraction]:
        value = coeffs[0]
        for c in coeffs[1:]:
            value = value * d + c
        d1 = coeffs[0] * 5
        for k, multiplier in ((1, 4), (2, 3), (3, 2), (4, 1)):
            d1 = d1 * d + coeffs[k] * multiplier
        d2 = coeffs[0] * 20
        for k, multiplier in ((1, 12), (2, 6), (3, 2)):
            d2 = d2 * d + coeffs[k] * multiplier
        return value, d1, d2

    def tip_state(self, row: dict[str, Any], n: Fraction,
                  x: Fraction) -> tuple[Fraction, Fraction]:
        ci, ni = row["coord_index"], row["n_index"]
        g, gp, _ = self.quintic(
            self.coefficients(False, ni, ci, n), x - self.x_knot(ci))
        m = n - 2
        sigma = -(m * m) / (n * (n - 1))
        h = 1 + sigma * x + x * x * g
        p = sigma + 2 * x * g + x * x * gp
        return h, p

    def tail_state(self, row: dict[str, Any], n: Fraction, z: Fraction,
                   ci: int | None = None) -> tuple[Fraction, Fraction]:
        ci = row["coord_index"] if ci is None else ci
        ni = row["n_index"]
        q, qp, _ = self.quintic(
            self.coefficients(True, ni, ci, n), z - self.z_knot(ci))
        b1 = (5 - n) / (n - 2)
        H = 1 + b1 * z + z * z * q
        Hz = b1 + 2 * z * q + z * z * qp
        h = z * H
        p = -(z * z) * (H + z * Hz)
        return h, p

    def state(self, row: dict[str, Any], n: Fraction,
              x: Fraction) -> tuple[Fraction, Fraction]:
        chart = row["chart"]
        if chart == 0:
            return self.tip_state(row, n, x)
        z = 1 / x
        if chart == 2:
            return self.tail_state(row, n, z)
        ht, pt = self.tip_state(row, n, x)
        hh, ph = self.tail_state(row, n, z, row["coord_index_2"])
        s = (x - 8) / 4
        w = s ** 3 * (10 - 15 * s + 6 * s ** 2)
        w1 = Fraction(15, 2) * s ** 2 * (s - 1) ** 2
        h = (1 - w) * ht + w * hh
        p = (1 - w) * pt + w * ph + w1 * (hh - ht)
        return h, p


def jacobian_bound(n: int, row: dict[str, Any], xlo: Fraction,
                   tube: Fraction) -> tuple[Fraction, Fraction, Fraction, Fraction]:
    m = Fraction(abs(n - 2))
    eta = row["h_lo"] - tube
    upper = row["h_hi"] + tube
    pbound = max(abs(row["hp_lo"]), abs(row["hp_hi"])) + tube
    if eta <= 0 or xlo <= 0:
        raise ValueError("positive box lost while constructing Jacobian bound")
    L = (
        m * (upper + 1) / xlo ** 3
        + m * pbound / (2 * xlo ** 2 * eta)
        + m / (2 * xlo ** 2)
        + pbound ** 2 / (2 * eta ** 2)
        + m * pbound / (2 * xlo * eta ** 2)
        + pbound / eta
        + m / (2 * xlo * eta)
    )
    return max(Fraction(1), L), eta, upper, pbound


def defect_bound(n: int, row: dict[str, Any], xlo: Fraction,
                 eta: Fraction) -> Fraction:
    rho = max(abs(row["res_lo"]), abs(row["res_hi"]))
    m = Fraction(n - 2)
    return m * rho / ((xlo + 1) ** 2 * 2 * xlo ** 2 * eta)


def exact_path_jumps(atlas: ExactAtlas, n: int,
                     rows: list[dict[str, Any]]) -> list[Fraction]:
    """State jump entering each row, aligned position-wise with ``rows``.

    A root can have several accepted leaf rows, so ``root_id`` is not a
    unique key here.  A positional list also makes the direction of the jump
    explicit: entry zero belongs to the first row, and entry ``i`` is the
    jump from row ``i - 1`` into row ``i``.
    """
    result = [Fraction(0)]
    for left, right in zip(rows, rows[1:]):
        piece_left = (left["chart"], left["n_index"], left["coord_index"],
                      left["coord_index_2"])
        piece_right = (right["chart"], right["n_index"], right["coord_index"],
                       right["coord_index_2"])
        if piece_left == piece_right:
            result.append(Fraction(0))
            continue
        boundary = right["x_lo"]
        left_state = atlas.state(left, Fraction(n), boundary)
        right_state = atlas.state(right, Fraction(n), boundary)
        result.append(max(
            abs(left_state[0] - right_state[0]),
            abs(left_state[1] - right_state[1]),
        ))
    if len(result) != len(rows):
        raise AssertionError("jump list is not aligned with the row path")
    return result


def knot_budget_records(rows: list[dict[str, Any]],
                        jumps: list[Fraction]) -> list[dict[str, Any]]:
    """All actual PPoly-piece transitions and their exact state jumps."""
    records: list[dict[str, Any]] = []
    for i in range(1, len(rows)):
        left, right = rows[i - 1], rows[i]
        left_piece = (left["chart"], left["n_index"], left["coord_index"],
                      left["coord_index_2"])
        right_piece = (right["chart"], right["n_index"], right["coord_index"],
                       right["coord_index_2"])
        if left_piece == right_piece:
            continue
        records.append({
            "boundary_xi": frac_text(right["x_lo"]),
            "left_root_id": left["root_id"],
            "right_root_id": right["root_id"],
            "left_piece": list(left_piece),
            "right_piece": list(right_piece),
            "state_jump": frac_text(jumps[i]),
        })
    return records


def audit_one(n: int, rows: list[dict[str, Any]], jumps: list[Fraction],
              start: Fraction, tube: Fraction) -> dict[str, Any]:
    selected = [(i, row) for i, row in enumerate(rows)
                if row["x_hi"] > start]
    if not selected:
        raise ValueError(f"n={n}, start={start}: empty path")
    B = Decimal(0)
    max_k = Fraction(0)
    max_eps = Fraction(0)
    max_jump = Fraction(0)
    total_jump = Fraction(0)
    first_failure: dict[str, Any] | None = None
    worst_k: dict[str, Any] | None = None
    worst_eps: dict[str, Any] | None = None
    previous: dict[str, Any] | None = None
    count = 0
    for row_index, row in selected:
        xlo = max(start, row["x_lo"])
        xhi = row["x_hi"]
        if xlo >= xhi:
            continue
        K, eta, upper, pbound = jacobian_bound(n, row, xlo, tube)
        eps = defect_bound(n, row, xlo, eta)
        dt = xhi - xlo
        if K > max_k:
            max_k = K
            worst_k = {"root_id": row["root_id"], "x_lo": frac_text(xlo),
                       "x_hi": frac_text(xhi), "K": frac_text(K),
                       "h_lower_after_tube": frac_text(eta),
                       "h_upper_after_tube": frac_text(upper),
                       "p_bound_after_tube": frac_text(pbound)}
        if eps > max_eps:
            max_eps = eps
            worst_eps = {"root_id": row["root_id"], "x_lo": frac_text(xlo),
                         "x_hi": frac_text(xhi), "defect": frac_text(eps)}
        jump = Fraction(0)
        if previous is not None:
            jump = jumps[row_index]
            max_jump = max(max_jump, jump)
            total_jump += jump
        if first_failure is None:
            # Form the two rational quotients/products *before* converting to
            # Decimal.  Dividing two independently rounded-up decimals would
            # not in general be an upper bound for eps / K.
            growth = decimal_up(K * dt)
            source = decimal_up(eps / K)
            exponential = exp_up(growth)
            with localcontext() as ctx:
                ctx.prec = DECIMAL_PRECISION
                ctx.rounding = ROUND_CEILING
                # ``jump`` is at the left endpoint of this segment, hence it
                # must be amplified across the segment together with the
                # incoming state error.
                B = +((B + decimal_up(jump)) * exponential
                      + source * (exponential - 1))
            if B > decimal_up(tube):
                first_failure = {
                    "segment_index": count,
                    "root_id": row["root_id"],
                    "x_lo": frac_text(xlo),
                    "x_hi": frac_text(xhi),
                    "bound_after_segment_upper": decimal_text(B),
                    "bound_after_segment_log10_upper":
                        decimal_text(log10_up(B)),
                    "tube_radius": frac_text(tube),
                }
        previous = row
        count += 1
    return {
        "start": frac_text(start),
        "end": "400/1",
        "segments": count,
        "initial_radius": "0/1",
        "tube_radius": frac_text(tube),
        "max_K": frac_text(max_k),
        "max_defect_radius": frac_text(max_eps),
        "max_state_jump": frac_text(max_jump),
        "sum_state_jumps": frac_text(total_jump),
        "recurrence_policy": "stopped after the first tube-budget failure",
        "budget_closes": first_failure is None,
        "first_failure": first_failure,
        "worst_K_segment": worst_k,
        "worst_defect_segment": worst_eps,
    }


def main() -> int:
    parser = argparse.ArgumentParser()
    project = Path(__file__).resolve().parents[1]
    parser.add_argument("--csv", type=Path,
                        default=project / "external/mpfi_box_certificate.csv.gz")
    parser.add_argument("--atlas", type=Path, default=project /
                        "external/mpfi_reproducer/raw/smooth_pou_atlas_coefficients.npz")
    parser.add_argument("--output", type=Path,
                        default=project / "external/SHADOWING_TUBE_AUDIT.json")
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    getcontext().prec = DECIMAL_PRECISION
    paths = parse_paths(args.csv)
    atlas = ExactAtlas(args.atlas)
    jumps = {n: exact_path_jumps(atlas, n, paths[n]) for n in DIMENSIONS}
    knot_budgets = {
        str(n): knot_budget_records(paths[n], jumps[n]) for n in DIMENSIONS
    }
    audits = {
        str(n): [audit_one(n, paths[n], jumps[n], start, TUBE_RADIUS)
                 for start in STARTS]
        for n in DIMENSIONS
    }
    result = {
        "schema": 1,
        "status": "diagnostic_failure_of_standard_max_norm_gronwall",
        "csv_sha256": sha256(args.csv),
        "atlas_npz_sha256": sha256(args.atlas),
        "dimensions": list(DIMENSIONS),
        "half_open_n_ownership": "[lo,hi), with n=6 owned by (lo,hi]",
        "chart_ownership": (
            "tip [0,8), blend [8,12), tail [12,400]; within the tail, "
            "z-cell [z_i,z_(i+1)) reverses to xi-cell "
            "(1/z_(i+1),1/z_i], and boundary jumps are charged on entry "
            "to the selected right-going xi piece"
        ),
        "scaled_residual_semantics":
            "S=((xi+1)^2/(n-2))*familyResidual",
        "K_formula": "max(1, |Dxi A|+|Dh A|+|Dp A|) with the Lean box majorant",
        "tube_radius": frac_text(TUBE_RADIUS),
        "knot_budgets": knot_budgets,
        "audits": audits,
        "all_budgets_close": all(
            item["budget_closes"] for values in audits.values() for item in values),
        "interpretation": [
            "Every run grants the strongest artificial initial condition Delta0=0 at its start.",
            "Failure therefore concerns this explicit classical max-norm Gronwall route, not all shadowing methods.",
            "A global atlas-to-normalized-tip bridge still needs a weighted/one-sided estimate or a Newton boundary-value operator.",
            "Decimal exp and CSV/NPZ parsing execute outside Lean; rational K, defect and jump inputs are exact binary64 rationals.",
        ],
    }
    rendered = json.dumps(result, indent=2, ensure_ascii=False) + "\n"
    if args.check:
        if not args.output.exists() or args.output.read_text(encoding="utf-8") != rendered:
            raise SystemExit(f"stale or missing {args.output}")
        print(f"PASS: {args.output}")
        return 0
    args.output.write_text(rendered, encoding="utf-8")
    print(f"wrote {args.output}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
