import BryantVerification.CoordinateCurvature

/-!
# Analytic helpers for the warped metric

The warping profile `φ` is an arbitrary twice-differentiable function, so its
derivatives cannot be computed by `simp`; they are supplied as named functions
together with `HasDerivAt` hypotheses, and this module packages the derivative
computations that the per-dimension files need.

Two shapes of rule appear.  Some are stated in terms of `pderiv`, others in the
form `simp` leaves after it unfolds `pderiv` and eta-reduces; both are needed,
because a rule only fires if it matches the shape actually present in the goal.

The neighbourhood bridge `pderiv_congr` is what allows the closed forms of the
Christoffel symbols to be substituted under a derivative.  Those closed forms
are wrong where a sine or the profile vanishes, so they may only be substituted
*near* a point where both are nonzero — which is exactly what the coordinate
chart assumes anyway.
-/

namespace BryantVerification

/-- Rewriting under `pderiv` only needs the two functions to agree *near* the
point, along the line being differentiated. -/
lemma pderiv_congr {N : ℕ} (i : Fin N) (F H : (Fin N → ℝ) → ℝ) (x : Fin N → ℝ)
    (hEq : ∀ᶠ t in nhds (x i),
      F (Function.update x i t) = H (Function.update x i t)) :
    pderiv i F x = pderiv i H x :=
  Filter.EventuallyEq.deriv_eq hEq

lemma eventually_sin_ne_zero {t : ℝ} (ht : Real.sin t ≠ 0) :
    ∀ᶠ u in nhds t, Real.sin u ≠ 0 :=
  (Real.continuous_sin.tendsto t).eventually_ne ht

/-! ## Trigonometric derivatives -/

lemma deriv_sin_sq (t : ℝ) :
    deriv (fun u : ℝ => Real.sin u ^ 2) t = 2 * Real.sin t * Real.cos t := by
  have h : HasDerivAt (fun u : ℝ => Real.sin u ^ 2)
      ((2 : ℕ) * Real.sin t ^ (2 - 1) * Real.cos t) t := (Real.hasDerivAt_sin t).pow 2
  rw [h.deriv]; push_cast; ring

lemma deriv_sin_mul_cos (t : ℝ) :
    deriv (fun u : ℝ => -(Real.sin u * Real.cos u)) t
      = -(Real.cos t * Real.cos t + Real.sin t * -Real.sin t) :=
  (((Real.hasDerivAt_sin t).mul (Real.hasDerivAt_cos t)).neg).deriv

lemma deriv_const_mul_sin_sq' (C t : ℝ) :
    deriv (fun u => C * Real.sin u ^ 2) t = C * (2 * Real.sin t * Real.cos t) := by
  have h : HasDerivAt (fun u : ℝ => C * Real.sin u ^ 2)
      (C * ((2 : ℕ) * Real.sin t ^ (2 - 1) * Real.cos t)) t :=
    ((Real.hasDerivAt_sin t).pow 2).const_mul C
  rw [h.deriv]; push_cast; ring

lemma deriv_neg_const_mul_sin_sq (C t : ℝ) :
    deriv (fun u : ℝ => -(C * Real.sin u ^ 2)) t
      = -(C * (2 * Real.sin t * Real.cos t)) := by
  have h : HasDerivAt (fun u : ℝ => -(C * Real.sin u ^ 2))
      (-(C * ((2 : ℕ) * Real.sin t ^ (2 - 1) * Real.cos t))) t :=
    (((Real.hasDerivAt_sin t).pow 2).const_mul C).neg
  rw [h.deriv]; push_cast; ring

lemma deriv_cot (t : ℝ) (ht : Real.sin t ≠ 0) :
    deriv (fun u : ℝ => Real.cos u / Real.sin u) t = -(Real.sin t ^ 2)⁻¹ := by
  have h : HasDerivAt (fun u : ℝ => Real.cos u / Real.sin u)
      ((-Real.sin t * Real.sin t - Real.cos t * Real.cos t) / Real.sin t ^ 2) t :=
    (Real.hasDerivAt_cos t).div (Real.hasDerivAt_sin t) ht
  have hne : Real.sin t ^ 2 ≠ 0 := pow_ne_zero 2 ht
  rw [h.deriv]
  field_simp
  nlinarith [Real.sin_sq_add_cos_sq t]

/-! ## Derivatives of the abstract profile -/

section Profile

variable {φ φ1 φ2 : ℝ → ℝ}

lemma deriv_phi_sq (hphi : ∀ t, HasDerivAt φ (φ1 t) t) (t : ℝ) :
    deriv (fun u => φ u ^ 2) t = 2 * φ t * φ1 t := by
  have h : HasDerivAt (fun u => φ u ^ 2) ((2 : ℕ) * φ t ^ (2 - 1) * φ1 t) t := (hphi t).pow 2
  rw [h.deriv]; push_cast; ring

lemma deriv_phi_sq_mul (hphi : ∀ t, HasDerivAt φ (φ1 t) t) (K t : ℝ) :
    deriv (fun u => φ u ^ 2 * K) t = 2 * φ t * φ1 t * K := by
  have h : HasDerivAt (fun u => φ u ^ 2 * K) (((2 : ℕ) * φ t ^ (2 - 1) * φ1 t) * K) t :=
    ((hphi t).pow 2).mul_const K
  rw [h.deriv]; push_cast; ring

lemma deriv_phi_mul_phi1 (hphi : ∀ t, HasDerivAt φ (φ1 t) t)
    (hphi1 : ∀ t, HasDerivAt φ1 (φ2 t) t) (t : ℝ) :
    deriv (fun u => φ u * φ1 u) t = φ1 t * φ1 t + φ t * φ2 t :=
  ((hphi t).fun_mul (hphi1 t)).deriv

lemma deriv_neg_phi_mul_phi1 (hphi : ∀ t, HasDerivAt φ (φ1 t) t)
    (hphi1 : ∀ t, HasDerivAt φ1 (φ2 t) t) (t : ℝ) :
    deriv (fun u => -(φ u * φ1 u)) t = -(φ1 t * φ1 t + φ t * φ2 t) :=
  (((hphi t).mul (hphi1 t)).neg).deriv

lemma deriv_neg_phi_mul_phi1_mul (hphi : ∀ t, HasDerivAt φ (φ1 t) t)
    (hphi1 : ∀ t, HasDerivAt φ1 (φ2 t) t) (K t : ℝ) :
    deriv (fun u => -(φ u * φ1 u * K)) t = -((φ1 t * φ1 t + φ t * φ2 t) * K) :=
  ((((hphi t).mul (hphi1 t)).mul_const K).neg).deriv

lemma deriv_phi1_div_phi (hphi : ∀ t, HasDerivAt φ (φ1 t) t)
    (hphi1 : ∀ t, HasDerivAt φ1 (φ2 t) t) {t : ℝ} (ht : φ t ≠ 0) :
    deriv (fun u => φ1 u / φ u) t = (φ2 t * φ t - φ1 t * φ1 t) / φ t ^ 2 :=
  ((hphi1 t).div (hphi t) ht).deriv

lemma eventually_phi_ne_zero (hphi : ∀ t, HasDerivAt φ (φ1 t) t) {t : ℝ}
    (ht : φ t ≠ 0) : ∀ᶠ u in nhds t, φ u ≠ 0 :=
  (hphi t).continuousAt.eventually_ne ht

end Profile

end BryantVerification
