import BryantVerification.MPFIFixedCenteredCore

/-!
# Canonical half-open selector and finite boundary-family completeness

This module closes the *universal real-point* part of the centered boundary
handoff.  It defines the same right-owned/clamped cell convention as
`bisect_right(...)-1`, proves that the selected index is monotone on every
closed row interval, and constructs an exact rational slice for every
selected address.  The blend slice includes both the direct `x` cell and the
reciprocal `z = 1/x` cell.

Consequently a finite list of boundary replays needs only two mechanical
facts: it enumerates every candidate address and each replay domain contains
the canonical slice.  `SelectorBoundaryCoverage.toCenteredFamily` turns
those facts into the `complete` field required by
`CenteredBoundaryFamilyCertificate`; no continuity across PPoly knots is
assumed.
-/

namespace BryantVerification.MPFIKernel.MPFISelector

open BryantVerification.MPFIKernel.MPFIEvaluator
open BryantVerification
open BryantVerification.MPFIKernel.MPFIRowFormat

noncomputable def rightOwnerNat : List ℚ → ℝ → Nat
  | [], _ => 0
  | cut :: cuts, x =>
      if x < (cut : ℝ) then 0 else rightOwnerNat cuts x + 1

theorem rightOwnerNat_le_length (cuts : List ℚ) (x : ℝ) :
    rightOwnerNat cuts x ≤ cuts.length := by
  induction cuts with
  | nil => simp [rightOwnerNat]
  | cons cut cuts ih =>
      simp only [rightOwnerNat, List.length_cons]
      split
      · omega
      · omega

theorem rightOwnerNat_mono (cuts : List ℚ) :
    Monotone (rightOwnerNat cuts) := by
  intro x y hxy
  induction cuts with
  | nil => simp [rightOwnerNat]
  | cons cut cuts ih =>
      by_cases hx : x < (cut : ℝ)
      · simp [rightOwnerNat, hx]
      · have hy : ¬ y < (cut : ℝ) := fun hy => hx (hxy.trans_lt hy)
        simpa [rightOwnerNat, hx, hy] using ih

def DirectIndexCandidate (cuts : List ℚ) (lower upper : ℝ)
    (index : Nat) : Prop :=
  rightOwnerNat cuts lower ≤ index ∧ index ≤ rightOwnerNat cuts upper

theorem selected_directIndexCandidate (cuts : List ℚ) {lower upper x : ℝ}
    (hlower : lower ≤ x) (hupper : x ≤ upper) :
    DirectIndexCandidate cuts lower upper (rightOwnerNat cuts x) := by
  exact ⟨rightOwnerNat_mono cuts hlower,
    rightOwnerNat_mono cuts hupper⟩

def RightOwns (cuts : List ℚ) (index : Nat) (x : ℝ) : Prop :=
  (∀ cut ∈ cuts.take index, (cut : ℝ) ≤ x) ∧
    match cuts[index]? with
    | some cut => x < (cut : ℝ)
    | none => True

theorem rightOwnerNat_owns (cuts : List ℚ) (x : ℝ) :
    RightOwns cuts (rightOwnerNat cuts x) x := by
  induction cuts with
  | nil => simp [RightOwns, rightOwnerNat]
  | cons cut cuts ih =>
      by_cases hx : x < (cut : ℝ)
      · simp [RightOwns, rightOwnerNat, hx]
      · have hcut : (cut : ℝ) ≤ x := le_of_not_gt hx
        change RightOwns (cut :: cuts)
          (if x < (cut : ℝ) then 0 else rightOwnerNat cuts x + 1) x
        rw [ite_eq_right hx]
        unfold RightOwns at ih ⊢
        constructor
        · intro value hvalue
          simp only [List.take_succ_cons, List.mem_cons] at hvalue
          rcases hvalue with rfl | hvalue
          · exact hcut
          · exact ih.1 value hvalue
        · simpa using ih.2

def interiorCuts (bits : List Nat) : List ℚ :=
  ((bits.drop 1).dropLast).map
    BryantVerification.MPFIKernel.MPFIRowFormat.binary64Rat

theorem interiorCuts_length {bits : List Nat} {cells : Nat}
    (hbits : bits.length = cells + 1) (hcells : 0 < cells) :
    (interiorCuts bits).length + 1 = cells := by
  simp only [interiorCuts, List.length_map, List.length_dropLast,
    List.length_drop, hbits]
  omega

