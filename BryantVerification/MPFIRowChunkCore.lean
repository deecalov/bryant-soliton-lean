import Mathlib.Data.List.Chain

/-!
# Lightweight computational core for proof-producing MPFI row chunks

This module deliberately does not import the MPFI manifest, the generated
summary, or the umbrella `Mathlib` module.  Generated chunks only need the
integer/scaled-dyadic checker below.  Exact rational and `MPFIBox` semantics
live in `MPFIRowFormat`.
-/

namespace BryantVerification.MPFIKernel.MPFIRowFormat

/-- An integer scaled by a nonnegative power of two. -/
structure ScaledDyadic where
  mantissa : Int
  precision : Nat
  deriving DecidableEq, BEq, ReflBEq, LawfulBEq, Repr

/-- Pure Boolean exact order on scaled integers. -/
abbrev ScaledDyadic.ble (left right : ScaledDyadic) : Bool :=
  if left.precision ≤ right.precision then
    decide (left.mantissa * (2 : Int) ^
      (right.precision - left.precision) ≤ right.mantissa)
  else
    decide (left.mantissa ≤ right.mantissa * (2 : Int) ^
      (left.precision - right.precision))

/-- Pure Boolean strict order on scaled integers. -/
abbrev ScaledDyadic.blt (left right : ScaledDyadic) : Bool :=
  if left.precision ≤ right.precision then
    decide (left.mantissa * (2 : Int) ^
      (right.precision - left.precision) < right.mantissa)
  else
    decide (left.mantissa < right.mantissa * (2 : Int) ^
      (left.precision - right.precision))

/-- Exact scaled-integer decoding of the finite binary64 range used by the
certificate.  Unsupported exponent `> 1075` maps to zero, and is rejected by
`SupportedBinary64`. -/
abbrev binary64Scaled (bits : Nat) : ScaledDyadic :=
  let sign : Nat := bits / 2 ^ 63
  let exponentBits : Nat := (bits / 2 ^ 52) % 2 ^ 11
  let fraction : Nat := bits % 2 ^ 52
  if exponentBits > 1075 then
    ⟨0, 0⟩
  else
    let significand := if exponentBits = 0 then fraction else 2 ^ 52 + fraction
    let signedSignificand : Int :=
      if sign = 0 then significand else -(significand : Int)
    let precision := if exponentBits = 0 then 1074 else 1075 - exponentBits
    ⟨signedSignificand, precision⟩

abbrev SupportedBinary64 (bits : Nat) : Prop :=
  bits < 2 ^ 64 ∧ (bits / 2 ^ 52) % 2 ^ 11 ≤ 1075

abbrev supportedBinary64Decidable (bits : Nat) :
    Decidable (SupportedBinary64 bits) := by
  unfold SupportedBinary64
  infer_instance

attribute [instance] supportedBinary64Decidable

structure RawRow where
  rootId : Nat
  chart : Nat
  depth : Nat
  nLowerBits : Nat
  nUpperBits : Nat
  coordinateLowerBits : Nat
  coordinateUpperBits : Nat
  residualLowerBits : Nat
  residualUpperBits : Nat
  invariantLowerBits : Nat
  invariantUpperBits : Nat
  hLowerBits : Nat
  hUpperBits : Nat
  hXiLowerBits : Nat
  hXiUpperBits : Nat
  kRadLowerBits : Nat
  kRadUpperBits : Nat
  kOrbLowerBits : Nat
  kOrbUpperBits : Nat
  deriving DecidableEq, Repr

abbrev RawRow.endpointBits (row : RawRow) : List Nat :=
  [row.nLowerBits, row.nUpperBits,
   row.coordinateLowerBits, row.coordinateUpperBits,
   row.residualLowerBits, row.residualUpperBits,
   row.invariantLowerBits, row.invariantUpperBits,
   row.hLowerBits, row.hUpperBits,
   row.hXiLowerBits, row.hXiUpperBits,
   row.kRadLowerBits, row.kRadUpperBits,
   row.kOrbLowerBits, row.kOrbUpperBits]

abbrev supportedBinary64B (bits : Nat) : Bool :=
  decide (bits < 2 ^ 64) &&
    decide ((bits / 2 ^ 52) % 2 ^ 11 ≤ 1075)

abbrev bitsLEB (left right : Nat) : Bool :=
  ScaledDyadic.ble (binary64Scaled left) (binary64Scaled right)

