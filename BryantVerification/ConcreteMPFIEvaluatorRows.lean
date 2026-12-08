import BryantVerification.ConcreteMPFIRows
import BryantVerification.MPFIEvaluatorSemantics
import BryantVerification.Generated.MPFIEvaluatorChunks

/-!
# Concrete evaluator metadata for all 103,016 MPFI rows

Every metadata item is positionally zipped with the already kernel-audited
`ConcreteRows.rows`.  The generated proof checks the original spline indices,
closed-box containment in the relevant evaluator cell with the explicitly
audited one-binary64-ulp selector halo, the reciprocal cell on the blend
chart, and the two shared nearest/even midpoint certificates.
-/

namespace BryantVerification.MPFIKernel.ConcreteEvaluatorRows

open MPFIEvaluator

set_option maxRecDepth 100000

def certified : CertifiedEvaluatorRows
    BryantVerification.Generated.MPFIEvaluatorData.knots :=
  BryantVerification.Generated.MPFIEvaluatorChunks.certified

def metadata : List EvaluatorMetadata := certified.metadata

/-- The enriched transcript is tied definitionally, position by position, to
the exact same `RawRow` list used by `ConcreteRows.boxes`. -/
theorem rows_eq_concrete : certified.rows = ConcreteRows.rows := by
  rfl

theorem paired : List.Forall₂
    (fun row item => item.validForB
      BryantVerification.Generated.MPFIEvaluatorData.knots row = true)
    ConcreteRows.rows metadata := by
  rw [← rows_eq_concrete]
  exact certified.paired

/-- No row was dropped while adding evaluator metadata. -/
theorem metadata_count :
    metadata.length = kernelManifest.partition.rows := by
  calc
    metadata.length = ConcreteRows.rows.length :=
      (paired.length_eq).symm
    _ = kernelManifest.partition.rows := ConcreteRows.row_count

end BryantVerification.MPFIKernel.ConcreteEvaluatorRows
