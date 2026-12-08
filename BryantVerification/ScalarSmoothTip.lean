import BryantVerification.ScalarTipGerm

/-! # A smooth representative of the actual scalar height supplies its tip germ -/

namespace BryantVerification

open Set Filter Metric
open scoped Topology ContDiff

theorem exists_Icc_of_eventually_Ici {P : ℝ → Prop}
    (hP : ∀ᶠ x in 𝓝[≥] (0 : ℝ), P x) :
    ∃ R > 0, ∀ x ∈ Icc (0 : ℝ) R, P x := by
  obtain ⟨ε, hε, he⟩ := Metric.mem_nhdsWithin_iff.mp hP
  refine ⟨ε / 2, half_pos hε, fun x hx => he ⟨?_, hx.1⟩⟩
  rw [Metric.mem_ball, Real.dist_eq, sub_zero, abs_of_nonneg hx.1]
  exact hx.2.trans_lt (half_lt_self hε)

theorem ClassicalScalarTipGerm.congr {n a R : ℝ} {h k : ℝ → ℝ}
    (hh : ClassicalScalarTipGerm n h a) (hR : 0 < R)
    (heq : EqOn h k (Icc (0 : ℝ) R)) : ClassicalScalarTipGerm n k a := by
  obtain ⟨S, hS, u, u₁, u₂, hu0, hu, hu₂, hhu⟩ := hh
  refine ⟨min S R, lt_min hS hR, u, u₁, u₂, hu0, ?_, hu₂, ?_⟩
  · intro x hx
    exact hu x ⟨hx.1, hx.2.trans (min_le_left _ _)⟩
  · intro x hx
    rw [← heq ⟨hx.1, hx.2.trans (min_le_right _ _)⟩]
    exact hhu ⟨hx.1, hx.2.trans (min_le_left _ _)⟩

theorem classicalScalarTipGerm_of_smooth_representative
    {n a : ℝ} {h p q H : ℝ → ℝ}
    (hH : ContDiff ℝ 3 H) (h0 : h 0 = 1)
    (heq : H =ᶠ[𝓝[≥] (0 : ℝ)] h)
    (hh : ∀ x, 0 < x → HasDerivAt h (p x) x)
    (hp : ∀ x, 0 < x → HasDerivAt p (q x) x)
    (hres : ∀ x, 0 < x → familyResidual n x (h x) (p x) (q x) = 0)
    (hlim : Tendsto p (𝓝[>] (0 : ℝ)) (𝓝 a)) :
    ClassicalScalarTipGerm n h a := by
  obtain ⟨R, hR, hEqRaw⟩ := exists_Icc_of_eventually_Ici heq
  have hEq : EqOn H h (Icc (0 : ℝ) R) := hEqRaw
  have hd (x : ℝ) (hx : x ∈ Ioo (0 : ℝ) R) : deriv H x = p x := by
    exact ((hh x hx.1).congr_of_eventuallyEq
      (hEq.eventuallyEq_of_mem (Icc_mem_nhds hx.1 hx.2))).deriv
  have hdd (x : ℝ) (hx : x ∈ Ioo (0 : ℝ) R) : deriv (deriv H) x = q x := by
    have hdEq : deriv H =ᶠ[𝓝 x] p := by
      filter_upwards [Ioo_mem_nhds hx.1 hx.2] with y hy
      exact hd y hy
    exact ((hp x hx.1).congr_of_eventuallyEq hdEq).deriv
  have hdEq : deriv H =ᶠ[𝓝[>] (0 : ℝ)] p := by
    filter_upwards [self_mem_nhdsWithin,
      (eventually_lt_nhds hR).filter_mono nhdsWithin_le_nhds] with x hx hxR
    exact hd x ⟨hx, hxR⟩
  have hdlim : Tendsto (deriv H) (𝓝[>] (0 : ℝ)) (𝓝 (deriv H 0)) :=
    (hH.continuous_deriv (by norm_num)).continuousAt.tendsto.mono_left nhdsWithin_le_nhds
  have ha : deriv H 0 = a := tendsto_nhds_unique (hdlim.congr' hdEq) hlim
  have hH0 : H 0 = 1 := (hEq ⟨le_rfl, hR.le⟩).trans h0
  have hHres : ∀ x ∈ Ioo (0 : ℝ) R,
      familyResidual n x (H x) (deriv H x) (deriv (deriv H) x) = 0 := by
    intro x hx
    rw [hEq ⟨hx.1.le, hx.2.le⟩, hd x hx, hdd x hx]
    exact hres x hx.1
  exact (classicalScalarTipGerm_of_contDiff hR hH hH0 ha hHres).congr hR hEq

end BryantVerification
