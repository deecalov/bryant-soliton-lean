import BryantVerification.MPFISourceParserCore
import BryantVerification.Generated.MPFIRowChunks.Chunk000
import BryantVerification.Generated.MPFIEvaluatorChunks.Chunk000

/-!
# Kernel sample for the physical MPFI CSV handoff

This small module checks the complete first physical record end to end: all 22
literal atoms, their comma-separated rendering, exact binary64 decoding, and
both generated downstream projections.  The same generator emits all 103,016
records in bounded leaves; building every leaf is intentionally kept outside
the release gate because the projected `.olean` payload is impractically
large.  Reading/decompressing the gzip file and copying its ASCII atoms remain
external operations.
-/

namespace BryantVerification.MPFIKernel.MPFISourceKernelSample

open MPFISource MPFIEvaluator

def row0Tokens : List String :=
  ["0", "0", "0", "0", "-1", "0x1.8p+1", "0x1.81p+1", "0x0p+0",
   "0x1.a36e2eb1c432dp-14", "0", "-0x1.5a00e8697376fp-28",
   "0x1.5a0031801602fp-28", "-0x1.949d817d87846p-18",
   "0x1.990cf8af1c243p-18", "0x1.fffdcba37c0e5p-1",
   "0x1.00000149f440ap+0", "-0x1.5871389520245p-3",
   "-0x1.55541b0e3ba95p-3", "0x1.531d60bbbbec5p-3",
   "0x1.5555bfd7735fep-3", "0x1.531df6b6416b5p-3",
   "0x1.5555bf58ee736p-3"]

def row0Text : String :=
  "0,0,0,0,-1,0x1.8p+1,0x1.81p+1,0x0p+0,0x1.a36e2eb1c432dp-14,0,-0x1.5a00e8697376fp-28,0x1.5a0031801602fp-28,-0x1.949d817d87846p-18,0x1.990cf8af1c243p-18,0x1.fffdcba37c0e5p-1,0x1.00000149f440ap+0,-0x1.5871389520245p-3,-0x1.55541b0e3ba95p-3,0x1.531d60bbbbec5p-3,0x1.5555bfd7735fep-3,0x1.531df6b6416b5p-3,0x1.5555bf58ee736p-3"

def row0Record : CSVRecord :=
  ⟨⟨0, 0, 0, 4613937818241073152, 4613955410427117568, 0,
    4547007122018943789, 13706037025220015983, 4482664939265286191,
    13752104129614346310, 4528810121361474115, 4607182267305410789,
    4607182419145999370, 13818599549634216517, 13818544772285184661,
    4595133790191075013, 4595172848384292350, 4595133830450648757,
    4595172848251627318⟩, ⟨0, 0, none⟩⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem row0_parse_exact :
    parseRecordTokens row0Tokens = some row0Record := by
  rfl

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem row0_render_exact : renderRecordTokens row0Tokens = row0Text := by
  rfl

theorem row0_byte_count_exact : tokenRecordBytes row0Tokens = 321 := by
  rfl

theorem row0_raw_projection_exact :
    BryantVerification.Generated.MPFIRowChunks.Chunk000.rows.head? =
      some row0Record.rawRow := by
  rfl

theorem row0_index_projection_exact :
    (BryantVerification.Generated.MPFIEvaluatorChunks.Chunk000.metadata.map
      EvaluatorMetadata.csvIndices).head? = some row0Record.indices := by
  rfl

theorem row0_source_match :
    SourceRowsMatch [row0Tokens] [row0Record.rawRow] [row0Record.indices] := by
  exact ⟨[row0Record], by simp only [List.map_cons, List.map_nil, row0_parse_exact],
    rfl, rfl⟩

end BryantVerification.MPFIKernel.MPFISourceKernelSample
