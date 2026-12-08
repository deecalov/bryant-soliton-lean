import BryantVerification.MPFISelectorGeometryCore

/-!
# Fixed boundary domains and the semantic centered-boundary handoff

This module checks only finite selector/domain data.  In particular, a true
Boolean below does not turn a fixed-point replay into a Taylor certificate.
The final theorem therefore takes one explicit `CenteredRowProgramCertificate`
for every checked boundary case before concluding the semantic
`CenteredBoundaryCompatible` proposition.
-/

namespace BryantVerification.MPFIKernel.MPFICenteredBoundaryCompatibility

open BryantVerification.MPFIKernel.MPFIRowFormat
open BryantVerification.MPFIKernel.MPFISelector
open BryantVerification.MPFIKernel.MPFISelector.SelectorCuts
open BryantVerification.MPFIKernel.MPFISelectorGeometry
open BryantVerification.MPFIKernel.MPFIFixedCentered
open BryantVerification.MPFIKernel.MPFIEvaluator
open BryantVerification

/-- The four endpoint words of a generated fixed boundary replay.  The two
midpoint words are irrelevant to selector coverage and remain in the
arithmetic replay layer. -/
structure FixedBoundaryDomainCaseBits where
  address : LocalAddress
  domain : GeometryDomainBits
  deriving DecidableEq, Repr

/-- Generated boundary rectangles grouped by source row. -/
structure FixedBoundaryDomainRowBits where
  cases : List FixedBoundaryDomainCaseBits
  deriving DecidableEq, Repr

def bitsIntervalContainsB (outerLower outerUpper innerLower innerUpper : Nat) :
    Bool :=
  (binary64Scaled outerLower).ble (binary64Scaled innerLower) &&
    (binary64Scaled innerUpper).ble (binary64Scaled outerUpper)

theorem bitsIntervalContainsB_sound {outerLower outerUpper innerLower innerUpper : Nat}
    (h : bitsIntervalContainsB outerLower outerUpper innerLower innerUpper = true) :
    binary64Rat outerLower ≤ binary64Rat innerLower ∧
      binary64Rat innerUpper ≤ binary64Rat outerUpper := by
  simpa only [bitsIntervalContainsB, Bool.and_eq_true,
    ScaledDyadic.ble_eq_true_iff] using h

def directDomainContainsB (cuts : List Nat) (rangeLower rangeUpper index : Nat)
    (outerLower outerUpper : Nat) : Bool :=
  let inner := directSliceBits cuts rangeLower rangeUpper index
  bitsIntervalContainsB outerLower outerUpper inner.1 inner.2

theorem directDomainContainsB_sound {ratCuts : List ℚ} {bitCuts : List Nat}
    (hmatch : ratCuts = bitCuts.map binary64Rat)
    {rangeLower rangeUpper index outerLower outerUpper : Nat}
    (h : directDomainContainsB bitCuts rangeLower rangeUpper index
      outerLower outerUpper = true) :
    BryantVerification.MPFIKernel.MPFIEvaluator.ExactSplineProgram.ObservableExprs.IntervalSubset
      (directSlice ratCuts ⟨binary64Rat rangeLower, binary64Rat rangeUpper⟩ index)
      ⟨binary64Rat outerLower, binary64Rat outerUpper⟩ := by
  have hbits := bitsIntervalContainsB_sound h
  constructor
  · simpa only [directSliceBits_lower_toRat hmatch] using hbits.1
  · simpa only [directSliceBits_upper_toRat hmatch] using hbits.2

private theorem oneScaled_toRat :
    MPFIEvaluator.oneScaled.toRat = (1 : ℚ) := by
  norm_num [MPFIEvaluator.oneScaled, ScaledDyadic.toRat]

/-- For the lower blend endpoint either the direct x-slice already lies to
the right of the generated lower endpoint, or the generated endpoint is a
downward enclosure of the reciprocal upper z-cut. -/
def blendLowerCoveredB (tailCuts : List Nat) (outerLower xLower zCell : Nat) :
    Bool :=
  (binary64Scaled outerLower).ble (binary64Scaled xLower) ||
    match tailCuts[zCell]? with
    | none => false
    | some upperCut =>
        (MPFIEvaluator.scaledMul (binary64Scaled outerLower)
          (binary64Scaled upperCut)).ble MPFIEvaluator.oneScaled

