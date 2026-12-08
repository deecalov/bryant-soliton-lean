import BryantSymmetry.RectangularExhaustion

noncomputable section
open MeasureTheory Set Filter Real
open scoped Topology ENNReal
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
variable {E ι : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [Fintype ι]
  [MeasurableSpace E] [BorelSpace E] {mu : Measure E}

def boxSourceTruncation (c : E ≃L[ℝ] (ι → ℝ)) (f : E → ℂ) (n : ℕ) : E → ℂ :=
  (exhaustionBox c ((n : ℝ)+1)).indicator f

omit [Fintype ι] in
theorem boxSourceTruncation_memLp (c : E ≃L[ℝ] (ι → ℝ)) (f : E → ℂ)
    {p : ℝ≥0∞} (hf : MemLp f p mu) (n : ℕ) : MemLp (boxSourceTruncation c f n) p mu :=
  hf.indicator (exhaustionBox_isClosed c _).measurableSet

omit [Fintype ι] in
theorem boxSourceTruncation_integrable (c : E ≃L[ℝ] (ι → ℝ)) (f : E → ℂ)
    (hf : Integrable f mu) (n : ℕ) : Integrable (boxSourceTruncation c f n) mu :=
  hf.indicator (exhaustionBox_isClosed c _).measurableSet

omit [MeasurableSpace E] [BorelSpace E] in
theorem boxSourceTruncation_eventually_eq (c : E ≃L[ℝ] (ι → ℝ)) (f : E → ℂ) (x : E) :
    ∀ᶠ n : ℕ in atTop, boxSourceTruncation c f n x=f x := by
  filter_upwards [exhaustionBox_eventually_mem c x] with n hn
  exact indicator_of_mem hn f

omit [Fintype ι] [MeasurableSpace E] [BorelSpace E] in
theorem boxSourceTruncation_norm_le (c : E ≃L[ℝ] (ι → ℝ)) (f : E → ℂ) (n : ℕ) (x : E) :
    ‖boxSourceTruncation c f n x‖≤‖f x‖ ∧ ‖f x-boxSourceTruncation c f n x‖≤‖f x‖ := by
  classical
  by_cases hx : x ∈ exhaustionBox c ((n : ℝ)+1)
  · simp only [boxSourceTruncation,indicator_of_mem hx,sub_self,norm_zero,le_refl,true_and]
    exact norm_nonneg _
  · simp only [boxSourceTruncation,indicator_of_notMem hx,norm_zero,sub_zero,le_refl,and_true]
    exact norm_nonneg _

theorem boxSourceTruncation_tendsto_L2 (c : E ≃L[ℝ] (ι → ℝ)) (f : E → ℂ)
    (hf : MemLp f 2 mu) :
    Tendsto (fun n => (boxSourceTruncation_memLp c f hf n).toLp (boxSourceTruncation c f n))
      atTop (𝓝 (hf.toLp f)) := by
  apply toLp_two_dominated _ f (fun n => boxSourceTruncation_memLp c f hf n) hf (fun x => ‖f x‖)
    (Eventually.of_forall fun _ => norm_nonneg _) (hf.integrable_norm_pow (by norm_num : 2≠0))
    (fun n => Eventually.of_forall fun x => (boxSourceTruncation_norm_le c f n x).1)
    (Eventually.of_forall fun _ => le_rfl)
  exact Eventually.of_forall fun x => tendsto_const_nhds.congr'
    ((boxSourceTruncation_eventually_eq c f x).mono (fun _ h => h.symm))

theorem boxSourceTruncation_L1_error_vanishes (c : E ≃L[ℝ] (ι → ℝ)) (f : E → ℂ)
    (hf : Integrable f mu) :
    Tendsto (fun n => ∫ x, ‖f x-boxSourceTruncation c f n x‖ ∂mu) atTop (𝓝 0) := by
  have hm (n : ℕ) : AEStronglyMeasurable (fun x => ‖f x-boxSourceTruncation c f n x‖) mu :=
    (hf.aestronglyMeasurable.sub (boxSourceTruncation_integrable c f hf n).aestronglyMeasurable).norm
  have hb (n : ℕ) : ∀ᵐ x ∂mu, ‖‖f x-boxSourceTruncation c f n x‖‖≤‖f x‖ := by
    filter_upwards [] with x
    simpa only [Real.norm_eq_abs,abs_norm] using (boxSourceTruncation_norm_le c f n x).2
  have ht : ∀ᵐ x ∂mu, Tendsto (fun n => ‖f x-boxSourceTruncation c f n x‖) atTop (𝓝 (0 : ℝ)) := by
    filter_upwards [] with x
    apply tendsto_const_nhds.congr'
    filter_upwards [boxSourceTruncation_eventually_eq c f x] with n hn
    simp only [hn,sub_self,norm_zero]
  simpa only [integral_zero] using
    tendsto_integral_of_dominated_convergence (fun x => ‖f x‖) hm hf.norm hb ht

end BryantVerification.ParabolicLp
