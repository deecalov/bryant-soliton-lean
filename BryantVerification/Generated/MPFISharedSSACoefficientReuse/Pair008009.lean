import BryantVerification.Generated.MPFISharedSSACoefficientReuse.Pair008009.Row000008
import BryantVerification.Generated.MPFISharedSSACoefficientReuse.Pair008009.Row000009

namespace BryantVerification.Generated.MPFISharedSSACoefficientReuse.Pair008009

open BryantVerification.MPFIKernel.MPFIFixedCentered

def coveredRows : List Nat := [8, 9]
theorem covered_rows_count : coveredRows.length = 2 := by rfl

theorem all_primary_replays_fit :
    replayFitsB BryantVerification.Generated.MPFISharedSSA.CoefficientReuse.Row000008.input = true ∧
    replayFitsB BryantVerification.Generated.MPFISharedSSA.CoefficientReuse.Row000009.input = true := by
  exact ⟨BryantVerification.Generated.MPFISharedSSA.CoefficientReuse.Row000008.replay_fits, BryantVerification.Generated.MPFISharedSSA.CoefficientReuse.Row000009.replay_fits⟩

end BryantVerification.Generated.MPFISharedSSACoefficientReuse.Pair008009
