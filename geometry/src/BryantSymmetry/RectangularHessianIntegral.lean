import BryantSymmetry.HeatHessianTestSource
import BryantSymmetry.RectangularSmoothCover

noncomputable section
open MeasureTheory Set Filter Real
open scoped Topology ContDiff
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
variable {V ι : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
  [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V] [Nontrivial V] [Fintype ι]

omit [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V] [Nontrivial V] [Fintype ι] in
theorem rectangular_kernel_majorant (v w : V)
    (c : WithLp 2 (ℝ × V) ≃L[ℝ] (ι → ℝ)) (a b : ι → ℝ)
    (psi h : WithLp 2 (ℝ × V) → ℝ)
    (hone : ∀ p ∈ rectangularClosure c a b, psi p=1)
    {B : ℝ} (hB : 0≤B) (hb : ∀ p, ‖h p‖≤B)
    (hs : ∀ p, p ∉ rectangularRegion c a b → h p=0)
    (z p : WithLp 2 (ℝ × V)) :
    ‖spaceTimeHessian v w (z-p)*h p‖≤B*‖spaceTimeHessian v w (z-p)*psi p‖ := by
  by_cases hp : p ∈ rectangularClosure c a b
  · rw [hone p hp,mul_one,norm_mul]
    exact (mul_le_mul_of_nonneg_left (hb p) (norm_nonneg _)).trans_eq (mul_comm _ _)
  · have hout : p ∉ rectangularRegion c a b := fun h => hp (rectangularRegion_subset_closure c a b h)
    rw [hs p hout,mul_zero,norm_zero]
    exact mul_nonneg hB (norm_nonneg _)

/-- Every bounded measurable source supported in the actual rectangle has
an absolutely integrable Hessian kernel at every exterior point. -/
theorem rectangular_hessian_integrable (v w : V)
    (c : WithLp 2 (ℝ × V) ≃L[ℝ] (ι → ℝ)) (a b : ι → ℝ)
    (h : WithLp 2 (ℝ × V) → ℝ) (hm : AEStronglyMeasurable h volume)
    {B : ℝ} (hB : 0≤B) (hb : ∀ p, ‖h p‖≤B)
    (hs : ∀ p, p ∉ rectangularRegion c a b → h p=0)
    (z : WithLp 2 (ℝ × V)) (hz : z ∉ rectangularClosure c a b) :
    Integrable (fun p => spaceTimeHessian v w (z-p)*h p) volume := by
  obtain ⟨psi,hpsi,hpc,_,hone,hpz⟩ := exists_smooth_rectangular_cover c a b hz
  have hi := heatHessian_test_integrable v w psi hpsi hpc z hpz
  apply (hi.norm.const_mul B).mono'
    (((spaceTimeHessian_measurable v w).comp (by fun_prop)).aestronglyMeasurable.mul hm)
  exact Eventually.of_forall (rectangular_kernel_majorant v w c a b psi h hone hB hb hs z)

theorem rectangular_hessian_potential_tendsto (v w : V)
    (c : WithLp 2 (ℝ × V) ≃L[ℝ] (ι → ℝ)) (a b : ι → ℝ)
    (f : WithLp 2 (ℝ × V) → ℝ) (hf : Continuous f)
    {B : ℝ} (hB : 0≤B) (hb : ∀ p, ‖f p‖≤B)
    (z : WithLp 2 (ℝ × V)) (hz : z ∉ rectangularClosure c a b) :
    Tendsto (fun n => ∫ p : WithLp 2 (ℝ × V),
      (spaceTimeHessian v w (z-p) : ℂ)*smoothRectangularSource c a b f n p) atTop
      (𝓝 (∫ p : WithLp 2 (ℝ × V),
        (spaceTimeHessian v w (z-p) : ℂ)*rectangularSource c a b f p)) := by
  obtain ⟨psi,hpsi,hpc,_,hone,hpz⟩ := exists_smooth_rectangular_cover c a b hz
  have hi := heatHessian_test_integrable v w psi hpsi hpc z hpz
  let majorant := fun p => B*‖spaceTimeHessian v w (z-p)*psi p‖
  have hfn (n : ℕ) : Continuous (smoothRectangularSource c a b f n) :=
    Complex.continuous_ofReal.comp (hf.mul (rectangularCutoff_contDiff c a b n).continuous)
  have hk : Measurable (fun p : WithLp 2 (ℝ × V) => (spaceTimeHessian v w (z-p) : ℂ)) :=
    Complex.measurable_ofReal.comp ((spaceTimeHessian_measurable v w).comp (by fun_prop))
  apply tendsto_integral_of_dominated_convergence majorant
    (fun n => hk.aestronglyMeasurable.mul (hfn n).aestronglyMeasurable) (hi.norm.const_mul B)
  · intro n
    apply Eventually.of_forall
    intro p
    have hb' (q : WithLp 2 (ℝ × V)) : ‖f q*rectangularCutoff c a b n q‖≤B := by
      simp only [norm_mul,Real.norm_eq_abs,abs_of_nonneg (rectangularCutoff_bounds c a b n q).1]
      exact (mul_le_mul_of_nonneg_left (rectangularCutoff_bounds c a b n q).2 (norm_nonneg _)).trans
        (by simpa only [mul_one] using hb q)
    have hs' (q : WithLp 2 (ℝ × V)) (hq : q ∉ rectangularRegion c a b) :
        f q*rectangularCutoff c a b n q=0 := by rw [rectangularCutoff_zero c a b n hq,mul_zero]
    have hh := rectangular_kernel_majorant v w c a b psi _ hone hB hb' hs' z p
    simpa only [Pi.mul_apply,majorant,smoothRectangularSource,← Complex.ofReal_mul,Complex.norm_real] using hh
  · exact Eventually.of_forall fun p =>
      (smoothRectangularSource_tendsto c a b f p).const_mul (spaceTimeHessian v w (z-p) : ℂ)

end BryantVerification.ParabolicLp
