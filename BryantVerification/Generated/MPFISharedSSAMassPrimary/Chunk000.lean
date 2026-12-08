import BryantVerification.Generated.MPFISharedSSAMassPrimary.Chunk000.Row000001
import BryantVerification.Generated.MPFISharedSSAMassPrimary.Chunk000.Row000002
import BryantVerification.Generated.MPFISharedSSAMassPrimary.Chunk000.Row000003
import BryantVerification.Generated.MPFISharedSSAMassPrimary.Chunk000.Row000004

/-!
# Resource-bounded primary replay production chunk

Every conjunct below is the exact fixed-p96 `replay?`/fit theorem from one
independently compilable row module.  The aggregate performs no arithmetic
normalization and therefore preserves the per-row resource ceiling.
-/

namespace BryantVerification.Generated.MPFISharedSSAMassPrimary.Chunk000

open BryantVerification.MPFIKernel.MPFIFixedCentered

def coveredRows : List Nat := [1, 2, 3, 4]

theorem covered_rows_count : coveredRows.length = 4 := by rfl

theorem all_primary_replays_fit :
    replayFitsB BryantVerification.Generated.MPFISharedSSA.MassPrimary.Row000001.input = true ∧
    replayFitsB BryantVerification.Generated.MPFISharedSSA.MassPrimary.Row000002.input = true ∧
    replayFitsB BryantVerification.Generated.MPFISharedSSA.MassPrimary.Row000003.input = true ∧
    replayFitsB BryantVerification.Generated.MPFISharedSSA.MassPrimary.Row000004.input = true := by
  exact ⟨BryantVerification.Generated.MPFISharedSSA.MassPrimary.Row000001.replay_fits, ⟨BryantVerification.Generated.MPFISharedSSA.MassPrimary.Row000002.replay_fits, ⟨BryantVerification.Generated.MPFISharedSSA.MassPrimary.Row000003.replay_fits, BryantVerification.Generated.MPFISharedSSA.MassPrimary.Row000004.replay_fits⟩⟩⟩

end BryantVerification.Generated.MPFISharedSSAMassPrimary.Chunk000
