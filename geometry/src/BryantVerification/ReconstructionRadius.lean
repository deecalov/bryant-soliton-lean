import BryantVerification.ConverseReduction

/-!
# The arclength radius of the reconstructed profile

The first brick of the profile reconstruction: the arclength radius

`r(ξ) = ∫₀^ξ dη / (2·√(η·h η))`

as a function of the scalar variable `ξ`, for a profile `h` that is continuous
on `[0, ∞)` and positive.  The integral is improper at `0` — the integrand
behaves like `1/(2√η)` — and the comparison against `η^(-1/2)` runs through a
positive lower bound of `h` on the compact initial segment.

Delivered here: interval integrability through the singularity, the value `0`
at `0`, the fundamental-theorem derivative `1/(2√(ξ·h ξ))` at every `ξ > 0`,
strict monotonicity on `[0, ∞)`, and the two-sided junk-value-free bound
`r(ξ) ≤ √ξ/√c`, which gives continuity at the tip.
-/

namespace BryantVerification

open Set MeasureTheory intervalIntegral

/-- The integrand of the arclength radius. -/
noncomputable def reconIntegrand (h : ℝ → ℝ) (η : ℝ) : ℝ :=
  1 / (2 * Real.sqrt (η * h η))

/-- The arclength radius. -/
noncomputable def reconRadius (h : ℝ → ℝ) (ξ : ℝ) : ℝ :=
  ∫ η in (0:ℝ)..ξ, reconIntegrand h η

variable {h : ℝ → ℝ}

lemma reconIntegrand_nonneg (η : ℝ) : 0 ≤ reconIntegrand h η := by
  unfold reconIntegrand
  positivity

lemma reconIntegrand_pos {η : ℝ} (hη : 0 < η) (hh : 0 < h η) :
    0 < reconIntegrand h η := by
  unfold reconIntegrand
  positivity

/-- A positive profile has a positive lower bound on a compact segment. -/
lemma exists_profile_lower_bound {ξ : ℝ} (hξ : 0 ≤ ξ)
    (hc : ContinuousOn h (Icc 0 ξ)) (hpos : ∀ η ∈ Icc (0:ℝ) ξ, 0 < h η) :
    ∃ c, 0 < c ∧ ∀ η ∈ Icc (0:ℝ) ξ, c ≤ h η := by
  obtain ⟨η₀, hη₀, hmin⟩ := isCompact_Icc.exists_isMinOn
    ⟨0, left_mem_Icc.mpr hξ⟩ hc
  exact ⟨h η₀, hpos η₀ hη₀, fun η hη => hmin hη⟩

lemma reconIntegrand_continuousAt (hc : ContinuousOn h (Ici 0))
    (hpos : ∀ η, 0 ≤ η → 0 < h η) {η : ℝ} (hη : 0 < η) :
    ContinuousAt (reconIntegrand h) η := by
  have hhca : ContinuousAt h η := hc.continuousAt (Ici_mem_nhds hη)
  have hm : ContinuousAt (fun t => t * h t) η := continuousAt_id.mul hhca
  have hs : ContinuousAt (fun t => Real.sqrt (t * h t)) η :=
    Real.continuous_sqrt.continuousAt.comp hm
  have hne : 2 * Real.sqrt (η * h η) ≠ 0 := by
    have := hpos η hη.le
    positivity
  exact continuousAt_const.div (continuousAt_const.mul hs) hne

