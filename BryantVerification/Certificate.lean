import Mathlib
import BryantVerification.Generated.MPFIData

/-!
# Kernel-checked consequences of the external MPFI certificate

The 103,016 interval enclosures are produced externally by MPFI/MPFR. This
module imports their audited outward binary64 extrema, serialized as canonical
hexadecimal literals and converted to *exact dyadic rational numbers*, and
proves the publication thresholds. The semantic bridge is explicit: once an
observable family is enclosed by those rational extrema, the geometric
conclusions follow in Lean.
-/

namespace BryantVerification

open BryantVerification.Generated

structure MPFISummary where
  precisionBits : Nat
  seedBoxes : Nat
  acceptedBoxes : Nat
  evaluations : Nat
  subdivisions : Nat
  failedBoxes : Nat
  maxDepth : Nat
  supAbsResidual : ℚ
  supAbsInvariant : ℚ
  infH : ℚ
  supHXi : ℚ
  infKRad : ℚ
  infKOrb : ℚ
  deriving Repr

/-- Exact outward dyadic endpoints from the audited 256-bit MPFI run. -/
def mpfiSummary : MPFISummary where
  precisionBits := Generated.precisionBits
  seedBoxes := Generated.seedBoxes
  acceptedBoxes := Generated.acceptedBoxes
  evaluations := Generated.evaluations
  subdivisions := Generated.subdivisions
  failedBoxes := Generated.failedBoxes
  maxDepth := Generated.maxDepth
  supAbsResidual := Generated.supAbsResidual
  supAbsInvariant := Generated.supAbsInvariant
  infH := Generated.infH
  supHXi := Generated.supHXi
  infKRad := Generated.infKRad
  infKOrb := Generated.infKOrb

/-- Publication-level numerical predicates. -/
def MPFISummary.MeetsThresholds (s : MPFISummary) : Prop :=
  s.precisionBits ≥ 256 ∧
  s.failedBoxes = 0 ∧
  s.acceptedBoxes = 103016 ∧
  s.supAbsResidual < 1 / 20 ∧
  s.supAbsInvariant < 1 / 100 ∧
  0 < s.infH ∧
  s.supHXi < 0 ∧
  0 < s.infKRad ∧
  0 < s.infKOrb

theorem mpfiSummary_meetsThresholds : mpfiSummary.MeetsThresholds := by
  norm_num [MPFISummary.MeetsThresholds, mpfiSummary,
    Generated.precisionBits, Generated.acceptedBoxes, Generated.failedBoxes,
    Generated.supAbsResidual, Generated.supAbsInvariant, Generated.infH,
    Generated.supHXi, Generated.infKRad, Generated.infKOrb]

/-- The residual margin below the publication threshold is strictly positive. -/
theorem residualMargin_positive :
    (0 : ℚ) < 1 / 20 - mpfiSummary.supAbsResidual := by
  norm_num [mpfiSummary, Generated.supAbsResidual]

/-- The first-integral margin below the publication threshold is positive. -/
theorem invariantMargin_positive :
    (0 : ℚ) < 1 / 100 - mpfiSummary.supAbsInvariant := by
  norm_num [mpfiSummary, Generated.supAbsInvariant]

structure AtlasObservables (D : Type*) where
  residual : D → ℝ
  invariantError : D → ℝ
  h : D → ℝ
  hXi : D → ℝ
  kRad : D → ℝ
  kOrb : D → ℝ

/-- Semantic assumptions supplied by the external interval enclosure. -/
def EnclosedByMPFI {D : Type*} (o : AtlasObservables D) : Prop :=
  ∀ x,
    |o.residual x| ≤ (mpfiSummary.supAbsResidual : ℝ) ∧
    |o.invariantError x| ≤ (mpfiSummary.supAbsInvariant : ℝ) ∧
    (mpfiSummary.infH : ℝ) ≤ o.h x ∧
    o.hXi x ≤ (mpfiSummary.supHXi : ℝ) ∧
    (mpfiSummary.infKRad : ℝ) ≤ o.kRad x ∧
    (mpfiSummary.infKOrb : ℝ) ≤ o.kOrb x

/-- Once the external enclosure is admitted, all stated geometric conclusions
follow from exact arithmetic inside Lean. -/
theorem geometryOfMPFIEnclosure {D : Type*} (o : AtlasObservables D)
    (henclosed : EnclosedByMPFI o) (x : D) :
    |o.residual x| < 1 / 20 ∧
    |o.invariantError x| < 1 / 100 ∧
    0 < o.h x ∧
    o.hXi x < 0 ∧
    0 < o.kRad x ∧
    0 < o.kOrb x := by
  rcases henclosed x with ⟨hr, hi, hh, hhp, hkr, hko⟩
  have hrT : (mpfiSummary.supAbsResidual : ℝ) < 1 / 20 := by
    norm_num [mpfiSummary, Generated.supAbsResidual]
  have hiT : (mpfiSummary.supAbsInvariant : ℝ) < 1 / 100 := by
    norm_num [mpfiSummary, Generated.supAbsInvariant]
  have hhT : (0 : ℝ) < (mpfiSummary.infH : ℝ) := by
    norm_num [mpfiSummary, Generated.infH]
  have hhpT : (mpfiSummary.supHXi : ℝ) < 0 := by
    norm_num [mpfiSummary, Generated.supHXi]
  have hkrT : (0 : ℝ) < (mpfiSummary.infKRad : ℝ) := by
    norm_num [mpfiSummary, Generated.infKRad]
  have hkoT : (0 : ℝ) < (mpfiSummary.infKOrb : ℝ) := by
    norm_num [mpfiSummary, Generated.infKOrb]
  exact ⟨lt_of_le_of_lt hr hrT,
    lt_of_le_of_lt hi hiT,
    lt_of_lt_of_le hhT hh,
    lt_of_le_of_lt hhp hhpT,
    lt_of_lt_of_le hkrT hkr,
    lt_of_lt_of_le hkoT hko⟩

end BryantVerification
