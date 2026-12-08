import BryantVerification.Generated.MPFIRowChunks
import BryantVerification.MPFIRowFormat

/-!
# Kernel-replayed finite certificate for the concrete MPFI rows

The generator translates each canonical hexadecimal binary64 endpoint from
`external/mpfi_box_certificate.csv.gz` into a decimal bit pattern and emits
103,016 `RawRow` constructors in 202 independent modules.  Each module asks
the Lean kernel to reduce a Boolean audit to `true` using `rfl`; no native
evaluator is used by these proofs.

The checked facts are exact rational interval well-formedness, the published
global bounds, metadata bounds, strict ordering, cardinality, and absence of
duplicate semantic boxes.  Translation from CSV text to generated Lean
constructors remains a reproducible external provenance step.

`RowsSound` is intentionally not asserted here.  It still requires a formal
exact evaluator for the frozen atlas (or an equivalent per-row enclosure
witness).  `EvaluationWitness` below records precisely that missing premise.
-/

namespace BryantVerification
namespace MPFIKernel
namespace ConcreteRows

open MPFIRowFormat

-- The certified list is assembled from 202 chunks.  Semantic projection of
-- the aggregate therefore needs a deeper recursion budget than an individual
-- 512-row chunk, while all reductions remain kernel reductions.
set_option maxRecDepth 100000

/-- The full list reconstructed by joining all independently audited chunks. -/
def certifiedRows : MPFIRowFormat.CertifiedRows :=
  BryantVerification.Generated.MPFIRowChunks.certified

/-- All 103,016 concrete rows, in canonical lexicographic order. -/
def rows : List MPFIRowFormat.RawRow := certifiedRows.rows

/-- Exact rational semantic boxes decoded from the binary64 bit patterns. -/
def boxes : List MPFIBox := rows.map MPFIRowFormat.RawRow.toBox

/-- Exact rational well-formedness of all eight intervals in a box. -/
abbrev BoxWellFormed := MPFIRowFormat.BoxWellFormed

theorem rows_valid : rows.Forall MPFIRowFormat.RawRow.Valid := by
  exact certifiedRows.valid

theorem rows_chain : rows.IsChain MPFIRowFormat.RawRowLess := by
  exact certifiedRows.chain

/-- The generated row constructors have exactly the audited row count. -/
theorem row_count : rows.length = kernelManifest.partition.rows := by
  calc
    rows.length = certifiedRows.count := certifiedRows.count_eq
    _ = kernelManifest.partition.rows := by rfl

theorem box_count : boxes.length = kernelManifest.partition.rows := by
  simpa [boxes] using row_count

/-- Strict order on retained semantic input fields rules out duplicate boxes. -/
theorem boxes_nodup : boxes.Nodup := by
  let rawRelation : MPFIRowFormat.RawRow → MPFIRowFormat.RawRow → Prop :=
    MPFIRowFormat.RawRowLess
  let boxRelation : MPFIBox → MPFIBox → Prop := fun left right =>
    List.Lex (fun x y : ℚ => x < y)
      (MPFIRowFormat.boxInputKey left) (MPFIRowFormat.boxInputKey right)
  let _ : Trans rawRelation rawRelation rawRelation :=
    ⟨fun hab hbc => MPFIRowFormat.RawRowLess.trans hab hbc⟩
  have hpairRows : rows.Pairwise rawRelation :=
    List.isChain_iff_pairwise.mp rows_chain
  have hpairBoxes : boxes.Pairwise boxRelation := by
    exact hpairRows.map MPFIRowFormat.RawRow.toBox
      (fun _ _ h => MPFIRowFormat.rawRowLess_imp_boxKey_lt h)
  rw [List.nodup_iff_pairwise_ne]
  exact hpairBoxes.imp fun {left right} hlt heq => by
    subst right
    exact (List.lex_irrefl (fun value => lt_irrefl value)
      (MPFIRowFormat.boxInputKey left) hlt).elim

/-- The finite set represented by the generated constructors. -/
def asSet : Set MPFIBox := (boxes.toFinset : Set MPFIBox)

/-- The semantic set, not just the source manifest, has cardinality 103,016. -/
theorem ncard_asSet : asSet.ncard = kernelManifest.partition.rows := by
  change (↑boxes.toFinset : Set MPFIBox).ncard =
    kernelManifest.partition.rows
  rw [Set.ncard_coe_finset, List.toFinset_card_of_nodup boxes_nodup,
    box_count]

/-- Every generated semantic box has eight ordered exact rational intervals. -/
theorem wellFormed (box : MPFIBox) (hbox : box ∈ asSet) :
    BoxWellFormed box := by
  rw [asSet] at hbox
  simp only [Finset.mem_coe, List.mem_toFinset] at hbox
  rcases List.mem_map.mp hbox with ⟨row, hrow, rfl⟩
  exact MPFIRowFormat.boxWellFormed_of_valid row
    (List.forall_iff_forall_mem.mp rows_valid row hrow)

/-- Every generated semantic box satisfies the exact published extrema. -/
theorem bounded :
    RowsBoundedBySummary asSet kernelManifest.summary := by
  intro box hbox
  rw [asSet] at hbox
  simp only [Finset.mem_coe, List.mem_toFinset] at hbox
  rcases List.mem_map.mp hbox with ⟨row, hrow, rfl⟩
  exact MPFIRowFormat.boxBounded_of_valid row
    (List.forall_iff_forall_mem.mp rows_valid row hrow)

/-! ## Exact remaining witness for full row soundness -/

/-- A semantic witness connecting every generated row to a formal frozen
atlas evaluator.  Construction of this witness is the remaining interval
evaluation obligation; it is not manufactured from counters or extrema. -/
structure EvaluationWitness (atlas : FrozenAtlas) : Prop where
  sound : RowsSound asSet atlas

theorem rowsSound_and_bounded_of_evaluationWitness
    {atlas : FrozenAtlas} (witness : EvaluationWitness atlas) :
    RowsSound asSet atlas ∧
      RowsBoundedBySummary asSet kernelManifest.summary :=
  ⟨witness.sound, bounded⟩

end ConcreteRows
end MPFIKernel
end BryantVerification