/-- The comparison against the integrable power. -/
lemma reconIntegrand_le {c η : ℝ} (hη : 0 < η) (hc0 : 0 < c)
    (hcle : c ≤ h η) :
    reconIntegrand h η ≤ 1 / (2 * Real.sqrt c) * η ^ (-(1/2) : ℝ) := by
  have hsc : 0 < Real.sqrt c := Real.sqrt_pos.mpr hc0
  have hsη : 0 < Real.sqrt η := Real.sqrt_pos.mpr hη
  have h1 : Real.sqrt (η * c) ≤ Real.sqrt (η * h η) :=
    Real.sqrt_le_sqrt (by nlinarith)
  have h2 : (0:ℝ) < Real.sqrt (η * c) := Real.sqrt_pos.mpr (by positivity)
  have hstep : reconIntegrand h η ≤ 1 / (2 * Real.sqrt (η * c)) := by
    unfold reconIntegrand
    apply one_div_le_one_div_of_le (by positivity)
    linarith
  calc reconIntegrand h η ≤ 1 / (2 * Real.sqrt (η * c)) := hstep
    _ = 1 / (2 * Real.sqrt c) * η ^ (-(1/2) : ℝ) := by
        rw [Real.sqrt_mul hη.le, Real.rpow_neg hη.le, ← Real.sqrt_eq_rpow]
        field_simp

