import BryantVerification.MPFICenteredRangeSound

/-! Typed access to the frozen atlas coefficient words and their exact rational interpretation. -/

namespace BryantVerification.MPFIKernel.MPFICompactCertificate
open MPFIEvaluator MPFIFixedCentered MPFIRowFormat

/-- Exact decoding for every coefficient accepted by the fixed evaluator, including large exponents. -/
theorem binary64Fixed_toRatFull {bits : Nat} {raw : Int} (h : binary64Fixed? bits = some raw) :
    binary64RatFull bits = (raw : ℚ) / 2 ^ precision := by
  let e := (bits / 2 ^ 52) % 2 ^ 11
  let frac := bits % 2 ^ 52
  let m : Int := if bits / 2 ^ 63 = 0 then (2 ^ 52 + frac : Nat) else -((2 ^ 52 + frac : Nat) : Int)
  let s : Int := if bits / 2 ^ 63 = 0 then ((if e = 0 then frac else 2 ^ 52 + frac : Nat) : Int)
    else -((if e = 0 then frac else 2 ^ 52 + frac : Nat) : Int)
  change (if e = 0 then (s : ℚ) / 2 ^ 1074 else if e ≤ 1075 then
    (s : ℚ) / 2 ^ (1075-e) else (s : ℚ) * 2 ^ (e-1075)) = _
  change (if e = 0 then (if frac = 0 then some 0 else none)
    else if decide (e < 2 ^ 11 - 1) && decide (1075 ≤ e + precision)
      then some (m * 2 ^ (e + precision - 1075)) else none) = some raw at h
  by_cases hz : e = 0
  · rw [ite_eq_left hz] at h
    by_cases hf : frac = 0
    · have hraw : raw = 0 := by simpa [hf] using h.symm
      have hs : s = 0 := by simp only [s, hz, hf, ite_true, Nat.cast_zero, neg_zero, ite_self]
      simp only [hz, ite_true, hs, hraw, Int.cast_zero, zero_div]
    · simp [hf] at h
  · rw [ite_eq_right hz] at h
    split at h
    next hc =>
      simp only [Bool.and_eq_true, decide_eq_true_eq] at hc
      have hraw : raw = m * 2 ^ (e + precision - 1075) := by simpa using h.symm
      have hs : s = m := by simp only [s, m, hz, ite_false]
      rw [ite_eq_right hz, hs]
      change (if e ≤ 1075 then (m : ℚ) / 2 ^ (1075 - e)
        else (m : ℚ) * 2 ^ (e - 1075)) = _
      rw [hraw]
      push_cast
      by_cases he : e ≤ 1075
      · rw [ite_eq_left he]
        have hi : e + precision - 1075 + (1075-e) = precision := by omega
        have hp : (2 : ℚ) ^ precision = 2 ^ (e + precision - 1075) * 2 ^ (1075-e) := by rw [← pow_add, hi]
        rw [hp]
        field_simp
      · rw [ite_eq_right he]
        have hi : e + precision - 1075 = (e-1075) + precision := by omega
        rw [hi, pow_add]
        field_simp
    next => simp at h

end BryantVerification.MPFIKernel.MPFICompactCertificate

namespace BryantVerification.MPFIKernel.MPFIFixedCentered
open MPFIEvaluator MPFICompactCertificate

/-- All words used by the local p96 evaluator must denote an exact finite dyadic at that precision. -/
def coefficientWordB (bits : Nat) : Bool :=
  decide (bits < 2 ^ 64) && (binary64Fixed? bits).isSome

def SplineCellBits.validAt (cell : SplineCellBits) (knot : Option Nat) : Bool :=
  knot == some cell.coordinateKnotBits && coefficientWordB cell.coordinateKnotBits &&
    cell.coefficientBits.length == 24 && cell.coefficientBits.all coefficientWordB

