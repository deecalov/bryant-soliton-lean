import BryantVerification.Geometry

/-!
# The rotationally symmetric soliton system and the project's scalar equation

`familyResidual` is posited in `Geometry.lean` without a derivation, so the
name "Bryant" has so far rested on convention.  This module removes the
guesswork from one half of that link and makes the other half explicit.

## What is proved here

For a rotationally symmetric metric `g = dr² + φ(r)² g_{Sⁿ⁻¹}` and a radial
potential `f`, the steady gradient soliton equation `Ric + Hess f = 0` has
two independent components:

* radial: `f'' = (n-1) φ''/φ`;
* spherical: `-φ φ'' - (n-2)(φ'² - 1) + φ φ' f' = 0`.

Introduce the classical substitution

```text
ξ = φ²,        h = (φ')²,        u = f' as a function of ξ,
```

under which `d/dr = φ' d/dφ` gives the chain rules `φ'' = φ · h'(ξ)` and
`f'' = 2 φ φ' · u'(ξ)`.  The theorem `familyResidual_of_warpedSoliton` then
shows that the two soliton components, together with the `ξ`-derivative of
the spherical one, force

```text
familyResidual n ξ h h' h'' = 0,
```

i.e. exactly the equation the rest of this development analyses.  The proof
is a single polynomial identity, so it is checked by `ring` alone.

The substitution also explains the boundary data used elsewhere: at the tip
`φ ~ r` gives `ξ → 0` and `h → 1`, which is `h 0 = 1`; in the asymptotic
regime `φ ~ √(2r)` gives `ξ · h → 1`, which is the cigar tail.

## Where the two components come from

They are *not* assumed.  `CoordinateCurvature.lean` builds the Levi-Civita
connection, the Riemann tensor and the Ricci tensor for a metric given as a
matrix-valued function on `Fin N -> R`, and characterises them rather than
positing them: `christoffel_unique` is Koszul, and `riemann_eq_commutator`
identifies the curvature tensor with the commutator of covariant derivatives.
`Generated/WarpedCurvature/N3..N6` then compute `Ric + Hess f` for the warped
metric with an abstract profile and show it is exactly
`warpedRadialResidual` and `warpedSphericalResidual`, and
`WarpedSolitonComponents` closes the loop back to `familyResidual = 0`.

What is still outside the kernel is only the manifold-level step: that a
computation in the polar chart is the tensor equation on the warped product
itself.  The chart covers a dense open set and the equation is pointwise
tensorial, but formalising the warped product as a Riemannian manifold, with
its charts glued, was not attempted.
-/

namespace BryantVerification

/-- Radial component of the steady gradient soliton equation for
`g = dr² + φ² g_{Sⁿ⁻¹}`, cleared of its denominator: `φ f'' - (n-1) φ''`. -/
def warpedRadialResidual (n φ ddφ ddf : ℝ) : ℝ :=
  φ * ddf - (n - 1) * ddφ

/-- Spherical component of the same equation:
`φ φ' f' - φ φ'' - (n-2)(φ'² - 1)`. -/
def warpedSphericalResidual (n φ dφ ddφ df : ℝ) : ℝ :=
  φ * dφ * df - φ * ddφ - (n - 2) * (dφ ^ 2 - 1)

/-! ## The substitution rewrites both components -/

/-- Under `ξ = φ²`, `h = (φ')²` and the chain rule `φ'' = φ h'`, the
spherical component becomes an equation between the reduced unknowns. -/
theorem warpedSphericalResidual_reduced {n φ dφ ddφ df ξ h dh : ℝ}
    (hξ : ξ = φ ^ 2) (hh : h = dφ ^ 2) (hddφ : ddφ = φ * dh) :
    warpedSphericalResidual n φ dφ ddφ df
      = φ * dφ * df - (ξ * dh + (n - 2) * (h - 1)) := by
  subst hξ; subst hh; subst hddφ
  unfold warpedSphericalResidual
  ring

/-- Under the same substitution and `f'' = 2 φ φ' u'`, the radial component
is `φ` times the reduced radial equation. -/
theorem warpedRadialResidual_reduced {n φ dφ ddφ ddf du dh : ℝ}
    (hddφ : ddφ = φ * dh) (hddf : ddf = 2 * φ * dφ * du) :
    warpedRadialResidual n φ ddφ ddf
      = φ * (2 * φ * dφ * du - (n - 1) * dh) := by
  subst hddφ; subst hddf
  unfold warpedRadialResidual
  ring

/-! ## The reduction identity -/

/-- **The reduced soliton system is the project's scalar equation.**

The hypotheses are the two soliton components already written in the reduced
unknowns, together with the `ξ`-derivative of the spherical one.  Everything
is polynomial: no positivity, no division, no analysis. -/
theorem familyResidual_of_reducedSoliton
    {n φ dφ df du ξ h dh ddh : ℝ}
    (hξ : ξ = φ ^ 2) (hh : h = dφ ^ 2)
    (hrad : 2 * φ * dφ * du = (n - 1) * dh)
    (hsph : φ * dφ * df = ξ * dh + (n - 2) * (h - 1))
    (hsphDeriv : h * df + ξ * dh * df + 2 * ξ * h * du
      = 2 * φ * dφ * (ξ * ddh + (n - 1) * dh)) :
    familyResidual n ξ h dh ddh = 0 := by
  subst hξ; subst hh
  unfold familyResidual
  linear_combination (dφ ^ 2 + φ ^ 2 * dh) * hsph - φ * dφ * hsphDeriv +
    φ ^ 2 * dφ ^ 2 * hrad

/-- **The warped soliton equations force the scalar equation.**

Same statement with the two components in their geometric form.  The only
side condition is `φ ≠ 0`, used to cancel the factor produced by clearing
the denominator of the radial component. -/
theorem familyResidual_of_warpedSoliton
    {n φ dφ ddφ df ddf du ξ h dh ddh : ℝ}
    (hφ : φ ≠ 0)
    (hξ : ξ = φ ^ 2) (hh : h = dφ ^ 2)
    (hddφ : ddφ = φ * dh) (hddf : ddf = 2 * φ * dφ * du)
    (hrad : warpedRadialResidual n φ ddφ ddf = 0)
    (hsph : warpedSphericalResidual n φ dφ ddφ df = 0)
    (hsphDeriv : h * df + ξ * dh * df + 2 * ξ * h * du
      = 2 * φ * dφ * (ξ * ddh + (n - 1) * dh)) :
    familyResidual n ξ h dh ddh = 0 := by
  refine familyResidual_of_reducedSoliton hξ hh ?_ ?_ hsphDeriv
  · have h0 : φ * (2 * φ * dφ * du - (n - 1) * dh) = 0 := by
      rw [← warpedRadialResidual_reduced (n := n) hddφ hddf]
      exact hrad
    rcases mul_eq_zero.mp h0 with hzero | hzero
    · exact absurd hzero hφ
    · linarith
  · have h0 := hsph
    rw [warpedSphericalResidual_reduced (df := df) hξ hh hddφ] at h0
    linarith

end BryantVerification
