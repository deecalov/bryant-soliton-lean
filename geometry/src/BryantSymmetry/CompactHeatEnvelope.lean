import BryantSymmetry.HeatSourceSchwartz

noncomputable section
open MeasureTheory Real Set
open scoped ContDiff
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]

theorem compactHeatSource_hasCompactSupport (f : ℝ × V → ℝ) (hf : ContDiff ℝ ∞ f)
    (hc : HasCompactSupport f) :
    HasCompactSupport (compactHeatSource f hf hc : WithLp 2 (ℝ × V) → ℂ) := by
  have hh := hc.comp_homeomorph (WithLp.homeomorphProd 2 ℝ V)
  have he : f ∘ (WithLp.homeomorphProd 2 ℝ V)=
      (fun z : WithLp 2 (ℝ × V) => f z.ofLp) := by funext z; rfl
  rw [he] at hh
  have hh' := hh.comp_left (map_zero Complex.ofRealCLM)
  have he' : Complex.ofRealCLM ∘ (fun z : WithLp 2 (ℝ × V) => f z.ofLp)=
      (compactHeatSource f hf hc : WithLp 2 (ℝ × V) → ℂ) := by funext z; rfl
  rw [he'] at hh'
  exact hh'

theorem spaceSecondSchwartz_hasCompactSupport (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ)
    (hc : HasCompactSupport (f : WithLp 2 (ℝ × V) → ℂ)) (v w : V) :
    HasCompactSupport (spaceSecondSchwartz v w f : WithLp 2 (ℝ × V) → ℂ) := by
  have hh : IsCompact (tsupport (f : WithLp 2 (ℝ × V) → ℂ)) := hc
  apply hh.of_isClosed_subset (isClosed_tsupport _)
  exact (SchwartzMap.tsupport_lineDerivOp_subset (heatSpaceDirection v) _).trans
    (SchwartzMap.tsupport_lineDerivOp_subset (heatSpaceDirection w) _)

/-- Compact sources have an integrable envelope in time, uniform over all
spatial points. It will dominate the undamped heat-potential slices. -/
theorem compact_schwartz_temporal_envelope
    (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ)
    (hc : HasCompactSupport (f : WithLp 2 (ℝ × V) → ℂ)) :
    ∃ b : ℝ → ℝ, Integrable b ∧ (∀ s, 0≤b s) ∧
      (∀ (s : ℝ) (y : V), ‖f (WithLp.toLp 2 (s,y))‖≤b s) := by
  have hcompact : IsCompact (tsupport (f : WithLp 2 (ℝ × V) → ℂ)) := hc
  have htime : Continuous (fun z : WithLp 2 (ℝ × V) => ‖z.fst‖) := by fun_prop
  obtain ⟨R,hR⟩ := hcompact.bddAbove_image htime.continuousOn
  obtain ⟨B,hB⟩ := f.continuous.bounded_above_of_compact_support hc
  have hB0 : 0≤B := (norm_nonneg (f 0)).trans (hB 0)
  let T := max R 0+1
  let b : ℝ → ℝ := (Icc (-T) T).indicator (fun _ => B)
  have hbint : Integrable b := by
    exact (integrableOn_const (μ := (volume : Measure ℝ)) (s := Icc (-T) T)
      (C := B) isCompact_Icc.measure_lt_top.ne).integrable_indicator measurableSet_Icc
  refine ⟨b,hbint,?_,?_⟩
  · intro s
    by_cases hs : s ∈ Icc (-T) T
    · simpa only [b,indicator_of_mem hs] using hB0
    · simp only [b,indicator_of_notMem hs,le_refl]
  · intro s y
    by_cases hs : s ∈ Icc (-T) T
    · simpa only [b,indicator_of_mem hs] using hB (WithLp.toLp 2 (s,y))
    · have hz : f (WithLp.toLp 2 (s,y))=0 := by
        by_contra hn
        have hmem : WithLp.toLp 2 (s,y) ∈ tsupport (f : WithLp 2 (ℝ × V) → ℂ) :=
          subset_tsupport f hn
        have hh := hR (mem_image_of_mem (fun z : WithLp 2 (ℝ × V) => ‖z.fst‖) hmem)
        simp only [WithLp.toLp_fst,Real.norm_eq_abs] at hh
        have hab : |s|≤T := by dsimp [T]; linarith [le_max_left R 0]
        exact hs (abs_le.mp hab)
      simp only [b,indicator_of_notMem hs,hz,norm_zero,le_refl]

end BryantVerification.ParabolicLp
