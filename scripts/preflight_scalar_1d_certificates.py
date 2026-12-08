#!/usr/bin/env python3
"""Exact-rational preflight of the fixed-dimension 1D centered certificates.

The kernel-side certificate planned for one tube cell recomputes, by plain
reduction of `ExactExpr.intervalEval`, the following data for each of the
three observables `h`, `hXi`, `invariantError` of the cell's spline program:

* exact point evaluations of the observable and of its formal derivative
  `dCoord` at the cell midpoint;
* a natural interval evaluation of the second formal derivative
  `dCoord (dCoord e)` over the whole cell;
* the composed second-order centered range, which must land inside the
  printed row budgets consumed by the recurrence certificates.

This script mirrors those exact Lean definitions with `fractions.Fraction`
arithmetic — the same expression trees, the same derivative operator, the
same interval operations — and checks the final subset condition on all
1 281 tube cells.  It is the go/no-go test for the pure-reduction format:
if the natural interval evaluation of the formal second derivative were too
wide, the generator would have to emit shared-SSA arithmetic traces instead.

Measured outcome: all 1 281 cells fit in this form (`cells_fitting` below).
Separately, plain `Rat` literals were found not to be kernel-reducible in
this toolchain, so the kernel-side evaluator of the same five enclosures is
the fixed-point `MPFIFixedCentered.Interval` port; the report's
`pure_reduction_format_viable` refers to the certificate *form*, not to
reduction over `ℚ`.

Tail cells are certified in the reciprocal coordinate `z`, on the clipped
physical range; tip and blend cells in the direct coordinate.  All decisions
are exact; no floating-point value participates.
"""
from __future__ import annotations

import argparse
import json
import struct
import sys
import time
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

from estimate_fixed_dimension_tube_scope import (  # noqa: E402
    DIMENSIONS, load_paths, dyadic,
)

DEFAULT_SOURCE = ROOT / "external" / "mpfi_box_certificate.csv.gz"
DEFAULT_ATLAS = ROOT / "external" / "mpfi_reproducer" / "results" / "atlas_data.bin"
DEFAULT_OUTPUT = ROOT / "external" / "SCALAR_1D_CERTIFICATE_PREFLIGHT.json"

# ---------------------------------------------------------------------------
# Expression trees mirroring BryantVerification.MPFIKernel.MPFIEvaluator
# ---------------------------------------------------------------------------

CONST, VARN, VARX, ADD, NEG, MUL, INV = range(7)


def C(q) -> tuple:
    return (CONST, Fraction(q))


N = (VARN,)
X = (VARX,)


def add(l, r):
    return (ADD, l, r)


def neg(t):
    return (NEG, t)


def mul(l, r):
    return (MUL, l, r)


def inv(t):
    return (INV, t)


def sub(l, r):
    return add(l, neg(r))


def div(l, r):
    return mul(l, inv(r))


def scale(q, t):
    return mul(C(q), t)


def sqr(t):
    return mul(t, t)


def size(e) -> int:
    tag = e[0]
    if tag in (CONST, VARN, VARX):
        return 1
    if tag in (NEG, INV):
        return 1 + size(e[1])
    return 1 + size(e[1]) + size(e[2])


def d_coord(e) -> tuple:
    """Formal coordinate derivative, mirroring `ExactExpr.dCoord`."""
    tag = e[0]
    if tag == CONST or tag == VARN:
        return C(0)
    if tag == VARX:
        return C(1)
    if tag == ADD:
        return add(d_coord(e[1]), d_coord(e[2]))
    if tag == NEG:
        return neg(d_coord(e[1]))
    if tag == MUL:
        return add(mul(d_coord(e[1]), e[2]), mul(e[1], d_coord(e[2])))
    if tag == INV:
        return neg(mul(d_coord(e[1]), mul(inv(e[1]), inv(e[1]))))
    raise AssertionError(e)


class EvalFailure(Exception):
    pass