/-- For the upper blend endpoint either the direct x-slice is already inside
the generated upper endpoint, or that endpoint is an upward enclosure of the
reciprocal lower z-cut. -/
def blendUpperCoveredB (tailCuts : List Nat) (outerUpper xUpper zCell : Nat) :
    Bool :=
  (binary64Scaled xUpper).ble (binary64Scaled outerUpper) ||
    match zCell with
    | 0 => false
    | index + 1 =>
        match tailCuts[index]? with
        | none => false
        | some lowerCut =>
            MPFIEvaluator.oneScaled.ble
              (MPFIEvaluator.scaledMul (binary64Scaled outerUpper)
                (binary64Scaled lowerCut))

private theorem blendLowerCoveredB_sound
    {ratCuts : List ℚ} {bitCuts : List Nat}
    (hmatch : ratCuts = bitCuts.map binary64Rat)
    (hcuts : ∀ cut ∈ bitCuts, (0 : ℚ) < binary64Rat cut)
    {rowLower rowUpper outerLower xLower zCell : Nat}
    (hrowPositive : (0 : ℚ) < binary64Rat rowLower)
    (h : blendLowerCoveredB bitCuts outerLower xLower zCell = true) :
    binary64Rat outerLower ≤
      max (binary64Rat xLower)
        ((directSlice ratCuts
          (reciprocalRange ⟨binary64Rat rowLower, binary64Rat rowUpper⟩)
          zCell).upper)⁻¹ := by
  have hor :
      (binary64Scaled outerLower).ble (binary64Scaled xLower) = true ∨
        (match bitCuts[zCell]? with
         | none => false
         | some upperCut =>
             (MPFIEvaluator.scaledMul (binary64Scaled outerLower)
               (binary64Scaled upperCut)).ble MPFIEvaluator.oneScaled) = true := by
    simpa only [blendLowerCoveredB, Bool.or_eq_true] using h
  rcases hor with hdirect | hreciprocal
  · exact (ScaledDyadic.ble_eq_true_iff _ _).mp hdirect |>.trans
      (le_max_left _ _)
  · cases hcut : bitCuts[zCell]? with
    | none => simp [hcut] at hreciprocal
    | some upperCut =>
        simp only [hcut] at hreciprocal
        obtain ⟨hcutIndex, hcutValue⟩ := List.getElem?_eq_some_iff.mp hcut
        have hcutMem : upperCut ∈ bitCuts := by
          rw [← hcutValue]
          exact List.get_mem bitCuts ⟨zCell, hcutIndex⟩
        have hcutPositive := hcuts upperCut hcutMem
        have hproduct :
            binary64Rat outerLower * binary64Rat upperCut ≤ 1 := by
          have := (ScaledDyadic.ble_eq_true_iff _ _).mp hreciprocal
          simpa only [scaledMul_toRat, oneScaled_toRat] using this
        have houterInv :
            binary64Rat outerLower ≤ (binary64Rat upperCut)⁻¹ := by
          rw [inv_eq_one_div, le_div_iff₀ hcutPositive]
          exact hproduct
        rw [hmatch]
        cases zCell with
        | zero =>
            simp only [directSlice, reciprocalRange, List.getElem?_map,
              hcut, Option.map_some]
            have hminPositive :
                (0 : ℚ) < min (binary64Rat rowLower)⁻¹
                  (binary64Rat upperCut) :=
              lt_min (inv_pos.mpr hrowPositive) hcutPositive
            have hinv : (binary64Rat upperCut)⁻¹ ≤
                (min (binary64Rat rowLower)⁻¹
                  (binary64Rat upperCut))⁻¹ :=
              (inv_le_inv₀ hcutPositive hminPositive).2 (min_le_right _ _)
            exact houterInv.trans hinv |>.trans (le_max_right _ _)
        | succ index =>
            simp only [directSlice, reciprocalRange, List.getElem?_map,
              hcut, Option.map_some]
            have hminPositive :
                (0 : ℚ) < min (binary64Rat rowLower)⁻¹
                  (binary64Rat upperCut) :=
              lt_min (inv_pos.mpr hrowPositive) hcutPositive
            have hinv : (binary64Rat upperCut)⁻¹ ≤
                (min (binary64Rat rowLower)⁻¹
                  (binary64Rat upperCut))⁻¹ :=
              (inv_le_inv₀ hcutPositive hminPositive).2 (min_le_right _ _)
            exact houterInv.trans hinv |>.trans (le_max_right _ _)

