import BryantVerification.BryantSolitonCapstone
import BryantVerification.GlobalContinuation

/-!
# Uniqueness of the verified profile on the whole ray

`NormalizedBryantProfile` certifies uniqueness of the profile on `[0, 400]`,
the interval covered by the kernel-checked cells: any continuous physical
solution of the first-integral relation with `u 0 = 1` agrees with `h` there.
Beyond the cells the Bryant equation is a regular autonomous ODE in the phase
space `(ξ, h, p)`, and two positive classical trajectories that agree at one
positive time agree afterwards (`bryantPhase_global_unique_of_positiveBoxCover`,
Grönwall on compact positive boxes).

Combining the two gives uniqueness on `[0, ∞)`: a continuous `u` with
`u 0 = 1` that solves the **second-order** equation on the positive ray and
stays physical (`0 < u`, `u' ≤ 0`, unit first integral) is the verified
profile, and its slope is `p`.  The competitor must solve the second-order
equation because the extension past `400` is phase-space uniqueness; on
`[0, 400]` the first-integral relation alone suffices, as before.  The two
pieces are joined at `ξ = 200`, where both the interval statement and the
phase statement apply.
-/

namespace BryantVerification

open Set Filter

/-- Two continuous positive phase curves over a compact interval lie in one
compact positive box. -/
lemma exists_positiveBryantBox_pair {δ R : ℝ} (hδR : δ ≤ R)
    {h₁ p₁ h₂ p₂ : ℝ → ℝ}
    (hc₁ : ContinuousOn h₁ (Icc δ R)) (hc₂ : ContinuousOn h₂ (Icc δ R))
    (hq₁ : ContinuousOn p₁ (Icc δ R)) (hq₂ : ContinuousOn p₂ (Icc δ R))
    (hpos₁ : ∀ t ∈ Icc δ R, 0 < h₁ t) (hpos₂ : ∀ t ∈ Icc δ R, 0 < h₂ t) :
    ∃ η H P, 0 < η ∧
      (∀ t ∈ Icc δ R, (t, h₁ t, p₁ t) ∈ positiveBryantBox δ R η H P) ∧
      (∀ t ∈ Icc δ R, (t, h₂ t, p₂ t) ∈ positiveBryantBox δ R η H P) := by
  have hne : (Icc δ R).Nonempty := nonempty_Icc.mpr hδR
  obtain ⟨t₁, ht₁, hmin₁⟩ := isCompact_Icc.exists_isMinOn hne hc₁
  obtain ⟨t₂, ht₂, hmin₂⟩ := isCompact_Icc.exists_isMinOn hne hc₂
  obtain ⟨s₁, -, hmax₁⟩ := isCompact_Icc.exists_isMaxOn hne hc₁
  obtain ⟨s₂, -, hmax₂⟩ := isCompact_Icc.exists_isMaxOn hne hc₂
  obtain ⟨m₁, -, hpm₁⟩ :=
    isCompact_Icc.exists_isMaxOn hne (continuous_abs.comp_continuousOn hq₁)
  obtain ⟨m₂, -, hpm₂⟩ :=
    isCompact_Icc.exists_isMaxOn hne (continuous_abs.comp_continuousOn hq₂)
  refine ⟨min (h₁ t₁) (h₂ t₂), max (h₁ s₁) (h₂ s₂), max |p₁ m₁| |p₂ m₂|,
    lt_min (hpos₁ t₁ ht₁) (hpos₂ t₂ ht₂), ?_, ?_⟩
  · intro t ht
    have hb : |p₁ t| ≤ max |p₁ m₁| |p₂ m₂| :=
      ((isMaxOn_iff.mp hpm₁) t ht).trans (le_max_left _ _)
    exact ⟨ht, ⟨(min_le_left _ _).trans ((isMinOn_iff.mp hmin₁) t ht),
      ((isMaxOn_iff.mp hmax₁) t ht).trans (le_max_left _ _)⟩,
      (abs_le.mp hb).1, (abs_le.mp hb).2⟩
  · intro t ht
    have hb : |p₂ t| ≤ max |p₁ m₁| |p₂ m₂| :=
      ((isMaxOn_iff.mp hpm₂) t ht).trans (le_max_right _ _)
    exact ⟨ht, ⟨(min_le_right _ _).trans ((isMinOn_iff.mp hmin₂) t ht),
      ((isMaxOn_iff.mp hmax₂) t ht).trans (le_max_right _ _)⟩,
      (abs_le.mp hb).1, (abs_le.mp hb).2⟩

