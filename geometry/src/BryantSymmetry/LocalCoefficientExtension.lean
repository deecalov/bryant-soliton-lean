import BryantSymmetry.GeometricHeatSystem

noncomputable section
set_option autoImplicit false
open MeasureTheory Set
namespace BryantVerification.ParabolicLp
local notation "ST" => WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))

/-- Only local continuity is required; no values of a chart inverse outside
its target enter the measurability assertion. -/
theorem local_real_coefficient_meas {Ω : Set ST} (hΩ : MeasurableSet Ω)
    (f : ST → ℝ) (hf : ContinuousOn f Ω) :
    AEStronglyMeasurable (fun z => ((Ω.indicator f z : ℝ) : ℂ)) volume := by
  have hh := (aestronglyMeasurable_indicator_iff hΩ).mpr
    ((Complex.continuous_ofReal.comp_continuousOn hf).aestronglyMeasurable (μ := volume) hΩ)
  have he : (fun z => ((Ω.indicator f z : ℝ) : ℂ)) = Ω.indicator (Complex.ofReal ∘ f) := by
    funext z
    by_cases hz : z ∈ Ω <;> simp [hz]
  rw [he]
  exact hh

end BryantVerification.ParabolicLp
