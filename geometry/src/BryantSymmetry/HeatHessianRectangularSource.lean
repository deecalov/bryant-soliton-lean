import BryantSymmetry.RectangularHessianIntegral

noncomputable section
open MeasureTheory Set Filter Real
open scoped Topology ContDiff
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean

set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
variable {V ι : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
  [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V] [Nontrivial V] [Fintype ι]

theorem rectangularSource_kernel_integrable (v w : V)
    (c : WithLp 2 (ℝ × V) ≃L[ℝ] (ι → ℝ)) (a b : ι → ℝ)
    (f : WithLp 2 (ℝ × V) → ℝ) (hf : Continuous f)
    {B : ℝ} (hB : 0≤B) (hb : ∀ p, ‖f p‖≤B)
    (z : WithLp 2 (ℝ × V)) (hz : z ∉ rectangularClosure c a b) :
    Integrable (fun p => (spaceTimeHessian v w (z-p) : ℂ)*rectangularSource c a b f p) volume := by
  let h : WithLp 2 (ℝ × V) → ℝ := (rectangularRegion c a b).indicator f
  have hm : AEStronglyMeasurable h volume :=
    hf.aestronglyMeasurable.indicator (rectangularRegion_isOpen c a b).measurableSet
  have hh (p : WithLp 2 (ℝ × V)) : ‖h p‖≤B := by
    by_cases hp : p ∈ rectangularRegion c a b
    · simpa only [h,indicator_of_mem hp] using hb p
    · simpa only [h,indicator_of_notMem hp,norm_zero] using hB
  have hs (p : WithLp 2 (ℝ × V)) (hp : p ∉ rectangularRegion c a b) : h p=0 :=
    indicator_of_notMem hp _
  have hi : Integrable (fun p => ((spaceTimeHessian v w (z-p)*h p : ℝ) : ℂ)) volume :=
    (rectangular_hessian_integrable v w c a b h hm hB hh hs z hz).ofReal
  convert hi using 1
  funext p
  by_cases hp : p ∈ rectangularRegion c a b <;>
    simp [rectangularSource,h,hp]

/-- The same bounded Fourier operator has the actual Gaussian-Hessian
kernel representation on rectangular restrictions of bounded smooth real
sources. These discontinuous restrictions include the bad pieces of CZ. -/
theorem heatHessianL2_rectangular_source (v w : V)
    (c : WithLp 2 (ℝ × V) ≃L[ℝ] (ι → ℝ)) (a b : ι → ℝ)
    (f : WithLp 2 (ℝ × V) → ℝ) (hf : ContDiff ℝ ∞ f)
    {B : ℝ} (hB : 0≤B) (hb : ∀ p, ‖f p‖≤B) :
    ∀ᵐ z : WithLp 2 (ℝ × V) ∂volume, z ∉ rectangularClosure c a b →
      Integrable (fun p => (spaceTimeHessian v w (z-p) : ℂ)*rectangularSource c a b f p) volume ∧
      heatHessL2 v w ((rectangularSource_memLp c a b f hf.continuous hB hb).toLp
        (rectangularSource c a b f)) z=
        ∫ p : WithLp 2 (ℝ × V), (spaceTimeHessian v w (z-p) : ℂ)*rectangularSource c a b f p := by
  let gn : ℕ → WithLp 2 (ℝ × V) → ℝ := fun n p => f p*rectangularCutoff c a b n p
  have hgn (n : ℕ) : ContDiff ℝ ∞ (gn n) := hf.mul (rectangularCutoff_contDiff c a b n)
  have hgc (n : ℕ) : HasCompactSupport (gn n) := (rectangularCutoff_hasCompactSupport c a b n).mul_left
  have hsup (n : ℕ) : tsupport (gn n) ⊆ rectangularClosure c a b :=
    (tsupport_mul_subset_right (f := f) (g := rectangularCutoff c a b n)).trans
      (rectangularCutoff_tsupport c a b n)
  have hin (n : ℕ) :
      (smoothRectangularSource_memLp c a b f hf.continuous n).toLp (smoothRectangularSource c a b f n)=
      (compactRealSource_memLp (gn n) (hgn n).continuous (hgc n)).toLp (fun p => (gn n p : ℂ)) := rfl
  have hrepr : ∀ᵐ z : WithLp 2 (ℝ × V) ∂volume, ∀ n : ℕ,
      z ∉ rectangularClosure c a b →
      heatHessL2 v w ((smoothRectangularSource_memLp c a b f hf.continuous n).toLp
        (smoothRectangularSource c a b f n)) z=
      ∫ p : WithLp 2 (ℝ × V), (spaceTimeHessian v w (z-p) : ℂ)*smoothRectangularSource c a b f n p := by
    rw [ae_all_iff]
    intro n
    filter_upwards [heatHessianL2_test_source v w (gn n) (hgn n) (hgc n)] with z hz
    intro hzk
    have hz' : z ∉ tsupport (gn n) := fun h => hzk (hsup n h)
    rw [hin n,(hz hz').2]
    simp only [gn,smoothRectangularSource,Complex.ofReal_mul]
  have hL := (heatHessianL2Operator v w).continuous.tendsto
    ((rectangularSource_memLp c a b f hf.continuous hB hb).toLp (rectangularSource c a b f))
      |>.comp (smoothRectangularSource_tendsto_L2 c a b f hf.continuous hB hb)
  change Tendsto (fun n => heatHessL2 v w
    ((smoothRectangularSource_memLp c a b f hf.continuous n).toLp (smoothRectangularSource c a b f n)))
      atTop (𝓝 (heatHessL2 v w
        ((rectangularSource_memLp c a b f hf.continuous hB hb).toLp (rectangularSource c a b f)))) at hL
  obtain ⟨ns,hns,hae⟩ := (tendstoInMeasure_of_tendsto_Lp hL).exists_seq_tendsto_ae
  filter_upwards [hae,hrepr] with z hz hreps
  intro hzk
  refine ⟨rectangularSource_kernel_integrable v w c a b f hf.continuous hB hb z hzk,?_⟩
  have hp := (rectangular_hessian_potential_tendsto v w c a b f hf.continuous hB hb z hzk).comp
    hns.tendsto_atTop
  have heq : (fun n => heatHessL2 v w
      ((smoothRectangularSource_memLp c a b f hf.continuous (ns n)).toLp
        (smoothRectangularSource c a b f (ns n))) z)=ᶠ[atTop]
      (fun n => ∫ p : WithLp 2 (ℝ × V), (spaceTimeHessian v w (z-p) : ℂ)*
        smoothRectangularSource c a b f (ns n) p) :=
    Eventually.of_forall fun n => hreps (ns n) hzk
  have hz' := (tendsto_congr' heq).mp hz
  exact tendsto_nhds_unique hz' hp

end BryantVerification.ParabolicLp
