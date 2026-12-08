import BryantVerification.ScalarSlopeLipschitz
import BryantVerification.ScalarTipBootstrap

/-!
# From atlas proximity to physical viability

`scalarTipChain` concludes that the exact height stays within the certified
`cellRadius` of the frozen atlas.  That is a statement about a table.  This
module converts it into a statement about the soliton: on every certified
cell the exact solution satisfies

* `hMargin ≤ h ξ`, with `hMargin = atlasHLower - cellRadius > 0` a printed
  rational of the certificate, and
* `p ξ ≤ -pMargin < 0` on the away-tip cells, with
  `pMargin = -atlasPUpper - pError` and
  `pError = defect + slopeLipschitz * cellRadius`.

The height bound is immediate.  The slope bound is where the certified
`slopeLipschitz` finally earns its place: the exact slope is the scalar
branch value at the exact height (`unitFirstIntegralSlope_eq`), the atlas
slope is within `defect` of the branch value at the atlas height
(`ScalarAtlasCellData.defect_le`), and the two branch values are within
`slopeLipschitz * cellRadius` of each other
(`abs_unitFirstIntegralSlope_sub_le`).  The three estimates compose into
exactly the recorded `pError`.

The singular starting cell carries `pMargin = 0` by construction, so only
the height bound is claimed there; its slope is still nonpositive, which is
part of the exact solution's own data.
-/

namespace BryantVerification

open Set

/-! ## Away-tip cells -/

/-- **Physical viability on one away-tip cell.**