def interval_eval(e, nlo, nhi, xlo, xhi, counter) -> tuple[Fraction, Fraction]:
    """Mirror of `ExactExpr.intervalEval` with exact rational endpoints."""
    tag = e[0]
    counter[0] += 1
    if tag == CONST:
        return e[1], e[1]
    if tag == VARN:
        return nlo, nhi
    if tag == VARX:
        return xlo, xhi
    if tag == ADD:
        a = interval_eval(e[1], nlo, nhi, xlo, xhi, counter)
        b = interval_eval(e[2], nlo, nhi, xlo, xhi, counter)
        return a[0] + b[0], a[1] + b[1]
    if tag == NEG:
        a = interval_eval(e[1], nlo, nhi, xlo, xhi, counter)
        return -a[1], -a[0]
    if tag == MUL:
        a = interval_eval(e[1], nlo, nhi, xlo, xhi, counter)
        b = interval_eval(e[2], nlo, nhi, xlo, xhi, counter)
        products = (a[0] * b[0], a[0] * b[1], a[1] * b[0], a[1] * b[1])
        return min(products), max(products)
    if tag == INV:
        a = interval_eval(e[1], nlo, nhi, xlo, xhi, counter)
        if a[1] < 0 or 0 < a[0]:
            return 1 / a[1], 1 / a[0]
        raise EvalFailure("interval through zero under inv")
    raise AssertionError(e)


# ---------------------------------------------------------------------------
# The three chart programs, mirroring ExactSplineProgram
# ---------------------------------------------------------------------------


class Payload:
    def __init__(self, atlas_path: Path):
        blob = atlas_path.read_bytes()
        assert blob[:8] == b"BMSPLN01"
        counts = struct.unpack_from("<5Q", blob, 8)
        offset = 48
        arrays = []
        for count in counts:
            arrays.append(struct.unpack_from(f"<{count}d", blob, offset))
            offset += 8 * count
        self.counts = counts
        self.nk, self.xk, self.zk, self.ct, self.cq = arrays

    def coefficient(self, tail: bool, a: int, ni: int, k: int, ci: int) -> Fraction:
        nn, nxt, nz, _, _ = self.counts
        stride = (nz - 1) if tail else (nxt - 1)
        table = self.cq if tail else self.ct
        return Fraction(table[((a * (nn - 1) + ni) * 6 + k) * stride + ci])

    def n_knot(self, i: int) -> Fraction:
        return Fraction(self.nk[i])

    def coord_knot(self, tail: bool, i: int) -> Fraction:
        return Fraction(self.zk[i] if tail else self.xk[i])


def cubic_coefficient(payload, tail, n_cell, power, coord_cell):
    dn = sub(N, C(payload.n_knot(n_cell)))
    e = C(payload.coefficient(tail, 0, n_cell, power, coord_cell))
    for a in range(1, 4):
        e = add(mul(e, dn), C(payload.coefficient(tail, a, n_cell, power, coord_cell)))
    return e


def quintic_jet(coefficients, delta):
    value = coefficients[0]
    for k in range(1, 6):
        value = add(mul(value, delta), coefficients[k])
    first = scale(5, coefficients[0])
    for k, factor in ((1, 4), (2, 3), (3, 2)):
        first = add(mul(first, delta), scale(factor, coefficients[k]))
    first = add(mul(first, delta), coefficients[4])
    second = scale(20, coefficients[0])
    for k, factor in ((1, 12), (2, 6)):
        second = add(mul(second, delta), scale(factor, coefficients[k]))
    second = add(mul(second, delta), scale(2, coefficients[3]))
    return value, first, second


def spline_jet(payload, tail, n_cell, coord_cell, coord_expr):
    knot = payload.coord_knot(tail, coord_cell)
    coefficients = [cubic_coefficient(payload, tail, n_cell, power, coord_cell)
                    for power in range(6)]
    return quintic_jet(coefficients, sub(coord_expr, C(knot)))


SIGMA = div(neg(sqr(sub(N, C(2)))), mul(N, sub(N, C(1))))
B1 = div(sub(C(5), N), sub(N, C(2)))


def tip_state(payload, n_cell, x_cell, x):
    value, first, second = spline_jet(payload, False, n_cell, x_cell, x)
    x2 = sqr(x)
    h = add(add(C(1), mul(SIGMA, x)), mul(x2, value))
    hp = add(SIGMA, add(scale(2, mul(x, value)), mul(x2, first)))
    hpp = add(scale(2, value), add(scale(4, mul(x, first)), mul(x2, second)))
    return h, hp, hpp, value, SIGMA