def directSlice (cuts : List ℚ) (range : RatInterval) : Nat → RatInterval
  | 0 => ⟨range.lower,
      match cuts[0]? with
      | some cut => min range.upper cut
      | none => range.upper⟩
  | index + 1 =>
      ⟨match cuts[index]? with
       | some cut => max range.lower cut
       | none => range.lower,
       match cuts[index + 1]? with
       | some cut => min range.upper cut
       | none => range.upper⟩

theorem directSlice_contains (cuts : List ℚ) (range : RatInterval)
    (x : ℝ) (hrange : range.Contains x) :
    (directSlice cuts range (rightOwnerNat cuts x)).Contains x := by
  have howns := rightOwnerNat_owns cuts x
  have hbound := rightOwnerNat_le_length cuts x
  cases howner : rightOwnerNat cuts x with
  | zero =>
      constructor
      · exact hrange.1
      · unfold directSlice
        dsimp only
        split
        · rename_i cut hcut
          have hstrict := howns.2
          rw [howner, hcut] at hstrict
          simpa only [Rat.cast_min] using le_min hrange.2 hstrict.le
        · exact hrange.2
  | succ index =>
      have hi : index < cuts.length := by omega
      have hget : cuts[index]? = some cuts[index] :=
        List.getElem?_eq_getElem hi
      have hmem : cuts[index] ∈ cuts.take (index + 1) := by
        have htake : index < (cuts.take (index + 1)).length := by
          simp [hi]
        have h := List.get_mem (cuts.take (index + 1)) ⟨index, htake⟩
        have heq : (cuts.take (index + 1))[index] = cuts[index] :=
          List.getElem_take
        rw [← heq]
        exact h
      have hlower : (cuts[index] : ℝ) ≤ x := by
        exact howns.1 cuts[index] (by simpa [howner] using hmem)
      constructor
      · unfold directSlice
        simp only [hget, Rat.cast_max]
        exact max_le hrange.1 hlower
      · unfold directSlice
        dsimp only
        split
        · rename_i upper hupper
          have hstrict := howns.2
          rw [howner, hupper] at hstrict
          simpa only [Rat.cast_min] using le_min hrange.2 hstrict.le
        · exact hrange.2

theorem directSlice_lower_pos (cuts : List ℚ) (range : RatInterval)
    (hpositive : 0 < range.lower) (index : Nat) :
    0 < (directSlice cuts range index).lower := by
  cases index with
  | zero => exact hpositive
  | succ index =>
      unfold directSlice
      dsimp only
      split
      · exact hpositive.trans_le (le_max_left _ _)
      · exact hpositive

theorem directSlice_lower_pos_real (cuts : List ℚ) (range : RatInterval)
    (hpositive : (0 : ℝ) < range.lower) (index : Nat) :
    (0 : ℝ) < (directSlice cuts range index).lower := by
  exact_mod_cast directSlice_lower_pos cuts range (by exact_mod_cast hpositive) index

def reciprocalRange (range : RatInterval) : RatInterval :=
  ⟨range.upper⁻¹, range.lower⁻¹⟩

def intersectRange (left right : RatInterval) : RatInterval :=
  ⟨max left.lower right.lower, min left.upper right.upper⟩

theorem intersectRange_contains {left right : RatInterval} {x : ℝ}
    (hleft : left.Contains x) (hright : right.Contains x) :
    (intersectRange left right).Contains x := by
  constructor
  · simpa only [intersectRange, Rat.cast_max] using max_le hleft.1 hright.1
  · simpa only [intersectRange, Rat.cast_min] using le_min hleft.2 hright.2

theorem reciprocalRange_contains_inverse {range : RatInterval} {x : ℝ}
    (hpositive : (0 : ℝ) < range.lower) (hx : range.Contains x) :
    (reciprocalRange range).Contains x⁻¹ := by
  have hxpositive : 0 < x := hpositive.trans_le hx.1
  constructor
  · simpa only [reciprocalRange, Rat.cast_inv, one_div] using
      one_div_le_one_div_of_le hxpositive hx.2
  · simpa only [reciprocalRange, Rat.cast_inv, one_div] using
      one_div_le_one_div_of_le hpositive hx.1

