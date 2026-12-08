import BryantVerification.MPFIPhysicalTubePayload
import BryantVerification.Generated.InvariantTubeRecurrenceChunks.N5.Chunk015
import BryantVerification.Generated.MPFIRowChunks.Chunk192
import BryantVerification.Generated.MPFIEvaluatorChunks.Chunk192

/-! Generated compact physical-payload attachments for dimension 5,
recurrence chunk 015.  Source indices are audit addresses; gzip and
filesystem provenance are not asserted by this module. -/

namespace BryantVerification.Generated.PhysicalTubePayloadChunks.N5.Chunk015

open BryantVerification.MPFIKernel
open BryantVerification.MPFIKernel.MPFIRowFormat
open BryantVerification.MPFIKernel.MPFIEvaluator
open BryantVerification.MPFIKernel.MPFISource

set_option maxRecDepth 100000 in
abbrev links : List PhysicalTubePayloadLink := [
  {
    dimension := 5
    pathIndex := 240
    sourceIndex := 98495
    cell := InvariantTubeRecurrenceChunks.N5.Chunk015.cells[0]
    row := ⟨29515, 2, 0, 4617315517961601024, 4617324314054623232, 4572414629676717179, 4575296933438234296, 13731936873108637650, 4508564638168427201, 13735571635730444742, 4512221715695629972, 4572414502265683514, 4575296938294933727, 13766797921915692303, 13760910362153192572, 4523203551582640768, 4528993852994953788, 4558204620986936338, 4560769352383821879⟩
    indices := ⟨277, 2, none⟩
  },
  {
    dimension := 5
    pathIndex := 241
    sourceIndex := 98494
    cell := InvariantTubeRecurrenceChunks.N5.Chunk015.cells[1]
    row := ⟨29514, 2, 0, 4617315517961601024, 4617324314054623232, 4567911030049346682, 4572414629676717179, 13731819607312873238, 4508447403783006005, 13735558346300324456, 4512208311238374621, 4567910926383943409, 4572414634471019286, 13761371991696555979, 13750519632487765104, 4512936640571268085, 4523671482103670053, 4553707096998109572, 4558239330023820146⟩
    indices := ⟨277, 1, none⟩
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
    InvariantTubeRecurrenceChunks.N5.Chunk015.cells]

set_option maxRecDepth 100000 in
theorem rows_canonical :
    links.map PhysicalTubePayloadLink.row = [
      MPFIRowChunks.Chunk192.rows[191], MPFIRowChunks.Chunk192.rows[190]
    ] := by rfl

set_option maxRecDepth 100000 in
theorem indices_canonical :
    links.map PhysicalTubePayloadLink.indices = [
      MPFISource.EvaluatorMetadata.csvIndices (MPFIEvaluatorChunks.Chunk192.metadata[191]), MPFISource.EvaluatorMetadata.csvIndices (MPFIEvaluatorChunks.Chunk192.metadata[190])
    ] := by rfl

theorem count : links.length = 2 := by rfl

end BryantVerification.Generated.PhysicalTubePayloadChunks.N5.Chunk015
