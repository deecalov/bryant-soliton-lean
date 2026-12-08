import BryantVerification.MPFIRowChunkCore
import Mathlib.Data.List.Basic

/-!
# Lightweight proof-producing geometry for MPFI row coverage

This module contains only finite binary64 geometry.  Generated coverage
chunks reconstruct, root by root, the guillotine subdivision whose leaves
are the input rectangles retained in the concrete MPFI rows.  The generated
proofs use kernel reduction (`rfl`), not a native evaluator.

The real-valued consequence (`RowsCover`) is proved separately in
`MPFIRowCoverage`, so importing a generated chunk stays lightweight.
-/

namespace BryantVerification.MPFIKernel.MPFIRowCoverage

open MPFIRowFormat

/-- Constructor-style wrappers for `List.Forall`.  In Lean 4.34 this
predicate is a recursive definition rather than an inductive family, so it
does not expose `.nil`/`.cons` constructors to generated proof terms. -/
theorem listForallNil {α : Type*} {p : α → Prop} : List.Forall p [] := by
  change True
  trivial

theorem listForallCons {α : Type*} {p : α → Prop} {x : α} {xs : List α}
    (head : p x) (tail : List.Forall p xs) : List.Forall p (x :: xs) := by
  rw [List.forall_cons]
  exact ⟨head, tail⟩

/-- Adjacent finite slices fuse without inspecting their elements.  This
keeps the global source-correspondence proof chunked instead of reducing all
103,016 rows at once. -/
theorem take_append_take_drop {α : Type*} (rows : List α) (start count : Nat) :
    rows.take start ++ (rows.drop start).take count =
      rows.take (start + count) := by
  rw [List.take_drop]
  have hstart : start ≤ start + count := Nat.le_add_right start count
  calc
    rows.take start ++ (rows.take (start + count)).drop start =
        (rows.take (start + count)).take start ++
          (rows.take (start + count)).drop start := by
            rw [List.take_take, min_eq_left hstart]
    _ = rows.take (start + count) := List.take_append_drop _ _

/-- A source chunk cut once at a root boundary rejoins inside an arbitrary
right-associated suffix.  This form is intentionally tailored to the
generated global correspondence proof, so Lean never unfolds the 103,016
row literals merely to reassociate `++`. -/
theorem take_append_drop_append {α : Type*} (rows tail : List α) (count : Nat) :
    rows.take count ++ (rows.drop count ++ tail) = rows ++ tail := by
  rw [← List.append_assoc, List.take_append_drop]

/-- Prefix-preserving form of `take_append_drop_append`. -/
theorem append_take_append_drop_append {α : Type*}
    (head rows tail : List α) (count : Nat) :
    (head ++ rows.take count) ++ (rows.drop count ++ tail) =
      (head ++ rows) ++ tail := by
  rw [List.append_assoc head, take_append_drop_append,
    ← List.append_assoc]

/-- Prefix-preserving fusion of two consecutive slices which have not yet
reached the end of their source chunk. -/
theorem append_take_append_take_drop {α : Type*}
    (head rows : List α) (start count : Nat) :
    (head ++ rows.take start) ++ (rows.drop start).take count =
      head ++ rows.take (start + count) := by
  rw [List.append_assoc, take_append_take_drop]

/-- The input geometry retained by a concrete MPFI row.  Unlike `MPFIBox`,
this is deliberately a binary64/source-level object. -/
structure RawCell where
  rootId : Nat
  chart : Nat
  depth : Nat
  nLowerBits : Nat
  nUpperBits : Nat
  coordinateLowerBits : Nat
  coordinateUpperBits : Nat
  deriving DecidableEq, Repr

abbrev RawRow.coverageCell (row : RawRow) : RawCell :=
  { rootId := row.rootId
    chart := row.chart
    depth := row.depth
    nLowerBits := row.nLowerBits
    nUpperBits := row.nUpperBits
    coordinateLowerBits := row.coordinateLowerBits
    coordinateUpperBits := row.coordinateUpperBits }

/-- Geometry without tree metadata.  This is the object split by a coverage
trace and the only part relevant to point coverage. -/
structure RawRectangle where
  chart : Nat
  nLowerBits : Nat
  nUpperBits : Nat
  coordinateLowerBits : Nat
  coordinateUpperBits : Nat
  deriving DecidableEq, Repr

