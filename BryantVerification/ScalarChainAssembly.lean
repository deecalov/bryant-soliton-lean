import BryantVerification.ScalarTipChain
import BryantVerification.ScalarChainSolution
import BryantVerification.ScalarPhysicalViability
import BryantVerification.ScalarChainUniqueness

/-!
# Generic glue for instantiating the certified scalar chain

Everything a per-dimension instantiation of `scalarTipChain` needs beyond
the generated families themselves:

* `atlasH`-projection lemmas for the three dyadic assemblers, so the mass
  hjump theorems (stated on observable evaluations) apply to the assembled
  `ScalarAtlasCellData`/`TipScalarAtlasCellData` witnesses;
* the `Ioo`-form contraction transfer for the singular starting cell;
* index-function accessors over a kernel-checked `PathValid` list: cell
  lookup, validity, adjacency, positivity of the interior `xiLower`s, the
  starting-cell facts, and the strict entry-radius mass fact.

The assemblers destructure the `Valid` proposition before building the
structure, so their projections do not reduce definitionally on an opaque
validity proof; the projection lemmas below recover the reduction by
destructuring the proof in the goal first.
-/

namespace BryantVerification

open Set
open MPFIKernel.MPFICompactCertificate
open MPFIKernel.DyadicCentered
open MPFIKernel.DyadicCentered.DExpr

/-! ## Projection lemmas for the dyadic assemblers -/

theorem scalarAtlasCellData_of_direct_atlasH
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
    (scalarAtlasCellData_of_direct obs hvalid hxi hbranchEq hderivId hinvId
        hfitsH hfitsP hfitsI hnContains hHullLo hHullHi hCa hCb
        hLoEq hHiEq hpHiEq hiLo hiHi).atlasH =
      fun t => obs.h.eval (n : ℝ) t := by
  unfold scalarAtlasCellData_of_direct ScalarAtlasCellData.ofPointwiseBounds
  obtain ⟨h1, h2, h3, h4, h5, h6, h7, h8, h9, h10, h11, h12, h13, h14, h15,
    h16, h17, h18, h19, h20, h21, h22, h23, h24, h25, h26, h27, h28, h29,
    h30, h31, h32, h33⟩ := hvalid
  rfl

theorem scalarAtlasCellData_of_tail_atlasH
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
    (scalarAtlasCellData_of_tail obs hvalid hxi hbranchEq hderivId hinvId
        hfitsH hfitsP hfitsI hnContains hHullLo hHullHi hCa hCb
        hLoEq hHiEq hpHiEq hiLo hiHi).atlasH =
      fun t => obs.h.eval (n : ℝ) t⁻¹ := by
  unfold scalarAtlasCellData_of_tail ScalarAtlasCellData.ofPointwiseBounds
  obtain ⟨h1, h2, h3, h4, h5, h6, h7, h8, h9, h10, h11, h12, h13, h14, h15,
    h16, h17, h18, h19, h20, h21, h22, h23, h24, h25, h26, h27, h28, h29,
    h30, h31, h32, h33⟩ := hvalid
  rfl

theorem tipScalarAtlasCellData_of_direct_atlasH
    {n : ℚ} {cell : InvariantTubeRecurrenceCellQ} (obs : DObservables)
    (hvalid : cell.Valid n) (hxiZero : cell.xiLower = 0)
    (hbranchEq : cell.branchLower =
      (n - 2) + cell.atlasHLower - cell.xiLower * cell.atlasPUpper)
    (hderivId : ∀ x : ℝ,
      (obs.h.dCoord).eval (n : ℝ) x = obs.hXi.eval (n : ℝ) x)
    (hinvId : ∀ x : ℝ, x ≠ 0 → obs.h.eval (n : ℝ) x ≠ 0 →
      obs.invariantError.eval (n : ℝ) x =
        bryantFirstIntegral (n : ℝ) x (obs.h.eval (n : ℝ) x)
          (obs.hXi.eval (n : ℝ) x) - 1)
    (hstartId : obs.h.eval (n : ℝ) 0 = 1)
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
    (tipScalarAtlasCellData_of_direct obs hvalid hxiZero hbranchEq
        hderivId hinvId hstartId hfitsH hfitsP hfitsI hnContains
        hHullLo hHullHi hCa hCb hLoEq hHiEq hpHiEq hiLo hiHi).atlasH =
      fun t => obs.h.eval (n : ℝ) t := by
  unfold tipScalarAtlasCellData_of_direct TipScalarAtlasCellData.ofPointwiseBounds
  obtain ⟨h1, h2, h3, h4, h5, h6, h7, h8, h9, h10, h11, h12, h13, h14, h15,
    h16, h17, h18, h19, h20, h21, h22, h23, h24, h25, h26, h27, h28, h29,
    h30, h31, h32, h33⟩ := hvalid
  rfl

