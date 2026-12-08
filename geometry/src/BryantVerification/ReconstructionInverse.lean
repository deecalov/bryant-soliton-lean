import BryantVerification.ReconstructionRadius

/-!
# Inverting the arclength radius

The second and third bricks of the reconstruction.  The radius
`r = reconRadius h` is continuous on `[0, ∞)` — at the tip by the `√`-squeeze
— and tends to infinity, because the tail `ξ·h ξ → 1` of half I pins the
integrand above `1/4` far out.  It is therefore a strictly monotone bijection
of `[0, ∞)` onto itself, and `reconInv h` is its inverse:
`ξ(r)` as a function of the arclength radius.

The derivative of the inverse at `r > 0` is
`2·√(ξ·h ξ)` at `ξ = reconInv h r` — exactly the `Xd` that the consistency
lemma of the converse reduction expects, with `Xd² = 4ξh` holding by
`sq_sqrt`.
-/

namespace BryantVerification

open Set MeasureTheory intervalIntegral Filter

variable {h : ℝ → ℝ}

/-- Continuity of the radius on the closed ray; at the tip by the squeeze
`0 ≤ r(ξ) ≤ √ξ/√c`. -/
lemma reconRadius_continuousOn (hc : ContinuousOn h (Ici 0))
    (hpos : ∀ η, 0 ≤ η → 0 < h η) :
    ContinuousOn (reconRadius h) (Ici 0) := by
  intro ξ hξ
  rcases eq_or_lt_of_le (mem_Ici.mp hξ) with rfl | hξ'
  · obtain ⟨c, hc0, hcle⟩ := exists_profile_lower_bound (by norm_num : (0:ℝ) ≤ 1)
      (hc.mono Icc_subset_Ici_self) (fun η hη => hpos η hη.1)
    unfold ContinuousWithinAt
    rw [reconRadius_zero]
    have hup : Tendsto (fun ξ' : ℝ => Real.sqrt ξ' / Real.sqrt c)
        (nhdsWithin 0 (Ici 0)) (nhds 0) := by
      have h1 : Tendsto (fun ξ' : ℝ => Real.sqrt ξ' / Real.sqrt c)
          (nhds 0) (nhds (Real.sqrt 0 / Real.sqrt c)) :=
        (Real.continuous_sqrt.tendsto 0).div_const _
      rw [Real.sqrt_zero, zero_div] at h1
      exact h1.mono_left nhdsWithin_le_nhds
    refine tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds hup ?_ ?_
    · filter_upwards [self_mem_nhdsWithin] with ξ' hξ'
      exact reconRadius_nonneg hc hpos hξ'
    · have h1 : ∀ᶠ ξ' in nhdsWithin (0:ℝ) (Ici 0), ξ' ≤ 1 :=
        eventually_nhdsWithin_of_eventually_nhds
          (eventually_le_nhds (by norm_num : (0:ℝ) < 1))
      filter_upwards [self_mem_nhdsWithin, h1] with ξ' hm hle
      exact reconRadius_le_sqrt hm hc0 hc hpos
        (fun η hη => hcle η ⟨hη.1, le_trans hη.2 hle⟩)
  · exact (reconRadius_hasDerivAt hc hpos hξ').continuousAt.continuousWithinAt

/-- The radius escapes to infinity: the tail `ξ·h ξ → 1` pins the integrand
above `1/4` far out, giving a linear lower bound. -/
lemma reconRadius_tendsto_atTop (hc : ContinuousOn h (Ici 0))
    (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (htail : Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1)) :
    Tendsto (reconRadius h) atTop atTop := by
  have h4 : ∀ᶠ η in atTop, η * h η < 4 := htail.eventually_lt_const (by norm_num)
  obtain ⟨M₀, hM₀⟩ := eventually_atTop.mp h4
  set M := max M₀ 1 with hMdef
  have hM1 : (1:ℝ) ≤ M := le_max_right _ _
  have hM0 : (0:ℝ) ≤ M := le_trans (by norm_num) hM1
  have hM : ∀ η, M ≤ η → η * h η < 4 :=
    fun η hη => hM₀ η (le_trans (le_max_left _ _) hη)
  have hbound : ∀ η, M ≤ η → (1/4 : ℝ) ≤ reconIntegrand h η := by
    intro η hη
    have hη1 : (1:ℝ) ≤ η := le_trans hM1 hη
    have hηh : 0 < η * h η := mul_pos (by linarith) (hpos η (by linarith))
    have hs : Real.sqrt (η * h η) < 2 := by
      have h2 : Real.sqrt (η * h η) < Real.sqrt 4 :=
        Real.sqrt_lt_sqrt hηh.le (hM η hη)
      rwa [show (4:ℝ) = 2 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)] at h2
    unfold reconIntegrand
    apply one_div_le_one_div_of_le (by positivity)
    linarith
  have hev : ∀ᶠ ξ in atTop,
      reconRadius h M + (ξ - M) / 4 ≤ reconRadius h ξ := by
    filter_upwards [eventually_ge_atTop M] with ξ hξ
    have hIM := reconIntegrand_intervalIntegrable hM0 hc hpos
    have hIξ := reconIntegrand_intervalIntegrable (le_trans hM0 hξ) hc hpos
    have hsub : uIcc M ξ ⊆ uIcc (0:ℝ) ξ := by
      rw [uIcc_of_le hξ, uIcc_of_le (le_trans hM0 hξ)]
      exact Icc_subset_Icc hM0 le_rfl
    have hIMξ := hIξ.mono_set hsub
    have hadd := intervalIntegral.integral_add_adjacent_intervals hIM hIMξ
    have hconst : IntervalIntegrable (fun _ : ℝ => (1/4 : ℝ)) volume M ξ :=
      intervalIntegrable_const
    have hmono := intervalIntegral.integral_mono_on hξ hconst hIMξ
      (fun η hη => hbound η hη.1)
    rw [intervalIntegral.integral_const] at hmono
    simp only [smul_eq_mul] at hmono
    show reconRadius h M + (ξ - M) / 4 ≤ reconRadius h ξ
    unfold reconRadius
    rw [← hadd]
    linarith
  have hlin : Tendsto (fun ξ : ℝ => reconRadius h M + (ξ - M) / 4) atTop atTop := by
    apply tendsto_atTop_add_const_left
    apply Tendsto.atTop_div_const (by norm_num : (0:ℝ) < 4)
    simpa [sub_eq_add_neg] using tendsto_atTop_add_const_right atTop (-M) tendsto_id
  exact tendsto_atTop_mono' _ hev hlin