theorem reciprocalRange_contains_of_inverse {range : RatInterval} {x : ℝ}
    (hxpositive : 0 < x) (hrangePositive : (0 : ℝ) < range.lower)
    (hinverse : range.Contains x⁻¹) :
    (reciprocalRange range).Contains x := by
  have hinvPositive : 0 < x⁻¹ := inv_pos.mpr hxpositive
  constructor
  · have h := one_div_le_one_div_of_le hinvPositive hinverse.2
    simpa only [reciprocalRange, Rat.cast_inv, one_div, inv_inv] using h
  · have h := one_div_le_one_div_of_le hrangePositive hinverse.1
    simpa only [reciprocalRange, Rat.cast_inv, one_div, inv_inv] using h

noncomputable def rightOwnerFin {cells : Nat} (cuts : List ℚ)
    (shape : cuts.length + 1 = cells) (x : ℝ) : Fin cells :=
  ⟨rightOwnerNat cuts x, by
    have h := rightOwnerNat_le_length cuts x
    omega⟩

@[simp] theorem rightOwnerFin_val {cells : Nat} (cuts : List ℚ)
    (shape : cuts.length + 1 = cells) (x : ℝ) :
    (rightOwnerFin cuts shape x).val = rightOwnerNat cuts x := rfl

structure SelectorCuts where
  nCuts : List ℚ
  tipCuts : List ℚ
  tailCuts : List ℚ
  nShape : nCuts.length + 1 = nCellCount
  tipShape : tipCuts.length + 1 = tipCellCount
  tailShape : tailCuts.length + 1 = tailCellCount

namespace SelectorCuts

noncomputable def nOwner (knots : SelectorCuts) (n : ℝ) : Fin nCellCount :=
  rightOwnerFin knots.nCuts knots.nShape n

noncomputable def tipOwner (knots : SelectorCuts) (x : ℝ) : Fin tipCellCount :=
  rightOwnerFin knots.tipCuts knots.tipShape x

noncomputable def tailOwner (knots : SelectorCuts) (z : ℝ) : Fin tailCellCount :=
  rightOwnerFin knots.tailCuts knots.tailShape z

noncomputable def select (knots : SelectorCuts)
    (point : FrozenAtlasPoint) : CellAddress :=
  if point.chartId = 0 then
    .tip (knots.nOwner point.n) (knots.tipOwner point.coordinate)
  else if point.chartId = 1 then
    .blend (knots.nOwner point.n) (knots.tipOwner point.coordinate)
      (knots.tailOwner point.coordinate⁻¹)
  else
    .tail (knots.nOwner point.n) (knots.tailOwner point.coordinate)

def DirectCandidate (cuts : List ℚ) (range : RatInterval)
    (index : Nat) : Prop :=
  DirectIndexCandidate cuts range.lower range.upper index

def blendCoordinateSlice (knots : SelectorCuts) (range : RatInterval)
    (xCell : Nat) (zCell : Nat) : RatInterval :=
  intersectRange
    (directSlice knots.tipCuts range xCell)
    (reciprocalRange
      (directSlice knots.tailCuts (reciprocalRange range) zCell))

def blendLowerCompatible (knots : SelectorCuts) (range : RatInterval)
    (xCell : Nat) : Nat → Prop
  | 0 => True
  | index + 1 =>
      match knots.tailCuts[index]? with
      | none => False
      | some lowerCut =>
          ((directSlice knots.tipCuts range xCell).lower : ℝ) * lowerCut ≤ 1

def blendUpperCompatible (knots : SelectorCuts) (range : RatInterval)
    (xCell zCell : Nat) : Prop :=
  match knots.tailCuts[zCell]? with
  | none => True
  | some upperCut =>
      1 ≤ (upperCut : ℝ) * (directSlice knots.tipCuts range xCell).upper

/-- The direct- and reciprocal-coordinate pieces assigned to a blend address
have a nonempty intersection, together with the two cross-product facts used
by the kernel-reducible binary64 checker.  The latter facts are equivalent to
the two coupled cut constraints on valid positive blend candidates. -/
def BlendPairFeasible (knots : SelectorCuts) (range : RatInterval)
    (xCell : Nat) (zCell : Nat) : Prop :=
  let slice := blendCoordinateSlice knots range xCell zCell
  slice.lower ≤ slice.upper ∧
    blendLowerCompatible knots range xCell zCell ∧
    blendUpperCompatible knots range xCell zCell

