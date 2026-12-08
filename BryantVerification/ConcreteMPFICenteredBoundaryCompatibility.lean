import BryantVerification.ConcreteMPFISelectorGeometry
import BryantVerification.Generated.MPFICenteredBoundaryCompatibilityChunks

/-!
# Concrete all-row fixed boundary attachment

The generated certificate attaches one externally generated fixed rectangle to
every canonical non-primary selector address.  The finite theorem below is
unconditional.  Its semantic handoff deliberately remains an implication from
one `CenteredRowProgramCertificate` per attached rectangle: domain containment
alone does not identify a Boolean replay with the exact spline program.
-/

namespace BryantVerification.MPFIKernel.ConcreteCenteredBoundaryCompatibility

open BryantVerification
open BryantVerification.MPFIKernel.MPFIRowFormat
open BryantVerification.MPFIKernel.MPFISelector
open BryantVerification.MPFIKernel.MPFISelector.SelectorCuts
open BryantVerification.MPFIKernel.MPFISelectorGeometry
open BryantVerification.MPFIKernel.MPFIFixedCentered
open BryantVerification.MPFIKernel.MPFIEvaluator
open BryantVerification.MPFIKernel.MPFICenteredBoundaryCompatibility

/-- A three-list analogue of `List.Forall₂`, used to keep each source row,
canonical selector geometry, and generated fixed-boundary attachment aligned. -/
inductive AlignedBoundaryRows {α β γ : Type} (p : α → β → γ → Prop) :
    List α → List β → List γ → Prop where
  | nil : AlignedBoundaryRows p [] [] []
  | cons {a b c as bs cs} :
      p a b c → AlignedBoundaryRows p as bs cs →
        AlignedBoundaryRows p (a :: as) (b :: bs) (c :: cs)

namespace AlignedBoundaryRows

theorem lengths {α β γ : Type} {p : α → β → γ → Prop}
    {as : List α} {bs : List β} {cs : List γ}
    (h : AlignedBoundaryRows p as bs cs) :
    as.length = bs.length ∧ as.length = cs.length := by
  induction h with
  | nil => exact ⟨rfl, rfl⟩
  | cons _ _ ih =>
      exact ⟨congrArg Nat.succ ih.1, congrArg Nat.succ ih.2⟩

end AlignedBoundaryRows

/-- The exact all-row certificate generated from the physical replay
rectangles. -/
abbrev certificate : CertifiedFixedBoundaryDomains
    BryantVerification.Generated.MPFIEvaluatorData.knots :=
  BryantVerification.Generated.MPFICenteredBoundaryCompatibilityChunks.certified

theorem row_count : certificate.geometry.rowCount = 103016 :=
  BryantVerification.Generated.MPFICenteredBoundaryCompatibilityChunks.row_count

theorem boundary_case_count : certificate.caseCount = 169513 :=
  BryantVerification.Generated.MPFICenteredBoundaryCompatibilityChunks.boundary_case_count

set_option maxRecDepth 100000 in
theorem rows_eq_concrete : certificate.geometry.rows =
    BryantVerification.MPFIKernel.ConcreteRows.rows := by
  rfl

set_option maxRecDepth 100000 in
theorem geometries_eq_canonical : certificate.geometry.geometries =
    BryantVerification.MPFIKernel.ConcreteSelectorGeometry.canonicalCertificate.geometries := by
  rfl

theorem fixedBoundaryRowsAuditB_aligned (knots : AtlasKnotBits) :
    ∀ {rows : List RawRow} {geometries : List CanonicalGeometryRowBits}
      {attachments : List FixedBoundaryDomainRowBits},
      canonicalGeometryRowsAuditB knots rows geometries = true →
      fixedBoundaryRowsAuditB knots rows geometries attachments = true →
      AlignedBoundaryRows
        (fun row geometry attachment =>
          geometry.validForB knots row = true ∧
            attachment.validForB knots row geometry = true)
        rows geometries attachments := by
  intro rows
  induction rows with
  | nil =>
      intro geometries attachments hgeometry hboundary
      cases geometries with
      | nil =>
          cases attachments with
          | nil => exact .nil
          | cons _ _ => simp [fixedBoundaryRowsAuditB] at hboundary
      | cons _ _ => simp [canonicalGeometryRowsAuditB] at hgeometry
  | cons row rows ih =>
      intro geometries attachments hgeometry hboundary
      cases geometries with
      | nil => simp [canonicalGeometryRowsAuditB] at hgeometry
      | cons geometry geometries =>
          cases attachments with
          | nil => simp [fixedBoundaryRowsAuditB] at hboundary
          | cons attachment attachments =>
              simp only [canonicalGeometryRowsAuditB, Bool.and_eq_true] at hgeometry
              simp only [fixedBoundaryRowsAuditB, Bool.and_eq_true] at hboundary
              exact .cons ⟨hgeometry.1, hboundary.1⟩
                (ih hgeometry.2 hboundary.2)

