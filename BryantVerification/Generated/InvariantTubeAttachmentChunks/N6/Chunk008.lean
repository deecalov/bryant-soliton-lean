import BryantVerification.InvariantTubeEndpointAttachment
import BryantVerification.Generated.InvariantTubeRecurrenceChunks.N6.Chunk008
import BryantVerification.Generated.InvariantTubeChunks.N6.Chunk008

/-! Generated per-index attachment of recurrence records to endpoint
contraction records for dimension 6, chunk 008.  This proves
only exact common-field equality; it does not prove physical-source I/O. -/

namespace BryantVerification.Generated.InvariantTubeAttachmentChunks.N6.Chunk008

open BryantVerification

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem aligned : List.Forall₂ EndpointAligned
    InvariantTubeRecurrenceChunks.N6.Chunk008.cells InvariantTubeChunks.N6.Chunk008.cells := by
  simp [InvariantTubeRecurrenceChunks.N6.Chunk008.cells, InvariantTubeChunks.N6.Chunk008.cells, EndpointAligned]

end BryantVerification.Generated.InvariantTubeAttachmentChunks.N6.Chunk008
