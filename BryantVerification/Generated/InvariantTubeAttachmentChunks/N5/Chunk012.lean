import BryantVerification.InvariantTubeEndpointAttachment
import BryantVerification.Generated.InvariantTubeRecurrenceChunks.N5.Chunk012
import BryantVerification.Generated.InvariantTubeChunks.N5.Chunk012

/-! Generated per-index attachment of recurrence records to endpoint
contraction records for dimension 5, chunk 012.  This proves
only exact common-field equality; it does not prove physical-source I/O. -/

namespace BryantVerification.Generated.InvariantTubeAttachmentChunks.N5.Chunk012

open BryantVerification

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem aligned : List.Forall₂ EndpointAligned
    InvariantTubeRecurrenceChunks.N5.Chunk012.cells InvariantTubeChunks.N5.Chunk012.cells := by
  simp [InvariantTubeRecurrenceChunks.N5.Chunk012.cells, InvariantTubeChunks.N5.Chunk012.cells, EndpointAligned]

end BryantVerification.Generated.InvariantTubeAttachmentChunks.N5.Chunk012