/-- **Interval integrability through the tip singularity.** -/
lemma reconIntegrand_intervalIntegrable {ξ : ℝ} (hξ : 0 ≤ ξ)
    (hc : ContinuousOn h (Ici 0)) (hpos : ∀ η, 0 ≤ η → 0 < h η) :
    IntervalIntegrable (reconIntegrand h) volume 0 ξ := by
  obtain ⟨c, hc0, hcle⟩ := exists_profile_lower_bound hξ
    (hc.mono (Icc_subset_Ici_self)) (fun η hη => hpos η hη.1)
  have hg : IntervalIntegrable
      (fun η : ℝ => 1 / (2 * Real.sqrt c) * η ^ (-(1/2) : ℝ)) volume 0 ξ :=
    (intervalIntegrable_rpow' (by norm_num)).const_mul _
  have hmeas : AEStronglyMeasurable (reconIntegrand h)
      (volume.restrict (Ioc 0 ξ)) := by
    have hcont : ContinuousOn (reconIntegrand h) (Ioc 0 ξ) := fun η hη =>
      (reconIntegrand_continuousAt hc hpos hη.1).continuousWithinAt
    exact hcont.aestronglyMeasurable measurableSet_Ioc
  rw [intervalIntegrable_iff, uIoc_of_le hξ] at hg ⊢
  refine MeasureTheory.Integrable.mono hg hmeas ?_
  refine (ae_restrict_iff' measurableSet_Ioc).mpr (Filter.Eventually.of_forall
    fun η hη => ?_)
  have hb := reconIntegrand_le hη.1 hc0 (hcle η (Ioc_subset_Icc_self hη))
  have h1 : (0:ℝ) ≤ reconIntegrand h η := reconIntegrand_nonneg η
  have h2 : (0:ℝ) ≤ 1 / (2 * Real.sqrt c) * η ^ (-(1/2) : ℝ) := by
    have := Real.rpow_nonneg hη.1.le (-(1/2) : ℝ)
    positivity
  rw [Real.norm_of_nonneg h1, Real.norm_of_nonneg h2]
  exact hb

lemma reconRadius_zero : reconRadius h 0 = 0 :=
  intervalIntegral.integral_same

/-- **The fundamental-theorem derivative** at every positive radius. -/
lemma reconRadius_hasDerivAt (hc : ContinuousOn h (Ici 0))
    (hpos : ∀ η, 0 ≤ η → 0 < h η) {ξ₀ : ℝ} (hξ₀ : 0 < ξ₀) :
    HasDerivAt (reconRadius h) (reconIntegrand h ξ₀) ξ₀ := by
  have hint := reconIntegrand_intervalIntegrable hξ₀.le hc hpos
  have hca := reconIntegrand_continuousAt hc hpos hξ₀
  have hmeas : StronglyMeasurableAtFilter (reconIntegrand h) (nhds ξ₀) volume :=
    ContinuousAt.stronglyMeasurableAtFilter isOpen_Ioi
      (fun η hη => reconIntegrand_continuousAt hc hpos hη) ξ₀ hξ₀
  exact intervalIntegral.integral_hasDerivAt_right hint hmeas hca

/-- **Strict monotonicity on the closed ray.** -/
lemma reconRadius_strictMonoOn (hc : ContinuousOn h (Ici 0))
    (hpos : ∀ η, 0 ≤ η → 0 < h η) :
    StrictMonoOn (reconRadius h) (Ici 0) := by
  intro a ha b hb hab
  have hIa := reconIntegrand_intervalIntegrable ha hc hpos
  have hIb := reconIntegrand_intervalIntegrable (le_trans ha hab.le) hc hpos
  have hsub : uIcc a b ⊆ uIcc (0:ℝ) b := by
    rw [uIcc_of_le hab.le, uIcc_of_le (le_trans ha hab.le)]
    exact Icc_subset_Icc ha le_rfl
  have hIab := hIb.mono_set hsub
  have hadd := intervalIntegral.integral_add_adjacent_intervals hIa hIab
  have hpos' : 0 < ∫ η in a..b, reconIntegrand h η :=
    intervalIntegral_pos_of_pos_on hIab
      (fun η hη => reconIntegrand_pos (lt_of_le_of_lt ha hη.1)
        (hpos η (le_trans ha hη.1.le)))
      hab
  show reconRadius h a < reconRadius h b
  unfold reconRadius
  rw [← hadd]
  linarith

lemma reconRadius_nonneg (hc : ContinuousOn h (Ici 0))
    (hpos : ∀ η, 0 ≤ η → 0 < h η) {ξ : ℝ} (hξ : 0 ≤ ξ) :
    0 ≤ reconRadius h ξ := by
  rcases eq_or_lt_of_le hξ with rfl | hξ'
  · exact le_of_eq reconRadius_zero.symm
  · have hlt := reconRadius_strictMonoOn hc hpos (le_refl (0:ℝ))
      (mem_Ici.mpr hξ'.le) hξ'
    rw [reconRadius_zero] at hlt
    exact hlt.le

/-- **The tip bound**: `r(ξ) ≤ √ξ / √c` for a lower bound `c` of the profile.
With `reconRadius_nonneg`, this gives continuity at the tip. -/
lemma reconRadius_le_sqrt {ξ c : ℝ} (hξ : 0 ≤ ξ) (hc0 : 0 < c)
    (hc : ContinuousOn h (Ici 0)) (hpos : ∀ η, 0 ≤ η → 0 < h η)
    (hcle : ∀ η ∈ Icc (0:ℝ) ξ, c ≤ h η) :
    reconRadius h ξ ≤ Real.sqrt ξ / Real.sqrt c := by
  have hf := reconIntegrand_intervalIntegrable hξ hc hpos
  have hg : IntervalIntegrable
      (fun η : ℝ => 1 / (2 * Real.sqrt c) * η ^ (-(1/2) : ℝ)) volume 0 ξ :=
    (intervalIntegrable_rpow' (by norm_num)).const_mul _
  have hsc : 0 < Real.sqrt c := Real.sqrt_pos.mpr hc0
  have hle : ∀ η ∈ Icc (0:ℝ) ξ, reconIntegrand h η
      ≤ 1 / (2 * Real.sqrt c) * η ^ (-(1/2) : ℝ) := by
    intro η hη
    rcases eq_or_lt_of_le hη.1 with rfl | hη'
    · unfold reconIntegrand
      rw [zero_mul, Real.sqrt_zero, mul_zero, div_zero,
        Real.zero_rpow (by norm_num : (-(1/2) : ℝ) ≠ 0), mul_zero]
    · exact reconIntegrand_le hη' hc0 (hcle η hη)
  have hmono := intervalIntegral.integral_mono_on hξ hf hg hle
  have hval : (∫ η in (0:ℝ)..ξ, 1 / (2 * Real.sqrt c) * η ^ (-(1/2) : ℝ))
      = Real.sqrt ξ / Real.sqrt c := by
    rw [intervalIntegral.integral_const_mul, integral_rpow (Or.inl (by norm_num))]
    rw [Real.zero_rpow (by norm_num)]
    rw [show (-(1/2) : ℝ) + 1 = 1/2 by norm_num, ← Real.sqrt_eq_rpow]
    field_simp
    ring
  calc reconRadius h ξ ≤ _ := hmono
    _ = Real.sqrt ξ / Real.sqrt c := hval

end BryantVerification