/-! ## Contraction transfer for the singular starting cell -/

/-- `Ioo`-form of `contraction_of_endpointAligned` for the starting cell:
the certified endpoint contraction needs a positive coordinate, which on the
open interval of a `xiLower = 0` cell holds automatically. -/
theorem contraction_of_endpointAligned_tip
    {n : ℚ} {cell : InvariantTubeRecurrenceCellQ}
    {endpoint : RationalizedInvariantContractionCellQ}
    (hendpoint : endpoint.Valid n) (halign : EndpointAligned cell endpoint)
    (hxiZero : cell.xiLower = 0) :
    ∀ t ∈ Ioo (cell.xiLower : ℝ) (cell.xiUpper : ℝ),
      ∀ h₁ ∈ Icc (cell.expandedHLower : ℝ) (cell.expandedHUpper : ℝ),
        ∀ h₂ ∈ Icc (cell.expandedHLower : ℝ) (cell.expandedHUpper : ℝ),
          (h₁ - h₂) *
              (unitFirstIntegralSlope (n : ℝ) t h₁ -
                unitFirstIntegralSlope (n : ℝ) t h₂) ≤
            -(cell.contraction : ℝ) * (h₁ - h₂) ^ 2 := by
  obtain ⟨hxiL, hxiU, hhL, hhU, _hDh, hlam⟩ := halign
  have hreal := hendpoint.toReal
  intro t ht h₁ hh₁ h₂ hh₂
  have hxiPos : (0 : ℝ) < t := by
    have hlow : ((cell.xiLower : ℚ) : ℝ) = 0 := by rw [hxiZero]; norm_num
    rw [← hlow]
    exact ht.1
  have htCell : t ∈ Icc endpoint.toReal.xiLower endpoint.toReal.xiUpper := by
    simp only [hxiL, hxiU]
    exact ⟨le_of_lt ht.1, le_of_lt ht.2⟩
  have hbox : ∀ y : ℝ,
      y ∈ Icc (cell.expandedHLower : ℝ) (cell.expandedHUpper : ℝ) →
      y ∈ Icc endpoint.toReal.hLower endpoint.toReal.hUpper := by
    intro y hy
    simp only [hhL, hhU]
    exact hy
  have hstep := hreal.strongContraction htCell hxiPos h₁ (hbox h₁ hh₁)
    h₂ (hbox h₂ hh₂)
  have hlamEq : endpoint.toReal.lambda = (cell.contraction : ℝ) := by
    simp only [hlam]
  rwa [hlamEq] at hstep

/-! ## Index accessors over a kernel-checked path -/

namespace ChainIndex

open InvariantTubeRecurrenceCellQ

variable {n : ℚ} {cells : List InvariantTubeRecurrenceCellQ}
  {c₀ : InvariantTubeRecurrenceCellQ}

/-- Total cell lookup with an arbitrary fallback. -/
def cellAt (cells : List InvariantTubeRecurrenceCellQ)
    (c₀ : InvariantTubeRecurrenceCellQ) (i : ℕ) :
    InvariantTubeRecurrenceCellQ :=
  (cells[i]?).getD c₀

