import Mathlib.Analysis.Calculus.ImplicitContDiff

/-! # Smooth implicit solutions on a common open neighborhood -/

namespace BryantVerification

open Set Filter
open scoped Topology ContDiff

set_option backward.isDefEq.respectTransparency false

variable {P Q : Type*}
  [NormedAddCommGroup P] [NormedSpace ℝ P] [CompleteSpace P]
  [NormedAddCommGroup Q] [NormedSpace ℝ Q] [CompleteSpace Q]

theorem continuous_implicit_solution_contDiffAt
    {f : P × Q → Q} {ψ : P → Q} {p : P}
    (hf : ContDiffAt ℝ ∞ f (p, ψ p)) (hψ : ContinuousAt ψ p)
    (heq : ∀ᶠ x in 𝓝 p, f (x, ψ x) = f (p, ψ p))
    (hinv : ((fderiv ℝ f (p, ψ p)).comp (ContinuousLinearMap.inr ℝ P Q)).IsInvertible) :
    ContDiffAt ℝ ∞ ψ p := by
  let χ := hf.implicitFunction (by simp) hinv
  have hgraph : Tendsto (fun x => (x, ψ x)) (𝓝 p) (𝓝 (p, ψ p)) :=
    tendsto_id.prodMk_nhds hψ.tendsto
  have hsame : ψ =ᶠ[𝓝 p] χ := by
    filter_upwards [hgraph.eventually
      (hf.eventually_apply_eq_iff_implicitFunction (by simp) hinv), heq] with x hx he
    exact (hx.mp he).symm
  exact (hf.contDiffAt_implicitFunction (by simp) hinv).congr_of_eventuallyEq hsame

theorem exists_contDiffOn_implicit_solution
    {f : P × Q → Q} (hf : ContDiff ℝ ∞ f) (u : P × Q)
    (hinv : ((fderiv ℝ f u).comp (ContinuousLinearMap.inr ℝ P Q)).IsInvertible) :
    ∃ U : Set P, IsOpen U ∧ u.1 ∈ U ∧ ∃ ψ : P → Q,
      ContDiffOn ℝ ∞ ψ U ∧ ψ u.1 = u.2 ∧ ∀ x ∈ U, f (x, ψ x) = f u := by
  let h := hf.contDiffAt (x := u)
  let φ := (h.hasStrictFDerivAt (by simp)).implicitFunctionDataOfProdDomain hinv
  let e := φ.toOpenPartialHomeomorph
  let ψ := fun x : P => (e.symm (f u, x)).2
  let U := (fun x : P => (f u, x)) ⁻¹' e.target
  have hU : IsOpen U := e.open_target.preimage (continuous_const.prodMk continuous_id)
  have hu : u.1 ∈ U := φ.map_pt_mem_toOpenPartialHomeomorph_target
  have hψcont : ContinuousOn ψ U :=
    (e.symm.continuousOn.comp (continuous_const.prodMk continuous_id).continuousOn
      (fun _ hx => hx)).snd
  have hψu : ψ u.1 = u.2 := h.implicitFunction_apply_self (by simp) hinv
  have heq : ∀ x ∈ U, f (x, ψ x) = f u := by
    intro x hx
    have hinverse := e.right_inv hx
    change (f (e.symm (f u, x)), (e.symm (f u, x)).1) = (f u, x) at hinverse
    have hfirst := congrArg Prod.snd hinverse
    have hvalue := congrArg Prod.fst hinverse
    have hpair : (x, ψ x) = e.symm (f u, x) := Prod.ext hfirst.symm rfl
    rw [hpair]
    exact hvalue
  let D := fun v : P × Q => (fderiv ℝ f v).comp (ContinuousLinearMap.inr ℝ P Q)
  let O := {v : P × Q | (D v).IsInvertible}
  have hD : Continuous D := (hf.continuous_fderiv (by simp)).clm_comp continuous_const
  have hO : IsOpen O := ContinuousLinearEquiv.isOpen.preimage hD
  have hgraph : ContinuousOn (fun x => (x, ψ x)) U := continuousOn_id.prodMk hψcont
  let W := U ∩ (fun x => (x, ψ x)) ⁻¹' O
  have hW : IsOpen W := hgraph.isOpen_inter_preimage hU hO
  have huW : u.1 ∈ W := by
    refine ⟨hu, ?_⟩
    change (D (u.1, ψ u.1)).IsInvertible
    simpa only [hψu, Prod.eta] using hinv
  refine ⟨W, hW, huW, ψ, ?_, hψu, fun x hx => heq x hx.1⟩
  intro x hx
  have hc : ContinuousAt ψ x := (hψcont x hx.1).continuousAt (hU.mem_nhds hx.1)
  have he : ∀ᶠ y in 𝓝 x, f (y, ψ y) = f (x, ψ x) := by
    filter_upwards [hU.mem_nhds hx.1] with y hy
    exact (heq y hy).trans (heq x hx.1).symm
  exact (continuous_implicit_solution_contDiffAt hf.contDiffAt hc he hx.2).contDiffWithinAt

end BryantVerification
