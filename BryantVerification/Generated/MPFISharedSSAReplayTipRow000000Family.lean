import BryantVerification.Generated.MPFISharedSSAReplayTipRow000000
import BryantVerification.Generated.MPFISharedSSAReplayTipRow000000Boundary000
import BryantVerification.Generated.MPFISharedSSAReplayTipRow000000Boundary001
import BryantVerification.Generated.MPFISharedSSAReplayTipRow000000Boundary002
import BryantVerification.Generated.MPFISelectorGeometryChunks.Chunk000

/-!
# Complete fixed-arithmetic candidate family for source row 0

All three non-primary addresses enumerated by the canonical selector geometry
are attached to a fixed centered replay on their generated face/sliver
domains.  This module deliberately stops at executable arithmetic: it does
not identify those local words with `ExactSplinePayload`, and therefore does
not claim `CenteredBoundaryCompatible`.
-/

namespace BryantVerification.Generated.MPFISharedSSA.TipRow000000Family

open BryantVerification.Generated
open BryantVerification.MPFIKernel.MPFIFixedCentered

set_option maxRecDepth 100000 in
theorem selector_cases_attached_by_address :
    (MPFISelectorGeometryChunks.Chunk000.geometries.get
      ⟨0, by decide⟩).cases =
      [MPFISharedSSA.TipRow000000Boundary000.input.address,
       MPFISharedSSA.TipRow000000Boundary001.input.address,
       MPFISharedSSA.TipRow000000Boundary002.input.address] := by
  rfl

theorem primary_and_all_boundary_replays_fit :
    replayFitsB MPFISharedSSA.TipRow000000.input = true ∧
    boundaryReplayFitsB
      ⟨MPFISharedSSA.TipRow000000Boundary000.input,
       MPFISharedSSA.TipRow000000Boundary000.domain⟩ = true ∧
    boundaryReplayFitsB
      ⟨MPFISharedSSA.TipRow000000Boundary001.input,
       MPFISharedSSA.TipRow000000Boundary001.domain⟩ = true ∧
    boundaryReplayFitsB
      ⟨MPFISharedSSA.TipRow000000Boundary002.input,
       MPFISharedSSA.TipRow000000Boundary002.domain⟩ = true := by
  exact ⟨MPFISharedSSA.TipRow000000.replay_fits,
    MPFISharedSSA.TipRow000000Boundary000.replay_fits,
    MPFISharedSSA.TipRow000000Boundary001.replay_fits,
    MPFISharedSSA.TipRow000000Boundary002.replay_fits⟩

end BryantVerification.Generated.MPFISharedSSA.TipRow000000Family
