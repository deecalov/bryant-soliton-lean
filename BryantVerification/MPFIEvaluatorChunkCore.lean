import BryantVerification.MPFIRowChunkCore
import Mathlib.Data.List.Forall2

/-!
# Lightweight kernel checker for frozen-atlas evaluator metadata

The existing `RawRow` payload deliberately contains only the fields needed
for the published extrema.  The interval evaluator also depends on the
original spline-cell indices and on the two binary64 midpoints formed by the
C++ expression `.5 * (lower + upper)`.

This module provides the small Boolean checker used by generated chunks.  In
particular, a midpoint is *not* silently identified with the exact rational
average: its stored binary64 word is checked by the exact nearest/even
Voronoi inequalities below.
-/

namespace BryantVerification.MPFIKernel.MPFIEvaluator

open MPFIRowFormat

abbrev nCellCount : Nat := 408
abbrev tipCellCount : Nat := 34
abbrev tailCellCount : Nat := 50

/-- Exact bit patterns for the three knot vectors in `atlas_data.bin`. -/
structure AtlasKnotBits where
  nKnots : List Nat
  tipKnots : List Nat
  tailKnots : List Nat
  deriving DecidableEq, Repr

abbrev scaledAdd (left right : ScaledDyadic) : ScaledDyadic :=
  if left.mantissa = 0 then right
  else if right.mantissa = 0 then left
  else if left.precision ≤ right.precision then
    ⟨left.mantissa * (2 : Int) ^ (right.precision - left.precision) +
        right.mantissa,
      right.precision⟩
  else
    ⟨left.mantissa + right.mantissa * (2 : Int) ^
        (left.precision - right.precision),
      left.precision⟩

abbrev scaledMul (left right : ScaledDyadic) : ScaledDyadic :=
  ⟨left.mantissa * right.mantissa, left.precision + right.precision⟩

abbrev scaledEqB (left right : ScaledDyadic) : Bool :=
  left.ble right && right.ble left

abbrev zeroScaled : ScaledDyadic := ⟨0, 0⟩
abbrev oneScaled : ScaledDyadic := ⟨1, 0⟩

/-- The finite positive region in which adjacent natural bit patterns are
the adjacent nonnegative binary64 numbers. -/
abbrev positiveSupportedBitsB (bits : Nat) : Bool :=
  supportedBinary64B bits && decide (0 < bits) && decide (bits < 2 ^ 63)

abbrev nonnegativeSupportedBitsB (bits : Nat) : Bool :=
  supportedBinary64B bits && decide (bits < 2 ^ 63)

/-- Finiteness, sign, and interval checks for a midpoint candidate. -/
abbrev midpointBasicB (lowerBits upperBits midpointBits : Nat) : Bool :=
  positiveSupportedBitsB midpointBits &&
  nonnegativeSupportedBitsB lowerBits &&
  nonnegativeSupportedBitsB upperBits &&
  decide (midpointBits + 1 < 2 ^ 63) &&
  decide (lowerBits ≤ midpointBits) && decide (midpointBits ≤ upperBits)

/-- Exact nearest/even Voronoi check after multiplying every midpoint by two. -/
abbrev midpointVoronoiB (lowerBits upperBits midpointBits : Nat) : Bool :=
  let exactSum :=
    scaledAdd (binary64Scaled lowerBits) (binary64Scaled upperBits)
  let lowerBoundary :=
    scaledAdd (binary64Scaled (midpointBits - 1))
      (binary64Scaled midpointBits)
  let upperBoundary :=
    scaledAdd (binary64Scaled midpointBits)
      (binary64Scaled (midpointBits + 1))
  lowerBoundary.ble exactSum && exactSum.ble upperBoundary &&
    (!(scaledEqB exactSum lowerBoundary ||
        scaledEqB exactSum upperBoundary) || decide (midpointBits % 2 = 0))

/-- Exact round-to-nearest/ties-to-even check for the binary64 midpoint.

After multiplying both midpoint comparisons by two, no rational division is
needed: the exact endpoint sum must lie between `prev + candidate` and
`candidate + next`.  At either equality the candidate's significand LSB
must be even. -/
abbrev midpointRNEB (lowerBits upperBits midpointBits : Nat) : Bool :=
  midpointBasicB lowerBits upperBits midpointBits &&
    midpointVoronoiB lowerBits upperBits midpointBits

