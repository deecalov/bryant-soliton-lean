import BryantVerification.InvariantTubeEndpointAttachment
import BryantVerification.Generated.InvariantTubeRecurrenceChunks.N3.Chunk030
import BryantVerification.Generated.InvariantTubeChunks.N3.Chunk030

/-! Generated per-index attachment of recurrence records to endpoint
contraction records for dimension 3, chunk 030.  This proves
only exact common-field equality; it does not prove physical-source I/O. -/

namespace BryantVerification.Generated.InvariantTubeAttachmentChunks.N3.Chunk030

open BryantVerification

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem aligned : List.Forall₂ EndpointAligned
    InvariantTubeRecurrenceChunks.N3.Chunk030.cells InvariantTubeChunks.N3.Chunk030.cells := by
  simp [InvariantTubeRecurrenceChunks.N3.Chunk030.cells, InvariantTubeChunks.N3.Chunk030.cells, EndpointAligned]

end BryantVerification.Generated.InvariantTubeAttachmentChunks.N3.Chunk030
