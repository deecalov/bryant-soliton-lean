import BryantVerification.InvariantTubeEndpointAttachment
import BryantVerification.Generated.InvariantTubeRecurrenceChunks.N5.Chunk011
import BryantVerification.Generated.InvariantTubeChunks.N5.Chunk011

/-! Generated per-index attachment of recurrence records to endpoint
contraction records for dimension 5, chunk 011.  This proves
only exact common-field equality; it does not prove physical-source I/O. -/

namespace BryantVerification.Generated.InvariantTubeAttachmentChunks.N5.Chunk011

open BryantVerification

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem aligned : List.Forall₂ EndpointAligned
    InvariantTubeRecurrenceChunks.N5.Chunk011.cells InvariantTubeChunks.N5.Chunk011.cells := by
  simp [InvariantTubeRecurrenceChunks.N5.Chunk011.cells, InvariantTubeChunks.N5.Chunk011.cells, EndpointAligned]

end BryantVerification.Generated.InvariantTubeAttachmentChunks.N5.Chunk011
