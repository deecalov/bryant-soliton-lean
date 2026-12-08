import BryantVerification.MPFIRowChunkCore
import BryantVerification.MPFIKernelCertificate

/-!
# Exact rational semantics for proof-producing MPFI row chunks

`MPFIRowChunkCore` contains the lightweight integer checker imported by every
generated chunk.  This module connects those checked bit patterns to exact
rationals, `MPFIBox`, and the published kernel manifest.
-/

namespace BryantVerification.MPFIKernel.MPFIRowFormat

abbrev ScaledDyadic.toRat (value : ScaledDyadic) : ℚ :=
  (value.mantissa : ℚ) / (2 : ℚ) ^ value.precision

private theorem scaled_eq_scaled_up (mantissa : Int) {left right : Nat}
    (h : left ≤ right) :
    (mantissa : ℚ) / (2 : ℚ) ^ left =
      (mantissa * (2 : Int) ^ (right - left) : Int) /
        (2 : ℚ) ^ right := by
  apply (div_eq_div_iff (by positivity) (by positivity)).2
  norm_cast
  push_cast
  calc
    mantissa * (2 : Int) ^ right =
        mantissa * (2 : Int) ^ ((right - left) + left) := by
          rw [Nat.sub_add_cancel h]
    _ = mantissa * (2 : Int) ^ (right - left) * (2 : Int) ^ left := by
      rw [pow_add]
      ring