def CandidateAddress (knots : SelectorCuts) (box : MPFIBox) :
    CellAddress → Prop
  | .tip nCell xCell =>
      box.domain.chartId = 0 ∧
      DirectCandidate knots.nCuts box.domain.nRange nCell ∧
      DirectCandidate knots.tipCuts box.domain.coordinateRange xCell
  | .blend nCell xCell zCell =>
      box.domain.chartId = 1 ∧
      DirectCandidate knots.nCuts box.domain.nRange nCell ∧
      DirectCandidate knots.tipCuts box.domain.coordinateRange xCell ∧
      DirectIndexCandidate knots.tailCuts
        (box.domain.coordinateRange.upper : ℝ)⁻¹
        (box.domain.coordinateRange.lower : ℝ)⁻¹ zCell ∧
      BlendPairFeasible knots box.domain.coordinateRange xCell zCell
  | .tail nCell zCell =>
      box.domain.chartId = 2 ∧
      DirectCandidate knots.nCuts box.domain.nRange nCell ∧
      DirectCandidate knots.tailCuts box.domain.coordinateRange zCell

def addressSlice (knots : SelectorCuts) (box : MPFIBox) :
    CellAddress → MPFIChart
  | .tip nCell xCell =>
      ⟨box.domain.chartId,
        directSlice knots.nCuts box.domain.nRange nCell,
        directSlice knots.tipCuts box.domain.coordinateRange xCell⟩
  | .blend nCell xCell zCell =>
      ⟨box.domain.chartId,
        directSlice knots.nCuts box.domain.nRange nCell,
        blendCoordinateSlice knots box.domain.coordinateRange xCell zCell⟩
  | .tail nCell zCell =>
      ⟨box.domain.chartId,
        directSlice knots.nCuts box.domain.nRange nCell,
        directSlice knots.tailCuts box.domain.coordinateRange zCell⟩

private theorem owner_directCandidate (cuts : List ℚ)
    {range : RatInterval} {x : ℝ} (hx : range.Contains x) :
    DirectCandidate cuts range (rightOwnerNat cuts x) :=
  selected_directIndexCandidate cuts hx.1 hx.2

private theorem inverse_mem_reciprocal_range {range : RatInterval} {x : ℝ}
    (hpositive : (0 : ℝ) < range.lower) (hx : range.Contains x) :
    (range.upper : ℝ)⁻¹ ≤ x⁻¹ ∧ x⁻¹ ≤ (range.lower : ℝ)⁻¹ := by
  have hxpositive : 0 < x := hpositive.trans_le hx.1
  constructor
  · simpa only [one_div] using one_div_le_one_div_of_le hxpositive hx.2
  · simpa only [one_div] using one_div_le_one_div_of_le hpositive hx.1

private theorem selected_blendCoordinateSlice_contains
    (knots : SelectorCuts) (range : RatInterval) (x : ℝ)
    (hpositive : (0 : ℝ) < range.lower) (hx : range.Contains x) :
    (blendCoordinateSlice knots range
      (rightOwnerNat knots.tipCuts x)
      (rightOwnerNat knots.tailCuts x⁻¹)).Contains x := by
  have hxPositive : 0 < x := hpositive.trans_le hx.1
  have hxDirect := directSlice_contains knots.tipCuts range x hx
  have hinverse := reciprocalRange_contains_inverse hpositive hx
  let zSlice := directSlice knots.tailCuts (reciprocalRange range)
    (rightOwnerNat knots.tailCuts x⁻¹)
  have hzSlice : zSlice.Contains x⁻¹ := by
    exact directSlice_contains knots.tailCuts (reciprocalRange range)
      x⁻¹ hinverse
  have hreciprocalLower : (0 : ℝ) < (reciprocalRange range).lower := by
    have hupperPositive : (0 : ℝ) < range.upper :=
      hxPositive.trans_le hx.2
    simpa only [reciprocalRange, Rat.cast_inv] using inv_pos.mpr hupperPositive
  have hzLowerPositive : (0 : ℝ) < zSlice.lower := by
    exact directSlice_lower_pos_real knots.tailCuts (reciprocalRange range)
      hreciprocalLower _
  have hxReciprocal : (reciprocalRange zSlice).Contains x :=
    reciprocalRange_contains_of_inverse hxPositive hzLowerPositive hzSlice
  exact intersectRange_contains hxDirect hxReciprocal

