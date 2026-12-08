import BryantVerification.MPFISourceParserCore
import BryantVerification.Generated.PhysicalTubePayloadChunks.N3.Chunk033

/-! Exact decompressed CSV-token attachment for the selected dimension-3
tube payload chunk 033.  The literal records and their source indices
are generator output.  Lean checks parsing, rendering, and payload projections;
it does not perform file I/O, gzip decompression, CRC32, or SHA-256. -/

namespace BryantVerification.Generated.SelectedPhysicalSourceChunks.N3.Chunk033

open BryantVerification.MPFIKernel
open BryantVerification.MPFIKernel.MPFISource

abbrev payloadLinks : List PhysicalTubePayloadLink := BryantVerification.Generated.PhysicalTubePayloadChunks.N3.Chunk033.links

private def line000 : List String :=
  ["20403", "2", "0", "4", "-1", "0x1.8p+1", "0x1.81p+1", "0x1.47ae147ae147bp-7", "0x1.999999999999ap-7", "0", "-0x1.a1d03d1f07p-13", "0x1.a046a671bb2a5p-13", "-0x1.1eca8e16600e4p-16", "0x1.1fe16bf8d88ebp-16", "0x1.4e5b691639a4fp-7", "0x1.a48db55e64381p-7", "-0x1.59e3cad25536fp-13", "-0x1.adb0e59b7e035p-14", "0x1.a4eea8d8de9bep-14", "0x1.59f61e23619f3p-13", "0x1.3eaf7d5b8fd3ap-7", "0x1.946800648a6d5p-7"]
private def record000 : CSVRecord := ⟨⟨20403, 2, 0, 4613937818241073152, 4613955410427117568, 4576918229304087675, 4578359381184846234, 13774854312510386176, 4551455228454220453, 13759038546673795300, 4535685673395259627, 4577035693601299023, 4578552078051722113, 13773589018822660975, 13770559665319960629, 4547033543088138686, 4550218241283594739, 4576759996502048058, 4578268011874002645⟩, ⟨0, 4, none⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse000 :
    parseRecordTokens line000 = some record000 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render000 :
    renderRecordTokens line000 = "20403,2,0,4,-1,0x1.8p+1,0x1.81p+1,0x1.47ae147ae147bp-7,0x1.999999999999ap-7,0,-0x1.a1d03d1f07p-13,0x1.a046a671bb2a5p-13,-0x1.1eca8e16600e4p-16,0x1.1fe16bf8d88ebp-16,0x1.4e5b691639a4fp-7,0x1.a48db55e64381p-7,-0x1.59e3cad25536fp-13,-0x1.adb0e59b7e035p-14,0x1.a4eea8d8de9bep-14,0x1.59f61e23619f3p-13,0x1.3eaf7d5b8fd3ap-7,0x1.946800648a6d5p-7" := by
  rfl
private def line001 : List String :=
  ["20402", "2", "0", "3", "-1", "0x1.8p+1", "0x1.81p+1", "0x1.eb851eb851eb8p-8", "0x1.47ae147ae147bp-7", "0", "-0x1.5d85d9577c4dep-13", "0x1.5c3e8fa6ef42dp-13", "-0x1.13fd5437766e3p-16", "0x1.152797d0d4d29p-16", "0x1.f2d264d2b7655p-8", "0x1.4e97aa867e3c7p-7", "-0x1.b5b6cdf7e1d9bp-14", "-0x1.d7f2bad4b23e2p-15", "0x1.cd60411690af2p-15", "0x1.b5d8ea915b836p-14", "0x1.def683e7f53f1p-8", "0x1.446566b71e00ep-7"]
private def record001 : CSVRecord := ⟨⟨20402, 2, 0, 4613937818241073152, 4613955410427117568, 4575296933438234296, 4576918229304087675, 13773652931833742558, 4550258403929158701, 13758848521786058467, 4535496981481344297, 4575425388958414421, 4577039834335929287, 13770700808779603355, 13766799461509178338, 4543241437070297842, 4547331116064159798, 4575076027482461169, 4576860458299023374⟩, ⟨0, 3, none⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse001 :
    parseRecordTokens line001 = some record001 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render001 :
    renderRecordTokens line001 = "20402,2,0,3,-1,0x1.8p+1,0x1.81p+1,0x1.eb851eb851eb8p-8,0x1.47ae147ae147bp-7,0,-0x1.5d85d9577c4dep-13,0x1.5c3e8fa6ef42dp-13,-0x1.13fd5437766e3p-16,0x1.152797d0d4d29p-16,0x1.f2d264d2b7655p-8,0x1.4e97aa867e3c7p-7,-0x1.b5b6cdf7e1d9bp-14,-0x1.d7f2bad4b23e2p-15,0x1.cd60411690af2p-15,0x1.b5d8ea915b836p-14,0x1.def683e7f53f1p-8,0x1.446566b71e00ep-7" := by
  rfl
