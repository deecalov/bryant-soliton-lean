import Mathlib.Analysis.ODE.ExistUnique
import Mathlib.Analysis.Calculus.ContDiff.RCLike

/-!
# Conditional ODE existence and uniqueness bridge

These statements instantiate the public Mathlib ODE API.  For the Bryant
system, the remaining task is to prove the stated `ContDiffAt` or Lipschitz
hypotheses on the certified nonsingular domain.
-/

namespace BryantVerification

open Set
open scoped NNReal

/-- A continuously differentiable autonomous vector field has a local exact
integral curve through the prescribed point. -/
theorem autonomousODE_local_exists
    {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [CompleteSpace E]
    {v : E → E} {x₀ : E}
    (hv : ContDiffAt ℝ 1 v x₀) (t₀ : ℝ) :
    ∃ α : ℝ → E, α t₀ = x₀ ∧ ∃ ε > (0 : ℝ),
      ∀ t ∈ Ioo (t₀ - ε) (t₀ + ε), HasDerivAt α (v (α t)) t :=
  hv.exists_forall_mem_closedBall_exists_eq_forall_mem_Ioo_hasDerivAt₀ t₀

/-- Lipschitz control of the vector field makes two global solutions with the
same initial value identical. -/
theorem ode_solution_unique_of_lipschitz
    {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {v : ℝ → E → E} {s : ℝ → Set E} {K : ℝ≥0}
    {f g : ℝ → E} {t₀ : ℝ}
    (hv : ∀ t, LipschitzOnWith K (v t) (s t))
    (hf : ∀ t, HasDerivAt f (v t (f t)) t ∧ f t ∈ s t)
    (hg : ∀ t, HasDerivAt g (v t (g t)) t ∧ g t ∈ s t)
    (heq : f t₀ = g t₀) :
    f = g :=
  ODE_solution_unique_univ hv hf hg heq

/-- Two global trajectories of a `C¹` autonomous vector field that meet at a
point agree in a neighborhood of that time.  This packages the local
Lipschitz consequence of `ContDiffAt` with Mathlib's ODE uniqueness theorem. -/
theorem autonomousODE_local_unique
    {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {v : E → E} {x₀ : E} {f g : ℝ → E} {t₀ : ℝ}
    (hv : ContDiffAt ℝ 1 v x₀)
    (hf₀ : f t₀ = x₀) (hg₀ : g t₀ = x₀)
    (hf : ∀ᶠ t in nhds t₀, HasDerivAt f (v (f t)) t)
    (hg : ∀ᶠ t in nhds t₀, HasDerivAt g (v (g t)) t) :
    f =ᶠ[nhds t₀] g := by
  rcases hv.exists_lipschitzOnWith with ⟨K, s, hs, hvLip⟩
  have hfAt : HasDerivAt f (v (f t₀)) t₀ := hf.self_of_nhds
  have hgAt : HasDerivAt g (v (g t₀)) t₀ := hg.self_of_nhds
  have hfs : ∀ᶠ t in nhds t₀, f t ∈ s := by
    apply hfAt.continuousAt
    simpa only [hf₀] using hs
  have hgs : ∀ᶠ t in nhds t₀, g t ∈ s := by
    apply hgAt.continuousAt
    simpa only [hg₀] using hs
  apply ODE_solution_unique_of_eventually
    (K := K) (v := fun _ => v) (s := fun _ => s)
  · exact Filter.Eventually.of_forall fun _ => hvLip
  · filter_upwards [hf, hfs] with t hderiv ht
    exact ⟨by simpa using hderiv, ht⟩
  · filter_upwards [hg, hgs] with t hderiv ht
    exact ⟨by simpa using hderiv, ht⟩
  · exact hf₀.trans hg₀.symm

end BryantVerification
