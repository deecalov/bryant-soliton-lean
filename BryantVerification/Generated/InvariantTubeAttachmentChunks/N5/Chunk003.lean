import BryantVerification.InvariantTubeEndpointAttachment
import BryantVerification.Generated.InvariantTubeRecurrenceChunks.N5.Chunk003
import BryantVerification.Generated.InvariantTubeChunks.N5.Chunk003

/-! Generated per-index attachment of recurrence records to endpoint
contraction records for dimension 5, chunk 003.  This proves
only exact common-field equality; it does not prove physical-source I/O. -/

namespace BryantVerification.Generated.InvariantTubeAttachmentChunks.N5.Chunk003

open BryantVerification

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem aligned : List.Forall₂ EndpointAligned
    InvariantTubeRecurrenceChunks.N5.Chunk003.cells InvariantTubeChunks.N5.Chunk003.cells := by
  simp [InvariantTubeRecurrenceChunks.N5.Chunk003.cells, InvariantTubeChunks.N5.Chunk003.cells, EndpointAligned]

end BryantVerification.Generated.InvariantTubeAttachmentChunks.N5.Chunk003
