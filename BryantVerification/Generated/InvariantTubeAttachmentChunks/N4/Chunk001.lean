import BryantVerification.InvariantTubeEndpointAttachment
import BryantVerification.Generated.InvariantTubeRecurrenceChunks.N4.Chunk001
import BryantVerification.Generated.InvariantTubeChunks.N4.Chunk001

/-! Generated per-index attachment of recurrence records to endpoint
contraction records for dimension 4, chunk 001.  This proves
only exact common-field equality; it does not prove physical-source I/O. -/

namespace BryantVerification.Generated.InvariantTubeAttachmentChunks.N4.Chunk001

open BryantVerification

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem aligned : List.Forall₂ EndpointAligned
    InvariantTubeRecurrenceChunks.N4.Chunk001.cells InvariantTubeChunks.N4.Chunk001.cells := by
  simp [InvariantTubeRecurrenceChunks.N4.Chunk001.cells, InvariantTubeChunks.N4.Chunk001.cells, EndpointAligned]

end BryantVerification.Generated.InvariantTubeAttachmentChunks.N4.Chunk001
