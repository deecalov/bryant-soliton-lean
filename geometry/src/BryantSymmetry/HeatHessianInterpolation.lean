import BryantSymmetry.HeatHessianAdjointWeak
import BryantSymmetry.MarcinkiewiczInterpolation

noncomputable section
open MeasureTheory Set Filter Real
open scoped ENNReal
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean

set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
local notation "ST" => WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))

def heatHessianInterpolationConstant (v w : EuclideanSpace ℝ (Fin 3)) : ℝ :=
  (48 * heatHessianWeakConstant v w + 6 * (‖v‖ * ‖w‖) ^ 2) ^ (5 / 6 : ℝ)

theorem heatHessianInterpolationConstant_pos (v w : EuclideanSpace ℝ (Fin 3)) :
    0 < heatHessianInterpolationConstant v w := by
  have h := heatHessianWeakConstant_pos v w
  unfold heatHessianInterpolationConstant
  positivity

theorem heatHessianL2_Lp_bound (v w : EuclideanSpace ℝ (Fin 3))
    {p : ℝ} (hp1 : 1 < p) (hp2 : p < 2) (f : Lp ℂ 2 (volume : Measure ST)) :
    eLpNorm (fun x => heatHessL2 v w f x) (ENNReal.ofReal p) volume ≤
      ENNReal.ofReal ((p * (8 * heatHessianWeakConstant v w / (p - 1) +
        4 * (‖v‖ * ‖w‖) ^ 2 / (2 - p))) ^ (1 / p)) *
          eLpNorm (fun x => f x) (ENNReal.ofReal p) volume := by
  have hA : 0 ≤ 4 * heatHessianWeakConstant v w := by
    have h := heatHessianWeakConstant_pos v w
    positivity
  have hw (g : Lp ℂ 2 (volume : Measure ST)) (hg : Integrable (fun x => g x) volume)
      (t : ℝ) (ht : 0 < t) := heatHessianL2_weak_one_one_L1_L2 v w
        (fun x => g x) hg (Lp.memLp g) ht
  have hw' (g : Lp ℂ 2 (volume : Measure ST)) (hg : Integrable (fun x => g x) volume)
      (t : ℝ) (ht : 0 < t) :
      volume {x | t < ‖heatHessianL2Operator v w g x‖} ≤
        ENNReal.ofReal ((4 * heatHessianWeakConstant v w) * (∫ x, ‖g x‖) / t) := by
    simpa only [Lp.toLp_coeFn, heatHessianL2Operator_apply] using hw g hg t ht
  have hh := marcinkiewicz_interpolation (heatHessianL2Operator v w) hA
    (mul_nonneg (norm_nonneg _) (norm_nonneg _)) (heatHessL2_norm v w) hw' hp1 hp2 f
  simpa only [heatHessianL2Operator_apply,
    show 2 * (4 * heatHessianWeakConstant v w) = 8 * heatHessianWeakConstant v w by ring] using hh