private def line002 : List String :=
  ["20401", "2", "0", "2", "-1", "0x1.8p+1", "0x1.81p+1", "0x1.47ae147ae147bp-8", "0x1.eb851eb851eb8p-8", "0", "-0x1.28f7e46cff6b9p-13", "0x1.27e6a980216d9p-13", "-0x1.0a92c4d8e27d4p-16", "0x1.0bcc28f3f735fp-16", "0x1.4ac054f0aa39ap-8", "0x1.f3314e16a8cdep-8", "-0x1.e70f0236fa4e8p-15", "-0x1.8faeb6d03921dp-16", "0x1.84c992a4e2799p-16", "0x1.e74e914f35482p-15", "0x1.3fb5ae23d78d4p-8", "0x1.e7e5de0e844dap-8"]
private def record002 : CSVRecord := ⟨⟨20401, 2, 0, 4613937818241073152, 4613955410427117568, 4572414629676717179, 4575296933438234296, 13772728382969083577, 4549337569879529177, 13758682869361682388, 4535332368575066975, 4572468660488807322, 4575431911205932254, 13767065287607166184, 13761024550483759645, 4537460845299247001, 4543697618491102338, 4572274414472493268, 4575233213125379290⟩, ⟨0, 2, none⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse002 :
    parseRecordTokens line002 = some record002 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render002 :
    renderRecordTokens line002 = "20401,2,0,2,-1,0x1.8p+1,0x1.81p+1,0x1.47ae147ae147bp-8,0x1.eb851eb851eb8p-8,0,-0x1.28f7e46cff6b9p-13,0x1.27e6a980216d9p-13,-0x1.0a92c4d8e27d4p-16,0x1.0bcc28f3f735fp-16,0x1.4ac054f0aa39ap-8,0x1.f3314e16a8cdep-8,-0x1.e70f0236fa4e8p-15,-0x1.8faeb6d03921dp-16,0x1.84c992a4e2799p-16,0x1.e74e914f35482p-15,0x1.3fb5ae23d78d4p-8,0x1.e7e5de0e844dap-8" := by
  rfl
private def line003 : List String :=
  ["20400", "2", "0", "1", "-1", "0x1.8p+1", "0x1.81p+1", "0x1.47ae147ae147ap-9", "0x1.47ae147ae147bp-8", "0", "-0x1.fedf46e9e2e64p-14", "0x1.fd10322756001p-14", "-0x1.0247767682e37p-16", "0x1.038c53b93d6d8p-16", "0x1.48dbafb0aec2fp-9", "0x1.4b0c386f2effcp-8", "-0x1.ac78b44668e25p-16", "-0x1.3a2e9bc4d3335p-18", "0x1.298733d36990bp-18", "0x1.acef3843ed86ap-16", "0x1.3f3fedaf2029fp-9", "0x1.4625015a58b87p-8"]
private def record003 : CSVRecord := ⟨⟨20400, 2, 0, 4613937818241073152, 4613955410427117568, 4567911030049346682, 4572414629676717179, 13771987819605929572, 4548583960060715009, 13758536956871454263, 4535187244521346776, 4567931756275756079, 4572473875517075452, 13761531012345925157, 13750513212062511925, 4526848196176419083, 4538167119820281962, 4567762723004351135, 4572387617787972487⟩, ⟨0, 1, none⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem parse003 :
    parseRecordTokens line003 = some record003 := by
  rfl

