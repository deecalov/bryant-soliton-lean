import BryantSymmetry.HeatTestIdentity
import Mathlib.MeasureTheory.Measure.Lebesgue.EqHaar

noncomputable section
open MeasureTheory
open scoped ENNReal
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 1200000
variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E]

def linearLpJacobian (L : E ≃L[ℝ] E) : ℝ≥0∞ :=
  ENNReal.ofReal |(LinearMap.det L.toLinearEquiv.toLinearMap)⁻¹|

omit [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E] in
theorem linearLpJacobian_pos (L : E ≃L[ℝ] E) : 0 < linearLpJacobian L := by
  apply ENNReal.ofReal_pos.mpr
  exact abs_pos.mpr (inv_ne_zero L.toLinearEquiv.isUnit_det'.ne_zero)

theorem eLpNorm_linear_change (L : E ≃L[ℝ] E) (f : E → ℂ) (p : ℝ≥0∞) (hp : p ≠ ⊤) :
    eLpNorm (fun x => f (L x)) p volume =
      linearLpJacobian L ^ (1 / p).toReal * eLpNorm f p volume := by
  have hm : Measure.map L volume = linearLpJacobian L • (volume : Measure E) :=
    Measure.map_linearMap_addHaar_eq_smul_addHaar volume L.toLinearEquiv.isUnit_det'.ne_zero
  calc
    eLpNorm (fun x => f (L x)) p volume = eLpNorm f p (Measure.map L volume) :=
      (L.toHomeomorph.measurableEmbedding.eLpNorm_map_measure (g := f)).symm
    _ = _ := by rw [hm, eLpNorm_smul_measure_of_ne_top hp]; rfl

/-- The exact Jacobian cancels from an Lp operator estimate under any
invertible real linear change of variables. -/
theorem Lp_bound_of_linear_change (L : E ≃L[ℝ] E) (f g : E → ℂ)
    (p : ℝ≥0∞) (hp : p ≠ ⊤) (C : ℝ)
    (h : eLpNorm (fun x => f (L x)) p volume ≤
      ENNReal.ofReal C * eLpNorm (fun x => g (L x)) p volume) :
    eLpNorm f p volume ≤ ENNReal.ofReal C * eLpNorm g p volume := by
  rw [eLpNorm_linear_change L f p hp, eLpNorm_linear_change L g p hp] at h
  rw [← mul_assoc, mul_comm (ENNReal.ofReal C), mul_assoc] at h
  apply (ENNReal.mul_le_mul_iff_right
    (ne_of_gt (ENNReal.rpow_pos (linearLpJacobian_pos L) ENNReal.ofReal_ne_top))
    (ENNReal.rpow_ne_top_of_nonneg ENNReal.toReal_nonneg ENNReal.ofReal_ne_top)).mp
  exact h

end BryantVerification.ParabolicLp
