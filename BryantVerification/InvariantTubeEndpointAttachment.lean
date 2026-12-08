import BryantVerification.InvariantTubeRecurrence
import BryantVerification.InvariantShadowingConcrete

/-!
# Attaching recurrence cells to endpoint-contraction cells

The recurrence and endpoint certificate families are generated separately.
`EndpointAligned` records the exact rational fields which they intentionally
share.  It does not claim that Lean read either physical source file: source
provenance remains a separate audit boundary.
-/

namespace BryantVerification

/-- Exact common-field attachment between one recurrence record and its
endpoint contraction record.  The endpoint-only square-root and contraction
gap bounds remain obligations of `RationalizedInvariantContractionCellQ.Valid`.
-/
def EndpointAligned (rec : InvariantTubeRecurrenceCellQ)
    (endpoint : RationalizedInvariantContractionCellQ) : Prop :=
  endpoint.xiLower = rec.xiLower ∧
  endpoint.xiUpper = rec.xiUpper ∧
  endpoint.hLower = rec.expandedHLower ∧
  endpoint.hUpper = rec.expandedHUpper ∧
  endpoint.radicandDhUpper = rec.aUpper ∧
  endpoint.lambda = rec.contraction

end BryantVerification
