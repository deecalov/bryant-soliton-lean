import BryantVerification.MPFISourceParserCore
import BryantVerification.Generated.PhysicalTubePayloadChunks.N5.Chunk015

/-! Exact decompressed CSV-token attachment for the selected dimension-5
tube payload chunk 015.  The literal records and their source indices
are generator output.  Lean checks parsing, rendering, and payload projections;
it does not perform file I/O, gzip decompression, CRC32, or SHA-256. -/

namespace BryantVerification.Generated.SelectedPhysicalSourceChunks.N5.Chunk015

open BryantVerification.MPFIKernel
open BryantVerification.MPFIKernel.MPFISource

abbrev payloadLinks : List PhysicalTubePayloadLink := BryantVerification.Generated.PhysicalTubePayloadChunks.N5.Chunk015.links

private def line000 : List String :=
  ["29515", "2", "277", "2", "-1", "0x1.4p+2", "0x1.408p+2", "0x1.47ae147ae147bp-8", "0x1.eb851eb851eb8p-8", "0", "-0x1.1a3d4c7ba87d2p-22", "0x1.1a3a6a8eaaac1p-22", "-0x1.e8da0e6a4f1c6p-22", "0x1.ea1be5fd77694p-22", "0x1.47ac39d63fe3ap-8", "0x1.eb8530d0078dfp-8", "-0x1.d7dc5365ee50fp-15", "-0x1.89310e2220c7cp-16", "0x1.5a5aa4ade5a8p-19", "0x1.a37e9e5b1223cp-18", "0x1.1fef3cf786c12p-11", "0x1.b1b8fdf537837p-11"]
private def record000 : CSVRecord := ⟨⟨29515, 2, 0, 4617315517961601024, 4617324314054623232, 4572414629676717179, 4575296933438234296, 13731936873108637650, 4508564638168427201, 13735571635730444742, 4512221715695629972, 4572414502265683514, 4575296938294933727, 13766797921915692303, 13760910362153192572, 4523203551582640768, 4528993852994953788, 4558204620986936338, 4560769352383821879⟩, ⟨277, 2, none⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse000 :
    parseRecordTokens line000 = some record000 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render000 :
    renderRecordTokens line000 = "29515,2,277,2,-1,0x1.4p+2,0x1.408p+2,0x1.47ae147ae147bp-8,0x1.eb851eb851eb8p-8,0,-0x1.1a3d4c7ba87d2p-22,0x1.1a3a6a8eaaac1p-22,-0x1.e8da0e6a4f1c6p-22,0x1.ea1be5fd77694p-22,0x1.47ac39d63fe3ap-8,0x1.eb8530d0078dfp-8,-0x1.d7dc5365ee50fp-15,-0x1.89310e2220c7cp-16,0x1.5a5aa4ade5a8p-19,0x1.a37e9e5b1223cp-18,0x1.1fef3cf786c12p-11,0x1.b1b8fdf537837p-11" := by
  rfl
private def line001 : List String :=
  ["29514", "2", "277", "1", "-1", "0x1.4p+2", "0x1.408p+2", "0x1.47ae147ae147ap-9", "0x1.47ae147ae147bp-8", "0", "-0x1.1392db5a0b716p-22", "0x1.13906e704a735p-22", "-0x1.e818ab6e1fa68p-22", "0x1.e958d67edb4ddp-22", "0x1.47ac924bd8ef1p-9", "0x1.47ae265715316p-8", "-0x1.a36ea63153fcbp-16", "-0x1.3a8c09b77d47p-18", "0x1.12bf6cb185bf5p-21", "0x1.74f3edb5aa525p-19", "0x1.2047a67bf6184p-12", "0x1.21e852348cb72p-11"]
private def record001 : CSVRecord := ⟨⟨29514, 2, 0, 4617315517961601024, 4617324314054623232, 4567911030049346682, 4572414629676717179, 13731819607312873238, 4508447403783006005, 13735558346300324456, 4512208311238374621, 4567910926383943409, 4572414634471019286, 13761371991696555979, 13750519632487765104, 4512936640571268085, 4523671482103670053, 4553707096998109572, 4558239330023820146⟩, ⟨277, 1, none⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse001 :
    parseRecordTokens line001 = some record001 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render001 :
    renderRecordTokens line001 = "29514,2,277,1,-1,0x1.4p+2,0x1.408p+2,0x1.47ae147ae147ap-9,0x1.47ae147ae147bp-8,0,-0x1.1392db5a0b716p-22,0x1.13906e704a735p-22,-0x1.e818ab6e1fa68p-22,0x1.e958d67edb4ddp-22,0x1.47ac924bd8ef1p-9,0x1.47ae265715316p-8,-0x1.a36ea63153fcbp-16,-0x1.3a8c09b77d47p-18,0x1.12bf6cb185bf5p-21,0x1.74f3edb5aa525p-19,0x1.2047a67bf6184p-12,0x1.21e852348cb72p-11" := by
  rfl