theorem heatHessianAdjoint_Lp_bound (v w : EuclideanSpace ℝ (Fin 3))
    {p : ℝ} (hp1 : 1 < p) (hp2 : p < 2) (f : Lp ℂ 2 (volume : Measure ST)) :
    eLpNorm (fun x => (heatHessianL2Operator v w).adjoint f x) (ENNReal.ofReal p) volume ≤
      ENNReal.ofReal ((p * (8 * heatHessianWeakConstant v w / (p - 1) +
        4 * (‖v‖ * ‖w‖) ^ 2 / (2 - p))) ^ (1 / p)) *
          eLpNorm (fun x => f x) (ENNReal.ofReal p) volume := by
  have hA : 0 ≤ 4 * heatHessianWeakConstant v w := by
    have h := heatHessianWeakConstant_pos v w
    positivity
  have hs (g : Lp ℂ 2 (volume : Measure ST)) :
      ‖(heatHessianL2Operator v w).adjoint g‖ ≤ (‖v‖ * ‖w‖) * ‖g‖ := by
    rw [heatHessianL2Operator_adjoint]
    change ‖timeReflectionLp 2 (heatHessL2 v w (timeReflectionLp 2 g))‖ ≤ _
    rw [LinearIsometry.norm_map]
    exact (heatHessL2_norm v w _).trans_eq (by rw [LinearIsometry.norm_map])
  have hw (g : Lp ℂ 2 (volume : Measure ST)) (hg : Integrable (fun x => g x) volume)
      (t : ℝ) (ht : 0 < t) :
      volume {x | t < ‖(heatHessianL2Operator v w).adjoint g x‖} ≤
        ENNReal.ofReal ((4 * heatHessianWeakConstant v w) * (∫ x, ‖g x‖) / t) := by
    simpa only [Lp.toLp_coeFn] using heatHessianAdjoint_weak_one_one_L1_L2 v w
      (fun x => g x) hg (Lp.memLp g) ht
  have hh := marcinkiewicz_interpolation (heatHessianL2Operator v w).adjoint hA
    (mul_nonneg (norm_nonneg _) (norm_nonneg _)) hs hw hp1 hp2 f
  simpa only [show 2 * (4 * heatHessianWeakConstant v w) = 8 * heatHessianWeakConstant v w by ring] using hh

theorem heatHessianL2_Lsix_fifths (v w : EuclideanSpace ℝ (Fin 3))
    (f : Lp ℂ 2 (volume : Measure ST)) :
    eLpNorm (fun x => heatHessL2 v w f x) ((6 : ℝ≥0∞) / 5) volume ≤
      ENNReal.ofReal (heatHessianInterpolationConstant v w) *
        eLpNorm (fun x => f x) ((6 : ℝ≥0∞) / 5) volume := by
  have hh := heatHessianL2_Lp_bound v w (p := 6 / 5) (by norm_num) (by norm_num) f
  have he : ENNReal.ofReal (6 / 5 : ℝ) = (6 : ℝ≥0∞) / 5 := by
    rw [ENNReal.ofReal_div_of_pos (by norm_num)]
    norm_num
  have hc : (6 / 5 : ℝ) * (8 * heatHessianWeakConstant v w / (6 / 5 - 1) +
      4 * (‖v‖ * ‖w‖) ^ 2 / (2 - 6 / 5)) =
        48 * heatHessianWeakConstant v w + 6 * (‖v‖ * ‖w‖) ^ 2 := by ring
  simpa only [he, hc, show (1 / (6 / 5 : ℝ)) = 5 / 6 by norm_num,
    heatHessianInterpolationConstant] using hh

theorem heatHessianAdjoint_Lsix_fifths (v w : EuclideanSpace ℝ (Fin 3))
    (f : Lp ℂ 2 (volume : Measure ST)) :
    eLpNorm (fun x => (heatHessianL2Operator v w).adjoint f x) ((6 : ℝ≥0∞) / 5) volume ≤
      ENNReal.ofReal (heatHessianInterpolationConstant v w) *
        eLpNorm (fun x => f x) ((6 : ℝ≥0∞) / 5) volume := by
  have hh := heatHessianAdjoint_Lp_bound v w (p := 6 / 5) (by norm_num) (by norm_num) f
  have he : ENNReal.ofReal (6 / 5 : ℝ) = (6 : ℝ≥0∞) / 5 := by
    rw [ENNReal.ofReal_div_of_pos (by norm_num)]
    norm_num
  have hc : (6 / 5 : ℝ) * (8 * heatHessianWeakConstant v w / (6 / 5 - 1) +
      4 * (‖v‖ * ‖w‖) ^ 2 / (2 - 6 / 5)) =
        48 * heatHessianWeakConstant v w + 6 * (‖v‖ * ‖w‖) ^ 2 := by ring
  simpa only [he, hc, show (1 / (6 / 5 : ℝ)) = 5 / 6 by norm_num,
    heatHessianInterpolationConstant] using hh

end BryantVerification.ParabolicLp
