import DifferentialGeometry.Analysis.Fourier.LpCompatibility
import Mathlib.Analysis.Fourier.Convolution
import Mathlib.MeasureTheory.Function.L2Space

noncomputable section
open MeasureTheory Filter
open scoped Convolution FourierTransform
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Fourier

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E]

/-- L1 convolution with a bounded L1 source is genuinely in L2. This avoids
postulating that the pointwise convolution represents an L2 operator. -/
theorem bounded_integrable_convolution_memLp_two (k f : E → ℂ)
    (hk : Integrable k) (hf : Integrable f) {B : ℝ} (hb : ∀ x, ‖f x‖≤B) :
    MemLp (k ⋆[ContinuousLinearMap.mul ℂ ℂ] f) 2 volume := by
  let h := k ⋆[ContinuousLinearMap.mul ℂ ℂ] f
  let C := (∫ y : E, ‖k y‖)*B
  have hi : Integrable h := hk.integrable_convolution (ContinuousLinearMap.mul ℂ ℂ) hf
  have hbound (x : E) : ‖h x‖≤C := by
    change ‖∫ y : E, k y*f (x-y)‖≤_
    calc
      ‖∫ y : E, k y*f (x-y)‖≤∫ y : E, ‖k y‖*B :=
        norm_integral_le_of_norm_le (hk.norm.mul_const B) (Eventually.of_forall fun y => by
          rw [norm_mul]
          exact mul_le_mul_of_nonneg_left (hb (x-y)) (norm_nonneg _))
      _ = C := by rw [integral_mul_const]
  apply (memLp_two_iff_integrable_sq_norm hi.aestronglyMeasurable).mpr
  have hm := hi.aestronglyMeasurable.norm
  have hs : Integrable (fun x : E => ‖h x‖*‖h x‖) := by
    apply (hi.norm.const_mul C).mono' (hm.mul hm)
    filter_upwards with x
    rw [Real.norm_eq_abs,abs_of_nonneg (mul_self_nonneg _)]
    exact mul_le_mul_of_nonneg_right (hbound x) (norm_nonneg _)
  simpa only [pow_two] using hs

theorem schwartz_convolution_memLp_two (k : E → ℂ) (hk : Integrable k)
    (f : SchwartzMap E ℂ) :
    MemLp (k ⋆[ContinuousLinearMap.mul ℂ ℂ] f) 2 volume :=
  bounded_integrable_convolution_memLp_two k f hk f.integrable
    (SchwartzMap.norm_le_seminorm ℝ f)

/-- The actual convolution has the expected Fourier transform in L2.
The Fourier-product integrability is discharged by the concrete symbol bound
when this lemma is applied to the damped heat Hessian. -/
theorem schwartz_convolution_fourierLp_two (k : E → ℂ) (hk : Integrable k)
    (f : SchwartzMap E ℂ)
    (hprod : MemLp (fun q : E => 𝓕 k q*𝓕 f q) 2 volume) :
    Lp.fourierTransformₗᵢ E ℂ
      ((schwartz_convolution_memLp_two k hk f).toLp
        (k ⋆[ContinuousLinearMap.mul ℂ ℂ] f))=
      hprod.toLp (fun q : E => 𝓕 k q*𝓕 f q) := by
  have hEq : 𝓕 (k ⋆[ContinuousLinearMap.mul ℂ ℂ] f)=ᵐ[volume]
      (fun q : E => 𝓕 k q*𝓕 f q) :=
    Eventually.of_forall fun q => by
      rw [Real.fourier_mul_convolution_eq hk f.integrable,SchwartzMap.fourier_coe]
  have hFc : MemLp (𝓕 (k ⋆[ContinuousLinearMap.mul ℂ ℂ] f)) 2 volume :=
    MemLp.ae_eq hEq.symm hprod
  calc
    _ = hFc.toLp (𝓕 (k ⋆[ContinuousLinearMap.mul ℂ ℂ] f)) :=
      fourier_toLp_two _ (hk.integrable_convolution (ContinuousLinearMap.mul ℂ ℂ) f.integrable)
        (schwartz_convolution_memLp_two k hk f) hFc
    _ = _ := MemLp.toLp_congr hFc hprod hEq

end BryantVerification.ParabolicLp
