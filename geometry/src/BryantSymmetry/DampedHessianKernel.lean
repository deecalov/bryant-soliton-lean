import BryantSymmetry.HeatSourceSchwartz
import DifferentialGeometry.Analysis.Parabolic.Euclidean.HeatKernel.Duhamel.SpatialIntegrationByParts

noncomputable section
open Complex MeasureTheory Real Filter Set
open scoped ContDiff Convolution FourierTransform
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean

set_option maxHeartbeats 2000000
variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
  [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V] [Nontrivial V]

/-- An iterated causal integral of the genuine Gaussian Hessian. -/
def dampedHessianPast (delta : ℝ) (v w : V) (f : ℝ × V → ℝ)
    (z : WithLp 2 (ℝ × V)) : ℂ :=
  ∫ s : ℝ, if s<z.fst then
    Complex.exp (((-delta*(z.fst-s) : ℝ) : ℂ))*
      ∫ y : V, ((heatD2 (z.fst-s) v w (z.snd-y)*f (s,y) : ℝ) : ℂ)
  else 0

/-- Spatial integration by parts identifies the actual causal Hessian
integral with the actual L2 damped convolution. -/
theorem dampedHessianPast_eq_convolution {delta : ℝ} (hd : 0<delta) (v w : V)
    (f : ℝ × V → ℝ) (hf : ContDiff ℝ ∞ f) (hc : HasCompactSupport f) :
    dampedHessianPast delta v w f=ᵐ[volume]
      dampedHeatHessian delta v w (compactHeatSource f hf hc) := by
  let source := spaceSecondSchwartz v w (compactHeatSource f hf hc)
  have hsrc : Integrable source := source.integrable
  have hker : Integrable (dampHeat (V := V) delta) := dampHeat_int hd
  have hflip : dampedHeatHessian delta v w (compactHeatSource f hf hc)=
      source ⋆[ContinuousLinearMap.mul ℂ ℂ] dampHeat (V := V) delta := by
    simpa only [dampedHeatHessian,ContinuousLinearMap.flip_mul] using
      (MeasureTheory.convolution_flip (L := ContinuousLinearMap.mul ℂ ℂ)
        (f := source) (g := dampHeat (V := V) delta))
  rw [hflip]
  have hprod := hsrc.convolution_integrand (ContinuousLinearMap.mul ℂ ℂ) hker
  have hslices : ∀ᵐ z : WithLp 2 (ℝ × V) ∂volume,
      Integrable (fun u => ContinuousLinearMap.mul ℂ ℂ (source u)
        (dampHeat (V := V) delta (z-u))) :=
    ((integrable_prod_iff hprod.aestronglyMeasurable).mp hprod).1
  filter_upwards [hslices] with z hz
  have hraw := hz
  rw [← (WithLp.volume_preserving_toLp (U := ℝ) (V := V)).integrable_comp_emb
    (MeasurableEquiv.toLp 2 (ℝ × V)).measurableEmbedding,Measure.volume_eq_prod] at hraw
  change dampedHessianPast delta v w f z=
    ∫ u : WithLp 2 (ℝ × V), ContinuousLinearMap.mul ℂ ℂ (source u)
      (dampHeat (V := V) delta (z-u))
  rw [← (WithLp.volume_preserving_toLp (U := ℝ) (V := V)).integral_comp
    (MeasurableEquiv.toLp 2 (ℝ × V)).measurableEmbedding,Measure.volume_eq_prod]
  change dampedHessianPast delta v w f z=
    ∫ p : ℝ × V, ((fun u : WithLp 2 (ℝ × V) =>
      ContinuousLinearMap.mul ℂ ℂ (source u) (dampHeat (V := V) delta (z-u))) ∘
        WithLp.toLp 2) p ∂((volume : Measure ℝ).prod (volume : Measure V))
  rw [integral_prod _ hraw]
  unfold dampedHessianPast
  apply integral_congr_ae
  exact Eventually.of_forall fun s => by
    by_cases hs : s<z.fst
    · have ht : 0<z.fst-s := sub_pos.mpr hs
      simp only [hs,↓reduceIte,Function.comp_apply,ContinuousLinearMap.mul_apply',
        source,compactHeatSource_second_apply,dampHeat,WithLp.sub_fst,WithLp.sub_snd,
        WithLp.toLp_fst,WithLp.toLp_snd,ht]
      calc
        Complex.exp (((-delta*(z.fst-s) : ℝ) : ℂ))*
            ∫ y : V, ((heatD2 (z.fst-s) v w (z.snd-y)*f (s,y) : ℝ) : ℂ)=
          Complex.exp (((-delta*(z.fst-s) : ℝ) : ℂ))*
            ((∫ y : V, heatD2 (z.fst-s) v w (z.snd-y)*f (s,y) : ℝ) : ℂ) := by
              rw [integral_complex_ofReal]
        _ = Complex.exp (((-delta*(z.fst-s) : ℝ) : ℂ))*
            ((∫ y : V, heatKernel (z.fst-s) (z.snd-y)*
              fderiv ℝ (fun q : V => fderiv ℝ (fun r : V => f (s,r)) q w) y v : ℝ) : ℂ) := by
              rw [heatD2_slice2 v w z.snd s f hf hc]
        _ = Complex.exp (((-delta*(z.fst-s) : ℝ) : ℂ))*
            ∫ y : V, ((heatKernel (z.fst-s) (z.snd-y)*
              fderiv ℝ (fun q : V => fderiv ℝ (fun r : V => f (s,r)) q w) y v : ℝ) : ℂ) := by
              rw [integral_complex_ofReal]
        _ = ∫ y : V, Complex.exp (((-delta*(z.fst-s) : ℝ) : ℂ))*
            ((heatKernel (z.fst-s) (z.snd-y)*
              fderiv ℝ (fun q : V => fderiv ℝ (fun r : V => f (s,r)) q w) y v : ℝ) : ℂ) :=
              (integral_const_mul _ _).symm
        _ = ∫ y : V, ((fderiv ℝ (fun q : V =>
            fderiv ℝ (fun r : V => f (s,r)) q w) y v : ℝ) : ℂ)*
              (Complex.exp (((-delta*(z.fst-s) : ℝ) : ℂ))*
                (heatKernel (z.fst-s) (z.snd-y) : ℂ)) := by
          apply integral_congr_ae
          exact Eventually.of_forall fun y => by push_cast; ring
    · have ht : ¬0<z.fst-s := by linarith
      simp only [hs,↓reduceIte,Function.comp_apply,ContinuousLinearMap.mul_apply',
        source,compactHeatSource_second_apply,dampHeat,WithLp.sub_fst,WithLp.sub_snd,
        WithLp.toLp_fst,ht,mul_zero,integral_zero]

end BryantVerification.ParabolicLp
