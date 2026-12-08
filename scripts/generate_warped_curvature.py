"""Generates the warped-metric curvature modules.

For each certified dimension `n` this emits
`BryantVerification/Generated/WarpedCurvature/N{n}.lean`, which computes
`Ric + Hess f` for the rotationally symmetric metric
`dr^2 + phi(r)^2 g_{S^{n-1}}` with an abstract twice-differentiable profile
and a radial potential, and shows the result is exactly the two components
that `SolitonReduction.lean` takes as input.

Run with --check to verify the committed files are current.
"""
import sys, pathlib

S  = lambda j: "Real.sin (y %d)" % j
C  = lambda j: "Real.cos (y %d)" % j
Sx = lambda j: "Real.sin (x %d)" % j
NUM = ['zero','one','two','three','four','five','six','seven','eight']

def sinsq_prod(js, var="y"):
    return " * ".join("Real.sin (%s %d) ^ 2" % (var, j) for j in js)

def metric_diag(n, var="x"):
    out = ["1"]
    for k in range(1, n):
        p = sinsq_prod(range(1, k), var)
        out.append("\u03c6 (%s 0) ^ 2" % var + (" * " + p if p else ""))
    return out

def gamma_entry(n, k, i, j):
    # Gamma^0_kk = -(phi * phi1 * P_k),  k >= 1
    if k == 0 and i == j and i >= 1:
        p = sinsq_prod(range(1, i))
        return "-(\u03c6 (y 0) * \u03c61 (y 0)" + (" * " + p if p else "") + ")"
    # Gamma^k_0k = Gamma^k_k0 = phi1/phi,  k >= 1
    if k >= 1 and ((i == 0 and j == k) or (i == k and j == 0)):
        return "\u03c61 (y 0) / \u03c6 (y 0)"
    # Gamma^m_kk = -(s_m c_m * prod_{m<j<k} s_j^2),  1 <= m < k
    if 1 <= k and i == j and k < i:
        p = sinsq_prod(range(k + 1, i))
        return "-(%s * %s" % (S(k), C(k)) + (" * " + p if p else "") + ")"
    # Gamma^k_mk = Gamma^k_km = c_m/s_m,  1 <= m < k
    if k >= 2 and ((i == k and 1 <= j < k) or (j == k and 1 <= i < k)):
        m = j if i == k else i
        return "%s / %s" % (C(m), S(m))
    return "0"

def vec(items, ind):
    return "![" + (",\n" + " " * ind).join(items) + "]"

