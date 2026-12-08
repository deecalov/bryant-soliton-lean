import BryantVerification.Generated.MPFISharedSSAMassBaseline.Pair008009.Row000008
import BryantVerification.Generated.MPFISharedSSAMassBaseline.Pair008009.Row000009

/-!
# Resource-bounded primary replay production chunk

Every conjunct below is the exact fixed-p96 `replay?`/fit theorem from one
independently compilable row module.  The aggregate performs no arithmetic
normalization and therefore preserves the per-row resource ceiling.
-/

namespace BryantVerification.Generated.MPFISharedSSAMassPrimary.BaselinePair008009

open BryantVerification.MPFIKernel.MPFIFixedCentered

def coveredRows : List Nat := [8, 9]

theorem covered_rows_count : coveredRows.length = 2 := by rfl

theorem all_primary_replays_fit :
    replayFitsB BryantVerification.Generated.MPFISharedSSA.MassPrimary.Row000008.input = true ∧
    replayFitsB BryantVerification.Generated.MPFISharedSSA.MassPrimary.Row000009.input = true := by
  exact ⟨BryantVerification.Generated.MPFISharedSSA.MassPrimary.Row000008.replay_fits, BryantVerification.Generated.MPFISharedSSA.MassPrimary.Row000009.replay_fits⟩

end BryantVerification.Generated.MPFISharedSSAMassPrimary.BaselinePair008009
