#!/usr/bin/env python3
"""Prototype an exact fixed-dyadic replay of the C++ centered AD2 evaluator."""
from __future__ import annotations

import argparse
import csv
import gzip
import struct
import time
from dataclasses import dataclass
from fractions import Fraction
from pathlib import Path


I = tuple[int, int]


class Fixed:
    def __init__(self, precision: int):
        self.p = precision
        self.scale = 1 << precision
        self.scale2 = 1 << (2 * precision)
        self.operations = 0

    @staticmethod
    def floor_fraction(value: Fraction) -> int:
        return value.numerator // value.denominator

    @staticmethod
    def ceil_fraction(value: Fraction) -> int:
        return -((-value.numerator) // value.denominator)

    def fraction(self, value: float) -> Fraction:
        return Fraction.from_float(value)

    def point_fraction(self, value: Fraction) -> I:
        scaled = value * self.scale
        return self.floor_fraction(scaled), self.ceil_fraction(scaled)

    def point(self, value: float) -> I:
        return self.point_fraction(self.fraction(value))

    def interval(self, lower: float, upper: float) -> I:
        return self.point(lower)[0], self.point(upper)[1]

    def add(self, left: I, right: I) -> I:
        self.operations += 1
        return left[0] + right[0], left[1] + right[1]

    def neg(self, value: I) -> I:
        self.operations += 1
        return -value[1], -value[0]

    def sub(self, left: I, right: I) -> I:
        self.operations += 1
        return left[0] - right[1], left[1] - right[0]

    def mul(self, left: I, right: I) -> I:
        self.operations += 1
        products = (
            left[0] * right[0], left[0] * right[1],
            left[1] * right[0], left[1] * right[1],
        )
        return min(products) // self.scale, -((-max(products)) // self.scale)

    def inv(self, value: I) -> I:
        self.operations += 1
        if value[0] <= 0 <= value[1]:
            raise ZeroDivisionError("fixed interval contains zero")
        lower = Fraction(self.scale2, value[1])
        upper = Fraction(self.scale2, value[0])
        return self.floor_fraction(lower), self.ceil_fraction(upper)

    def div(self, left: I, right: I) -> I:
        return self.mul(left, self.inv(right))

    def sqr(self, value: I) -> I:
        # Match MPFI's dependency-aware square rather than generic x*x.
        self.operations += 1
        if value[0] <= 0 <= value[1]:
            lower = 0
        else:
            lower = min(value[0] * value[0], value[1] * value[1]) // self.scale
        upper_product = max(value[0] * value[0], value[1] * value[1])
        return lower, -((-upper_product) // self.scale)

    def half(self, value: I) -> I:
        self.operations += 1
        return value[0] // 2, -((-value[1]) // 2)

    def fits_binary64(self, value: I, lower: float, upper: float) -> bool:
        exact_lower = self.fraction(lower) * self.scale
        exact_upper = self.fraction(upper) * self.scale
        return exact_lower <= value[0] and value[1] <= exact_upper


@dataclass(frozen=True)
class AD2:
    v: I
    n: I
    x: I
    nn: I
    nx: I
    xx: I


class Evaluator:
    def __init__(self, fixed: Fixed, atlas_path: Path):
        self.f = fixed
        payload = atlas_path.read_bytes()
        if payload[:8] != b"BMSPLN01":
            raise ValueError("bad atlas magic")
        self.counts = struct.unpack_from("<5Q", payload, 8)
        offset = 48
        arrays = []
        for count in self.counts:
            arrays.append(struct.unpack_from(f"<{count}d", payload, offset))
            offset += 8 * count
        self.nk, self.xk, self.zk, self.ct, self.cq = arrays
        self.zero = self.f.point(0.0)
        self.one = self.f.point(1.0)

    def C(self, value: float) -> AD2:
        z = self.zero
        return AD2(self.f.point(value), z, z, z, z, z)

    def Var(self, lower: float, upper: float, axis: int) -> AD2:
        z = self.zero
        return AD2(
            self.f.interval(lower, upper),
            self.one if axis == 0 else z,
            self.one if axis == 1 else z,
            z, z, z,
        )

    def Add(self, a: AD2, b: AD2) -> AD2:
        q = self.f.add
        return AD2(q(a.v, b.v), q(a.n, b.n), q(a.x, b.x),
                   q(a.nn, b.nn), q(a.nx, b.nx), q(a.xx, b.xx))

    def Sub(self, a: AD2, b: AD2) -> AD2:
        q = self.f.sub
        return AD2(q(a.v, b.v), q(a.n, b.n), q(a.x, b.x),
                   q(a.nn, b.nn), q(a.nx, b.nx), q(a.xx, b.xx))

    def Neg(self, a: AD2) -> AD2:
        q = self.f.neg
        return AD2(q(a.v), q(a.n), q(a.x), q(a.nn), q(a.nx), q(a.xx))

    def MulD(self, a: AD2, scalar: float) -> AD2:
        s = self.f.point(scalar)
        q = self.f.mul
        return AD2(q(a.v, s), q(a.n, s), q(a.x, s),
                   q(a.nn, s), q(a.nx, s), q(a.xx, s))

    def AddD(self, a: AD2, scalar: float) -> AD2:
        return AD2(self.f.add(a.v, self.f.point(scalar)), a.n, a.x,
                   a.nn, a.nx, a.xx)

    def SubD(self, a: AD2, scalar: float) -> AD2:
        return AD2(self.f.sub(a.v, self.f.point(scalar)), a.n, a.x,
                   a.nn, a.nx, a.xx)

    def DSub(self, scalar: float, a: AD2) -> AD2:
        return AD2(self.f.sub(self.f.point(scalar), a.v), self.f.neg(a.n),
                   self.f.neg(a.x), self.f.neg(a.nn), self.f.neg(a.nx),
                   self.f.neg(a.xx))

    def Mul(self, a: AD2, b: AD2) -> AD2:
        f = self.f
        v = f.mul(a.v, b.v)
        n = f.add(f.mul(a.n, b.v), f.mul(a.v, b.n))
        x = f.add(f.mul(a.x, b.v), f.mul(a.v, b.x))
        nn = f.add(f.add(f.mul(a.nn, b.v),
                         f.mul(f.mul(a.n, b.n), f.point(2.0))),
                   f.mul(a.v, b.nn))
        nx = f.add(f.add(f.add(f.mul(a.nx, b.v), f.mul(a.n, b.x)),
                         f.mul(a.x, b.n)), f.mul(a.v, b.nx))
        xx = f.add(f.add(f.mul(a.xx, b.v),
                         f.mul(f.mul(a.x, b.x), f.point(2.0))),
                   f.mul(a.v, b.xx))
        return AD2(v, n, x, nn, nx, xx)

    def Inv(self, a: AD2) -> AD2:
        f = self.f
        inverse = f.inv(a.v)
        inverse2 = f.sqr(inverse)
        inverse3 = f.mul(inverse2, inverse)
        n = f.neg(f.mul(a.n, inverse2))
        x = f.neg(f.mul(a.x, inverse2))
        nn = f.sub(f.mul(f.mul(f.sqr(a.n), inverse3), f.point(2.0)),
                   f.mul(a.nn, inverse2))
        nx = f.sub(f.mul(f.mul(f.mul(a.n, a.x), inverse3), f.point(2.0)),
                   f.mul(a.nx, inverse2))
        xx = f.sub(f.mul(f.mul(f.sqr(a.x), inverse3), f.point(2.0)),
                   f.mul(a.xx, inverse2))
        return AD2(inverse, n, x, nn, nx, xx)

    def Div(self, a: AD2, b: AD2) -> AD2:
        return self.Mul(a, self.Inv(b))

    def Sqr(self, a: AD2) -> AD2:
        return self.Mul(a, a)

    def DDiv(self, scalar: float, a: AD2) -> AD2:
        return self.Div(self.C(scalar), a)

    def coefficient(self, tail: bool, a: int, ni: int, k: int, ci: int) -> float:
        nn, nxt, nz, _, _ = self.counts
        stride = nz - 1 if tail else nxt - 1
        table = self.cq if tail else self.ct
        return table[(((a * (nn - 1) + ni) * 6 + k) * stride + ci)]

    def coefficients(self, tail: bool, ni: int, ci: int, n: AD2) -> list[AD2]:
        delta = self.SubD(n, self.nk[ni])
        result = []
        for k in range(6):
            value = self.C(self.coefficient(tail, 0, ni, k, ci))
            for a in range(1, 4):
                value = self.Add(self.Mul(value, delta),
                                 self.C(self.coefficient(tail, a, ni, k, ci)))
            result.append(value)
        return result

    def quintic(self, coefficients: list[AD2], delta: AD2) -> tuple[AD2, AD2, AD2]:
        value = coefficients[0]
        for k in range(1, 6):
            value = self.Add(self.Mul(value, delta), coefficients[k])
        first = self.MulD(coefficients[0], 5.0)
        for k, scalar in ((1, 4.0), (2, 3.0), (3, 2.0), (4, 1.0)):
            first = self.Add(self.Mul(first, delta), self.MulD(coefficients[k], scalar))
        second = self.MulD(coefficients[0], 20.0)
        for k, scalar in ((1, 12.0), (2, 6.0), (3, 2.0)):
            second = self.Add(self.Mul(second, delta), self.MulD(coefficients[k], scalar))
        return value, first, second

    def sigma(self, n: AD2) -> AD2:
        return self.Div(self.Neg(self.Sqr(self.SubD(n, 2.0))),
                        self.Mul(n, self.SubD(n, 1.0)))

    def b1(self, n: AD2) -> AD2:
        return self.Div(self.DSub(5.0, n), self.SubD(n, 2.0))

    def tip_state(self, row: dict[str, str], n: AD2, x: AD2):
        ni, ci = int(row["n_index"]), int(row["coord_index"])
        delta = self.SubD(x, self.xk[ci])
        g, gp, gpp = self.quintic(self.coefficients(False, ni, ci, n), delta)
        sigma, x2 = self.sigma(n), self.Sqr(x)
        h = self.Add(self.Add(self.C(1.0), self.Mul(sigma, x)), self.Mul(x2, g))
        hp = self.Add(sigma, self.Add(self.MulD(self.Mul(x, g), 2.0), self.Mul(x2, gp)))
        hpp = self.Add(self.MulD(g, 2.0),
                        self.Add(self.MulD(self.Mul(x, gp), 4.0), self.Mul(x2, gpp)))
        return h, hp, hpp, g, sigma, self.C(0.0)

    def tail_state(self, row: dict[str, str], n: AD2, z: AD2, ci: int):
        ni = int(row["n_index"])
        delta = self.SubD(z, self.zk[ci])
        q, qp, qpp = self.quintic(self.coefficients(True, ni, ci, n), delta)
        b1, z2 = self.b1(n), self.Sqr(z)
        cap_h = self.Add(self.Add(self.C(1.0), self.Mul(b1, z)), self.Mul(z2, q))
        hz = self.Add(b1, self.Add(self.MulD(self.Mul(z, q), 2.0), self.Mul(z2, qp)))
        hzz = self.Add(self.MulD(q, 2.0),
                       self.Add(self.MulD(self.Mul(z, qp), 4.0), self.Mul(z2, qpp)))
        h = self.Mul(z, cap_h)
        hp = self.Neg(self.Mul(z2, self.Add(cap_h, self.Mul(z, hz))))
        z3, z4 = self.Mul(z2, z), self.Sqr(z2)
        z5 = self.Mul(z4, z)
        hpp = self.Add(self.MulD(self.Mul(z3, cap_h), 2.0),
                        self.Add(self.MulD(self.Mul(z4, hz), 4.0), self.Mul(z5, hzz)))
        return h, hp, hpp, cap_h, hz, hzz

    def blend_weights(self, coordinate: AD2) -> tuple[AD2, ...]:
        s = self.MulD(self.SubD(coordinate, 8.0), 0.25)
        s2 = self.Sqr(s)
        s3 = self.Mul(s2, s)
        w = self.Mul(s3, self.Add(self.C(10.0),
            self.Add(self.MulD(s, -15.0), self.MulD(s2, 6.0))))
        sm1 = self.SubD(s, 1.0)
        w1 = self.MulD(self.Mul(s2, self.Sqr(sm1)), 7.5)
        w2 = self.MulD(self.Mul(self.Mul(s, sm1), self.SubD(self.MulD(s, 2.0), 1.0)), 3.75)
        one_minus_w = self.DSub(1.0, w)
        return w, one_minus_w, w1, w2

    def blend_profile(self, weights: tuple[AD2, ...], tip: tuple[AD2, ...],
                      tail: tuple[AD2, ...]) -> tuple[AD2, ...]:
        w, one_minus_w, w1, w2 = weights
        ht, pt, qt = tip[:3]
        hh, ph, qh = tail[:3]
        h = self.Add(self.Mul(one_minus_w, ht), self.Mul(w, hh))
        hp = self.Add(self.Add(self.Mul(one_minus_w, pt), self.Mul(w, ph)),
                      self.Mul(w1, self.Sub(hh, ht)))
        hpp = self.Add(self.Add(self.Mul(one_minus_w, qt), self.Mul(w, qh)),
                       self.Add(self.MulD(self.Mul(w1, self.Sub(ph, pt)), 2.0),
                                self.Mul(w2, self.Sub(hh, ht))))
        return h, hp, hpp

    def outputs(self, row: dict[str, str], n: AD2, coordinate: AD2) -> tuple[AD2, ...]:
        chart = int(row["chart"])
        if chart == 0:
            h, hp, hpp, g, sigma, _ = self.tip_state(row, n, coordinate)
            m, m2 = self.SubD(n, 2.0), self.Sqr(self.SubD(n, 2.0))
            raw = self.Sub(self.Sub(
                self.MulD(self.Mul(self.Mul(self.Sqr(coordinate), h), hpp), 2.0),
                self.Mul(self.Mul(m, h), self.SubD(h, 1.0))),
                self.Mul(self.Mul(coordinate, hp), self.Sub(self.Mul(coordinate, hp), m)))
            residual = self.Div(self.Mul(self.Sqr(self.AddD(coordinate, 1.0)), raw), m)
            u = self.Sub(self.Neg(sigma), self.Mul(coordinate, g))
            k_rad, k_orb = self.Div(self.Neg(hp), m2), self.Div(u, m2)
            nm1 = self.SubD(n, 1.0)
            scalar = self.Add(self.MulD(self.Mul(nm1, k_rad), 2.0),
                              self.Mul(self.Mul(nm1, m), k_orb))
            phi = self.Div(self.Mul(coordinate, self.Sqr(self.Sub(self.Mul(m, u), hp))),
                           self.Mul(m2, h))
            invariant = self.SubD(self.Add(scalar, phi), 1.0)
        elif chart == 2:
            ci = int(row["coord_index"])
            h, hp, hpp, cap_h, hz, hzz = self.tail_state(row, n, coordinate, ci)
            m, m2, z2 = self.SubD(n, 2.0), self.Sqr(self.SubD(n, 2.0)), self.Sqr(coordinate)
            core = self.Sub(self.Add(self.Add(
                self.MulD(self.Mul(self.Mul(z2, cap_h), hzz), 2.0),
                self.MulD(self.Mul(self.Mul(coordinate, cap_h), hz), 6.0)),
                self.Mul(self.DSub(5.0, n), self.Sqr(cap_h))),
                self.Add(self.Mul(m, hz), self.Mul(z2, self.Sqr(hz))))
            residual = self.Div(self.Mul(self.Sqr(self.AddD(coordinate, 1.0)), core), m)
            k_rad = self.Div(self.Neg(hp), m2)
            u = self.Sub(coordinate, self.Mul(z2, cap_h))
            k_orb = self.Div(u, m2)
            nm1 = self.SubD(n, 1.0)
            scalar = self.Add(self.MulD(self.Mul(nm1, k_rad), 2.0),
                              self.Mul(self.Mul(nm1, m), k_orb))
            inside = self.Add(m, self.Mul(coordinate,
                self.Add(self.Mul(self.DSub(1.0, m), cap_h), self.Mul(coordinate, hz))))
            phi = self.Div(self.Sqr(inside), self.Mul(m2, cap_h))
            invariant = self.SubD(self.Add(scalar, phi), 1.0)
        else:
            tip = self.tip_state(row, n, coordinate)
            z = self.DDiv(1.0, coordinate)
            tail = self.tail_state(row, n, z, int(row["coord_index_2"]))
            h, hp, hpp = self.blend_profile(self.blend_weights(coordinate), tip, tail)
            m, m2 = self.SubD(n, 2.0), self.Sqr(self.SubD(n, 2.0))
            raw = self.Sub(self.Sub(
                self.MulD(self.Mul(self.Mul(self.Sqr(coordinate), h), hpp), 2.0),
                self.Mul(self.Mul(m, h), self.SubD(h, 1.0))),
                self.Mul(self.Mul(coordinate, hp), self.Sub(self.Mul(coordinate, hp), m)))
            residual = self.Div(self.Mul(self.Sqr(self.AddD(coordinate, 1.0)), raw), m)
            k_rad = self.Div(self.Neg(hp), m2)
            u = self.Div(self.DSub(1.0, h), coordinate)
            k_orb = self.Div(u, m2)
            nm1 = self.SubD(n, 1.0)
            scalar = self.Add(self.MulD(self.Mul(nm1, k_rad), 2.0),
                              self.Mul(self.Mul(nm1, m), k_orb))
            phi = self.Div(self.Mul(coordinate, self.Sqr(self.Sub(self.Mul(m, u), hp))),
                           self.Mul(m2, h))
            invariant = self.SubD(self.Add(scalar, phi), 1.0)
        return residual, invariant, h, hp, k_rad, k_orb

    def centered(self, row: dict[str, str],
                 n_bounds: tuple[float, float] | None = None,
                 coordinate_bounds: tuple[float, float] | None = None,
                 address: tuple[int, int, int] | None = None) -> tuple[I, ...]:
        if address is not None:
            row = dict(row)
            row["n_index"] = str(address[0])
            row["coord_index"] = str(address[1])
            row["coord_index_2"] = str(address[2])
        nlo, nhi = n_bounds or (
            float.fromhex(row["n_lo"]), float.fromhex(row["n_hi"]))
        clo, chi = coordinate_bounds or (
            float.fromhex(row["coord_lo"]), float.fromhex(row["coord_hi"]))
        nm, cm = 0.5 * (nlo + nhi), 0.5 * (clo + chi)
        full = self.outputs(row, self.Var(nlo, nhi, 0), self.Var(clo, chi, 1))
        mid = self.outputs(row, self.Var(nm, nm, 0), self.Var(cm, cm, 1))
        dn = self.f.sub(self.f.interval(nlo, nhi), self.f.point(nm))
        dc = self.f.sub(self.f.interval(clo, chi), self.f.point(cm))
        dn2, dc2, dnc = self.f.sqr(dn), self.f.sqr(dc), self.f.mul(dn, dc)
        result = []
        for full_output, mid_output in zip(full, mid):
            linear = self.f.add(mid_output.v, self.f.add(
                self.f.mul(mid_output.n, dn), self.f.mul(mid_output.x, dc)))
            remainder = self.f.add(
                self.f.half(self.f.mul(full_output.nn, dn2)),
                self.f.add(self.f.mul(full_output.nx, dnc),
                           self.f.half(self.f.mul(full_output.xx, dc2))))
            result.append(self.f.add(linear, remainder))
        return tuple(result)


OUTPUT_FIELDS = (
    ("res_lo", "res_hi"), ("invariant_lo", "invariant_hi"),
    ("h_lo", "h_hi"), ("hp_lo", "hp_hi"),
    ("k_rad_lo", "k_rad_hi"), ("k_orb_lo", "k_orb_hi"),
)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--source", type=Path, default=Path("external/mpfi_box_certificate.csv.gz"))
    parser.add_argument("--atlas", type=Path,
                        default=Path("external/mpfi_reproducer/results/atlas_data.bin"))
    parser.add_argument("--precision", type=int, default=192)
    parser.add_argument("--start", type=int, default=0)
    parser.add_argument("--count", type=int, default=512)
    args = parser.parse_args()
    fixed = Fixed(args.precision)
    evaluator = Evaluator(fixed, args.atlas)
    opener = gzip.open if args.source.suffix == ".gz" else open
    started = time.perf_counter()
    checked = failed = 0
    first_failures = []
    with opener(args.source, "rt", encoding="ascii", newline="") as handle:
        reader = csv.DictReader(handle)
        for index, row in enumerate(reader):
            if index < args.start:
                continue
            if checked >= args.count:
                break
            outputs = evaluator.centered(row)
            checks = [fixed.fits_binary64(value, float.fromhex(row[lo]),
                                          float.fromhex(row[hi]))
                      for value, (lo, hi) in zip(outputs, OUTPUT_FIELDS)]
            if not all(checks):
                failed += 1
                if len(first_failures) < 10:
                    first_failures.append((index, [i for i, ok in enumerate(checks) if not ok]))
            checked += 1
    elapsed = time.perf_counter() - started
    print(f"precision={args.precision} rows={checked} failed={failed} "
          f"ops={fixed.operations} seconds={elapsed:.3f} rows_per_sec={checked/elapsed:.2f}")
    if first_failures:
        print("first_failures=", first_failures)
    return 0 if failed == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
