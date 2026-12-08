import BryantSymmetry.HeatHessianAdjoint
import BryantSymmetry.HeatHessianWeakL1L2

noncomputable section
open MeasureTheory Set Filter
open scoped ENNReal
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean

set_option maxHeartbeats 1200000
set_option backward.isDefEq.respectTransparency false
local notation "ST" => WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))

theorem timeReflectionLp_distribution (f : Lp ℂ 2 (volume : Measure ST)) (t : ℝ) :
    volume {z : ST | t < ‖timeReflectionLp 2 f z‖} = volume {z : ST | t < ‖f z‖} := by
  calc
    _ = volume {z : ST | t < ‖f (timeReflection z)‖} := by
      apply measure_congr
      filter_upwards [timeReflectionLp_ae 2 f] with z hz
      apply propext
      change (t < ‖timeReflectionLp 2 f z‖) ↔ (t < ‖f (timeReflection z)‖)
      rw [hz]
    _ = _ := (timeReflection (V := EuclideanSpace ℝ (Fin 3))).measurePreserving.measure_preimage
      (measurableSet_lt measurable_const (Lp.stronglyMeasurable f).measurable.norm).nullMeasurableSet

/-- Weak (1,1) for the actual Hilbert adjoint on the full L1-intersection-L2
domain, obtained using time reflection and the proved weak theorem. -/
theorem heatHessianAdjoint_weak_one_one_L1_L2 (v w : EuclideanSpace ℝ (Fin 3))
    (f : ST → ℂ) (h1 : Integrable f volume) (h2 : MemLp f 2 volume)
    {lam : ℝ} (hlam : 0 < lam) :
    volume {z : ST | lam < ‖(heatHessianL2Operator v w).adjoint (h2.toLp f) z‖} ≤
      ENNReal.ofReal ((4 * heatHessianWeakConstant v w) * (∫ z : ST, ‖f z‖) / lam) := by
  let J := timeReflection (V := EuclideanSpace ℝ (Fin 3))
  have hJ := J.measurePreserving
  have h1J : Integrable (fun z => f (J z)) volume :=
    hJ.integrable_comp_of_integrable h1
  have h2J := h2.comp_measurePreserving hJ
  have hin : timeReflectionLp 2 (h2.toLp f) = h2J.toLp (fun z => f (J z)) := rfl
  rw [heatHessianL2Operator_adjoint]
  change volume {z : ST | lam < ‖timeReflectionLp 2
    (heatHessL2 v w (timeReflectionLp 2 (h2.toLp f))) z‖} ≤ _
  rw [timeReflectionLp_distribution, hin]
  have hh := heatHessianL2_weak_one_one_L1_L2 v w (fun z => f (J z)) h1J h2J hlam
  have hm : (∫ z : ST, ‖f (J z)‖) = ∫ z : ST, ‖f z‖ :=
    hJ.integral_comp J.toHomeomorph.measurableEmbedding (fun z : ST => ‖f z‖)
  simpa only [hm] using hh

end BryantVerification.ParabolicLp
