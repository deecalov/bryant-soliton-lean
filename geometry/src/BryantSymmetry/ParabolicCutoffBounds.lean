import BryantSymmetry.ParabolicCutoff

noncomputable section
open MeasureTheory LineDeriv Set
open scoped ENNReal LineDeriv ContDiff
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V] [FiniteDimensional ℝ V]

theorem real_schwartz_second_apply {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (f : SchwartzMap E ℝ) (v w z : E) :
    (∂_{v} (∂_{w} f)) z = fderiv ℝ (fun y => fderiv ℝ f y w) z v := by
  rw [SchwartzMap.lineDerivOp_apply_eq_fderiv]
  congr 2

theorem parabolicCutoff_norm_le {r s : ℝ} (hr : 0 ≤ r) (hrs : r < s) (z : WithLp 2 (ℝ × V)) :
    ‖parabolicCutoff (V := V) r s hr hrs z‖ ≤ 1 := by
  rw [parabolicCutoff_apply, Real.norm_of_nonneg (parabolicCutoffFun_bounds r s z).1]
  exact (parabolicCutoffFun_bounds r s z).2

theorem parabolicCutoff_time {r s : ℝ} (hr : 0 ≤ r) (hrs : r < s) (z : WithLp 2 (ℝ × V)) :
    (∂_{heatTimeDirection (V := V)} (parabolicCutoff (V := V) r s hr hrs)) z =
      deriv (temporalCutoff r ((r+s)/2)) z.fst * spatialCutoff r ((r+s)/2) z.snd := by
  rw [SchwartzMap.lineDerivOp_apply_eq_fderiv]
  exact splitProduct_time _ _ z ((temporalCutoff_smooth _ _).differentiable (by simp) _)
    ((spatialCutoff_smooth _ _).differentiable (by simp) _)

theorem parabolicCutoff_space {r s : ℝ} (hr : 0 ≤ r) (hrs : r < s) (z : WithLp 2 (ℝ × V)) (v : V) :
    (∂_{heatSpaceDirection v} (parabolicCutoff (V := V) r s hr hrs)) z =
      temporalCutoff r ((r+s)/2) z.fst * fderiv ℝ (spatialCutoff r ((r+s)/2)) z.snd v := by
  rw [SchwartzMap.lineDerivOp_apply_eq_fderiv]
  exact splitProduct_space _ _ z v ((temporalCutoff_smooth _ _).differentiable (by simp) _)
    ((spatialCutoff_smooth _ _).differentiable (by simp) _)

theorem parabolicCutoff_space_second {r s : ℝ} (hr : 0 ≤ r) (hrs : r < s)
    (z : WithLp 2 (ℝ × V)) (v w : V) :
    (∂_{heatSpaceDirection v} (∂_{heatSpaceDirection w} (parabolicCutoff (V := V) r s hr hrs))) z =
      temporalCutoff r ((r+s)/2) z.fst *
        fderiv ℝ (fun y => fderiv ℝ (spatialCutoff r ((r+s)/2)) y w) z.snd v := by
  rw [real_schwartz_second_apply]
  exact splitProduct_space_second _ _ z v w (temporalCutoff_smooth _ _) (spatialCutoff_smooth _ _)

theorem parabolicCutoff_time_bound {r s : ℝ} (hr : 0 ≤ r) (hrs : r < s) (z : WithLp 2 (ℝ × V)) :
    ‖(∂_{heatTimeDirection (V := V)} (parabolicCutoff (V := V) r s hr hrs)) z‖ ≤ 8 * smoothStepBound / (s-r)^2 := by
  have hm : r < (r+s)/2 := by linarith
  have hg : 0 < s-r := sub_pos.mpr hrs
  have hS : 0 ≤ smoothStepBound := smoothStepBound_pos.le
  have hφ : ‖spatialCutoff r ((r+s)/2) z.snd‖ ≤ 1 := by
    rw [Real.norm_of_nonneg (spatialCutoff_bounds _ _ _).1]
    exact (spatialCutoff_bounds _ _ _).2
  rw [parabolicCutoff_time, norm_mul]
  exact (mul_le_mul (temporalCutoff_deriv_bound hr hm _) hφ (norm_nonneg _) (by positivity)).trans_eq
    (by rw [show (r+s)/2-r = (s-r)/2 by ring]; field_simp [hg.ne']; ring)

theorem parabolicCutoff_space_bound {r s : ℝ} (hr : 0 ≤ r) (hrs : r < s)
    (z : WithLp 2 (ℝ × V)) (v : V) :
    ‖(∂_{heatSpaceDirection v} (parabolicCutoff (V := V) r s hr hrs)) z‖ ≤ (4 * smoothStepBound / (s-r)) * ‖v‖ := by
  have hm : r < (r+s)/2 := by linarith
  have hg : 0 < s-r := sub_pos.mpr hrs
  have hS : 0 ≤ smoothStepBound := smoothStepBound_pos.le
  rw [parabolicCutoff_space, norm_mul]
  exact (mul_le_mul (temporalCutoff_norm_le _ _ _) (spatialCutoff_first_bound hr hm _ v)
    (norm_nonneg _) (by norm_num : (0:ℝ) ≤ 1)).trans_eq (by rw [show (r+s)/2-r = (s-r)/2 by ring]; field_simp [hg.ne']; ring)

theorem parabolicCutoff_space_second_bound {r s : ℝ} (hr : 0 ≤ r) (hrs : r < s)
    (z : WithLp 2 (ℝ × V)) (v w : V) :
    ‖(∂_{heatSpaceDirection v} (∂_{heatSpaceDirection w} (parabolicCutoff (V := V) r s hr hrs))) z‖ ≤
      (24 * smoothStepBound / (s-r)^2) * ‖v‖ * ‖w‖ := by
  have hm : r < (r+s)/2 := by linarith
  have hg : 0 < s-r := sub_pos.mpr hrs
  have hS : 0 ≤ smoothStepBound := smoothStepBound_pos.le
  rw [parabolicCutoff_space_second, norm_mul]
  exact (mul_le_mul (temporalCutoff_norm_le _ _ _) (spatialCutoff_second_bound hr hm _ v w)
    (norm_nonneg _) (by norm_num : (0:ℝ) ≤ 1)).trans_eq (by rw [show (r+s)/2-r = (s-r)/2 by ring]; field_simp [hg.ne']; ring)

end BryantVerification.ParabolicLp
