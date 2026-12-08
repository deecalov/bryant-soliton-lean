#!/usr/bin/env python3
"""Recompute the warped-product soliton reduction from the metric itself.

`BryantVerification/SolitonReduction.lean` proves, inside the kernel, that
the two components

    radial     :  varphi * f'' - (n-1) * varphi''
    spherical  :  varphi * varphi' * f' - varphi * varphi''
                    - (n-2) * (varphi'^2 - 1)

reduce under `xi = varphi^2`, `h = (varphi')^2` to `familyResidual = 0`.
What Lean cannot state is that those two components *are* `Ric + Hess f = 0`
for the rotationally symmetric metric

    g = dr^2 + varphi(r)^2 g_{S^{n-1}} ,

because this Mathlib has no curvature tensor.  That step is therefore an
external assumption, and this script is its audit: for every certified
dimension it recomputes `Ric + Hess f` directly from the metric components
in explicit polar coordinates, using only the textbook definitions

    Gamma^k_ij = 1/2 g^{kl} ( d_i g_jl + d_j g_il - d_l g_ij )
    Ric_ij     = d_k Gamma^k_ij - d_j Gamma^k_ik
                   + Gamma^k_km Gamma^m_ij - Gamma^k_jm Gamma^m_ik
    Hess f_ij  = d_i d_j f - Gamma^k_ij d_k f

and checks that the result is exactly the two components used in Lean:
the radial entry equals `radial / varphi`, every angular diagonal entry
equals `spherical` times its own metric factor, and every off-diagonal
entry vanishes.

The sphere is covered by the standard polar chart
`g_{S^{n-1}} = dth_1^2 + sin^2(th_1) dth_2^2 + ...`, which is a chart on a
dense open set; the identity is between smooth functions, so this suffices.

Run with `--check` to verify the stored receipt.
"""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path

import sympy as sp

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_RECEIPT = ROOT / "external" / "WARPED_SOLITON_REDUCTION_AUDIT.json"
DIMENSIONS = (3, 4, 5, 6)


def audit_dimension(n: int, perturb=None) -> dict:
    """Recompute `Ric + Hess f` for `g = dr^2 + varphi^2 g_{S^{n-1}}`.

    `perturb`, when given, maps the claimed `(radial, spherical)` pair to a
    modified pair; the negative control uses it to confirm that a wrong
    coefficient really is rejected.  Mismatches are reported in the returned
    dict rather than raised, so both callers can inspect them.
    """
    r = sp.Symbol("r", real=True)
    angles = sp.symbols(f"th1:{n}", real=True)          # th1 .. th_{n-1}
    coords = [r, *angles]
    varphi = sp.Function("varphi", positive=True)(r)
    f = sp.Function("f")(r)

    # Diagonal metric: 1, varphi^2, varphi^2 sin^2(th1), varphi^2 sin^2(th1) sin^2(th2), ...
    factors = [sp.Integer(1)]
    for k in range(1, n):
        factor = sp.Integer(1)
        for j in range(k - 1):
            factor *= sp.sin(angles[j]) ** 2
        factors.append(varphi ** 2 * factor)
    g = sp.diag(*factors)
    ginv = sp.diag(*[1 / e for e in factors])

    def christoffel(k, i, j):
        # The metric is diagonal, so the sum over `l` in
        # `1/2 g^{kl} (d_i g_jl + d_j g_il - d_l g_ij)` keeps only `l = k`.
        return ginv[k, k] * (sp.diff(g[j, k], coords[i])
                             + sp.diff(g[i, k], coords[j])
                             - sp.diff(g[i, j], coords[k])) / 2

    gam = [[[sp.simplify(christoffel(k, i, j)) for j in range(n)]
            for i in range(n)] for k in range(n)]

    def ricci(i, j):
        e = 0
        for k in range(n):
            e += sp.diff(gam[k][i][j], coords[k]) - sp.diff(gam[k][i][k], coords[j])
            for m in range(n):
                e += gam[k][k][m] * gam[m][i][j] - gam[k][j][m] * gam[m][i][k]
        return sp.simplify(e)

    def hess(i, j):
        return sp.simplify(sp.diff(f, coords[i], coords[j])
                           - sum(gam[k][i][j] * sp.diff(f, coords[k])
                                 for k in range(n)))

    dF, ddF = sp.diff(varphi, r), sp.diff(varphi, r, 2)
    df, ddf = sp.diff(f, r), sp.diff(f, r, 2)
    radial = varphi * ddf - (n - 1) * ddF
    spherical = varphi * dF * df - varphi * ddF - (n - 2) * (dF ** 2 - 1)
    if perturb is not None:
        radial, spherical = perturb(n, radial, spherical, varphi, dF, ddF, df, ddf)

    offdiag_zero = 0
    diag_checks = []
    mismatches = []
    for i in range(n):
        for j in range(n):
            e = sp.simplify(ricci(i, j) + hess(i, j))
            if i != j:
                if sp.simplify(e) == 0:
                    offdiag_zero += 1
                else:
                    mismatches.append(f"off-diagonal ({i},{j}) is nonzero")
                continue
            if i == 0:
                residue = sp.simplify(e * varphi - radial)
                diag_checks.append(("radial", 0, residue == 0))
            else:
                residue = sp.simplify(e - spherical * factors[i] / varphi ** 2)
                diag_checks.append(("spherical", i, residue == 0))
            if residue != 0:
                mismatches.append(f"diagonal ({i},{i}) does not match")

    return {
        "n": n,
        "coordinates": ["r"] + [str(a) for a in angles],
        "metric_diagonal": [sp.srepr(e) for e in factors],
        "offdiagonal_entries_checked_zero": offdiag_zero,
        "diagonal_entries_matched": len(diag_checks),
        "radial_component": sp.srepr(radial),
        "spherical_component": sp.srepr(spherical),
        "all_match": not mismatches and all(ok for _, _, ok in diag_checks),
        "mismatches": mismatches,
    }