private theorem selected_blendLowerCompatible
    (knots : SelectorCuts) (range : RatInterval) (x : ℝ)
    (hpositive : (0 : ℝ) < range.lower) (hx : range.Contains x) :
    blendLowerCompatible knots range (rightOwnerNat knots.tipCuts x)
      (rightOwnerNat knots.tailCuts x⁻¹) := by
  have hxPositive : 0 < x := hpositive.trans_le hx.1
  have hxDirect := directSlice_contains knots.tipCuts range x hx
  have hxLowerPositive := directSlice_lower_pos_real knots.tipCuts range
    hpositive (rightOwnerNat knots.tipCuts x)
  have howns := rightOwnerNat_owns knots.tailCuts x⁻¹
  have hbound := rightOwnerNat_le_length knots.tailCuts x⁻¹
  cases howner : rightOwnerNat knots.tailCuts x⁻¹ with
  | zero => simp [blendLowerCompatible, howner]
  | succ index =>
      have hi : index < knots.tailCuts.length := by omega
      have hget : knots.tailCuts[index]? = some knots.tailCuts[index] :=
        List.getElem?_eq_getElem hi
      have hmem : knots.tailCuts[index] ∈
          knots.tailCuts.take (index + 1) := by
        have htake : index <
            (knots.tailCuts.take (index + 1)).length := by
          simp [hi]
        have h := List.get_mem (knots.tailCuts.take (index + 1))
          ⟨index, htake⟩
        have heq : (knots.tailCuts.take (index + 1))[index] =
            knots.tailCuts[index] := List.getElem_take
        rw [← heq]
        exact h
      have hcutInv : (knots.tailCuts[index] : ℝ) ≤ x⁻¹ := by
        exact howns.1 knots.tailCuts[index] (by simpa [howner] using hmem)
      by_cases hcutNonpos : (knots.tailCuts[index] : ℝ) ≤ 0
      · have hproduct :
            ((directSlice knots.tipCuts range
              (rightOwnerNat knots.tipCuts x)).lower : ℝ) *
                knots.tailCuts[index] ≤ 1 := by
          exact (mul_nonpos_of_nonneg_of_nonpos hxLowerPositive.le
            hcutNonpos).trans (by norm_num)
        simpa [blendLowerCompatible, howner, hget] using hproduct
      · have hcutNonneg : (0 : ℝ) ≤ knots.tailCuts[index] :=
          (lt_of_not_ge hcutNonpos).le
        have hcutProduct : (knots.tailCuts[index] : ℝ) * x ≤ 1 := by
          apply (le_mul_inv_iff₀ hxPositive).mp
          simpa using hcutInv
        have hproduct :
            ((directSlice knots.tipCuts range
              (rightOwnerNat knots.tipCuts x)).lower : ℝ) *
                knots.tailCuts[index] ≤ 1 := by
          calc
            ((directSlice knots.tipCuts range
                (rightOwnerNat knots.tipCuts x)).lower : ℝ) *
                  knots.tailCuts[index]
                ≤ x * knots.tailCuts[index] :=
              mul_le_mul_of_nonneg_right hxDirect.1 hcutNonneg
            _ = (knots.tailCuts[index] : ℝ) * x := mul_comm _ _
            _ ≤ 1 := hcutProduct
        simpa [blendLowerCompatible, howner, hget] using hproduct

private theorem selected_blendUpperCompatible
    (knots : SelectorCuts) (range : RatInterval) (x : ℝ)
    (hpositive : (0 : ℝ) < range.lower) (hx : range.Contains x) :
    blendUpperCompatible knots range (rightOwnerNat knots.tipCuts x)
      (rightOwnerNat knots.tailCuts x⁻¹) := by
  have hxPositive : 0 < x := hpositive.trans_le hx.1
  have hxDirect := directSlice_contains knots.tipCuts range x hx
  have howns := rightOwnerNat_owns knots.tailCuts x⁻¹
  cases hget : knots.tailCuts[rightOwnerNat knots.tailCuts x⁻¹]? with
  | none => simp [blendUpperCompatible, hget]
  | some upperCut =>
      have hstrict : x⁻¹ < (upperCut : ℝ) := by
        simpa [hget] using howns.2
      have hupperPositive : (0 : ℝ) < upperCut :=
        (inv_pos.mpr hxPositive).trans hstrict
      have hproductStrict : 1 < (upperCut : ℝ) * x :=
        (inv_lt_iff_one_lt_mul₀ hxPositive).mp hstrict
      have hproduct :
          1 ≤ (upperCut : ℝ) *
            (directSlice knots.tipCuts range
              (rightOwnerNat knots.tipCuts x)).upper := by
        exact hproductStrict.le.trans
          (mul_le_mul_of_nonneg_left hxDirect.2 hupperPositive.le)
      simpa [blendUpperCompatible, hget] using hproduct

