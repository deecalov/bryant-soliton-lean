import BryantSymmetry.OrthogonalFourierLp

noncomputable section
open MeasureTheory FourierTransform
open scoped ENNReal
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 400000

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]

/-- Reflection of time alone, leaving every spatial coordinate fixed. -/
def timeReflection : WithLp 2 (ℝ × V) ≃ₗᵢ[ℝ] WithLp 2 (ℝ × V) :=
  (LinearIsometryEquiv.neg ℝ).withLpProdCongr 2 (LinearIsometryEquiv.refl ℝ V)

@[simp] theorem timeReflection_time (z : WithLp 2 (ℝ × V)) :
    (timeReflection z).fst = -z.fst := rfl

@[simp] theorem timeReflection_space (z : WithLp 2 (ℝ × V)) :
    (timeReflection z).snd = z.snd := rfl

@[simp] theorem timeReflection_involutive (z : WithLp 2 (ℝ × V)) :
    timeReflection (timeReflection z) = z := by
  apply WithLp.ofLp_injective
  change (- -z.fst, z.snd) = (z.fst, z.snd)
  simp

variable [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V]

def timeReflectionLp (p : ℝ≥0∞) [Fact (1 ≤ p)] :
    Lp ℂ p (volume : Measure (WithLp 2 (ℝ × V))) →ₗᵢ[ℂ]
      Lp ℂ p (volume : Measure (WithLp 2 (ℝ × V))) :=
  orthogonalPullback p timeReflection

theorem timeReflectionLp_ae (p : ℝ≥0∞) [Fact (1 ≤ p)]
    (f : Lp ℂ p (volume : Measure (WithLp 2 (ℝ × V)))) :
    timeReflectionLp p f =ᵐ[volume] fun z => f (timeReflection z) := by
  change orthogonalPullback p (timeReflection (V := V)) f =ᵐ[volume] _
  exact orthogonalPullback_ae p (timeReflection (V := V)) f

@[simp] theorem timeReflectionLp_involutive (p : ℝ≥0∞) [Fact (1 ≤ p)]
    (f : Lp ℂ p (volume : Measure (WithLp 2 (ℝ × V)))) :
    timeReflectionLp p (timeReflectionLp p f) = f := by
  apply Lp.ext
  filter_upwards [timeReflectionLp_ae p (timeReflectionLp p f),
    (timeReflection (V := V)).measurePreserving.quasiMeasurePreserving.ae
      (timeReflectionLp_ae p f)]
    with z hz hf
  exact hz.trans (hf.trans (by simp))

theorem timeReflectionLp_inner (f g : Lp ℂ 2 (volume : Measure (WithLp 2 (ℝ × V)))) :
    inner ℂ (timeReflectionLp 2 f) g = inner ℂ f (timeReflectionLp 2 g) := by
  have h := (timeReflectionLp 2).inner_map_map f (timeReflectionLp 2 g)
  simpa using h

theorem timeReflectionLp_fourier (f : Lp ℂ 2 (volume : Measure (WithLp 2 (ℝ × V)))) :
    𝓕 (timeReflectionLp 2 f) = timeReflectionLp 2 (𝓕 f) := by
  change 𝓕 (orthogonalPullback 2 (timeReflection (V := V)) f) =
    orthogonalPullback 2 (timeReflection (V := V)) (𝓕 f)
  exact orthogonalPullback_fourier (timeReflection (V := V)) f

end BryantVerification.ParabolicLp
