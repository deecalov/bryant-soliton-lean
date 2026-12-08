import BryantVerification.RadialFlowPatching

/-! # Global smooth dependence of a complete ODE family

Only the actual solutions, their initial values, and the smooth vector field
are hypotheses. No continuity or differentiability in initial data is assumed.
Local smooth dependence is constructed above and propagated along each complete
trajectory using uniqueness and a closed-and-open continuation argument.
-/

namespace BryantVerification

open Set Filter Metric
open scoped Topology ContDiff

set_option backward.isDefEq.respectTransparency false

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [CompleteSpace E] [FiniteDimensional ℝ E]

theorem complete_ode_endpoint_contDiffAt
    {V : E → E} (hV : ContDiff ℝ ∞ V) {Φ : E × ℝ → E}
    (hzero : ∀ x, Φ (x, 0) = x)
    (hODE : ∀ x t, HasDerivAt (fun s => Φ (x, s)) (V (Φ (x, t))) t)
    (x₀ : E) (T : ℝ) : ContDiffAt ℝ ∞ (fun x => Φ (x, T)) x₀ := by
  let S := {t : ℝ | ContDiffAt ℝ ∞ (fun x => Φ (x, t)) x₀}
  have hS0 : (0 : ℝ) ∈ S := by
    have heq : (fun x => Φ (x, 0)) = id := funext hzero
    change ContDiffAt ℝ ∞ (fun x => Φ (x, 0)) x₀
    rw [heq]
    exact contDiffAt_id
  have hSopen : IsOpen S := by
    apply isOpen_iff_mem_nhds.mpr
    intro t ht
    obtain ⟨r, hr, ε, hε, Ψ, hsmooth, hsol⟩ := exists_smooth_local_flow hV (Φ (x₀, t))
    filter_upwards [Ioo_mem_nhds (show t - ε < t by linarith)
      (show t < t + ε by linarith)] with u hu
    exact flow_endpoint_smooth_from_nearby_time hV hODE hsmooth hsol ht
      (mem_ball_self hr) (abs_lt.mpr ⟨by linarith [hu.1], by linarith [hu.2]⟩)
  have hSclosed : IsClosed S := by
    apply isClosed_of_closure_subset
    intro t ht
    obtain ⟨r, hr, ε, hε, Ψ, hsmooth, hsol⟩ := exists_smooth_local_flow hV (Φ (x₀, t))
    have hgood : ∀ᶠ s in 𝓝 t,
        Φ (x₀, s) ∈ ball (Φ (x₀, t)) r ∧ |t - s| < ε := by
      filter_upwards [(hODE x₀ t).continuousAt.eventually (ball_mem_nhds _ hr),
        ball_mem_nhds t hε] with s hs htime
      refine ⟨hs, ?_⟩
      simpa only [mem_ball, Real.dist_eq, abs_sub_comm] using htime
    obtain ⟨s, hs, hposition, htime⟩ :=
      ((mem_closure_iff_frequently.mp ht).and_eventually hgood).exists
    exact flow_endpoint_smooth_from_nearby_time hV hODE hsmooth hsol hs hposition htime
  have hSuniv := (show IsClopen S from ⟨hSclosed, hSopen⟩).eq_univ ⟨0, hS0⟩
  change T ∈ S
  rw [hSuniv]
  trivial

theorem complete_ode_family_contDiff
    {V : E → E} (hV : ContDiff ℝ ∞ V) {Φ : E × ℝ → E}
    (hzero : ∀ x, Φ (x, 0) = x)
    (hODE : ∀ x t, HasDerivAt (fun s => Φ (x, s)) (V (Φ (x, t))) t) :
    ContDiff ℝ ∞ Φ := by
  apply contDiff_iff_contDiffAt.mpr
  rintro ⟨x₀, T⟩
  have hendpoint := complete_ode_endpoint_contDiffAt hV hzero hODE x₀ T
  obtain ⟨r, hr, ε, hε, Ψ, hsmooth, hsol⟩ := exists_smooth_local_flow hV (Φ (x₀, T))
  have he : ContDiffAt ℝ ∞ (fun q : E × ℝ => Φ (q.1, T)) (x₀, T) :=
    ContDiffAt.comp (f := (Prod.fst : E × ℝ → E)) (g := fun x : E => Φ (x, T))
      (x₀, T) hendpoint contDiffAt_fst
  have hlocal : ContDiffAt ℝ ∞ Ψ (Φ (x₀, T), T - T) :=
    hsmooth.contDiffAt ((isOpen_ball.prod isOpen_Ioo).mem_nhds
      ⟨mem_ball_self hr, by simpa only [sub_self] using (show (0 : ℝ) ∈ Ioo (-ε) ε by
        constructor <;> linarith)⟩)
  have htime : ContDiffAt ℝ ∞ (fun q : E × ℝ => q.2 - T) (x₀, T) :=
    contDiffAt_snd.sub contDiffAt_const
  have hcomp : ContDiffAt ℝ ∞ (fun q : E × ℝ => Ψ (Φ (q.1, T), q.2 - T)) (x₀, T) :=
    hlocal.comp (x₀, T) (he.prodMk htime)
  apply hcomp.congr_of_eventuallyEq
  filter_upwards [he.continuousAt.eventually (ball_mem_nhds _ hr),
    (continuousAt_snd : ContinuousAt (Prod.snd : E × ℝ → ℝ) (x₀, T)).eventually
      (Ioo_mem_nhds (show T - ε < T by linarith) (show T < T + ε by linarith))]
      with q hx htime
  exact (local_flow_matches_global hV hODE hsol hx
    (abs_lt.mpr ⟨by linarith [htime.1], by linarith [htime.2]⟩)).symm

end BryantVerification