theorem cellAt_eq {i : ℕ} (h : i < cells.length) :
    cellAt cells c₀ i = cells[i] := by
  simp [cellAt, List.getElem?_eq_getElem h]

theorem valid_at (hpath : PathValid n cells) {i : ℕ}
    (h : i < cells.length) : (cellAt cells c₀ i).Valid n := by
  rw [cellAt_eq h]
  exact hpath.1 _ (List.getElem_mem _)

theorem adjacent_at (hpath : PathValid n cells) {i : ℕ}
    (h : i + 1 < cells.length) :
    Adjacent (cellAt cells c₀ i) (cellAt cells c₀ (i + 1)) := by
  rw [cellAt_eq (Nat.lt_of_succ_lt h), cellAt_eq h]
  exact List.isChain_iff_getElem.mp hpath.2.1 i h

theorem xiLower_pos_at (hpath : PathValid n cells) {i : ℕ}
    (h : i + 1 < cells.length) :
    0 < (cellAt cells c₀ (i + 1)).xiLower := by
  obtain ⟨-, hxiEq, -, -⟩ := adjacent_at (c₀ := c₀) hpath h
  have hv := valid_at (c₀ := c₀) hpath (Nat.lt_of_succ_lt h)
  obtain ⟨-, hxi0, hxiOrder, -⟩ := hv
  rw [hxiEq]
  exact lt_of_le_of_lt hxi0 hxiOrder

theorem head_facts (hpath : PathValid n cells) (hne : cells ≠ []) :
    (cellAt cells c₀ 0).xiLower = 0 ∧
      (cellAt cells c₀ 0).radiusAtEntry = 0 := by
  obtain ⟨first, hhead, -, hxiZero, -, hentry⟩ := hpath.2.2.1
  have hlen : 0 < cells.length := List.length_pos_iff.mpr hne
  have hfirst : first = cells[0] := by
    rw [List.head?_eq_getElem?, List.getElem?_eq_getElem hlen] at hhead
    exact (Option.some.inj hhead).symm
  rw [cellAt_eq hlen, ← hfirst]
  exact ⟨hxiZero, hentry⟩

/-- The strict entry-radius mass check. -/
def entryStrictB (c : InvariantTubeRecurrenceCellQ) : Bool :=
  decide (c.radiusAtEntry < c.bootstrapRadius)

theorem entryStrict_at (hall : cells.all entryStrictB = true) {i : ℕ}
    (h : i < cells.length) :
    (cellAt cells c₀ i).radiusAtEntry <
      (cellAt cells c₀ i).bootstrapRadius := by
  rw [cellAt_eq h]
  exact of_decide_eq_true
    ((List.all_eq_true.mp hall) _ (List.getElem_mem _))

/-- Endpoint-certificate access along the attachment. -/
theorem endpoint_contraction_at
    {endpoints : List RationalizedInvariantContractionCellQ}
    (hforall : List.Forall₂ EndpointAligned cells endpoints)
    (hallValid : endpoints.all
      (RationalizedInvariantContractionCellQ.validB n) = true)
    {i : ℕ} (hrec : i < cells.length)
    (hxi : 0 < (cellAt cells c₀ i).xiLower) :
    ∀ t ∈ Icc ((cellAt cells c₀ i).xiLower : ℝ)
        ((cellAt cells c₀ i).xiUpper : ℝ),
      ∀ h₁ ∈ Icc ((cellAt cells c₀ i).expandedHLower : ℝ)
          ((cellAt cells c₀ i).expandedHUpper : ℝ),
        ∀ h₂ ∈ Icc ((cellAt cells c₀ i).expandedHLower : ℝ)
            ((cellAt cells c₀ i).expandedHUpper : ℝ),
          (h₁ - h₂) *
              (unitFirstIntegralSlope (n : ℝ) t h₁ -
                unitFirstIntegralSlope (n : ℝ) t h₂) ≤
            -((cellAt cells c₀ i).contraction : ℝ) * (h₁ - h₂) ^ 2 := by
  have hend : i < endpoints.length := hforall.length_eq ▸ hrec
  have halign : EndpointAligned cells[i] endpoints[i] := by
    simpa using hforall.get hrec hend
  have hvalid : (endpoints[i]).Valid n :=
    RationalizedInvariantContractionCellQ.validB_eq_true_iff.mp
      ((List.all_eq_true.mp hallValid) endpoints[i] (List.getElem_mem hend))
  rw [cellAt_eq hrec]
  exact contraction_of_endpointAligned hvalid halign
    (by rw [cellAt_eq hrec] at hxi; exact hxi)