/-- Every nonnegative radius is attained. -/
lemma reconRadius_surjOn (hc : ContinuousOn h (Ici 0))
    (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (htail : Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1))
    {r : ℝ} (hr : 0 ≤ r) :
    ∃ ξ ∈ Ici (0:ℝ), reconRadius h ξ = r := by
  have hX : ∀ᶠ ξ in atTop, r ≤ reconRadius h ξ ∧ (0:ℝ) ≤ ξ :=
    ((reconRadius_tendsto_atTop hc hpos htail).eventually_ge_atTop r).and
      (eventually_ge_atTop 0)
  obtain ⟨X, hrX, hX0⟩ := hX.exists
  have hsub := intermediate_value_Icc hX0
    ((reconRadius_continuousOn hc hpos).mono Icc_subset_Ici_self)
  have hmem : r ∈ Icc (reconRadius h 0) (reconRadius h X) := by
    rw [reconRadius_zero]
    exact ⟨hr, hrX⟩
  obtain ⟨ξ, hξmem, hξeq⟩ := hsub hmem
  exact ⟨ξ, hξmem.1, hξeq⟩

/-- The inverse of the arclength radius: `ξ` as a function of `r`. -/
noncomputable def reconInv (h : ℝ → ℝ) : ℝ → ℝ :=
  Function.invFunOn (reconRadius h) (Ici 0)

lemma reconRadius_reconInv (hc : ContinuousOn h (Ici 0))
    (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (htail : Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1))
    {r : ℝ} (hr : 0 ≤ r) :
    reconRadius h (reconInv h r) = r :=
  Function.invFunOn_eq (reconRadius_surjOn hc hpos htail hr)

lemma reconInv_nonneg (hc : ContinuousOn h (Ici 0))
    (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (htail : Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1))
    {r : ℝ} (hr : 0 ≤ r) :
    0 ≤ reconInv h r :=
  Function.invFunOn_mem (reconRadius_surjOn hc hpos htail hr)

