import Mathlib.Analysis.Normed.Module.FiniteDimension
import Mathlib.Analysis.Normed.Module.RCLike.Real
import Mathlib.Analysis.Normed.Operator.Bilinear
import Mathlib.Analysis.Normed.Operator.BoundedLinearMaps
import Mathlib.Analysis.Normed.Operator.NormedSpace
import Mathlib.Topology.Algebra.Group.Basic

/-! # Local uniform coercivity follows from a positive metric

The lower bound is constructed by minimizing the actual quadratic form on
the compact unit sphere and using continuity uniformly on that sphere.
-/

namespace BryantVerification
namespace GlobalRadialChart

open Set Filter Metric
open scoped Topology

set_option backward.isDefEq.respectTransparency false

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [Nontrivial E]

theorem positive_bilinear_uniform_lower_bound (B : E →L[ℝ] E →L[ℝ] ℝ)
    (hpos : ∀ v : E, v ≠ 0 → 0 < B v v) :
    ∃ c : ℝ, 0 < c ∧ ∀ v, c * ‖v‖ ^ 2 ≤ B v v := by
  have hcont : Continuous (fun v : E => B v v) := B.continuous.clm_apply continuous_id
  obtain ⟨u₀, hu₀, hmin⟩ := (isCompact_sphere (0 : E) 1).exists_isMinOn
    (NormedSpace.sphere_nonempty.mpr zero_le_one) hcont.continuousOn
  have hnorm : ‖u₀‖ = 1 := by simpa using hu₀
  have hu₀ne : u₀ ≠ 0 := by intro h; simp [h] at hnorm
  refine ⟨B u₀ u₀, hpos u₀ hu₀ne, fun v => ?_⟩
  by_cases hv : v = 0
  · subst v; simp
  have hnv : 0 < ‖v‖ := norm_pos_iff.mpr hv
  let u : E := ‖v‖⁻¹ • v
  have hu : ‖u‖ = 1 := by
    simp [u, norm_smul, hnv.ne']
  have hvu : ‖v‖ • u = v := by simp [u, smul_smul, hnv.ne']
  have hform : B v v = ‖v‖ ^ 2 * B u u := by
    calc
      _ = B (‖v‖ • u) (‖v‖ • u) := by rw [hvu]
      _ = _ := by simp only [map_smul, smul_apply, smul_eq_mul]; ring
  rw [hform]
  simpa only [mul_comm] using
    mul_le_mul_of_nonneg_left (hmin (by simpa using hu)) (sq_nonneg ‖v‖)

/-- Positivity at p and continuity of the metric produce one positive
coercivity constant valid for every tangent vector at all nearby points. -/
theorem eventually_uniform_metric_lower_bound
    {X : Type*} [TopologicalSpace X] {p : X}
    {G : X → E →L[ℝ] E →L[ℝ] ℝ}
    (hG : ∀ v, ContinuousAt (fun z : X × E => G z.1 z.2 z.2) (p, v))
    (hpos : ∀ v : E, v ≠ 0 → 0 < G p v v) :
    ∃ c : ℝ, 0 < c ∧ ∀ᶠ x in 𝓝 p, ∀ v, c * ‖v‖ ^ 2 ≤ G x v v := by
  obtain ⟨c, hc, hbound⟩ := positive_bilinear_uniform_lower_bound (G p) hpos
  have hn : ∀ᶠ x in 𝓝 p, ∀ u ∈ sphere (0 : E) 1, c / 2 < G x u u := by
    apply (isCompact_sphere (0 : E) 1).eventually_forall_of_forall_eventually
    intro u hu
    have hnu : ‖u‖ = 1 := by simpa using hu
    have hbase := hbound u
    rw [hnu] at hbase
    exact (hG u).eventually (lt_mem_nhds (by
      change c / 2 < G p u u
      nlinarith))
  refine ⟨c / 2, half_pos hc, ?_⟩
  filter_upwards [hn] with x hx v
  by_cases hv : v = 0
  · subst v; simp
  have hnv : 0 < ‖v‖ := norm_pos_iff.mpr hv
  let u : E := ‖v‖⁻¹ • v
  have hu : ‖u‖ = 1 := by simp [u, norm_smul, hnv.ne']
  have hvu : ‖v‖ • u = v := by simp [u, smul_smul, hnv.ne']
  have hform : G x v v = ‖v‖ ^ 2 * G x u u := by
    calc
      _ = G x (‖v‖ • u) (‖v‖ • u) := by rw [hvu]
      _ = _ := by simp only [map_smul, smul_apply, smul_eq_mul]; ring
  rw [hform]
  simpa only [mul_comm] using
    mul_le_mul_of_nonneg_left (hx u (by simpa using hu)).le (sq_nonneg ‖v‖)

end GlobalRadialChart
end BryantVerification