private theorem selected_blendPairFeasible
    (knots : SelectorCuts) (range : RatInterval) (x : ℝ)
    (hpositive : (0 : ℝ) < range.lower) (hx : range.Contains x) :
    BlendPairFeasible knots range (rightOwnerNat knots.tipCuts x)
      (rightOwnerNat knots.tailCuts x⁻¹) := by
  have hs := selected_blendCoordinateSlice_contains knots range x hpositive hx
  unfold BlendPairFeasible
  refine ⟨?_, selected_blendLowerCompatible knots range x hpositive hx,
    selected_blendUpperCompatible knots range x hpositive hx⟩
  exact_mod_cast hs.1.trans hs.2

theorem select_candidateAddress (knots : SelectorCuts) (box : MPFIBox)
    (point : FrozenAtlasPoint) (hcover : Covers box point)
    (hchart : box.domain.chartId = 0 ∨ box.domain.chartId = 1 ∨
      box.domain.chartId = 2)
    (hblendPositive : box.domain.chartId = 1 →
      (0 : ℝ) < box.domain.coordinateRange.lower) :
    CandidateAddress knots box (knots.select point) := by
  rcases hcover with ⟨hpointChart, hn, hcoordinate⟩
  rcases hchart with htip | hblend | htail
  · have hpchart : point.chartId = 0 := hpointChart.trans htip
    simp only [select, hpchart, ↓reduceIte, CandidateAddress]
    exact ⟨htip, owner_directCandidate knots.nCuts hn,
      owner_directCandidate knots.tipCuts hcoordinate⟩
  · have hpchart : point.chartId = 1 := hpointChart.trans hblend
    have hinv := inverse_mem_reciprocal_range
      (hblendPositive hblend) hcoordinate
    have hfeasible := selected_blendPairFeasible knots
      box.domain.coordinateRange point.coordinate
      (hblendPositive hblend) hcoordinate
    simp only [select, hpchart, ↓reduceIte, CandidateAddress]
    exact ⟨hblend, owner_directCandidate knots.nCuts hn,
      owner_directCandidate knots.tipCuts hcoordinate,
      selected_directIndexCandidate knots.tailCuts hinv.1 hinv.2,
      hfeasible⟩
  · have hpchart : point.chartId = 2 := hpointChart.trans htail
    simp only [select, hpchart, OfNat.ofNat, Nat.reduceEqDiff, ↓reduceIte,
      CandidateAddress]
    exact ⟨htail, owner_directCandidate knots.nCuts hn,
      owner_directCandidate knots.tailCuts hcoordinate⟩

