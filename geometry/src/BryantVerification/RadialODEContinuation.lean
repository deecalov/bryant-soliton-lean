import BryantVerification.RadialODERestart
import Mathlib.Analysis.Normed.Module.FiniteDimension

/-! # Extension of an incoming solution across its actual left limit -/

namespace BryantVerification

open Set Filter
open scoped Topology NNReal ContDiff

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E]

theorem ode_restart_of_left_limit {V : E → E} {T : ℝ} {xT : E}
    (hV : ContDiffAt ℝ 1 V xT) {f : ℝ → E}
    (hlimit : Tendsto f (𝓝[<] T) (𝓝 xT))
    (hf : ∀ᶠ t in 𝓝[<] T, HasDerivAt f (V (f t)) t) :
    ∃ β : ℝ → E, ∃ ε > (0 : ℝ), β T = xT ∧
      (∀ t ∈ Ioo (T - ε) (T + ε), HasDerivAt β (V (β t)) t) ∧
      EqOn f β (Ioo (T - ε) T) := by
  have hnorm : Tendsto (fun t => ‖V (f t)‖) (𝓝[<] T) (𝓝 ‖V xT‖) :=
    (hV.continuousAt.tendsto.comp hlimit).norm
  have hbound : ∀ᶠ t in 𝓝[<] T, ‖V (f t)‖ < ‖V xT‖ + 1 :=
    hnorm.eventually (gt_mem_nhds (by linarith))
  let C : ℝ≥0 := ⟨‖V xT‖ + 1, by positivity⟩
  have hall : ∀ᶠ t in 𝓝[<] T, HasDerivAt f (V (f t)) t ∧ ‖V (f t)‖₊ ≤ C := by
    filter_upwards [hf, hbound] with t ht hb
    exact ⟨ht, NNReal.coe_le_coe.mp hb.le⟩
  obtain ⟨a, ha, hlocal⟩ := mem_nhdsLT_iff_exists_Ioo_subset.mp hall
  have hlip : LipschitzOnWith C f (Ioo a T) :=
    (convex_Ioo a T).lipschitzOnWith_of_nnnorm_hasDerivWithin_le
      (fun t ht => (hlocal ht).1.hasDerivWithinAt) (fun t ht => (hlocal ht).2)
  obtain ⟨g, hglip, hfg⟩ := hlip.extend_finite_dimension
  have hfgNear : f =ᶠ[𝓝[<] T] g := Filter.eventuallyEq_of_mem (Ioo_mem_nhdsLT ha) hfg
  have hgLimit : Tendsto g (𝓝[<] T) (𝓝 (g T)) :=
    tendsto_inf_left hglip.continuous.continuousAt
  have hgT : g T = xT := tendsto_nhds_unique (hgLimit.congr' hfgNear.symm) hlimit
  have hgDeriv : ∀ t ∈ Ioo a T, HasDerivAt g (V (g t)) t := by
    intro t ht
    have heq : g =ᶠ[𝓝 t] f :=
      (Filter.eventuallyEq_of_mem (isOpen_Ioo.mem_nhds ht) hfg).symm
    simpa only [hfg ht] using (hlocal ht).1.congr_of_eventuallyEq heq
  have hgLeft : ∀ᶠ t in 𝓝[<] T, HasDerivAt g (V (g t)) t := by
    filter_upwards [Ioo_mem_nhdsLT ha] with t ht
    exact hgDeriv t ht
  have hVAt : ContinuousAt V (g T) := by simpa only [hgT] using hV.continuousAt
  have hderivLimit : Tendsto (fun t => deriv g t) (𝓝[<] T) (𝓝 (V (g T))) := by
    apply (hVAt.tendsto.comp hgLimit).congr'
    filter_upwards [hgLeft] with t ht
    exact ht.deriv.symm
  have hgEndpoint : HasDerivWithinAt g (V xT) (Iic T) T := by
    rw [← hgT]
    exact hasDerivWithinAt_Iic_of_tendsto_deriv
      (fun t ht => (hgDeriv t ht).differentiableAt.differentiableWithinAt)
      hglip.continuous.continuousAt.continuousWithinAt (Ioo_mem_nhdsLT ha) hderivLimit
  obtain ⟨β, ε₀, hε₀, hβT, hβ, heq⟩ :=
    ode_restart_agrees_at_left_endpoint hV hgT hglip.continuous.continuousAt hgLeft hgEndpoint
  let ε := min ε₀ (T - a)
  have hε : 0 < ε := lt_min hε₀ (sub_pos.mpr ha)
  have hε₁ : ε ≤ ε₀ := min_le_left _ _
  have hε₂ : ε ≤ T - a := min_le_right _ _
  refine ⟨β, ε, hε, hβT, fun t ht => hβ t ⟨by linarith [ht.1], by linarith [ht.2]⟩, ?_⟩
  intro t ht
  exact (hfg ⟨by linarith [ht.1], ht.2⟩).trans
    (heq ⟨by linarith [ht.1], ht.2.le⟩)

/-- An actual longer solution, agreeing with every point of the incoming
solution on its whole old interval. -/
theorem ode_extends_past_left_limit {V : E → E} {a T : ℝ} {xT : E}
    (hV : ContDiffAt ℝ 1 V xT) {f : ℝ → E} (ha : a < T)
    (hlimit : Tendsto f (𝓝[<] T) (𝓝 xT))
    (hf : ∀ t ∈ Ioo a T, HasDerivAt f (V (f t)) t) :
    ∃ extended : ℝ → E, ∃ ε > (0 : ℝ),
      EqOn f extended (Ioo a T) ∧ extended T = xT ∧
      ∀ t ∈ Ioo a (T + ε), HasDerivAt extended (V (extended t)) t := by
  have hfNear : ∀ᶠ t in 𝓝[<] T, HasDerivAt f (V (f t)) t := by
    filter_upwards [Ioo_mem_nhdsLT ha] with t ht
    exact hf t ht
  obtain ⟨β, ε, hε, hβT, hβ, heq⟩ := ode_restart_of_left_limit hV hlimit hfNear
  let extended : ℝ → E := (Iio T).piecewise f β
  have hold : EqOn f extended (Iio T) := by
    intro t ht
    simp [extended, ht]
  have hnew : EqOn extended β (Ioo (T - ε) (T + ε)) := by
    intro t ht
    by_cases htT : t < T
    · exact ((hold htT).symm).trans (heq ⟨ht.1, htT⟩)
    · simp [extended, htT]
  refine ⟨extended, ε, hε, fun t ht => hold ht.2, ?_, ?_⟩
  · simpa [extended] using hβT
  intro t ht
  by_cases htT : t < T
  · have hevent : extended =ᶠ[𝓝 t] f :=
      (Filter.eventuallyEq_of_mem (isOpen_Iio.mem_nhds htT) hold).symm
    simpa only [← hold htT] using (hf t ⟨ht.1, htT⟩).congr_of_eventuallyEq hevent
  · have htnew : t ∈ Ioo (T - ε) (T + ε) := ⟨by linarith, ht.2⟩
    have hevent : extended =ᶠ[𝓝 t] β :=
      Filter.eventuallyEq_of_mem (isOpen_Ioo.mem_nhds htnew) hnew
    simpa only [hnew htnew] using (hβ t htnew).congr_of_eventuallyEq hevent

end BryantVerification