set_option maxRecDepth 100000 in
def lines : List (List String) := [
  line000,
  line001
]

set_option maxRecDepth 100000 in
private def records : List CSVRecord := [
  record000,
  record001
]

set_option maxRecDepth 100000 in
def renderedLines : List String := [
  "29515,2,277,2,-1,0x1.4p+2,0x1.408p+2,0x1.47ae147ae147bp-8,0x1.eb851eb851eb8p-8,0,-0x1.1a3d4c7ba87d2p-22,0x1.1a3a6a8eaaac1p-22,-0x1.e8da0e6a4f1c6p-22,0x1.ea1be5fd77694p-22,0x1.47ac39d63fe3ap-8,0x1.eb8530d0078dfp-8,-0x1.d7dc5365ee50fp-15,-0x1.89310e2220c7cp-16,0x1.5a5aa4ade5a8p-19,0x1.a37e9e5b1223cp-18,0x1.1fef3cf786c12p-11,0x1.b1b8fdf537837p-11",
  "29514,2,277,1,-1,0x1.4p+2,0x1.408p+2,0x1.47ae147ae147ap-9,0x1.47ae147ae147bp-8,0,-0x1.1392db5a0b716p-22,0x1.13906e704a735p-22,-0x1.e818ab6e1fa68p-22,0x1.e958d67edb4ddp-22,0x1.47ac924bd8ef1p-9,0x1.47ae265715316p-8,-0x1.a36ea63153fcbp-16,-0x1.3a8c09b77d47p-18,0x1.12bf6cb185bf5p-21,0x1.74f3edb5aa525p-19,0x1.2047a67bf6184p-12,0x1.21e852348cb72p-11"
]

def sourceIndices : List Nat := [98495, 98494]

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem parsed_exact :
    lines.map parseRecordTokens = records.map (fun record => some record) := by
  simp only [lines, records, List.map_cons, List.map_nil, parse000, parse001]

set_option maxRecDepth 100000 in
theorem rendered_exact :
    lines.map renderRecordTokens = renderedLines := by
  simp only [lines, renderedLines, List.map_cons, List.map_nil,
    render000, render001]

set_option maxRecDepth 100000 in
theorem raw_rows_canonical :
    records.map CSVRecord.rawRow =
      payloadLinks.map PhysicalTubePayloadLink.row := by
  rfl

set_option maxRecDepth 100000 in
theorem csv_indices_canonical :
    records.map CSVRecord.indices =
      payloadLinks.map PhysicalTubePayloadLink.indices := by
  rfl

set_option maxRecDepth 100000 in
theorem source_indices_canonical :
    payloadLinks.map PhysicalTubePayloadLink.sourceIndex = sourceIndices := by
  rfl

theorem correspondence :
    SourceRowsMatch lines
      (payloadLinks.map PhysicalTubePayloadLink.row)
      (payloadLinks.map PhysicalTubePayloadLink.indices) := by
  exact ⟨records, parsed_exact, raw_rows_canonical, csv_indices_canonical⟩

set_option maxRecDepth 100000 in
theorem exact_parse_render_projections :
    SourceRowsMatch lines
        (payloadLinks.map PhysicalTubePayloadLink.row)
        (payloadLinks.map PhysicalTubePayloadLink.indices) ∧
      lines.map renderRecordTokens = renderedLines ∧
      payloadLinks.map PhysicalTubePayloadLink.sourceIndex = sourceIndices := by
  exact ⟨correspondence, rendered_exact, source_indices_canonical⟩

theorem link_count : payloadLinks.length = 2 := by
  rfl

set_option maxRecDepth 100000 in
theorem byte_count : recordBytes lines = 692 := by
  rfl

end BryantVerification.Generated.SelectedPhysicalSourceChunks.N5.Chunk015
