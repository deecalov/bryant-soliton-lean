import BryantVerification.SolitonReduction
import BryantVerification.Generated.WarpedCurvature.N3
import BryantVerification.Generated.WarpedCurvature.N4
import BryantVerification.Generated.WarpedCurvature.N5
import BryantVerification.Generated.WarpedCurvature.N6

/-!
# From `Ric + Hess f = 0` in coordinates to the project's scalar equation

`SolitonReduction.lean` proves that the two components of the steady gradient
soliton equation force `familyResidual = 0`, but it has to *take* those
components as definitions.  The `Generated/WarpedCurvature` modules compute
them from the metric.  This module joins the two halves.

The result, for each certified dimension `n = 3, 4, 5, 6`: if the warped metric
`dr² + φ(r)² g_{Sⁿ⁻¹}` with radial potential `f` satisfies `Ric + Hess f = 0`
at a chart point, then under the substitution `ξ = φ²`, `h = (φ')²` the reduced
unknowns satisfy `familyResidual n ξ h h' h'' = 0` — the equation the rest of
this development analyses.

## What is still assumed

Only that the coordinate computation is the manifold-level statement: that the
warped product is a Riemannian manifold and that the polar chart, which covers
a dense open set, suffices for a pointwise tensor equation.  The curvature
computation itself is no longer assumed — it is carried out in the kernel, from
definitions that are characterised rather than posited (`christoffel_unique`
for the connection, `riemann_eq_commutator` for the curvature tensor, and the
round-sphere normalisation for the Ricci contraction).
-/

namespace BryantVerification

section Bridge

variable {φ φ1 φ2 f f1 f2 : ℝ → ℝ}

/-- Dimension 3: the coordinate soliton equation gives `familyResidual = 0`. -/
theorem familyResidual_of_coordinateSoliton_N3
    (hphi : ∀ t, HasDerivAt φ (φ1 t) t) (hphi1 : ∀ t, HasDerivAt φ1 (φ2 t) t)
    (hfd : ∀ t, HasDerivAt f (f1 t) t) (hf1d : ∀ t, HasDerivAt f1 (f2 t) t)
    (x : Fin 3 → ℝ) (hx0 : φ (x 0) ≠ 0) (hx1 : Real.sin (x 1) ≠ 0)
    (hric : ∀ i j : Fin 3,
      ricci (gW3 φ) (gInvW3 φ) x i j + hess (gW3 φ) (gInvW3 φ) (wPotW3 f) x i j = 0)
    {ξ h dh ddh du : ℝ}
    (hξ : ξ = φ (x 0) ^ 2) (hh : h = φ1 (x 0) ^ 2)
    (hddφ : φ2 (x 0) = φ (x 0) * dh)
    (hddf : f2 (x 0) = 2 * φ (x 0) * φ1 (x 0) * du)
    (hsphDeriv : h * f1 (x 0) + ξ * dh * f1 (x 0) + 2 * ξ * h * du
      = 2 * φ (x 0) * φ1 (x 0) * (ξ * ddh + ((3 : ℝ) - 1) * dh)) :
    familyResidual 3 ξ h dh ddh = 0 := by
  refine familyResidual_of_warpedSoliton (n := 3) hx0 hξ hh hddφ hddf ?_ ?_ hsphDeriv
  · have hrad := warped_radial_W3 hphi hphi1 hfd hf1d x hx0 hx1
    rw [hric 0 0, zero_mul] at hrad
    unfold warpedRadialResidual
    norm_num
    linarith [hrad]
  · have hsph := warped_spherical_W3_1 hphi hphi1 hfd hf1d x hx0 hx1
    rw [hric 1 1] at hsph
    unfold warpedSphericalResidual
    norm_num
    linarith [hsph]

/-- Dimension 4. -/
theorem familyResidual_of_coordinateSoliton_N4
    (hphi : ∀ t, HasDerivAt φ (φ1 t) t) (hphi1 : ∀ t, HasDerivAt φ1 (φ2 t) t)
    (hfd : ∀ t, HasDerivAt f (f1 t) t) (hf1d : ∀ t, HasDerivAt f1 (f2 t) t)
    (x : Fin 4 → ℝ) (hx0 : φ (x 0) ≠ 0)
    (hx1 : Real.sin (x 1) ≠ 0) (hx2 : Real.sin (x 2) ≠ 0)
    (hric : ∀ i j : Fin 4,
      ricci (gW4 φ) (gInvW4 φ) x i j + hess (gW4 φ) (gInvW4 φ) (wPotW4 f) x i j = 0)
    {ξ h dh ddh du : ℝ}
    (hξ : ξ = φ (x 0) ^ 2) (hh : h = φ1 (x 0) ^ 2)
    (hddφ : φ2 (x 0) = φ (x 0) * dh)
    (hddf : f2 (x 0) = 2 * φ (x 0) * φ1 (x 0) * du)
    (hsphDeriv : h * f1 (x 0) + ξ * dh * f1 (x 0) + 2 * ξ * h * du
      = 2 * φ (x 0) * φ1 (x 0) * (ξ * ddh + ((4 : ℝ) - 1) * dh)) :
    familyResidual 4 ξ h dh ddh = 0 := by
  refine familyResidual_of_warpedSoliton (n := 4) hx0 hξ hh hddφ hddf ?_ ?_ hsphDeriv
  · have hrad := warped_radial_W4 hphi hphi1 hfd hf1d x hx0 hx1 hx2
    rw [hric 0 0, zero_mul] at hrad
    unfold warpedRadialResidual
    norm_num
    linarith [hrad]
  · have hsph := warped_spherical_W4_1 hphi hphi1 hfd hf1d x hx0 hx1 hx2
    rw [hric 1 1] at hsph
    unfold warpedSphericalResidual
    norm_num
    linarith [hsph]