private theorem blendUpperCoveredB_sound
    {ratCuts : List ℚ} {bitCuts : List Nat}
    (hmatch : ratCuts = bitCuts.map binary64Rat)
    (hcuts : ∀ cut ∈ bitCuts, (0 : ℚ) < binary64Rat cut)
    {rowLower rowUpper outerUpper xUpper zCell : Nat}
    (hrowUpperPositive : (0 : ℚ) < binary64Rat rowUpper)
    (h : blendUpperCoveredB bitCuts outerUpper xUpper zCell = true) :
    min (binary64Rat xUpper)
        ((directSlice ratCuts
          (reciprocalRange ⟨binary64Rat rowLower, binary64Rat rowUpper⟩)
          zCell).lower)⁻¹ ≤
      binary64Rat outerUpper := by
  cases zCell with
  | zero =>
      have hdirect :
          (binary64Scaled xUpper).ble (binary64Scaled outerUpper) = true := by
        simpa only [blendUpperCoveredB, Bool.or_false] using h
      exact (min_le_left _ _).trans
        ((ScaledDyadic.ble_eq_true_iff _ _).mp hdirect)
  | succ index =>
      have hor :
          (binary64Scaled xUpper).ble (binary64Scaled outerUpper) = true ∨
            (match bitCuts[index]? with
             | none => false
             | some lowerCut =>
                 MPFIEvaluator.oneScaled.ble
                   (MPFIEvaluator.scaledMul (binary64Scaled outerUpper)
                     (binary64Scaled lowerCut))) = true := by
        simpa only [blendUpperCoveredB, Bool.or_eq_true] using h
      rcases hor with hdirect | hreciprocal
      · exact (min_le_left _ _).trans
          ((ScaledDyadic.ble_eq_true_iff _ _).mp hdirect)
      ·
        cases hcut : bitCuts[index]? with
        | none => simp [hcut] at hreciprocal
        | some lowerCut =>
            simp only [hcut] at hreciprocal
            obtain ⟨hcutIndex, hcutValue⟩ := List.getElem?_eq_some_iff.mp hcut
            have hcutMem : lowerCut ∈ bitCuts := by
              rw [← hcutValue]
              exact List.get_mem bitCuts ⟨index, hcutIndex⟩
            have hcutPositive := hcuts lowerCut hcutMem
            have hproduct :
                1 ≤ binary64Rat outerUpper * binary64Rat lowerCut := by
              have := (ScaledDyadic.ble_eq_true_iff _ _).mp hreciprocal
              simpa only [scaledMul_toRat, oneScaled_toRat] using this
            have hinvOuter :
                (binary64Rat lowerCut)⁻¹ ≤ binary64Rat outerUpper := by
              rw [inv_eq_one_div, div_le_iff₀ hcutPositive]
              exact hproduct
            have hratCut : ratCuts[index]? =
                some (binary64Rat lowerCut) := by
              rw [hmatch, List.getElem?_map, hcut]
              rfl
            simp only [directSlice, reciprocalRange, hratCut]
            have hrowInvPositive :
                (0 : ℚ) < (binary64Rat rowUpper)⁻¹ :=
              inv_pos.mpr hrowUpperPositive
            have hmaxPositive :
                (0 : ℚ) < max (binary64Rat rowUpper)⁻¹
                  (binary64Rat lowerCut) :=
              hrowInvPositive.trans_le (le_max_left _ _)
            have hinv :
                (max (binary64Rat rowUpper)⁻¹
                  (binary64Rat lowerCut))⁻¹ ≤
                    (binary64Rat lowerCut)⁻¹ :=
              (inv_le_inv₀ hmaxPositive hcutPositive).2 (le_max_right _ _)
            exact (min_le_right _ _).trans (hinv.trans hinvOuter)

def blendDomainContainsB (knots : AtlasKnotBits) (row : RawRow)
    (xCell zCell : Nat) (outerLower outerUpper : Nat) : Bool :=
  let x := directSliceBits (interiorBitCuts knots.tipKnots)
    row.coordinateLowerBits row.coordinateUpperBits xCell
  blendLowerCoveredB (interiorBitCuts knots.tailKnots) outerLower x.1 zCell &&
    blendUpperCoveredB (interiorBitCuts knots.tailKnots) outerUpper x.2 zCell

