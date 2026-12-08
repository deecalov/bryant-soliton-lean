import BryantVerification.ConcreteMPFISelectorGeometryFacts
import BryantVerification.ConcreteMPFIRows
import BryantVerification.Generated.MPFISelectorGeometryChunks

/-!
# All-row canonical selector geometry

This module joins the 202 bounded generated audits and turns their Boolean
facts into semantic selector-coverage witnesses for all 103,016 concrete MPFI
rows.  The 169,513 boundary entries use the exact canonical `addressSlice` as
their domain.  Consequently this proves selector/address completeness, but it
does not identify those slices with externally generated centered-AD2 replay
rectangles and does not prove evaluator-level `RowsSound`.
-/

namespace BryantVerification.MPFIKernel.ConcreteSelectorGeometry

open BryantVerification.MPFIKernel.MPFIRowFormat
open BryantVerification.MPFIKernel.MPFISelectorGeometry

abbrev canonicalCertificate : CertifiedCanonicalGeometryRows
    BryantVerification.Generated.MPFIEvaluatorData.knots :=
  BryantVerification.Generated.MPFISelectorGeometryChunks.certified

theorem canonical_row_count : canonicalCertificate.rowCount = 103016 :=
  BryantVerification.Generated.MPFISelectorGeometryChunks.row_count

theorem canonical_boundary_case_count :
    canonicalCertificate.caseCount = 169513 :=
  BryantVerification.Generated.MPFISelectorGeometryChunks.boundary_case_count

set_option maxRecDepth 100000 in
theorem canonical_rows_eq_concrete :
    canonicalCertificate.rows =
      BryantVerification.MPFIKernel.ConcreteRows.rows := by
  rfl

set_option maxRecDepth 100000 in
/-- For every one of the 103,016 concrete rows, the generated owner indices
and 169,513 aggregate boundary addresses cover every cell address that the
concrete right-owned selector can choose.  Boundary domains in these witnesses
are exact canonical selector slices. -/
theorem all_rows_selector_geometry_coverage :
    List.Forall₂
      (CanonicalRowSelectorCoverage
        BryantVerification.MPFIKernel.ConcreteSelector.cuts)
      BryantVerification.MPFIKernel.ConcreteRows.rows
      canonicalCertificate.geometries := by
  have hrows : canonicalCertificate.rows.Forall RawRow.Valid := by
    rw [canonical_rows_eq_concrete]
    exact BryantVerification.MPFIKernel.ConcreteRows.rows_valid
  have hcoverage := canonicalCertificate.coverage selector_bits_match
    n_cuts_sorted tip_cuts_sorted tail_cuts_sorted tail_bit_cuts_positive hrows
  rwa [canonical_rows_eq_concrete] at hcoverage

end BryantVerification.MPFIKernel.ConcreteSelectorGeometry
