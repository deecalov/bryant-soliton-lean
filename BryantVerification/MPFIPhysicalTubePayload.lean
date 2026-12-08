import BryantVerification.MPFISourceParserCore
import BryantVerification.MPFIRowFormat
import BryantVerification.InvariantTubeRecurrence

/-!
# Compact physical-row attachment for invariant-tube cells

The physical CSV transcript is already represented by `CSVIndices` and
`RawRow`: `MPFISourceCorrespondence` proves that the literal 22-column source
records parse to exactly those two projections.  This module defines the
small, decidable relation used to attach an invariant-tube recurrence cell to
one such pair.

No filesystem, gzip, SHA-256, MPFI, or floating-point execution is modeled
here.  In particular, a source index is an audit address, while the
mathematical attachment below is checked from the exact binary64 bit patterns
and their rational decoding.
-/

namespace BryantVerification.MPFIKernel

open MPFIRowFormat MPFIEvaluator MPFISource

/-- Convert the physical `-1` sentinel representation used by the recurrence
piece key back from the typed optional CSV index. -/
def optionalIndexInt : Option Nat → Int
  | none => -1
  | some index => index

/-- Half-open ownership used by the path extractor.  The final dimension uses
the opposite endpoint convention, exactly as the external path audit does. -/
def ownsDimension (n : Nat) (row : RawRow) : Prop :=
  if n = 6 then
    binary64Rat row.nLowerBits < n ∧ n ≤ binary64Rat row.nUpperBits
  else
    binary64Rat row.nLowerBits ≤ n ∧ n < binary64Rat row.nUpperBits

/-- Physical `xi` lower endpoint after chart conversion and clipping to the
three intended chart domains `[0,8]`, `[8,12]`, and `[12,400]`. -/
def physicalXiLower (row : RawRow) : ℚ :=
  if row.chart = 0 then
    max 0 (binary64Rat row.coordinateLowerBits)
  else if row.chart = 1 then
    max 8 (binary64Rat row.coordinateLowerBits)
  else if row.chart = 2 then
    max 12 (1 / binary64Rat row.coordinateUpperBits)
  else 0

/-- Physical `xi` upper endpoint after chart conversion and clipping. -/
def physicalXiUpper (row : RawRow) : ℚ :=
  if row.chart = 0 then
    min 8 (binary64Rat row.coordinateUpperBits)
  else if row.chart = 1 then
    min 12 (binary64Rat row.coordinateUpperBits)
  else if row.chart = 2 then
    min 400 (1 / binary64Rat row.coordinateLowerBits)
  else 0

/-- Exact symmetric radius of the physical invariant-error interval. -/
def physicalInvariantRadius (row : RawRow) : ℚ :=
  max |binary64Rat row.invariantLowerBits|
    |binary64Rat row.invariantUpperBits|

/-- Every field of a recurrence cell which originates directly in one
physical CSV row.  Derived recurrence, square-root, and margin arithmetic is
separately checked by `InvariantTubeRecurrenceCellQ.Valid`. -/
def PhysicalTubePayloadAttached (n pathIndex : Nat)
    (cell : InvariantTubeRecurrenceCellQ) (row : RawRow)
    (indices : CSVIndices) : Prop :=
  cell.index = pathIndex ∧
  cell.rootId = row.rootId ∧
  cell.piece = ((row.chart : Int), (indices.nIndex : Int),
    (indices.coordinateIndex : Int), optionalIndexInt indices.coordinateIndex2) ∧
  ownsDimension n row ∧
  cell.xiLower = physicalXiLower row ∧
  cell.xiUpper = physicalXiUpper row ∧
  cell.invariantRadius = physicalInvariantRadius row ∧
  cell.atlasHLower = binary64Rat row.hLowerBits ∧
  cell.atlasHUpper = binary64Rat row.hUpperBits ∧
  cell.atlasPUpper = binary64Rat row.hXiUpperBits ∧
  cell.branchLower =
    (n - 2 : ℚ) + cell.atlasHLower - cell.xiLower * cell.atlasPUpper

/-- A compact addressable link.  `sourceIndex` identifies the decompressed
record for external audit; `row` and `indices` are the kernel-relevant exact
payload. -/
structure PhysicalTubePayloadLink where
  dimension : Nat
  pathIndex : Nat
  sourceIndex : Nat
  cell : InvariantTubeRecurrenceCellQ
  row : RawRow
  indices : CSVIndices

namespace PhysicalTubePayloadLink

def Valid (link : PhysicalTubePayloadLink) : Prop :=
  link.sourceIndex < 103016 ∧
    PhysicalTubePayloadAttached link.dimension link.pathIndex
      link.cell link.row link.indices

set_option maxRecDepth 100000 in
def validB (link : PhysicalTubePayloadLink) : Bool :=
  @decide (link.Valid) (by
    unfold Valid PhysicalTubePayloadAttached ownsDimension
    infer_instance)

theorem validB_eq_true_iff {link : PhysicalTubePayloadLink} :
    link.validB = true ↔ link.Valid := by
  simp [validB]

theorem valid_of_mem_of_all_validB
    {links : List PhysicalTubePayloadLink}
    (hall : links.all validB = true) {link : PhysicalTubePayloadLink}
    (hlink : link ∈ links) : link.Valid := by
  exact validB_eq_true_iff.mp ((List.all_eq_true.mp hall) link hlink)

end PhysicalTubePayloadLink

end BryantVerification.MPFIKernel