theorem blendDomainContainsB_sound
    {selector : SelectorCuts} {knots : AtlasKnotBits}
    (hmatch : SelectorBitsMatch selector knots)
    (htailPositive : ∀ cut ∈ interiorBitCuts knots.tailKnots,
      (0 : ℚ) < binary64Rat cut)
    (row : RawRow) (hrowLowerPositive :
      (0 : ℚ) < binary64Rat row.coordinateLowerBits)
    (hrowWellFormed : binary64Rat row.coordinateLowerBits ≤
      binary64Rat row.coordinateUpperBits)
    {xCell zCell outerLower outerUpper : Nat}
    (h : blendDomainContainsB knots row xCell zCell outerLower outerUpper = true) :
    BryantVerification.MPFIKernel.MPFIEvaluator.ExactSplineProgram.ObservableExprs.IntervalSubset
      (blendCoordinateSlice selector row.toBox.domain.coordinateRange xCell zCell)
      ⟨binary64Rat outerLower, binary64Rat outerUpper⟩ := by
  have hs :
      blendLowerCoveredB (interiorBitCuts knots.tailKnots) outerLower
          (directSliceBits (interiorBitCuts knots.tipKnots)
            row.coordinateLowerBits row.coordinateUpperBits xCell).1 zCell = true ∧
        blendUpperCoveredB (interiorBitCuts knots.tailKnots) outerUpper
          (directSliceBits (interiorBitCuts knots.tipKnots)
            row.coordinateLowerBits row.coordinateUpperBits xCell).2 zCell = true := by
    simpa only [blendDomainContainsB, Bool.and_eq_true] using h
  let xBits := directSliceBits (interiorBitCuts knots.tipKnots)
    row.coordinateLowerBits row.coordinateUpperBits xCell
  have hxLower := directSliceBits_lower_toRat hmatch.tipCuts
    row.coordinateLowerBits row.coordinateUpperBits xCell
  have hxUpper := directSliceBits_upper_toRat hmatch.tipCuts
    row.coordinateLowerBits row.coordinateUpperBits xCell
  have hrowUpperPositive :
      (0 : ℚ) < binary64Rat row.coordinateUpperBits := by
    exact hrowLowerPositive.trans_le hrowWellFormed
  have hlower := blendLowerCoveredB_sound hmatch.tailCuts htailPositive
    (rowUpper := row.coordinateUpperBits) hrowLowerPositive hs.1
  have hupper := blendUpperCoveredB_sound hmatch.tailCuts htailPositive
    (rowLower := row.coordinateLowerBits) hrowUpperPositive hs.2
  constructor
  · simpa only [blendCoordinateSlice, intersectRange, reciprocalRange,
      hxLower, RatInterval.lower] using hlower
  · simpa only [blendCoordinateSlice, intersectRange, reciprocalRange,
      hxUpper, RatInterval.upper] using hupper

def FixedBoundaryDomainCaseBits.validForB (knots : AtlasKnotBits)
    (row : RawRow) (boundary : FixedBoundaryDomainCaseBits) : Bool :=
  LocalAddress.validForChartB row.chart boundary.address &&
    directDomainContainsB (interiorBitCuts knots.nKnots)
      row.nLowerBits row.nUpperBits boundary.address.nCell
      boundary.domain.nLowerBits boundary.domain.nUpperBits &&
    if row.chart = 0 then
      directDomainContainsB (interiorBitCuts knots.tipKnots)
        row.coordinateLowerBits row.coordinateUpperBits
        boundary.address.coordinateCell boundary.domain.coordinateLowerBits
        boundary.domain.coordinateUpperBits
    else if row.chart = 1 then
      match boundary.address.coordinateCell2 with
      | none => false
      | some zCell =>
          blendDomainContainsB knots row boundary.address.coordinateCell zCell
            boundary.domain.coordinateLowerBits boundary.domain.coordinateUpperBits
    else if row.chart = 2 then
      directDomainContainsB (interiorBitCuts knots.tailKnots)
        row.coordinateLowerBits row.coordinateUpperBits
        boundary.address.coordinateCell boundary.domain.coordinateLowerBits
        boundary.domain.coordinateUpperBits
    else false

