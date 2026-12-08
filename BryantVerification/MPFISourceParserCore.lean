import BryantVerification.MPFIEvaluatorChunkCore

/-!
# Transparent parser for the physical MPFI CSV transcript

This module deliberately implements the small source language used by
`external/mpfi_box_certificate.csv.gz` without `Float`, `native_decide`,
native-reduction bypasses, `unsafe`, or an opaque runtime parser.  Generated source
chunks contain the literal ASCII records from the decompressed CSV.  Kernel
reduction parses all 22 columns and compares their exact projections with the
already audited `RawRow` and evaluator-index chunks.

Gzip decompression and reading bytes from the external file cannot be a
kernel theorem.  They are isolated in the generator; the declarations below
start at the literal decompressed ASCII transcript embedded in Lean source.
-/

namespace BryantVerification.MPFIKernel.MPFISource

open MPFIRowFormat MPFIEvaluator

/-- Exact physical header, including every column retained by either generated
Lean transcript. -/
def expectedHeader : String :=
  "root_id,chart,n_index,coord_index,coord_index_2,n_lo,n_hi,coord_lo,coord_hi,depth,res_lo,res_hi,invariant_lo,invariant_hi,h_lo,h_hi,hp_lo,hp_hi,k_rad_lo,k_rad_hi,k_orb_lo,k_orb_hi"

/-- The three CSV columns retained by the evaluator transcript. -/
structure CSVIndices where
  nIndex : Nat
  coordinateIndex : Nat
  coordinateIndex2 : Option Nat
  deriving DecidableEq, Repr

/-- All 22 CSV columns, factored as the existing 19-field `RawRow` projection
and the three evaluator indices. -/
structure CSVRecord where
  rawRow : RawRow
  indices : CSVIndices
  deriving DecidableEq, Repr

/-- Projection of the existing evaluator metadata back to its physical CSV
index columns. -/
abbrev EvaluatorMetadata.csvIndices (metadata : EvaluatorMetadata) : CSVIndices :=
  ⟨metadata.nIndex, metadata.coordinateIndex, metadata.coordinateIndex2⟩

private def decimalDigit? : Char → Option Nat
  | '0' => some 0
  | '1' => some 1
  | '2' => some 2
  | '3' => some 3
  | '4' => some 4
  | '5' => some 5
  | '6' => some 6
  | '7' => some 7
  | '8' => some 8
  | '9' => some 9
  | _ => none

private def hexDigit? : Char → Option Nat
  | '0' => some 0
  | '1' => some 1
  | '2' => some 2
  | '3' => some 3
  | '4' => some 4
  | '5' => some 5
  | '6' => some 6
  | '7' => some 7
  | '8' => some 8
  | '9' => some 9
  | 'a' => some 10
  | 'b' => some 11
  | 'c' => some 12
  | 'd' => some 13
  | 'e' => some 14
  | 'f' => some 15
  | _ => none

private def parseDecimalAux : List Char → Nat → Option Nat
  | [], value => some value
  | char :: rest, value =>
      match decimalDigit? char with
      | none => none
      | some digit => parseDecimalAux rest (10 * value + digit)

/-- Canonical unsigned decimal: no sign, no empty token and no leading zero
unless the token is exactly `0`. -/
def parseCanonicalNat : List Char → Option Nat
  | [] => none
  | ['0'] => some 0
  | '0' :: _ => none
  | chars => parseDecimalAux chars 0

/-- The only negative integer in the schema is the `-1` sentinel used for a
missing secondary coordinate index. -/
def parseOptionalIndex : List Char → Option (Option Nat)
  | ['-', '1'] => some none
  | chars => return some (← parseCanonicalNat chars)

private def splitCommaAux :
    List Char → List Char → List (List Char) → List (List Char)
  | [], currentRev, fieldsRev =>
      (currentRev.reverse :: fieldsRev).reverse
  | ',' :: rest, currentRev, fieldsRev =>
      splitCommaAux rest [] (currentRev.reverse :: fieldsRev)
  | char :: rest, currentRev, fieldsRev =>
      splitCommaAux rest (char :: currentRev) fieldsRev