abbrev RawCell.rectangle (cell : RawCell) : RawRectangle :=
  { chart := cell.chart
    nLowerBits := cell.nLowerBits
    nUpperBits := cell.nUpperBits
    coordinateLowerBits := cell.coordinateLowerBits
    coordinateUpperBits := cell.coordinateUpperBits }

/-- A compact reconstruction of a guillotine partition.  Split coordinates
are exact binary64 words.  They need not be arithmetic midpoints: semantic
coverage only uses the fact that the two closed children meet at the same
coordinate. -/
inductive SplitTrace where
  | leaf
  | splitN (boundaryBits : Nat) (left right : SplitTrace)
  | splitCoordinate (boundaryBits : Nat) (left right : SplitTrace)
  deriving Repr

def SplitTrace.leafCount : SplitTrace → Nat
  | .leaf => 1
  | .splitN _ left right => left.leafCount + right.leafCount
  | .splitCoordinate _ left right => left.leafCount + right.leafCount

abbrev bitsLTB (left right : Nat) : Bool :=
  ScaledDyadic.blt (binary64Scaled left) (binary64Scaled right)

abbrev RawRectangle.supportedB (rectangle : RawRectangle) : Bool :=
  supportedBinary64B rectangle.nLowerBits &&
  supportedBinary64B rectangle.nUpperBits &&
  supportedBinary64B rectangle.coordinateLowerBits &&
  supportedBinary64B rectangle.coordinateUpperBits

abbrev RawRectangle.wellFormedB (rectangle : RawRectangle) : Bool :=
  decide (rectangle.chart < 3) &&
  bitsLEB rectangle.nLowerBits rectangle.nUpperBits &&
  bitsLEB rectangle.coordinateLowerBits rectangle.coordinateUpperBits

abbrev RawRectangle.splitNLeft (rectangle : RawRectangle)
    (boundaryBits : Nat) : RawRectangle :=
  { rectangle with nUpperBits := boundaryBits }

abbrev RawRectangle.splitNRight (rectangle : RawRectangle)
    (boundaryBits : Nat) : RawRectangle :=
  { rectangle with nLowerBits := boundaryBits }

abbrev RawRectangle.splitCoordinateLeft (rectangle : RawRectangle)
    (boundaryBits : Nat) : RawRectangle :=
  { rectangle with coordinateUpperBits := boundaryBits }

abbrev RawRectangle.splitCoordinateRight (rectangle : RawRectangle)
    (boundaryBits : Nat) : RawRectangle :=
  { rectangle with coordinateLowerBits := boundaryBits }

/-- Check a split trace against its leaves.  `take`/`drop` are driven by the
trace's leaf count, so a successful leaf case also proves that no row was
silently omitted or duplicated. -/
def SplitTrace.auditB (rectangle : RawRectangle) :
    SplitTrace → List RawRectangle → Bool
  | .leaf, leaves =>
      match leaves with
      | cell :: [] => decide (cell = rectangle)
      | _ => false
  | .splitN boundaryBits left right, leaves =>
      supportedBinary64B boundaryBits &&
      bitsLTB rectangle.nLowerBits boundaryBits &&
      bitsLTB boundaryBits rectangle.nUpperBits &&
      left.auditB (rectangle.splitNLeft boundaryBits)
        (leaves.take left.leafCount) &&
      right.auditB (rectangle.splitNRight boundaryBits)
        (leaves.drop left.leafCount)
  | .splitCoordinate boundaryBits left right, leaves =>
      supportedBinary64B boundaryBits &&
      bitsLTB rectangle.coordinateLowerBits boundaryBits &&
      bitsLTB boundaryBits rectangle.coordinateUpperBits &&
      left.auditB (rectangle.splitCoordinateLeft boundaryBits)
        (leaves.take left.leafCount) &&
      right.auditB (rectangle.splitCoordinateRight boundaryBits)
        (leaves.drop left.leafCount)

/-- The same trace also reconstructs the exact subdivision depth printed in
each source row. -/
def SplitTrace.depthAuditB (depth : Nat) : SplitTrace → List Nat → Bool
  | .leaf, depths =>
      match depths with
      | leafDepth :: [] => decide (leafDepth = depth)
      | _ => false
  | .splitN _ left right, depths =>
      left.depthAuditB (depth + 1) (depths.take left.leafCount) &&
      right.depthAuditB (depth + 1) (depths.drop left.leafCount)
  | .splitCoordinate _ left right, depths =>
      left.depthAuditB (depth + 1) (depths.take left.leafCount) &&
      right.depthAuditB (depth + 1) (depths.drop left.leafCount)