/-- Every one of the 103,016 rows has an aligned canonical geometry and fixed
boundary-domain attachment whose addresses and exact rational containment have
been checked by the kernel. -/
theorem all_rows_fixed_domain_valid :
    AlignedBoundaryRows
      (fun row geometry attachment =>
        geometry.validForB BryantVerification.Generated.MPFIEvaluatorData.knots row = true ∧
          attachment.validForB BryantVerification.Generated.MPFIEvaluatorData.knots
            row geometry = true)
      certificate.geometry.rows certificate.geometry.geometries
      certificate.attachments :=
  fixedBoundaryRowsAuditB_aligned _ certificate.geometry.audit certificate.audit

theorem attachment_row_count : certificate.attachments.length = 103016 := by
  have hlengths := all_rows_fixed_domain_valid.lengths
  calc
    certificate.attachments.length = certificate.geometry.rows.length :=
      hlengths.2.symm
    _ = certificate.geometry.rowCount := certificate.geometry.rowCount_eq
    _ = 103016 := row_count

/-- The exact per-row obligation exposed by the semantic handoff. -/
def SemanticHandoffRow (payload : ExactSplinePayload) (selector : SelectorCuts)
    (row : RawRow) (geometry : CanonicalGeometryRowBits)
    (attachment : FixedBoundaryDomainRowBits) : Prop :=
  (∀ boundary ∈ attachment.cases,
    CenteredRowProgramCertificate
      ⟨(ExactSplineProgram.outputs payload
        (LocalAddress.toCellAddress row.chart boundary.address)).observables⟩
      (withDomainBox row.toBox (boundary.domain.toChart row.chart))) →
    CenteredBoundaryCompatible payload selector.select row.toBox
      (LocalAddress.toCellAddress row.chart geometry.primary)

theorem semanticHandoff_of_aligned
    {payload : ExactSplinePayload} {selector : SelectorCuts}
    {knots : AtlasKnotBits}
    (hmatch : SelectorBitsMatch selector knots)
    (hnSorted : selector.nCuts.Pairwise (· < ·))
    (htipSorted : selector.tipCuts.Pairwise (· < ·))
    (htailSorted : selector.tailCuts.Pairwise (· < ·))
    (htailPositive : ∀ cut ∈ interiorBitCuts knots.tailKnots,
      (0 : ℚ) < binary64Rat cut)
    {rows : List RawRow} {geometries : List CanonicalGeometryRowBits}
    {attachments : List FixedBoundaryDomainRowBits}
    (hrows : rows.Forall RawRow.Valid)
    (haligned : AlignedBoundaryRows
      (fun row geometry attachment =>
        geometry.validForB knots row = true ∧
          attachment.validForB knots row geometry = true)
      rows geometries attachments) :
    AlignedBoundaryRows (SemanticHandoffRow payload selector)
      rows geometries attachments := by
  revert hrows
  induction haligned with
  | nil =>
      intro _
      exact .nil
  | @cons row geometry attachment rows geometries attachments hvalid _ ih =>
      intro hrows
      have hrowsMem := List.forall_iff_forall_mem.mp hrows
      have hrow : row.Valid := hrowsMem row (by simp)
      have hrowsTail : rows.Forall RawRow.Valid :=
        List.forall_iff_forall_mem.mpr fun tailRow htailRow =>
          hrowsMem tailRow (by simp [htailRow])
      exact .cons
        (fun replays => centeredBoundaryCompatible_of_fixed_domains hmatch
          hnSorted htipSorted htailSorted htailPositive hrow hvalid.1 hvalid.2
          replays)
        (ih hrowsTail)

set_option maxRecDepth 100000

/-- Concrete all-row attachment theorem.  It packages all 169,513 per-case
semantic replay premises into 103,016 row-wise implications to the actual
`CenteredBoundaryCompatible` proposition. -/
theorem all_rows_semantic_handoff (payload : ExactSplinePayload) :
    AlignedBoundaryRows
      (SemanticHandoffRow payload
        BryantVerification.MPFIKernel.ConcreteSelector.cuts)
      certificate.geometry.rows certificate.geometry.geometries
      certificate.attachments := by
  have hrows : certificate.geometry.rows.Forall RawRow.Valid := by
    rw [rows_eq_concrete]
    exact BryantVerification.MPFIKernel.ConcreteRows.rows_valid
  exact semanticHandoff_of_aligned
    BryantVerification.MPFIKernel.ConcreteSelectorGeometry.selector_bits_match
    BryantVerification.MPFIKernel.ConcreteSelectorGeometry.n_cuts_sorted
    BryantVerification.MPFIKernel.ConcreteSelectorGeometry.tip_cuts_sorted
    BryantVerification.MPFIKernel.ConcreteSelectorGeometry.tail_cuts_sorted
    BryantVerification.MPFIKernel.ConcreteSelectorGeometry.tail_bit_cuts_positive
    hrows all_rows_fixed_domain_valid

end BryantVerification.MPFIKernel.ConcreteCenteredBoundaryCompatibility
