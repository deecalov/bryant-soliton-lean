import BryantSymmetry.HeatHessianL2Operator

noncomputable section
open MeasureTheory FourierTransform
open scoped SchwartzMap ENNReal
namespace BryantVerification.ParabolicLp

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E]

/-- Pullback by a real orthogonal map on complex Lp classes. -/
def orthogonalPullback (p : ℝ≥0∞) [Fact (1 ≤ p)] (A : E ≃ₗᵢ[ℝ] E) :
    Lp ℂ p (volume : Measure E) →ₗᵢ[ℂ] Lp ℂ p (volume : Measure E) :=
  Lp.compMeasurePreservingₗᵢ ℂ A A.measurePreserving

theorem orthogonalPullback_ae (p : ℝ≥0∞) [Fact (1 ≤ p)] (A : E ≃ₗᵢ[ℝ] E)
    (f : Lp ℂ p (volume : Measure E)) :
    orthogonalPullback p A f =ᵐ[volume] fun x => f (A x) :=
  Lp.coeFn_compMeasurePreserving f A.measurePreserving

theorem orthogonalPullback_toLp (p : ℝ≥0∞) [Fact (1 ≤ p)] (A : E ≃ₗᵢ[ℝ] E)
    (f : E → ℂ) (hf : MemLp f p volume) :
    orthogonalPullback p A (hf.toLp f) =
      (hf.comp_measurePreserving A.measurePreserving).toLp (fun x => f (A x)) := rfl

theorem orthogonalPullback_fourier (A : E ≃ₗᵢ[ℝ] E)
    (f : Lp ℂ 2 (volume : Measure E)) :
    𝓕 (orthogonalPullback 2 A f) = orthogonalPullback 2 A (𝓕 f) := by
  apply DenseRange.induction_on
    (p := fun f : Lp ℂ 2 (volume : Measure E) =>
      𝓕 (orthogonalPullback 2 A f) = orthogonalPullback 2 A (𝓕 f))
    (SchwartzMap.denseRange_toLpCLM (p := 2) ENNReal.ofNat_ne_top) f
  · exact isClosed_eq
      ((Lp.fourierTransformₗᵢ E ℂ).continuous.comp (orthogonalPullback 2 A).continuous)
      ((orthogonalPullback 2 A).continuous.comp (Lp.fourierTransformₗᵢ E ℂ).continuous)
  intro g
  change 𝓕 (orthogonalPullback 2 A (g.toLp 2 volume)) =
    orthogonalPullback 2 A (𝓕 (g.toLp 2 volume))
  let h := SchwartzMap.compCLMOfContinuousLinearEquiv ℂ A.toContinuousLinearEquiv g
  have hh : orthogonalPullback 2 A (g.toLp 2) = h.toLp 2 := by
    apply Lp.ext
    filter_upwards [orthogonalPullback_ae 2 A (g.toLp 2),
      A.measurePreserving.quasiMeasurePreserving.ae (g.coeFn_toLp 2 volume), h.coeFn_toLp 2 volume]
      with x hx hg hhx
    exact hx.trans (hg.trans hhx.symm)
  rw [hh, SchwartzMap.toLp_fourier_eq, SchwartzMap.toLp_fourier_eq]
  apply Lp.ext
  filter_upwards [(𝓕 h).coeFn_toLp 2 volume,
    orthogonalPullback_ae 2 A ((𝓕 g).toLp 2),
    A.measurePreserving.quasiMeasurePreserving.ae ((𝓕 g).coeFn_toLp 2 volume)]
    with x hx hy hz
  rw [hx, hy, hz]
  exact Real.fourier_comp_linearIsometry A g x

end BryantVerification.ParabolicLp