# Negative control.  Each entry perturbs one coefficient of the claimed
# components; the audit must reject every one of them.  Without this a green
# run would only mean "the comparison ran", not "the comparison discriminates".
MUTATIONS = {
    "radial: (n-1) -> (n-2)":
        lambda n, rad, sph, F, dF, ddF, df, ddf:
            (F * ddf - (n - 2) * ddF, sph),
    "radial: sign of the varphi'' term":
        lambda n, rad, sph, F, dF, ddF, df, ddf:
            (F * ddf + (n - 1) * ddF, sph),
    "spherical: (n-2) -> (n-1)":
        lambda n, rad, sph, F, dF, ddF, df, ddf:
            (rad, F * dF * df - F * ddF - (n - 1) * (dF ** 2 - 1)),
    "spherical: drop the +1 (the sphere's own curvature)":
        lambda n, rad, sph, F, dF, ddF, df, ddf:
            (rad, F * dF * df - F * ddF - (n - 2) * dF ** 2),
    "spherical: drop the potential term":
        lambda n, rad, sph, F, dF, ddF, df, ddf:
            (rad, -F * ddF - (n - 2) * (dF ** 2 - 1)),
}


def run_negative_control(n: int) -> list[dict]:
    """Confirm the comparison rejects each perturbed coefficient."""
    outcome = []
    for label, mutate in sorted(MUTATIONS.items()):
        item = audit_dimension(n, perturb=mutate)
        if item["all_match"]:
            raise SystemExit(
                f"negative control failed: n={n} accepted a wrong "
                f"coefficient ({label}); the audit is vacuous")
        outcome.append({"mutation": label, "rejected": True,
                        "reason": item["mismatches"][0]})
    return outcome


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--receipt", type=Path, default=DEFAULT_RECEIPT)
    parser.add_argument("--dimensions", type=int, nargs="*",
                        default=list(DIMENSIONS))
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()

    results = [audit_dimension(n) for n in args.dimensions]
    if not all(item["all_match"] for item in results):
        failed = [item for item in results if not item["all_match"]]
        raise SystemExit(f"dimension {failed[0]['n']} failed to match: "
                         f"{failed[0]['mismatches']}")
    control = run_negative_control(min(args.dimensions))

    payload = {
        "schema": "warped-soliton-reduction-audit/1",
        "claim": ("Ric + Hess f for g = dr^2 + varphi^2 g_{S^{n-1}} equals the "
                  "radial and spherical components used by "
                  "BryantVerification/SolitonReduction.lean"),
        "definitions_used": ["christoffel-second-kind", "ricci-contraction",
                             "hessian-with-connection"],
        "not_kernel_checked": ("this Mathlib has no curvature tensor, so the "
                               "identification of these formulas with Ric is "
                               "external by construction"),
        "sympy_version": sp.__version__,
        "dimensions": results,
        "negative_control": {"dimension": min(args.dimensions),
                             "mutations_rejected": control},
    }
    text = json.dumps(payload, indent=2, sort_keys=True) + "\n"
    digest = hashlib.sha256(text.encode("utf-8")).hexdigest()

    if args.check:
        if not args.receipt.is_file():
            raise SystemExit(f"missing receipt: {args.receipt}")
        stored = args.receipt.read_text(encoding="utf-8")
        if stored != text:
            raise SystemExit(f"receipt differs: {args.receipt}")
        print(f"PASS: warped soliton reduction recomputed for "
              f"n={args.dimensions}; {len(control)} perturbed coefficients "
              f"rejected; receipt sha256 {digest[:16]}")
    else:
        args.receipt.parent.mkdir(parents=True, exist_ok=True)
        args.receipt.write_text(text, encoding="utf-8", newline="\n")
        print(f"wrote {args.receipt} (sha256 {digest[:16]})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
