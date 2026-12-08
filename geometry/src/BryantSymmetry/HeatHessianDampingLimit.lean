import BryantSymmetry.DampedHeatHessian
import BryantSymmetry.L2Dominated

noncomputable section
open MeasureTheory Real Filter
open scoped FourierTransform Topology
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
  [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V] [Nontrivial V]

omit [Nontrivial V] in
theorem heatHessianProduct_memLp (v w : V)
    (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ) :
    MemLp (fun q => heatHessSym v w q*𝓕 f q) 2 volume := by
  exact MemLp.ae_eq (Eventually.of_forall fun _ => rfl)
    ((𝓕 f).memLp 2 |>.smul (heatHessSym_memLp v w))

omit [Nontrivial V] in
theorem heatHessianProduct_toLp (v w : V)
    (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ) :
    (heatHessianProduct_memLp v w f).toLp (fun q => heatHessSym v w q*𝓕 f q)=
      heatHessFreq v w ((𝓕 f).toLp 2) := by
  apply Lp.ext
  filter_upwards [(heatHessianProduct_memLp v w f).coeFn_toLp,
    heatHessFreq_ae v w ((𝓕 f).toLp 2),(𝓕 f).coeFn_toLp 2] with q hp hh hf
  rw [hp,hh,hf]

omit [Nontrivial V] in
theorem dampedHessianProduct_tendsto (v w : V)
    (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ) (delta : ℕ → ℝ)
    (hpos : ∀ n, 0<delta n) (hzero : Tendsto delta atTop (𝓝 0)) :
    Tendsto (fun n => (dampedHessianProduct_memLp (hpos n) v w f).toLp
      (fun q => dampedHessianSymbol (delta n) v w q*𝓕 f q)) atTop
      (𝓝 ((heatHessianProduct_memLp v w f).toLp (fun q => heatHessSym v w q*𝓕 f q))) := by
  let C := ‖v‖*‖w‖
  have hC : 0≤C := mul_nonneg (norm_nonneg _) (norm_nonneg _)
  apply toLp_two_dominated _ _ _ _ (fun q => C*‖𝓕 f q‖)
  · exact Eventually.of_forall fun _ => mul_nonneg hC (norm_nonneg _)
  · have hi : Integrable (fun q : WithLp 2 (ℝ × V) => ‖𝓕 f q‖^2) :=
      (memLp_two_iff_integrable_sq_norm ((𝓕 f).memLp 2).aestronglyMeasurable).mp
        ((𝓕 f).memLp 2)
    simpa only [mul_pow] using hi.const_mul (C^2)
  · intro n
    exact Eventually.of_forall fun q => by
      rw [norm_mul]
      exact mul_le_mul_of_nonneg_right (dampedHessianSymbol_norm (hpos n) v w q)
        (norm_nonneg _)
  · exact Eventually.of_forall fun q => by
      rw [norm_mul]
      exact mul_le_mul_of_nonneg_right (heatHessSym_norm v w q) (norm_nonneg _)
  · exact Eventually.of_forall fun q =>
      ((dampedHessianSymbol_tendsto v w q).comp hzero).mul_const (𝓕 f q)

/-- The actual damped convolutions converge strongly in L2 to the genuine
heat-Hessian Fourier operator. There is no assumed kernel/operator bridge. -/
theorem dampedHeatHessian_tendsto_L2 (v w : V)
    (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ) (delta : ℕ → ℝ)
    (hpos : ∀ n, 0<delta n) (hzero : Tendsto delta atTop (𝓝 0)) :
    Tendsto (fun n => (dampedHeatHessian_memLp (hpos n) v w f).toLp
      (dampedHeatHessian (delta n) v w f)) atTop (𝓝 (heatHessL2 v w (f.toLp 2))) := by
  let FT := Lp.fourierTransformₗᵢ (WithLp 2 (ℝ × V)) ℂ
  have hh := FT.symm.continuous.continuousAt.tendsto.comp
    (dampedHessianProduct_tendsto v w f delta hpos hzero)
  have hn (n : ℕ) : FT.symm
      ((dampedHessianProduct_memLp (hpos n) v w f).toLp
        (fun q => dampedHessianSymbol (delta n) v w q*𝓕 f q))=
      (dampedHeatHessian_memLp (hpos n) v w f).toLp
        (dampedHeatHessian (delta n) v w f) := by
    apply FT.injective
    rw [LinearIsometryEquiv.apply_symm_apply]
    exact (dampedHeatHessian_fourierLp (hpos n) v w f).symm
  have ht : FT.symm
      ((heatHessianProduct_memLp v w f).toLp (fun q => heatHessSym v w q*𝓕 f q))=
      heatHessL2 v w (f.toLp 2) := by
    rw [heatHessianProduct_toLp,heatHessL2]
    congr 1
    change heatHessFreq v w ((𝓕 f).toLp 2)=heatHessFreq v w (𝓕 (f.toLp 2))
    rw [SchwartzMap.toLp_fourier_eq]
  simpa only [Function.comp_def,hn,ht] using hh

end BryantVerification.ParabolicLp