/-- The certified endpoint cell attached to one chain index, with its own
validity.  This is what the slope-Lipschitz constant is read from. -/
theorem endpoint_data_at
    {endpoints : List RationalizedInvariantContractionCellQ}
    (hforall : List.Forall₂ EndpointAligned cells endpoints)
    (hallValid : endpoints.all
      (RationalizedInvariantContractionCellQ.validB n) = true)
    {i : ℕ} (hrec : i < cells.length) :
    ∃ e : RationalizedInvariantContractionCellQ,
      e.Valid n ∧ EndpointAligned (cellAt cells c₀ i) e := by
  have hend : i < endpoints.length := hforall.length_eq ▸ hrec
  have halign : EndpointAligned cells[i] endpoints[i] := by
    simpa using hforall.get hrec hend
  have hvalid : (endpoints[i]).Valid n :=
    RationalizedInvariantContractionCellQ.validB_eq_true_iff.mp
      ((List.all_eq_true.mp hallValid) endpoints[i] (List.getElem_mem hend))
  exact ⟨endpoints[i], hvalid, by rw [cellAt_eq hrec]; exact halign⟩

/-- Endpoint-certificate access for the singular starting cell. -/
theorem endpoint_contraction_tip
    {endpoints : List RationalizedInvariantContractionCellQ}
    (hforall : List.Forall₂ EndpointAligned cells endpoints)
    (hallValid : endpoints.all
      (RationalizedInvariantContractionCellQ.validB n) = true)
    (hne : cells ≠ [])
    (hxiZero : (cellAt cells c₀ 0).xiLower = 0) :
    ∀ t ∈ Ioo ((cellAt cells c₀ 0).xiLower : ℝ)
        ((cellAt cells c₀ 0).xiUpper : ℝ),
      ∀ h₁ ∈ Icc ((cellAt cells c₀ 0).expandedHLower : ℝ)
          ((cellAt cells c₀ 0).expandedHUpper : ℝ),
        ∀ h₂ ∈ Icc ((cellAt cells c₀ 0).expandedHLower : ℝ)
            ((cellAt cells c₀ 0).expandedHUpper : ℝ),
          (h₁ - h₂) *
              (unitFirstIntegralSlope (n : ℝ) t h₁ -
                unitFirstIntegralSlope (n : ℝ) t h₂) ≤
            -((cellAt cells c₀ 0).contraction : ℝ) * (h₁ - h₂) ^ 2 := by
  have hrec : 0 < cells.length := List.length_pos_iff.mpr hne
  have hend : 0 < endpoints.length := hforall.length_eq ▸ hrec
  have halign : EndpointAligned cells[0] endpoints[0] := by
    simpa using hforall.get hrec hend
  have hvalid : (endpoints[0]).Valid n :=
    RationalizedInvariantContractionCellQ.validB_eq_true_iff.mp
      ((List.all_eq_true.mp hallValid) endpoints[0] (List.getElem_mem hend))
  rw [cellAt_eq hrec]
  exact contraction_of_endpointAligned_tip hvalid halign
    (by rw [cellAt_eq hrec] at hxiZero; exact hxiZero)