set_option maxRecDepth 100000 in
private theorem render003 :
    renderRecordTokens line003 = "20400,2,0,1,-1,0x1.8p+1,0x1.81p+1,0x1.47ae147ae147ap-9,0x1.47ae147ae147bp-8,0,-0x1.fedf46e9e2e64p-14,0x1.fd10322756001p-14,-0x1.0247767682e37p-16,0x1.038c53b93d6d8p-16,0x1.48dbafb0aec2fp-9,0x1.4b0c386f2effcp-8,-0x1.ac78b44668e25p-16,-0x1.3a2e9bc4d3335p-18,0x1.298733d36990bp-18,0x1.acef3843ed86ap-16,0x1.3f3fedaf2029fp-9,0x1.4625015a58b87p-8" := by
  rfl

set_option maxRecDepth 100000 in
def lines : List (List String) := [
  line000,
  line001,
  line002,
  line003
]

set_option maxRecDepth 100000 in
private def records : List CSVRecord := [
  record000,
  record001,
  record002,
  record003
]

set_option maxRecDepth 100000 in
def renderedLines : List String := [
  "20403,2,0,4,-1,0x1.8p+1,0x1.81p+1,0x1.47ae147ae147bp-7,0x1.999999999999ap-7,0,-0x1.a1d03d1f07p-13,0x1.a046a671bb2a5p-13,-0x1.1eca8e16600e4p-16,0x1.1fe16bf8d88ebp-16,0x1.4e5b691639a4fp-7,0x1.a48db55e64381p-7,-0x1.59e3cad25536fp-13,-0x1.adb0e59b7e035p-14,0x1.a4eea8d8de9bep-14,0x1.59f61e23619f3p-13,0x1.3eaf7d5b8fd3ap-7,0x1.946800648a6d5p-7",
  "20402,2,0,3,-1,0x1.8p+1,0x1.81p+1,0x1.eb851eb851eb8p-8,0x1.47ae147ae147bp-7,0,-0x1.5d85d9577c4dep-13,0x1.5c3e8fa6ef42dp-13,-0x1.13fd5437766e3p-16,0x1.152797d0d4d29p-16,0x1.f2d264d2b7655p-8,0x1.4e97aa867e3c7p-7,-0x1.b5b6cdf7e1d9bp-14,-0x1.d7f2bad4b23e2p-15,0x1.cd60411690af2p-15,0x1.b5d8ea915b836p-14,0x1.def683e7f53f1p-8,0x1.446566b71e00ep-7",
  "20401,2,0,2,-1,0x1.8p+1,0x1.81p+1,0x1.47ae147ae147bp-8,0x1.eb851eb851eb8p-8,0,-0x1.28f7e46cff6b9p-13,0x1.27e6a980216d9p-13,-0x1.0a92c4d8e27d4p-16,0x1.0bcc28f3f735fp-16,0x1.4ac054f0aa39ap-8,0x1.f3314e16a8cdep-8,-0x1.e70f0236fa4e8p-15,-0x1.8faeb6d03921dp-16,0x1.84c992a4e2799p-16,0x1.e74e914f35482p-15,0x1.3fb5ae23d78d4p-8,0x1.e7e5de0e844dap-8",
  "20400,2,0,1,-1,0x1.8p+1,0x1.81p+1,0x1.47ae147ae147ap-9,0x1.47ae147ae147bp-8,0,-0x1.fedf46e9e2e64p-14,0x1.fd10322756001p-14,-0x1.0247767682e37p-16,0x1.038c53b93d6d8p-16,0x1.48dbafb0aec2fp-9,0x1.4b0c386f2effcp-8,-0x1.ac78b44668e25p-16,-0x1.3a2e9bc4d3335p-18,0x1.298733d36990bp-18,0x1.acef3843ed86ap-16,0x1.3f3fedaf2029fp-9,0x1.4625015a58b87p-8"
]

def sourceIndices : List Nat := [89243, 89242, 89241, 89240]

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem parsed_exact :
    lines.map parseRecordTokens = records.map (fun record => some record) := by
  simp only [lines, records, List.map_cons, List.map_nil, parse000, parse001, parse002, parse003]

set_option maxRecDepth 100000 in
theorem rendered_exact :
    lines.map renderRecordTokens = renderedLines := by
  simp only [lines, renderedLines, List.map_cons, List.map_nil,
    render000, render001, render002, render003]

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

theorem link_count : payloadLinks.length = 4 := by
  rfl

set_option maxRecDepth 100000 in
theorem byte_count : recordBytes lines = 1365 := by
  rfl

end BryantVerification.Generated.SelectedPhysicalSourceChunks.N3.Chunk033
