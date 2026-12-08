import BryantVerification.GeometricFirstZero

/-! # First-zero barriers on a finite interval, including its endpoint -/

namespace BryantVerification

open Set Filter
open scoped Topology

theorem positive_on_Icc_of_no_first_zero {f : ℝ → ℝ} {b : ℝ} (_hb : 0 ≤ b)
    (hc : ContinuousOn f (Icc 0 b)) (h0 : 0 < f 0)
    (hfirst : ∀ s ∈ Ioc 0 b, f s = 0 →
      (∀ t, 0 ≤ t → t < s → 0 < f t) → False) :
    ∀ s ∈ Icc 0 b, 0 < f s := by
  intro t ht
  by_contra hbad
  obtain ⟨z, hz, hzf⟩ := intermediate_value_Icc' ht.1
    (hc.mono (Icc_subset_Icc_right ht.2)) ⟨le_of_not_gt hbad, h0.le⟩
  let Z := Icc 0 t ∩ f ⁻¹' {0}
  have hZclosed : IsClosed Z :=
    (hc.mono (Icc_subset_Icc_right ht.2)).preimage_isClosed_of_isClosed
      isClosed_Icc isClosed_singleton
  have hZc : IsCompact Z := isCompact_Icc.of_isClosed_subset hZclosed inter_subset_left
  obtain ⟨a, ha, hleast⟩ := hZc.exists_isLeast ⟨z, hz, hzf⟩
  have haf : f a = 0 := ha.2
  have ha0 : 0 < a := lt_of_le_of_ne ha.1.1 (by
    intro heq
    have : f 0 = 0 := by simpa [← heq] using haf
    linarith)
  apply hfirst a ⟨ha0, ha.1.2.trans ht.2⟩ haf
  intro y hy hya
  by_contra hfy
  obtain ⟨w, hw, hwf⟩ := intermediate_value_Icc' hy
    (hc.mono (Icc_subset_Icc_right (hya.le.trans (ha.1.2.trans ht.2))))
    ⟨le_of_not_gt hfy, h0.le⟩
  have hwZ : w ∈ Z := ⟨⟨hw.1, hw.2.trans (hya.le.trans ha.1.2)⟩, hwf⟩
  have hmin := hleast hwZ
  linarith [hw.2]

theorem positive_on_Icc_of_deriv_pos_at_zero {f : ℝ → ℝ} {b : ℝ} (hb : 0 ≤ b)
    (hc : ContinuousOn f (Icc 0 b)) (h0 : 0 < f 0)
    (hd : ∀ s ∈ Ioc 0 b, f s = 0 →
      (∀ t, 0 ≤ t → t < s → 0 < f t) → ∃ d, HasDerivAt f d s ∧ 0 < d) :
    ∀ s ∈ Icc 0 b, 0 < f s := by
  apply positive_on_Icc_of_no_first_zero hb hc h0
  intro s hs hz hbefore
  obtain ⟨d, hds, hdpos⟩ := hd s hs hz hbefore
  have hlim := hds.tendsto_slope.mono_left (nhdsLT_le_nhdsNE s)
  have hdn : d ≤ 0 := by
    apply le_of_tendsto hlim
    filter_upwards [self_mem_nhdsWithin,
      mem_nhdsWithin_of_mem_nhds (Ioi_mem_nhds hs.1)] with y hy hy0
    rw [slope_def_field, hz, sub_zero]
    exact div_nonpos_of_nonneg_of_nonpos (hbefore y hy0.le hy).le (sub_nonpos.mpr hy.le)
  linarith

end BryantVerification