def gen(n):
    A = "W%d" % n
    L = []
    L.append("/-! ## Generated: the warped metric in dimension %d -/" % n)
    L.append("")
    d = metric_diag(n)
    rows = [vec([d[k] if c == k else "0" for c in range(n)], 14) for k in range(n)]
    L.append("noncomputable def g%s (\u03c6 : \u211d \u2192 \u211d) (x : Fin %d \u2192 \u211d) : Matrix (Fin %d) (Fin %d) \u211d :=" % (A, n, n, n))
    L.append("  Matrix.of " + vec(rows, 12)); L.append("")
    rows = [vec([("1" if k == 0 else "(%s)\u207b\u00b9" % d[k]) if c == k else "0" for c in range(n)], 14) for k in range(n)]
    L.append("noncomputable def gInv%s (\u03c6 : \u211d \u2192 \u211d) (x : Fin %d \u2192 \u211d) : Matrix (Fin %d) (Fin %d) \u211d :=" % (A, n, n, n))
    L.append("  Matrix.of " + vec(rows, 12)); L.append("")
    blocks = [vec([vec([gamma_entry(n, k, i, j) for j in range(n)], 8) for i in range(n)], 6) for k in range(n)]
    L.append("noncomputable def gam%s (\u03c6 \u03c61 : \u211d \u2192 \u211d) (y : Fin %d \u2192 \u211d) (k i j : Fin %d) : \u211d :=" % (A, n, n))
    L.append("  " + vec(blocks, 4) + " k i j"); L.append("")
    # update lemmas for coordinates that occur in the metric: 0 .. n-2
    for i in range(n):
        for j in range(n - 1):
            nm = "upd%s_%d_%d" % (A, i, j)
            if i == j:
                L.append("@[simp] lemma %s (x : Fin %d \u2192 \u211d) (t : \u211d) : Function.update x %d t %d = t :=" % (nm, n, i, j))
                L.append("  Function.update_self %d t x" % i)
            else:
                L.append("@[simp] lemma %s (x : Fin %d \u2192 \u211d) (t : \u211d) : Function.update x %d t %d = x %d :=" % (nm, n, i, j, j))
                L.append("  Function.update_of_ne (by decide) t x")
    L.append("")
    hy  = "(hy0 : \u03c6 (y 0) \u2260 0) " + " ".join("(hy%d : Real.sin (y %d) \u2260 0)" % (j, j) for j in range(1, n - 1))
    hx  = "(hx0 : \u03c6 (x 0) \u2260 0) " + " ".join("(hx%d : Real.sin (x %d) \u2260 0)" % (j, j) for j in range(1, n - 1))
    hxn = "hx0 " + " ".join("hx%d" % j for j in range(1, n - 1))
    L.append("set_option maxHeartbeats 4000000 in")
    L.append("theorem christoffel_%s (hphi : \u2200 t, HasDerivAt \u03c6 (\u03c61 t) t) (y : Fin %d \u2192 \u211d) %s (k i j : Fin %d) :" % (A, n, hy, n))
    L.append("    christoffel (g%s \u03c6) (gInv%s \u03c6) y k i j = gam%s \u03c6 \u03c61 y k i j := by" % (A, A, A))
    L.append("  have hp : \u03c6 (y 0) ^ 2 \u2260 0 := pow_ne_zero 2 hy0")
    for j in range(1, n - 1):
        L.append("  have hs%d : Real.sin (y %d) ^ 2 \u2260 0 := pow_ne_zero 2 hy%d" % (j, j, j))
    L.append("  fin_cases k <;> fin_cases i <;> fin_cases j <;>")
    L.append("    simp [christoffel, gam%s, g%s, gInv%s, pderiv, Fin.sum_univ_%s," % (A, A, A, NUM[n]))
    L.append("      deriv_phi_sq hphi, deriv_phi_sq_mul hphi, deriv_const_mul_sin_sq'] <;>")
    L.append("    field_simp <;>")
    L.append("    try ring")
    L.append("")
    L.append("set_option maxHeartbeats 4000000 in")
    L.append("lemma pderiv_christoffel_%s (hphi : \u2200 t, HasDerivAt \u03c6 (\u03c61 t) t) (x : Fin %d \u2192 \u211d) %s (m r nn s : Fin %d) :" % (A, n, hx, n))
    L.append("    pderiv m (fun y => christoffel (g%s \u03c6) (gInv%s \u03c6) y r nn s) x" % (A, A))
    L.append("      = pderiv m (fun y => gam%s \u03c6 \u03c61 y r nn s) x := by" % A)
    L.append("  refine pderiv_congr m _ _ x ?_")
    L.append("  fin_cases m")
    for mm in range(n):
        args = []
        for j in range(n - 1):
            args.append("(by simpa using ht)" if j == mm else "(by simpa using hx%d)" % j)
        if mm == 0:
            L.append("  \u00b7 filter_upwards [eventually_phi_ne_zero hphi hx0] with t ht")
        elif mm < n - 1:
            L.append("  \u00b7 filter_upwards [eventually_sin_ne_zero hx%d] with t ht" % mm)
        else:
            L.append("  \u00b7 filter_upwards with t")
            args = ["(by simpa using hx%d)" % j for j in range(n - 1)]
        L.append("    exact christoffel_%s hphi _ %s _ _ _" % (A, " ".join(args)))
    return "\n".join(L)



