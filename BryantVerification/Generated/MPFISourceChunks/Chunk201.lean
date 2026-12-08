import BryantVerification.Generated.MPFISourceChunks.Chunk201.Part00
import BryantVerification.Generated.MPFISourceChunks.Chunk201.Part01

/-! Bounded aggregation of physical-source leaves for one original 512-row
`RawRow`/evaluator chunk. -/

namespace BryantVerification.Generated.MPFISourceChunks.Chunk201

open BryantVerification.MPFIKernel.MPFISource
open BryantVerification.MPFIKernel.MPFIEvaluator

private noncomputable def p00 := Chunk201.Part00.certified
private noncomputable def p01 := Chunk201.Part01.certified

private def expectedRows := MPFIRowChunks.Chunk201.rows
private def expectedIndices : List CSVIndices :=
  MPFIEvaluatorChunks.Chunk201.metadata.map EvaluatorMetadata.csvIndices

abbrev expectedRowCount : Nat := 104
abbrev expectedBytes : Nat := 35772

noncomputable def lines : List (List String) :=
  (p00.lines ++
  p01.lines)

private noncomputable def assembledRows :
    List BryantVerification.MPFIKernel.MPFIRowFormat.RawRow :=
  (p00.rawRows ++
  p01.rawRows)

private noncomputable def assembledIndices : List CSVIndices :=
  (p00.indices ++
  p01.indices)

theorem assembledRows_eq_expected : assembledRows = expectedRows := by rfl
theorem assembledIndices_eq_expected : assembledIndices = expectedIndices := by rfl

set_option maxRecDepth 100000 in
private theorem assembled_correspondence :
    SourceRowsMatch lines assembledRows assembledIndices := by
  exact (SourceRowsMatch.append p00.matched
  p01.matched)

set_option maxRecDepth 100000 in
theorem correspondence :
    SourceRowsMatch lines expectedRows expectedIndices := by
  rw [← assembledRows_eq_expected, ← assembledIndices_eq_expected]
  exact assembled_correspondence

set_option maxRecDepth 100000 in
theorem byte_count : recordBytes lines = expectedBytes := by
  calc
    recordBytes lines = (p00.expectedBytes + p01.expectedBytes) := by
      simp only [lines, recordBytes_append, p00.byteCount_eq, p01.byteCount_eq]
    _ = expectedBytes := by rfl

noncomputable def certified : CertifiedSourceChunk where
  lines := lines
  rawRows := expectedRows
  indices := expectedIndices
  expectedBytes := expectedBytes
  matched := correspondence
  byteCount_eq := byte_count

end BryantVerification.Generated.MPFISourceChunks.Chunk201