lemma reconInv_reconRadius (hc : ContinuousOn h (Ici 0))
    (hpos : ∀ η, 0 ≤ η → 0 < h η) {ξ : ℝ} (hξ : 0 ≤ ξ) :
    reconInv h (reconRadius h ξ) = ξ :=
  ((reconRadius_strictMonoOn hc hpos).injOn).leftInvOn_invFunOn hξ

lemma reconInv_pos (hc : ContinuousOn h (Ici 0))
    (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (htail : Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1))
    {r : ℝ} (hr : 0 < r) :
    0 < reconInv h r := by
  rcases eq_or_lt_of_le (reconInv_nonneg hc hpos htail hr.le) with heq | hlt
  · exfalso
    have hval := reconRadius_reconInv hc hpos htail hr.le
    rw [← heq, reconRadius_zero] at hval
    exact absurd hval.symm (ne_of_gt hr)
  · exact hlt

lemma reconInv_strictMonoOn (hc : ContinuousOn h (Ici 0))
    (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (htail : Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1)) :
    StrictMonoOn (reconInv h) (Ici 0) := by
  intro r1 h1 r2 h2 h12
  have hm1 := reconInv_nonneg hc hpos htail (mem_Ici.mp h1)
  have hm2 := reconInv_nonneg hc hpos htail (mem_Ici.mp h2)
  rw [← (reconRadius_strictMonoOn hc hpos).lt_iff_lt hm1 hm2,
    reconRadius_reconInv hc hpos htail (mem_Ici.mp h1),
    reconRadius_reconInv hc hpos htail (mem_Ici.mp h2)]
  exact h12

lemma reconInv_image (hc : ContinuousOn h (Ici 0))
    (hpos : ∀ η, 0 ≤ η → 0 < h η) :
    Ici (0:ℝ) ⊆ reconInv h '' Ici 0 := fun ξ hξ =>
  ⟨reconRadius h ξ, reconRadius_nonneg hc hpos hξ,
    reconInv_reconRadius hc hpos hξ⟩

/-- Continuity of the inverse away from the tip: a strictly monotone map whose
image fills a neighbourhood is continuous. -/
lemma reconInv_continuousAt (hc : ContinuousOn h (Ici 0))
    (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (htail : Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1))
    {r : ℝ} (hr : 0 < r) :
    ContinuousAt (reconInv h) r := by
  refine (reconInv_strictMonoOn hc hpos htail).continuousAt_of_image_mem_nhds
    (Ici_mem_nhds hr) ?_
  exact mem_of_superset (Ici_mem_nhds (reconInv_pos hc hpos htail hr))
    (reconInv_image hc hpos)

/-- **The derivative of the inverse**: `Ξ'(r) = 2·√(ξ·h ξ)` at `ξ = Ξ(r)` —
exactly the `Xd` of the converse reduction, with `Xd² = 4ξh` by `sq_sqrt`. -/
lemma reconInv_hasDerivAt (hc : ContinuousOn h (Ici 0))
    (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (htail : Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1))
    {r : ℝ} (hr : 0 < r) :
    HasDerivAt (reconInv h)
      (2 * Real.sqrt (reconInv h r * h (reconInv h r))) r := by
  have hξpos := reconInv_pos hc hpos htail hr
  have hf := reconRadius_hasDerivAt hc hpos hξpos
  have hne : reconIntegrand h (reconInv h r) ≠ 0 :=
    ne_of_gt (reconIntegrand_pos hξpos (hpos _ hξpos.le))
  have hfg : ∀ᶠ y in nhds r, reconRadius h (reconInv h y) = y := by
    filter_upwards [Ioi_mem_nhds hr] with y hy
    exact reconRadius_reconInv hc hpos htail (le_of_lt hy)
  have hD := HasDerivAt.of_local_left_inverse
    (reconInv_continuousAt hc hpos htail hr) hf hne hfg
  have hval : (reconIntegrand h (reconInv h r))⁻¹
      = 2 * Real.sqrt (reconInv h r * h (reconInv h r)) := by
    unfold reconIntegrand
    rw [one_div, inv_inv]
  rwa [hval] at hD

end BryantVerification