def gen_components(n):
    A = "W%d" % n
    PHI, PH1, PH2 = "\u03c6", "\u03c61", "\u03c62"
    ARR, NE, FA, IN = "\u2192", "\u2260", "\u2200", "\u211d"
    L = ["", "/-! ### Radial potential and the components of `Ric + Hess f` -/", ""]
    L.append("noncomputable def wPot%s (f : %s %s %s) (x : Fin %d %s %s) : %s := f (x 0)"
             % (A, IN, ARR, IN, n, ARR, IN, IN))
    L.append("")
    L.append("lemma pderiv_wPot%s_0 (hfd : %s t, HasDerivAt f (f1 t) t) (y : Fin %d %s %s) :"
             % (A, FA, n, ARR, IN))
    L.append("    pderiv 0 (wPot%s f) y = f1 (y 0) := by" % A)
    L.append("  unfold pderiv wPot%s; simp [(hfd (y 0)).deriv]" % A)
    for j in range(1, n):
        L.append("@[simp] lemma pderiv_wPot%s_%d (y : Fin %d %s %s) : pderiv %d (wPot%s f) y = 0 := by"
                 % (A, j, n, ARR, IN, j, A))
        L.append("  unfold pderiv wPot%s; simp" % A)
    L.append("")
    L.append("lemma deriv_phi_mul_phi1%s (hphi : %s t, HasDerivAt %s (%s t) t)"
             % (A, FA, PHI, PH1))
    L.append("    (hphi1 : %s t, HasDerivAt %s (%s t) t) (t : %s) :" % (FA, PH1, PH2, IN))
    L.append("    deriv (fun u => %s u * %s u) t = %s t * %s t + %s t * %s t :="
             % (PHI, PH1, PH1, PH1, PHI, PH2))
    L.append("  ((hphi t).fun_mul (hphi1 t)).deriv")
    L.append("")
    L.append("lemma deriv_f1%s (hf1d : %s t, HasDerivAt f1 (f2 t) t) (t : %s) :" % (A, FA, IN))
    L.append("    deriv (fun u => f1 u) t = f2 t := (hf1d t).deriv")
    L.append("")
    L.append("lemma deriv_wPot%s_0 (hfd : %s t, HasDerivAt f (f1 t) t) (x : Fin %d %s %s) :"
             % (A, FA, n, ARR, IN))
    L.append("    deriv (fun t => wPot%s f (Function.update x 0 t)) (x 0) = f1 (x 0) := by" % A)
    L.append("  simp [wPot%s, (hfd (x 0)).deriv]" % A)
    for j in range(1, n):
        L.append("@[simp] lemma deriv_wPot%s_%d (x : Fin %d %s %s) :" % (A, j, n, ARR, IN))
        L.append("    deriv (fun t => wPot%s f (Function.update x %d t)) (x %d) = 0 := by" % (A, j, j))
        L.append("  simp [wPot%s]" % A)
    L.append("")
    names = []
    for j in range(1, n):
        nm = "deriv2diag_wPot%s_%d" % (A, j)
        names.append(nm)
        L.append("@[simp] lemma %s (x : Fin %d %s %s) :" % (nm, n, ARR, IN))
        L.append("    deriv (fun t => deriv (fun u => wPot%s f" % A)
        L.append("      (Function.update x %d u)) t) (x %d) = 0 := by" % (j, j))
        L.append("  simp [wPot%s]" % A)
    for i in range(n):
        for j in range(n):
            if i == j:
                continue
            nm = "deriv2_wPot%s_%d_%d" % (A, i, j)
            names.append(nm)
            L.append("lemma %s (hfd : %s t, HasDerivAt f (f1 t) t) (x : Fin %d %s %s) :"
                     % (nm, FA, n, ARR, IN))
            L.append("    deriv (fun t => deriv (fun u => wPot%s f" % A)
            L.append("      (Function.update (Function.update x %d t) %d u)) (x %d)) (x %d) = 0 := by"
                     % (i, j, j, i))
            L.append("  simp [wPot%s, (hfd (x 0)).deriv]" % A)
    L.append("")

    hx = ("(hx0 : %s (x 0) %s 0) " % (PHI, NE)) + " ".join(
        "(hx%d : Real.sin (x %d) %s 0)" % (j, j, NE) for j in range(1, n - 1))
    hxn = "hx0 " + " ".join("hx%d" % j for j in range(1, n - 1))
    hxc = ", ".join(["hx0"] + ["hx%d" % j for j in range(1, n - 1)])
    hyp = ("(hphi : %s t, HasDerivAt %s (%s t) t) (hphi1 : %s t, HasDerivAt %s (%s t) t)\n"
           "    (hfd : %s t, HasDerivAt f (f1 t) t) (hf1d : %s t, HasDerivAt f1 (f2 t) t)\n"
           "    (x : Fin %d %s %s) %s") % (FA, PHI, PH1, FA, PH1, PH2, FA, FA, n, ARR, IN, hx)

    simpset = ("  simp [Fin.sum_univ_%s, gam%s, g%s, pderiv,\n"
               "    deriv_neg_phi_mul_phi1 hphi hphi1, deriv_neg_phi_mul_phi1_mul hphi hphi1,\n"
               "    deriv_phi1_div_phi hphi hphi1 hx0, deriv_sin_mul_cos,\n"
               "    deriv_neg_const_mul_sin_sq, deriv_cot, pderiv_wPot%s_0 hfd,\n"
               "    deriv_phi_mul_phi1%s hphi hphi1,\n"
               "    deriv_f1%s hf1d, deriv_wPot%s_0 hfd, %s,\n"
               "    %s]") % (NUM[n], A, A, A, A, A, A, hxc,
                            ",\n    ".join(
                                nm if "diag" in nm else "%s hfd" % nm for nm in names))
    simpset_indented = "\n".join("  " + ln for ln in simpset.split("\n"))

    prep = ["  have hp : %s (x 0) ^ 2 %s 0 := pow_ne_zero 2 hx0" % (PHI, NE)]
    for j in range(1, n - 1):
        prep.append("  have hs%d : Real.sin (x %d) ^ 2 %s 0 := pow_ne_zero 2 hx%d" % (j, j, NE, j))
        prep.append("  have hpy%d := Real.sin_sq_add_cos_sq (x %d)" % (j, j))
        prep.append("  have hc%d : Real.cos (x %d) ^ 2 = 1 - Real.sin (x %d) ^ 2 := by linarith [hpy%d]"
                    % (j, j, j, j))
    hcs = ", ".join("hc%d" % j for j in range(1, n - 1))
    hpys = ", ".join("hpy%d" % j for j in range(1, n - 1))

    common = ("  unfold ricci riemann hess\n"
              "  simp only [pderiv_christoffel_%s hphi x %s, christoffel_%s hphi x %s,\n"
              "    pderiv_wPot%s_0 hfd]") % (A, hxn, A, hxn, A)

    def finish():
        if hcs:
            return ["  field_simp",
                    "  (try simp only [%s]) <;> (try ring) <;> (try nlinarith [%s])" % (hcs, hpys)]
        return ["  field_simp", "  ring"]

    L.append("set_option maxHeartbeats 4000000 in")
    L.append("theorem warped_radial_%s %s :" % (A, hyp))
    L.append("    (ricci (g%s %s) (gInv%s %s) x 0 0" % (A, PHI, A, PHI))
    L.append("        + hess (g%s %s) (gInv%s %s) (wPot%s f) x 0 0) * %s (x 0)" % (A, PHI, A, PHI, A, PHI))
    L.append("      = %s (x 0) * f2 (x 0) - %d * %s (x 0) := by" % (PHI, n - 1, PH2))
    L.extend(prep); L.append(common); L.append(simpset); L.extend(finish()); L.append("")

    for k in range(1, n):
        pk = " * ".join("Real.sin (x %d) ^ 2" % j for j in range(1, k))
        factor = (" * (" + pk + ")") if pk else ""
        L.append("set_option maxHeartbeats 4000000 in")
        L.append("theorem warped_spherical_%s_%d %s :" % (A, k, hyp))
        L.append("    ricci (g%s %s) (gInv%s %s) x %d %d" % (A, PHI, A, PHI, k, k))
        L.append("        + hess (g%s %s) (gInv%s %s) (wPot%s f) x %d %d" % (A, PHI, A, PHI, A, k, k))
        L.append("      = (%s (x 0) * %s (x 0) * f1 (x 0) - %s (x 0) * %s (x 0)" % (PHI, PH1, PHI, PH2))
        L.append("          - %d * (%s (x 0) ^ 2 - 1))%s := by" % (n - 2, PH1, factor))
        L.extend(prep); L.append(common); L.append(simpset); L.extend(finish()); L.append("")

    L.append("set_option maxHeartbeats 4000000 in")
    L.append("theorem warped_offDiag_%s %s (i j : Fin %d) (hij : i %s j) :" % (A, hyp, n, NE))
    L.append("    ricci (g%s %s) (gInv%s %s) x i j" % (A, PHI, A, PHI))
    L.append("        + hess (g%s %s) (gInv%s %s) (wPot%s f) x i j = 0 := by" % (A, PHI, A, PHI, A))
    L.extend(prep); L.append(common)
    L.append("  fin_cases i <;> fin_cases j <;>")
    L.append("    first")
    L.append("      | exact absurd rfl hij")
    L.append("      | (" + simpset_indented.strip())
    tail = "         <;> (try field_simp) <;> (try ring)"
    if hcs:
        tail += " <;> (try simp only [%s]) <;> (try ring) <;> (try nlinarith [%s])" % (hcs, hpys)
    L.append(tail + ")")
    return "\n".join(L)