The certified margins bound the exact trajectory: the height stays above the
printed `hMargin`, and the slope stays below `-pMargin`. -/
theorem phase_bounds_of_shadowing
    {n : ℚ} {cell : InvariantTubeRecurrenceCellQ}
    {endpoint : RationalizedInvariantContractionCellQ}
    (hvalid : cell.Valid n) (hendpoint : endpoint.Valid n)
    (halign : EndpointAligned cell endpoint)
    (hxi : 0 < cell.xiLower)
    (data : ScalarAtlasCellData (n : ℝ) cell)
    {h p : ℝ → ℝ}
    (hphysical : ∀ t ∈ Ico (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      0 < h t ∧ p t ≤ 0 ∧
        bryantFirstIntegral (n : ℝ) t (h t) (p t) = 1)
    (hshadow : ∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      |h t - data.atlasH t| ≤ (cell.cellRadius : ℝ)) :
    (∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
        (cell.hMargin : ℝ) ≤ h t) ∧
      (∀ t ∈ Ico (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
        p t ≤ -(cell.pMargin : ℝ)) := by
  -- Rational payload of the recurrence cell.
  have hfields := hvalid
  unfold InvariantTubeRecurrenceCellQ.Valid at hfields
  obtain ⟨hn3Q, -, -, -, -, -, -, -, -, hdefect0Q, -, -, -, -, -,
    hboot0Q, hexpLQ, hexpUQ, hexpL0Q, -, -, -, -, -, -, -, -, -, -,
    hcellLeQ, hhMarginEqQ, -, hbranchQ⟩ := hfields
  obtain ⟨-, hrLowerQ, hsqrt0Q, hsqrtSqQ, hlipQ, hpErrorQ, hpMarginEqQ, -⟩ :=
    hbranchQ.resolve_left (by rintro ⟨h0, -⟩; exact absurd h0 (ne_of_gt hxi))
  -- Certified upper bound of the radicand's height derivative.
  obtain ⟨-, hxiUeqQ, -, hhUeqQ, hDheqQ, -⟩ := halign
  obtain ⟨-, -, -, -, -, -, hDhPosQ, -, -, -, hDhQ, -, -⟩ := hendpoint
  have hAupPosQ : 0 < cell.aUpper := by rw [← hDheqQ]; exact hDhPosQ
  have hAupQ : (n - 2) ^ 2 * cell.xiUpper +
      (n - 1) * (2 * cell.expandedHUpper + (n - 2)) ≤ cell.aUpper := by
    have := hDhQ
    unfold RationalizedInvariantContractionCellQ.radicandDh at this
    rw [hxiUeqQ, hhUeqQ, hDheqQ] at this
    exact this
  -- Real images.
  have hn3 : (3 : ℝ) ≤ (n : ℝ) := by exact_mod_cast hn3Q
  have hxiR : (0 : ℝ) < (cell.xiLower : ℝ) := by exact_mod_cast hxi
  have hdefect0 : (0 : ℝ) ≤ (cell.defect : ℝ) := by exact_mod_cast hdefect0Q
  have hboot0 : (0 : ℝ) ≤ (cell.bootstrapRadius : ℝ) := by
    exact_mod_cast hboot0Q
  have hcellLe : (cell.cellRadius : ℝ) ≤ (cell.bootstrapRadius : ℝ) := by
    exact_mod_cast hcellLeQ
  have hexpL : (cell.expandedHLower : ℝ) =
      (cell.atlasHLower : ℝ) - (cell.bootstrapRadius : ℝ) := by
    exact_mod_cast congrArg (fun q : ℚ => (q : ℝ)) hexpLQ
  have hexpU : (cell.expandedHUpper : ℝ) =
      (cell.atlasHUpper : ℝ) + (cell.bootstrapRadius : ℝ) := by
    exact_mod_cast congrArg (fun q : ℚ => (q : ℝ)) hexpUQ
  have hexpL0 : (0 : ℝ) < (cell.expandedHLower : ℝ) := by
    exact_mod_cast hexpL0Q
  have hhMarginEq : (cell.hMargin : ℝ) =
      (cell.atlasHLower : ℝ) - (cell.cellRadius : ℝ) := by
    exact_mod_cast congrArg (fun q : ℚ => (q : ℝ)) hhMarginEqQ
  have hsqrt0 : (0 : ℝ) < (cell.sqrtRLower : ℝ) := by exact_mod_cast hsqrt0Q
  have hsqR : (cell.sqrtRLower : ℝ) ^ 2 ≤
      ((n : ℝ) - 2) ^ 2 * (cell.xiLower : ℝ) * (cell.expandedHLower : ℝ) +
        ((n : ℝ) - 1) * (cell.expandedHLower : ℝ) *
          ((cell.expandedHLower : ℝ) + ((n : ℝ) - 2)) := by
    have hQ : cell.sqrtRLower ^ 2 ≤
        (n - 2) ^ 2 * cell.xiLower * cell.expandedHLower +
          (n - 1) * cell.expandedHLower * (cell.expandedHLower + (n - 2)) := by
      rw [hrLowerQ] at hsqrtSqQ
      unfold InvariantTubeRecurrenceCellQ.lowerRadicand at hsqrtSqQ
      exact hsqrtSqQ
    exact_mod_cast hQ
  have hlip : (cell.slopeLipschitz : ℝ) *
      (2 * (cell.sqrtRLower : ℝ) * (cell.xiLower : ℝ)) =
        (cell.aUpper : ℝ) := by
    exact_mod_cast congrArg (fun q : ℚ => (q : ℝ)) hlipQ
  have hAup : ((n : ℝ) - 2) ^ 2 * (cell.xiUpper : ℝ) +
      ((n : ℝ) - 1) * (2 * (cell.expandedHUpper : ℝ) + ((n : ℝ) - 2)) ≤
        (cell.aUpper : ℝ) := by
    exact_mod_cast hAupQ
  have hpErrorEq : (cell.pError : ℝ) =
      (cell.defect : ℝ) +
        (cell.slopeLipschitz : ℝ) * (cell.cellRadius : ℝ) := by
    exact_mod_cast congrArg (fun q : ℚ => (q : ℝ)) hpErrorQ
  have hpMarginEq : (cell.pMargin : ℝ) =
      -(cell.atlasPUpper : ℝ) - (cell.pError : ℝ) := by
    exact_mod_cast congrArg (fun q : ℚ => (q : ℝ)) hpMarginEqQ
  have hAupPos : (0 : ℝ) < (cell.aUpper : ℝ) := by exact_mod_cast hAupPosQ
  have hlip0 : (0 : ℝ) ≤ (cell.slopeLipschitz : ℝ) := by
    have hden : (0 : ℝ) < 2 * (cell.sqrtRLower : ℝ) * (cell.xiLower : ℝ) := by
      positivity
    nlinarith [hlip, hden, hAupPos]
  -- The height bound is immediate from the shadowing radius.
  have hheight : ∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      (cell.hMargin : ℝ) ≤ h t := by
    intro t ht
    obtain ⟨hlo, -⟩ := abs_le.mp (hshadow t ht)
    have hatlas := data.atlasH_lower t ht
    rw [hhMarginEq]
    linarith
  refine ⟨hheight, ?_⟩
  -- The slope bound composes the branch identity, the defect and the
  -- certified Lipschitz constant.
  intro t ht
  have htIcc : t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ) :=
    ⟨ht.1, ht.2.le⟩
  obtain ⟨hhpos, hple, hI⟩ := hphysical t ht
  have htpos : (0 : ℝ) < t := lt_of_lt_of_le hxiR ht.1
  have hslopeEq : unitFirstIntegralSlope (n : ℝ) t (h t) = p t :=
    unitFirstIntegralSlope_eq hn3 htpos hhpos hple hI
  obtain ⟨hshLo, hshHi⟩ := abs_le.mp (hshadow t htIcc)
  have hatlasLo := data.atlasH_lower t htIcc
  have hatlasHi := data.atlasH_upper t htIcc
  -- Both heights lie in the bootstrap-expanded box.
  have hboxH : (cell.expandedHLower : ℝ) ≤ h t := by
    rw [hexpL]; linarith
  have hboxA : (cell.expandedHLower : ℝ) ≤ data.atlasH t := by
    rw [hexpL]; linarith
  have hboxHup : h t ≤ (cell.expandedHUpper : ℝ) := by
    rw [hexpU]; linarith
  have hboxAup : data.atlasH t ≤ (cell.expandedHUpper : ℝ) := by
    rw [hexpU]; linarith
  -- The derivative bound holds at the actual pair of heights.
  have hApair : ((n : ℝ) - 2) ^ 2 * t +
      ((n : ℝ) - 1) * (h t + data.atlasH t + ((n : ℝ) - 2)) ≤
        (cell.aUpper : ℝ) := by
    have hm : (0 : ℝ) ≤ ((n : ℝ) - 2) ^ 2 := sq_nonneg _
    have hb : (0 : ℝ) < (n : ℝ) - 1 := by linarith
    nlinarith [hAup, ht.2, hboxHup, hboxAup]
  -- The certified Lipschitz estimate between the two branch values.
  have hLipBound := abs_unitFirstIntegralSlope_sub_le
    (n := (n : ℝ)) (ξ := t) (h₁ := h t) (h₂ := data.atlasH t)
    (xiLo := (cell.xiLower : ℝ)) (hLo := (cell.expandedHLower : ℝ))
    (sLo := (cell.sqrtRLower : ℝ)) (aUp := (cell.aUpper : ℝ))
    (L := (cell.slopeLipschitz : ℝ))
    hn3 hxiR ht.1 hexpL0 hboxH hboxA hsqrt0 hsqR hApair hlip
  have hdiffAbs : |h t - data.atlasH t| ≤ (cell.cellRadius : ℝ) :=
    hshadow t htIcc
  have hLipCell :
      |unitFirstIntegralSlope (n : ℝ) t (h t) -
        unitFirstIntegralSlope (n : ℝ) t (data.atlasH t)| ≤
      (cell.slopeLipschitz : ℝ) * (cell.cellRadius : ℝ) := by
    refine le_trans hLipBound ?_
    exact mul_le_mul_of_nonneg_left hdiffAbs hlip0
  obtain ⟨-, hLipUp⟩ := abs_le.mp hLipCell
  -- The atlas slope is within `defect` of its own branch value.
  obtain ⟨hdefLo, -⟩ := abs_le.mp (data.defect_le t ht)
  have hatlasP := data.atlasP_upper t htIcc
  rw [hpMarginEq, hpErrorEq]
  rw [← hslopeEq]
  linarith

/-! ## The singular starting cell -/

/-- **Physical viability on the starting cell.**  Only the height bound is
claimed: the certificate records `pMargin = 0` there, since the scalar slope
is singular at `ξ = 0`. -/
theorem tip_phase_bounds_of_shadowing
    {n : ℚ} {cell : InvariantTubeRecurrenceCellQ}
    (hvalid : cell.Valid n)
    (data : TipScalarAtlasCellData (n : ℝ) cell)
    {h : ℝ → ℝ}
    (hshadow : ∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      |h t - data.atlasH t| ≤ (cell.cellRadius : ℝ)) :
    ∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      (cell.hMargin : ℝ) ≤ h t := by
  have hfields := hvalid
  unfold InvariantTubeRecurrenceCellQ.Valid at hfields
  obtain ⟨-, -, -, -, -, -, -, -, -, -, -, -, -, -, -,
    -, -, -, -, -, -, -, -, -, -, -, -, -, -,
    -, hhMarginEqQ, -, -⟩ := hfields
  have hhMarginEq : (cell.hMargin : ℝ) =
      (cell.atlasHLower : ℝ) - (cell.cellRadius : ℝ) := by
    exact_mod_cast congrArg (fun q : ℚ => (q : ℝ)) hhMarginEqQ
  intro t ht
  obtain ⟨hlo, -⟩ := abs_le.mp (hshadow t ht)
  have hatlas := data.atlasH_lower t ht
  rw [hhMarginEq]
  linarith

end BryantVerification
