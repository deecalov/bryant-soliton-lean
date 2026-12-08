import BryantSymmetry.SpatialCutoffBounds

noncomputable section
open MeasureTheory Set Filter Real
open scoped Topology ContDiff
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false

def temporalCutoff (r s t : ℝ) : ℝ :=
  smoothTransition ((s ^ 2 + t) / (s ^ 2 - r ^ 2)) *
    smoothTransition ((s ^ 2 - t) / (s ^ 2 - r ^ 2))

theorem temporalCutoff_smooth (r s : ℝ) : ContDiff ℝ ∞ (temporalCutoff r s) := by
  unfold temporalCutoff
  fun_prop

theorem temporalCutoff_bounds (r s t : ℝ) : 0 ≤ temporalCutoff r s t ∧ temporalCutoff r s t ≤ 1 := by
  constructor
  · exact mul_nonneg (smoothTransition.nonneg _) (smoothTransition.nonneg _)
  · exact (mul_le_mul (smoothTransition.le_one _) (smoothTransition.le_one _)
      (smoothTransition.nonneg _) (by norm_num)).trans_eq (one_mul 1)

theorem temporalCutoff_norm_le (r s t : ℝ) : ‖temporalCutoff r s t‖ ≤ 1 := by
  rw [Real.norm_of_nonneg (temporalCutoff_bounds r s t).1]
  exact (temporalCutoff_bounds r s t).2

theorem temporalCutoff_one {r s t : ℝ} (hr : 0 ≤ r) (hrs : r < s) (ht : |t| ≤ r ^ 2) :
    temporalCutoff r s t = 1 := by
  obtain ⟨hl,hh⟩ := abs_le.mp ht
  have hD := spatialCutoff_den_pos hr hrs
  have hp : 1 ≤ (s ^ 2 + t) / (s ^ 2 - r ^ 2) := (le_div_iff₀ hD).mpr (by nlinarith)
  have hm : 1 ≤ (s ^ 2 - t) / (s ^ 2 - r ^ 2) := (le_div_iff₀ hD).mpr (by nlinarith)
  simp only [temporalCutoff, smoothTransition.one_of_one_le hp, smoothTransition.one_of_one_le hm, one_mul]

theorem temporalCutoff_zero {r s t : ℝ} (hr : 0 ≤ r) (hrs : r < s) (ht : t ∉ Ioo (-s ^ 2) (s ^ 2)) :
    temporalCutoff r s t = 0 := by
  have hD := (spatialCutoff_den_pos hr hrs).le
  by_cases hl : -s ^ 2 < t
  · have hh : s ^ 2 ≤ t := le_of_not_gt (fun h => ht ⟨hl,h⟩)
    have harg : (s ^ 2 - t) / (s ^ 2 - r ^ 2) ≤ 0 := div_nonpos_of_nonpos_of_nonneg (by linarith) hD
    simp only [temporalCutoff, smoothTransition.zero_of_nonpos harg, mul_zero]
  · have harg : (s ^ 2 + t) / (s ^ 2 - r ^ 2) ≤ 0 :=
      div_nonpos_of_nonpos_of_nonneg (by linarith) hD
    simp only [temporalCutoff, smoothTransition.zero_of_nonpos harg, zero_mul]

theorem temporalCutoff_tsupport {r s : ℝ} (hr : 0 ≤ r) (hrs : r < s) :
    tsupport (temporalCutoff r s) ⊆ Icc (-s ^ 2) (s ^ 2) := by
  apply closure_minimal _ isClosed_Icc
  intro t ht
  have hm : t ∈ Ioo (-s ^ 2) (s ^ 2) := by
    by_contra h
    exact (Function.mem_support.mp ht) (temporalCutoff_zero hr hrs h)
  exact ⟨hm.1.le,hm.2.le⟩

theorem temporalCutoff_deriv (r s t : ℝ) :
    deriv (temporalCutoff r s) t =
      deriv smoothTransition ((s ^ 2 + t) / (s ^ 2 - r ^ 2)) * (s ^ 2 - r ^ 2)⁻¹ *
        smoothTransition ((s ^ 2 - t) / (s ^ 2 - r ^ 2)) +
      smoothTransition ((s ^ 2 + t) / (s ^ 2 - r ^ 2)) *
        (deriv smoothTransition ((s ^ 2 - t) / (s ^ 2 - r ^ 2)) * (-(s ^ 2 - r ^ 2)⁻¹)) := by
  have hp : HasDerivAt (fun u => (s ^ 2 + u) / (s ^ 2 - r ^ 2)) (s ^ 2 - r ^ 2)⁻¹ t := by
    convert! ((hasDerivAt_const t (s ^ 2)).add (hasDerivAt_id t)).const_mul (s ^ 2 - r ^ 2)⁻¹ using 1 <;>
      simp [div_eq_mul_inv, mul_comm]
  have hm : HasDerivAt (fun u => (s ^ 2 - u) / (s ^ 2 - r ^ 2)) (-(s ^ 2 - r ^ 2)⁻¹) t := by
    convert! ((hasDerivAt_const t (s ^ 2)).sub (hasDerivAt_id t)).const_mul (s ^ 2 - r ^ 2)⁻¹ using 1 <;>
      simp [div_eq_mul_inv, mul_comm]
  have hd : Differentiable ℝ smoothTransition :=
    (show ContDiff ℝ ∞ smoothTransition from smoothTransition.contDiff).differentiable (by simp)
  have hh := ((hd _).hasDerivAt.comp t hp).mul ((hd _).hasDerivAt.comp t hm)
  exact hh.deriv

theorem temporalCutoff_deriv_bound {r s : ℝ} (hr : 0 ≤ r) (hrs : r < s) (t : ℝ) :
    ‖deriv (temporalCutoff r s) t‖ ≤ 2 * smoothStepBound / (s - r) ^ 2 := by
  have hD := spatialCutoff_den_pos hr hrs
  have hg : 0 < s - r := sub_pos.mpr hrs
  have hS : 0 ≤ smoothStepBound := smoothStepBound_pos.le
  have hgap : (s - r) ^ 2 ≤ s ^ 2 - r ^ 2 := by nlinarith [mul_nonneg hr hg.le]
  have hnp (u : ℝ) : ‖smoothTransition u‖ ≤ 1 := by
    rw [Real.norm_of_nonneg (smoothTransition.nonneg u)]; exact smoothTransition.le_one u
  calc
    _ ≤ (smoothStepBound * (s ^ 2 - r ^ 2)⁻¹) * 1 +
        1 * (smoothStepBound * (s ^ 2 - r ^ 2)⁻¹) := by
      rw [temporalCutoff_deriv]
      refine (norm_add_le _ _).trans ?_
      simp only [norm_mul, norm_neg, norm_inv, Real.norm_of_nonneg hD.le]
      gcongr <;> first | exact smoothStep_first_bound _ | exact hnp _
    _ = 2 * smoothStepBound / (s ^ 2 - r ^ 2) := by ring
    _ ≤ _ := div_le_div_of_nonneg_left (by positivity) (sq_pos_of_pos hg) hgap

end BryantVerification.ParabolicLp