structure AtlasSliceBits where
  nKnot : Nat
  tip : Vector SplineCellBits tipCellCount
  tail : Vector SplineCellBits tailCellCount

def AtlasSliceBits.validAt (s : AtlasSliceBits) (knots : AtlasKnotBits) (n : Nat) : Bool :=
  knots.nKnots[n]? == some s.nKnot && coefficientWordB s.nKnot &&
    (List.finRange tipCellCount).all (fun x => s.tip[x].validAt knots.tipKnots[x.val]?) &&
    (List.finRange tailCellCount).all (fun z => s.tail[z].validAt knots.tailKnots[z.val]?)

structure CheckedSlice (knots : AtlasKnotBits) where
  index : Nat
  words : AtlasSliceBits
  valid : words.validAt knots index = true

structure CheckedAtlas (knots : AtlasKnotBits) where
  slices : Vector (CheckedSlice knots) nCellCount
  aligned : ∀ n : Fin nCellCount, slices[n].index = n.val

def CheckedAtlas.cell? {knots : AtlasKnotBits} (atlas : CheckedAtlas knots)
    (tail : Bool) (n x : Nat) : Option SplineCellBits := do
  let s ← atlas.slices[n]?
  if tail then s.words.tail[x]? else s.words.tip[x]?

def CheckedAtlas.coefficient {knots : AtlasKnotBits} (atlas : CheckedAtlas knots)
    (tail : Bool) (a n k x : Nat) : ℚ :=
  binary64RatFull ((do
    let cell ← atlas.cell? tail n x
    guard (a < 4 ∧ k < 6)
    cell.coefficientBits[a * 6 + k]?).getD 0)

def CheckedAtlas.payload {knots : AtlasKnotBits} (atlas : CheckedAtlas knots) : ExactSplinePayload where
  nKnot n := binary64RatFull (knots.nKnots[n]?.getD 0)
  tipKnot x := binary64RatFull (knots.tipKnots[x]?.getD 0)
  tailKnot z := binary64RatFull (knots.tailKnots[z]?.getD 0)
  tipCoefficient := atlas.coefficient false
  tailCoefficient := atlas.coefficient true

/-- Read the same slice and both coordinate cells used by the exact spline at this address. -/
def CheckedAtlas.localBits {knots : AtlasKnotBits} (atlas : CheckedAtlas knots) :
    CellAddress → LocalAtlasBits
  | .tip n x => let s := atlas.slices[n].words; ⟨s.nKnot, some s.tip[x], none⟩
  | .blend n x z => let s := atlas.slices[n].words; ⟨s.nKnot, some s.tip[x], some s.tail[z]⟩
  | .tail n z => let s := atlas.slices[n].words; ⟨s.nKnot, none, some s.tail[z]⟩

theorem CheckedAtlas.slice_valid {knots : AtlasKnotBits} (atlas : CheckedAtlas knots)
    (n : Fin nCellCount) : (atlas.slices[n].words).validAt knots n.val = true := by
  simpa only [atlas.aligned n] using atlas.slices[n].valid

theorem CheckedAtlas.nKnot_matches {knots : AtlasKnotBits} (atlas : CheckedAtlas knots)
    (n : Fin nCellCount) : knots.nKnots[n.val]? = some atlas.slices[n].words.nKnot := by
  have h := atlas.slice_valid n
  simp only [AtlasSliceBits.validAt, Bool.and_eq_true, beq_iff_eq] at h
  exact h.1.1.1

theorem CheckedAtlas.cells_valid {knots : AtlasKnotBits} (atlas : CheckedAtlas knots)
    (n : Fin nCellCount) :
    (∀ x : Fin tipCellCount, atlas.slices[n].words.tip[x].validAt (knots.tipKnots[x.val]?) = true) ∧
    (∀ z : Fin tailCellCount, atlas.slices[n].words.tail[z].validAt (knots.tailKnots[z.val]?) = true) := by
  have h := atlas.slice_valid n
  simp only [AtlasSliceBits.validAt, Bool.and_eq_true, List.all_eq_true, List.mem_finRange,
    forall_const] at h
  exact ⟨h.1.2, h.2⟩

