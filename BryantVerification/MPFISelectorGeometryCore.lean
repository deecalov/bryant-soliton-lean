import BryantVerification.MPFISelectorCompleteness

namespace BryantVerification.MPFIKernel.MPFISelectorGeometry

open BryantVerification.MPFIKernel.MPFISelector
open BryantVerification.MPFIKernel.MPFISelector.SelectorCuts
open BryantVerification.MPFIKernel.MPFIRowFormat
open BryantVerification.MPFIKernel.MPFIFixedCentered
open BryantVerification.MPFIKernel.MPFIEvaluator
open BryantVerification

def rightOwnerRat : List ℚ → ℚ → Nat
  | [], _ => 0
  | cut :: cuts, x =>
      if x < cut then 0 else rightOwnerRat cuts x + 1

def BoundaryOwns (cuts : List ℚ) (x : ℚ) : Nat → Prop
  | 0 => match cuts with
    | [] => True
    | cut :: _ => x < cut
  | index + 1 =>
      match cuts[index]? with
      | none => False
      | some lower => lower ≤ x ∧
          match cuts[index + 1]? with
          | none => index + 1 = cuts.length
          | some upper => x < upper

theorem rightOwnerRat_eq_of_boundaryOwns (cuts : List ℚ)
    (hsorted : cuts.Pairwise (· < ·)) (x : ℚ) (index : Nat)
    (howns : BoundaryOwns cuts x index) :
    rightOwnerRat cuts x = index := by
  induction cuts generalizing index with
  | nil =>
      cases index <;> simp [rightOwnerRat, BoundaryOwns] at howns ⊢
  | cons cut cuts ih =>
      rw [List.pairwise_cons] at hsorted
      rcases hsorted with ⟨hhead, htail⟩
      cases index with
      | zero =>
          simp only [BoundaryOwns] at howns
          simp [rightOwnerRat, howns]
      | succ index =>
          have hcut : cut ≤ x := by
            cases index with
            | zero => simpa [BoundaryOwns] using howns.1
            | succ index =>
                simp only [BoundaryOwns, List.getElem?_cons_succ] at howns
                cases hget : cuts[index]? with
                | none => simp [hget] at howns
                | some lower =>
                    simp [hget] at howns
                    have hlower : lower ≤ x := howns.1
                    obtain ⟨hi, hvalue⟩ :=
                      List.getElem?_eq_some_iff.mp hget
                    have hmem : lower ∈ cuts := by
                      rw [← hvalue]
                      exact List.get_mem cuts ⟨index, hi⟩
                    exact (hhead lower hmem).le.trans hlower
          have htailOwns : BoundaryOwns cuts x index := by
            cases index with
            | zero =>
                cases cuts with
                | nil => simp [BoundaryOwns]
                | cons next rest =>
                    simpa [BoundaryOwns] using howns.2
            | succ index =>
                simpa [BoundaryOwns] using howns
          rw [rightOwnerRat, ite_eq_right (not_lt.mpr hcut)]
          rw [ih htail index htailOwns]

theorem rightOwnerNat_rat (cuts : List ℚ) (x : ℚ) :
    rightOwnerNat cuts (x : ℝ) = rightOwnerRat cuts x := by
  induction cuts with
  | nil => rfl
  | cons cut cuts ih =>
      simp only [rightOwnerNat, rightOwnerRat]
      by_cases h : x < cut
      · have hreal : (x : ℝ) < (cut : ℝ) := by exact_mod_cast h
        simp [h, hreal]
      · have hreal : ¬ (x : ℝ) < (cut : ℝ) := by exact_mod_cast h
        simp [h, hreal, ih]

def scaledBitsStrictChainB : List Nat → Bool
  | [] => true
  | [_] => true
  | left :: right :: rest =>
      (binary64Scaled left).blt (binary64Scaled right) &&
        scaledBitsStrictChainB (right :: rest)

theorem scaledBitsStrictChainB_pairwise : ∀ bits : List Nat,
    scaledBitsStrictChainB bits = true →
      (bits.map binary64Rat).Pairwise (· < ·)
  | [], _ => by simp
  | [_], _ => by simp
  | left :: right :: rest, h => by
      simp only [scaledBitsStrictChainB, Bool.and_eq_true] at h
      have hleftRight : binary64Rat left < binary64Rat right :=
        (ScaledDyadic.blt_eq_true_iff _ _).mp h.1
      have htail := scaledBitsStrictChainB_pairwise (right :: rest) h.2
      simp only [List.map_cons] at htail ⊢
      rw [List.pairwise_cons]
      constructor
      · intro value hvalue
        simp only [List.mem_cons] at hvalue
        rcases hvalue with rfl | hvalue
        · exact hleftRight
        · exact hleftRight.trans ((List.pairwise_cons.mp htail).1 _ hvalue)
      · exact htail

def scaledBitsPositiveB (bits : List Nat) : Bool :=
  bits.all fun bit =>
    MPFIEvaluator.zeroScaled.blt (binary64Scaled bit)

theorem scaledBitsPositiveB_sound {bits : List Nat}
    (hpositive : scaledBitsPositiveB bits = true) :
    ∀ bit ∈ bits, (0 : ℚ) < binary64Rat bit := by
  intro bit hbit
  have hscaled := (List.all_eq_true.mp hpositive) bit hbit
  have hrat := (ScaledDyadic.blt_eq_true_iff _ _).mp hscaled
  simpa [MPFIEvaluator.zeroScaled, ScaledDyadic.toRat] using hrat

def boundaryOwnsB (cuts : List ℚ) (x : ℚ) : Nat → Bool
  | 0 => match cuts with
    | [] => true
    | cut :: _ => decide (x < cut)
  | index + 1 =>
      match cuts[index]? with
      | none => false
      | some lower => decide (lower ≤ x) &&
          match cuts[index + 1]? with
          | none => decide (index + 1 = cuts.length)
          | some upper => decide (x < upper)

theorem boundaryOwnsB_eq_true {cuts : List ℚ} {x : ℚ} {index : Nat} :
    boundaryOwnsB cuts x index = true ↔ BoundaryOwns cuts x index := by
  cases index with
  | zero => cases cuts <;> simp [boundaryOwnsB, BoundaryOwns]
  | succ index =>
      simp only [boundaryOwnsB, BoundaryOwns]
      split <;> simp_all
      split <;> simp_all

def interiorBitCuts (bits : List Nat) : List Nat :=
  (bits.drop 1).dropLast

/-- Pure scaled-integer form of `BoundaryOwns`.  Unlike rational comparison,
this reduces in the kernel on generated binary64 words. -/
def boundaryOwnsBitsB (cuts : List Nat) (xBits : Nat) : Nat → Bool
  | 0 => match cuts with
    | [] => true
    | cut :: _ => (binary64Scaled xBits).blt (binary64Scaled cut)
  | index + 1 =>
      match cuts[index]? with
      | none => false
      | some lower => (binary64Scaled lower).ble (binary64Scaled xBits) &&
          match cuts[index + 1]? with
          | none => decide (index + 1 = cuts.length)
          | some upper => (binary64Scaled xBits).blt (binary64Scaled upper)

theorem boundaryOwnsBitsB_eq_true {cuts : List Nat} {xBits index : Nat} :
    boundaryOwnsBitsB cuts xBits index = true ↔
      BoundaryOwns (cuts.map binary64Rat) (binary64Rat xBits) index := by
  cases index with
  | zero =>
      cases cuts with
      | nil => simp [boundaryOwnsBitsB, BoundaryOwns]
      | cons cut cuts =>
          simpa [boundaryOwnsBitsB, BoundaryOwns] using
            (ScaledDyadic.blt_eq_true_iff
              (binary64Scaled xBits) (binary64Scaled cut))
  | succ index =>
      cases hlower : cuts[index]? with
      | none =>
          simp [boundaryOwnsBitsB, BoundaryOwns, hlower]
      | some lower =>
          cases hupper : cuts[index + 1]? with
          | none =>
              simp only [boundaryOwnsBitsB, BoundaryOwns, hlower, hupper,
                List.getElem?_map, Option.map_some, Bool.and_eq_true,
                decide_eq_true_eq]
              rw [ScaledDyadic.ble_eq_true_iff]
              simp
          | some upper =>
              simp only [boundaryOwnsBitsB, BoundaryOwns, hlower, hupper,
                List.getElem?_map, Option.map_some, Bool.and_eq_true]
              rw [ScaledDyadic.ble_eq_true_iff,
                ScaledDyadic.blt_eq_true_iff]

theorem scaledMul_toRat (left right : ScaledDyadic) :
    (MPFIEvaluator.scaledMul left right).toRat =
      left.toRat * right.toRat := by
  simp only [MPFIEvaluator.scaledMul, ScaledDyadic.toRat,
    Int.cast_mul, Nat.cast_ofNat, pow_add]
  ring

/-- Select the smaller of two binary64 words using only scaled-integer
comparison. -/
def scaledMinBits (left right : Nat) : Nat :=
  if (binary64Scaled left).ble (binary64Scaled right) then left else right

/-- Select the larger of two binary64 words using only scaled-integer
comparison. -/
def scaledMaxBits (left right : Nat) : Nat :=
  if (binary64Scaled left).ble (binary64Scaled right) then right else left

theorem scaledMinBits_toRat (left right : Nat) :
    binary64Rat (scaledMinBits left right) =
      min (binary64Rat left) (binary64Rat right) := by
  by_cases hle : (binary64Scaled left).ble (binary64Scaled right) = true
  · have hrat := (ScaledDyadic.ble_eq_true_iff _ _).mp hle
    simp [scaledMinBits, hle, min_eq_left hrat]
  · have hnot : ¬ binary64Rat left ≤ binary64Rat right := by
      intro hrat
      exact hle ((ScaledDyadic.ble_eq_true_iff _ _).mpr hrat)
    have hright : binary64Rat right ≤ binary64Rat left :=
      (lt_of_not_ge hnot).le
    simp [scaledMinBits, hle, min_eq_right hright]

theorem scaledMaxBits_toRat (left right : Nat) :
    binary64Rat (scaledMaxBits left right) =
      max (binary64Rat left) (binary64Rat right) := by
  by_cases hle : (binary64Scaled left).ble (binary64Scaled right) = true
  · have hrat := (ScaledDyadic.ble_eq_true_iff _ _).mp hle
    simp [scaledMaxBits, hle, max_eq_right hrat]
  · have hnot : ¬ binary64Rat left ≤ binary64Rat right := by
      intro hrat
      exact hle ((ScaledDyadic.ble_eq_true_iff _ _).mpr hrat)
    have hright : binary64Rat right ≤ binary64Rat left :=
      (lt_of_not_ge hnot).le
    simp [scaledMaxBits, hle, max_eq_left hright]

/-- Binary64 endpoint words of the exact `directSlice`.  Every endpoint is
chosen from a row endpoint or a knot, so no arithmetic or rounding is needed. -/
def directSliceBits (cuts : List Nat) (lowerBits upperBits : Nat) :
    Nat → Nat × Nat
  | 0 =>
      (lowerBits,
        match cuts[0]? with
        | some cut => scaledMinBits upperBits cut
        | none => upperBits)
  | index + 1 =>
      (match cuts[index]? with
       | some cut => scaledMaxBits lowerBits cut
       | none => lowerBits,
       match cuts[index + 1]? with
       | some cut => scaledMinBits upperBits cut
       | none => upperBits)

theorem directSliceBits_toRat (cuts : List Nat)
    (lowerBits upperBits index : Nat) :
    let endpoints := directSliceBits cuts lowerBits upperBits index
    (binary64Rat endpoints.1, binary64Rat endpoints.2) =
      ((directSlice (cuts.map binary64Rat)
        ⟨binary64Rat lowerBits, binary64Rat upperBits⟩ index).lower,
       (directSlice (cuts.map binary64Rat)
        ⟨binary64Rat lowerBits, binary64Rat upperBits⟩ index).upper) := by
  cases index with
  | zero =>
      cases hcut : cuts[0]? with
      | none => simp [directSliceBits, directSlice, hcut]
      | some cut =>
          simp [directSliceBits, directSlice, hcut, scaledMinBits_toRat]
  | succ index =>
      cases hlower : cuts[index]? with
      | none =>
          cases hupper : cuts[index + 1]? with
          | none => simp [directSliceBits, directSlice, hlower, hupper]
          | some upper =>
              simp [directSliceBits, directSlice, hlower, hupper,
                scaledMinBits_toRat]
      | some lower =>
          cases hupper : cuts[index + 1]? with
          | none =>
              simp [directSliceBits, directSlice, hlower, hupper,
                scaledMaxBits_toRat]
          | some upper =>
              simp [directSliceBits, directSlice, hlower, hupper,
                scaledMinBits_toRat, scaledMaxBits_toRat]

