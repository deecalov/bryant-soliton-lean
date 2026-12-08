import BryantVerification.ScalarTipChain

/-!
# The shadowed solution is the only one

`scalarTipChain` produces *a* solution enclosed by the certified tube.  This
module shows there is no other: any exact physical solution on the unit
first-integral level that starts at the exact tip height `1` coincides with
it on the whole certified range.

No extra hypothesis is needed for that.  The chain's own hypotheses are
just physicality and the tip value, so `scalarTipChain` applies to any
competitor as well, and therefore places it inside the same
bootstrap-expanded box.  There the certified endpoint contraction is a
one-sided Lipschitz condition with a *negative* constant, so the squared
difference of two solutions obeys a Grönwall bound with zero defect and
zero initial energy — that is, it vanishes.

The singular starting cell uses the same limiting device as the shadowing
estimate: the classical bound on prefixes `[s, c] ⊂ (0, ξ₁]` is transported
to the closed cell by letting `s → 0⁺`, which is legitimate because the two
solutions agree exactly at the tip.
-/

namespace BryantVerification

open Set

/-! ## One away-tip cell -/

/-- Two physical solutions inside the expanded box of one certified cell
coincide as soon as they agree at its left endpoint. -/
theorem scalarCellUnique
    {n : ℚ} {cell : InvariantTubeRecurrenceCellQ}
    (hn3 : (3 : ℝ) ≤ (n : ℝ)) (hlam : (0 : ℝ) < (cell.contraction : ℝ))
    (hxi : (0 : ℝ) < (cell.xiLower : ℝ))
    (hcontraction : ∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      ∀ y₁ ∈ Icc (cell.expandedHLower : ℝ) (cell.expandedHUpper : ℝ),
        ∀ y₂ ∈ Icc (cell.expandedHLower : ℝ) (cell.expandedHUpper : ℝ),
          (y₁ - y₂) *
              (unitFirstIntegralSlope (n : ℝ) t y₁ -
                unitFirstIntegralSlope (n : ℝ) t y₂) ≤
            -(cell.contraction : ℝ) * (y₁ - y₂) ^ 2)
    {h₁ p₁ h₂ p₂ : ℝ → ℝ}
    (hcont₁ : ContinuousOn h₁ (Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ)))
    (hcont₂ : ContinuousOn h₂ (Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ)))
    (hderiv₁ : ∀ t ∈ Ico (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      HasDerivWithinAt h₁ (p₁ t) (Ici t) t)
    (hderiv₂ : ∀ t ∈ Ico (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      HasDerivWithinAt h₂ (p₂ t) (Ici t) t)
    (hphys₁ : ∀ t ∈ Ico (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      0 < h₁ t ∧ p₁ t ≤ 0 ∧
        bryantFirstIntegral (n : ℝ) t (h₁ t) (p₁ t) = 1)
    (hphys₂ : ∀ t ∈ Ico (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      0 < h₂ t ∧ p₂ t ≤ 0 ∧
        bryantFirstIntegral (n : ℝ) t (h₂ t) (p₂ t) = 1)
    (hbox₁ : ∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      h₁ t ∈ Icc (cell.expandedHLower : ℝ) (cell.expandedHUpper : ℝ))
    (hbox₂ : ∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      h₂ t ∈ Icc (cell.expandedHLower : ℝ) (cell.expandedHUpper : ℝ))
    (hinit : h₁ (cell.xiLower : ℝ) = h₂ (cell.xiLower : ℝ)) :
    ∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ), h₁ t = h₂ t := by
  have hfield : ∀ (f g : ℝ → ℝ),
      (∀ t ∈ Ico (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
        0 < f t ∧ g t ≤ 0 ∧
          bryantFirstIntegral (n : ℝ) t (f t) (g t) = 1) →
      ∀ t ∈ Ico (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
        g t = unitFirstIntegralSlope (n : ℝ) t (f t) := by
    intro f g hph t ht
    obtain ⟨hpos, hnp, hI⟩ := hph t ht
    exact (unitFirstIntegralSlope_eq hn3 (lt_of_lt_of_le hxi ht.1) hpos hnp
      hI).symm
  have hmain := sq_error_le_gronwall_of_strong_contraction
    (exact := h₁) (approx := h₂) (exactVelocity := p₁) (approxVelocity := p₂)
    (field := fun t y => unitFirstIntegralSlope (n : ℝ) t y)
    (a := (cell.xiLower : ℝ)) (b := (cell.xiUpper : ℝ))
    (initialEnergy := 0) (lam := (cell.contraction : ℝ)) (defect := 0)
    hlam le_rfl hcont₁ hcont₂ hderiv₁ hderiv₂
    (hfield h₁ p₁ hphys₁)
    (by
      intro t ht
      rw [hfield h₂ p₂ hphys₂ t ht]
      simp)
    (by
      intro t ht
      have htIcc : t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ) :=
        ⟨ht.1, ht.2.le⟩
      exact hcontraction t htIcc (h₁ t) (hbox₁ t htIcc) (h₂ t)
        (hbox₂ t htIcc))
    (by rw [hinit]; simp)
  intro t ht
  have hbound := hmain t ht
  rw [gronwallBound_neg_eq hlam] at hbound
  have hzero : (h₁ t - h₂ t) ^ 2 ≤ 0 := by
    have hsimp : (0 : ℝ) ^ 2 / (cell.contraction : ℝ) ^ 2 +
        (0 - (0 : ℝ) ^ 2 / (cell.contraction : ℝ) ^ 2) *
          Real.exp (-((cell.contraction : ℝ) * (t - (cell.xiLower : ℝ)))) =
        0 := by ring
    rw [hsimp] at hbound
    exact hbound
  have := sq_eq_zero_iff.mp (le_antisymm hzero (sq_nonneg _))
  linarith [this]

/-! ## The singular starting cell -/

/-- The starting-cell analogue.  All hypotheses live on the open interval;
the exact agreement at the tip replaces the entry data. -/
theorem scalarTipCellUnique
    {n : ℚ} {cell : InvariantTubeRecurrenceCellQ}
    (hn3 : (3 : ℝ) ≤ (n : ℝ)) (hlam : (0 : ℝ) < (cell.contraction : ℝ))
    (hxiZero : cell.xiLower = 0)
    (hcontraction : ∀ t ∈ Ioo (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      ∀ y₁ ∈ Icc (cell.expandedHLower : ℝ) (cell.expandedHUpper : ℝ),
        ∀ y₂ ∈ Icc (cell.expandedHLower : ℝ) (cell.expandedHUpper : ℝ),
          (y₁ - y₂) *
              (unitFirstIntegralSlope (n : ℝ) t y₁ -
                unitFirstIntegralSlope (n : ℝ) t y₂) ≤
            -(cell.contraction : ℝ) * (y₁ - y₂) ^ 2)
    {h₁ p₁ h₂ p₂ : ℝ → ℝ}
    (hcont₁ : ContinuousOn h₁ (Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ)))
    (hcont₂ : ContinuousOn h₂ (Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ)))
    (hderiv₁ : ∀ t ∈ Ioo (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      HasDerivWithinAt h₁ (p₁ t) (Ici t) t)
    (hderiv₂ : ∀ t ∈ Ioo (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      HasDerivWithinAt h₂ (p₂ t) (Ici t) t)
    (hphys₁ : ∀ t ∈ Ioo (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      0 < h₁ t ∧ p₁ t ≤ 0 ∧
        bryantFirstIntegral (n : ℝ) t (h₁ t) (p₁ t) = 1)
    (hphys₂ : ∀ t ∈ Ioo (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      0 < h₂ t ∧ p₂ t ≤ 0 ∧
        bryantFirstIntegral (n : ℝ) t (h₂ t) (p₂ t) = 1)
    (hbox₁ : ∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      h₁ t ∈ Icc (cell.expandedHLower : ℝ) (cell.expandedHUpper : ℝ))
    (hbox₂ : ∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      h₂ t ∈ Icc (cell.expandedHLower : ℝ) (cell.expandedHUpper : ℝ))
    (hinit : h₁ (cell.xiLower : ℝ) = h₂ (cell.xiLower : ℝ)) :
    ∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ), h₁ t = h₂ t := by
  have hxiR : ((cell.xiLower : ℚ) : ℝ) = 0 := by rw [hxiZero]; norm_num
  have hfield : ∀ (f g : ℝ → ℝ),
      (∀ t ∈ Ioo (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
        0 < f t ∧ g t ≤ 0 ∧
          bryantFirstIntegral (n : ℝ) t (f t) (g t) = 1) →
      ∀ t ∈ Ioo (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
        g t = unitFirstIntegralSlope (n : ℝ) t (f t) := by
    intro f g hph t ht
    obtain ⟨hpos, hnp, hI⟩ := hph t ht
    have htpos : (0 : ℝ) < t := by rw [← hxiR]; exact ht.1
    exact (unitFirstIntegralSlope_eq hn3 htpos hpos hnp hI).symm
  -- Prefix estimates, transported to the closed cell in the limit.
  have hclosed : ∀ c, (cell.xiLower : ℝ) < c → c ≤ (cell.xiUpper : ℝ) →
      (h₁ c - h₂ c) ^ 2 ≤
        gronwallBound 0 (-(cell.contraction : ℝ))
          ((0 : ℝ) ^ 2 / (cell.contraction : ℝ)) (c - (cell.xiLower : ℝ)) := by
    intro c hac hcb
    refine tip_limit_estimate hlam hcont₁ hcont₂ hinit hac hcb ?_
    intro s hs
    refine tip_prefix_estimate hlam le_rfl hcont₁ hcont₂ hderiv₁ hderiv₂
      (hfield h₁ p₁ hphys₁)
      (by
        intro t ht
        rw [hfield h₂ p₂ hphys₂ t ht]
        simp)
      ?_ hs.1 hs.2.le hcb
    intro t ht
    have htIoo : t ∈ Ioo (cell.xiLower : ℝ) (cell.xiUpper : ℝ) :=
      ⟨lt_of_lt_of_le hs.1 ht.1, lt_of_lt_of_le ht.2 hcb⟩
    have htIcc : t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ) :=
      ⟨le_of_lt htIoo.1, le_of_lt htIoo.2⟩
    exact hcontraction t htIoo (h₁ t) (hbox₁ t htIcc) (h₂ t) (hbox₂ t htIcc)
  intro t ht
  rcases eq_or_lt_of_le ht.1 with heq | hlt
  · rw [← heq, hinit]
  · have hbound := hclosed t hlt ht.2
    rw [gronwallBound_neg_eq hlam] at hbound
    have hzero : (h₁ t - h₂ t) ^ 2 ≤ 0 := by
      have hsimp : (0 : ℝ) ^ 2 / (cell.contraction : ℝ) ^ 2 +
          (0 - (0 : ℝ) ^ 2 / (cell.contraction : ℝ) ^ 2) *
            Real.exp (-((cell.contraction : ℝ) * (t - (cell.xiLower : ℝ)))) =
          0 := by ring
      rw [hsimp] at hbound
      exact hbound
    have := sq_eq_zero_iff.mp (le_antisymm hzero (sq_nonneg _))
    linarith [this]

/-! ## The whole chain -/

/-- **Uniqueness along the certified chain.**

Two exact physical solutions that both start at the tip height `1` and are
both enclosed by the certified tube coincide on every cell.  The enclosure
hypotheses are not restrictions: `scalarTipChain` derives them from the
physical hypotheses alone, so the statement really says that the certified
chain pins the solution down. -/
theorem chain_eq_of_physical
    {n : ℚ} {N : ℕ} (cell : ℕ → InvariantTubeRecurrenceCellQ)
    (tipData : TipScalarAtlasCellData (n : ℝ) (cell 0))
    (data : ∀ i, ScalarAtlasCellData (n : ℝ) (cell (i + 1)))
    (hn3 : (3 : ℝ) ≤ (n : ℝ))
    (hvalid : ∀ i, i ≤ N → (cell i).Valid n)
    (hxiZero : (cell 0).xiLower = 0)
    (hxi : ∀ i, i + 1 ≤ N → 0 < (cell (i + 1)).xiLower)
    (hadjacent : ∀ i, i + 1 ≤ N →
      InvariantTubeRecurrenceCellQ.Adjacent (cell i) (cell (i + 1)))
    (hrange : ∀ i, i ≤ N →
      (0 : ℝ) ≤ (((cell i).xiLower : ℚ) : ℝ) ∧
        (((cell i).xiUpper : ℚ) : ℝ) ≤ 400)
    (htipContraction :
      ∀ t ∈ Ioo (((cell 0).xiLower : ℚ) : ℝ) (((cell 0).xiUpper : ℚ) : ℝ),
        ∀ y₁ ∈ Icc (((cell 0).expandedHLower : ℚ) : ℝ)
            (((cell 0).expandedHUpper : ℚ) : ℝ),
          ∀ y₂ ∈ Icc (((cell 0).expandedHLower : ℚ) : ℝ)
              (((cell 0).expandedHUpper : ℚ) : ℝ),
            (y₁ - y₂) *
                (unitFirstIntegralSlope (n : ℝ) t y₁ -
                  unitFirstIntegralSlope (n : ℝ) t y₂) ≤
              -(((cell 0).contraction : ℚ) : ℝ) * (y₁ - y₂) ^ 2)
    (hcontraction : ∀ i, i + 1 ≤ N →
      ∀ t ∈ Icc (((cell (i + 1)).xiLower : ℚ) : ℝ)
          (((cell (i + 1)).xiUpper : ℚ) : ℝ),
        ∀ y₁ ∈ Icc (((cell (i + 1)).expandedHLower : ℚ) : ℝ)
            (((cell (i + 1)).expandedHUpper : ℚ) : ℝ),
          ∀ y₂ ∈ Icc (((cell (i + 1)).expandedHLower : ℚ) : ℝ)
              (((cell (i + 1)).expandedHUpper : ℚ) : ℝ),
            (y₁ - y₂) *
                (unitFirstIntegralSlope (n : ℝ) t y₁ -
                  unitFirstIntegralSlope (n : ℝ) t y₂) ≤
              -(((cell (i + 1)).contraction : ℚ) : ℝ) * (y₁ - y₂) ^ 2)
    {h₁ p₁ h₂ p₂ : ℝ → ℝ}
    (hcont₁ : ContinuousOn h₁ (Icc (0 : ℝ) 400))
    (hderiv₁ : ∀ ξ ∈ Ioo (0 : ℝ) 400, HasDerivWithinAt h₁ (p₁ ξ) (Ici ξ) ξ)
    (hphys₁ : ∀ ξ ∈ Ioo (0 : ℝ) 400, 0 < h₁ ξ ∧ p₁ ξ ≤ 0 ∧
      bryantFirstIntegral (n : ℝ) ξ (h₁ ξ) (p₁ ξ) = 1)
    (hstart₁ : h₁ 0 = 1)
    (hshadowTip₁ :
      ∀ t ∈ Icc (((cell 0).xiLower : ℚ) : ℝ) (((cell 0).xiUpper : ℚ) : ℝ),
        |h₁ t - tipData.atlasH t| ≤ (((cell 0).cellRadius : ℚ) : ℝ))
    (hshadowAway₁ : ∀ i, i + 1 ≤ N →
      ∀ t ∈ Icc (((cell (i + 1)).xiLower : ℚ) : ℝ)
          (((cell (i + 1)).xiUpper : ℚ) : ℝ),
        |h₁ t - (data i).atlasH t| ≤ (((cell (i + 1)).cellRadius : ℚ) : ℝ))
    (hcont₂ : ContinuousOn h₂ (Icc (0 : ℝ) 400))
    (hderiv₂ : ∀ ξ ∈ Ioo (0 : ℝ) 400, HasDerivWithinAt h₂ (p₂ ξ) (Ici ξ) ξ)
    (hphys₂ : ∀ ξ ∈ Ioo (0 : ℝ) 400, 0 < h₂ ξ ∧ p₂ ξ ≤ 0 ∧
      bryantFirstIntegral (n : ℝ) ξ (h₂ ξ) (p₂ ξ) = 1)
    (hstart₂ : h₂ 0 = 1)
    (hshadowTip₂ :
      ∀ t ∈ Icc (((cell 0).xiLower : ℚ) : ℝ) (((cell 0).xiUpper : ℚ) : ℝ),
        |h₂ t - tipData.atlasH t| ≤ (((cell 0).cellRadius : ℚ) : ℝ))
    (hshadowAway₂ : ∀ i, i + 1 ≤ N →
      ∀ t ∈ Icc (((cell (i + 1)).xiLower : ℚ) : ℝ)
          (((cell (i + 1)).xiUpper : ℚ) : ℝ),
        |h₂ t - (data i).atlasH t| ≤ (((cell (i + 1)).cellRadius : ℚ) : ℝ)) :
    ∀ i, i ≤ N →
      ∀ t ∈ Icc (((cell i).xiLower : ℚ) : ℝ) (((cell i).xiUpper : ℚ) : ℝ),
        h₁ t = h₂ t := by
  have hxiZeroR : (((cell 0).xiLower : ℚ) : ℝ) = 0 := by
    rw [hxiZero]; norm_num
  -- Cellwise consequences of the certificate.
  have hcellFacts : ∀ i, i ≤ N →
      (0 : ℝ) < (((cell i).contraction : ℚ) : ℝ) ∧
        (((cell i).xiLower : ℚ) : ℝ) < (((cell i).xiUpper : ℚ) : ℝ) := by
    intro i hi
    have hv := hvalid i hi
    obtain ⟨-, -, horder, -, -, -, -, -, -, -, -, -, -, -, -, -, -, -, -,
      hlam, -⟩ := hv
    exact ⟨by exact_mod_cast hlam, by exact_mod_cast horder⟩
  -- Any shadowed solution lies in the bootstrap-expanded box.
  have hboxOf : ∀ i, i ≤ N → ∀ (u : ℝ → ℝ) (A : ℝ → ℝ),
      (∀ t ∈ Icc (((cell i).xiLower : ℚ) : ℝ) (((cell i).xiUpper : ℚ) : ℝ),
        (((cell i).atlasHLower : ℚ) : ℝ) ≤ A t) →
      (∀ t ∈ Icc (((cell i).xiLower : ℚ) : ℝ) (((cell i).xiUpper : ℚ) : ℝ),
        A t ≤ (((cell i).atlasHUpper : ℚ) : ℝ)) →
      (∀ t ∈ Icc (((cell i).xiLower : ℚ) : ℝ) (((cell i).xiUpper : ℚ) : ℝ),
        |u t - A t| ≤ (((cell i).cellRadius : ℚ) : ℝ)) →
      ∀ t ∈ Icc (((cell i).xiLower : ℚ) : ℝ) (((cell i).xiUpper : ℚ) : ℝ),
        u t ∈ Icc (((cell i).expandedHLower : ℚ) : ℝ)
          (((cell i).expandedHUpper : ℚ) : ℝ) := by
    intro i hi u A hAlo hAhi hshadow t ht
    have hv := hvalid i hi
    obtain ⟨-, -, -, -, -, -, -, -, -, -, -, -, -, -, -, -, hexpLQ, hexpUQ,
      -, -, -, -, -, -, -, -, -, -, -, hcellLeQ, -⟩ := hv
    have hexpL : (((cell i).expandedHLower : ℚ) : ℝ) =
        (((cell i).atlasHLower : ℚ) : ℝ) -
          (((cell i).bootstrapRadius : ℚ) : ℝ) := by
      exact_mod_cast congrArg (fun q : ℚ => (q : ℝ)) hexpLQ
    have hexpU : (((cell i).expandedHUpper : ℚ) : ℝ) =
        (((cell i).atlasHUpper : ℚ) : ℝ) +
          (((cell i).bootstrapRadius : ℚ) : ℝ) := by
      exact_mod_cast congrArg (fun q : ℚ => (q : ℝ)) hexpUQ
    have hcellLe : (((cell i).cellRadius : ℚ) : ℝ) ≤
        (((cell i).bootstrapRadius : ℚ) : ℝ) := by exact_mod_cast hcellLeQ
    obtain ⟨hlo, hhi⟩ := abs_le.mp (hshadow t ht)
    exact ⟨by rw [hexpL]; linarith [hAlo t ht],
      by rw [hexpU]; linarith [hAhi t ht]⟩
  -- One cell at a time.
  have step : ∀ i, i ≤ N →
      h₁ (((cell i).xiLower : ℚ) : ℝ) = h₂ (((cell i).xiLower : ℚ) : ℝ) →
      ∀ t ∈ Icc (((cell i).xiLower : ℚ) : ℝ) (((cell i).xiUpper : ℚ) : ℝ),
        h₁ t = h₂ t := by
    intro i hi hinit
    obtain ⟨hlam, horder⟩ := hcellFacts i hi
    obtain ⟨hlo0, hhi400⟩ := hrange i hi
    have hsub : Icc (((cell i).xiLower : ℚ) : ℝ)
        (((cell i).xiUpper : ℚ) : ℝ) ⊆ Icc (0 : ℝ) 400 := by
      intro s hs
      exact ⟨le_trans hlo0 hs.1, le_trans hs.2 hhi400⟩
    rcases i with _ | k
    · -- The singular starting cell.
      refine scalarTipCellUnique (p₁ := p₁) (p₂ := p₂)
        hn3 hlam hxiZero htipContraction
        (hcont₁.mono hsub) (hcont₂.mono hsub) ?_ ?_ ?_ ?_ ?_ ?_ hinit
      · exact fun t ht => hderiv₁ t ⟨by rw [hxiZeroR] at ht; exact ht.1,
          lt_of_lt_of_le ht.2 hhi400⟩
      · exact fun t ht => hderiv₂ t ⟨by rw [hxiZeroR] at ht; exact ht.1,
          lt_of_lt_of_le ht.2 hhi400⟩
      · exact fun t ht => hphys₁ t ⟨by rw [hxiZeroR] at ht; exact ht.1,
          lt_of_lt_of_le ht.2 hhi400⟩
      · exact fun t ht => hphys₂ t ⟨by rw [hxiZeroR] at ht; exact ht.1,
          lt_of_lt_of_le ht.2 hhi400⟩
      · exact hboxOf 0 hi h₁ tipData.atlasH tipData.atlasH_lower
          tipData.atlasH_upper hshadowTip₁
      · exact hboxOf 0 hi h₂ tipData.atlasH tipData.atlasH_lower
          tipData.atlasH_upper hshadowTip₂
    · -- An away-tip cell.
      have hkN : k + 1 ≤ N := hi
      have hxiPos : (0 : ℝ) < (((cell (k + 1)).xiLower : ℚ) : ℝ) := by
        exact_mod_cast hxi k hkN
      refine scalarCellUnique (p₁ := p₁) (p₂ := p₂)
        hn3 hlam hxiPos (hcontraction k hkN)
        (hcont₁.mono hsub) (hcont₂.mono hsub) ?_ ?_ ?_ ?_ ?_ ?_ hinit
      · exact fun t ht => hderiv₁ t ⟨lt_of_lt_of_le hxiPos ht.1,
          lt_of_lt_of_le ht.2 hhi400⟩
      · exact fun t ht => hderiv₂ t ⟨lt_of_lt_of_le hxiPos ht.1,
          lt_of_lt_of_le ht.2 hhi400⟩
      · exact fun t ht => hphys₁ t ⟨lt_of_lt_of_le hxiPos ht.1,
          lt_of_lt_of_le ht.2 hhi400⟩
      · exact fun t ht => hphys₂ t ⟨lt_of_lt_of_le hxiPos ht.1,
          lt_of_lt_of_le ht.2 hhi400⟩
      · exact hboxOf (k + 1) hi h₁ (data k).atlasH (data k).atlasH_lower
          (data k).atlasH_upper (hshadowAway₁ k hkN)
      · exact hboxOf (k + 1) hi h₂ (data k).atlasH (data k).atlasH_lower
          (data k).atlasH_upper (hshadowAway₂ k hkN)
  -- Propagate the agreement along the chain.
  have entry : ∀ i, i ≤ N →
      h₁ (((cell i).xiLower : ℚ) : ℝ) = h₂ (((cell i).xiLower : ℚ) : ℝ) := by
    intro i
    induction i with
    | zero =>
        intro _
        rw [hxiZeroR, hstart₁, hstart₂]
    | succ k ih =>
        intro hk
        have hkN : k ≤ N := by omega
        have hprev := step k hkN (ih hkN)
        obtain ⟨-, hxiEq, -, -⟩ := hadjacent k hk
        have hxiEqR : (((cell (k + 1)).xiLower : ℚ) : ℝ) =
            (((cell k).xiUpper : ℚ) : ℝ) := by exact_mod_cast hxiEq
        obtain ⟨-, horder⟩ := hcellFacts k hkN
        rw [hxiEqR]
        exact hprev _ (right_mem_Icc.mpr (le_of_lt horder))
  intro i hi t ht
  exact step i hi (entry i hi) t ht

end BryantVerification
