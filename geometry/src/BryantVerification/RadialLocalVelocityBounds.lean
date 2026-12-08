import BryantVerification.RadialMetricCoercivity
import Mathlib

/-! # Velocity and acceleration estimates in a local coordinate patch -/

namespace BryantVerification
namespace GlobalRadialChart

open Set Filter Metric
open scoped Topology NNReal

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]

theorem eventually_velocity_bounded_of_energy [Nontrivial E]
    {X α : Type*} [TopologicalSpace X] {p : X} {l : Filter α}
    {G : X → E →L[ℝ] E →L[ℝ] ℝ}
    (hG : ∀ v, ContinuousAt (fun z : X × E => G z.1 z.2 z.2) (p, v))
    {position : α → X} {velocity : α → E} {E₀ : ℝ}
    (hpos : ∀ v : E, v ≠ 0 → 0 < G p v v)
    (hlimit : Tendsto position l (𝓝 p))
    (henergy : ∀ᶠ t in l, G (position t) (velocity t) (velocity t) = E₀) :
    ∃ R : ℝ, 0 < R ∧ ∀ᶠ t in l, ‖velocity t‖ ≤ R := by
  obtain ⟨c, hc, hcoercive⟩ := eventually_uniform_metric_lower_bound hG hpos
  refine ⟨Real.sqrt (max 0 (E₀ / c)) + 1, by positivity, ?_⟩
  filter_upwards [hlimit.eventually hcoercive, henergy] with t ht he
  have hb := ht (velocity t)
  rw [he] at hb
  have hdiv : ‖velocity t‖ ^ 2 ≤ E₀ / c := by
    rw [le_div_iff₀ hc]
    nlinarith
  have hmax := hdiv.trans (le_max_right 0 (E₀ / c))
  have hs := Real.sq_sqrt (le_max_left 0 (E₀ / c))
  have hnonneg := Real.sqrt_nonneg (max 0 (E₀ / c))
  have hn := norm_nonneg (velocity t)
  nlinarith

/-- Joint continuity at each point of a compact velocity ball gives a
single acceleration bound valid for all nearby positions. No compact
neighbourhood of the position is needed. -/
theorem continuous_acceleration_locally_bounded
    {X F : Type*} [TopologicalSpace X] [NormedAddCommGroup F]
    {p : X} {A : X × E → F}
    (hA : ∀ v, ContinuousAt A (p, v)) {R : ℝ} (hR : 0 ≤ R) :
    ∃ C : ℝ≥0, ∀ᶠ x in 𝓝 p, ∀ v ∈ closedBall (0 : E) R, ‖A (x, v)‖₊ ≤ C := by
  have hbase : Continuous (fun v => ‖A (p, v)‖₊) := by
    apply continuous_iff_continuousAt.mpr
    intro v
    exact ((hA v).comp (continuousAt_const.prodMk continuousAt_id)).nnnorm
  obtain ⟨v₀, _, hmax⟩ := (isCompact_closedBall (0 : E) R).exists_isMaxOn
    (f := fun v => ‖A (p, v)‖₊) ⟨0, mem_closedBall_self hR⟩ hbase.continuousOn
  let C : ℝ≥0 := ‖A (p, v₀)‖₊ + 1
  have hnear : ∀ᶠ x in 𝓝 p, ∀ v ∈ closedBall (0 : E) R, ‖A (x, v)‖₊ < C := by
    apply (isCompact_closedBall (0 : E) R).eventually_forall_of_forall_eventually
    intro v hv
    have hC : ‖A (p, v)‖₊ < C :=
      lt_of_le_of_lt (hmax hv) (lt_add_one _)
    exact (hA v).nnnorm.eventually (gt_mem_nhds hC)
  exact ⟨C, hnear.mono fun x hx v hv => (hx v hv).le⟩

end GlobalRadialChart
end BryantVerification