/-- A midpoint word together with its kernel-reduced IEEE nearest/even
certificate.  Unique endpoint pairs share this object across all rows. -/
structure CertifiedMidpoint where
  lowerBits : Nat
  upperBits : Nat
  midpointBits : Nat
  nearestEven : midpointRNEB lowerBits upperBits midpointBits = true

/-- Original CSV indices plus the two certified host-rounded centers used by
the MPFI centered-form evaluator.  `none` is the typed replacement for the
CSV sentinel `coord_index_2 = -1`. -/
structure EvaluatorMetadata where
  nIndex : Nat
  coordinateIndex : Nat
  coordinateIndex2 : Option Nat
  nMidpoint : CertifiedMidpoint
  coordinateMidpoint : CertifiedMidpoint

abbrev EvaluatorMetadata.nMidpointBits (metadata : EvaluatorMetadata) : Nat :=
  metadata.nMidpoint.midpointBits

abbrev EvaluatorMetadata.coordinateMidpointBits
    (metadata : EvaluatorMetadata) : Nat :=
  metadata.coordinateMidpoint.midpointBits

def bitsAt? (values : List Nat) (index : Nat) : Option Nat :=
  values[index]?

abbrev intervalInsideCellB (knots : List Nat) (index : Nat)
    (lowerBits upperBits : Nat) : Bool :=
  match bitsAt? knots index, bitsAt? knots (index + 1) with
  | some knotLower, some knotUpper =>
      decide (knotLower ≤ lowerBits) && decide (upperBits ≤ knotUpper)
  | _, _ => false

/-- Closed evaluator domain with the one-binary64-ulp halo introduced when
the source knot or an intended rational endpoint is rounded independently.
The selected coefficient block remains fixed on this tiny extrapolation
sliver, exactly as in the C++ evaluator. -/
abbrev intervalInsideCellWithOneUlpHaloB (knots : List Nat) (index : Nat)
    (lowerBits upperBits : Nat) : Bool :=
  match bitsAt? knots index, bitsAt? knots (index + 1) with
  | some knotLower, some knotUpper =>
      decide (knotLower - 1 ≤ lowerBits) &&
        decide (upperBits ≤ knotUpper + 1)
  | _, _ => false

/-- Exact positive-dyadic check that `[coordinateLower,coordinateUpper]`
maps under `z = 1 / coordinate` into tail cell `index`. -/
abbrev reciprocalIntervalInsideCellB (knots : List Nat) (index : Nat)
    (coordinateLowerBits coordinateUpperBits : Nat) : Bool :=
  match bitsAt? knots index, bitsAt? knots (index + 1) with
  | some knotLower, some knotUpper =>
      (zeroScaled.blt (binary64Scaled coordinateLowerBits)) &&
      (scaledMul (binary64Scaled (knotLower - 1))
          (binary64Scaled coordinateUpperBits)).ble oneScaled &&
      oneScaled.ble (scaledMul (binary64Scaled (knotUpper + 1))
          (binary64Scaled coordinateLowerBits))
  | _, _ => false

def strictBitsChainB : List Nat → Bool
  | [] => true
  | [_] => true
  | left :: right :: rest =>
      decide (left < right) && strictBitsChainB (right :: rest)

/-- Shape, finite encoding, and strict order of the frozen knot vectors. -/
abbrev AtlasKnotBits.validB (knots : AtlasKnotBits) : Bool :=
  decide (knots.nKnots.length = nCellCount + 1) &&
  decide (knots.tipKnots.length = tipCellCount + 1) &&
  decide (knots.tailKnots.length = tailCellCount + 1) &&
  knots.nKnots.all supportedBinary64B &&
  knots.tipKnots.all supportedBinary64B &&
  knots.tailKnots.all supportedBinary64B &&
  knots.nKnots.all (fun bits => decide (bits < 2 ^ 63)) &&
  knots.tipKnots.all (fun bits => decide (bits < 2 ^ 63)) &&
  knots.tailKnots.all (fun bits => decide (bits < 2 ^ 63)) &&
  strictBitsChainB knots.nKnots &&
  strictBitsChainB knots.tipKnots &&
  strictBitsChainB knots.tailKnots