/-- Dimension 5. -/
theorem familyResidual_of_coordinateSoliton_N5
    (hphi : ∀ t, HasDerivAt φ (φ1 t) t) (hphi1 : ∀ t, HasDerivAt φ1 (φ2 t) t)
    (hfd : ∀ t, HasDerivAt f (f1 t) t) (hf1d : ∀ t, HasDerivAt f1 (f2 t) t)
    (x : Fin 5 → ℝ) (hx0 : φ (x 0) ≠ 0)
    (hx1 : Real.sin (x 1) ≠ 0) (hx2 : Real.sin (x 2) ≠ 0) (hx3 : Real.sin (x 3) ≠ 0)
    (hric : ∀ i j : Fin 5,
      ricci (gW5 φ) (gInvW5 φ) x i j + hess (gW5 φ) (gInvW5 φ) (wPotW5 f) x i j = 0)
    {ξ h dh ddh du : ℝ}
    (hξ : ξ = φ (x 0) ^ 2) (hh : h = φ1 (x 0) ^ 2)
    (hddφ : φ2 (x 0) = φ (x 0) * dh)
    (hddf : f2 (x 0) = 2 * φ (x 0) * φ1 (x 0) * du)
    (hsphDeriv : h * f1 (x 0) + ξ * dh * f1 (x 0) + 2 * ξ * h * du
      = 2 * φ (x 0) * φ1 (x 0) * (ξ * ddh + ((5 : ℝ) - 1) * dh)) :
    familyResidual 5 ξ h dh ddh = 0 := by
  refine familyResidual_of_warpedSoliton (n := 5) hx0 hξ hh hddφ hddf ?_ ?_ hsphDeriv
  · have hrad := warped_radial_W5 hphi hphi1 hfd hf1d x hx0 hx1 hx2 hx3
    rw [hric 0 0, zero_mul] at hrad
    unfold warpedRadialResidual
    norm_num
    linarith [hrad]
  · have hsph := warped_spherical_W5_1 hphi hphi1 hfd hf1d x hx0 hx1 hx2 hx3
    rw [hric 1 1] at hsph
    unfold warpedSphericalResidual
    norm_num
    linarith [hsph]

/-- Dimension 6. -/
theorem familyResidual_of_coordinateSoliton_N6
    (hphi : ∀ t, HasDerivAt φ (φ1 t) t) (hphi1 : ∀ t, HasDerivAt φ1 (φ2 t) t)
    (hfd : ∀ t, HasDerivAt f (f1 t) t) (hf1d : ∀ t, HasDerivAt f1 (f2 t) t)
    (x : Fin 6 → ℝ) (hx0 : φ (x 0) ≠ 0)
    (hx1 : Real.sin (x 1) ≠ 0) (hx2 : Real.sin (x 2) ≠ 0)
    (hx3 : Real.sin (x 3) ≠ 0) (hx4 : Real.sin (x 4) ≠ 0)
    (hric : ∀ i j : Fin 6,
      ricci (gW6 φ) (gInvW6 φ) x i j + hess (gW6 φ) (gInvW6 φ) (wPotW6 f) x i j = 0)
    {ξ h dh ddh du : ℝ}
    (hξ : ξ = φ (x 0) ^ 2) (hh : h = φ1 (x 0) ^ 2)
    (hddφ : φ2 (x 0) = φ (x 0) * dh)
    (hddf : f2 (x 0) = 2 * φ (x 0) * φ1 (x 0) * du)
    (hsphDeriv : h * f1 (x 0) + ξ * dh * f1 (x 0) + 2 * ξ * h * du
      = 2 * φ (x 0) * φ1 (x 0) * (ξ * ddh + ((6 : ℝ) - 1) * dh)) :
    familyResidual 6 ξ h dh ddh = 0 := by
  refine familyResidual_of_warpedSoliton (n := 6) hx0 hξ hh hddφ hddf ?_ ?_ hsphDeriv
  · have hrad := warped_radial_W6 hphi hphi1 hfd hf1d x hx0 hx1 hx2 hx3 hx4
    rw [hric 0 0, zero_mul] at hrad
    unfold warpedRadialResidual
    norm_num
    linarith [hrad]
  · have hsph := warped_spherical_W6_1 hphi hphi1 hfd hf1d x hx0 hx1 hx2 hx3 hx4
    rw [hric 1 1] at hsph
    unfold warpedSphericalResidual
    norm_num
    linarith [hsph]

end Bridge

end BryantVerification
