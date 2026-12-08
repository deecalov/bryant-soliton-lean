import BryantVerification.GeometricSolitonReduction

/-! # First-zero barriers for geometric soliton coefficients -/

namespace BryantVerification

open Set Filter
open scoped Topology

/-- A positive initial value cannot reach zero if every first zero would
have a strictly positive derivative.  Only continuity and derivatives at
the zeros are needed. -/
theorem positive_on_ray_of_deriv_pos_at_zero {f : ℝ → ℝ}
    (hc : Continuous f) (h0 : 0 < f 0)
    (hd : ∀ s, 0 < s → f s = 0 →
      (∀ t, 0 ≤ t → t < s → 0 < f t) → ∃ d, HasDerivAt f d s ∧ 0 < d) :
    ∀ s, 0 ≤ s → 0 < f s := by
  intro b hb
  by_contra hbad
  have hfb : f b ≤ 0 := le_of_not_gt hbad
  obtain ⟨z, hz, hzf⟩ := intermediate_value_Icc' hb
    hc.continuousOn ⟨hfb, h0.le⟩
  let Z : Set ℝ := Icc 0 b ∩ f ⁻¹' {0}
  have hZc : IsCompact Z :=
    isCompact_Icc.inter_right (isClosed_singleton.preimage hc)
  have hZne : Z.Nonempty := ⟨z, hz, hzf⟩
  obtain ⟨a, ha, hleast⟩ := hZc.exists_isLeast hZne
  have haf : f a = 0 := ha.2
  have ha0 : 0 < a := lt_of_le_of_ne ha.1.1 (by
    intro heq
    have : f 0 = 0 := by simpa [← heq] using haf
    linarith)
  have hbefore : ∀ y, 0 ≤ y → y < a → 0 < f y := by
    intro y hy hya
    by_contra hfy
    obtain ⟨w, hw, hwf⟩ := intermediate_value_Icc' hy
      hc.continuousOn ⟨le_of_not_gt hfy, h0.le⟩
    have hwZ : w ∈ Z := ⟨⟨hw.1, hw.2.trans (hya.le.trans ha.1.2)⟩, hwf⟩
    have hmin := hleast hwZ
    linarith [hw.2]
  obtain ⟨d, hda, hdpos⟩ := hd a ha0 haf hbefore
  have hlim := hda.tendsto_slope.mono_left (nhdsLT_le_nhdsNE a)
  have hdn : d ≤ 0 := by
    apply le_of_tendsto hlim
    filter_upwards [self_mem_nhdsWithin,
      mem_nhdsWithin_of_mem_nhds (Ioi_mem_nhds ha0)] with y hy hy0
    rw [slope_def_field, haf, sub_zero]
    exact div_nonpos_of_nonneg_of_nonpos (hbefore y hy0.le hy).le (sub_nonpos.mpr hy.le)
  linarith

end BryantVerification