open BryantVerification.MPFIKernel.MPFIFixedCentered in
theorem select_addressSlice_covers (knots : SelectorCuts) (box : MPFIBox)
    (point : FrozenAtlasPoint) (hcover : Covers box point)
    (hchart : box.domain.chartId = 0 ∨ box.domain.chartId = 1 ∨
      box.domain.chartId = 2)
    (hblendPositive : box.domain.chartId = 1 →
      (0 : ℝ) < box.domain.coordinateRange.lower) :
    Covers (withDomainBox box (addressSlice knots box (knots.select point)))
      point := by
  rcases hcover with ⟨hpointChart, hn, hcoordinate⟩
  have hnSlice := directSlice_contains knots.nCuts box.domain.nRange point.n hn
  rcases hchart with htip | hblend | htail
  · have hpchart : point.chartId = 0 := hpointChart.trans htip
    have hxSlice := directSlice_contains knots.tipCuts
      box.domain.coordinateRange point.coordinate hcoordinate
    simpa only [select, hpchart, ↓reduceIte, addressSlice, withDomainBox,
      Covers, nOwner, tipOwner, rightOwnerFin_val] using
      And.intro hpointChart (And.intro hnSlice hxSlice)
  · have hpchart : point.chartId = 1 := hpointChart.trans hblend
    have hxPositive : 0 < point.coordinate :=
      (hblendPositive hblend).trans_le hcoordinate.1
    have hxDirect := directSlice_contains knots.tipCuts
      box.domain.coordinateRange point.coordinate hcoordinate
    have hinverse := reciprocalRange_contains_inverse
      (hblendPositive hblend) hcoordinate
    let zSlice := directSlice knots.tailCuts
      (reciprocalRange box.domain.coordinateRange)
      (rightOwnerNat knots.tailCuts point.coordinate⁻¹)
    have hzSlice : zSlice.Contains point.coordinate⁻¹ := by
      exact directSlice_contains knots.tailCuts
        (reciprocalRange box.domain.coordinateRange)
        point.coordinate⁻¹ hinverse
    have hreciprocalLower :
        (0 : ℝ) < (reciprocalRange box.domain.coordinateRange).lower := by
      have hupperPositive : (0 : ℝ) < box.domain.coordinateRange.upper :=
        hxPositive.trans_le hcoordinate.2
      simpa only [reciprocalRange, Rat.cast_inv] using inv_pos.mpr hupperPositive
    have hzLowerPositive : (0 : ℝ) < zSlice.lower := by
      exact directSlice_lower_pos_real knots.tailCuts
        (reciprocalRange box.domain.coordinateRange)
        hreciprocalLower _
    have hxReciprocal : (reciprocalRange zSlice).Contains point.coordinate :=
      reciprocalRange_contains_of_inverse hxPositive hzLowerPositive hzSlice
    have hxSlice :
        (blendCoordinateSlice knots box.domain.coordinateRange
          (rightOwnerNat knots.tipCuts point.coordinate)
          (rightOwnerNat knots.tailCuts point.coordinate⁻¹)).Contains
            point.coordinate := by
      exact intersectRange_contains hxDirect hxReciprocal
    simpa [select, hpchart, addressSlice, withDomainBox,
      Covers, nOwner, tipOwner, tailOwner,
      blendCoordinateSlice, zSlice] using
      And.intro hpointChart (And.intro hnSlice hxSlice)
  · have hpchart : point.chartId = 2 := hpointChart.trans htail
    have hzSlice := directSlice_contains knots.tailCuts
      box.domain.coordinateRange point.coordinate hcoordinate
    simpa only [select, hpchart, OfNat.ofNat, Nat.reduceEqDiff, ↓reduceIte,
      addressSlice, withDomainBox, Covers, nOwner, tailOwner,
      rightOwnerFin_val] using
      And.intro hpointChart (And.intro hnSlice hzSlice)

def DomainContains (outer inner : MPFIChart) : Prop :=
  outer.chartId = inner.chartId ∧
    ExactSplineProgram.ObservableExprs.IntervalSubset
      inner.nRange outer.nRange ∧
    ExactSplineProgram.ObservableExprs.IntervalSubset
      inner.coordinateRange outer.coordinateRange

theorem DomainContains.refl (domain : MPFIChart) :
    DomainContains domain domain :=
  ⟨rfl, ⟨le_rfl, le_rfl⟩, ⟨le_rfl, le_rfl⟩⟩

open BryantVerification.MPFIKernel.MPFIFixedCentered in
theorem covers_withDomainBox_mono {box : MPFIBox}
    {outer inner : MPFIChart} {point : FrozenAtlasPoint}
    (hcontains : DomainContains outer inner)
    (hcover : Covers (withDomainBox box inner) point) :
    Covers (withDomainBox box outer) point := by
  rcases hcontains with ⟨hchart, hnSubset, hcoordinateSubset⟩
  rcases hcover with ⟨hpointChart, hn, hcoordinate⟩
  exact ⟨hpointChart.trans hchart.symm,
    ExactSplineProgram.ObservableExprs.contains_mono hnSubset hn,
    ExactSplineProgram.ObservableExprs.contains_mono
      hcoordinateSubset hcoordinate⟩

open BryantVerification.MPFIKernel.MPFIFixedCentered

/-- Address/domain data only.  Unlike `CenteredBoundaryCaseCertificate`, this
record contains no Taylor or interval-arithmetic replay and can therefore be
materialized for all rows independently of the heavy AD2 payload. -/
structure BoundaryGeometryCase where
  address : CellAddress
  domain : MPFIChart
  deriving DecidableEq, Repr

