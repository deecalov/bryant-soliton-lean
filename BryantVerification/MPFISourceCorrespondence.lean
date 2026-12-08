import BryantVerification.Generated.MPFISourceChunks
import BryantVerification.ConcreteMPFIRows
import BryantVerification.ConcreteMPFIEvaluatorRows

/-!
# Physical MPFI CSV transcript to generated Lean rows

Building this target checks `physical_source_correspondence` for the complete
decompressed ASCII transcript in 202 generated modules. The parser reads all
22 columns and the theorem identifies them with the exact `ConcreteRows.rows`
and `ConcreteEvaluatorRows.metadata` used downstream.

The remaining external boundary is intentionally explicit: obtaining the
decompressed bytes from `external/mpfi_box_certificate.csv.gz`, computing
SHA-256/CRC32 and copying those bytes into Lean string literals are performed
by `scripts/generate_lean_mpfi_source_correspondence.py`.  The kernel checks
the transcript, not the filesystem, gzip/DEFLATE implementation, or SHA-256
implementation.
-/

namespace BryantVerification.MPFIKernel.MPFISourceCorrespondence

open MPFISource MPFIEvaluator

open BryantVerification.Generated

set_option maxRecDepth 100000

/-- Reassociation of the source chunks gives the certified raw-row order. -/
theorem generatedRawRows_eq_concrete :
    MPFISourceChunks.generatedRawRows = ConcreteRows.rows :=
  MPFISourceChunks.generatedRawRows_eq_chunk_order

/-- Mapping the canonical evaluator metadata gives the parsed index list. -/
theorem generatedIndices_eq_concrete :
    MPFISourceChunks.generatedIndices =
      ConcreteEvaluatorRows.metadata.map EvaluatorMetadata.csvIndices :=
  MPFISourceChunks.generatedIndices_eq_metadata

/-- Every one of the 103,016 literal physical CSV records parses to the exact
generated `RawRow` and evaluator indices at the same position. -/
theorem physical_source_correspondence :
    SourceRowsMatch MPFISourceChunks.sourceLines ConcreteRows.rows
      (ConcreteEvaluatorRows.metadata.map EvaluatorMetadata.csvIndices) := by
  rw [← generatedRawRows_eq_concrete, ← generatedIndices_eq_concrete]
  exact MPFISourceChunks.full_correspondence

/-- No physical record was dropped while forming the Lean transcript. -/
theorem physical_source_line_count :
    MPFISourceChunks.sourceLines.length = kernelManifest.partition.rows := by
  exact physical_source_correspondence.lengths.1.trans ConcreteRows.row_count

/-- The compressed digest literal is tied to the already published kernel
manifest.  Computing that digest from filesystem bytes remains external. -/
theorem compressed_sha256_eq_kernelManifest :
    MPFISourceChunks.gzipSHA256 = kernelManifest.hashes.certificate := by
  rfl

/-- Exact gzip envelope and decompressed transcript metadata copied by the
generator after its external SHA-256/CRC32/ISIZE checks. -/
theorem gzip_transcript_metadata_exact :
    MPFISourceChunks.gzipHeaderBytes = [31, 139, 8, 0, 0, 0, 0, 0, 0, 3] ∧
    MPFISourceChunks.gzipTrailerBytes = [33, 0, 188, 35, 101, 243, 23, 2] ∧
    MPFISourceChunks.compressedBytes = 12966744 ∧
    MPFISourceChunks.uncompressedBytes = 35124069 ∧
    MPFISourceChunks.gzipCRC32 = 599523361 ∧
    MPFISourceChunks.gzipISize = 35124069 ∧
    MPFISourceChunks.uncompressedSHA256 =
      "c1bcb578a790679621a70561cc0ed3b1eeedd2df368912a4d4d493665b58331e" := by
  decide

/-- Header, one LF after it and every kernel-audited record plus its LF account
for the exact decompressed byte size.  Successful parsing restricts record
characters to the ASCII source grammar. -/
theorem decompressed_transcript_byte_count :
    MPFISourceChunks.header.length + 1 + MPFISourceChunks.chunkByteCounts.sum =
      MPFISourceChunks.uncompressedBytes :=
  MPFISourceChunks.transcript_byte_count_exact

/-- The header and token records have the recorded decompressed byte count. -/
theorem physical_source_byte_count :
    MPFISourceChunks.header.length + 1 + recordBytes MPFISourceChunks.sourceLines =
      MPFISourceChunks.uncompressedBytes := by
  rw [MPFISourceChunks.source_record_bytes]
  exact decompressed_transcript_byte_count

end BryantVerification.MPFIKernel.MPFISourceCorrespondence
