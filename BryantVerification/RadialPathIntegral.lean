import BryantVerification.RadialPathComposition
import Mathlib.Topology.Order.ProjIcc
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus

/-! # A bounded integration operator on continuous paths -/

namespace BryantVerification

open Set Filter Metric MeasureTheory
open scoped Topology ContDiff

set_option backward.isDefEq.respectTransparency false

abbrev FlowPathDomain := Icc (-1 : ℝ) 1

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [CompleteSpace E]

noncomputable def flowPathExtend (f : C(FlowPathDomain, E)) : ℝ → E :=
  fun t => f (projIcc (-1) 1 (by norm_num) t)

omit [NormedSpace ℝ E] [CompleteSpace E] in
theorem flowPathExtend_continuous (f : C(FlowPathDomain, E)) : Continuous (flowPathExtend f) :=
  f.continuous.comp continuous_projIcc

noncomputable def flowPathIntegralMap (f : C(FlowPathDomain, E)) : C(FlowPathDomain, E) :=
  ⟨fun s => ∫ t in (0 : ℝ)..(s : ℝ), flowPathExtend f t,
    (intervalIntegral.differentiable_integral_of_continuous
      (flowPathExtend_continuous f)).continuous.comp continuous_subtype_val⟩

theorem flowPathIntegralMap_norm_le (f : C(FlowPathDomain, E)) :
    ‖flowPathIntegralMap f‖ ≤ ‖f‖ := by
  apply (ContinuousMap.norm_le _ (norm_nonneg f)).mpr
  intro s
  have hbound : ‖flowPathIntegralMap f s‖ ≤ ‖f‖ * |(s : ℝ) - 0| :=
    intervalIntegral.norm_integral_le_of_norm_le_const (fun t _ => f.norm_coe_le_norm _)
  have hs : |(s : ℝ) - 0| ≤ 1 := by
    rw [sub_zero, abs_le]
    exact s.property
  exact hbound.trans (by simpa only [mul_one] using
    mul_le_mul_of_nonneg_left hs (norm_nonneg f))

noncomputable def flowPathIntegralLinear : C(FlowPathDomain, E) →ₗ[ℝ] C(FlowPathDomain, E) where
  toFun := flowPathIntegralMap
  map_add' := by
    intro f g
    apply ContinuousMap.ext
    intro s
    change (∫ t in (0 : ℝ)..(s : ℝ), flowPathExtend f t + flowPathExtend g t) = _
    exact intervalIntegral.integral_add
      ((flowPathExtend_continuous f).intervalIntegrable _ _)
      ((flowPathExtend_continuous g).intervalIntegrable _ _)
  map_smul' := by
    intro a f
    apply ContinuousMap.ext
    intro s
    change (∫ t in (0 : ℝ)..(s : ℝ), a • flowPathExtend f t) = _
    exact intervalIntegral.integral_smul a _

noncomputable def flowPathIntegral : C(FlowPathDomain, E) →L[ℝ] C(FlowPathDomain, E) := by
  refine LinearMap.mkContinuous (𝕜 := ℝ) (𝕜₂ := ℝ)
    (E := C(FlowPathDomain, E)) (F := C(FlowPathDomain, E)) flowPathIntegralLinear 1 ?_
  intro f
  change ‖flowPathIntegralMap f‖ ≤ 1 * ‖f‖
  simpa only [one_mul] using flowPathIntegralMap_norm_le f

theorem flowPathIntegral_apply (f : C(FlowPathDomain, E)) (s : FlowPathDomain) :
    flowPathIntegral f s = ∫ t in (0 : ℝ)..(s : ℝ), flowPathExtend f t := rfl

theorem flowPathIntegral_zero (f : C(FlowPathDomain, E)) :
    flowPathIntegral f ⟨0, by norm_num⟩ = 0 := by
  rw [flowPathIntegral_apply, intervalIntegral.integral_same]

theorem flowPathIntegral_hasDerivAt (f : C(FlowPathDomain, E)) (s : ℝ) :
    HasDerivAt (fun r => ∫ t in (0 : ℝ)..r, flowPathExtend f t) (flowPathExtend f s) s :=
  intervalIntegral.integral_hasDerivAt_right
    ((flowPathExtend_continuous f).intervalIntegrable _ _)
    (flowPathExtend_continuous f).aestronglyMeasurable.stronglyMeasurableAtFilter
    (flowPathExtend_continuous f).continuousAt

end BryantVerification
