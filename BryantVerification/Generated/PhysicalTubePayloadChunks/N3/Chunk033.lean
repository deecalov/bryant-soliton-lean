import BryantVerification.MPFIPhysicalTubePayload
import BryantVerification.Generated.InvariantTubeRecurrenceChunks.N3.Chunk033
import BryantVerification.Generated.MPFIRowChunks.Chunk174
import BryantVerification.Generated.MPFIEvaluatorChunks.Chunk174

/-! Generated compact physical-payload attachments for dimension 3,
recurrence chunk 033.  Source indices are audit addresses; gzip and
filesystem provenance are not asserted by this module. -/

namespace BryantVerification.Generated.PhysicalTubePayloadChunks.N3.Chunk033

open BryantVerification.MPFIKernel
open BryantVerification.MPFIKernel.MPFIRowFormat
open BryantVerification.MPFIKernel.MPFIEvaluator
open BryantVerification.MPFIKernel.MPFISource

set_option maxRecDepth 100000 in
abbrev links : List PhysicalTubePayloadLink := [
  {
    dimension := 3
    pathIndex := 528
    sourceIndex := 89243
    cell := InvariantTubeRecurrenceChunks.N3.Chunk033.cells[0]
    row := ⟨20403, 2, 0, 4613937818241073152, 4613955410427117568, 4576918229304087675, 4578359381184846234, 13774854312510386176, 4551455228454220453, 13759038546673795300, 4535685673395259627, 4577035693601299023, 4578552078051722113, 13773589018822660975, 13770559665319960629, 4547033543088138686, 4550218241283594739, 4576759996502048058, 4578268011874002645⟩
    indices := ⟨0, 4, none⟩
  },
  {
    dimension := 3
    pathIndex := 529
    sourceIndex := 89242
    cell := InvariantTubeRecurrenceChunks.N3.Chunk033.cells[1]
    row := ⟨20402, 2, 0, 4613937818241073152, 4613955410427117568, 4575296933438234296, 4576918229304087675, 13773652931833742558, 4550258403929158701, 13758848521786058467, 4535496981481344297, 4575425388958414421, 4577039834335929287, 13770700808779603355, 13766799461509178338, 4543241437070297842, 4547331116064159798, 4575076027482461169, 4576860458299023374⟩
    indices := ⟨0, 3, none⟩
  },
  {
    dimension := 3
    pathIndex := 530
    sourceIndex := 89241
    cell := InvariantTubeRecurrenceChunks.N3.Chunk033.cells[2]
    row := ⟨20401, 2, 0, 4613937818241073152, 4613955410427117568, 4572414629676717179, 4575296933438234296, 13772728382969083577, 4549337569879529177, 13758682869361682388, 4535332368575066975, 4572468660488807322, 4575431911205932254, 13767065287607166184, 13761024550483759645, 4537460845299247001, 4543697618491102338, 4572274414472493268, 4575233213125379290⟩
    indices := ⟨0, 2, none⟩
  },
  {
    dimension := 3
    pathIndex := 531
    sourceIndex := 89240
    cell := InvariantTubeRecurrenceChunks.N3.Chunk033.cells[3]
    row := ⟨20400, 2, 0, 4613937818241073152, 4613955410427117568, 4567911030049346682, 4572414629676717179, 13771987819605929572, 4548583960060715009, 13758536956871454263, 4535187244521346776, 4567931756275756079, 4572473875517075452, 13761531012345925157, 13750513212062511925, 4526848196176419083, 4538167119820281962, 4567762723004351135, 4572387617787972487⟩
    indices := ⟨0, 1, none⟩
  }
]

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem all_validB : links.all PhysicalTubePayloadLink.validB = true := by
  norm_num [links, PhysicalTubePayloadLink.validB,
    PhysicalTubePayloadLink.Valid, PhysicalTubePayloadAttached,
    ownsDimension, physicalXiLower, physicalXiUpper,
    physicalInvariantRadius, optionalIndexInt, binary64Rat,
    binary64Scaled, ScaledDyadic.toRat, max_def, min_def,
    InvariantTubeRecurrenceChunks.N3.Chunk033.cells]

set_option maxRecDepth 100000 in
theorem rows_canonical :
    links.map PhysicalTubePayloadLink.row = [
      MPFIRowChunks.Chunk174.rows[155], MPFIRowChunks.Chunk174.rows[154], MPFIRowChunks.Chunk174.rows[153], MPFIRowChunks.Chunk174.rows[152]
    ] := by rfl

set_option maxRecDepth 100000 in
theorem indices_canonical :
    links.map PhysicalTubePayloadLink.indices = [
      MPFISource.EvaluatorMetadata.csvIndices (MPFIEvaluatorChunks.Chunk174.metadata[155]), MPFISource.EvaluatorMetadata.csvIndices (MPFIEvaluatorChunks.Chunk174.metadata[154]), MPFISource.EvaluatorMetadata.csvIndices (MPFIEvaluatorChunks.Chunk174.metadata[153]), MPFISource.EvaluatorMetadata.csvIndices (MPFIEvaluatorChunks.Chunk174.metadata[152])
    ] := by rfl

theorem count : links.length = 4 := by rfl

end BryantVerification.Generated.PhysicalTubePayloadChunks.N3.Chunk033