/-- A replay-free finite certificate for canonical selector completeness.
The first two fields are row facts, `addresses` is finite enumeration, and
`sliceContained` is exact rational interval geometry. -/
structure SelectorGeometryCoverage (knots : SelectorCuts) (box : MPFIBox)
    (primary : CellAddress) where
  cases : List BoundaryGeometryCase
  chart : box.domain.chartId = 0 ∨ box.domain.chartId = 1 ∨
    box.domain.chartId = 2
  blendPositive : box.domain.chartId = 1 →
    (0 : ℝ) < box.domain.coordinateRange.lower
  addresses : ∀ address, CandidateAddress knots box address →
    address = primary ∨
      ∃ boundary ∈ cases, address = boundary.address
  sliceContained : ∀ boundary ∈ cases,
    DomainContains boundary.domain (addressSlice knots box boundary.address)

/-- A pure geometry certificate proves the exact universal selector-cover
statement needed before any centered arithmetic replay is attached. -/
theorem SelectorGeometryCoverage.complete
    {knots : SelectorCuts} {box : MPFIBox} {primary : CellAddress}
    (coverage : SelectorGeometryCoverage knots box primary) :
    ∀ point, Covers box point → knots.select point ≠ primary →
      ∃ boundary ∈ coverage.cases,
        knots.select point = boundary.address ∧
        Covers (withDomainBox box boundary.domain) point := by
  intro point hcover hnotPrimary
  have hcandidate := knots.select_candidateAddress box point hcover
    coverage.chart coverage.blendPositive
  rcases coverage.addresses (knots.select point) hcandidate with
    hprimary | ⟨boundary, hmem, haddress⟩
  · exact (hnotPrimary hprimary).elim
  · refine ⟨boundary, hmem, haddress, ?_⟩
    apply covers_withDomainBox_mono
      (coverage.sliceContained boundary hmem)
    simpa [haddress] using
      knots.select_addressSlice_covers box point hcover
        coverage.chart coverage.blendPositive

/-- The same selector geometry indexed by an already attached finite family
of boundary replays.  Its fields inspect only addresses and domains; the
arithmetic remains explicit in each `CenteredBoundaryCaseCertificate`. -/
structure SelectorBoundaryCoverage (payload : ExactSplinePayload)
    (knots : SelectorCuts) (box : MPFIBox) (primary : CellAddress)
    (cases : List (CenteredBoundaryCaseCertificate payload box)) : Prop where
  chart : box.domain.chartId = 0 ∨ box.domain.chartId = 1 ∨
    box.domain.chartId = 2
  blendPositive : box.domain.chartId = 1 →
    (0 : ℝ) < box.domain.coordinateRange.lower
  addresses : ∀ address, CandidateAddress knots box address →
    address = primary ∨
      ∃ boundary ∈ cases, address = boundary.address
  sliceContained : ∀ boundary ∈ cases,
    DomainContains boundary.domain (addressSlice knots box boundary.address)

/-- The canonical right-owned selector and exact rational slice geometry
discharge the universal `complete` field of the centered boundary family.
After this theorem the only finite obligations are address enumeration,
slice inclusion, and the already explicit replay certificate in each case. -/
noncomputable def SelectorBoundaryCoverage.toCenteredFamily
    {payload : ExactSplinePayload} {knots : SelectorCuts} {box : MPFIBox}
    {primary : CellAddress}
    {cases : List (CenteredBoundaryCaseCertificate payload box)}
    (coverage : SelectorBoundaryCoverage payload knots box primary cases) :
    CenteredBoundaryFamilyCertificate payload knots.select box primary where
  cases := cases
  complete := by
    intro point hcover hnotPrimary
    have hcandidate := knots.select_candidateAddress box point hcover
      coverage.chart coverage.blendPositive
    rcases coverage.addresses (knots.select point) hcandidate with
      hprimary | ⟨boundary, hmem, haddress⟩
    · exact (hnotPrimary hprimary).elim
    · refine ⟨boundary, hmem, haddress, ?_⟩
      apply covers_withDomainBox_mono
        (coverage.sliceContained boundary hmem)
      simpa [haddress] using
        knots.select_addressSlice_covers box point hcover
          coverage.chart coverage.blendPositive

end SelectorCuts

end BryantVerification.MPFIKernel.MPFISelector
