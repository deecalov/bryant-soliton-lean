import BryantVerification.Generated.WarpedCurvature.N3
import BryantVerification.Generated.WarpedCurvature.N4

/-!
# Pinning the Ricci convention by computation

`christoffel_unique` characterises the connection and `riemann_eq_commutator`
characterises the curvature tensor, so the only convention left in
`CoordinateCurvature.lean` is which trace is called Ricci, and with what sign.

That convention is fixed here by computing a fact no reader has to look up: the
round `m`-sphere satisfies `Ric = (m-1) g`.  It is checked for `m = 3` on every
component and for `m = 4` on the radial one, so the *dimension dependence* is
pinned and not merely one value.

The round sphere is the warped metric at `φ = sin`: in polar coordinates
`dr² + sin²r · g_{S^{m-1}}` is the round `m`-sphere.  So these are corollaries
of the generated modules rather than a separate computation, and a wrong sign
or a wrong contraction slot would show up here immediately.
-/

namespace BryantVerification

section Normalization

/-- The Hessian of the identically zero potential vanishes. -/
lemma hess_zero_potential_N3 (φ : ℝ → ℝ) (x : Fin 3 → ℝ) (i j : Fin 3) :
    hess (gW3 φ) (gInvW3 φ) (wPotW3 (fun _ => (0 : ℝ))) x i j = 0 := by
  simp [hess, pderiv, wPotW3]

lemma hess_zero_potential_N4 (φ : ℝ → ℝ) (x : Fin 4 → ℝ) (i j : Fin 4) :
    hess (gW4 φ) (gInvW4 φ) (wPotW4 (fun _ => (0 : ℝ))) x i j = 0 := by
  simp [hess, pderiv, wPotW4]

/-- Radial component of the round 3-sphere: `Ric₀₀ = 2 = 2 · g₀₀`. -/
theorem ricci_roundSphere_N3_radial (x : Fin 3 → ℝ)
    (hx0 : Real.sin (x 0) ≠ 0) (hx1 : Real.sin (x 1) ≠ 0) :
    ricci (gW3 Real.sin) (gInvW3 Real.sin) x 0 0 = 2 := by
  have h := warped_radial_W3 (fun t => Real.hasDerivAt_sin t)
    (fun t => Real.hasDerivAt_cos t) (fun t => hasDerivAt_const t (0 : ℝ))
    (fun t => hasDerivAt_const t (0 : ℝ)) x hx0 hx1
  rw [hess_zero_potential_N3, add_zero] at h
  field_simp at h
  linarith [h]

/-- First angular component: `Ric₁₁ = 2 sin²r = 2 · g₁₁`. -/
theorem ricci_roundSphere_N3_sph1 (x : Fin 3 → ℝ)
    (hx0 : Real.sin (x 0) ≠ 0) (hx1 : Real.sin (x 1) ≠ 0) :
    ricci (gW3 Real.sin) (gInvW3 Real.sin) x 1 1 = 2 * Real.sin (x 0) ^ 2 := by
  have h := warped_spherical_W3_1 (fun t => Real.hasDerivAt_sin t)
    (fun t => Real.hasDerivAt_cos t) (fun t => hasDerivAt_const t (0 : ℝ))
    (fun t => hasDerivAt_const t (0 : ℝ)) x hx0 hx1
  rw [hess_zero_potential_N3, add_zero] at h
  rw [h]
  nlinarith [Real.sin_sq_add_cos_sq (x 0)]

/-- Second angular component: `Ric₂₂ = 2 sin²r sin²θ = 2 · g₂₂`. -/
theorem ricci_roundSphere_N3_sph2 (x : Fin 3 → ℝ)
    (hx0 : Real.sin (x 0) ≠ 0) (hx1 : Real.sin (x 1) ≠ 0) :
    ricci (gW3 Real.sin) (gInvW3 Real.sin) x 2 2
      = 2 * (Real.sin (x 0) ^ 2 * Real.sin (x 1) ^ 2) := by
  have h := warped_spherical_W3_2 (fun t => Real.hasDerivAt_sin t)
    (fun t => Real.hasDerivAt_cos t) (fun t => hasDerivAt_const t (0 : ℝ))
    (fun t => hasDerivAt_const t (0 : ℝ)) x hx0 hx1
  rw [hess_zero_potential_N3, add_zero] at h
  rw [h]
  nlinarith [Real.sin_sq_add_cos_sq (x 0)]

/-- The dimension dependence: at `m = 4` the same computation gives `Ric₀₀ = 3`,
so the coefficient really is `m - 1` and not a constant. -/
theorem ricci_roundSphere_N4_radial (x : Fin 4 → ℝ)
    (hx0 : Real.sin (x 0) ≠ 0) (hx1 : Real.sin (x 1) ≠ 0) (hx2 : Real.sin (x 2) ≠ 0) :
    ricci (gW4 Real.sin) (gInvW4 Real.sin) x 0 0 = 3 := by
  have h := warped_radial_W4 (fun t => Real.hasDerivAt_sin t)
    (fun t => Real.hasDerivAt_cos t) (fun t => hasDerivAt_const t (0 : ℝ))
    (fun t => hasDerivAt_const t (0 : ℝ)) x hx0 hx1 hx2
  rw [hess_zero_potential_N4, add_zero] at h
  field_simp at h
  linarith [h]

end Normalization

end BryantVerification