def tail_state(payload, n_cell, z_cell, z):
    value, first, second = spline_jet(payload, True, n_cell, z_cell, z)
    z2 = sqr(z)
    H = add(add(C(1), mul(B1, z)), mul(z2, value))
    Hz = add(B1, add(scale(2, mul(z, value)), mul(z2, first)))
    Hzz = add(scale(2, value), add(scale(4, mul(z, first)), mul(z2, second)))
    h = mul(z, H)
    hp = neg(mul(z2, add(H, mul(z, Hz))))
    hpp = add(scale(2, mul(mul(z2, z), H)),
              add(scale(4, mul(sqr(z2), Hz)), mul(mul(sqr(z2), z), Hzz)))
    return h, hp, hpp, H, Hz, Hzz


def tip_observables(payload, n_cell, x_cell):
    h, hp, hpp, g, sigma = tip_state(payload, n_cell, x_cell, X)
    x = X
    m = sub(N, C(2))
    m2 = sqr(m)
    u = sub(neg(sigma), mul(x, g))
    k_rad = div(neg(hp), m2)
    k_orb = div(u, m2)
    scalar = add(scale(2, mul(sub(N, C(1)), k_rad)),
                 mul(mul(sub(N, C(1)), m), k_orb))
    phi = div(mul(x, sqr(sub(mul(m, u), hp))), mul(m2, h))
    invariant = sub(add(scalar, phi), C(1))
    return h, hp, invariant


def tail_observables(payload, n_cell, z_cell):
    h, hp, hpp, H, Hz, Hzz = tail_state(payload, n_cell, z_cell, X)
    z = X
    z2 = sqr(z)
    m = sub(N, C(2))
    m2 = sqr(m)
    k_rad = div(neg(hp), m2)
    u = sub(z, mul(z2, H))
    k_orb = div(u, m2)
    scalar = add(scale(2, mul(sub(N, C(1)), k_rad)),
                 mul(mul(sub(N, C(1)), m), k_orb))
    inside = add(m, mul(z, add(mul(sub(C(1), m), H), mul(z, Hz))))
    phi = div(sqr(inside), mul(m2, H))
    invariant = sub(add(scalar, phi), C(1))
    return h, hp, invariant


def blend_observables(payload, n_cell, x_cell, z_cell):
    x = X
    ht, pt, qt, _, _ = tip_state(payload, n_cell, x_cell, x)
    z = div(C(1), x)
    hh, ph, qh, _, _, _ = tail_state(payload, n_cell, z_cell, z)
    s = mul(sub(x, C(8)), C(Fraction(1, 4)))
    s2 = sqr(s)
    w = mul(mul(s2, s), add(C(10), add(scale(-15, s), scale(6, s2))))
    sm1 = sub(s, C(1))
    w1 = scale(Fraction(15, 2), mul(s2, sqr(sm1)))
    one_minus_w = sub(C(1), w)
    h = add(mul(one_minus_w, ht), mul(w, hh))
    hp = add(add(mul(one_minus_w, pt), mul(w, ph)), mul(w1, sub(hh, ht)))
    m = sub(N, C(2))
    m2 = sqr(m)
    k_rad = div(neg(hp), m2)
    u = div(sub(C(1), h), x)
    k_orb = div(u, m2)
    scalar = add(scale(2, mul(sub(N, C(1)), k_rad)),
                 mul(mul(sub(N, C(1)), m), k_orb))
    phi = div(mul(x, sqr(sub(mul(m, u), hp))), mul(m2, h))
    invariant = sub(add(scalar, phi), C(1))
    return h, hp, invariant


# ---------------------------------------------------------------------------
# Certificate preflight
# ---------------------------------------------------------------------------