abbrev BitsLE (left right : Nat) : Prop := bitsLEB left right = true

abbrev RawRow.wellFormedB (row : RawRow) : Bool :=
  bitsLEB row.nLowerBits row.nUpperBits &&
  bitsLEB row.coordinateLowerBits row.coordinateUpperBits &&
  bitsLEB row.residualLowerBits row.residualUpperBits &&
  bitsLEB row.invariantLowerBits row.invariantUpperBits &&
  bitsLEB row.hLowerBits row.hUpperBits &&
  bitsLEB row.hXiLowerBits row.hXiUpperBits &&
  bitsLEB row.kRadLowerBits row.kRadUpperBits &&
  bitsLEB row.kOrbLowerBits row.kOrbUpperBits

abbrev RawRow.WellFormed (row : RawRow) : Prop :=
  row.wellFormedB = true

/-! Exact binary64 extrema mirrored from `Generated.MPFIData`.  Their
semantic equality to the manifest is proved in `MPFIRowFormat`. -/

abbrev residualBoundBits : Nat := 4587366482580185465
abbrev invariantBoundBits : Nat := 4576917620651610336
abbrev infHBits : Nat := 4567907381508720169
abbrev supHXiBits : Nat := 13750513212062511925
abbrev infKRadBits : Nat := 4509082785131617818
abbrev infKOrbBits : Nat := 4549870947119721831

abbrev negativeResidualBoundBits : Nat := residualBoundBits + 2 ^ 63
abbrev negativeInvariantBoundBits : Nat := invariantBoundBits + 2 ^ 63

abbrev RawRow.boundedB (row : RawRow) : Bool :=
  bitsLEB negativeResidualBoundBits row.residualLowerBits &&
  bitsLEB row.residualUpperBits residualBoundBits &&
  bitsLEB negativeInvariantBoundBits row.invariantLowerBits &&
  bitsLEB row.invariantUpperBits invariantBoundBits &&
  bitsLEB infHBits row.hLowerBits &&
  bitsLEB row.hXiUpperBits supHXiBits &&
  bitsLEB infKRadBits row.kRadLowerBits &&
  bitsLEB infKOrbBits row.kOrbLowerBits

abbrev RawRow.Bounded (row : RawRow) : Prop := row.boundedB = true

/-- Audited literal copied from `kernelManifest.partition.roots`. -/
abbrev auditedRootCount : Nat := 33963

/-- Audited literal copied from `kernelManifest.summary.maxDepth`. -/
abbrev auditedMaxDepth : Nat := 6

abbrev RawRow.metadataB (row : RawRow) : Bool :=
  decide (row.rootId < auditedRootCount) &&
  decide (row.chart < 3) &&
  decide (row.depth ≤ auditedMaxDepth)

abbrev RawRow.validB (row : RawRow) : Bool :=
  row.endpointBits.all supportedBinary64B &&
  row.metadataB && row.wellFormedB && row.boundedB

abbrev RawRow.Valid (row : RawRow) : Prop := row.validB = true

/-! The root id is represented at precision zero so that the whole exact
input key has one lightweight type. -/
abbrev RawRow.inputKey (row : RawRow) : List ScaledDyadic :=
  [⟨row.rootId, 0⟩,
   binary64Scaled row.nLowerBits,
   binary64Scaled row.coordinateLowerBits,
   binary64Scaled row.nUpperBits,
   binary64Scaled row.coordinateUpperBits]

abbrev RawRowLess (left right : RawRow) : Prop :=
  List.Lex (fun x y : ScaledDyadic => x.blt y = true)
    left.inputKey right.inputKey

abbrev rawRowLessB (left right : RawRow) : Bool :=
  left.inputKey.lex right.inputKey ScaledDyadic.blt

theorem rawRowLessB_eq_true (left right : RawRow) :
    rawRowLessB left right = true ↔ RawRowLess left right := by
  exact List.lex_eq_true_iff_lex ScaledDyadic.blt

/-- Boolean adjacent-chain checker. -/
def chainB : List RawRow → Bool
  | [] => true
  | [_] => true
  | left :: right :: rest => rawRowLessB left right && chainB (right :: rest)

theorem chainB_eq_true (rows : List RawRow) :
    chainB rows = true ↔ rows.IsChain RawRowLess := by
  match rows with
  | [] => simp [chainB]
  | [_] => simp [chainB]
  | left :: right :: rest =>
      simp only [chainB, Bool.and_eq_true, rawRowLessB_eq_true,
        List.isChain_cons_cons]
      exact and_congr_right fun _ => chainB_eq_true (right :: rest)
