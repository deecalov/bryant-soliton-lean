import BryantSymmetry.HeatHessianComplexWeakType
import BryantSymmetry.JointL1L2Density
import BryantSymmetry.WeakTypeL2Closure

noncomputable section
open MeasureTheory Set Filter Real
open scoped Topology ContDiff ENNReal
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean

set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
local notation "ST" => WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))

/-- The genuine Gaussian-Hessian L2 operator has weak type (1,1) on ALL
complex L1-intersection-L2 sources, with the same constant as on smooth
compact tests. The joint approximation and its limit are proved internally. -/
theorem heatHessianL2_weak_one_one_L1_L2 (v w : EuclideanSpace ℝ (Fin 3))
    (f : ST → ℂ) (h1 : Integrable f volume) (h2 : MemLp f 2 volume)
    {lam : ℝ} (hlam : 0<lam) :
    volume {z : ST | lam<‖heatHessL2 v w (h2.toLp f) z‖}≤
      ENNReal.ofReal ((4*heatHessianWeakConstant v w)*(∫ z : ST, ‖f z‖)/lam) := by
  obtain ⟨g,hc,hg,hL1,hL2⟩ := exists_joint_L1_L2_sequence parabolicSpaceTimeCoordinates f h1 h2
  let G (n : ℕ) : Lp ℂ 2 (volume : Measure ST) :=
    ((hg n).continuous.memLp_of_hasCompactSupport (hc n)).toLp (g n)
  let F := fun n => heatHessL2 v w (G n)
  let F0 := heatHessL2 v w (h2.toLp f)
  let C := 4*heatHessianWeakConstant v w
  let mass := ∫ z : ST, ‖f z‖
  let delta (n : ℕ) := ∫ z : ST, ‖f z-g n z‖
  have hC : 0≤C := by have hp := heatHessianWeakConstant_pos v w; positivity
  have hmass : 0≤mass := integral_nonneg (fun _ => norm_nonneg _)
  have hF : Tendsto F atTop (𝓝 F0) := by
    have hh := ((heatHessianL2Operator v w).continuous.tendsto (h2.toLp f)).comp hL2
    exact hh
  apply weak_one_one_closed_L2 F F0 hF hC hmass delta
    (fun n => integral_nonneg (fun _ => norm_nonneg _)) hL1 _ hlam
  intro n t ht
  have hgI : Integrable (g n) volume := (hg n).continuous.integrable_of_hasCompactSupport (hc n)
  have hmassn : (∫ z : ST, ‖g n z‖)≤mass+delta n := by
    calc
      _ ≤ ∫ z : ST, (‖f z‖+‖f z-g n z‖) := by
        apply integral_mono hgI.norm (h1.norm.add (h1.sub hgI).norm)
        intro z
        change ‖g n z‖≤‖f z‖+‖f z-g n z‖
        have heq : g n z=f z-(f z-g n z) := by abel
        nth_rw 1 [heq]
        exact norm_sub_le _ _
      _ = mass+delta n := integral_add h1.norm (h1.sub hgI).norm
  apply (heatHessianL2_weak_one_one_complex v w (g n) (hg n) (hc n) ht).trans
  apply ENNReal.ofReal_le_ofReal
  exact div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left hmassn hC) ht.le

end BryantVerification.ParabolicLp