theorem FixedBoundaryDomainCaseBits.validForB_sound
    {selector : SelectorCuts} {knots : AtlasKnotBits}
    (hmatch : SelectorBitsMatch selector knots)
    (htailPositive : ∀ cut ∈ interiorBitCuts knots.tailKnots,
      (0 : ℚ) < binary64Rat cut)
    {row : RawRow} (hrowValid : row.Valid)
    (hchart : row.chart = 0 ∨ row.chart = 1 ∨ row.chart = 2)
    (hblendPositive : row.chart = 1 →
      (0 : ℚ) < binary64Rat row.coordinateLowerBits)
    {boundary : FixedBoundaryDomainCaseBits}
    (hvalid : boundary.validForB knots row = true) :
    DomainContains (boundary.domain.toChart row.chart)
      (addressSlice selector row.toBox
        (LocalAddress.toCellAddress row.chart boundary.address)) := by
  have hall :
      (LocalAddress.validForChartB row.chart boundary.address = true ∧
       directDomainContainsB (interiorBitCuts knots.nKnots)
        row.nLowerBits row.nUpperBits boundary.address.nCell
        boundary.domain.nLowerBits boundary.domain.nUpperBits = true) ∧
      (if row.chart = 0 then
        directDomainContainsB (interiorBitCuts knots.tipKnots)
          row.coordinateLowerBits row.coordinateUpperBits
          boundary.address.coordinateCell boundary.domain.coordinateLowerBits
          boundary.domain.coordinateUpperBits
       else if row.chart = 1 then
        match boundary.address.coordinateCell2 with
        | none => false
        | some zCell =>
            blendDomainContainsB knots row boundary.address.coordinateCell zCell
              boundary.domain.coordinateLowerBits boundary.domain.coordinateUpperBits
       else if row.chart = 2 then
        directDomainContainsB (interiorBitCuts knots.tailKnots)
          row.coordinateLowerBits row.coordinateUpperBits
          boundary.address.coordinateCell boundary.domain.coordinateLowerBits
          boundary.domain.coordinateUpperBits
       else false) = true := by
    simpa only [FixedBoundaryDomainCaseBits.validForB, Bool.and_eq_true] using hvalid
  have hn := directDomainContainsB_sound hmatch.nCuts hall.1.2
  have hwell := boxWellFormed_of_valid row hrowValid
  have hcoordinateWellFormed :
      binary64Rat row.coordinateLowerBits ≤
        binary64Rat row.coordinateUpperBits := hwell.2.1
  rcases hchart with htip | hblend | htail
  · have hcoord : directDomainContainsB (interiorBitCuts knots.tipKnots)
        row.coordinateLowerBits row.coordinateUpperBits
        boundary.address.coordinateCell boundary.domain.coordinateLowerBits
        boundary.domain.coordinateUpperBits = true := by
      simpa only [if_pos htip] using hall.2
    have hx := directDomainContainsB_sound hmatch.tipCuts hcoord
    have haddress := hall.1.1
    simp [LocalAddress.validForChartB, htip] at haddress
    rcases haddress with ⟨hnCell, hxCell, hsecond⟩
    have hdomain : DomainContains (boundary.domain.toChart row.chart)
        ⟨row.chart,
          directSlice selector.nCuts row.toBox.domain.nRange
            boundary.address.nCell,
          directSlice selector.tipCuts row.toBox.domain.coordinateRange
            boundary.address.coordinateCell⟩ := ⟨rfl, hn, hx⟩
    simpa [LocalAddress.toCellAddress, htip, addressSlice, hsecond,
      Nat.mod_eq_of_lt hnCell, Nat.mod_eq_of_lt hxCell] using hdomain
  · have hnotTip : row.chart ≠ 0 := by omega
    cases hsecond : boundary.address.coordinateCell2 with
    | none =>
        simp [hnotTip, hblend, hsecond] at hall
    | some zCell =>
        have hcoord : blendDomainContainsB knots row
            boundary.address.coordinateCell zCell
            boundary.domain.coordinateLowerBits
            boundary.domain.coordinateUpperBits = true := by
          simpa only [if_neg hnotTip, if_pos hblend, hsecond] using hall.2
        have hx := blendDomainContainsB_sound hmatch htailPositive row
          (hblendPositive hblend) hcoordinateWellFormed hcoord
        have haddress := hall.1.1
        simp [LocalAddress.validForChartB, hblend, hsecond] at haddress
        rcases haddress with ⟨hnCell, hxCell, hzCell⟩
        have hdomain : DomainContains (boundary.domain.toChart row.chart)
            ⟨row.chart,
              directSlice selector.nCuts row.toBox.domain.nRange
                boundary.address.nCell,
              blendCoordinateSlice selector row.toBox.domain.coordinateRange
                boundary.address.coordinateCell zCell⟩ := ⟨rfl, hn, hx⟩
        simpa [LocalAddress.toCellAddress, hnotTip, hblend, addressSlice,
          hsecond, Nat.mod_eq_of_lt hnCell, Nat.mod_eq_of_lt hxCell,
          Nat.mod_eq_of_lt hzCell] using hdomain
  · have hnotTip : row.chart ≠ 0 := by omega
    have hnotBlend : row.chart ≠ 1 := by omega
    have hcoord : directDomainContainsB (interiorBitCuts knots.tailKnots)
        row.coordinateLowerBits row.coordinateUpperBits
        boundary.address.coordinateCell boundary.domain.coordinateLowerBits
        boundary.domain.coordinateUpperBits = true := by
      simpa only [if_neg hnotTip, if_neg hnotBlend, if_pos htail] using hall.2
    have hz := directDomainContainsB_sound hmatch.tailCuts hcoord
    have haddress := hall.1.1
    simp [LocalAddress.validForChartB, htail] at haddress
    rcases haddress with ⟨hnCell, hzCell, hsecond⟩
    have hdomain : DomainContains (boundary.domain.toChart row.chart)
        ⟨row.chart,
          directSlice selector.nCuts row.toBox.domain.nRange
            boundary.address.nCell,
          directSlice selector.tailCuts row.toBox.domain.coordinateRange
            boundary.address.coordinateCell⟩ := ⟨rfl, hn, hz⟩
    simpa [LocalAddress.toCellAddress, hnotTip, hnotBlend, addressSlice,
      hsecond, Nat.mod_eq_of_lt hnCell, Nat.mod_eq_of_lt hzCell] using hdomain

