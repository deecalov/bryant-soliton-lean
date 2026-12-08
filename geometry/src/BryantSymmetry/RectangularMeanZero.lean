import BryantSymmetry.RectangularSourceL2
import Mathlib.MeasureTheory.Function.LocallyIntegrable
import Mathlib.MeasureTheory.Integral.Average

noncomputable section
open MeasureTheory Set Filter Real
open scoped Topology ENNReal
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
variable {E ι : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [Fintype ι]
  [MeasurableSpace E] [BorelSpace E] {mu : Measure E} [IsFiniteMeasureOnCompacts mu]

def rectangularMean (mu : Measure E) (c : E ≃L[ℝ] (ι → ℝ)) (a b : ι → ℝ) (f : E → ℝ) : ℝ :=
  ⨍ p in rectangularRegion c a b, f p ∂mu

def rectangularBadSource (mu : Measure E) (c : E ≃L[ℝ] (ι → ℝ)) (a b : ι → ℝ) (f : E → ℝ) : E → ℂ :=
  rectangularSource c a b (fun p => f p-rectangularMean mu c a b f)

theorem rectangularSource_integrable (c : E ≃L[ℝ] (ι → ℝ)) (a b : ι → ℝ)
    (f : E → ℝ) (hf : Continuous f) : Integrable (rectangularSource c a b f) mu := by
  have hr : IntegrableOn f (rectangularRegion c a b) mu :=
    (hf.continuousOn.integrableOn_compact (rectangularClosure_isCompact c a b)).mono_set
      (rectangularRegion_subset_closure c a b)
  exact (integrable_indicator_iff (rectangularRegion_isOpen c a b).measurableSet).mpr hr.ofReal

theorem rectangularBadSource_integrable (c : E ≃L[ℝ] (ι → ℝ)) (a b : ι → ℝ)
    (f : E → ℝ) (hf : Continuous f) : Integrable (rectangularBadSource mu c a b f) mu :=
  rectangularSource_integrable c a b _ (hf.sub continuous_const)

theorem rectangularBadSource_mean_zero (c : E ≃L[ℝ] (ι → ℝ)) (a b : ι → ℝ) (f : E → ℝ) :
    (∫ p, rectangularBadSource mu c a b f p ∂mu)=0 := by
  have hQ := (rectangularRegion_isOpen c a b).measurableSet
  have hfin : mu (rectangularRegion c a b)<⊤ :=
    lt_of_le_of_lt (measure_mono (rectangularRegion_subset_closure c a b))
      (rectangularClosure_isCompact c a b).measure_lt_top
  have he : rectangularBadSource mu c a b f=
      (fun p => Complex.ofReal ((rectangularRegion c a b).indicator
        (fun x => f x-rectangularMean mu c a b f) p)) := by
    funext p
    by_cases hp : p ∈ rectangularRegion c a b <;>
      simp [rectangularBadSource,rectangularSource,hp]
  rw [he,integral_complex_ofReal,integral_indicator hQ]
  exact congrArg Complex.ofReal (setAverage_sub_setAverage hfin.ne f)

private theorem integral_norm_average_le {X : Type*} [MeasurableSpace X] (nu : Measure X)
    [IsFiniteMeasure nu] (f : X → ℝ) :
    (∫ _ : X, ‖⨍ x, f x ∂nu‖ ∂nu)≤∫ x, ‖f x‖ ∂nu := by
  have he : (∫ _ : X, ‖⨍ x, f x ∂nu‖ ∂nu)=‖∫ _ : X, (⨍ x, f x ∂nu) ∂nu‖ := by
    simp only [integral_const,smul_eq_mul,Real.norm_eq_abs,abs_mul,abs_of_nonneg measureReal_nonneg]
  rw [he,integral_average]
  exact norm_integral_le_integral_norm _

theorem finiteMeasure_norm_average_integral_le {X : Type*} [MeasurableSpace X] (nu : Measure X)
    [IsFiniteMeasure nu] (f : X → ℝ) :
    (∫ _ : X, ‖⨍ x, f x ∂nu‖ ∂nu)≤∫ x, ‖f x‖ ∂nu :=
  integral_norm_average_le nu f

/-- The genuine mean-zero bad piece has at most twice the original
source's L1 mass in its rectangle, including null rectangles. -/
theorem rectangularBadSource_L1_bound (c : E ≃L[ℝ] (ι → ℝ)) (a b : ι → ℝ)
    (f : E → ℝ) (hf : Continuous f) :
    (∫ p, ‖rectangularBadSource mu c a b f p‖ ∂mu)≤
      2*(∫ p in rectangularRegion c a b, ‖f p‖ ∂mu) := by
  let Q := rectangularRegion c a b
  let A := rectangularMean mu c a b f
  have hQ : MeasurableSet Q := (rectangularRegion_isOpen c a b).measurableSet
  have hfin : mu Q<⊤ :=
    lt_of_le_of_lt (measure_mono (rectangularRegion_subset_closure c a b))
      (rectangularClosure_isCompact c a b).measure_lt_top
  have : Fact (mu Q<⊤) := ⟨hfin⟩
  have hfI : IntegrableOn f Q mu :=
    (hf.continuousOn.integrableOn_compact (rectangularClosure_isCompact c a b)).mono_set
      (rectangularRegion_subset_closure c a b)
  have hAI : IntegrableOn (fun _ : E => A) Q mu := integrable_const A
  have hnorm : (fun p => ‖rectangularBadSource mu c a b f p‖)=
      Q.indicator (fun p => ‖f p-A‖) := by
    funext p
    by_cases hp : p ∈ Q
    · have hp' : p ∈ rectangularRegion c a b := hp
      simp only [rectangularBadSource,rectangularSource,indicator_of_mem hp',
        indicator_of_mem hp,Complex.norm_real,A]
    · have hp' : p ∉ rectangularRegion c a b := hp
      simp only [rectangularBadSource,rectangularSource,indicator_of_notMem hp',
        indicator_of_notMem hp,norm_zero]
  rw [hnorm,integral_indicator hQ]
  calc
    _ ≤ ∫ p in Q, (‖f p‖+‖A‖) ∂mu :=
      integral_mono (hfI.sub hAI).norm (hfI.norm.add hAI.norm) (fun p => norm_sub_le _ _)
    _ = (∫ p in Q, ‖f p‖ ∂mu)+(∫ _ : E in Q, ‖A‖ ∂mu) :=
      integral_add hfI.norm hAI.norm
    _ ≤ 2*(∫ p in Q, ‖f p‖ ∂mu) := by
      have hh := integral_norm_average_le (mu.restrict Q) f
      change (∫ _ : E in Q, ‖A‖ ∂mu)≤∫ p in Q, ‖f p‖ ∂mu at hh
      linarith

end BryantVerification.ParabolicLp