HEADER = """import BryantVerification.WarpedProfile

/-!
# Curvature of the warped metric in dimension {n}

Generated by `scripts/generate_warped_curvature.py`; do not edit by hand.

For `g = dr^2 + phi(r)^2 g_(S^{m})` in polar coordinates, with `phi` an
arbitrary twice-differentiable profile and `f` a radial potential, this module
computes the components of `Ric + Hess f` and shows they are exactly

* radial     `phi * f'' - {n1} * phi''`
* spherical  `phi * phi' * f' - phi * phi'' - {n2} * (phi'^2 - 1)`

which are `warpedRadialResidual` and `warpedSphericalResidual` of
`SolitonReduction.lean` at `n = {n}`.  The hypotheses `phi (x 0) != 0` and
`sin (x j) != 0` are the coordinate chart conditions.
-/

namespace BryantVerification

section Warped{n}

variable {{\u03c6 \u03c61 \u03c62 f f1 f2 : \u211d \u2192 \u211d}}

"""

FOOTER = """
end Warped{n}

end BryantVerification
"""


def render(n):
    head = HEADER.format(n=n, m=n - 1, n1=n - 1, n2=n - 2)
    return head + gen(n) + gen_components(n) + FOOTER.format(n=n)


def main() -> int:
    import argparse, hashlib
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--output", type=pathlib.Path,
                    default=pathlib.Path("BryantVerification/Generated/WarpedCurvature"))
    ap.add_argument("--dimensions", type=int, nargs="*", default=[3, 4, 5, 6])
    ap.add_argument("--check", action="store_true")
    args = ap.parse_args()

    args.output.mkdir(parents=True, exist_ok=True)
    differs = []
    for n in args.dimensions:
        text = render(n)
        path = args.output / ("N%d.lean" % n)
        if args.check:
            if not path.is_file() or path.read_text(encoding="utf-8") != text:
                differs.append(str(path))
        else:
            path.write_text(text, encoding="utf-8", newline="\n")
            print("wrote %s (%d lines, sha256 %s)"
                  % (path, len(text.splitlines()),
                     hashlib.sha256(text.encode("utf-8")).hexdigest()[:16]))
    if args.check:
        if differs:
            raise SystemExit("generated warped curvature differs: " + ", ".join(differs))
        print("warped curvature modules are current: %s"
              % ", ".join("N%d" % n for n in args.dimensions))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