/-- Every stored coefficient in a valid cell has a p96 integer equal to its full binary64 rational value. -/
theorem SplineCellBits.coefficient_decodes {c : SplineCellBits} {knot : Option Nat}
    (h : c.validAt knot = true) (a : Fin 4) (k : Fin 6) :
    ∃ bits raw, c.coefficientBits[a.val * 6 + k.val]? = some bits ∧
      binary64Fixed? bits = some raw ∧ binary64RatFull bits = (raw : ℚ) / 2 ^ precision := by
  simp only [SplineCellBits.validAt, Bool.and_eq_true, beq_iff_eq, List.all_eq_true] at h
  have hlen := h.1.2
  have hi : a.val * 6 + k.val < c.coefficientBits.length := by
    have := a.isLt
    have := k.isLt
    omega
  let bits := c.coefficientBits[a.val * 6 + k.val]
  have hb : bits ∈ c.coefficientBits := List.getElem_mem hi
  have good := h.2 bits hb
  simp only [coefficientWordB, Bool.and_eq_true, Option.isSome_iff_exists] at good
  obtain ⟨raw, hr⟩ := good.2
  exact ⟨bits, raw, getElem?_pos c.coefficientBits (a.val * 6 + k.val) hi, hr, binary64Fixed_toRatFull hr⟩

theorem CheckedAtlas.coefficient_eq {knots : AtlasKnotBits} {atlas : CheckedAtlas knots}
    {tail : Bool} {n x : Nat} {c : SplineCellBits} (hc : atlas.cell? tail n x = some c)
    (a : Fin 4) (k : Fin 6) {bits : Nat} (hb : c.coefficientBits[a.val * 6 + k.val]? = some bits) :
    atlas.coefficient tail a.val n k.val x = binary64RatFull bits := by
  simp [CheckedAtlas.coefficient, hc, hb, a.isLt, k.isLt]

/-- Each typed coefficient of the selected cell has one stored word and an exact p96 integer.
The exact spline and the fixed evaluator read that same word. -/
theorem CheckedAtlas.coefficient_fixed {knots : AtlasKnotBits} (atlas : CheckedAtlas knots)
    (tail : Bool) (n : Fin nCellCount) (x : Fin (if tail then tailCellCount else tipCellCount))
    (a : Fin 4) (k : Fin 6) :
    ∃ cell bits raw, atlas.cell? tail n.val x.val = some cell ∧
      cell.coefficientBits[a.val * 6 + k.val]? = some bits ∧ binary64Fixed? bits = some raw ∧
      atlas.coefficient tail a.val n.val k.val x.val = (raw : ℚ) / 2 ^ precision := by
  have localValid : ∃ cell, atlas.cell? tail n.val x.val = some cell ∧
      cell.validAt ((if tail then knots.tailKnots else knots.tipKnots)[x.val]?) = true := by
    cases tail with
    | false =>
      refine ⟨atlas.slices[n].words.tip[x.val], ?_, (atlas.cells_valid n).1 x⟩
      simp [CheckedAtlas.cell?, getElem?_pos, n.isLt]
    | true =>
      refine ⟨atlas.slices[n].words.tail[x.val], ?_, (atlas.cells_valid n).2 x⟩
      simp [CheckedAtlas.cell?, getElem?_pos, n.isLt]
  obtain ⟨cell, hc, hvalid⟩ := localValid
  obtain ⟨bits, raw, hb, hr, hq⟩ := cell.coefficient_decodes hvalid a k
  exact ⟨cell, bits, raw, hc, hb, hr, (atlas.coefficient_eq hc a k hb).trans hq⟩

end BryantVerification.MPFIKernel.MPFIFixedCentered