def FixedBoundaryDomainRowBits.validForB (knots : AtlasKnotBits)
    (row : RawRow) (geometry : CanonicalGeometryRowBits)
    (attachment : FixedBoundaryDomainRowBits) : Bool :=
  decide (attachment.cases.map (·.address) = geometry.cases) &&
    attachment.cases.all (·.validForB knots row)

theorem FixedBoundaryDomainRowBits.addresses_of_valid
    {knots : AtlasKnotBits} {row : RawRow} {geometry : CanonicalGeometryRowBits}
    {attachment : FixedBoundaryDomainRowBits}
    (hvalid : attachment.validForB knots row geometry = true) :
    attachment.cases.map (·.address) = geometry.cases := by
  have hall := (Bool.and_eq_true _ _).mp hvalid
  exact of_decide_eq_true hall.1

theorem FixedBoundaryDomainRowBits.domain_of_valid
    {selector : SelectorCuts} {knots : AtlasKnotBits}
    (hmatch : SelectorBitsMatch selector knots)
    (hnSorted : selector.nCuts.Pairwise (· < ·))
    (htipSorted : selector.tipCuts.Pairwise (· < ·))
    (htailSorted : selector.tailCuts.Pairwise (· < ·))
    (htailPositive : ∀ cut ∈ interiorBitCuts knots.tailKnots,
      (0 : ℚ) < binary64Rat cut)
    {row : RawRow} (hrowValid : row.Valid)
    {geometry : CanonicalGeometryRowBits}
    (hgeometry : geometry.validForB knots row = true)
    {attachment : FixedBoundaryDomainRowBits}
    (hvalid : attachment.validForB knots row geometry = true)
    {boundary : FixedBoundaryDomainCaseBits}
    (hboundary : boundary ∈ attachment.cases) :
    DomainContains (boundary.domain.toChart row.chart)
      (addressSlice selector row.toBox
        (LocalAddress.toCellAddress row.chart boundary.address)) := by
  have hcoverage := CanonicalGeometryRowBits.validForB_sound hmatch
    hnSorted htipSorted htailSorted htailPositive hrowValid hgeometry
  have hall : attachment.cases.all (·.validForB knots row) = true := by
    exact ((Bool.and_eq_true _ _).mp hvalid).2
  have hcase := (List.all_eq_true.mp hall) boundary hboundary
  apply FixedBoundaryDomainCaseBits.validForB_sound hmatch htailPositive
    hrowValid hcoverage.chart
  · intro hchart
    exact_mod_cast hcoverage.blendPositive hchart
  · exact hcase