def boundaryOwnsReciprocalBitsB (cuts : List Nat) (xBits : Nat) : Nat → Bool
  | 0 => match cuts with
    | [] => true
    | cut :: _ =>
        MPFIEvaluator.oneScaled.blt
          (MPFIEvaluator.scaledMul (binary64Scaled cut)
            (binary64Scaled xBits))
  | index + 1 =>
      match cuts[index]? with
      | none => false
      | some lower =>
          (MPFIEvaluator.scaledMul (binary64Scaled lower)
              (binary64Scaled xBits)).ble MPFIEvaluator.oneScaled &&
          match cuts[index + 1]? with
          | none => decide (index + 1 = cuts.length)
          | some upper =>
              MPFIEvaluator.oneScaled.blt
                (MPFIEvaluator.scaledMul (binary64Scaled upper)
                  (binary64Scaled xBits))

theorem boundaryOwnsReciprocalBitsB_eq_true {cuts : List Nat}
    {xBits index : Nat} (hx : (0 : ℚ) < binary64Rat xBits)
    (hcuts : ∀ cut ∈ cuts, (0 : ℚ) < binary64Rat cut) :
    boundaryOwnsReciprocalBitsB cuts xBits index = true ↔
      BoundaryOwns (cuts.map binary64Rat) (binary64Rat xBits)⁻¹ index := by
  have hone : MPFIEvaluator.oneScaled.toRat = (1 : ℚ) := by
    norm_num [MPFIEvaluator.oneScaled, ScaledDyadic.toRat]
  cases index with
  | zero =>
      cases cuts with
      | nil => simp [boundaryOwnsReciprocalBitsB, BoundaryOwns]
      | cons cut cuts =>
          have hcut : (0 : ℚ) < binary64Rat cut :=
            hcuts cut (by simp)
          rw [show boundaryOwnsReciprocalBitsB (cut :: cuts) xBits 0 =
              MPFIEvaluator.oneScaled.blt
                (MPFIEvaluator.scaledMul (binary64Scaled cut)
                  (binary64Scaled xBits)) by rfl]
          rw [ScaledDyadic.blt_eq_true_iff, scaledMul_toRat, hone]
          simpa [BoundaryOwns] using
            (inv_lt_iff_one_lt_mul₀ hx :
              (binary64Rat xBits)⁻¹ < binary64Rat cut ↔
                1 < binary64Rat cut * binary64Rat xBits).symm
  | succ index =>
      cases hlower : cuts[index]? with
      | none =>
          simp [boundaryOwnsReciprocalBitsB, BoundaryOwns, hlower]
      | some lower =>
          obtain ⟨hlowerIndex, hlowerValue⟩ :=
            List.getElem?_eq_some_iff.mp hlower
          have hlowerMem : lower ∈ cuts := by
            rw [← hlowerValue]
            exact List.get_mem cuts ⟨index, hlowerIndex⟩
          have hlowerPos := hcuts lower hlowerMem
          have hlowerEq :
              (MPFIEvaluator.scaledMul (binary64Scaled lower)
                (binary64Scaled xBits)).ble MPFIEvaluator.oneScaled = true ↔
                binary64Rat lower ≤ (binary64Rat xBits)⁻¹ := by
            rw [ScaledDyadic.ble_eq_true_iff, scaledMul_toRat, hone]
            simpa using (le_mul_inv_iff₀ hx :
              binary64Rat lower ≤ 1 * (binary64Rat xBits)⁻¹ ↔
                binary64Rat lower * binary64Rat xBits ≤ 1).symm
          cases hupper : cuts[index + 1]? with
          | none =>
              simp only [boundaryOwnsReciprocalBitsB, BoundaryOwns,
                hlower, hupper, List.getElem?_map, Option.map_some,
                Bool.and_eq_true, decide_eq_true_eq]
              rw [hlowerEq]
              simp
          | some upper =>
              obtain ⟨hupperIndex, hupperValue⟩ :=
                List.getElem?_eq_some_iff.mp hupper
              have hupperMem : upper ∈ cuts := by
                rw [← hupperValue]
                exact List.get_mem cuts ⟨index + 1, hupperIndex⟩
              have hupperPos := hcuts upper hupperMem
              have hupperEq :
                  MPFIEvaluator.oneScaled.blt
                    (MPFIEvaluator.scaledMul (binary64Scaled upper)
                      (binary64Scaled xBits)) = true ↔
                    (binary64Rat xBits)⁻¹ < binary64Rat upper := by
                rw [ScaledDyadic.blt_eq_true_iff, scaledMul_toRat, hone]
                exact (inv_lt_iff_one_lt_mul₀ hx).symm
              simp only [boundaryOwnsReciprocalBitsB, BoundaryOwns,
                hlower, hupper, List.getElem?_map, Option.map_some,
                Bool.and_eq_true]
              rw [hlowerEq, hupperEq]

structure OwnerIndices where
  nLower : Nat
  nUpper : Nat
  coordinateLower : Nat
  coordinateUpper : Nat
  reciprocalLower : Nat
  reciprocalUpper : Nat
  deriving DecidableEq, Repr

structure GeometryDomainBits where
  nLowerBits : Nat
  nUpperBits : Nat
  coordinateLowerBits : Nat
  coordinateUpperBits : Nat
  deriving DecidableEq, Repr

def GeometryDomainBits.toChart (chart : Nat)
    (domain : GeometryDomainBits) : MPFIChart where
  chartId := chart
  nRange := ⟨binary64Rat domain.nLowerBits, binary64Rat domain.nUpperBits⟩
  coordinateRange := ⟨binary64Rat domain.coordinateLowerBits,
    binary64Rat domain.coordinateUpperBits⟩

def LocalAddress.toCellAddress (chart : Nat) (address : LocalAddress) :
    CellAddress :=
  if chart = 0 then
    .tip (Fin.ofNat nCellCount address.nCell)
      (Fin.ofNat tipCellCount address.coordinateCell)
  else if chart = 1 then
    .blend (Fin.ofNat nCellCount address.nCell)
      (Fin.ofNat tipCellCount address.coordinateCell)
      (Fin.ofNat tailCellCount (address.coordinateCell2.getD 0))
  else
    .tail (Fin.ofNat nCellCount address.nCell)
      (Fin.ofNat tailCellCount address.coordinateCell)

def CellAddress.toLocal : CellAddress → LocalAddress
  | .tip nCell xCell => ⟨nCell, xCell, none⟩
  | .blend nCell xCell zCell => ⟨nCell, xCell, some zCell⟩
  | .tail nCell zCell => ⟨nCell, zCell, none⟩

def LocalAddress.validForChartB (chart : Nat) (address : LocalAddress) : Bool :=
  decide (address.nCell < nCellCount) &&
  if chart = 0 then
    decide (address.coordinateCell < tipCellCount) &&
      decide (address.coordinateCell2 = none)
  else if chart = 1 then
    decide (address.coordinateCell < tipCellCount) &&
      match address.coordinateCell2 with
      | some zCell => decide (zCell < tailCellCount)
      | none => false
  else if chart = 2 then
    decide (address.coordinateCell < tailCellCount) &&
      decide (address.coordinateCell2 = none)
  else false

def inclusiveRange (lower upper : Nat) : List Nat :=
  List.range' lower (upper + 1 - lower)

