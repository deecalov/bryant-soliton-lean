import BryantVerification.RadialSmoothLocalFlow

/-! # Patching smooth dependence along an actual complete ODE family -/

namespace BryantVerification

open Set Filter Metric
open scoped Topology ContDiff

set_option backward.isDefEq.respectTransparency false

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [CompleteSpace E] [FiniteDimensional ℝ E]

omit [CompleteSpace E] in
theorem local_flow_matches_global
    {V : E → E} (hV : ContDiff ℝ ∞ V) {Φ Ψ : E × ℝ → E} {W : Set E} {ε : ℝ}
    (hΦ : ∀ x t, HasDerivAt (fun s => Φ (x, s)) (V (Φ (x, t))) t)
    (hΨ : ∀ x ∈ W, Ψ (x, 0) = x ∧
      ∀ t ∈ Ioo (-ε) ε, HasDerivAt (fun s => Ψ (x, s)) (V (Ψ (x, t))) t)
    {x : E} {s t : ℝ} (hx : Φ (x, s) ∈ W) (ht : |t - s| < ε) :
    Ψ (Φ (x, s), t - s) = Φ (x, t) := by
  let δ := (|t - s| + ε) / 2
  have hε : 0 < ε := (abs_nonneg _).trans_lt ht
  have hδ : 0 < δ := by dsimp [δ]; positivity
  have hδε : δ < ε := by dsimp [δ]; linarith
  have hδt : |t - s| < δ := by dsimp [δ]; linarith
  have hglobal : ∀ r : ℝ,
      HasDerivAt (fun u => Φ (x, s + u)) (V (Φ (x, s + r))) r := by
    intro r
    simpa only [Function.comp_def, id_eq, one_smul] using
      (hΦ x (s + r)).scomp r ((hasDerivAt_id r).const_add s)
  have hlocal : ∀ r ∈ Icc (-δ) δ,
      HasDerivAt (fun u => Ψ (Φ (x, s), u)) (V (Ψ (Φ (x, s), r))) r := by
    intro r hr
    exact (hΨ _ hx).2 r ⟨lt_of_lt_of_le (by linarith) hr.1, hr.2.trans_lt hδε⟩
  have heq := ode_solution_unique_of_contDiff_continuousOn
    (hV.of_le (by simp) : ContDiff ℝ 1 V)
    (fun r _ => (hglobal r).continuousAt.continuousWithinAt)
    (fun r hr => (hlocal r hr).continuousAt.continuousWithinAt)
    (fun r _ => hglobal r) (fun r hr => hlocal r ⟨hr.1.le, hr.2.le⟩)
    (show (0 : ℝ) ∈ Ioo (-δ) δ by constructor <;> linarith)
    (by simpa only [add_zero] using (hΨ _ hx).1.symm)
  have hdt : t - s ∈ Icc (-δ) δ := (abs_le.mp hδt.le)
  simpa only [add_sub_cancel] using (heq hdt).symm

omit [CompleteSpace E] in
theorem flow_endpoint_smooth_from_nearby_time
    {V : E → E} (hV : ContDiff ℝ ∞ V) {Φ Ψ : E × ℝ → E} {p x₀ : E} {r ε s t : ℝ}
    (hΦ : ∀ x t, HasDerivAt (fun s => Φ (x, s)) (V (Φ (x, t))) t)
    (hΨsmooth : ContDiffOn ℝ ∞ Ψ (ball p r ×ˢ Ioo (-ε) ε))
    (hΨ : ∀ x ∈ ball p r, Ψ (x, 0) = x ∧
      ∀ t ∈ Ioo (-ε) ε, HasDerivAt (fun s => Ψ (x, s)) (V (Ψ (x, t))) t)
    (hs : ContDiffAt ℝ ∞ (fun x => Φ (x, s)) x₀)
    (hx : Φ (x₀, s) ∈ ball p r) (ht : |t - s| < ε) :
    ContDiffAt ℝ ∞ (fun x => Φ (x, t)) x₀ := by
  have hpoint : (Φ (x₀, s), t - s) ∈ ball p r ×ˢ Ioo (-ε) ε :=
    ⟨hx, abs_lt.mp ht⟩
  have hlocal := hΨsmooth.contDiffAt
    ((isOpen_ball.prod isOpen_Ioo).mem_nhds hpoint)
  have hcomp := hlocal.comp x₀ (hs.prodMk contDiffAt_const)
  apply hcomp.congr_of_eventuallyEq
  filter_upwards [hs.continuousAt.eventually (isOpen_ball.mem_nhds hx)] with x hx'
  exact (local_flow_matches_global hV hΦ hΨ hx' ht).symm

end BryantVerification
