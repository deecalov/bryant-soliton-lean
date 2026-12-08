import BryantSymmetry.CompactL1L2Approximation
import BryantSymmetry.BoxSourceTruncation
import Mathlib.Analysis.SpecificLimits.Basic

noncomputable section
open MeasureTheory Set Filter Real
open scoped Topology ContDiff ENNReal
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
variable {E ι : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E] [Fintype ι]
  {mu : Measure E} [IsFiniteMeasureOnCompacts mu]

/-- One smooth compact source approximates an arbitrary L1-intersection-L2
source in both norms. There is no extra regularity assumption on the source. -/
theorem exists_joint_L1_L2_approx (c : E ≃L[ℝ] (ι → ℝ)) (f : E → ℂ)
    (h1 : Integrable f mu) (h2 : MemLp f 2 mu) {eps : ℝ} (heps : 0<eps) :
    ∃ (g : E → ℂ) (hc : HasCompactSupport g) (hg : ContDiff ℝ ∞ g),
      (∫ x, ‖f x-g x‖ ∂mu)≤eps ∧
      ‖h2.toLp f-(hg.continuous.memLp_of_hasCompactSupport hc).toLp g‖≤eps := by
  have hhalf : 0<eps/2 := by positivity
  have hL1 := boxSourceTruncation_L1_error_vanishes c f h1
  have hL2 : Tendsto (fun n => ‖h2.toLp f-
      (boxSourceTruncation_memLp c f h2 n).toLp (boxSourceTruncation c f n)‖) atTop (𝓝 0) := by
    simpa only [sub_self,norm_zero] using
      ((boxSourceTruncation_tendsto_L2 c f h2).const_sub (h2.toLp f)).norm
  obtain ⟨N,hN1,hN2⟩ := (((tendsto_order.1 hL1).2 (eps/2) hhalf).and
    ((tendsto_order.1 hL2).2 (eps/2) hhalf)).exists
  let fN := boxSourceTruncation c f N
  have hfN : MemLp fN 2 mu := boxSourceTruncation_memLp c f h2 N
  have hfNI : Integrable fN mu := boxSourceTruncation_integrable c f h1 N
  have hs (x : E) (hx : x ∉ exhaustionBox c ((N : ℝ)+1)) : fN x=0 :=
    indicator_of_notMem hx f
  obtain ⟨g,hgc,hg,hg1,hg2⟩ := exists_smooth_box_L1_L2_approx c ((N : ℝ)+1) fN hfN hs hhalf
  have hgI : Integrable g mu := hg.continuous.integrable_of_hasCompactSupport hgc
  have hgm : MemLp g 2 mu := hg.continuous.memLp_of_hasCompactSupport hgc
  have hdist : ‖hfN.toLp fN-hgm.toLp g‖≤eps/2 := by
    rw [← MemLp.toLp_sub hfN hgm,Lp.norm_toLp]
    exact (ENNReal.toReal_mono ENNReal.ofReal_ne_top hg2).trans_eq (ENNReal.toReal_ofReal hhalf.le)
  refine ⟨g,hgc,hg,?_,?_⟩
  · calc
      _ ≤ ∫ x, (‖f x-fN x‖+‖fN x-g x‖) ∂mu := by
        apply integral_mono (h1.sub hgI).norm ((h1.sub hfNI).norm.add (hfNI.sub hgI).norm)
        intro x
        change ‖f x-g x‖≤‖f x-fN x‖+‖fN x-g x‖
        have heq : f x-g x=(f x-fN x)+(fN x-g x) := by abel
        rw [heq]
        exact norm_add_le _ _
      _ = (∫ x, ‖f x-fN x‖ ∂mu)+(∫ x, ‖fN x-g x‖ ∂mu) :=
        integral_add (h1.sub hfNI).norm (hfNI.sub hgI).norm
      _ ≤ eps := by linarith
  · have ht := dist_triangle (h2.toLp f) (hfN.toLp fN) (hgm.toLp g)
    simp only [dist_eq_norm] at ht
    exact ht.trans (by linarith)

/-- Genuine simultaneous density: the SAME smooth compact sequence converges
in L1 and in the actual L2 space. -/
theorem exists_joint_L1_L2_sequence (c : E ≃L[ℝ] (ι → ℝ)) (f : E → ℂ)
    (h1 : Integrable f mu) (h2 : MemLp f 2 mu) :
    ∃ (g : ℕ → E → ℂ) (hc : ∀ n, HasCompactSupport (g n)) (hg : ∀ n, ContDiff ℝ ∞ (g n)),
      Tendsto (fun n => ∫ x, ‖f x-g n x‖ ∂mu) atTop (𝓝 0) ∧
      Tendsto (fun n => ((hg n).continuous.memLp_of_hasCompactSupport (hc n)).toLp (g n))
        atTop (𝓝 (h2.toLp f)) := by
  have hex (n : ℕ) := exists_joint_L1_L2_approx c f h1 h2
    (by positivity : 0<1/((n : ℝ)+1))
  choose g hc hg hL1 hL2 using hex
  have hsmall : Tendsto (fun n : ℕ => 1/((n : ℝ)+1)) atTop (𝓝 0) :=
    tendsto_one_div_add_atTop_nhds_zero_nat
  refine ⟨g,hc,hg,squeeze_zero (fun n => integral_nonneg (fun _ => norm_nonneg _)) hL1 hsmall,?_⟩
  rw [tendsto_iff_dist_tendsto_zero]
  have hn := squeeze_zero (fun n => norm_nonneg
    (h2.toLp f-((hg n).continuous.memLp_of_hasCompactSupport (hc n)).toLp (g n))) hL2 hsmall
  simpa only [dist_eq_norm,norm_sub_rev] using hn

end BryantVerification.ParabolicLp
