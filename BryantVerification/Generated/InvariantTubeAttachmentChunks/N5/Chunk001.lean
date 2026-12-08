import BryantVerification.InvariantTubeEndpointAttachment
import BryantVerification.Generated.InvariantTubeRecurrenceChunks.N5.Chunk001
import BryantVerification.Generated.InvariantTubeChunks.N5.Chunk001

/-! Generated per-index attachment of recurrence records to endpoint
contraction records for dimension 5, chunk 001.  This proves
only exact common-field equality; it does not prove physical-source I/O. -/

namespace BryantVerification.Generated.InvariantTubeAttachmentChunks.N5.Chunk001

open BryantVerification

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem aligned : List.Forall₂ EndpointAligned
    InvariantTubeRecurrenceChunks.N5.Chunk001.cells InvariantTubeChunks.N5.Chunk001.cells := by
  simp [InvariantTubeRecurrenceChunks.N5.Chunk001.cells, InvariantTubeChunks.N5.Chunk001.cells, EndpointAligned]

end BryantVerification.Generated.InvariantTubeAttachmentChunks.N5.Chunk001