/-- Every cell of a certified path lies below the terminal coordinate. -/
theorem xiUpper_le_400 (hpath : PathValid n cells) {i : ℕ}
    (h : i < cells.length) : (cellAt cells c₀ i).xiUpper ≤ 400 := by
  obtain ⟨last, hlast, h400⟩ := hpath.2.2.2
  -- Backward induction on the distance to the end of the chain.
  suffices hstep : ∀ k i, i + k = cells.length - 1 → i < cells.length →
      (cellAt cells c₀ i).xiUpper ≤ 400 by
    exact hstep (cells.length - 1 - i) i (by omega) h
  intro k
  induction k with
  | zero =>
      intro i hik hi
      have hi' : i = cells.length - 1 := by omega
      have hlastEq : last = cells[i] := by
        rw [List.getLast?_eq_getElem? ] at hlast
        rw [List.getElem?_eq_getElem (by omega)] at hlast
        have := Option.some.inj hlast
        rw [← this]
        congr 1
        omega
      rw [cellAt_eq hi, ← hlastEq, h400]
  | succ k ih =>
      intro i hik hi
      have hsucc : i + 1 < cells.length := by omega
      obtain ⟨-, hxiEq, -, -⟩ := adjacent_at (c₀ := c₀) hpath hsucc
      have hvnext := valid_at (c₀ := c₀) hpath hsucc
      obtain ⟨-, -, hxiOrder, -⟩ := hvnext
      have hnext := ih (i + 1) (by omega) hsucc
      calc (cellAt cells c₀ i).xiUpper
          = (cellAt cells c₀ (i + 1)).xiLower := hxiEq.symm
        _ ≤ (cellAt cells c₀ (i + 1)).xiUpper := le_of_lt hxiOrder
        _ ≤ 400 := hnext

/-- Every cell of a certified path starts at a nonnegative coordinate. -/
theorem xiLower_nonneg_at (hpath : PathValid n cells) {i : ℕ}
    (h : i < cells.length) : 0 ≤ (cellAt cells c₀ i).xiLower := by
  have hv := valid_at (c₀ := c₀) hpath h
  obtain ⟨-, hxi0, -⟩ := hv
  exact hxi0

/-- The certified path ends exactly at the terminal coordinate. -/
theorem last_facts (hpath : PathValid n cells) (hne : cells ≠ []) :
    (cellAt cells c₀ (cells.length - 1)).xiUpper = 400 := by
  obtain ⟨last, hlast, h400⟩ := hpath.2.2.2
  have hlen : 0 < cells.length := List.length_pos_iff.mpr hne
  have hlastEq : last = cells[cells.length - 1] := by
    rw [List.getLast?_eq_getElem?,
      List.getElem?_eq_getElem (by omega)] at hlast
    exact (Option.some.inj hlast).symm
  rw [cellAt_eq (by omega), ← hlastEq, h400]

/-! ### The chain covers its physical range -/

private theorem cover_aux (hpath : PathValid n cells) (hne : cells ≠ [])
    {t : ℝ} (ht0 : 0 ≤ t) :
    ∀ k, k < cells.length →
      t < ((cellAt cells c₀ k).xiUpper : ℝ) →
      ∃ i, i ≤ k ∧ ((cellAt cells c₀ i).xiLower : ℝ) ≤ t ∧
        t < ((cellAt cells c₀ i).xiUpper : ℝ) := by
  intro k
  induction k with
  | zero =>
      intro _ ht
      refine ⟨0, le_rfl, ?_, ht⟩
      have hzero := (head_facts (c₀ := c₀) hpath hne).1
      rw [hzero]
      simpa using ht0
  | succ m ih =>
      intro hk ht
      by_cases hcase : t < ((cellAt cells c₀ m).xiUpper : ℝ)
      · obtain ⟨i, hi, h1, h2⟩ := ih (Nat.lt_of_succ_lt hk) hcase
        exact ⟨i, le_trans hi (Nat.le_succ m), h1, h2⟩
      · refine ⟨m + 1, le_rfl, ?_, ht⟩
        obtain ⟨-, hxiEq, -, -⟩ := adjacent_at (c₀ := c₀) hpath hk
        rw [hxiEq]
        exact not_lt.mp hcase