/-- **The verified profile is the unique physical solution on the whole
ray.**  Any continuous `u` with `u 0 = 1` that solves the second-order Bryant
equation on `(0, ∞)`, stays positive with nonpositive slope `v` on the unit
first-integral level, coincides with `h` on `[0, ∞)`, and its slope `v`
coincides with `p` on `(0, ∞)`. -/
theorem NormalizedBryantProfile.unique_on_Ici {n : ℝ} {h p : ℝ → ℝ}
    (hprof : NormalizedBryantProfile n h p) {u v : ℝ → ℝ}
    (huc : ContinuousOn u (Ici 0))
    (hud : ∀ ξ, 0 < ξ → HasDerivAt u (v ξ) ξ)
    (huq : ∀ ξ, 0 < ξ → ∃ q : ℝ, HasDerivAt v q ξ ∧ familyResidual n ξ (u ξ) (v ξ) q = 0)
    (huphys : ∀ ξ, 0 < ξ → 0 < u ξ ∧ v ξ ≤ 0 ∧ bryantFirstIntegral n ξ (u ξ) (v ξ) = 1)
    (hu0 : u 0 = 1) :
    (∀ ξ, 0 ≤ ξ → u ξ = h ξ) ∧ (∀ ξ, 0 < ξ → v ξ = p ξ) := by
  obtain ⟨-, -, -, -, -, hpd, hqex, hsign, -, -, -, huniq, -, -⟩ := hprof
  -- the certified interval
  have h400 := huniq u v (huc.mono Icc_subset_Ici_self)
    (fun ξ hξ => (hud ξ hξ.1).hasDerivWithinAt) (fun ξ hξ => huphys ξ hξ.1) hu0
  -- both profiles are phase trajectories past `200`
  have hf : ∀ t, (200 : ℝ) ≤ t →
      HasDerivAt (fun s => (s, h s, p s)) (bryantVectorField n (t, h t, p t)) t := by
    intro t ht
    have htpos : (0 : ℝ) < t := by linarith
    obtain ⟨q, hq, hres⟩ := hqex t htpos
    exact scalarBryantSolution_hasDerivAt_phase (h₂ := fun _ => q) (ne_of_gt htpos)
      (ne_of_gt (hsign t htpos).1) (hpd t htpos) hq hres
  have hg : ∀ t, (200 : ℝ) ≤ t →
      HasDerivAt (fun s => (s, u s, v s)) (bryantVectorField n (t, u t, v t)) t := by
    intro t ht
    have htpos : (0 : ℝ) < t := by linarith
    obtain ⟨q, hq, hres⟩ := huq t htpos
    exact scalarBryantSolution_hasDerivAt_phase (h₂ := fun _ => q) (ne_of_gt htpos)
      (ne_of_gt (huphys t htpos).1) (hud t htpos) hq hres
  -- a compact positive box on every finite horizon
  have hcover : ∀ R, (200 : ℝ) ≤ R → ∃ η H P, 0 < η ∧
      (∀ t ∈ Icc (200 : ℝ) R, (t, h t, p t) ∈ positiveBryantBox 200 R η H P) ∧
      (∀ t ∈ Icc (200 : ℝ) R, (t, u t, v t) ∈ positiveBryantBox 200 R η H P) := by
    intro R hR
    have hpos_of_mem : ∀ t ∈ Icc (200 : ℝ) R, (0 : ℝ) < t := fun t ht => by
      linarith [ht.1]
    refine exists_positiveBryantBox_pair hR ?_ ?_ ?_ ?_ ?_ ?_
    · exact fun t ht => (hpd t (hpos_of_mem t ht)).continuousAt.continuousWithinAt
    · exact fun t ht => (hud t (hpos_of_mem t ht)).continuousAt.continuousWithinAt
    · exact fun t ht =>
        (hqex t (hpos_of_mem t ht)).choose_spec.1.continuousAt.continuousWithinAt
    · exact fun t ht =>
        (huq t (hpos_of_mem t ht)).choose_spec.1.continuousAt.continuousWithinAt
    · exact fun t ht => (hsign t (hpos_of_mem t ht)).1
    · exact fun t ht => (huphys t (hpos_of_mem t ht)).1
  -- the trajectories agree at `200`
  have h200 : (200 : ℝ) ∈ Icc (0 : ℝ) 400 := ⟨by norm_num, by norm_num⟩
  have h200' : (200 : ℝ) ∈ Ioo (0 : ℝ) 400 := ⟨by norm_num, by norm_num⟩
  have heq : ((200 : ℝ), h 200, p 200) = ((200 : ℝ), u 200, v 200) := by
    rw [h400.1 200 h200, h400.2 200 h200']
  have hglob := bryantPhase_global_unique_of_positiveBoxCover (n := n)
    (by norm_num : (0 : ℝ) < 200) hf hg hcover heq
  refine ⟨fun ξ hξ => ?_, fun ξ hξ => ?_⟩
  · by_cases hle : ξ ≤ 400
    · exact h400.1 ξ ⟨hξ, hle⟩
    · have h2 : (200 : ℝ) ≤ ξ := by linarith
      exact (congrArg (fun z : BryantPhaseSpace => z.2.1) (hglob ξ h2)).symm
  · by_cases hlt : ξ < 400
    · exact h400.2 ξ ⟨hξ, hlt⟩
    · have h2 : (200 : ℝ) ≤ ξ := by linarith
      exact (congrArg (fun z : BryantPhaseSpace => z.2.2) (hglob ξ h2)).symm

end BryantVerification