/-- Split an already materialized ASCII character line.  Generated source
certificates use this entry point so the kernel never has to unfold UTF-8
decoding for a several-hundred-byte `String` literal. -/
def splitCommaChars (chars : List Char) : List (List Char) :=
  splitCommaAux chars [] []

/-- RFC-4180 quoting is intentionally absent: the physical certificate
schema consists only of unquoted ASCII atoms separated by commas. -/
def splitComma (line : String) : List (List Char) :=
  splitCommaChars line.toList

private def splitExponentAux :
    List Char → List Char → Option (List Char × List Char)
  | [], _ => none
  | 'p' :: rest, mantissaRev => some (mantissaRev.reverse, rest)
  | char :: rest, mantissaRev =>
      splitExponentAux rest (char :: mantissaRev)

private def splitExponent (chars : List Char) : Option (List Char × List Char) :=
  splitExponentAux chars []

private def parseHexDigitsAux :
    List Char → Nat → Nat → Option (Nat × Nat)
  | [], value, count => some (value, count)
  | char :: rest, value, count =>
      match hexDigit? char with
      | none => none
      | some digit => parseHexDigitsAux rest (16 * value + digit) (count + 1)

/-- Decode the fraction of a normalized binary64 hexadecimal literal.  The
source format prints between one and thirteen nybbles; missing trailing
nybbles are zero. -/
private def parseNormalMantissa : List Char → Option Nat
  | ['0', 'x', '1'] => some 0
  | '0' :: 'x' :: '1' :: '.' :: fraction => do
      if fraction.isEmpty then none
      else
        let (value, count) ← parseHexDigitsAux fraction 0 0
        if count ≤ 13 then
          some (value * 16 ^ (13 - count))
        else none
  | _ => none

/-- Convert the signed unbiased exponent to the eleven normal binary64
exponent bits.  Subnormal source literals are not part of the certificate
grammar and are rejected. -/
private def parseExponentBits : List Char → Option Nat
  | '+' :: digits => do
      let exponent ← parseCanonicalNat digits
      if exponent ≤ 1023 then some (1023 + exponent) else none
  | '-' :: digits => do
      let exponent ← parseCanonicalNat digits
      if exponent ≤ 1022 then some (1023 - exponent) else none
  | _ => none

/-- Exact textual decoding of the normalized lowercase finite hexadecimal
binary64 grammar used by the C++ exporter.  No floating-point operation or
rounding implementation occurs here. -/
def parseBinary64Bits (token : List Char) : Option Nat :=
  let (negative, body) :=
    match token with
    | '-' :: rest => (true, rest)
    | _ => (false, token)
  if body == ['0', 'x', '0', 'p', '+', '0'] then
    if negative then none else some 0
  else do
    let (mantissa, exponent) ← splitExponent body
    let fractionBits ← parseNormalMantissa mantissa
    let exponentBits ← parseExponentBits exponent
    let signBits : Nat := if negative then 2 ^ 63 else 0
    some (signBits + exponentBits * 2 ^ 52 + fractionBits)