/-- Every interior coordinate of the physical range lies in one cell. -/
theorem cover_Ico (hpath : PathValid n cells) (hne : cells ≠ [])
    {t : ℝ} (ht0 : 0 ≤ t) (ht400 : t < 400) :
    ∃ i, i < cells.length ∧
      ((cellAt cells c₀ i).xiLower : ℝ) ≤ t ∧
        t < ((cellAt cells c₀ i).xiUpper : ℝ) := by
  have hlen : 0 < cells.length := List.length_pos_iff.mpr hne
  have hlast := last_facts (c₀ := c₀) hpath hne
  obtain ⟨i, hi, h1, h2⟩ :=
    cover_aux (c₀ := c₀) hpath hne ht0 (cells.length - 1) (by omega)
      (by rw [hlast]; exact_mod_cast ht400)
  exact ⟨i, by omega, h1, h2⟩

/-- Every coordinate of the physical range lies in one closed cell. -/
theorem cover_Icc (hpath : PathValid n cells) (hne : cells ≠ [])
    {t : ℝ} (ht0 : 0 ≤ t) (ht400 : t ≤ 400) :
    ∃ i, i < cells.length ∧
      ((cellAt cells c₀ i).xiLower : ℝ) ≤ t ∧
        t ≤ ((cellAt cells c₀ i).xiUpper : ℝ) := by
  have hlen : 0 < cells.length := List.length_pos_iff.mpr hne
  rcases lt_or_eq_of_le ht400 with hlt | heq
  · obtain ⟨i, hi, h1, h2⟩ := cover_Ico (c₀ := c₀) hpath hne ht0 hlt
    exact ⟨i, hi, h1, h2.le⟩
  · refine ⟨cells.length - 1, by omega, ?_, ?_⟩
    · have hlast := last_facts (c₀ := c₀) hpath hne
      have hv := valid_at (c₀ := c₀) hpath (show cells.length - 1 < cells.length
        by omega)
      obtain ⟨-, -, horder, -⟩ := hv
      have hQ : (cellAt cells c₀ (cells.length - 1)).xiLower < 400 := by
        rw [← hlast]; exact horder
      have hR : ((cellAt cells c₀ (cells.length - 1)).xiLower : ℝ) <
          (400 : ℝ) := by exact_mod_cast hQ
      rw [heq]
      exact hR.le
    · have hlast := last_facts (c₀ := c₀) hpath hne
      rw [hlast, heq]
      norm_num

/-! ### Global margins of a whole path -/

/-- Boolean check of a uniform lower bound on the height margins. -/
def heightMarginB (lo : ℚ) (c : InvariantTubeRecurrenceCellQ) : Bool :=
  decide (lo ≤ c.hMargin)

/-- Boolean check of a uniform lower bound on the away-tip slope margins.
The singular starting cell is admitted through its `xiLower = 0` branch. -/
def slopeMarginB (lo : ℚ) (c : InvariantTubeRecurrenceCellQ) : Bool :=
  decide (c.xiLower = 0 ∨ lo ≤ c.pMargin)

theorem heightMargin_at {lo : ℚ} (hall : cells.all (heightMarginB lo) = true)
    {i : ℕ} (h : i < cells.length) :
    lo ≤ (cellAt cells c₀ i).hMargin := by
  rw [cellAt_eq h]
  exact of_decide_eq_true
    ((List.all_eq_true.mp hall) _ (List.getElem_mem _))

theorem slopeMargin_at {lo : ℚ} (hall : cells.all (slopeMarginB lo) = true)
    {i : ℕ} (h : i < cells.length)
    (hxi : 0 < (cellAt cells c₀ i).xiLower) :
    lo ≤ (cellAt cells c₀ i).pMargin := by
  rw [cellAt_eq h] at hxi ⊢
  have hdisj := of_decide_eq_true
    ((List.all_eq_true.mp hall) _ (List.getElem_mem h))
  exact hdisj.resolve_left (ne_of_gt hxi)

end ChainIndex

end BryantVerification
