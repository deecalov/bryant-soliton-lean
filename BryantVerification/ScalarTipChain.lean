import BryantVerification.ScalarTipBootstrap

/-!
# The full scalar chain including the singular starting cell

`scalarTubeChain` propagates the shadowing bound along the away-tip part of
one dimension's certified chain but requires `0 < xiLower` on every cell.
`scalarTipCellStep` covers the singular starting cell.  This module glues
the two: the tip step's exit bound, the certified `hjump` at the first
interior knot, and the entry-budget inequality of cell `1` produce exactly
the `hinit` hypothesis of the shifted away-tip chain.

The combined statement `scalarTipChain` is what one dimension's
instantiation discharges: `cell 0` is the starting cell with its
`TipScalarAtlasCellData`, `cell (i+1)` are the away-tip cells with their
mass-generated `ScalarAtlasCellData`, and the conclusion covers the whole
closed physical range of the chain.
-/

namespace BryantVerification

open Set

/-- **The certified chain, including the singular starting cell, shadows the
exact trajectory.**

`N` counts the away-tip cells: the chain is `cell 0, cell 1, …, cell N` with
`cell 0` the starting cell.  The exact solution starts at the exact tip
height `1` at `ξ = 0`; every analytic hypothesis on the starting cell is
required only on its open interior, matching what the tip analysis of the
exact solution provides. -/
theorem scalarTipChain
    {n : ℚ} {N : ℕ} (cell : ℕ → InvariantTubeRecurrenceCellQ)
    (tipData : TipScalarAtlasCellData (n : ℝ) (cell 0))
    (data : ∀ i, ScalarAtlasCellData (n : ℝ) (cell (i + 1)))
    (hvalid : ∀ i, i ≤ N → (cell i).Valid n)
    (hentryStrict : ∀ i, i ≤ N →
      (cell i).radiusAtEntry < (cell i).bootstrapRadius)
    (hxiZero : (cell 0).xiLower = 0)
    (hentryZero : (cell 0).radiusAtEntry = 0)
    (hxi : ∀ i, i + 1 ≤ N → 0 < (cell (i + 1)).xiLower)
    (htipContraction :
      ∀ t ∈ Ioo (((cell 0).xiLower : ℚ) : ℝ) (((cell 0).xiUpper : ℚ) : ℝ),
        ∀ h₁ ∈ Icc (((cell 0).expandedHLower : ℚ) : ℝ)
            (((cell 0).expandedHUpper : ℚ) : ℝ),
          ∀ h₂ ∈ Icc (((cell 0).expandedHLower : ℚ) : ℝ)
              (((cell 0).expandedHUpper : ℚ) : ℝ),
            (h₁ - h₂) *
                (unitFirstIntegralSlope (n : ℝ) t h₁ -
                  unitFirstIntegralSlope (n : ℝ) t h₂) ≤
              -(((cell 0).contraction : ℚ) : ℝ) * (h₁ - h₂) ^ 2)
    (hcontraction : ∀ i, i + 1 ≤ N →
      ∀ t ∈ Icc (((cell (i + 1)).xiLower : ℚ) : ℝ)
          (((cell (i + 1)).xiUpper : ℚ) : ℝ),
        ∀ h₁ ∈ Icc (((cell (i + 1)).expandedHLower : ℚ) : ℝ)
            (((cell (i + 1)).expandedHUpper : ℚ) : ℝ),
          ∀ h₂ ∈ Icc (((cell (i + 1)).expandedHLower : ℚ) : ℝ)
              (((cell (i + 1)).expandedHUpper : ℚ) : ℝ),
            (h₁ - h₂) *
                (unitFirstIntegralSlope (n : ℝ) t h₁ -
                  unitFirstIntegralSlope (n : ℝ) t h₂) ≤
              -(((cell (i + 1)).contraction : ℚ) : ℝ) * (h₁ - h₂) ^ 2)
    (hadjacent : ∀ i, i + 1 ≤ N →
      InvariantTubeRecurrenceCellQ.Adjacent (cell i) (cell (i + 1)))
    (htipJump :
      |tipData.atlasH (((cell 0).xiUpper : ℚ) : ℝ) -
          (data 0).atlasH (((cell 1).xiLower : ℚ) : ℝ)| ≤
        (((cell 1).enteringJump : ℚ) : ℝ))
    (hjump : ∀ i, i + 2 ≤ N →
      |(data i).atlasH (((cell (i + 1)).xiUpper : ℚ) : ℝ) -
          (data (i + 1)).atlasH (((cell (i + 2)).xiLower : ℚ) : ℝ)| ≤
        (((cell (i + 2)).enteringJump : ℚ) : ℝ))
    {h p : ℝ → ℝ}
    (hcont : ∀ i, i ≤ N →
      ContinuousOn h (Icc (((cell i).xiLower : ℚ) : ℝ)
        (((cell i).xiUpper : ℚ) : ℝ)))
    (htipDeriv : ∀ t ∈ Ioo (((cell 0).xiLower : ℚ) : ℝ)
        (((cell 0).xiUpper : ℚ) : ℝ),
      HasDerivWithinAt h (p t) (Ici t) t)
    (hderiv : ∀ i, i + 1 ≤ N →
      ∀ t ∈ Ico (((cell (i + 1)).xiLower : ℚ) : ℝ)
          (((cell (i + 1)).xiUpper : ℚ) : ℝ),
        HasDerivWithinAt h (p t) (Ici t) t)
    (htipPhysical : ∀ t ∈ Ioo (((cell 0).xiLower : ℚ) : ℝ)
        (((cell 0).xiUpper : ℚ) : ℝ),
      0 < h t ∧ p t ≤ 0 ∧
        bryantFirstIntegral (n : ℝ) t (h t) (p t) = 1)
    (hphysical : ∀ i, i + 1 ≤ N →
      ∀ t ∈ Ico (((cell (i + 1)).xiLower : ℚ) : ℝ)
          (((cell (i + 1)).xiUpper : ℚ) : ℝ),
        0 < h t ∧ p t ≤ 0 ∧
          bryantFirstIntegral (n : ℝ) t (h t) (p t) = 1)
    (hstart : h (((cell 0).xiLower : ℚ) : ℝ) = 1) :
    (∀ t ∈ Icc (((cell 0).xiLower : ℚ) : ℝ) (((cell 0).xiUpper : ℚ) : ℝ),
        |h t - tipData.atlasH t| ≤ (((cell 0).cellRadius : ℚ) : ℝ)) ∧
      ∀ i, i + 1 ≤ N →
        ∀ t ∈ Icc (((cell (i + 1)).xiLower : ℚ) : ℝ)
            (((cell (i + 1)).xiUpper : ℚ) : ℝ),
          |h t - (data i).atlasH t| ≤
            (((cell (i + 1)).cellRadius : ℚ) : ℝ) := by
  -- The starting cell.
  have htip := scalarTipCellStep (hvalid 0 (Nat.zero_le N))
    (hentryStrict 0 (Nat.zero_le N)) hentryZero hxiZero htipContraction
    tipData (hcont 0 (Nat.zero_le N)) htipDeriv htipPhysical hstart
  refine ⟨htip.1, ?_⟩
  -- Degenerate chains have no away-tip cells.
  rcases Nat.eq_zero_or_pos N with hN0 | hNpos
  · intro i hi
    omega
  -- The handoff inequality at the first interior knot.
  have hvalid1 : (cell 1).Valid n := hvalid 1 hNpos
  have hadj0 := hadjacent 0 hNpos
  obtain ⟨-, hxiEq0, hradiusEq0, -⟩ := hadj0
  have hxiEq0R : (((cell 1).xiLower : ℚ) : ℝ) =
      (((cell 0).xiUpper : ℚ) : ℝ) := by exact_mod_cast hxiEq0
  have hradiusEq0R : (((cell 1).radiusBeforeJump : ℚ) : ℝ) =
      (((cell 0).radiusAfter : ℚ) : ℝ) := by exact_mod_cast hradiusEq0
  have hbudget1 : (((cell 1).radiusBeforeJump : ℚ) : ℝ) +
      (((cell 1).enteringJump : ℚ) : ℝ) ≤
        (((cell 1).radiusAtEntry : ℚ) : ℝ) := by
    exact_mod_cast hvalid1.entry_budget
  have hinit1 :
      |h (((cell 1).xiLower : ℚ) : ℝ) -
          (data 0).atlasH (((cell 1).xiLower : ℚ) : ℝ)| ≤
        (((cell 1).radiusAtEntry : ℚ) : ℝ) := by
    calc |h (((cell 1).xiLower : ℚ) : ℝ) -
            (data 0).atlasH (((cell 1).xiLower : ℚ) : ℝ)| ≤
        |h (((cell 0).xiUpper : ℚ) : ℝ) -
            tipData.atlasH (((cell 0).xiUpper : ℚ) : ℝ)| +
          |tipData.atlasH (((cell 0).xiUpper : ℚ) : ℝ) -
            (data 0).atlasH (((cell 1).xiLower : ℚ) : ℝ)| := by
          rw [hxiEq0R]
          exact abs_sub_le _ _ _
      _ ≤ (((cell 0).radiusAfter : ℚ) : ℝ) +
            (((cell 1).enteringJump : ℚ) : ℝ) :=
          add_le_add htip.2 htipJump
      _ = (((cell 1).radiusBeforeJump : ℚ) : ℝ) +
            (((cell 1).enteringJump : ℚ) : ℝ) := by rw [hradiusEq0R]
      _ ≤ (((cell 1).radiusAtEntry : ℚ) : ℝ) := hbudget1
  -- The shifted away-tip chain.
  have hchain := scalarTubeChain (n := n) (N := N)
    (fun i => cell (i + 1)) data
    (fun i hi => hvalid (i + 1) hi)
    (fun i hi => hentryStrict (i + 1) hi)
    (fun i hi => hxi i hi)
    (fun i hi => hcontraction i hi)
    (fun i hi => hadjacent (i + 1) hi)
    (fun i hi => hjump i hi)
    (fun i hi => hcont (i + 1) hi)
    (fun i hi => hderiv i hi)
    (fun i hi => hphysical i hi)
    hinit1
  intro i hi
  exact hchain i hi

end BryantVerification
