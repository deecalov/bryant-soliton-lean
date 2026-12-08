import BryantVerification.Generated.MPFISourceChunks.Chunk035.Part00
import BryantVerification.Generated.MPFISourceChunks.Chunk035.Part01
import BryantVerification.Generated.MPFISourceChunks.Chunk035.Part02
import BryantVerification.Generated.MPFISourceChunks.Chunk035.Part03
import BryantVerification.Generated.MPFISourceChunks.Chunk035.Part04
import BryantVerification.Generated.MPFISourceChunks.Chunk035.Part05
import BryantVerification.Generated.MPFISourceChunks.Chunk035.Part06
import BryantVerification.Generated.MPFISourceChunks.Chunk035.Part07

/-! Bounded aggregation of physical-source leaves for one original 512-row
`RawRow`/evaluator chunk. -/

namespace BryantVerification.Generated.MPFISourceChunks.Chunk035

open BryantVerification.MPFIKernel.MPFISource
open BryantVerification.MPFIKernel.MPFIEvaluator

private noncomputable def p00 := Chunk035.Part00.certified
private noncomputable def p01 := Chunk035.Part01.certified
private noncomputable def p02 := Chunk035.Part02.certified
private noncomputable def p03 := Chunk035.Part03.certified
private noncomputable def p04 := Chunk035.Part04.certified
private noncomputable def p05 := Chunk035.Part05.certified
private noncomputable def p06 := Chunk035.Part06.certified
private noncomputable def p07 := Chunk035.Part07.certified

private def expectedRows := MPFIRowChunks.Chunk035.rows
private def expectedIndices : List CSVIndices :=
  MPFIEvaluatorChunks.Chunk035.metadata.map EvaluatorMetadata.csvIndices

abbrev expectedRowCount : Nat := 512
abbrev expectedBytes : Nat := 174923

noncomputable def lines : List (List String) :=
  (((p00.lines ++
  p01.lines) ++
  (p02.lines ++
  p03.lines)) ++
  ((p04.lines ++
  p05.lines) ++
  (p06.lines ++
  p07.lines)))

private noncomputable def assembledRows :
    List BryantVerification.MPFIKernel.MPFIRowFormat.RawRow :=
  (((p00.rawRows ++
  p01.rawRows) ++
  (p02.rawRows ++
  p03.rawRows)) ++
  ((p04.rawRows ++
  p05.rawRows) ++
  (p06.rawRows ++
  p07.rawRows)))

private noncomputable def assembledIndices : List CSVIndices :=
  (((p00.indices ++
  p01.indices) ++
  (p02.indices ++
  p03.indices)) ++
  ((p04.indices ++
  p05.indices) ++
  (p06.indices ++
  p07.indices)))

theorem assembledRows_eq_expected : assembledRows = expectedRows := by rfl
theorem assembledIndices_eq_expected : assembledIndices = expectedIndices := by rfl

set_option maxRecDepth 100000 in
private theorem assembled_correspondence :
    SourceRowsMatch lines assembledRows assembledIndices := by
  exact (SourceRowsMatch.append (SourceRowsMatch.append (SourceRowsMatch.append p00.matched
  p01.matched)
  (SourceRowsMatch.append p02.matched
  p03.matched))
  (SourceRowsMatch.append (SourceRowsMatch.append p04.matched
  p05.matched)
  (SourceRowsMatch.append p06.matched
  p07.matched)))

set_option maxRecDepth 100000 in
theorem correspondence :
    SourceRowsMatch lines expectedRows expectedIndices := by
  rw [← assembledRows_eq_expected, ← assembledIndices_eq_expected]
  exact assembled_correspondence

set_option maxRecDepth 100000 in
theorem byte_count : recordBytes lines = expectedBytes := by
  calc
    recordBytes lines = (((p00.expectedBytes + p01.expectedBytes) + (p02.expectedBytes + p03.expectedBytes)) + ((p04.expectedBytes + p05.expectedBytes) + (p06.expectedBytes + p07.expectedBytes))) := by
      simp only [lines, recordBytes_append, p00.byteCount_eq, p01.byteCount_eq, p02.byteCount_eq, p03.byteCount_eq, p04.byteCount_eq, p05.byteCount_eq, p06.byteCount_eq, p07.byteCount_eq]
    _ = expectedBytes := by rfl

noncomputable def certified : CertifiedSourceChunk where
  lines := lines
  rawRows := expectedRows
  indices := expectedIndices
  expectedBytes := expectedBytes
  matched := correspondence
  byteCount_eq := byte_count

end BryantVerification.Generated.MPFISourceChunks.Chunk035
