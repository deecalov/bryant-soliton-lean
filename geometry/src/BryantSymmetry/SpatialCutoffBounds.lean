import BryantSymmetry.SpatialCutoff

noncomputable section
open MeasureTheory Set Filter Real
open scoped Topology ContDiff RealInnerProductSpace
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

theorem radial_first_factor_bound {r s : ℝ} (hr : 0 ≤ r) (hrs : r < s)
    (x v : E) (hx : ‖x‖ ≤ s) :
    |-2 * ⟪x,v⟫ / (s ^ 2 - r ^ 2)| ≤ (2 / (s - r)) * ‖v‖ := by
  have hD := spatialCutoff_den_pos hr hrs
  have hg : 0 < s - r := sub_pos.mpr hrs
  rw [abs_div, abs_mul, abs_of_pos hD]
  norm_num only [abs_neg, abs_of_nonneg (by norm_num : (0:ℝ) ≤ 2)]
  apply (div_le_iff₀ hD).mpr
  have he : (2 / (s - r) * ‖v‖) * (s ^ 2 - r ^ 2) = 2 * ‖v‖ * (s + r) := by
    field_simp; ring
  rw [he]
  have hb := abs_real_inner_le_norm x v
  have hs := mul_le_mul_of_nonneg_right hx (norm_nonneg v)
  have hp := mul_nonneg hr (norm_nonneg v)
  nlinarith only [hb, hs, hp]

theorem radial_second_factor_bound {r s : ℝ} (hr : 0 ≤ r) (hrs : r < s) (v w : E) :
    |-2 * ⟪v,w⟫ / (s ^ 2 - r ^ 2)| ≤ (2 / (s - r) ^ 2) * ‖v‖ * ‖w‖ := by
  have hD := spatialCutoff_den_pos hr hrs
  have hg : 0 < s - r := sub_pos.mpr hrs
  have hgap : (s - r) ^ 2 ≤ s ^ 2 - r ^ 2 := by nlinarith [mul_nonneg hr hg.le]
  rw [abs_div, abs_mul, abs_of_pos hD]
  norm_num only [abs_neg, abs_of_nonneg (by norm_num : (0:ℝ) ≤ 2)]
  calc
    2 * |⟪v,w⟫| / (s ^ 2 - r ^ 2) ≤ 2 * (‖v‖ * ‖w‖) / (s ^ 2 - r ^ 2) := by
      gcongr; exact abs_real_inner_le_norm v w
    _ ≤ 2 * (‖v‖ * ‖w‖) / (s - r) ^ 2 :=
      div_le_div_of_nonneg_left (by positivity) (sq_pos_of_pos hg) hgap
    _ = _ := by ring

omit [InnerProductSpace ℝ E] in
theorem spatialCutoffArgument_neg {r s : ℝ} (hr : 0 ≤ r) (hrs : r < s) {x : E} (hx : s < ‖x‖) :
    spatialCutoffArgument r s x < 0 := by
  apply div_neg_of_neg_of_pos _ (spatialCutoff_den_pos hr hrs)
  have hs : 0 < s := lt_of_le_of_lt hr hrs
  nlinarith

theorem spatialCutoff_first_bound {r s : ℝ} (hr : 0 ≤ r) (hrs : r < s) (x v : E) :
    ‖fderiv ℝ (spatialCutoff (E := E) r s) x v‖ ≤ (2 * smoothStepBound / (s - r)) * ‖v‖ := by
  have hg : 0 < s - r := sub_pos.mpr hrs
  have hS : 0 ≤ smoothStepBound := smoothStepBound_pos.le
  by_cases hx : ‖x‖ ≤ s
  · have ha : ‖-2 * ⟪x,v⟫ / (s ^ 2 - r ^ 2)‖ ≤ (2 / (s - r)) * ‖v‖ := by
      simpa only [Real.norm_eq_abs] using radial_first_factor_bound hr hrs x v hx
    rw [spatialCutoff_first, norm_mul]
    exact (mul_le_mul (smoothStep_first_bound _) ha (norm_nonneg _) smoothStepBound_pos.le).trans_eq (by ring)
  · have han := spatialCutoffArgument_neg hr hrs (lt_of_not_ge hx)
    have hz : spatialCutoffArgument r s x ∉ Icc (0:ℝ) 1 := fun h => not_le_of_gt han h.1
    rw [spatialCutoff_first, smoothStep_deriv_zero_outside hz, zero_mul, norm_zero]
    exact mul_nonneg (div_nonneg (mul_nonneg (by norm_num) smoothStepBound_pos.le) hg.le) (norm_nonneg _)

theorem spatialCutoff_second_bound {r s : ℝ} (hr : 0 ≤ r) (hrs : r < s) (x v w : E) :
    ‖fderiv ℝ (fun y => fderiv ℝ (spatialCutoff (E := E) r s) y w) x v‖ ≤
      (6 * smoothStepBound / (s - r) ^ 2) * ‖v‖ * ‖w‖ := by
  have hg : 0 < s - r := sub_pos.mpr hrs
  have hS : 0 ≤ smoothStepBound := smoothStepBound_pos.le
  by_cases hx : ‖x‖ ≤ s
  · have hv : ‖-2 * ⟪x,v⟫ / (s ^ 2 - r ^ 2)‖ ≤ (2 / (s - r)) * ‖v‖ := by
      simpa only [Real.norm_eq_abs] using radial_first_factor_bound hr hrs x v hx
    have hw : ‖-2 * ⟪x,w⟫ / (s ^ 2 - r ^ 2)‖ ≤ (2 / (s - r)) * ‖w‖ := by
      simpa only [Real.norm_eq_abs] using radial_first_factor_bound hr hrs x w hx
    have hvw : ‖-2 * ⟪v,w⟫ / (s ^ 2 - r ^ 2)‖ ≤ (2 / (s - r) ^ 2) * ‖v‖ * ‖w‖ := by
      simpa only [Real.norm_eq_abs] using radial_second_factor_bound hr hrs v w
    calc
      _ ≤ ‖deriv (deriv smoothTransition) (spatialCutoffArgument r s x)‖ *
          ‖-2 * ⟪x,v⟫ / (s ^ 2 - r ^ 2)‖ * ‖-2 * ⟪x,w⟫ / (s ^ 2 - r ^ 2)‖ +
          ‖deriv smoothTransition (spatialCutoffArgument r s x)‖ * ‖-2 * ⟪v,w⟫ / (s ^ 2 - r ^ 2)‖ := by
        rw [spatialCutoff_second]
        exact (norm_add_le _ _).trans_eq (by rw [norm_mul, norm_mul, norm_mul])
      _ ≤ smoothStepBound * ((2 / (s - r)) * ‖v‖) * ((2 / (s - r)) * ‖w‖) +
          smoothStepBound * ((2 / (s - r) ^ 2) * ‖v‖ * ‖w‖) := by
        gcongr
        · exact smoothStep_second_bound _
        · exact smoothStep_first_bound _
      _ = _ := by field_simp; ring
  · have han := spatialCutoffArgument_neg hr hrs (lt_of_not_ge hx)
    have hz : spatialCutoffArgument r s x ∉ Icc (0:ℝ) 1 := fun h => not_le_of_gt han h.1
    rw [spatialCutoff_second, smoothStep_deriv_zero_outside hz, smoothStep_second_zero_outside hz]
    simp only [zero_mul, add_zero, norm_zero]
    exact mul_nonneg (mul_nonneg (div_nonneg (mul_nonneg (by norm_num) smoothStepBound_pos.le) (sq_nonneg _))
      (norm_nonneg _)) (norm_nonneg _)

end BryantVerification.ParabolicLp