def centered_range(e, nq, a, b, c, counter):
    """The exact data the kernel certificate recomputes for one observable."""
    e1 = d_coord(e)
    e2 = d_coord(e1)
    v = interval_eval(e, nq, nq, c, c, counter)
    d1 = interval_eval(e1, nq, nq, c, c, counter)
    # The kernel also box-evaluates e and e1 for the InvSafe side conditions.
    interval_eval(e, nq, nq, a, b, counter)
    interval_eval(e1, nq, nq, a, b, counter)
    d2 = interval_eval(e2, nq, nq, a, b, counter)
    delta = (a - c, b - c)
    delta_sq = (Fraction(0), max((a - c) ** 2, (b - c) ** 2))
    half = Fraction(1, 2)
    lo = v[0] + min(d1[0] * delta[0], d1[0] * delta[1],
                    d1[1] * delta[0], d1[1] * delta[1])
    hi = v[1] + max(d1[0] * delta[0], d1[0] * delta[1],
                    d1[1] * delta[0], d1[1] * delta[1])
    q_products = (d2[0] * delta_sq[0], d2[0] * delta_sq[1],
                  d2[1] * delta_sq[0], d2[1] * delta_sq[1])
    lo += half * min(q_products)
    hi += half * max(q_products)
    return (lo, hi), (size(e), size(e1), size(e2))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, default=DEFAULT_SOURCE)
    parser.add_argument("--atlas", type=Path, default=DEFAULT_ATLAS)
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()

    payload = Payload(args.atlas)
    paths = load_paths(args.source)
    report: dict = {"schema": 1, "dimensions": {}}
    total_ok = 0
    total = 0
    started = time.perf_counter()

    for n in DIMENSIONS:
        nq = Fraction(n)
        ok = 0
        failures = []
        operations = 0
        sizes = None
        for index, row in enumerate(paths[n]):
            raw = row["raw"]
            chart = row["chart"]
            n_cell = int(raw["n_index"])
            c_cell = int(raw["coord_index"])
            if chart == 0:
                exprs = tip_observables(payload, n_cell, c_cell)
                a, b = row["x_lo"], row["x_hi"]
            elif chart == 1:
                exprs = blend_observables(payload, n_cell, c_cell,
                                          int(raw["coord_index_2"]))
                a, b = row["x_lo"], row["x_hi"]
            else:
                exprs = tail_observables(payload, n_cell, c_cell)
                a, b = 1 / row["x_hi"], 1 / row["x_lo"]
            c = (a + b) / 2
            targets = (
                (dyadic(raw["h_lo"]), dyadic(raw["h_hi"])),
                (dyadic(raw["hp_lo"]), dyadic(raw["hp_hi"])),
                (dyadic(raw["invariant_lo"]), dyadic(raw["invariant_hi"])),
            )
            counter = [0]
            row_ok = True
            row_fail = []
            try:
                for name, e, target in zip(("h", "hXi", "invariantError"),
                                           exprs, targets):
                    rng, sizes = centered_range(e, nq, a, b, c, counter)
                    if not (target[0] <= rng[0] and rng[1] <= target[1]):
                        row_ok = False
                        row_fail.append(name)
            except EvalFailure as failure:
                row_ok = False
                row_fail.append(f"eval: {failure}")
            operations += counter[0]
            if row_ok:
                ok += 1
            elif len(failures) < 10:
                failures.append({"index": index, "chart": chart,
                                 "components": row_fail})
        report["dimensions"][str(n)] = {
            "cells": len(paths[n]),
            "cells_fitting": ok,
            "interval_operations": operations,
            "failures_head": failures,
        }
        total_ok += ok
        total += len(paths[n])

    report["summary"] = {
        "cells_fitting": total_ok,
        "cells_total": total,
        "pure_reduction_format_viable": total_ok == total,
    }
    rendered = json.dumps(report, indent=2, ensure_ascii=False) + "\n"
    if args.check:
        if not args.output.is_file() or \
                args.output.read_text(encoding="utf-8") != rendered:
            raise SystemExit(f"preflight differs or missing: {args.output}")
        print(f"PASS: scalar 1D certificate preflight matches {args.output}")
        return 0
    args.output.write_text(rendered, encoding="utf-8", newline="\n")
    elapsed = time.perf_counter() - started
    print(json.dumps(report["summary"], indent=2))
    for n in DIMENSIONS:
        item = report["dimensions"][str(n)]
        print(f"n={n} fitting={item['cells_fitting']}/{item['cells']} "
              f"ops={item['interval_operations']} "
              f"failures={item['failures_head'][:3]}")
    print(f"elapsed={elapsed:.1f}s")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