/-- One seed/root rectangle, its reconstructed split tree, and its concrete
leaf input cells. -/
structure RootGroup where
  root : RawCell
  trace : SplitTrace
  leaves : List RawCell
  deriving Repr

abbrev RootGroup.metadataB (group : RootGroup) : Bool :=
  group.leaves.all fun leaf =>
    decide (leaf.rootId = group.root.rootId) &&
    decide (leaf.chart = group.root.chart) &&
    decide (group.root.depth ≤ leaf.depth)

abbrev RootGroup.validB (group : RootGroup) : Bool :=
  group.root.rectangle.supportedB &&
  group.root.rectangle.wellFormedB &&
  decide (group.leaves.length = group.trace.leafCount) &&
  group.metadataB &&
  group.trace.auditB group.root.rectangle
    (group.leaves.map RawCell.rectangle) &&
  group.trace.depthAuditB group.root.depth
    (group.leaves.map RawCell.depth)

abbrev RootGroup.Valid (group : RootGroup) : Prop :=
  group.validB = true

theorem all_validB_eq_true (groups : List RootGroup) :
    groups.all RootGroup.validB = true ↔ groups.Forall RootGroup.Valid := by
  rw [List.all_eq_true, List.forall_iff_forall_mem]

/-- A coverage chunk plus an exact position-by-position link back to the
already kernel-audited concrete source rows. -/
structure CertifiedCoverage where
  groups : List RootGroup
  sourceRows : List RawRow
  sourceProjection :
    groups.flatMap RootGroup.leaves = sourceRows.map RawRow.coverageCell
  valid : groups.Forall RootGroup.Valid

abbrev coverageAuditB (groups : List RootGroup) : Bool :=
  groups.all RootGroup.validB

def CertifiedCoverage.ofBoolAudit
    (groups : List RootGroup) (sourceRows : List RawRow)
    (sourceProjection :
      groups.flatMap RootGroup.leaves = sourceRows.map RawRow.coverageCell)
    (audit : coverageAuditB groups = true) : CertifiedCoverage where
  groups := groups
  sourceRows := sourceRows
  sourceProjection := sourceProjection
  valid := all_validB_eq_true groups |>.mp audit

def CertifiedCoverage.append
    (left right : CertifiedCoverage) : CertifiedCoverage where
  groups := left.groups ++ right.groups
  sourceRows := left.sourceRows ++ right.sourceRows
  sourceProjection := by
    simp only [List.flatMap_append, List.map_append,
      left.sourceProjection, right.sourceProjection]
  valid := List.forall_append.mpr ⟨left.valid, right.valid⟩

/-! ## Small generated covers of the intended chart rectangles -/

/-- A finite selection of seed roots whose rectangles partition `outer`. -/
structure DomainChunk where
  outer : RawRectangle
  trace : SplitTrace
  groups : List RootGroup

abbrev DomainChunk.validB (chunk : DomainChunk) : Bool :=
  chunk.outer.supportedB && chunk.outer.wellFormedB &&
  decide (chunk.groups.length = chunk.trace.leafCount) &&
  chunk.trace.auditB chunk.outer
    (chunk.groups.map fun group => group.root.rectangle)

abbrev DomainChunk.Valid (chunk : DomainChunk) : Prop :=
  chunk.validB = true

structure CertifiedDomainChunk where
  data : DomainChunk
  valid : data.Valid

def CertifiedDomainChunk.ofBoolAudit (data : DomainChunk)
    (audit : data.validB = true) : CertifiedDomainChunk :=
  ⟨data, audit⟩

/-- A second, much smaller split trace joins adjacent domain chunks into one
whole chart rectangle. -/
structure DomainChart where
  outer : RawRectangle
  trace : SplitTrace
  chunks : List CertifiedDomainChunk

abbrev DomainChart.validB (chart : DomainChart) : Bool :=
  chart.outer.supportedB && chart.outer.wellFormedB &&
  decide (chart.chunks.length = chart.trace.leafCount) &&
  chart.trace.auditB chart.outer
    (chart.chunks.map fun chunk => chunk.data.outer)

abbrev DomainChart.Valid (chart : DomainChart) : Prop :=
  chart.validB = true

structure CertifiedDomainChart where
  data : DomainChart
  valid : data.Valid

def CertifiedDomainChart.ofBoolAudit (data : DomainChart)
    (audit : data.validB = true) : CertifiedDomainChart :=
  ⟨data, audit⟩

end BryantVerification.MPFIKernel.MPFIRowCoverage
