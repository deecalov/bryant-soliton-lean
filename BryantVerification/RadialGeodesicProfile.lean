import BryantVerification.CoordinateGeodesicPotential

/-! # Constructing the radial potential jets from a soliton geodesic

This module supplies the potential part of the normal-geometry interface.
Neither the slope, its second derivative, nor criticality at the tip are
separate certificate fields: they are computed and proved below. A global
geodesic and positivity of its Ricci contraction are still explicit inputs.
-/

namespace BryantVerification

open Set
open scoped ContDiff

variable {N : ℕ}

/-- Invariance under the central reflection forces the differential at the
fixed point to vanish. No critical-point premise is needed. -/
theorem potentialSlope_zero_of_even
    {F : (Fin N → ℝ) → ℝ} (hF : DifferentiableAt ℝ F 0)
    (heven : ∀ x, F (-x) = F x) (v : Fin N → ℝ) :
    potentialSlope F 0 v = 0 := by
  have hline : HasDerivAt (fun r : ℝ => r • v) v 0 := by
    simpa using (hasDerivAt_id (0 : ℝ)).smul_const v
  have h : HasDerivAt (fun r : ℝ => F (r • v)) (potentialSlope F 0 v) 0 := by
    simpa only [zero_smul] using
      hasDerivAt_potential_along_curve (by simpa using hF) hline
  have hn : HasDerivAt (fun r : ℝ => F ((-r) • v)) (-potentialSlope F 0 v) 0 := by
    have h' : HasDerivAt (fun r : ℝ => F (r • v)) (potentialSlope F 0 v) (-0) :=
      by simpa using h
    convert! h'.comp 0 (hasDerivAt_id (0 : ℝ)).neg using 1
    simp
  have heq : (fun r : ℝ => F ((-r) • v)) = (fun r : ℝ => F (r • v)) := by
    funext r
    rw [neg_smul, heven]
  rw [heq] at hn
  have hs := h.unique hn
  linarith

/-- The radial jet package is constructed from a genuine geodesic, the
original smooth potential, its reflection symmetry, and `Ric + Hess F = 0`.
The remaining positivity input is Ricci evaluated on the actual velocity. -/
noncomputable def convexRadialPotentialOfGeodesic
    {g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    {F : (Fin N → ℝ) → ℝ} (hF : ContDiff ℝ ∞ F)
    (heven : ∀ x, F (-x) = F x)
    (γ velocity : ℝ → (Fin N → ℝ)) (hzero : γ 0 = 0)
    (hγ : ∀ r, 0 ≤ r → HasDerivAt γ (velocity r) r)
    (hv : ∀ r, 0 ≤ r →
      HasDerivAt velocity (geodesicAcceleration g gi (γ r) (velocity r)) r)
    (hsol : ∀ r, 0 ≤ r → ∀ i j,
      ricci g gi (γ r) i j + hess g gi F (γ r) i j = 0)
    (hRic : ∀ r, 0 < r →
      0 < tensorEvaluation (ricci g gi (γ r)) (velocity r) (velocity r)) :
    GlobalRadialChart.ConvexRadialPotential where
  value r := -F (γ r)
  slope r := -potentialSlope F (γ r) (velocity r)
  second r := tensorEvaluation (ricci g gi (γ r)) (velocity r) (velocity r)
  derivative r hr :=
    (hasDerivAt_potential_along_curve (hF.differentiable (by simp) _) (hγ r hr)).neg
  slope_derivative r hr :=
    hasDerivAt_negative_potentialSlope_soliton
      (fun i => (contDiff_pderiv hF i).differentiable (by simp) _) (hγ r hr) (hv r hr)
      (hsol r hr)
  critical := by
    rw [hzero, potentialSlope_zero_of_even (hF.differentiable (by simp) 0) heven,
      neg_zero]
  strict_convexity := hRic

/-- In particular, a positive linear lower bound is derived from these
geodesic/soliton inputs; no coercivity assumption is added. -/
theorem negative_potential_geodesic_growth
    {g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    {F : (Fin N → ℝ) → ℝ} (hF : ContDiff ℝ ∞ F)
    (heven : ∀ x, F (-x) = F x)
    (γ velocity : ℝ → (Fin N → ℝ)) (hzero : γ 0 = 0)
    (hγ : ∀ r, 0 ≤ r → HasDerivAt γ (velocity r) r)
    (hv : ∀ r, 0 ≤ r →
      HasDerivAt velocity (geodesicAcceleration g gi (γ r) (velocity r)) r)
    (hsol : ∀ r, 0 ≤ r → ∀ i j,
      ricci g gi (γ r) i j + hess g gi F (γ r) i j = 0)
    (hRic : ∀ r, 0 < r →
      0 < tensorEvaluation (ricci g gi (γ r)) (velocity r) (velocity r)) :
    ∃ a C : ℝ, 0 < a ∧ ∀ r, 0 ≤ r → a * r - C ≤ -F (γ r) :=
  GlobalRadialChart.ConvexRadialPotential.exists_positive_linear_lower_bound
    (convexRadialPotentialOfGeodesic hF heven γ velocity hzero hγ hv hsol hRic)

end BryantVerification