theorem mem_inclusiveRange {lower upper value : Nat} (hle : lower ≤ upper) :
    value ∈ inclusiveRange lower upper ↔ lower ≤ value ∧ value ≤ upper := by
  simp only [inclusiveRange, List.mem_range']
  constructor
  · rintro ⟨index, hindex, rfl⟩
    omega
  · rintro ⟨hlower, hupper⟩
    refine ⟨value - lower, ?_, by omega⟩
    omega

def candidateLocals (chart : Nat) (owners : OwnerIndices) :
    List LocalAddress :=
  if chart = 0 then
    (inclusiveRange owners.nLower owners.nUpper).flatMap fun nCell =>
      (inclusiveRange owners.coordinateLower owners.coordinateUpper).map
        fun xCell => ⟨nCell, xCell, none⟩
  else if chart = 1 then
    (inclusiveRange owners.nLower owners.nUpper).flatMap fun nCell =>
      (inclusiveRange owners.coordinateLower owners.coordinateUpper).flatMap
        fun xCell =>
          (inclusiveRange owners.reciprocalLower owners.reciprocalUpper).map
            fun zCell => ⟨nCell, xCell, some zCell⟩
  else if chart = 2 then
    (inclusiveRange owners.nLower owners.nUpper).flatMap fun nCell =>
      (inclusiveRange owners.coordinateLower owners.coordinateUpper).map
        fun zCell => ⟨nCell, zCell, none⟩
  else []

def boundaryLocals (chart : Nat) (owners : OwnerIndices)
    (primary : LocalAddress) : List LocalAddress :=
  (candidateLocals chart owners).filter (· != primary)

def blendLowerCompatibleBitsB (tailCuts : List Nat)
    (xLowerBits : Nat) : Nat → Bool
  | 0 => true
  | index + 1 =>
      match tailCuts[index]? with
      | none => false
      | some lowerCut =>
          (MPFIEvaluator.scaledMul (binary64Scaled xLowerBits)
            (binary64Scaled lowerCut)).ble MPFIEvaluator.oneScaled

def blendUpperCompatibleBitsB (tailCuts : List Nat)
    (xUpperBits zCell : Nat) : Bool :=
  match tailCuts[zCell]? with
  | none => true
  | some upperCut =>
      MPFIEvaluator.oneScaled.ble
        (MPFIEvaluator.scaledMul (binary64Scaled upperCut)
          (binary64Scaled xUpperBits))

/-- Exact scaled-integer test for nonempty coupling of the direct and
reciprocal blend slices.  The row-range terms cancel because the direct slice
is already clipped to that range; only the two cross-products remain. -/
def blendPairFeasibleBitsB (knots : AtlasKnotBits) (row : RawRow)
    (xCell zCell : Nat) : Bool :=
  let xEndpoints := directSliceBits (interiorBitCuts knots.tipKnots)
    row.coordinateLowerBits row.coordinateUpperBits xCell
  blendLowerCompatibleBitsB (interiorBitCuts knots.tailKnots)
      xEndpoints.1 zCell &&
    blendUpperCompatibleBitsB (interiorBitCuts knots.tailKnots)
      xEndpoints.2 zCell

/-- The canonical candidate list refines the Cartesian owner product only in
the blend chart, discarding direct/reciprocal cell pairs with empty overlap. -/
def canonicalCandidateLocals (knots : AtlasKnotBits) (row : RawRow)
    (owners : OwnerIndices) : List LocalAddress :=
  (candidateLocals row.chart owners).filter fun address =>
    if row.chart = 1 then
      match address.coordinateCell2 with
      | some zCell =>
          blendPairFeasibleBitsB knots row address.coordinateCell zCell
      | none => false
    else true

def canonicalBoundaryLocals (knots : AtlasKnotBits) (row : RawRow)
    (owners : OwnerIndices) (primary : LocalAddress) : List LocalAddress :=
  (canonicalCandidateLocals knots row owners).filter (· != primary)

structure GeometryCaseBits where
  address : LocalAddress
  domain : GeometryDomainBits
  deriving DecidableEq, Repr

def GeometryCaseBits.toGeometry (chart : Nat)
    (boundary : GeometryCaseBits) :
      BryantVerification.MPFIKernel.MPFISelector.SelectorCuts.BoundaryGeometryCase where
  address := LocalAddress.toCellAddress chart boundary.address
  domain := boundary.domain.toChart chart

def domainContainsB (outer inner : MPFIChart) : Bool :=
  decide (outer.chartId = inner.chartId) &&
  decide (outer.nRange.lower ≤ inner.nRange.lower) &&
  decide (inner.nRange.upper ≤ outer.nRange.upper) &&
  decide (outer.coordinateRange.lower ≤ inner.coordinateRange.lower) &&
  decide (inner.coordinateRange.upper ≤ outer.coordinateRange.upper)

theorem domainContainsB_eq_true {outer inner : MPFIChart} :
    domainContainsB outer inner = true ↔
      BryantVerification.MPFIKernel.MPFISelector.SelectorCuts.DomainContains
        outer inner := by
  simp [domainContainsB,
    BryantVerification.MPFIKernel.MPFISelector.SelectorCuts.DomainContains,
    ExactSplineProgram.ObservableExprs.IntervalSubset, and_assoc]

structure GeometryRowBits where
  owners : OwnerIndices
  primary : LocalAddress
  cases : List GeometryCaseBits
  deriving DecidableEq, Repr

def GeometryRowBits.ownerChecks (selector : SelectorCuts)
    (row : RawRow) (geometry : GeometryRowBits) : List Bool :=
  [boundaryOwnsB selector.nCuts (binary64Rat row.nLowerBits)
      geometry.owners.nLower,
   boundaryOwnsB selector.nCuts (binary64Rat row.nUpperBits)
      geometry.owners.nUpper] ++
  if row.chart = 0 then
    [boundaryOwnsB selector.tipCuts (binary64Rat row.coordinateLowerBits)
        geometry.owners.coordinateLower,
     boundaryOwnsB selector.tipCuts (binary64Rat row.coordinateUpperBits)
        geometry.owners.coordinateUpper]
  else if row.chart = 1 then
    [boundaryOwnsB selector.tipCuts (binary64Rat row.coordinateLowerBits)
        geometry.owners.coordinateLower,
     boundaryOwnsB selector.tipCuts (binary64Rat row.coordinateUpperBits)
        geometry.owners.coordinateUpper,
     boundaryOwnsB selector.tailCuts (binary64Rat row.coordinateUpperBits)⁻¹
        geometry.owners.reciprocalLower,
     boundaryOwnsB selector.tailCuts (binary64Rat row.coordinateLowerBits)⁻¹
        geometry.owners.reciprocalUpper,
     decide (0 < binary64Rat row.coordinateLowerBits)]
  else if row.chart = 2 then
    [boundaryOwnsB selector.tailCuts (binary64Rat row.coordinateLowerBits)
        geometry.owners.coordinateLower,
     boundaryOwnsB selector.tailCuts (binary64Rat row.coordinateUpperBits)
        geometry.owners.coordinateUpper]
  else [false]

def GeometryRowBits.ownerAuditB (selector : SelectorCuts)
    (row : RawRow) (geometry : GeometryRowBits) : Bool :=
  (geometry.ownerChecks selector row).all id

theorem GeometryRowBits.nLower_mem_ownerChecks (selector : SelectorCuts)
    (row : RawRow) (geometry : GeometryRowBits) :
    boundaryOwnsB selector.nCuts (binary64Rat row.nLowerBits)
        geometry.owners.nLower ∈ geometry.ownerChecks selector row := by
  unfold GeometryRowBits.ownerChecks
  exact List.mem_append_left _ List.mem_cons_self

theorem GeometryRowBits.nUpper_mem_ownerChecks (selector : SelectorCuts)
    (row : RawRow) (geometry : GeometryRowBits) :
    boundaryOwnsB selector.nCuts (binary64Rat row.nUpperBits)
        geometry.owners.nUpper ∈ geometry.ownerChecks selector row := by
  unfold GeometryRowBits.ownerChecks
  exact List.mem_append_left _
    (List.mem_cons_of_mem _ List.mem_cons_self)

theorem GeometryRowBits.tipLower_mem_ownerChecks (selector : SelectorCuts)
    (row : RawRow) (geometry : GeometryRowBits) (hchart : row.chart = 0) :
    boundaryOwnsB selector.tipCuts (binary64Rat row.coordinateLowerBits)
        geometry.owners.coordinateLower ∈ geometry.ownerChecks selector row := by
  unfold GeometryRowBits.ownerChecks
  apply List.mem_append_right
  rw [if_pos hchart]
  exact List.mem_cons_self

theorem GeometryRowBits.tipUpper_mem_ownerChecks (selector : SelectorCuts)
    (row : RawRow) (geometry : GeometryRowBits) (hchart : row.chart = 0) :
    boundaryOwnsB selector.tipCuts (binary64Rat row.coordinateUpperBits)
        geometry.owners.coordinateUpper ∈ geometry.ownerChecks selector row := by
  unfold GeometryRowBits.ownerChecks
  apply List.mem_append_right
  rw [if_pos hchart]
  exact List.mem_cons_of_mem _ List.mem_cons_self

theorem GeometryRowBits.blendTipLower_mem_ownerChecks (selector : SelectorCuts)
    (row : RawRow) (geometry : GeometryRowBits) (hnotTip : row.chart ≠ 0)
    (hchart : row.chart = 1) :
    boundaryOwnsB selector.tipCuts (binary64Rat row.coordinateLowerBits)
        geometry.owners.coordinateLower ∈ geometry.ownerChecks selector row := by
  unfold GeometryRowBits.ownerChecks
  apply List.mem_append_right
  rw [if_neg hnotTip, if_pos hchart]
  exact List.mem_cons_self

theorem GeometryRowBits.blendTipUpper_mem_ownerChecks (selector : SelectorCuts)
    (row : RawRow) (geometry : GeometryRowBits) (hnotTip : row.chart ≠ 0)
    (hchart : row.chart = 1) :
    boundaryOwnsB selector.tipCuts (binary64Rat row.coordinateUpperBits)
        geometry.owners.coordinateUpper ∈ geometry.ownerChecks selector row := by
  unfold GeometryRowBits.ownerChecks
  apply List.mem_append_right
  rw [if_neg hnotTip, if_pos hchart]
  exact List.mem_cons_of_mem _ List.mem_cons_self

theorem GeometryRowBits.blendReciprocalLower_mem_ownerChecks
    (selector : SelectorCuts) (row : RawRow) (geometry : GeometryRowBits)
    (hnotTip : row.chart ≠ 0) (hchart : row.chart = 1) :
    boundaryOwnsB selector.tailCuts (binary64Rat row.coordinateUpperBits)⁻¹
        geometry.owners.reciprocalLower ∈ geometry.ownerChecks selector row := by
  unfold GeometryRowBits.ownerChecks
  apply List.mem_append_right
  rw [if_neg hnotTip, if_pos hchart]
  exact List.mem_cons_of_mem _
    (List.mem_cons_of_mem _ List.mem_cons_self)

theorem GeometryRowBits.blendReciprocalUpper_mem_ownerChecks
    (selector : SelectorCuts) (row : RawRow) (geometry : GeometryRowBits)
    (hnotTip : row.chart ≠ 0) (hchart : row.chart = 1) :
    boundaryOwnsB selector.tailCuts (binary64Rat row.coordinateLowerBits)⁻¹
        geometry.owners.reciprocalUpper ∈ geometry.ownerChecks selector row := by
  unfold GeometryRowBits.ownerChecks
  apply List.mem_append_right
  rw [if_neg hnotTip, if_pos hchart]
  exact List.mem_cons_of_mem _
    (List.mem_cons_of_mem _
      (List.mem_cons_of_mem _ List.mem_cons_self))

theorem GeometryRowBits.blendPositive_mem_ownerChecks
    (selector : SelectorCuts) (row : RawRow) (geometry : GeometryRowBits)
    (hnotTip : row.chart ≠ 0) (hchart : row.chart = 1) :
    decide (0 < binary64Rat row.coordinateLowerBits) ∈
      geometry.ownerChecks selector row := by
  unfold GeometryRowBits.ownerChecks
  apply List.mem_append_right
  rw [if_neg hnotTip, if_pos hchart]
  exact List.mem_cons_of_mem _
    (List.mem_cons_of_mem _
      (List.mem_cons_of_mem _
        (List.mem_cons_of_mem _ List.mem_cons_self)))

theorem GeometryRowBits.tailLower_mem_ownerChecks (selector : SelectorCuts)
    (row : RawRow) (geometry : GeometryRowBits) (hnotTip : row.chart ≠ 0)
    (hnotBlend : row.chart ≠ 1) (hchart : row.chart = 2) :
    boundaryOwnsB selector.tailCuts (binary64Rat row.coordinateLowerBits)
        geometry.owners.coordinateLower ∈ geometry.ownerChecks selector row := by
  unfold GeometryRowBits.ownerChecks
  apply List.mem_append_right
  rw [if_neg hnotTip, if_neg hnotBlend, if_pos hchart]
  exact List.mem_cons_self

theorem GeometryRowBits.tailUpper_mem_ownerChecks (selector : SelectorCuts)
    (row : RawRow) (geometry : GeometryRowBits) (hnotTip : row.chart ≠ 0)
    (hnotBlend : row.chart ≠ 1) (hchart : row.chart = 2) :
    boundaryOwnsB selector.tailCuts (binary64Rat row.coordinateUpperBits)
        geometry.owners.coordinateUpper ∈ geometry.ownerChecks selector row := by
  unfold GeometryRowBits.ownerChecks
  apply List.mem_append_right
  rw [if_neg hnotTip, if_neg hnotBlend, if_pos hchart]
  exact List.mem_cons_of_mem _ List.mem_cons_self

theorem GeometryRowBits.false_mem_ownerChecks (selector : SelectorCuts)
    (row : RawRow) (geometry : GeometryRowBits) (hnotTip : row.chart ≠ 0)
    (hnotBlend : row.chart ≠ 1) (hnotTail : row.chart ≠ 2) :
    false ∈ geometry.ownerChecks selector row := by
  unfold GeometryRowBits.ownerChecks
  apply List.mem_append_right
  rw [if_neg hnotTip, if_neg hnotBlend, if_neg hnotTail]
  exact List.mem_cons_self

def GeometryRowBits.validChecks (selector : SelectorCuts)
    (row : RawRow) (geometry : GeometryRowBits) : List Bool :=
  [geometry.ownerAuditB selector row,
   LocalAddress.validForChartB row.chart geometry.primary,
   decide (geometry.cases.map (·.address) =
     boundaryLocals row.chart geometry.owners geometry.primary),
   geometry.cases.all fun boundary =>
     domainContainsB
       (boundary.domain.toChart row.chart)
       (addressSlice selector row.toBox
         (LocalAddress.toCellAddress row.chart boundary.address))]

def GeometryRowBits.validForB (selector : SelectorCuts)
    (row : RawRow) (geometry : GeometryRowBits) : Bool :=
  (geometry.validChecks selector row).all id

theorem toCellAddress_toLocal_tip (nCell : Fin nCellCount)
    (xCell : Fin tipCellCount) :
    LocalAddress.toCellAddress 0
      (CellAddress.toLocal (.tip nCell xCell)) = .tip nCell xCell := by
  simp [LocalAddress.toCellAddress, CellAddress.toLocal,
    Fin.ext_iff, Fin.ofNat]

theorem toCellAddress_toLocal_blend (nCell : Fin nCellCount)
    (xCell : Fin tipCellCount) (zCell : Fin tailCellCount) :
    LocalAddress.toCellAddress 1
      (CellAddress.toLocal (.blend nCell xCell zCell)) =
        .blend nCell xCell zCell := by
  simp [LocalAddress.toCellAddress, CellAddress.toLocal,
    Fin.ext_iff, Fin.ofNat]

theorem toCellAddress_toLocal_tail (nCell : Fin nCellCount)
    (zCell : Fin tailCellCount) :
    LocalAddress.toCellAddress 2
      (CellAddress.toLocal (.tail nCell zCell)) = .tail nCell zCell := by
  simp [LocalAddress.toCellAddress, CellAddress.toLocal,
    Fin.ext_iff, Fin.ofNat]

theorem tip_mem_candidateLocals {owners : OwnerIndices} {nCell xCell : Nat}
    (hnLower : owners.nLower ≤ nCell) (hnUpper : nCell ≤ owners.nUpper)
    (hxLower : owners.coordinateLower ≤ xCell)
    (hxUpper : xCell ≤ owners.coordinateUpper) :
    (⟨nCell, xCell, none⟩ : LocalAddress) ∈ candidateLocals 0 owners := by
  simp only [candidateLocals, ↓reduceIte, List.mem_flatMap, List.mem_map]
  exact ⟨nCell, (mem_inclusiveRange (le_trans hnLower hnUpper)).2
    ⟨hnLower, hnUpper⟩, xCell,
    (mem_inclusiveRange (le_trans hxLower hxUpper)).2 ⟨hxLower, hxUpper⟩, rfl⟩

theorem blend_mem_candidateLocals {owners : OwnerIndices}
    {nCell xCell zCell : Nat}
    (hnLower : owners.nLower ≤ nCell) (hnUpper : nCell ≤ owners.nUpper)
    (hxLower : owners.coordinateLower ≤ xCell)
    (hxUpper : xCell ≤ owners.coordinateUpper)
    (hzLower : owners.reciprocalLower ≤ zCell)
    (hzUpper : zCell ≤ owners.reciprocalUpper) :
    (⟨nCell, xCell, some zCell⟩ : LocalAddress) ∈
      candidateLocals 1 owners := by
  simp only [candidateLocals, OfNat.ofNat, Nat.reduceEqDiff, ↓reduceIte,
    List.mem_flatMap, List.mem_map]
  exact ⟨nCell, (mem_inclusiveRange (le_trans hnLower hnUpper)).2
    ⟨hnLower, hnUpper⟩, xCell,
    (mem_inclusiveRange (le_trans hxLower hxUpper)).2 ⟨hxLower, hxUpper⟩,
    zCell, (mem_inclusiveRange (le_trans hzLower hzUpper)).2
      ⟨hzLower, hzUpper⟩, rfl⟩

theorem tail_mem_candidateLocals {owners : OwnerIndices} {nCell zCell : Nat}
    (hnLower : owners.nLower ≤ nCell) (hnUpper : nCell ≤ owners.nUpper)
    (hzLower : owners.coordinateLower ≤ zCell)
    (hzUpper : zCell ≤ owners.coordinateUpper) :
    (⟨nCell, zCell, none⟩ : LocalAddress) ∈ candidateLocals 2 owners := by
  simp only [candidateLocals, OfNat.ofNat, Nat.reduceEqDiff, ↓reduceIte,
    List.mem_flatMap, List.mem_map]
  exact ⟨nCell, (mem_inclusiveRange (le_trans hnLower hnUpper)).2
    ⟨hnLower, hnUpper⟩, zCell,
    (mem_inclusiveRange (le_trans hzLower hzUpper)).2 ⟨hzLower, hzUpper⟩, rfl⟩

theorem rightOwnerNat_eq_of_boundaryOwnsB {cuts : List ℚ}
    (hsorted : cuts.Pairwise (· < ·)) {x : ℚ} {index : Nat}
    (howns : boundaryOwnsB cuts x index = true) :
    rightOwnerNat cuts (x : ℝ) = index := by
  rw [rightOwnerNat_rat]
  exact rightOwnerRat_eq_of_boundaryOwns cuts hsorted x index
    (boundaryOwnsB_eq_true.mp howns)

structure OwnerAuditFacts (selector : SelectorCuts) (row : RawRow)
    (owners : OwnerIndices) : Prop where
  chart : row.chart = 0 ∨ row.chart = 1 ∨ row.chart = 2
  nLower : rightOwnerNat selector.nCuts
      (binary64Rat row.nLowerBits : ℝ) = owners.nLower
  nUpper : rightOwnerNat selector.nCuts
      (binary64Rat row.nUpperBits : ℝ) = owners.nUpper
  coordinateLower : rightOwnerNat
      (if row.chart = 2 then selector.tailCuts else selector.tipCuts)
      (binary64Rat row.coordinateLowerBits : ℝ) = owners.coordinateLower
  coordinateUpper : rightOwnerNat
      (if row.chart = 2 then selector.tailCuts else selector.tipCuts)
      (binary64Rat row.coordinateUpperBits : ℝ) = owners.coordinateUpper
  reciprocalLower : row.chart = 1 →
    rightOwnerNat selector.tailCuts
      ((binary64Rat row.coordinateUpperBits : ℚ)⁻¹ : ℝ) =
        owners.reciprocalLower
  reciprocalUpper : row.chart = 1 →
    rightOwnerNat selector.tailCuts
      ((binary64Rat row.coordinateLowerBits : ℚ)⁻¹ : ℝ) =
        owners.reciprocalUpper
  blendPositive : row.chart = 1 →
    (0 : ℝ) < binary64Rat row.coordinateLowerBits

theorem GeometryRowBits.ownerAuditB_sound {selector : SelectorCuts}
    {row : RawRow} {geometry : GeometryRowBits}
    (hnSorted : selector.nCuts.Pairwise (· < ·))
    (htipSorted : selector.tipCuts.Pairwise (· < ·))
    (htailSorted : selector.tailCuts.Pairwise (· < ·))
    (haudit : geometry.ownerAuditB selector row = true) :
    OwnerAuditFacts selector row geometry.owners := by
  have hall := List.all_eq_true.mp haudit
  have hnLower : boundaryOwnsB selector.nCuts
      (binary64Rat row.nLowerBits) geometry.owners.nLower = true :=
    hall _ (geometry.nLower_mem_ownerChecks selector row)
  have hnUpper : boundaryOwnsB selector.nCuts
      (binary64Rat row.nUpperBits) geometry.owners.nUpper = true :=
    hall _ (geometry.nUpper_mem_ownerChecks selector row)
  by_cases htip : row.chart = 0
  · have hnotTail : row.chart ≠ 2 := fun htail => by
      have : (0 : Nat) = 2 := htip.symm.trans htail
      omega
    have hcoordinateLower : boundaryOwnsB selector.tipCuts
        (binary64Rat row.coordinateLowerBits)
          geometry.owners.coordinateLower = true := hall _
      (geometry.tipLower_mem_ownerChecks selector row htip)
    have hcoordinateUpper : boundaryOwnsB selector.tipCuts
        (binary64Rat row.coordinateUpperBits)
          geometry.owners.coordinateUpper = true := hall _
      (geometry.tipUpper_mem_ownerChecks selector row htip)
    refine {
      chart := Or.inl htip
      nLower := rightOwnerNat_eq_of_boundaryOwnsB hnSorted hnLower
      nUpper := rightOwnerNat_eq_of_boundaryOwnsB hnSorted hnUpper
      coordinateLower := ?_
      coordinateUpper := ?_
      reciprocalLower := ?_
      reciprocalUpper := ?_
      blendPositive := ?_ }
    · simp only [if_neg hnotTail]
      exact rightOwnerNat_eq_of_boundaryOwnsB htipSorted hcoordinateLower
    · simp only [if_neg hnotTail]
      exact rightOwnerNat_eq_of_boundaryOwnsB htipSorted hcoordinateUpper
    · intro h; omega
    · intro h; omega
    · intro h; omega
  · by_cases hblend : row.chart = 1
    · have hnotTail : row.chart ≠ 2 := fun htail => by
        have : (1 : Nat) = 2 := hblend.symm.trans htail
        omega
      have hcoordinateLower : boundaryOwnsB selector.tipCuts
          (binary64Rat row.coordinateLowerBits)
            geometry.owners.coordinateLower = true := hall _
        (geometry.blendTipLower_mem_ownerChecks selector row htip hblend)
      have hcoordinateUpper : boundaryOwnsB selector.tipCuts
          (binary64Rat row.coordinateUpperBits)
            geometry.owners.coordinateUpper = true := hall _
        (geometry.blendTipUpper_mem_ownerChecks selector row htip hblend)
      have hreciprocalLower : boundaryOwnsB selector.tailCuts
          (binary64Rat row.coordinateUpperBits)⁻¹
            geometry.owners.reciprocalLower = true := hall _
        (geometry.blendReciprocalLower_mem_ownerChecks selector row htip hblend)
      have hreciprocalUpper : boundaryOwnsB selector.tailCuts
          (binary64Rat row.coordinateLowerBits)⁻¹
            geometry.owners.reciprocalUpper = true := hall _
        (geometry.blendReciprocalUpper_mem_ownerChecks selector row htip hblend)
      have hpositive : decide (0 < binary64Rat row.coordinateLowerBits) =
          true := hall _
        (geometry.blendPositive_mem_ownerChecks selector row htip hblend)
      refine {
        chart := Or.inr (Or.inl hblend)
        nLower := rightOwnerNat_eq_of_boundaryOwnsB hnSorted hnLower
        nUpper := rightOwnerNat_eq_of_boundaryOwnsB hnSorted hnUpper
        coordinateLower := ?_
        coordinateUpper := ?_
        reciprocalLower := ?_
        reciprocalUpper := ?_
        blendPositive := ?_ }
      · simp only [if_neg hnotTail]
        exact rightOwnerNat_eq_of_boundaryOwnsB htipSorted hcoordinateLower
      · simp only [if_neg hnotTail]
        exact rightOwnerNat_eq_of_boundaryOwnsB htipSorted hcoordinateUpper
      · intro _
        simpa only [Rat.cast_inv] using
          rightOwnerNat_eq_of_boundaryOwnsB htailSorted hreciprocalLower
      · intro _
        simpa only [Rat.cast_inv] using
          rightOwnerNat_eq_of_boundaryOwnsB htailSorted hreciprocalUpper
      · intro _
        have hpositiveRat : (0 : ℚ) < binary64Rat row.coordinateLowerBits :=
          of_decide_eq_true hpositive
        exact_mod_cast hpositiveRat
    · have htail : row.chart = 2 := by
        by_contra hnotTail
        have hfalse := hall false
          (geometry.false_mem_ownerChecks selector row htip hblend hnotTail)
        simp at hfalse
      have hcoordinateLower : boundaryOwnsB selector.tailCuts
          (binary64Rat row.coordinateLowerBits)
            geometry.owners.coordinateLower = true := hall _
        (geometry.tailLower_mem_ownerChecks selector row htip hblend htail)
      have hcoordinateUpper : boundaryOwnsB selector.tailCuts
          (binary64Rat row.coordinateUpperBits)
            geometry.owners.coordinateUpper = true := hall _
        (geometry.tailUpper_mem_ownerChecks selector row htip hblend htail)
      refine {
        chart := Or.inr (Or.inr htail)
        nLower := rightOwnerNat_eq_of_boundaryOwnsB hnSorted hnLower
        nUpper := rightOwnerNat_eq_of_boundaryOwnsB hnSorted hnUpper
        coordinateLower := ?_
        coordinateUpper := ?_
        reciprocalLower := ?_
        reciprocalUpper := ?_
        blendPositive := ?_ }
      · simp only [if_pos htail]
        exact rightOwnerNat_eq_of_boundaryOwnsB htailSorted hcoordinateLower
      · simp only [if_pos htail]
        exact rightOwnerNat_eq_of_boundaryOwnsB htailSorted hcoordinateUpper
      · intro h; omega
      · intro h; omega
      · intro h; omega

theorem candidate_toLocal_mem {selector : SelectorCuts} {row : RawRow}
    {owners : OwnerIndices} (hfacts : OwnerAuditFacts selector row owners)
    (address : CellAddress)
    (hcandidate : CandidateAddress selector row.toBox address) :
    CellAddress.toLocal address ∈ candidateLocals row.chart owners := by
  cases address with
  | tip nCell xCell =>
      rcases hcandidate with ⟨hchart, hn, hx⟩
      change row.chart = 0 at hchart
      change DirectIndexCandidate selector.nCuts
        (binary64Rat row.nLowerBits : ℝ)
        (binary64Rat row.nUpperBits : ℝ) nCell at hn
      change DirectIndexCandidate selector.tipCuts
        (binary64Rat row.coordinateLowerBits : ℝ)
        (binary64Rat row.coordinateUpperBits : ℝ) xCell at hx
      have hcoordinateLower : rightOwnerNat selector.tipCuts
          (binary64Rat row.coordinateLowerBits : ℝ) = owners.coordinateLower := by
        simpa [hchart] using hfacts.coordinateLower
      have hcoordinateUpper : rightOwnerNat selector.tipCuts
          (binary64Rat row.coordinateUpperBits : ℝ) = owners.coordinateUpper := by
        simpa [hchart] using hfacts.coordinateUpper
      unfold DirectIndexCandidate at hn hx
      rw [hfacts.nLower, hfacts.nUpper] at hn
      rw [hcoordinateLower, hcoordinateUpper] at hx
      rw [hchart]
      apply tip_mem_candidateLocals
      · exact hn.1
      · exact hn.2
      · exact hx.1
      · exact hx.2
  | blend nCell xCell zCell =>
      rcases hcandidate with ⟨hchart, hn, hx, hz, _hfeasible⟩
      change row.chart = 1 at hchart
      change DirectIndexCandidate selector.nCuts
        (binary64Rat row.nLowerBits : ℝ)
        (binary64Rat row.nUpperBits : ℝ) nCell at hn
      change DirectIndexCandidate selector.tipCuts
        (binary64Rat row.coordinateLowerBits : ℝ)
        (binary64Rat row.coordinateUpperBits : ℝ) xCell at hx
      have hcoordinateLower : rightOwnerNat selector.tipCuts
          (binary64Rat row.coordinateLowerBits : ℝ) = owners.coordinateLower := by
        simpa [hchart] using hfacts.coordinateLower
      have hcoordinateUpper : rightOwnerNat selector.tipCuts
          (binary64Rat row.coordinateUpperBits : ℝ) = owners.coordinateUpper := by
        simpa [hchart] using hfacts.coordinateUpper
      unfold DirectIndexCandidate at hn hx hz
      rw [hfacts.nLower, hfacts.nUpper] at hn
      rw [hcoordinateLower, hcoordinateUpper] at hx
      rw [hfacts.reciprocalLower hchart,
        hfacts.reciprocalUpper hchart] at hz
      rw [hchart]
      apply blend_mem_candidateLocals
      · exact hn.1
      · exact hn.2
      · exact hx.1
      · exact hx.2
      · exact hz.1
      · exact hz.2
  | tail nCell zCell =>
      rcases hcandidate with ⟨hchart, hn, hz⟩
      change row.chart = 2 at hchart
      change DirectIndexCandidate selector.nCuts
        (binary64Rat row.nLowerBits : ℝ)
        (binary64Rat row.nUpperBits : ℝ) nCell at hn
      change DirectIndexCandidate selector.tailCuts
        (binary64Rat row.coordinateLowerBits : ℝ)
        (binary64Rat row.coordinateUpperBits : ℝ) zCell at hz
      have hcoordinateLower : rightOwnerNat selector.tailCuts
          (binary64Rat row.coordinateLowerBits : ℝ) = owners.coordinateLower := by
        simpa [hchart] using hfacts.coordinateLower
      have hcoordinateUpper : rightOwnerNat selector.tailCuts
          (binary64Rat row.coordinateUpperBits : ℝ) = owners.coordinateUpper := by
        simpa [hchart] using hfacts.coordinateUpper
      unfold DirectIndexCandidate at hn hz
      rw [hfacts.nLower, hfacts.nUpper] at hn
      rw [hcoordinateLower, hcoordinateUpper] at hz
      rw [hchart]
      apply tail_mem_candidateLocals
      · exact hn.1
      · exact hn.2
      · exact hz.1
      · exact hz.2

theorem toCellAddress_toLocal_of_candidate {selector : SelectorCuts}
    {row : RawRow} {address : CellAddress}
    (hcandidate : CandidateAddress selector row.toBox address) :
    LocalAddress.toCellAddress row.chart (CellAddress.toLocal address) =
      address := by
  cases address with
  | tip nCell xCell =>
      have hchart := hcandidate.1
      change row.chart = 0 at hchart
      rw [hchart]
      exact toCellAddress_toLocal_tip nCell xCell
  | blend nCell xCell zCell =>
      have hchart := hcandidate.1
      change row.chart = 1 at hchart
      rw [hchart]
      exact toCellAddress_toLocal_blend nCell xCell zCell
  | tail nCell zCell =>
      have hchart := hcandidate.1
      change row.chart = 2 at hchart
      rw [hchart]
      exact toCellAddress_toLocal_tail nCell zCell

def GeometryRowBits.validForB_sound {selector : SelectorCuts}
    {row : RawRow} {geometry : GeometryRowBits}
    (hnSorted : selector.nCuts.Pairwise (· < ·))
    (htipSorted : selector.tipCuts.Pairwise (· < ·))
    (htailSorted : selector.tailCuts.Pairwise (· < ·))
    (hvalid : geometry.validForB selector row = true) :
    SelectorGeometryCoverage selector row.toBox
      (LocalAddress.toCellAddress row.chart geometry.primary) := by
  have hall := List.all_eq_true.mp hvalid
  have howner : geometry.ownerAuditB selector row = true :=
    hall _ List.mem_cons_self
  have hmapBool : decide (geometry.cases.map (·.address) =
      boundaryLocals row.chart geometry.owners geometry.primary) = true :=
    hall _ (List.mem_cons_of_mem _
      (List.mem_cons_of_mem _ List.mem_cons_self))
  have hdomains : geometry.cases.all (fun boundary =>
      domainContainsB
        (boundary.domain.toChart row.chart)
        (addressSlice selector row.toBox
          (LocalAddress.toCellAddress row.chart boundary.address))) = true :=
    hall _ (List.mem_cons_of_mem _
      (List.mem_cons_of_mem _
        (List.mem_cons_of_mem _ List.mem_cons_self)))
  have hfacts := geometry.ownerAuditB_sound hnSorted htipSorted htailSorted howner
  have hmap := of_decide_eq_true hmapBool
  refine {
    cases := geometry.cases.map (GeometryCaseBits.toGeometry row.chart)
    chart := hfacts.chart
    blendPositive := hfacts.blendPositive
    addresses := ?_
    sliceContained := ?_ }
  · intro address hcandidate
    have hlocal := candidate_toLocal_mem hfacts address hcandidate
    have hroundtrip := toCellAddress_toLocal_of_candidate hcandidate
    by_cases hprimary : CellAddress.toLocal address = geometry.primary
    · apply Or.inl
      calc
        address = LocalAddress.toCellAddress row.chart
            (CellAddress.toLocal address) := hroundtrip.symm
        _ = LocalAddress.toCellAddress row.chart geometry.primary :=
          congrArg (LocalAddress.toCellAddress row.chart) hprimary
    · apply Or.inr
      have hboundaryLocal : CellAddress.toLocal address ∈
          boundaryLocals row.chart geometry.owners geometry.primary := by
        simp only [boundaryLocals, List.mem_filter]
        exact ⟨hlocal, by simpa only [bne_iff_ne]⟩
      rw [← hmap] at hboundaryLocal
      obtain ⟨boundary, hboundaryMem, haddress⟩ :=
        List.mem_map.mp hboundaryLocal
      refine ⟨GeometryCaseBits.toGeometry row.chart boundary,
        List.mem_map.mpr ⟨boundary, hboundaryMem, rfl⟩, ?_⟩
      calc
        address = LocalAddress.toCellAddress row.chart
            (CellAddress.toLocal address) := hroundtrip.symm
        _ = LocalAddress.toCellAddress row.chart boundary.address := by
          rw [haddress]
  · intro boundary hboundaryMem
    obtain ⟨rawBoundary, hrawMem, rfl⟩ := List.mem_map.mp hboundaryMem
    apply domainContainsB_eq_true.mp
    exact (List.all_eq_true.mp hdomains) rawBoundary hrawMem

/-! ## Kernel-reducible canonical-slice checker

The earlier `GeometryRowBits` format can audit arbitrary external rectangles,
but rational comparison is intentionally opaque to definitional reduction.
The all-row handoff below checks binary64 owners with scaled integers and uses
the canonical selector slice itself as each boundary domain.  Thus domain
inclusion is reflexive and arithmetic replay remains a separate attachment. -/

structure CanonicalGeometryRowBits where
  owners : OwnerIndices
  primary : LocalAddress
  cases : List LocalAddress
  deriving DecidableEq, Repr

def CanonicalGeometryRowBits.ownerChecks (knots : AtlasKnotBits)
    (row : RawRow) (geometry : CanonicalGeometryRowBits) : List Bool :=
  let nCuts := interiorBitCuts knots.nKnots
  let tipCuts := interiorBitCuts knots.tipKnots
  let tailCuts := interiorBitCuts knots.tailKnots
  if row.chart = 0 then
    [boundaryOwnsBitsB nCuts row.nLowerBits geometry.owners.nLower,
     boundaryOwnsBitsB nCuts row.nUpperBits geometry.owners.nUpper,
     boundaryOwnsBitsB tipCuts row.coordinateLowerBits
       geometry.owners.coordinateLower,
     boundaryOwnsBitsB tipCuts row.coordinateUpperBits
       geometry.owners.coordinateUpper]
  else if row.chart = 1 then
    [boundaryOwnsBitsB nCuts row.nLowerBits geometry.owners.nLower,
     boundaryOwnsBitsB nCuts row.nUpperBits geometry.owners.nUpper,
     boundaryOwnsBitsB tipCuts row.coordinateLowerBits
       geometry.owners.coordinateLower,
     boundaryOwnsBitsB tipCuts row.coordinateUpperBits
       geometry.owners.coordinateUpper,
     boundaryOwnsReciprocalBitsB tailCuts row.coordinateUpperBits
       geometry.owners.reciprocalLower,
     boundaryOwnsReciprocalBitsB tailCuts row.coordinateLowerBits
       geometry.owners.reciprocalUpper,
     MPFIEvaluator.zeroScaled.blt (binary64Scaled row.coordinateLowerBits)]
  else if row.chart = 2 then
    [boundaryOwnsBitsB nCuts row.nLowerBits geometry.owners.nLower,
     boundaryOwnsBitsB nCuts row.nUpperBits geometry.owners.nUpper,
     boundaryOwnsBitsB tailCuts row.coordinateLowerBits
       geometry.owners.coordinateLower,
     boundaryOwnsBitsB tailCuts row.coordinateUpperBits
       geometry.owners.coordinateUpper]
  else [false]

def CanonicalGeometryRowBits.ownerAuditB (knots : AtlasKnotBits)
    (row : RawRow) (geometry : CanonicalGeometryRowBits) : Bool :=
  (geometry.ownerChecks knots row).all id

def CanonicalGeometryRowBits.validChecks (knots : AtlasKnotBits)
    (row : RawRow) (geometry : CanonicalGeometryRowBits) : List Bool :=
  [geometry.ownerAuditB knots row,
   LocalAddress.validForChartB row.chart geometry.primary,
   decide (geometry.cases =
     canonicalBoundaryLocals knots row geometry.owners geometry.primary)]

def CanonicalGeometryRowBits.validForB (knots : AtlasKnotBits)
    (row : RawRow) (geometry : CanonicalGeometryRowBits) : Bool :=
  (geometry.validChecks knots row).all id

structure SelectorBitsMatch (selector : SelectorCuts)
    (knots : AtlasKnotBits) : Prop where
  nCuts : selector.nCuts =
    (interiorBitCuts knots.nKnots).map binary64Rat
  tipCuts : selector.tipCuts =
    (interiorBitCuts knots.tipKnots).map binary64Rat
  tailCuts : selector.tailCuts =
    (interiorBitCuts knots.tailKnots).map binary64Rat

theorem directSliceBits_lower_toRat {ratCuts : List ℚ}
    {bitCuts : List Nat} (hmatch : ratCuts = bitCuts.map binary64Rat)
    (lowerBits upperBits index : Nat) :
    binary64Rat (directSliceBits bitCuts lowerBits upperBits index).1 =
      (directSlice ratCuts ⟨binary64Rat lowerBits,
        binary64Rat upperBits⟩ index).lower := by
  rw [hmatch]
  exact congrArg Prod.fst
    (directSliceBits_toRat bitCuts lowerBits upperBits index)

theorem directSliceBits_upper_toRat {ratCuts : List ℚ}
    {bitCuts : List Nat} (hmatch : ratCuts = bitCuts.map binary64Rat)
    (lowerBits upperBits index : Nat) :
    binary64Rat (directSliceBits bitCuts lowerBits upperBits index).2 =
      (directSlice ratCuts ⟨binary64Rat lowerBits,
        binary64Rat upperBits⟩ index).upper := by
  rw [hmatch]
  exact congrArg Prod.snd
    (directSliceBits_toRat bitCuts lowerBits upperBits index)

theorem blendLowerCompatibleBitsB_eq_true
    {selector : SelectorCuts} {knots : AtlasKnotBits}
    (hmatch : SelectorBitsMatch selector knots) (row : RawRow)
    (xCell zCell : Nat) :
    let xEndpoints := directSliceBits (interiorBitCuts knots.tipKnots)
      row.coordinateLowerBits row.coordinateUpperBits xCell
    blendLowerCompatibleBitsB (interiorBitCuts knots.tailKnots)
        xEndpoints.1 zCell = true ↔
      blendLowerCompatible selector row.toBox.domain.coordinateRange
        xCell zCell := by
  dsimp only
  cases zCell with
  | zero => simp [blendLowerCompatibleBitsB, blendLowerCompatible]
  | succ index =>
      cases hcut : (interiorBitCuts knots.tailKnots)[index]? with
      | none =>
          simp [blendLowerCompatibleBitsB, blendLowerCompatible,
            hmatch.tailCuts, hcut]
      | some lowerCut =>
          have hxLower := directSliceBits_lower_toRat hmatch.tipCuts
            row.coordinateLowerBits row.coordinateUpperBits xCell
          have hone : MPFIEvaluator.oneScaled.toRat = (1 : ℚ) := by
            norm_num [MPFIEvaluator.oneScaled, ScaledDyadic.toRat]
          calc
            blendLowerCompatibleBitsB
                (interiorBitCuts knots.tailKnots)
                (directSliceBits (interiorBitCuts knots.tipKnots)
                  row.coordinateLowerBits row.coordinateUpperBits xCell).1
                (index + 1) = true ↔
                (MPFIEvaluator.scaledMul
                    (binary64Scaled
                      (directSliceBits (interiorBitCuts knots.tipKnots)
                        row.coordinateLowerBits row.coordinateUpperBits
                        xCell).1)
                    (binary64Scaled lowerCut)).toRat ≤
                  MPFIEvaluator.oneScaled.toRat := by
                    simp only [blendLowerCompatibleBitsB, hcut]
                    exact ScaledDyadic.ble_eq_true_iff _ _
            _ ↔ binary64Rat
                    (directSliceBits (interiorBitCuts knots.tipKnots)
                      row.coordinateLowerBits row.coordinateUpperBits
                      xCell).1 * binary64Rat lowerCut ≤ 1 := by
                  rw [scaledMul_toRat, hone]
            _ ↔ ((binary64Rat
                    (directSliceBits (interiorBitCuts knots.tipKnots)
                      row.coordinateLowerBits row.coordinateUpperBits
                      xCell).1 : ℚ) : ℝ) *
                    (binary64Rat lowerCut : ℝ) ≤ 1 := by
                  constructor <;> intro h <;> exact_mod_cast h
            _ ↔ (((directSlice selector.tipCuts
                    row.toBox.domain.coordinateRange xCell).lower : ℝ) *
                    (binary64Rat lowerCut : ℝ) ≤ 1) := by
                  rw [hxLower]
            _ ↔ blendLowerCompatible selector
                    row.toBox.domain.coordinateRange xCell (index + 1) := by
                  unfold blendLowerCompatible
                  rw [hmatch.tailCuts]
                  simp [hcut]

theorem blendUpperCompatibleBitsB_eq_true
    {selector : SelectorCuts} {knots : AtlasKnotBits}
    (hmatch : SelectorBitsMatch selector knots) (row : RawRow)
    (xCell zCell : Nat) :
    let xEndpoints := directSliceBits (interiorBitCuts knots.tipKnots)
      row.coordinateLowerBits row.coordinateUpperBits xCell
    blendUpperCompatibleBitsB (interiorBitCuts knots.tailKnots)
        xEndpoints.2 zCell = true ↔
      blendUpperCompatible selector row.toBox.domain.coordinateRange
        xCell zCell := by
  dsimp only
  cases hcut : (interiorBitCuts knots.tailKnots)[zCell]? with
  | none =>
      simp [blendUpperCompatibleBitsB, blendUpperCompatible,
        hmatch.tailCuts, hcut]
  | some upperCut =>
      have hxUpper := directSliceBits_upper_toRat hmatch.tipCuts
        row.coordinateLowerBits row.coordinateUpperBits xCell
      have hone : MPFIEvaluator.oneScaled.toRat = (1 : ℚ) := by
        norm_num [MPFIEvaluator.oneScaled, ScaledDyadic.toRat]
      calc
        blendUpperCompatibleBitsB (interiorBitCuts knots.tailKnots)
            (directSliceBits (interiorBitCuts knots.tipKnots)
              row.coordinateLowerBits row.coordinateUpperBits xCell).2
            zCell = true ↔
            MPFIEvaluator.oneScaled.toRat ≤
              (MPFIEvaluator.scaledMul (binary64Scaled upperCut)
                (binary64Scaled
                  (directSliceBits (interiorBitCuts knots.tipKnots)
                    row.coordinateLowerBits row.coordinateUpperBits
                    xCell).2)).toRat := by
                simp only [blendUpperCompatibleBitsB, hcut]
                exact ScaledDyadic.ble_eq_true_iff _ _
        _ ↔ 1 ≤ binary64Rat upperCut *
                binary64Rat
                  (directSliceBits (interiorBitCuts knots.tipKnots)
                    row.coordinateLowerBits row.coordinateUpperBits
                    xCell).2 := by
              rw [scaledMul_toRat, hone]
        _ ↔ (1 : ℝ) ≤ (binary64Rat upperCut : ℝ) *
                ((binary64Rat
                  (directSliceBits (interiorBitCuts knots.tipKnots)
                    row.coordinateLowerBits row.coordinateUpperBits
                    xCell).2 : ℚ) : ℝ) := by
              constructor <;> intro h <;> exact_mod_cast h
        _ ↔ (1 : ℝ) ≤ (binary64Rat upperCut : ℝ) *
                (directSlice selector.tipCuts
                  row.toBox.domain.coordinateRange xCell).upper := by
              rw [hxUpper]
        _ ↔ blendUpperCompatible selector row.toBox.domain.coordinateRange
                xCell zCell := by
              unfold blendUpperCompatible
              rw [hmatch.tailCuts]
              simp [hcut]

theorem blendPairFeasibleBitsB_eq_true
    {selector : SelectorCuts} {knots : AtlasKnotBits}
    (hmatch : SelectorBitsMatch selector knots) (row : RawRow)
    (xCell zCell : Nat) :
    blendPairFeasibleBitsB knots row xCell zCell = true ↔
      blendLowerCompatible selector row.toBox.domain.coordinateRange
          xCell zCell ∧
      blendUpperCompatible selector row.toBox.domain.coordinateRange
          xCell zCell := by
  have hlower :=
    blendLowerCompatibleBitsB_eq_true hmatch row xCell zCell
  have hupper :=
    blendUpperCompatibleBitsB_eq_true hmatch row xCell zCell
  dsimp only at hlower hupper
  simpa only [blendPairFeasibleBitsB, Bool.and_eq_true] using
    and_congr hlower hupper

theorem candidate_toLocal_mem_canonical
    {selector : SelectorCuts} {knots : AtlasKnotBits} {row : RawRow}
    {owners : OwnerIndices} (hmatch : SelectorBitsMatch selector knots)
    (hfacts : OwnerAuditFacts selector row owners) (address : CellAddress)
    (hcandidate : CandidateAddress selector row.toBox address) :
    CellAddress.toLocal address ∈
      canonicalCandidateLocals knots row owners := by
  have hlocal := candidate_toLocal_mem hfacts address hcandidate
  simp only [canonicalCandidateLocals, List.mem_filter]
  refine ⟨hlocal, ?_⟩
  cases address with
  | tip nCell xCell =>
      rcases hcandidate with ⟨hchart, _hn, _hx⟩
      change row.chart = 0 at hchart
      simp [hchart]
  | blend nCell xCell zCell =>
      rcases hcandidate with ⟨hchart, _hn, _hx, _hz, hfeasible⟩
      change row.chart = 1 at hchart
      have hbits := (blendPairFeasibleBitsB_eq_true hmatch row xCell zCell).mpr
        ⟨hfeasible.2.1, hfeasible.2.2⟩
      rw [if_pos hchart]
      exact hbits
  | tail nCell zCell =>
      rcases hcandidate with ⟨hchart, _hn, _hz⟩
      change row.chart = 2 at hchart
      simp [hchart]

theorem rightOwnerNat_eq_of_boundaryOwnsBitsB {ratCuts : List ℚ}
    {bitCuts : List Nat} (hmatch : ratCuts = bitCuts.map binary64Rat)
    (hsorted : ratCuts.Pairwise (· < ·)) {xBits index : Nat}
    (howns : boundaryOwnsBitsB bitCuts xBits index = true) :
    rightOwnerNat ratCuts (binary64Rat xBits : ℝ) = index := by
  rw [rightOwnerNat_rat]
  apply rightOwnerRat_eq_of_boundaryOwns ratCuts hsorted
  rw [hmatch]
  exact boundaryOwnsBitsB_eq_true.mp howns

theorem rightOwnerNat_eq_of_boundaryOwnsReciprocalBitsB
    {ratCuts : List ℚ} {bitCuts : List Nat}
    (hmatch : ratCuts = bitCuts.map binary64Rat)
    (hsorted : ratCuts.Pairwise (· < ·)) {xBits index : Nat}
    (hx : (0 : ℚ) < binary64Rat xBits)
    (hcuts : ∀ cut ∈ bitCuts, (0 : ℚ) < binary64Rat cut)
    (howns : boundaryOwnsReciprocalBitsB bitCuts xBits index = true) :
    rightOwnerNat ratCuts ((binary64Rat xBits : ℝ)⁻¹) = index := by
  rw [← Rat.cast_inv, rightOwnerNat_rat]
  apply rightOwnerRat_eq_of_boundaryOwns ratCuts hsorted
  rw [hmatch]
  exact boundaryOwnsReciprocalBitsB_eq_true hx hcuts |>.mp howns

theorem CanonicalGeometryRowBits.ownerAuditB_sound
    {selector : SelectorCuts} {knots : AtlasKnotBits}
    {row : RawRow} {geometry : CanonicalGeometryRowBits}
    (hmatch : SelectorBitsMatch selector knots)
    (hnSorted : selector.nCuts.Pairwise (· < ·))
    (htipSorted : selector.tipCuts.Pairwise (· < ·))
    (htailSorted : selector.tailCuts.Pairwise (· < ·))
    (htailPositive : ∀ cut ∈ interiorBitCuts knots.tailKnots,
      (0 : ℚ) < binary64Rat cut)
    (hrowValid : row.Valid)
    (haudit : geometry.ownerAuditB knots row = true) :
    OwnerAuditFacts selector row geometry.owners := by
  have hall := List.all_eq_true.mp haudit
  by_cases htip : row.chart = 0
  · have hnLower : boundaryOwnsBitsB (interiorBitCuts knots.nKnots)
        row.nLowerBits geometry.owners.nLower = true := hall _ (by
      unfold CanonicalGeometryRowBits.ownerChecks
      rw [if_pos htip]
      exact List.mem_cons_self)
    have hnUpper : boundaryOwnsBitsB (interiorBitCuts knots.nKnots)
        row.nUpperBits geometry.owners.nUpper = true := hall _ (by
      unfold CanonicalGeometryRowBits.ownerChecks
      rw [if_pos htip]
      exact List.mem_cons_of_mem _ List.mem_cons_self)
    have hcoordinateLower :
        boundaryOwnsBitsB (interiorBitCuts knots.tipKnots)
          row.coordinateLowerBits geometry.owners.coordinateLower = true :=
      hall _ (by
        unfold CanonicalGeometryRowBits.ownerChecks
        rw [if_pos htip]
        exact List.mem_cons_of_mem _
          (List.mem_cons_of_mem _ List.mem_cons_self))
    have hcoordinateUpper :
        boundaryOwnsBitsB (interiorBitCuts knots.tipKnots)
          row.coordinateUpperBits geometry.owners.coordinateUpper = true :=
      hall _ (by
        unfold CanonicalGeometryRowBits.ownerChecks
        rw [if_pos htip]
        exact List.mem_cons_of_mem _
          (List.mem_cons_of_mem _
            (List.mem_cons_of_mem _ List.mem_cons_self)))
    have hnotTail : row.chart ≠ 2 := fun htail => by
      have : (0 : Nat) = 2 := htip.symm.trans htail
      omega
    refine {
      chart := Or.inl htip
      nLower := rightOwnerNat_eq_of_boundaryOwnsBitsB hmatch.nCuts
        hnSorted hnLower
      nUpper := rightOwnerNat_eq_of_boundaryOwnsBitsB hmatch.nCuts
        hnSorted hnUpper
      coordinateLower := ?_
      coordinateUpper := ?_
      reciprocalLower := ?_
      reciprocalUpper := ?_
      blendPositive := ?_ }
    · simp only [if_neg hnotTail]
      exact rightOwnerNat_eq_of_boundaryOwnsBitsB hmatch.tipCuts
        htipSorted hcoordinateLower
    · simp only [if_neg hnotTail]
      exact rightOwnerNat_eq_of_boundaryOwnsBitsB hmatch.tipCuts
        htipSorted hcoordinateUpper
    · intro h; omega
    · intro h; omega
    · intro h; omega
  · by_cases hblend : row.chart = 1
    · have hnLower : boundaryOwnsBitsB (interiorBitCuts knots.nKnots)
          row.nLowerBits geometry.owners.nLower = true := hall _ (by
        unfold CanonicalGeometryRowBits.ownerChecks
        rw [if_neg htip, if_pos hblend]
        exact List.mem_cons_self)
      have hnUpper : boundaryOwnsBitsB (interiorBitCuts knots.nKnots)
          row.nUpperBits geometry.owners.nUpper = true := hall _ (by
        unfold CanonicalGeometryRowBits.ownerChecks
        rw [if_neg htip, if_pos hblend]
        exact List.mem_cons_of_mem _ List.mem_cons_self)
      have hcoordinateLower :
          boundaryOwnsBitsB (interiorBitCuts knots.tipKnots)
            row.coordinateLowerBits geometry.owners.coordinateLower = true :=
        hall _ (by
          unfold CanonicalGeometryRowBits.ownerChecks
          rw [if_neg htip, if_pos hblend]
          exact List.mem_cons_of_mem _
            (List.mem_cons_of_mem _ List.mem_cons_self))
      have hcoordinateUpper :
          boundaryOwnsBitsB (interiorBitCuts knots.tipKnots)
            row.coordinateUpperBits geometry.owners.coordinateUpper = true :=
        hall _ (by
          unfold CanonicalGeometryRowBits.ownerChecks
          rw [if_neg htip, if_pos hblend]
          exact List.mem_cons_of_mem _
            (List.mem_cons_of_mem _
              (List.mem_cons_of_mem _ List.mem_cons_self)))
      have hreciprocalLower :
          boundaryOwnsReciprocalBitsB (interiorBitCuts knots.tailKnots)
            row.coordinateUpperBits geometry.owners.reciprocalLower = true :=
        hall _ (by
          unfold CanonicalGeometryRowBits.ownerChecks
          rw [if_neg htip, if_pos hblend]
          exact List.mem_cons_of_mem _
            (List.mem_cons_of_mem _
              (List.mem_cons_of_mem _
                (List.mem_cons_of_mem _ List.mem_cons_self))))
      have hreciprocalUpper :
          boundaryOwnsReciprocalBitsB (interiorBitCuts knots.tailKnots)
            row.coordinateLowerBits geometry.owners.reciprocalUpper = true :=
        hall _ (by
          unfold CanonicalGeometryRowBits.ownerChecks
          rw [if_neg htip, if_pos hblend]
          exact List.mem_cons_of_mem _
            (List.mem_cons_of_mem _
              (List.mem_cons_of_mem _
                (List.mem_cons_of_mem _
                  (List.mem_cons_of_mem _ List.mem_cons_self)))))
      have hpositive : MPFIEvaluator.zeroScaled.blt
          (binary64Scaled row.coordinateLowerBits) = true := hall _ (by
        unfold CanonicalGeometryRowBits.ownerChecks
        rw [if_neg htip, if_pos hblend]
        exact List.mem_cons_of_mem _
          (List.mem_cons_of_mem _
            (List.mem_cons_of_mem _
              (List.mem_cons_of_mem _
                (List.mem_cons_of_mem _
                  (List.mem_cons_of_mem _ List.mem_cons_self))))))
      have hpositiveRat : (0 : ℚ) < binary64Rat row.coordinateLowerBits := by
        have := (ScaledDyadic.blt_eq_true_iff _ _).mp hpositive
        simpa [MPFIEvaluator.zeroScaled, ScaledDyadic.toRat] using this
      have hpositiveUpper : (0 : ℚ) < binary64Rat row.coordinateUpperBits := by
        have hwell : binary64Rat row.coordinateLowerBits ≤
            binary64Rat row.coordinateUpperBits :=
          (boxWellFormed_of_valid row hrowValid).2.1
        exact hpositiveRat.trans_le hwell
      have hnotTail : row.chart ≠ 2 := fun htail => by
        have : (1 : Nat) = 2 := hblend.symm.trans htail
        omega
      refine {
        chart := Or.inr (Or.inl hblend)
        nLower := rightOwnerNat_eq_of_boundaryOwnsBitsB hmatch.nCuts
          hnSorted hnLower
        nUpper := rightOwnerNat_eq_of_boundaryOwnsBitsB hmatch.nCuts
          hnSorted hnUpper
        coordinateLower := ?_
        coordinateUpper := ?_
        reciprocalLower := ?_
        reciprocalUpper := ?_
        blendPositive := ?_ }
      · simp only [if_neg hnotTail]
        exact rightOwnerNat_eq_of_boundaryOwnsBitsB hmatch.tipCuts
          htipSorted hcoordinateLower
      · simp only [if_neg hnotTail]
        exact rightOwnerNat_eq_of_boundaryOwnsBitsB hmatch.tipCuts
          htipSorted hcoordinateUpper
      · intro _
        exact rightOwnerNat_eq_of_boundaryOwnsReciprocalBitsB
          hmatch.tailCuts htailSorted hpositiveUpper htailPositive
          hreciprocalLower
      · intro _
        exact rightOwnerNat_eq_of_boundaryOwnsReciprocalBitsB
          hmatch.tailCuts htailSorted hpositiveRat htailPositive
          hreciprocalUpper
      · intro _
        exact_mod_cast hpositiveRat
    · have htail : row.chart = 2 := by
        by_contra hnotTail
        have hfalse := hall false (by
          unfold CanonicalGeometryRowBits.ownerChecks
          rw [if_neg htip, if_neg hblend, if_neg hnotTail]
          exact List.mem_cons_self)
        simp at hfalse
      have hnLower : boundaryOwnsBitsB (interiorBitCuts knots.nKnots)
          row.nLowerBits geometry.owners.nLower = true := hall _ (by
        unfold CanonicalGeometryRowBits.ownerChecks
        rw [if_neg htip, if_neg hblend, if_pos htail]
        exact List.mem_cons_self)
      have hnUpper : boundaryOwnsBitsB (interiorBitCuts knots.nKnots)
          row.nUpperBits geometry.owners.nUpper = true := hall _ (by
        unfold CanonicalGeometryRowBits.ownerChecks
        rw [if_neg htip, if_neg hblend, if_pos htail]
        exact List.mem_cons_of_mem _ List.mem_cons_self)
      have hcoordinateLower :
          boundaryOwnsBitsB (interiorBitCuts knots.tailKnots)
            row.coordinateLowerBits geometry.owners.coordinateLower = true :=
        hall _ (by
          unfold CanonicalGeometryRowBits.ownerChecks
          rw [if_neg htip, if_neg hblend, if_pos htail]
          exact List.mem_cons_of_mem _
            (List.mem_cons_of_mem _ List.mem_cons_self))
      have hcoordinateUpper :
          boundaryOwnsBitsB (interiorBitCuts knots.tailKnots)
            row.coordinateUpperBits geometry.owners.coordinateUpper = true :=
        hall _ (by
          unfold CanonicalGeometryRowBits.ownerChecks
          rw [if_neg htip, if_neg hblend, if_pos htail]
          exact List.mem_cons_of_mem _
            (List.mem_cons_of_mem _
              (List.mem_cons_of_mem _ List.mem_cons_self)))
      refine {
        chart := Or.inr (Or.inr htail)
        nLower := rightOwnerNat_eq_of_boundaryOwnsBitsB hmatch.nCuts
          hnSorted hnLower
        nUpper := rightOwnerNat_eq_of_boundaryOwnsBitsB hmatch.nCuts
          hnSorted hnUpper
        coordinateLower := ?_
        coordinateUpper := ?_
        reciprocalLower := ?_
        reciprocalUpper := ?_
        blendPositive := ?_ }
      · simp only [if_pos htail]
        exact rightOwnerNat_eq_of_boundaryOwnsBitsB hmatch.tailCuts
          htailSorted hcoordinateLower
      · simp only [if_pos htail]
        exact rightOwnerNat_eq_of_boundaryOwnsBitsB hmatch.tailCuts
          htailSorted hcoordinateUpper
      · intro h; omega
      · intro h; omega
      · intro h; omega

def canonicalBoundaryCase (selector : SelectorCuts) (row : RawRow)
    (address : LocalAddress) : BoundaryGeometryCase :=
  let typedAddress := LocalAddress.toCellAddress row.chart address
  ⟨typedAddress, addressSlice selector row.toBox typedAddress⟩

def CanonicalGeometryRowBits.validForB_sound
    {selector : SelectorCuts} {knots : AtlasKnotBits}
    {row : RawRow} {geometry : CanonicalGeometryRowBits}
    (hmatch : SelectorBitsMatch selector knots)
    (hnSorted : selector.nCuts.Pairwise (· < ·))
    (htipSorted : selector.tipCuts.Pairwise (· < ·))
    (htailSorted : selector.tailCuts.Pairwise (· < ·))
    (htailPositive : ∀ cut ∈ interiorBitCuts knots.tailKnots,
      (0 : ℚ) < binary64Rat cut)
    (hrowValid : row.Valid)
    (hvalid : geometry.validForB knots row = true) :
    SelectorGeometryCoverage selector row.toBox
      (LocalAddress.toCellAddress row.chart geometry.primary) := by
  have hall := List.all_eq_true.mp hvalid
  have howner : geometry.ownerAuditB knots row = true :=
    hall _ List.mem_cons_self
  have hcasesBool : decide (geometry.cases =
      canonicalBoundaryLocals knots row geometry.owners
        geometry.primary) = true :=
    hall _ (List.mem_cons_of_mem _
      (List.mem_cons_of_mem _ List.mem_cons_self))
  have hfacts := geometry.ownerAuditB_sound hmatch hnSorted htipSorted
    htailSorted htailPositive hrowValid howner
  have hcases := of_decide_eq_true hcasesBool
  refine {
    cases := geometry.cases.map (canonicalBoundaryCase selector row)
    chart := hfacts.chart
    blendPositive := hfacts.blendPositive
    addresses := ?_
    sliceContained := ?_ }
  · intro address hcandidate
    have hlocal := candidate_toLocal_mem_canonical hmatch hfacts address
      hcandidate
    have hroundtrip := toCellAddress_toLocal_of_candidate hcandidate
    by_cases hprimary : CellAddress.toLocal address = geometry.primary
    · apply Or.inl
      calc
        address = LocalAddress.toCellAddress row.chart
            (CellAddress.toLocal address) := hroundtrip.symm
        _ = LocalAddress.toCellAddress row.chart geometry.primary :=
          congrArg (LocalAddress.toCellAddress row.chart) hprimary
    · apply Or.inr
      have hboundaryLocal : CellAddress.toLocal address ∈
          canonicalBoundaryLocals knots row geometry.owners
            geometry.primary := by
        simp only [canonicalBoundaryLocals, List.mem_filter]
        exact ⟨hlocal, by simpa only [bne_iff_ne]⟩
      rw [← hcases] at hboundaryLocal
      refine ⟨canonicalBoundaryCase selector row (CellAddress.toLocal address),
        List.mem_map.mpr ⟨CellAddress.toLocal address, hboundaryLocal, rfl⟩, ?_⟩
      exact hroundtrip.symm
  · intro boundary hboundaryMem
    obtain ⟨address, haddressMem, rfl⟩ := List.mem_map.mp hboundaryMem
    exact DomainContains.refl _

def canonicalGeometryRowsAuditB (knots : AtlasKnotBits) :
    List RawRow → List CanonicalGeometryRowBits → Bool
  | [], [] => true
  | row :: rows, geometry :: geometries =>
      geometry.validForB knots row &&
        canonicalGeometryRowsAuditB knots rows geometries
  | _, _ => false

theorem canonicalGeometryRowsAuditB_sound (knots : AtlasKnotBits) :
    ∀ {rows : List RawRow} {geometries : List CanonicalGeometryRowBits},
      canonicalGeometryRowsAuditB knots rows geometries = true →
        List.Forall₂ (fun row geometry =>
          geometry.validForB knots row = true) rows geometries
  | [], [], _ => .nil
  | row :: rows, geometry :: geometries, haudit => by
      simp only [canonicalGeometryRowsAuditB, Bool.and_eq_true] at haudit
      exact .cons haudit.1 (canonicalGeometryRowsAuditB_sound knots haudit.2)

/-- The exact geometry proposition certified for one canonical row entry.
The boundary domains are the selector's own `addressSlice` values, not the
externally generated replay rectangles. -/
def CanonicalRowSelectorCoverage (selector : SelectorCuts)
    (row : RawRow) (geometry : CanonicalGeometryRowBits) : Prop :=
  Nonempty (SelectorGeometryCoverage selector row.toBox
    (LocalAddress.toCellAddress row.chart geometry.primary))

theorem canonicalGeometryRowsAuditB_coverage
    {selector : SelectorCuts} {knots : AtlasKnotBits}
    (hmatch : SelectorBitsMatch selector knots)
    (hnSorted : selector.nCuts.Pairwise (· < ·))
    (htipSorted : selector.tipCuts.Pairwise (· < ·))
    (htailSorted : selector.tailCuts.Pairwise (· < ·))
    (htailPositive : ∀ cut ∈ interiorBitCuts knots.tailKnots,
      (0 : ℚ) < binary64Rat cut) :
    ∀ {rows : List RawRow} {geometries : List CanonicalGeometryRowBits},
      rows.Forall RawRow.Valid →
      List.Forall₂ (fun row geometry =>
        geometry.validForB knots row = true) rows geometries →
      List.Forall₂ (CanonicalRowSelectorCoverage selector) rows geometries := by
  intro rows geometries hrows hvalids
  induction hvalids with
  | nil => exact .nil
  | @cons row geometry rows geometries hvalid hvalids ih =>
      have hrowsMem := List.forall_iff_forall_mem.mp hrows
      have hrow : row.Valid := hrowsMem row (by simp)
      have hrowsTail : rows.Forall RawRow.Valid :=
        List.forall_iff_forall_mem.mpr fun tailRow htailRow =>
          hrowsMem tailRow (by simp [htailRow])
      exact .cons
        ⟨CanonicalGeometryRowBits.validForB_sound hmatch hnSorted
          htipSorted htailSorted htailPositive hrow hvalid⟩
        (ih hrowsTail)

theorem canonicalGeometryRowsAuditB_append (knots : AtlasKnotBits)
    {leftRows rightRows : List RawRow}
    {leftGeometry rightGeometry : List CanonicalGeometryRowBits}
    (hleft : canonicalGeometryRowsAuditB knots leftRows leftGeometry = true)
    (hright : canonicalGeometryRowsAuditB knots rightRows rightGeometry = true) :
    canonicalGeometryRowsAuditB knots (leftRows ++ rightRows)
      (leftGeometry ++ rightGeometry) = true := by
  induction leftRows generalizing leftGeometry with
  | nil =>
      cases leftGeometry with
      | nil => exact hright
      | cons geometry geometries =>
          simp [canonicalGeometryRowsAuditB] at hleft
  | cons row rows ih =>
      cases leftGeometry with
      | nil => simp [canonicalGeometryRowsAuditB] at hleft
      | cons geometry geometries =>
          simp only [canonicalGeometryRowsAuditB, Bool.and_eq_true] at hleft
          simp only [List.cons_append, canonicalGeometryRowsAuditB,
            Bool.and_eq_true]
          exact ⟨hleft.1, ih hleft.2⟩

def canonicalGeometryCaseCount
    (geometries : List CanonicalGeometryRowBits) : Nat :=
  (geometries.map fun geometry => geometry.cases.length).sum

structure CertifiedCanonicalGeometryRows (knots : AtlasKnotBits) where
  rows : List RawRow
  geometries : List CanonicalGeometryRowBits
  audit : canonicalGeometryRowsAuditB knots rows geometries = true
  rowCount : Nat
  rowCount_eq : rows.length = rowCount
  caseCount : Nat
  caseCount_eq : canonicalGeometryCaseCount geometries = caseCount

namespace CertifiedCanonicalGeometryRows

theorem valid {knots : AtlasKnotBits}
    (certificate : CertifiedCanonicalGeometryRows knots) :
    List.Forall₂ (fun row geometry =>
      geometry.validForB knots row = true)
      certificate.rows certificate.geometries :=
  canonicalGeometryRowsAuditB_sound knots certificate.audit

/-- Semantic selector coverage for every aligned row/geometry entry in a
certificate.  This consumes separately checked `RawRow.Valid` facts. -/
theorem coverage {selector : SelectorCuts} {knots : AtlasKnotBits}
    (certificate : CertifiedCanonicalGeometryRows knots)
    (hmatch : SelectorBitsMatch selector knots)
    (hnSorted : selector.nCuts.Pairwise (· < ·))
    (htipSorted : selector.tipCuts.Pairwise (· < ·))
    (htailSorted : selector.tailCuts.Pairwise (· < ·))
    (htailPositive : ∀ cut ∈ interiorBitCuts knots.tailKnots,
      (0 : ℚ) < binary64Rat cut)
    (hrows : certificate.rows.Forall RawRow.Valid) :
    List.Forall₂ (CanonicalRowSelectorCoverage selector)
      certificate.rows certificate.geometries :=
  canonicalGeometryRowsAuditB_coverage hmatch hnSorted htipSorted htailSorted
    htailPositive hrows certificate.valid

def append {knots : AtlasKnotBits}
    (left right : CertifiedCanonicalGeometryRows knots) :
    CertifiedCanonicalGeometryRows knots where
  rows := left.rows ++ right.rows
  geometries := left.geometries ++ right.geometries
  audit := canonicalGeometryRowsAuditB_append knots left.audit right.audit
  rowCount := left.rowCount + right.rowCount
  rowCount_eq := by
    simp only [List.length_append, left.rowCount_eq, right.rowCount_eq]
  caseCount := left.caseCount + right.caseCount
  caseCount_eq := by
    calc
      canonicalGeometryCaseCount (left.geometries ++ right.geometries) =
          canonicalGeometryCaseCount left.geometries +
            canonicalGeometryCaseCount right.geometries := by
        simp [canonicalGeometryCaseCount]
      _ = left.caseCount + right.caseCount :=
        congrArg₂ (· + ·) left.caseCount_eq right.caseCount_eq

end CertifiedCanonicalGeometryRows

/-- A positional, bounded-memory audit.  It deliberately checks only selector
owners, finite address enumeration, and exact rational slice containment. -/
def geometryRowsAuditB (selector : SelectorCuts) :
    List RawRow → List GeometryRowBits → Bool
  | [], [] => true
  | row :: rows, geometry :: geometries =>
      geometry.validForB selector row &&
        geometryRowsAuditB selector rows geometries
  | _, _ => false

theorem geometryRowsAuditB_sound (selector : SelectorCuts) :
    ∀ {rows : List RawRow} {geometries : List GeometryRowBits},
      geometryRowsAuditB selector rows geometries = true →
        List.Forall₂ (fun row geometry =>
          geometry.validForB selector row = true) rows geometries
  | [], [], _ => .nil
  | row :: rows, geometry :: geometries, haudit => by
      simp only [geometryRowsAuditB, Bool.and_eq_true] at haudit
      exact .cons haudit.1 (geometryRowsAuditB_sound selector haudit.2)

theorem geometryRowsAuditB_lengths {selector : SelectorCuts}
    {rows : List RawRow} {geometries : List GeometryRowBits}
    (haudit : geometryRowsAuditB selector rows geometries = true) :
    rows.length = geometries.length := by
  exact (geometryRowsAuditB_sound selector haudit).length_eq

def geometryCaseCount (geometries : List GeometryRowBits) : Nat :=
  (geometries.map fun geometry => geometry.cases.length).sum

theorem geometryRowsAuditB_append (selector : SelectorCuts)
    {leftRows rightRows : List RawRow}
    {leftGeometry rightGeometry : List GeometryRowBits}
    (hleft : geometryRowsAuditB selector leftRows leftGeometry = true)
    (hright : geometryRowsAuditB selector rightRows rightGeometry = true) :
    geometryRowsAuditB selector (leftRows ++ rightRows)
      (leftGeometry ++ rightGeometry) = true := by
  induction leftRows generalizing leftGeometry with
  | nil =>
      cases leftGeometry with
      | nil => exact hright
      | cons geometry geometries =>
          simp [geometryRowsAuditB] at hleft
  | cons row rows ih =>
      cases leftGeometry with
      | nil => simp [geometryRowsAuditB] at hleft
      | cons geometry geometries =>
          simp only [geometryRowsAuditB, Bool.and_eq_true] at hleft
          simp only [List.cons_append, geometryRowsAuditB, Bool.and_eq_true]
          exact ⟨hleft.1, ih hleft.2⟩

/-- A compact appendable package used by generated chunks.  Its theorem is
only selector geometry; no spline coefficients or AD2 arithmetic occur. -/
structure CertifiedGeometryRows (selector : SelectorCuts) where
  rows : List RawRow
  geometries : List GeometryRowBits
  audit : geometryRowsAuditB selector rows geometries = true
  rowCount : Nat
  rowCount_eq : rows.length = rowCount
  caseCount : Nat
  caseCount_eq : geometryCaseCount geometries = caseCount

namespace CertifiedGeometryRows

theorem valid {selector : SelectorCuts} (certificate : CertifiedGeometryRows selector) :
    List.Forall₂ (fun row geometry =>
      geometry.validForB selector row = true)
      certificate.rows certificate.geometries :=
  geometryRowsAuditB_sound selector certificate.audit

def append {selector : SelectorCuts}
    (left right : CertifiedGeometryRows selector) :
    CertifiedGeometryRows selector where
  rows := left.rows ++ right.rows
  geometries := left.geometries ++ right.geometries
  audit := geometryRowsAuditB_append selector left.audit right.audit
  rowCount := left.rowCount + right.rowCount
  rowCount_eq := by
    simp only [List.length_append, left.rowCount_eq, right.rowCount_eq]
  caseCount := left.caseCount + right.caseCount
  caseCount_eq := by
    calc
      geometryCaseCount (left.geometries ++ right.geometries) =
          geometryCaseCount left.geometries +
            geometryCaseCount right.geometries := by
        simp [geometryCaseCount]
      _ = left.caseCount + right.caseCount :=
        congrArg₂ (· + ·) left.caseCount_eq right.caseCount_eq

end CertifiedGeometryRows

end BryantVerification.MPFIKernel.MPFISelectorGeometry
