import BryantVerification.GlobalPhysicalContinuation

/-!
# The exact scalar solution consumed by the certified chain

`scalarTipChain` needs one exact physical solution reaching the singular tip:
continuous up to `ξ = 0`, equal to `1` there, differentiable with physical
signs and `I = 1` on the open ray.  The global phase construction supplies
everything except the tip itself, where its curve is not defined; the
normalized analytic germ supplies the tip.

This module glues the two.  The seam is not arbitrary: the global curve is
pinned to the germ at its own starting point `δ` and agrees with it on a
whole interval `[δ, ρ]`, so the glued height is *equal to the germ* on
`[0, ρ]` and equal to the global curve on `[δ, ∞)`.  The two descriptions
overlap, which is what makes the derivative available at the seam without a
separate argument.

Because the glued solution coincides with the global curve near infinity, it
inherits the first-order tail package: `h → 0`, `ξ p → 0`, `ξ h → 1`.  So a
single scalar function carries both the tip normalization and the asymptotic
behaviour, and the certified chain can be applied to it on `[0, 400]`.
-/

namespace BryantVerification

open Set Filter Topology

/-- **An exact physical scalar solution from the exact tip to infinity.**

The height starts at the exact tip value `1`, the slope starts at the exact
normalized Taylor coefficient, and the pair coincides with the normalized
analytic germ near the origin.  The height is continuous on the closed ray,
has ordinary derivative `p` at every positive coordinate, carries the
physical signs and unit first integral there, and has the standard cigar
tail. -/
theorem exists_normalizedTip_scalar_solution
    {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    ∃ h p : ℝ → ℝ,
      h 0 = 1 ∧
      p 0 = normalizedTipSlope n ∧
      HasDerivAt h (normalizedTipSlope n) 0 ∧
      (∃ δ > 0, ∀ t ∈ Icc (0 : ℝ) δ,
        h t = tipAnalyticSolution n (normalizedTipSlope n) t) ∧
      ContinuousOn h (Ici (0 : ℝ)) ∧
      (∀ t, 0 < t → HasDerivAt h (p t) t) ∧
      (∀ t, 0 < t → ∃ q : ℝ, HasDerivAt p q t ∧
        familyResidual n t (h t) (p t) q = 0) ∧
      (∀ t, 0 < t → 0 < h t ∧ p t ≤ 0 ∧
        bryantFirstIntegral n t (h t) (p t) = 1) ∧
      Tendsto h atTop (nhds 0) ∧
      Tendsto (fun ξ => ξ * p ξ) atTop (nhds 0) ∧
      Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1) := by
  classical
  obtain ⟨δ, hδ, α, hαδ, ⟨ρ, hδρ, hagree⟩, htime, hphysα, hexactα,
      hgermBelow, htail⟩ :=
    exists_normalizedTip_exact_physical_with_tail hn3 hn6
  obtain ⟨htail0, htail1, htail2, -⟩ := htail
  set a : ℝ := normalizedTipSlope n with ha
  set g : ℝ → ℝ := tipAnalyticSolution n a with hg
  set g1 : ℝ → ℝ := tipAnalyticSolutionD1 n a with hg1
  set H : ℝ → ℝ := fun t => if t < δ then g t else (α t).2.1 with hH
  set P : ℝ → ℝ := fun t => if t < δ then g1 t else (α t).2.2 with hP
  -- A germ-agreement radius that also stays inside the germ's own domain.
  set ρ' : ℝ := min ρ (3 * δ / 2) with hρ'def
  have hδρ' : δ < ρ' := lt_min hδρ (by linarith)
  have hρ'ρ : ρ' ≤ ρ := min_le_left _ _
  have hρ2δ : ρ' < 2 * δ :=
    lt_of_le_of_lt (min_le_right _ _) (by linarith)
  -- The germ is differentiable up to twice the seam.
  have hgDeriv : ∀ t, 0 ≤ t → t < 2 * δ → HasDerivAt g (g1 t) t := by
    intro t ht0 ht
    rcases eq_or_lt_of_le ht0 with h0 | h0
    · rw [← h0, hg, hg1]
      exact tipAnalyticSolution_hasDerivAt hn3 hn6 (by simp)
    · exact (hgermBelow t ⟨h0, ht⟩).2.2.2.1
  -- The glued height agrees with the germ on `[0, ρ']`.
  have hHg : ∀ t, 0 ≤ t → t ≤ ρ' → H t = g t := by
    intro t _ htρ
    by_cases hcase : t < δ
    · simp [hH, hcase]
    · have hδt : δ ≤ t := not_lt.mp hcase
      have := hagree ⟨hδt, le_trans htρ hρ'ρ⟩
      rw [hH]
      simp only [hcase, ite_false]
      rw [this, hg, ha]
      rfl
  have hPg : ∀ t, 0 ≤ t → t ≤ ρ' → P t = g1 t := by
    intro t _ htρ
    by_cases hcase : t < δ
    · simp [hP, hcase]
    · have hδt : δ ≤ t := not_lt.mp hcase
      have := hagree ⟨hδt, le_trans htρ hρ'ρ⟩
      rw [hP]
      simp only [hcase, ite_false]
      rw [this, hg1, ha]
      rfl
  -- Past the seam the glued data are the global curve.
  have hHα : ∀ t, δ ≤ t → H t = (α t).2.1 := by
    intro t ht
    simp [hH, not_lt.mpr ht]
  have hPα : ∀ t, δ ≤ t → P t = (α t).2.2 := by
    intro t ht
    simp [hP, not_lt.mpr ht]
  refine ⟨H, P, ?_, ?_, ?_, ⟨δ, hδ, ?_⟩, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · -- Exact tip value.
    rw [hHg 0 le_rfl (le_trans hδ.le hδρ'.le), hg]
    exact tipAnalyticSolution_zero n a
  · -- Exact normalized slope value at the tip.
    simpa [hg1, ha, tipAnalyticSolutionD1_zero] using
      (hPg 0 le_rfl (le_trans hδ.le hδρ'.le))
  · -- Ordinary derivative at the tip; the `if` agrees with the germ on a
    -- full neighbourhood, including the negative side.
    have hg0 : HasDerivAt g a 0 := by
      rw [hg]
      simpa only [tipAnalyticSolutionD1_zero] using
        (tipAnalyticSolution_hasDerivAt (n := n) (a := a) (ξ := 0)
          hn3 hn6 (by norm_num))
    have hnear0 : H =ᶠ[𝓝 (0 : ℝ)] g := by
      filter_upwards [Iio_mem_nhds hδ] with s hs
      have hslt : s < δ := hs
      rw [hH]
      simp only [hslt, ite_true]
    have hH0 : HasDerivAt H a 0 :=
      hg0.congr_of_eventuallyEq hnear0
    simpa [ha] using hH0
  · -- Identification with the normalized analytic germ near the tip.
    intro t ht
    rw [hHg t ht.1 (le_trans ht.2 hδρ'.le), hg, ha]
  · -- Continuity on the closed ray, split at `ρ`.
    have hsplit : Ici (0 : ℝ) = Icc 0 ρ' ∪ Ici ρ' :=
      (Icc_union_Ici_eq_Ici (le_trans hδ.le hδρ'.le)).symm
    rw [hsplit]
    refine ContinuousOn.union_of_isClosed ?_ ?_ isClosed_Icc isClosed_Ici
    · refine ContinuousOn.congr (f := g) ?_ (fun t ht => hHg t ht.1 ht.2)
      intro t ht
      exact ((hgDeriv t ht.1 (lt_of_le_of_lt ht.2 hρ2δ)).continuousAt).continuousWithinAt
    · intro t ht
      have htδ : δ < t := lt_of_lt_of_le hδρ' ht
      have hnear : H =ᶠ[𝓝 t] fun s => (α s).2.1 := by
        filter_upwards [Ioi_mem_nhds htδ] with s hs
        exact hHα s hs.le
      have hcont : ContinuousAt (fun s => (α s).2.1) t := by
        exact ((hexactα t htδ).continuousAt.snd).fst
      exact ((hcont.congr hnear.symm)).continuousWithinAt
  · -- Ordinary derivative at every positive coordinate.
    intro t htpos
    rcases lt_or_ge t ρ' with hlt | hge
    · have hd : HasDerivAt g (g1 t) t :=
        hgDeriv t htpos.le (lt_trans hlt hρ2δ)
      have hnear : H =ᶠ[𝓝 t] g := by
        filter_upwards [Ioi_mem_nhds htpos, Iio_mem_nhds hlt] with s hs0 hsρ
        exact hHg s hs0.le hsρ.le
      rw [hPg t htpos.le hlt.le]
      exact hd.congr_of_eventuallyEq hnear
    · have htδ : δ < t := lt_of_lt_of_le hδρ' hge
      have hd := (hexactα t htδ).hasFDerivAt.snd.fst.hasDerivAt
      have hdh : HasDerivAt (fun s => (α s).2.1) ((α t).2.2) t := by
        simpa [bryantVectorField] using hd
      have hnear : H =ᶠ[𝓝 t] fun s => (α s).2.1 := by
        filter_upwards [Ioi_mem_nhds htδ] with s hs
        exact hHα s hs.le
      rw [hPα t htδ.le]
      exact hdh.congr_of_eventuallyEq hnear
  · -- The slope is differentiable and the pair solves the second-order
    -- Bryant equation at every positive coordinate.
    intro t htpos
    rcases lt_or_ge t ρ' with hlt | hge
    · refine ⟨tipAnalyticSolutionD2 n a t, ?_, ?_⟩
      · have hd : HasDerivAt g1 (tipAnalyticSolutionD2 n a t) t :=
          (hgermBelow t ⟨htpos, lt_trans hlt hρ2δ⟩).2.2.2.2.1
        have hnear : P =ᶠ[𝓝 t] g1 := by
          filter_upwards [Ioi_mem_nhds htpos, Iio_mem_nhds hlt] with s hs0 hsρ
          exact hPg s hs0.le hsρ.le
        exact hd.congr_of_eventuallyEq hnear
      · have hres := (hgermBelow t ⟨htpos, lt_trans hlt hρ2δ⟩).2.2.2.2.2
        rw [hHg t htpos.le hlt.le, hPg t htpos.le hlt.le]
        exact hres
    · have htδ : δ < t := lt_of_lt_of_le hδρ' hge
      refine ⟨(bryantVectorField n (α t)).2.2, ?_, ?_⟩
      · have hd := (hexactα t htδ).hasFDerivAt.snd.snd.hasDerivAt
        have hdp : HasDerivAt (fun s => (α s).2.2)
            ((bryantVectorField n (α t)).2.2) t := by simpa using hd
        have hnear : P =ᶠ[𝓝 t] fun s => (α s).2.2 := by
          filter_upwards [Ioi_mem_nhds htδ] with s hs
          exact hPα s hs.le
        exact hdp.congr_of_eventuallyEq hnear
      · have h1 : (α t).1 = t := htime t htδ.le
        have hres := bryantVectorField_residual n (α t)
          (by rw [h1]; exact ne_of_gt htpos)
          (ne_of_gt (hphysα t htδ.le).1)
        rw [h1] at hres
        rw [hHα t htδ.le, hPα t htδ.le]
        exact hres
  · -- Physical signs and the unit first integral.
    intro t htpos
    rcases lt_or_ge t δ with hlt | hge
    · obtain ⟨hht, hpt, hIt, -⟩ :=
        hgermBelow t ⟨htpos, by linarith⟩
      rw [hHg t htpos.le (le_trans hlt.le hδρ'.le),
        hPg t htpos.le (le_trans hlt.le hδρ'.le)]
      exact ⟨hht, hpt.le, hIt⟩
    · obtain ⟨hht, -, hpt, hIt⟩ := hphysα t hge
      rw [hHα t hge, hPα t hge]
      exact ⟨hht, hpt, hIt⟩
  · -- The three tail limits, transported across the seam.
    refine htail0.congr' ?_
    filter_upwards [Ioi_mem_atTop δ] with s hs
    exact (hHα s hs.le).symm
  · refine htail1.congr' ?_
    filter_upwards [Ioi_mem_atTop δ] with s hs
    rw [hPα s hs.le]
  · refine htail2.congr' ?_
    filter_upwards [Ioi_mem_atTop δ] with s hs
    rw [hHα s hs.le]

end BryantVerification