/-- Parse the exact 22 fields of one physical record.  This is separated from
line splitting so generated certificates can reduce the short field literals
independently instead of forcing the kernel to decode one 300-byte `String` at
once. -/
def parseRecordFields : List (List Char) → Option CSVRecord
  | [rootIdText, chartText, nIndexText, coordinateIndexText,
      coordinateIndex2Text, nLowerText, nUpperText,
      coordinateLowerText, coordinateUpperText, depthText,
      residualLowerText, residualUpperText,
      invariantLowerText, invariantUpperText, hLowerText, hUpperText,
      hXiLowerText, hXiUpperText, kRadLowerText, kRadUpperText,
      kOrbLowerText, kOrbUpperText] => do
      let rootId ← parseCanonicalNat rootIdText
      let chart ← parseCanonicalNat chartText
      let nIndex ← parseCanonicalNat nIndexText
      let coordinateIndex ← parseCanonicalNat coordinateIndexText
      let coordinateIndex2 ← parseOptionalIndex coordinateIndex2Text
      let nLowerBits ← parseBinary64Bits nLowerText
      let nUpperBits ← parseBinary64Bits nUpperText
      let coordinateLowerBits ← parseBinary64Bits coordinateLowerText
      let coordinateUpperBits ← parseBinary64Bits coordinateUpperText
      let depth ← parseCanonicalNat depthText
      let residualLowerBits ← parseBinary64Bits residualLowerText
      let residualUpperBits ← parseBinary64Bits residualUpperText
      let invariantLowerBits ← parseBinary64Bits invariantLowerText
      let invariantUpperBits ← parseBinary64Bits invariantUpperText
      let hLowerBits ← parseBinary64Bits hLowerText
      let hUpperBits ← parseBinary64Bits hUpperText
      let hXiLowerBits ← parseBinary64Bits hXiLowerText
      let hXiUpperBits ← parseBinary64Bits hXiUpperText
      let kRadLowerBits ← parseBinary64Bits kRadLowerText
      let kRadUpperBits ← parseBinary64Bits kRadUpperText
      let kOrbLowerBits ← parseBinary64Bits kOrbLowerText
      let kOrbUpperBits ← parseBinary64Bits kOrbUpperText
      some {
        rawRow := {
          rootId := rootId
          chart := chart
          depth := depth
          nLowerBits := nLowerBits
          nUpperBits := nUpperBits
          coordinateLowerBits := coordinateLowerBits
          coordinateUpperBits := coordinateUpperBits
          residualLowerBits := residualLowerBits
          residualUpperBits := residualUpperBits
          invariantLowerBits := invariantLowerBits
          invariantUpperBits := invariantUpperBits
          hLowerBits := hLowerBits
          hUpperBits := hUpperBits
          hXiLowerBits := hXiLowerBits
          hXiUpperBits := hXiUpperBits
          kRadLowerBits := kRadLowerBits
          kRadUpperBits := kRadUpperBits
          kOrbLowerBits := kOrbLowerBits
          kOrbUpperBits := kOrbUpperBits
        }
        indices := ⟨nIndex, coordinateIndex, coordinateIndex2⟩
      }
  | _ => none

/-- Parse one exact 22-column physical record from its rendered CSV line. -/
def parseRecord (line : String) : Option CSVRecord :=
  parseRecordFields (splitComma line)

/-- Parse one exact physical record from literal ASCII characters. -/
def parseRecordChars (line : List Char) : Option CSVRecord :=
  parseRecordFields (splitCommaChars line)

/-- Parse the 22 compact literal ASCII atoms of one CSV record.  Keeping atoms
as `String`s makes the serialized proof payload small, while each atom is
still transparently decoded and checked by the kernel. -/
def parseRecordTokens (fields : List String) : Option CSVRecord :=
  parseRecordFields (fields.map String.toList)

/-- Deterministic rendering of the literal atoms, including all 21 physical
commas.  This exposes the exact decompressed record text without asking the
kernel to split one long UTF-8 string during every row proof. -/
def renderRecordTokens (fields : List String) : String :=
  String.intercalate "," fields

/-- Transparent list traversal used independently by every generated chunk. -/
def parseRecords : List String → Option (List CSVRecord)
  | [] => some []
  | line :: rest => do
      let record ← parseRecord line
      let records ← parseRecords rest
      some (record :: records)

/-- ASCII bytes occupied by literal token records when every line has its
physical LF terminator. -/
def tokenRecordBytes (fields : List String) : Nat :=
  (fields.map String.utf8ByteSize).sum + (fields.length - 1) + 1

