import BryantVerification.GeometricSolitonUnscaled
import BryantVerification.CartesianDilation

/-! # Normalization is a proved change of scale, not an input equation -/

namespace BryantVerification

open CartesianChart

namespace UnscaledGeometricSoliton

variable {N : ℕ} (c : UnscaledGeometricSoliton N)

/-- Positive dilations preserve the unnormalized Bryant branch. -/
noncomputable def rescale (a : ℝ) (ha : 0 < a) : UnscaledGeometricSoliton N where
  A s := c.A (a ^ 2 * s)
  A1 s := a ^ 2 * c.A1 (a ^ 2 * s)
  A2 s := (a ^ 2) ^ 2 * c.A2 (a ^ 2 * s)
  B s := a ^ 2 * c.B (a ^ 2 * s)
  B1 s := (a ^ 2) ^ 2 * c.B1 (a ^ 2 * s)
  B2 s := (a ^ 2) ^ 3 * c.B2 (a ^ 2 * s)
  Fp s := c.Fp (a ^ 2 * s)
  F1 s := a ^ 2 * c.F1 (a ^ 2 * s)
  F2 s := (a ^ 2) ^ 2 * c.F2 (a ^ 2 * s)
  dimension := c.dimension
  coefficients := c.coefficients.rescale (a ^ 2)
  A_zero := by simpa only [mul_zero] using c.A_zero
  A_pos s := c.A_pos _
  potential s := by
    have hd := (c.potential (a ^ 2 * s)).comp s
      ((hasDerivAt_id' (x := s)).const_mul (a ^ 2))
    apply hd.congr_deriv
    ring
  potential_derivative s := by
    have hd := ((c.potential_derivative (a ^ 2 * s)).comp s
      ((hasDerivAt_id' (x := s)).const_mul (a ^ 2))).const_mul (a ^ 2)
    apply hd.congr_deriv
    ring
  soliton := soliton_cartesian_rescale c.soliton a
  tip_negative := by
    simpa only [mul_zero] using mul_neg_of_pos_of_neg (sq_pos_of_pos ha) c.tip_negative

theorem rescale_tip_slope (a : ℝ) (ha : 0 < a) :
    3 * (c.rescale a ha).A1 0 = a ^ 2 * (3 * c.A1 0) := by
  simp only [rescale, mul_zero]
  ring

include c in
theorem dimension_real : 2 < (N : ℝ) := by
  have hn := c.dimension
  exact_mod_cast (by omega : 2 < N)

theorem tip_slope_neg : 3 * c.A1 0 < 0 := mul_neg_of_pos_of_neg (by norm_num) c.tip_negative

/-- The coordinate dilation factor. Its square is the ratio of the normalized
tip slope to the actual tip slope; the length factor is not this square. -/
noncomputable def normalizationFactor : ℝ :=
  Real.sqrt (normalizedTipSlope (N : ℝ) / (3 * c.A1 0))

theorem normalizationRatio_pos : 0 < normalizedTipSlope (N : ℝ) / (3 * c.A1 0) :=
  div_pos_of_neg_of_neg (normalizedTipSlope_neg c.dimension_real) c.tip_slope_neg

theorem normalizationFactor_pos : 0 < c.normalizationFactor :=
  Real.sqrt_pos.mpr c.normalizationRatio_pos

theorem normalizationFactor_sq :
    c.normalizationFactor ^ 2 = normalizedTipSlope (N : ℝ) / (3 * c.A1 0) :=
  Real.sq_sqrt c.normalizationRatio_pos.le

theorem normalization_scale :
    3 * (c.normalizationFactor ^ 2 * c.A1 0) = normalizedTipSlope (N : ℝ) := by
  calc
    3 * (c.normalizationFactor ^ 2 * c.A1 0) =
        c.normalizationFactor ^ 2 * (3 * c.A1 0) := by ring
    _ = normalizedTipSlope (N : ℝ) :=
      (eq_div_iff c.tip_slope_neg.ne).mp c.normalizationFactor_sq

/-- All fixed-scale hypotheses are now obtained by normalization. -/
noncomputable def normalize : RegularGeometricSoliton N where
  A := (c.rescale c.normalizationFactor c.normalizationFactor_pos).A
  A1 := (c.rescale c.normalizationFactor c.normalizationFactor_pos).A1
  A2 := (c.rescale c.normalizationFactor c.normalizationFactor_pos).A2
  B := (c.rescale c.normalizationFactor c.normalizationFactor_pos).B
  B1 := (c.rescale c.normalizationFactor c.normalizationFactor_pos).B1
  B2 := (c.rescale c.normalizationFactor c.normalizationFactor_pos).B2
  Fp := (c.rescale c.normalizationFactor c.normalizationFactor_pos).Fp
  F1 := (c.rescale c.normalizationFactor c.normalizationFactor_pos).F1
  F2 := (c.rescale c.normalizationFactor c.normalizationFactor_pos).F2
  dimension := c.dimension
  coefficients := (c.rescale c.normalizationFactor c.normalizationFactor_pos).coefficients
  A_zero := (c.rescale c.normalizationFactor c.normalizationFactor_pos).A_zero
  A_pos := (c.rescale c.normalizationFactor c.normalizationFactor_pos).A_pos
  potential := (c.rescale c.normalizationFactor c.normalizationFactor_pos).potential
  potential_derivative := (c.rescale c.normalizationFactor c.normalizationFactor_pos).potential_derivative
  soliton := (c.rescale c.normalizationFactor c.normalizationFactor_pos).soliton
  scale := by simpa only [rescale, mul_zero] using c.normalization_scale

theorem normalize_A (s : ℝ) : c.normalize.A s = c.A (c.normalizationFactor ^ 2 * s) := rfl
theorem normalize_B (s : ℝ) :
    c.normalize.B s = c.normalizationFactor ^ 2 * c.B (c.normalizationFactor ^ 2 * s) := rfl
theorem normalize_potential (s : ℝ) :
    c.normalize.Fp s = c.Fp (c.normalizationFactor ^ 2 * s) := rfl

theorem normalizationFactor_ofNormalized (d : RegularGeometricSoliton N) :
    (ofNormalized d).normalizationFactor = 1 := by
  have hn := (ofNormalized d).dimension_real
  have hneg := normalizedTipSlope_neg hn
  change Real.sqrt (normalizedTipSlope (N : ℝ) / (3 * d.A1 0)) = 1
  rw [d.scale, div_self hneg.ne, Real.sqrt_one]

end UnscaledGeometricSoliton
end BryantVerification