termination_by rows.length

/-- A chunk with proof fields already reconstructed by the kernel. -/
structure CertifiedRows where
  rows : List RawRow
  count : Nat
  count_eq : rows.length = count
  valid : rows.Forall RawRow.Valid
  chain : rows.IsChain RawRowLess
  nonempty : rows ≠ []
  first : RawRow
  last : RawRow
  first_eq : rows.head? = some first
  last_eq : rows.getLast? = some last

/-- Kernel-reduced audit for rows represented directly as Lean constructor
syntax.  This avoids relying on opaque runtime string operations. -/
abbrev RowListAudit (rows : List RawRow) (expectedRows : Nat) : Prop :=
  rows.length = expectedRows ∧
  rows.Forall RawRow.Valid ∧
  rows.IsChain RawRowLess

abbrev rowListAuditB (rows : List RawRow) (expectedRows : Nat) : Bool :=
  decide (rows.length = expectedRows) &&
  rows.all RawRow.validB && chainB rows

theorem all_validB_eq_true (rows : List RawRow) :
    rows.all RawRow.validB = true ↔ rows.Forall RawRow.Valid := by
  rw [List.all_eq_true, List.forall_iff_forall_mem]

theorem rowListAuditB_eq_true (rows : List RawRow) (expectedRows : Nat) :
    rowListAuditB rows expectedRows = true ↔
      RowListAudit rows expectedRows := by
  simp only [rowListAuditB, Bool.and_eq_true, decide_eq_true_eq,
    all_validB_eq_true, chainB_eq_true, RowListAudit]
  tauto

def CertifiedRows.ofListAudit {rows : List RawRow} {expectedRows : Nat}
    (audit : RowListAudit rows expectedRows) (expectedRows_pos : 0 < expectedRows) :
    CertifiedRows := by
  let hne : rows ≠ [] :=
    List.ne_nil_iff_length_pos.mpr (audit.1 ▸ expectedRows_pos)
  exact {
    rows := rows
    count := expectedRows
    count_eq := audit.1
    valid := audit.2.1
    chain := audit.2.2
    nonempty := hne
    first := rows.head hne
    last := rows.getLast hne
    first_eq := List.head?_eq_some_head hne
    last_eq := List.getLast?_eq_some_getLast hne
  }

def CertifiedRows.ofBoolAudit {rows : List RawRow} {expectedRows : Nat}
    (audit : rowListAuditB rows expectedRows = true)
    (expectedRows_pos : 0 < expectedRows) : CertifiedRows :=
  CertifiedRows.ofListAudit
    (rowListAuditB_eq_true rows expectedRows |>.mp audit) expectedRows_pos

/-- Adjacent chunk boundary needed by `CertifiedRows.append`. -/
def Boundary (left right : CertifiedRows) : Prop :=
  RawRowLess left.last right.first

abbrev rawRowLessDecidable (left right : RawRow) :
    Decidable (RawRowLess left right) := by
  unfold RawRowLess
  infer_instance

attribute [instance] rawRowLessDecidable

abbrev boundaryDecidable (left right : CertifiedRows) :
    Decidable (Boundary left right) := by
  unfold Boundary
  infer_instance

attribute [instance] boundaryDecidable

def CertifiedRows.append (left right : CertifiedRows)
    (boundary : Boundary left right) : CertifiedRows where
  rows := left.rows ++ right.rows
  count := left.count + right.count
  count_eq := by simp [left.count_eq, right.count_eq]
  valid := List.forall_append.mpr ⟨left.valid, right.valid⟩
  chain := by
    apply left.chain.append right.chain
    intro x hx y hy
    have hx' : left.last = x := by
      simpa only [left.last_eq, Option.mem_some_iff] using hx
    have hy' : right.first = y := by
      simpa only [right.first_eq, Option.mem_some_iff] using hy
    subst x
    subst y
    exact boundary
  nonempty := List.append_ne_nil_of_left_ne_nil left.nonempty right.rows
  first := left.first
  last := right.last
  first_eq := by
    rw [List.head?_append, left.first_eq]
    rfl
  last_eq := by
    rw [List.getLast?_append_of_ne_nil left.rows right.nonempty,
      right.last_eq]

end BryantVerification.MPFIKernel.MPFIRowFormat