theorem ScaledDyadic.ble_eq_true_iff (left right : ScaledDyadic) :
    left.ble right = true ↔ left.toRat ≤ right.toRat := by
  unfold ScaledDyadic.ble
  split
  · rename_i hprec
    simp only [decide_eq_true_eq]
    change left.mantissa * (2 : Int) ^
        (right.precision - left.precision) ≤ right.mantissa ↔
      (left.mantissa : ℚ) / (2 : ℚ) ^ left.precision ≤
        (right.mantissa : ℚ) / (2 : ℚ) ^ right.precision
    rw [scaled_eq_scaled_up left.mantissa hprec]
    constructor
    · intro h
      apply (div_le_div_iff_of_pos_right (by positivity)).2
      exact_mod_cast h
    · intro h
      have h' := (div_le_div_iff_of_pos_right (by positivity)).1 h
      exact_mod_cast h'
  · rename_i hprec
    have hprec' : right.precision ≤ left.precision := Nat.le_of_not_ge hprec
    simp only [decide_eq_true_eq]
    change left.mantissa ≤ right.mantissa * (2 : Int) ^
        (left.precision - right.precision) ↔
      (left.mantissa : ℚ) / (2 : ℚ) ^ left.precision ≤
        (right.mantissa : ℚ) / (2 : ℚ) ^ right.precision
    rw [scaled_eq_scaled_up right.mantissa hprec']
    constructor
    · intro h
      apply (div_le_div_iff_of_pos_right (by positivity)).2
      exact_mod_cast h
    · intro h
      have h' := (div_le_div_iff_of_pos_right (by positivity)).1 h
      exact_mod_cast h'

theorem ScaledDyadic.blt_eq_true_iff (left right : ScaledDyadic) :
    left.blt right = true ↔ left.toRat < right.toRat := by
  unfold ScaledDyadic.blt
  split
  · rename_i hprec
    simp only [decide_eq_true_eq]
    change left.mantissa * (2 : Int) ^
        (right.precision - left.precision) < right.mantissa ↔
      (left.mantissa : ℚ) / (2 : ℚ) ^ left.precision <
        (right.mantissa : ℚ) / (2 : ℚ) ^ right.precision
    rw [scaled_eq_scaled_up left.mantissa hprec]
    constructor
    · intro h
      apply (div_lt_div_iff_of_pos_right (by positivity)).2
      exact_mod_cast h
    · intro h
      have h' := (div_lt_div_iff_of_pos_right (by positivity)).1 h
      exact_mod_cast h'
  · rename_i hprec
    have hprec' : right.precision ≤ left.precision := Nat.le_of_not_ge hprec
    simp only [decide_eq_true_eq]
    change left.mantissa < right.mantissa * (2 : Int) ^
        (left.precision - right.precision) ↔
      (left.mantissa : ℚ) / (2 : ℚ) ^ left.precision <
        (right.mantissa : ℚ) / (2 : ℚ) ^ right.precision
    rw [scaled_eq_scaled_up right.mantissa hprec']
    constructor
    · intro h
      apply (div_lt_div_iff_of_pos_right (by positivity)).2
      exact_mod_cast h
    · intro h
      have h' := (div_lt_div_iff_of_pos_right (by positivity)).1 h
      exact_mod_cast h'

/-- Exact rational semantics of a supported binary64 encoding. -/
abbrev binary64Rat (bits : Nat) : ℚ := (binary64Scaled bits).toRat

abbrev RawRow.toBox (row : RawRow) : MPFIBox where
  rootId := row.rootId
  domain := {
    chartId := row.chart
    nRange := ⟨binary64Rat row.nLowerBits, binary64Rat row.nUpperBits⟩
    coordinateRange :=
      ⟨binary64Rat row.coordinateLowerBits,
        binary64Rat row.coordinateUpperBits⟩
  }
  depth := row.depth
  residualRange :=
    ⟨binary64Rat row.residualLowerBits, binary64Rat row.residualUpperBits⟩
  invariantErrorRange :=
    ⟨binary64Rat row.invariantLowerBits, binary64Rat row.invariantUpperBits⟩
  hRange := ⟨binary64Rat row.hLowerBits, binary64Rat row.hUpperBits⟩
  hXiRange := ⟨binary64Rat row.hXiLowerBits, binary64Rat row.hXiUpperBits⟩
  kRadRange := ⟨binary64Rat row.kRadLowerBits, binary64Rat row.kRadUpperBits⟩
  kOrbRange := ⟨binary64Rat row.kOrbLowerBits, binary64Rat row.kOrbUpperBits⟩

/-! ## Semantic consequences of the finite Boolean audit -/

theorem bitsLE_iff_rat_le (left right : Nat) :
    BitsLE left right ↔ binary64Rat left ≤ binary64Rat right := by
  exact ScaledDyadic.ble_eq_true_iff _ _

theorem RawRow.Valid.wellFormed {row : RawRow} (h : row.Valid) :
    row.WellFormed := by
  exact ((Bool.and_eq_true _ _).mp
    (((Bool.and_eq_true _ _).mp h).1)).2

theorem RawRow.Valid.bounded {row : RawRow} (h : row.Valid) :
    row.Bounded := by
  exact ((Bool.and_eq_true _ _).mp h).2

theorem RawRowLess.trans {a b c : RawRow}
    (hab : RawRowLess a b) (hbc : RawRowLess b c) : RawRowLess a c := by
  apply List.lex_trans _ hab hbc
  intro x y z hxy hyz
  apply (ScaledDyadic.blt_eq_true_iff _ _).mpr
  exact lt_trans ((ScaledDyadic.blt_eq_true_iff _ _).mp hxy)
    ((ScaledDyadic.blt_eq_true_iff _ _).mp hyz)

/-- The lightweight metadata literal is exactly the manifest root count. -/
theorem auditedRootCount_eq_manifest :
    auditedRootCount = kernelManifest.partition.roots := by
  rfl

/-- The lightweight metadata literal is exactly the manifest depth bound. -/
theorem auditedMaxDepth_eq_manifest :
    auditedMaxDepth = kernelManifest.summary.maxDepth := by
  rfl

/-- A semantic key formed only from fields retained by `RawRow.toBox`. -/
def boxInputKey (box : MPFIBox) : List ℚ :=
  [(box.rootId : ℚ),
   box.domain.nRange.lower, box.domain.coordinateRange.lower,
   box.domain.nRange.upper, box.domain.coordinateRange.upper]

theorem inputKey_toRat_eq (row : RawRow) :
    row.inputKey.map ScaledDyadic.toRat = boxInputKey row.toBox := by
  simp [RawRow.inputKey, boxInputKey, ScaledDyadic.toRat]

private theorem lex_map_toRat :
    ∀ {left right : List ScaledDyadic},
      List.Lex (fun x y : ScaledDyadic => x.blt y = true) left right →
      List.Lex (fun x y : ℚ => x < y)
        (left.map ScaledDyadic.toRat) (right.map ScaledDyadic.toRat)
  | _, _, .nil => .nil
  | _, _, .rel h =>
      .rel ((ScaledDyadic.blt_eq_true_iff _ _).mp h)
  | _, _, .cons h => .cons (lex_map_toRat h)

theorem rawRowLess_imp_boxKey_lt {left right : RawRow}
    (h : RawRowLess left right) :
    List.Lex (fun x y : ℚ => x < y)
      (boxInputKey left.toBox) (boxInputKey right.toBox) := by
  rw [← inputKey_toRat_eq, ← inputKey_toRat_eq]
  exact lex_map_toRat h

/-! The following equalities connect the binary64 extrema used by the row
checker to the exact rational extrema in the published manifest. -/

theorem residualBound_eq_summary :
    binary64Rat residualBoundBits = kernelManifest.summary.supAbsResidual := by
  norm_num [binary64Rat, binary64Scaled, ScaledDyadic.toRat,
    residualBoundBits, kernelManifest, mpfiSummary,
    BryantVerification.Generated.supAbsResidual]

theorem negativeResidualBound_eq_summary :
    binary64Rat negativeResidualBoundBits =
      -kernelManifest.summary.supAbsResidual := by
  norm_num [binary64Rat, binary64Scaled, ScaledDyadic.toRat,
    negativeResidualBoundBits, residualBoundBits, kernelManifest,
    mpfiSummary, BryantVerification.Generated.supAbsResidual]

theorem invariantBound_eq_summary :
    binary64Rat invariantBoundBits =
      kernelManifest.summary.supAbsInvariant := by
  norm_num [binary64Rat, binary64Scaled, ScaledDyadic.toRat,
    invariantBoundBits, kernelManifest, mpfiSummary,
    BryantVerification.Generated.supAbsInvariant]

theorem negativeInvariantBound_eq_summary :
    binary64Rat negativeInvariantBoundBits =
      -kernelManifest.summary.supAbsInvariant := by
  norm_num [binary64Rat, binary64Scaled, ScaledDyadic.toRat,
    negativeInvariantBoundBits, invariantBoundBits, kernelManifest,
    mpfiSummary, BryantVerification.Generated.supAbsInvariant]

theorem infH_eq_summary :
    binary64Rat infHBits = kernelManifest.summary.infH := by
  norm_num [binary64Rat, binary64Scaled, ScaledDyadic.toRat,
    infHBits, kernelManifest, mpfiSummary,
    BryantVerification.Generated.infH]

theorem supHXi_eq_summary :
    binary64Rat supHXiBits = kernelManifest.summary.supHXi := by
  norm_num [binary64Rat, binary64Scaled, ScaledDyadic.toRat,
    supHXiBits, kernelManifest, mpfiSummary,
    BryantVerification.Generated.supHXi]

theorem infKRad_eq_summary :
    binary64Rat infKRadBits = kernelManifest.summary.infKRad := by
  norm_num [binary64Rat, binary64Scaled, ScaledDyadic.toRat,
    infKRadBits, kernelManifest, mpfiSummary,
    BryantVerification.Generated.infKRad]

theorem infKOrb_eq_summary :
    binary64Rat infKOrbBits = kernelManifest.summary.infKOrb := by
  norm_num [binary64Rat, binary64Scaled, ScaledDyadic.toRat,
    infKOrbBits, kernelManifest, mpfiSummary,
    BryantVerification.Generated.infKOrb]

/-- Exact rational well-formedness of all eight intervals in one box. -/
def BoxWellFormed (box : MPFIBox) : Prop :=
  box.domain.nRange.WellFormed ∧
  box.domain.coordinateRange.WellFormed ∧
  box.residualRange.WellFormed ∧
  box.invariantErrorRange.WellFormed ∧
  box.hRange.WellFormed ∧
  box.hXiRange.WellFormed ∧
  box.kRadRange.WellFormed ∧
  box.kOrbRange.WellFormed

theorem boxWellFormed_of_valid (row : RawRow) (h : row.Valid) :
    BoxWellFormed row.toBox := by
  have hw := h.wellFormed
  simp only [RawRow.WellFormed, RawRow.wellFormedB,
    Bool.and_eq_true, bitsLE_iff_rat_le] at hw
  rcases hw with ⟨⟨⟨⟨⟨⟨⟨hn, hc⟩, hr⟩, hi⟩, hh⟩, hhxi⟩, hkr⟩, hko⟩
  simp only [BoxWellFormed, RatInterval.WellFormed]
  exact ⟨hn, hc, hr, hi, hh, hhxi, hkr, hko⟩

theorem boxBounded_of_valid (row : RawRow) (h : row.Valid) :
    BoxBoundedBySummary row.toBox kernelManifest.summary := by
  have hb := h.bounded
  simp only [RawRow.Bounded, RawRow.boundedB,
    Bool.and_eq_true, bitsLE_iff_rat_le,
    negativeResidualBound_eq_summary, residualBound_eq_summary,
    negativeInvariantBound_eq_summary, invariantBound_eq_summary,
    infH_eq_summary, supHXi_eq_summary, infKRad_eq_summary,
    infKOrb_eq_summary] at hb
  rcases hb with ⟨⟨⟨⟨⟨⟨⟨hrl, hru⟩, hil⟩, hiu⟩, hh⟩, hhxi⟩, hkr⟩, hko⟩
  simp only [BoxBoundedBySummary]
  exact ⟨hrl, hru, hil, hiu, hh, hhxi, hkr, hko⟩

end BryantVerification.MPFIKernel.MPFIRowFormat
