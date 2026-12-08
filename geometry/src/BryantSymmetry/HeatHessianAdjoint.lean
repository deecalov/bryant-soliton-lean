import BryantSymmetry.TimeReflectionLp
import Mathlib.Analysis.InnerProductSpace.Adjoint

noncomputable section
open MeasureTheory FourierTransform
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean

set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
  [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V]

omit [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V] in
theorem heatHessSym_timeReflection (v w : V) (z : WithLp 2 (ℝ × V)) :
    heatHessSym v w (timeReflection z) = star (heatHessSym v w z) := by
  simp [heatHessSym]

theorem heatHessFreq_reflected_ae (v w : V)
    (f : Lp ℂ 2 (volume : Measure (WithLp 2 (ℝ × V)))) :
    timeReflectionLp 2 (heatHessFreq v w (timeReflectionLp 2 f)) =ᵐ[volume]
      fun z => star (heatHessSym v w z) * f z := by
  filter_upwards [timeReflectionLp_ae 2 (heatHessFreq v w (timeReflectionLp 2 f)),
    (timeReflection (V := V)).measurePreserving.quasiMeasurePreserving.ae
      (heatHessFreq_ae v w (timeReflectionLp 2 f)),
    (timeReflection (V := V)).measurePreserving.quasiMeasurePreserving.ae
      (timeReflectionLp_ae 2 f)]
    with z hz hm hf
  rw [hz, hm, hf, timeReflection_involutive, heatHessSym_timeReflection]

theorem heatHessFreq_adjoint_pairing (v w : V)
    (f g : Lp ℂ 2 (volume : Measure (WithLp 2 (ℝ × V)))) :
    inner ℂ (heatHessFreq v w f) g =
      inner ℂ f (timeReflectionLp 2 (heatHessFreq v w (timeReflectionLp 2 g))) := by
  rw [L2.inner_def, L2.inner_def]
  apply integral_congr_ae
  filter_upwards [heatHessFreq_ae v w f, heatHessFreq_reflected_ae v w g] with z hf hg
  rw [hf, hg]
  change g z * star (heatHessSym v w z * f z) =
    (star (heatHessSym v w z) * g z) * star (f z)
  rw [star_mul]
  ring

theorem heatHessianL2_adjoint_pairing (v w : V)
    (f g : Lp ℂ 2 (volume : Measure (WithLp 2 (ℝ × V)))) :
    inner ℂ (heatHessL2 v w f) g =
      inner ℂ f (timeReflectionLp 2 (heatHessL2 v w (timeReflectionLp 2 g))) := by
  have hT (h : Lp ℂ 2 (volume : Measure (WithLp 2 (ℝ × V)))) :
      𝓕 (heatHessL2 v w h) = heatHessFreq v w (𝓕 h) := heatHessL2_fourier v w h
  rw [← Lp.inner_fourier_eq (heatHessL2 v w f) g, hT,
    heatHessFreq_adjoint_pairing]
  rw [← Lp.inner_fourier_eq f, timeReflectionLp_fourier, hT, timeReflectionLp_fourier]

/-- The adjoint of the actual heat Hessian operator is time reflection,
the original operator, and time reflection again. -/
theorem heatHessianL2Operator_adjoint (v w : V) :
    (heatHessianL2Operator v w).adjoint =
      (timeReflectionLp 2).toContinuousLinearMap ∘L heatHessianL2Operator v w ∘L
        (timeReflectionLp 2).toContinuousLinearMap := by
  apply ContinuousLinearMap.ext
  intro g
  apply ext_inner_left ℂ
  intro f
  rw [ContinuousLinearMap.adjoint_inner_right]
  exact heatHessianL2_adjoint_pairing v w f g

end BryantVerification.ParabolicLp
