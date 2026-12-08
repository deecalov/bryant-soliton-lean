import BryantVerification.GeometricSolitonNormalize
import BryantVerification.CartesianCurvatureCoefficients
import BryantVerification.CartesianSectional

/-! # Positive Ricci curvature derived on the negative-tip soliton branch

No Ricci sign or comparison with a certified model is assumed. The signs
follow from the soliton profile equations, and positive rescaling removes
the fixed tip normalization. The statement concerns the existing coordinate
soliton class; the intrinsic normal-coordinate construction is separate.
-/

namespace BryantVerification

open CartesianChart

theorem curvature_coefficients_of_radial_profile
    {A A1 A2 B B1 B2 : ℝ → ℝ} (hD : CoefficientData A A1 A2 B B1 B2)
    {s : ℝ} (hs : 0 < s) :
    curvatureC (coeffP A A1) (coeffQ B A1) s = (1 - radialProfile A A1 s) / s ∧
    curvatureC (coeffP A A1) (coeffQ B A1) s -
      s * curvatureE (coeffP A A1) (coeffP1 A A1 A2) (coeffR A A1 B B1) s =
        -radialProfileSlope A A1 A2 s := by
  have hn := hD.hnorm s
  have hn1 := coefficientData_norm_deriv hD s
  have hb : B s = (1 - A s) / s := (eq_div_iff hs.ne').mpr (by linarith)
  have hb1 : B1 s = -(A1 s + B s) / s := (eq_div_iff hs.ne').mpr (by linarith)
  constructor
  · unfold curvatureC coeffP coeffQ radialProfile radialAreaSlope
    rw [hb]
    field_simp [hD.hAne s, hs.ne']
    ring
  · unfold curvatureC curvatureE coeffP coeffP1 coeffQ coeffR
      radialProfileSlope radialAreaSlope
    rw [hb1, hb]
    field_simp [hD.hAne s, hs.ne']
    ring

theorem RegularGeometricSoliton.curvature_coefficients_positive
    {N : ℕ} (c : RegularGeometricSoliton N) {s : ℝ} (hs : 0 ≤ s) :
    0 < curvatureC (coeffP c.A c.A1) (coeffQ c.B c.A1) s ∧
    0 < curvatureC (coeffP c.A c.A1) (coeffQ c.B c.A1) s -
      s * curvatureE (coeffP c.A c.A1) (coeffP1 c.A c.A1 c.A2)
        (coeffR c.A c.A1 c.B c.B1) s := by
  rcases eq_or_lt_of_le hs with rfl | hs
  · rw [curvatureC_at_tip c.coefficients c.A_zero, zero_mul, sub_zero]
    have hneg := normalizedTipSlope_neg c.dimension_real
    rw [← c.scale] at hneg
    constructor <;> linarith
  · obtain ⟨hC, hK⟩ := curvature_coefficients_of_radial_profile c.coefficients hs
    rw [hK, hC]
    exact ⟨div_pos (sub_pos.mpr (c.profile_lt_one hs)) hs,
      neg_pos.mpr (c.radial_concavity_strict s hs)⟩

theorem RegularGeometricSoliton.ricci_positive
    {N : ℕ} (c : RegularGeometricSoliton N) (x v : Fin N → ℝ) (hv : v ≠ 0) :
    0 < ricciQuadratic (gCart c.A c.B) (ginvCart c.A c.B) x v := by
  have hcurv := c.curvature_coefficients_positive (sq_nonneg' x)
  exact ricciQuadratic_pos_of_coefficients
    (christoffel_gCart c.coefficients.hAd c.coefficients.hBd c.coefficients.hAne
      c.coefficients.hnorm (coeffP_rel c.coefficients) coeffQ_rel (coeffR_rel c.coefficients))
    (coeffP_hasDeriv c.coefficients) (coeffQ_hasDeriv c.coefficients)
    (coeffR_hasDeriv c.coefficients) (by have hN := c.dimension; omega)
    x v hv (c.A_pos _) (c.coefficients.hnorm _)
    (curvature_metric_compatibility c.coefficients _) hcurv.1 hcurv.2

theorem ricciQuadratic_dilation {N : ℕ}
    (g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ)
    (a : ℝ) (x v : Fin N → ℝ) :
    ricciQuadratic (fun y => g (a • y)) (fun y => gi (a • y)) x v =
      a ^ 2 * ricciQuadratic g gi (a • x) v := by
  simp only [ricciQuadratic, metricPair, cartDot, ricci_dilation, Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro i _
  simp only [Finset.sum_mul, Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro j _
  ring

theorem UnscaledGeometricSoliton.ricci_positive
    {N : ℕ} (c : UnscaledGeometricSoliton N) (x v : Fin N → ℝ) (hv : v ≠ 0) :
    0 < ricciQuadratic (gCart c.A c.B) (ginvCart c.A c.B) x v := by
  let a := c.normalizationFactor
  have ha : 0 < a := c.normalizationFactor_pos
  have h := c.normalize.ricci_positive (a⁻¹ • x) v hv
  change 0 < ricciQuadratic
    (gCart (fun s => c.A (a ^ 2 * s)) (fun s => a ^ 2 * c.B (a ^ 2 * s)))
    (ginvCart (fun s => c.A (a ^ 2 * s)) (fun s => a ^ 2 * c.B (a ^ 2 * s)))
      (a⁻¹ • x) v at h
  rw [gCart_rescale, ginvCart_rescale, ricciQuadratic_dilation] at h
  simp only [smul_smul, mul_inv_cancel₀ ha.ne', one_smul] at h
  exact (mul_pos_iff.mp h).resolve_right (fun hbad => (sq_nonneg a).not_gt hbad.1) |>.2

end BryantVerification
