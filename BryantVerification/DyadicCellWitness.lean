import BryantVerification.DyadicSplineSemantics

/-!
# Assembling `ScalarAtlasCellData` from dyadic Boolean certificates

The endpoint of the fixed-point certificate layer: three
`dCenteredFitsB ... = true` facts per tube cell — for the `h`, `hXi`, and
`invariantError` observables of the cell's dyadic chart program — are turned
into the full `ScalarAtlasCellData` witness consumed by
`scalarTubeCellStep`/`scalarTubeChain`.

Two assemblers are provided.  `scalarAtlasCellData_of_direct` covers the tip
and blend charts, whose program coordinate is the physical `ξ`.
`scalarAtlasCellData_of_tail` covers the reciprocal tail chart: the
certificates live in the `z = 1/ξ` coordinate on the reversed hull, and the
assembler performs the chain-rule transfer to physical functions.

All remaining per-cell inputs are numeric bindings a generator discharges by
`norm_num`: the fixed hull and center bound the (physical or reciprocal)
cell, the dyadic certificate budgets coincide with the recurrence-cell
fields, and the branch-denominator equation ties the cell to its physical
row.  The chart identities enter as explicit function hypotheses,
instantiated with the generic `d*Observables_*_eval` theorems.
-/

namespace BryantVerification

open Set
open MPFIKernel.MPFICompactCertificate
open MPFIKernel.DyadicCentered
open MPFIKernel.DyadicCentered.DExpr

/-- Symmetric-radius bound from two-sided dyadic bounds. -/
private theorem abs_le_of_dyadic_bounds {value lo hi radius : ℝ}
    (hlo : lo ≤ value) (hhi : value ≤ hi)
    (hradlo : -radius ≤ lo) (hradhi : hi ≤ radius) : |value| ≤ radius := by
  rw [abs_le]
  exact ⟨by linarith, by linarith⟩

/-- **Direct-coordinate assembler (tip and blend charts).** -/
noncomputable def scalarAtlasCellData_of_direct
    {n : ℚ} {cell : InvariantTubeRecurrenceCellQ} (obs : DObservables)
    (hvalid : cell.Valid n) (hxi : 0 < cell.xiLower)
    (hbranchEq : cell.branchLower =
      (n - 2) + cell.atlasHLower - cell.xiLower * cell.atlasPUpper)
    (hderivId : ∀ x : ℝ,
      (obs.h.dCoord).eval (n : ℝ) x = obs.hXi.eval (n : ℝ) x)
    (hinvId : ∀ x : ℝ, x ≠ 0 → obs.h.eval (n : ℝ) x ≠ 0 →
      obs.invariantError.eval (n : ℝ) x =
        bryantFirstIntegral (n : ℝ) x (obs.h.eval (n : ℝ) x)
          (obs.hXi.eval (n : ℝ) x) - 1)
    {nRange cellRange : MPFIKernel.MPFIFixedCentered.Interval} {center : Int}
    {hLoM hHiM pLoM pHiM iLoM iHiM : Int}
    {hLoE hHiE pLoE pHiE iLoE iHiE : Nat}
    (hfitsH : dCenteredFitsB nRange cellRange center obs.h
      hLoM hLoE hHiM hHiE = true)
    (hfitsP : dCenteredFitsB nRange cellRange center obs.hXi
      pLoM pLoE pHiM pHiE = true)
    (hfitsI : dCenteredFitsB nRange cellRange center obs.invariantError
      iLoM iLoE iHiM iHiE = true)
    (hnContains : (toRat nRange).Contains ((n : ℚ) : ℝ))
    (hHullLo : scaledReal cellRange.lower ≤ (cell.xiLower : ℝ))
    (hHullHi : (cell.xiUpper : ℝ) ≤ scaledReal cellRange.upper)
    (hCa : (cell.xiLower : ℝ) ≤ scaledReal center)
    (hCb : scaledReal center ≤ (cell.xiUpper : ℝ))
    (hLoEq : dyadicReal hLoM hLoE = (cell.atlasHLower : ℝ))
    (hHiEq : dyadicReal hHiM hHiE = (cell.atlasHUpper : ℝ))
    (hpHiEq : dyadicReal pHiM pHiE = (cell.atlasPUpper : ℝ))
    (hiLo : -(cell.invariantRadius : ℝ) ≤ dyadicReal iLoM iLoE)
    (hiHi : dyadicReal iHiM iHiE ≤ (cell.invariantRadius : ℝ)) :
    ScalarAtlasCellData (n : ℝ) cell := by
  have hvalid' := hvalid
  unfold InvariantTubeRecurrenceCellQ.Valid at hvalid'
  obtain ⟨hn3Q, -, -, -, -, hHLo0Q, -⟩ := hvalid'
  have hHLo0 : (0 : ℝ) < (cell.atlasHLower : ℝ) := by exact_mod_cast hHLo0Q
  have hxiR : (0 : ℝ) < (cell.xiLower : ℝ) := by exact_mod_cast hxi
  have hcell := cell_hull_contains (a := (cell.xiLower : ℝ))
    (b := (cell.xiUpper : ℝ)) hHullLo hHullHi
  have hboundsH := le_of_dCenteredFitsB hfitsH hnContains hcell hCa hCb
  have hboundsP := le_of_dCenteredFitsB hfitsP hnContains hcell hCa hCb
  have hboundsI := le_of_dCenteredFitsB hfitsI hnContains hcell hCa hCb
  have hderiv : ∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      HasDerivAt (fun y => obs.h.eval (n : ℝ) y)
        (obs.hXi.eval (n : ℝ) t) t := by
    intro t ht
    have hsafe := invSafe_of_fixedEval_isSome hnContains (hcell t ht)
      obs.h (fixedEval_isSome_of_dCenteredFitsB hfitsH)
    exact (hasDerivAt_eval_dCoord obs.h hsafe).congr_deriv (hderivId t)
  exact ScalarAtlasCellData.ofPointwiseBounds hvalid hxi hbranchEq
    (fun t => obs.h.eval (n : ℝ) t) (fun t => obs.hXi.eval (n : ℝ) t)
    (fun t ht => (hderiv t ht).continuousAt.continuousWithinAt)
    (fun t ht => (hderiv t ⟨ht.1, ht.2.le⟩).hasDerivWithinAt)
    (fun t ht => hLoEq ▸ (hboundsH t ht).1)
    (fun t ht => hHiEq ▸ (hboundsH t ht).2)
    (fun t ht => hpHiEq ▸ (hboundsP t ht).2)
    (by
      intro t ht
      have htpos : (0 : ℝ) < t := hxiR.trans_le ht.1
      have hhpos : (0 : ℝ) < obs.h.eval (n : ℝ) t := by
        have hlow := (hboundsH t ht).1
        rw [hLoEq] at hlow
        linarith
      rw [← hinvId t (ne_of_gt htpos) (ne_of_gt hhpos)]
      exact abs_le_of_dyadic_bounds (hboundsI t ht).1 (hboundsI t ht).2
        hiLo hiHi)

