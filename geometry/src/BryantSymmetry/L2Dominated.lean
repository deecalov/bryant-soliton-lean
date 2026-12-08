import Mathlib.MeasureTheory.Function.L2Space
import Mathlib.MeasureTheory.Integral.DominatedConvergence

noncomputable section
open MeasureTheory Filter
open scoped Topology
namespace BryantVerification.ParabolicLp

set_option backward.isDefEq.respectTransparency false

variable {X : Type*} [MeasurableSpace X] {mu : Measure X}

theorem complex_L2_norm_sq (f : Lp ℂ 2 mu) : ‖f‖^2=∫ x, ‖f x‖^2 ∂mu := by
  calc
    ‖f‖^2=inner ℝ f f := (real_inner_self_eq_norm_sq f).symm
    _ = ∫ x, inner ℝ (f x) (f x) ∂mu := L2.inner_def _ _
    _ = _ := by simp only [real_inner_self_eq_norm_sq]

/-- Dominated pointwise convergence gives actual L2 convergence on an
arbitrary measure space. No finite-volume hypothesis is needed. -/
theorem toLp_two_dominated (F : ℕ → X → ℂ) (F0 : X → ℂ)
    (hF : ∀ n, MemLp (F n) 2 mu) (h0 : MemLp F0 2 mu) (g : X → ℝ)
    (hg0 : ∀ᵐ x ∂mu, 0≤g x) (hgsq : Integrable (fun x => (g x)^2) mu)
    (hb : ∀ n, ∀ᵐ x ∂mu, ‖F n x‖≤g x)
    (hb0 : ∀ᵐ x ∂mu, ‖F0 x‖≤g x)
    (hl : ∀ᵐ x ∂mu, Tendsto (fun n => F n x) atTop (𝓝 (F0 x))) :
    Tendsto (fun n => (hF n).toLp (F n)) atTop (𝓝 (h0.toLp F0)) := by
  have hI : Tendsto (fun n => ∫ x, ‖F n x-F0 x‖^2 ∂mu) atTop (𝓝 0) := by
    have hm (n : ℕ) : AEStronglyMeasurable (fun x => ‖F n x-F0 x‖^2) mu := by
      have hh := ((hF n).aestronglyMeasurable.sub h0.aestronglyMeasurable).norm
      simpa only [pow_two,Pi.mul_def,Pi.sub_apply] using hh.mul hh
    have hbound (n : ℕ) : ∀ᵐ x ∂mu, ‖‖F n x-F0 x‖^2‖≤4*(g x)^2 := by
      filter_upwards [hg0,hb n,hb0] with x hg hfn hf0
      rw [Real.norm_eq_abs,abs_of_nonneg (sq_nonneg _)]
      have hd : ‖F n x-F0 x‖≤2*g x := by
        have hh := norm_sub_le (F n x) (F0 x)
        linarith
      calc
        ‖F n x-F0 x‖^2≤(2*g x)^2 := by gcongr
        _ = 4*(g x)^2 := by ring
    have ht : ∀ᵐ x ∂mu, Tendsto (fun n => ‖F n x-F0 x‖^2) atTop (𝓝 (0 : ℝ)) := by
      filter_upwards [hl] with x hx
      simpa using ((hx.sub_const (F0 x)).norm.pow 2)
    simpa only [integral_zero] using
      tendsto_integral_of_dominated_convergence (fun x => 4*(g x)^2)
        hm (hgsq.const_mul 4) hbound ht
  have heq (n : ℕ) :
      ‖(hF n).toLp (F n)-h0.toLp F0‖^2=∫ x, ‖F n x-F0 x‖^2 ∂mu := by
    rw [complex_L2_norm_sq]
    apply integral_congr_ae
    filter_upwards [(hF n).coeFn_toLp,h0.coeFn_toLp,
      Lp.coeFn_sub ((hF n).toLp (F n)) (h0.toLp F0)] with x hfn hf0 hsub
    rw [hsub]
    change ‖(hF n).toLp (F n) x-h0.toLp F0 x‖^2=_
    rw [hfn,hf0]
  have hs : Tendsto (fun n => ‖(hF n).toLp (F n)-h0.toLp F0‖^2) atTop (𝓝 0) := by
    simpa only [heq] using hI
  have hn : Tendsto (fun n => ‖(hF n).toLp (F n)-h0.toLp F0‖) atTop (𝓝 0) := by
    have hh := Real.continuous_sqrt.continuousAt.tendsto.comp hs
    simpa only [Function.comp_def,Real.sqrt_sq_eq_abs,abs_norm,Real.sqrt_zero] using hh
  rw [tendsto_iff_dist_tendsto_zero]
  simpa only [dist_eq_norm] using hn

end BryantVerification.ParabolicLp