/-- Exact decompressed byte count of literal token records, including their 21
commas and one LF after every row. -/
def recordBytes (lines : List (List String)) : Nat :=
  (lines.map tokenRecordBytes).sum

theorem recordBytes_append (left right : List (List String)) :
    recordBytes (left ++ right) = recordBytes left + recordBytes right := by
  simp [recordBytes]

/-- One literal physical record parses to exactly the already generated row
and evaluator-index objects. -/
def sourceRowAuditB (line : List String) (rawRow : RawRow)
    (indices : CSVIndices) : Bool :=
  match parseRecordTokens line with
  | none => false
  | some record => decide (record = ⟨rawRow, indices⟩)

theorem sourceRowAuditB_eq_true (line : List String) (rawRow : RawRow)
    (indices : CSVIndices) :
    sourceRowAuditB line rawRow indices = true ↔
      parseRecordTokens line = some ⟨rawRow, indices⟩ := by
  unfold sourceRowAuditB
  cases hrecord : parseRecordTokens line <;> simp_all

/-- Compact rowwise correspondence.  The existential witness is the exact
parsed transcript; the three equalities state, respectively, successful
parsing of every literal line and its two projections.  This representation
is intentionally append-friendly: combining certified pieces does not
reconstruct a proof tree with one constructor per physical row. -/
def SourceRowsMatch (lines : List (List String)) (rawRows : List RawRow)
    (indices : List CSVIndices) : Prop :=
  ∃ records : List CSVRecord,
    lines.map parseRecordTokens = records.map (fun record => some record) ∧
    records.map CSVRecord.rawRow = rawRows ∧
    records.map CSVRecord.indices = indices

theorem SourceRowsMatch.nil : SourceRowsMatch [] [] [] := by
  exact ⟨[], rfl, rfl, rfl⟩

theorem SourceRowsMatch.lengths {lines : List (List String)}
    {rawRows : List RawRow} {indices : List CSVIndices}
    (matched : SourceRowsMatch lines rawRows indices) :
    lines.length = rawRows.length ∧ lines.length = indices.length := by
  rcases matched with ⟨records, parsed, rawProjection, indexProjection⟩
  have parsedLength := congrArg List.length parsed
  have rawLength := congrArg List.length rawProjection
  have indexLength := congrArg List.length indexProjection
  simp only [List.length_map] at parsedLength rawLength indexLength
  exact ⟨parsedLength.trans rawLength, parsedLength.trans indexLength⟩

theorem SourceRowsMatch.append {leftLines rightLines : List (List String)}
    {leftRows rightRows : List RawRow}
    {leftIndices rightIndices : List CSVIndices}
    (left : SourceRowsMatch leftLines leftRows leftIndices)
    (right : SourceRowsMatch rightLines rightRows rightIndices) :
    SourceRowsMatch (leftLines ++ rightLines) (leftRows ++ rightRows)
      (leftIndices ++ rightIndices) := by
  rcases left with ⟨leftRecords, leftParsed, leftRaw, leftIndex⟩
  rcases right with ⟨rightRecords, rightParsed, rightRaw, rightIndex⟩
  refine ⟨leftRecords ++ rightRecords, ?_, ?_, ?_⟩
  · simpa only [List.map_append] using
      congrArg₂ (fun xs ys => xs ++ ys) leftParsed rightParsed
  · simpa only [List.map_append] using
      congrArg₂ (fun xs ys => xs ++ ys) leftRaw rightRaw
  · simpa only [List.map_append] using
      congrArg₂ (fun xs ys => xs ++ ys) leftIndex rightIndex

/-- Semantic result reconstructed from one kernel-reduced transcript audit. -/
structure CertifiedSourceChunk where
  lines : List (List String)
  rawRows : List RawRow
  indices : List CSVIndices
  expectedBytes : Nat
  matched : SourceRowsMatch lines rawRows indices
  byteCount_eq : recordBytes lines = expectedBytes

end BryantVerification.MPFIKernel.MPFISource