/-- Reciprocal membership: physical points of the cell map into the closed
reversed hull. -/
private theorem inv_mem_reversed {a b t : ℝ} (ha : 0 < a)
    (ht : t ∈ Icc a b) : t⁻¹ ∈ Icc b⁻¹ a⁻¹ := by
  have htpos : 0 < t := lt_of_lt_of_le ha ht.1
  constructor
  · have h := one_div_le_one_div_of_le htpos ht.2
    simpa [one_div] using h
  · have h := one_div_le_one_div_of_le ha ht.1
    simpa [one_div] using h

/-- **Reciprocal-coordinate assembler (tail chart).**  Certificates are
stated on the `z`-hull `[xiUpper⁻¹, xiLower⁻¹]`; the assembler produces the
physical-coordinate witness by the chain rule through `ξ ↦ ξ⁻¹`. -/
noncomputable def scalarAtlasCellData_of_tail
    {n : ℚ} {cell : InvariantTubeRecurrenceCellQ} (obs : DObservables)
    (hvalid : cell.Valid n) (hxi : 0 < cell.xiLower)
    (hbranchEq : cell.branchLower =
      (n - 2) + cell.atlasHLower - cell.xiLower * cell.atlasPUpper)
    (hderivId : ∀ z : ℝ, obs.hXi.eval (n : ℝ) z =
      -(z * z) * ((obs.h.dCoord).eval (n : ℝ) z))
    (hinvId : ∀ z : ℝ, z ≠ 0 → obs.h.eval (n : ℝ) z ≠ 0 →
      obs.invariantError.eval (n : ℝ) z =
        bryantFirstIntegral (n : ℝ) z⁻¹ (obs.h.eval (n : ℝ) z)
          (obs.hXi.eval (n : ℝ) z) - 1)
    {nRange cellRange : MPFIKernel.MPFIFixedCentered.Interval} {center : Int}
    {hLoM hHiM pLoM pHiM iLoM iHiM : Int}
    {hLoE hHiE pLoE pHiE iLoE iHiE : Nat}
    (hfitsH : dCenteredFitsB nRange cellRange center obs.h
      hLoM hLoE hHiM hHiE = true)
    (hfitsP : dCenteredFitsB nRange cellRange center obs.hXi
      pLoM pLoE pHiM pHiE = true)
    (hfitsI : dCenteredFitsB nRange cellRange center obs.invariantError
      iLoM iLoE iHiM iHiE = true)
    (hnContains : (toRat nRange).Contains ((n : ℚ) : ℝ))
    (hHullLo : scaledReal cellRange.lower ≤ ((cell.xiUpper : ℝ))⁻¹)
    (hHullHi : ((cell.xiLower : ℝ))⁻¹ ≤ scaledReal cellRange.upper)
    (hCa : ((cell.xiUpper : ℝ))⁻¹ ≤ scaledReal center)
    (hCb : scaledReal center ≤ ((cell.xiLower : ℝ))⁻¹)
    (hLoEq : dyadicReal hLoM hLoE = (cell.atlasHLower : ℝ))
    (hHiEq : dyadicReal hHiM hHiE = (cell.atlasHUpper : ℝ))
    (hpHiEq : dyadicReal pHiM pHiE = (cell.atlasPUpper : ℝ))
    (hiLo : -(cell.invariantRadius : ℝ) ≤ dyadicReal iLoM iLoE)
    (hiHi : dyadicReal iHiM iHiE ≤ (cell.invariantRadius : ℝ)) :
    ScalarAtlasCellData (n : ℝ) cell := by
  have hvalid' := hvalid
  unfold InvariantTubeRecurrenceCellQ.Valid at hvalid'
  obtain ⟨hn3Q, -, -, -, -, hHLo0Q, -⟩ := hvalid'
  have hHLo0 : (0 : ℝ) < (cell.atlasHLower : ℝ) := by exact_mod_cast hHLo0Q
  have hxiR : (0 : ℝ) < (cell.xiLower : ℝ) := by exact_mod_cast hxi
  have hcellZ := cell_hull_contains (a := ((cell.xiUpper : ℝ))⁻¹)
    (b := ((cell.xiLower : ℝ))⁻¹) hHullLo hHullHi
  have hboundsH := le_of_dCenteredFitsB hfitsH hnContains hcellZ hCa hCb
  have hboundsP := le_of_dCenteredFitsB hfitsP hnContains hcellZ hCa hCb
  have hboundsI := le_of_dCenteredFitsB hfitsI hnContains hcellZ hCa hCb
  -- Physical points and their reciprocal images.
  have hmem : ∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      t⁻¹ ∈ Icc ((cell.xiUpper : ℝ))⁻¹ ((cell.xiLower : ℝ))⁻¹ :=
    fun t ht => inv_mem_reversed hxiR ht
  have hderivZ : ∀ z ∈ Icc ((cell.xiUpper : ℝ))⁻¹ ((cell.xiLower : ℝ))⁻¹,
      HasDerivAt (fun y => obs.h.eval (n : ℝ) y)
        ((obs.h.dCoord).eval (n : ℝ) z) z := by
    intro z hz
    exact hasDerivAt_eval_dCoord obs.h
      (invSafe_of_fixedEval_isSome hnContains (hcellZ z hz) obs.h
        (fixedEval_isSome_of_dCenteredFitsB hfitsH))
  have hderiv : ∀ t ∈ Icc (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      HasDerivAt (fun y => obs.h.eval (n : ℝ) y⁻¹)
        (obs.hXi.eval (n : ℝ) t⁻¹) t := by
    intro t ht
    have htpos : (0 : ℝ) < t := hxiR.trans_le ht.1
    have hchain := (hderivZ t⁻¹ (hmem t ht)).comp t
      (hasDerivAt_inv (ne_of_gt htpos))
    apply hchain.congr_deriv
    rw [hderivId t⁻¹]
    field_simp
  exact ScalarAtlasCellData.ofPointwiseBounds hvalid hxi hbranchEq
    (fun t => obs.h.eval (n : ℝ) t⁻¹) (fun t => obs.hXi.eval (n : ℝ) t⁻¹)
    (fun t ht => (hderiv t ht).continuousAt.continuousWithinAt)
    (fun t ht => (hderiv t ⟨ht.1, ht.2.le⟩).hasDerivWithinAt)
    (fun t ht => hLoEq ▸ (hboundsH t⁻¹ (hmem t ht)).1)
    (fun t ht => hHiEq ▸ (hboundsH t⁻¹ (hmem t ht)).2)
    (fun t ht => hpHiEq ▸ (hboundsP t⁻¹ (hmem t ht)).2)
    (by
      intro t ht
      have htpos : (0 : ℝ) < t := hxiR.trans_le ht.1
      have hzne : t⁻¹ ≠ 0 := inv_ne_zero (ne_of_gt htpos)
      have hhpos : (0 : ℝ) < obs.h.eval (n : ℝ) t⁻¹ := by
        have hlow := (hboundsH t⁻¹ (hmem t ht)).1
        rw [hLoEq] at hlow
        linarith
      have hid := hinvId t⁻¹ hzne (ne_of_gt hhpos)
      rw [inv_inv] at hid
      rw [← hid]
      exact abs_le_of_dyadic_bounds (hboundsI t⁻¹ (hmem t ht)).1
        (hboundsI t⁻¹ (hmem t ht)).2 hiLo hiHi)

end BryantVerification