/-- Cell-index, knot-containment, and midpoint audit tied to one existing
`RawRow`.  Chart 1 checks both its `x` cell and the reversed reciprocal
`z = 1/x` cell. -/
def EvaluatorMetadata.validForB (knots : AtlasKnotBits)
    (row : RawRow) (metadata : EvaluatorMetadata) : Bool :=
  decide (metadata.nIndex < nCellCount) &&
  intervalInsideCellB knots.nKnots metadata.nIndex
    row.nLowerBits row.nUpperBits &&
  decide (metadata.nMidpoint.lowerBits = row.nLowerBits) &&
  decide (metadata.nMidpoint.upperBits = row.nUpperBits) &&
  decide (metadata.coordinateMidpoint.lowerBits = row.coordinateLowerBits) &&
  decide (metadata.coordinateMidpoint.upperBits = row.coordinateUpperBits) &&
  if row.chart = 0 then
    decide (metadata.coordinateIndex < tipCellCount) &&
    decide (metadata.coordinateIndex2 = none) &&
    intervalInsideCellWithOneUlpHaloB knots.tipKnots metadata.coordinateIndex
      row.coordinateLowerBits row.coordinateUpperBits
  else if row.chart = 1 then
    decide (metadata.coordinateIndex < tipCellCount) &&
    match metadata.coordinateIndex2 with
    | none => false
    | some second =>
        decide (second < tailCellCount) &&
        intervalInsideCellWithOneUlpHaloB knots.tipKnots metadata.coordinateIndex
          row.coordinateLowerBits row.coordinateUpperBits &&
        reciprocalIntervalInsideCellB knots.tailKnots second
          row.coordinateLowerBits row.coordinateUpperBits
  else if row.chart = 2 then
    decide (metadata.coordinateIndex < tailCellCount) &&
    decide (metadata.coordinateIndex2 = none) &&
    intervalInsideCellWithOneUlpHaloB knots.tailKnots metadata.coordinateIndex
      row.coordinateLowerBits row.coordinateUpperBits
  else
    false

abbrev EvaluatorMetadata.ValidFor (knots : AtlasKnotBits)
    (row : RawRow) (metadata : EvaluatorMetadata) : Prop :=
  metadata.validForB knots row = true

/-- Boolean zipper: metadata is checked against the existing row in the same
position, so the enriched payload cannot float free of `ConcreteRows.rows`. -/
def pairedAuditB (knots : AtlasKnotBits) :
    List RawRow → List EvaluatorMetadata → Bool
  | [], [] => true
  | row :: rows, metadata :: rest =>
      metadata.validForB knots row && pairedAuditB knots rows rest
  | _, _ => false

theorem pairedAuditB_eq_true (knots : AtlasKnotBits)
    (rows : List RawRow) (metadata : List EvaluatorMetadata) :
    pairedAuditB knots rows metadata = true ↔
      List.Forall₂ (fun row item => item.validForB knots row = true)
        rows metadata := by
  induction rows generalizing metadata with
  | nil => cases metadata <;> simp [pairedAuditB]
  | cons row rows ih =>
      cases metadata with
      | nil => simp [pairedAuditB]
      | cons item rest =>
          simp only [pairedAuditB, Bool.and_eq_true, List.forall₂_cons]
          exact and_congr_right fun _ => ih rest

/-- A chunk whose metadata has been positionally checked against its concrete
row chunk. -/
structure CertifiedEvaluatorRows (knots : AtlasKnotBits) where
  rows : List RawRow
  metadata : List EvaluatorMetadata
  paired : List.Forall₂ (fun row item => item.validForB knots row = true)
    rows metadata

def CertifiedEvaluatorRows.ofBoolAudit (knots : AtlasKnotBits)
    {rows : List RawRow} {metadata : List EvaluatorMetadata}
    (audit : pairedAuditB knots rows metadata = true) :
    CertifiedEvaluatorRows knots where
  rows := rows
  metadata := metadata
  paired := (pairedAuditB_eq_true knots rows metadata).mp audit

def CertifiedEvaluatorRows.append {knots : AtlasKnotBits}
    (left right : CertifiedEvaluatorRows knots) :
    CertifiedEvaluatorRows knots where
  rows := left.rows ++ right.rows
  metadata := left.metadata ++ right.metadata
  paired := List.rel_append left.paired right.paired

end BryantVerification.MPFIKernel.MPFIEvaluator