/-- Coverage of each stored rectangle suffices for the selector on knot boundaries. -/
theorem centeredBoundaryCompatible_of_enclosures
    {payload : ExactSplinePayload}
    {selector : SelectorCuts} {knots : AtlasKnotBits}
    (hmatch : SelectorBitsMatch selector knots)
    (hnSorted : selector.nCuts.Pairwise (· < ·))
    (htipSorted : selector.tipCuts.Pairwise (· < ·))
    (htailSorted : selector.tailCuts.Pairwise (· < ·))
    (htailPositive : ∀ cut ∈ interiorBitCuts knots.tailKnots,
      (0 : ℚ) < binary64Rat cut)
    {row : RawRow} (hrowValid : row.Valid)
    {geometry : CanonicalGeometryRowBits}
    (hgeometry : geometry.validForB knots row = true)
    {attachment : FixedBoundaryDomainRowBits}
    (hattachment : attachment.validForB knots row geometry = true)
    (replays : ∀ boundary ∈ attachment.cases, ∀ point,
      Covers (withDomainBox row.toBox (boundary.domain.toChart row.chart)) point →
        row.toBox.Encloses ⟨(ExactSplineProgram.outputs payload
          (LocalAddress.toCellAddress row.chart boundary.address)).observables⟩ point) :
    CenteredBoundaryCompatible payload selector.select row.toBox
      (LocalAddress.toCellAddress row.chart geometry.primary) := by
  have hgeometryChecks := List.all_eq_true.mp hgeometry
  have howner : geometry.ownerAuditB knots row = true :=
    hgeometryChecks _ List.mem_cons_self
  have hcasesBool : decide (geometry.cases =
      canonicalBoundaryLocals knots row geometry.owners
        geometry.primary) = true :=
    hgeometryChecks _ (List.mem_cons_of_mem _
      (List.mem_cons_of_mem _ List.mem_cons_self))
  have hfacts := geometry.ownerAuditB_sound hmatch hnSorted htipSorted
    htailSorted htailPositive hrowValid howner
  have hcases := of_decide_eq_true hcasesBool
  have haddresses := attachment.addresses_of_valid hattachment
  intro point hcover hnotPrimary
  have hcandidate := selector.select_candidateAddress row.toBox point hcover
    hfacts.chart hfacts.blendPositive
  have hlocalCandidate := candidate_toLocal_mem_canonical hmatch hfacts
    (selector.select point) hcandidate
  have hroundtrip := toCellAddress_toLocal_of_candidate hcandidate
  have hnotLocalPrimary :
      CellAddress.toLocal (selector.select point) ≠ geometry.primary := by
    intro hlocalPrimary
    apply hnotPrimary
    calc
      selector.select point = LocalAddress.toCellAddress row.chart
          (CellAddress.toLocal (selector.select point)) := hroundtrip.symm
      _ = LocalAddress.toCellAddress row.chart geometry.primary := by
        rw [hlocalPrimary]
  have hlocalGeometry :
      CellAddress.toLocal (selector.select point) ∈ geometry.cases := by
    rw [hcases]
    simp only [canonicalBoundaryLocals, List.mem_filter]
    exact ⟨hlocalCandidate, by simpa only [bne_iff_ne]⟩
  have hlocalAttachment :
      CellAddress.toLocal (selector.select point) ∈
        attachment.cases.map (·.address) := by
    rw [haddresses]
    exact hlocalGeometry
  obtain ⟨boundary, hboundary, hboundaryAddress⟩ :=
    List.mem_map.mp hlocalAttachment
  have hdomain := attachment.domain_of_valid hmatch hnSorted htipSorted
    htailSorted htailPositive hrowValid hgeometry hattachment hboundary
  have hselected' : selector.select point =
      LocalAddress.toCellAddress row.chart boundary.address := by
    calc
      selector.select point = LocalAddress.toCellAddress row.chart
          (CellAddress.toLocal (selector.select point)) := hroundtrip.symm
      _ = LocalAddress.toCellAddress row.chart boundary.address := by
        rw [hboundaryAddress]
  have hcanonicalCover :
      Covers (withDomainBox row.toBox
        (addressSlice selector row.toBox
          (LocalAddress.toCellAddress row.chart boundary.address))) point := by
    simpa [hselected'] using selector.select_addressSlice_covers row.toBox
      point hcover hfacts.chart hfacts.blendPositive
  have houterCover := covers_withDomainBox_mono hdomain hcanonicalCover
  have hencloses := replays boundary hboundary point houterCover
  simpa [withDomainBox, exactFrozenAtlas, MPFIBox.Encloses, hselected',
    ExactSplineProgram.ObservableExprs.observables] using hencloses

/-- Honest semantic handoff.  The finite checker supplies the complete list
of selector addresses and proves that every generated replay rectangle
contains its exact canonical `addressSlice`.  An actual Taylor/program
certificate on each outer rectangle is still an explicit premise. -/
theorem centeredBoundaryCompatible_of_fixed_domains
    {payload : ExactSplinePayload}
    {selector : SelectorCuts} {knots : AtlasKnotBits}
    (hmatch : SelectorBitsMatch selector knots)
    (hnSorted : selector.nCuts.Pairwise (· < ·))
    (htipSorted : selector.tipCuts.Pairwise (· < ·))
    (htailSorted : selector.tailCuts.Pairwise (· < ·))
    (htailPositive : ∀ cut ∈ interiorBitCuts knots.tailKnots,
      (0 : ℚ) < binary64Rat cut)
    {row : RawRow} (hrowValid : row.Valid)
    {geometry : CanonicalGeometryRowBits}
    (hgeometry : geometry.validForB knots row = true)
    {attachment : FixedBoundaryDomainRowBits}
    (hattachment : attachment.validForB knots row geometry = true)
    (replays : ∀ boundary ∈ attachment.cases,
      CenteredRowProgramCertificate
        ⟨(ExactSplineProgram.outputs payload
          (LocalAddress.toCellAddress row.chart boundary.address)).observables⟩
        (withDomainBox row.toBox (boundary.domain.toChart row.chart))) :
    CenteredBoundaryCompatible payload selector.select row.toBox
      (LocalAddress.toCellAddress row.chart geometry.primary) :=
  centeredBoundaryCompatible_of_enclosures hmatch hnSorted htipSorted htailSorted htailPositive
    hrowValid hgeometry hattachment (fun boundary hb point hp => (replays boundary hb).encloses point hp)

def fixedBoundaryRowsAuditB (knots : AtlasKnotBits) :
    List RawRow → List CanonicalGeometryRowBits →
      List FixedBoundaryDomainRowBits → Bool
  | [], [], [] => true
  | row :: rows, geometry :: geometries, attachment :: attachments =>
      attachment.validForB knots row geometry &&
        fixedBoundaryRowsAuditB knots rows geometries attachments
  | _, _, _ => false

theorem fixedBoundaryRowsAuditB_append (knots : AtlasKnotBits)
    {leftRows rightRows : List RawRow}
    {leftGeometries rightGeometries : List CanonicalGeometryRowBits}
    {leftAttachments rightAttachments : List FixedBoundaryDomainRowBits}
    (hleft : fixedBoundaryRowsAuditB knots leftRows leftGeometries
      leftAttachments = true)
    (hright : fixedBoundaryRowsAuditB knots rightRows rightGeometries
      rightAttachments = true) :
    fixedBoundaryRowsAuditB knots (leftRows ++ rightRows)
      (leftGeometries ++ rightGeometries)
      (leftAttachments ++ rightAttachments) = true := by
  induction leftRows generalizing leftGeometries leftAttachments with
  | nil =>
      cases leftGeometries <;> cases leftAttachments <;>
        simp [fixedBoundaryRowsAuditB] at hleft ⊢
      exact hright
  | cons row rows ih =>
      cases leftGeometries with
      | nil => simp [fixedBoundaryRowsAuditB] at hleft
      | cons geometry geometries =>
          cases leftAttachments with
          | nil => simp [fixedBoundaryRowsAuditB] at hleft
          | cons attachment attachments =>
              simp only [fixedBoundaryRowsAuditB, Bool.and_eq_true] at hleft
              simp only [List.cons_append, fixedBoundaryRowsAuditB,
                Bool.and_eq_true]
              exact ⟨hleft.1, ih hleft.2⟩

def fixedBoundaryCaseCount (attachments : List FixedBoundaryDomainRowBits) : Nat :=
  (attachments.map fun attachment => attachment.cases.length).sum

structure CertifiedFixedBoundaryDomains (knots : AtlasKnotBits) where
  geometry : CertifiedCanonicalGeometryRows knots
  attachments : List FixedBoundaryDomainRowBits
  audit : fixedBoundaryRowsAuditB knots geometry.rows geometry.geometries
    attachments = true
  caseCount : Nat
  caseCount_eq : fixedBoundaryCaseCount attachments = caseCount

namespace CertifiedFixedBoundaryDomains

def append {knots : AtlasKnotBits}
    (left right : CertifiedFixedBoundaryDomains knots) :
    CertifiedFixedBoundaryDomains knots where
  geometry := left.geometry.append right.geometry
  attachments := left.attachments ++ right.attachments
  audit := fixedBoundaryRowsAuditB_append knots left.audit right.audit
  caseCount := left.caseCount + right.caseCount
  caseCount_eq := by
    calc
      fixedBoundaryCaseCount (left.attachments ++ right.attachments) =
          fixedBoundaryCaseCount left.attachments +
            fixedBoundaryCaseCount right.attachments := by
        simp [fixedBoundaryCaseCount]
      _ = left.caseCount + right.caseCount :=
        congrArg₂ (· + ·) left.caseCount_eq right.caseCount_eq

end CertifiedFixedBoundaryDomains

end BryantVerification.MPFIKernel.MPFICenteredBoundaryCompatibility
