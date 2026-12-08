import BryantSymmetry.HeatEllipticity

noncomputable section
open MeasureTheory
open scoped ENNReal
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ

theorem heatHormanderConst_nonneg (b : OrthonormalBasis (Fin 3) ℝ E3) :
    0 ≤ heatHessianHormanderConst E3 := by
  simpa only [b.orthonormal.norm_eq_one, mul_one] using hessianHormanderFactor_nonneg (b 0) (b 0)

def heatEllipticConstant (ell : ℝ) : ℝ :=
  9 * (48 * (4096 + 128 * (1/ell)^2 + 4 * heatHessianHormanderConst E3 * (1/ell)) +
    6 * (1/ell)^2)^(5/6:ℝ)

theorem heatEllipticConstant_pos (b : OrthonormalBasis (Fin 3) ℝ E3) {ell : ℝ} (hell : 0 < ell) :
    0 < heatEllipticConstant ell := by
  have hH := heatHormanderConst_nonneg b
  unfold heatEllipticConstant
  positivity

theorem heatHessianInterpolationConstant_bound (b : OrthonormalBasis (Fin 3) ℝ E3)
    (v w : E3) {t : ℝ} (ht : 0 ≤ t) (hp : ‖v‖*‖w‖ ≤ t) :
    heatHessianInterpolationConstant v w ≤
      (48*(4096+128*t^2+4*heatHessianHormanderConst E3*t)+6*t^2)^(5/6:ℝ) := by
  have hH := heatHormanderConst_nonneg b
  have hn : 0 ≤ ‖v‖*‖w‖ := mul_nonneg (norm_nonneg _) (norm_nonneg _)
  have hs : (‖v‖*‖w‖)^2 ≤ t^2 := by nlinarith
  unfold heatHessianInterpolationConstant heatHessianWeakConstant
  apply Real.rpow_le_rpow (by positivity) _ (by norm_num)
  have hh := mul_le_mul_of_nonneg_left hp (by positivity : 0 ≤ 4*heatHessianHormanderConst E3)
  nlinarith only [hs, hh]

/-- The constant is independent of the frame and of A beyond its lower
ellipticity bound. No continuity or compactness of a family is assumed. -/
theorem heatMatrixConstant_uniform (b : OrthonormalBasis (Fin 3) ℝ E3) (A : M3) (hA : A.PosDef)
    {ell : ℝ} (hell0 : 0 < ell) (hell : HeatEllipticLower b A ell) :
    heatMatrixConstant b A hA ≤ heatEllipticConstant ell := by
  unfold heatMatrixConstant
  calc
    _ ≤ ∑ _i : Fin 3, ∑ _j : Fin 3,
        (48*(4096+128*(1/ell)^2+4*heatHessianHormanderConst E3*(1/ell))+6*(1/ell)^2)^(5/6:ℝ) := by
      apply Finset.sum_le_sum
      intro i hi
      apply Finset.sum_le_sum
      intro j hj
      exact heatHessianInterpolationConstant_bound b _ _ (by positivity)
        (heatSqrt_inverse_pair_bound b A hA hell0 hell i j)
    _ = _ := by simp [heatEllipticConstant]; ring

def heatUniformInteriorConstant (ell M : ℝ) : ℝ :=
  2*heatEllipticConstant ell*(1+8*smoothStepBound+240*M*smoothStepBound)

def heatUniformAbsorptionConstant (ell M : ℝ) : ℝ :=
  4*heatUniformInteriorConstant ell M+480*(heatUniformInteriorConstant ell M)^2+
    576*heatUniformInteriorConstant ell M*smoothStepBound

theorem heatUniformInteriorConstant_pos (b : OrthonormalBasis (Fin 3) ℝ E3) {ell M : ℝ}
    (hell : 0 < ell) (hM : 0 ≤ M) : 0 < heatUniformInteriorConstant ell M := by
  have hC := heatEllipticConstant_pos b hell
  have hD := smoothStepBound_pos
  unfold heatUniformInteriorConstant
  positivity

theorem heatInteriorConstant_uniform (b : OrthonormalBasis (Fin 3) ℝ E3) (A : M3) (hA : A.PosDef)
    {ell M : ℝ} (hell0 : 0 < ell) (hell : HeatEllipticLower b A ell) (hM : 0 ≤ M) :
    heatInteriorConstant b A hA M ≤ heatUniformInteriorConstant ell M := by
  have hD := smoothStepBound_pos.le
  unfold heatInteriorConstant heatUniformInteriorConstant
  gcongr
  exact heatMatrixConstant_uniform b A hA hell0 hell

theorem heatAbsorptionConstant_uniform (b : OrthonormalBasis (Fin 3) ℝ E3) (A : M3) (hA : A.PosDef)
    {ell M : ℝ} (hell0 : 0 < ell) (hell : HeatEllipticLower b A ell) (hM : 0 ≤ M) :
    heatInteriorAbsorptionConstant b A hA M ≤ heatUniformAbsorptionConstant ell M := by
  have hD := smoothStepBound_pos.le
  have hL := (heatInteriorConstant_pos b A hA hM).le
  have hU := (heatUniformInteriorConstant_pos b hell0 hM).le
  have hh := heatInteriorConstant_uniform b A hA hell0 hell hM
  unfold heatInteriorAbsorptionConstant heatUniformAbsorptionConstant
  gcongr

end BryantVerification.ParabolicLp
