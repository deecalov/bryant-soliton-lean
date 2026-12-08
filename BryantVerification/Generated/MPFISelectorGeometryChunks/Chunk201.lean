import BryantVerification.MPFISelectorGeometryCore
import BryantVerification.ConcreteMPFISelector
import BryantVerification.Generated.MPFIRowChunks.Chunk201

/-! Generated canonical selector geometry for source row chunk 201.
No external replay-domain bounds, spline coefficients, or centered-AD2 outputs
are embedded here. -/

namespace BryantVerification.Generated.MPFISelectorGeometryChunks.Chunk201

open BryantVerification.MPFIKernel.ConcreteSelector
open BryantVerification.MPFIKernel.MPFISelectorGeometry

set_option maxRecDepth 100000 in
abbrev geometries : List CanonicalGeometryRowBits := [
  ⟨⟨56, 57, 8, 8, 0, 0⟩, ⟨56, 8, none⟩, [
      ⟨57, 8, none⟩
    ]⟩,
  ⟨⟨56, 57, 8, 8, 0, 0⟩, ⟨56, 8, none⟩, [
      ⟨57, 8, none⟩
    ]⟩,
  ⟨⟨56, 57, 8, 8, 0, 0⟩, ⟨56, 8, none⟩, [
      ⟨57, 8, none⟩
    ]⟩,
  ⟨⟨56, 57, 8, 9, 0, 0⟩, ⟨56, 8, none⟩, [
      ⟨56, 9, none⟩,
      ⟨57, 8, none⟩,
      ⟨57, 9, none⟩
    ]⟩,
  ⟨⟨57, 57, 8, 8, 0, 0⟩, ⟨57, 8, none⟩, []⟩,
  ⟨⟨57, 57, 8, 8, 0, 0⟩, ⟨57, 8, none⟩, []⟩,
  ⟨⟨57, 57, 8, 8, 0, 0⟩, ⟨57, 8, none⟩, []⟩,
  ⟨⟨57, 57, 8, 9, 0, 0⟩, ⟨57, 8, none⟩, [
      ⟨57, 9, none⟩
    ]⟩,
  ⟨⟨57, 58, 8, 8, 0, 0⟩, ⟨57, 8, none⟩, [
      ⟨58, 8, none⟩
    ]⟩,
  ⟨⟨57, 58, 8, 8, 0, 0⟩, ⟨57, 8, none⟩, [
      ⟨58, 8, none⟩
    ]⟩,
  ⟨⟨57, 58, 8, 8, 0, 0⟩, ⟨57, 8, none⟩, [
      ⟨58, 8, none⟩
    ]⟩,
  ⟨⟨57, 58, 8, 9, 0, 0⟩, ⟨57, 8, none⟩, [
      ⟨57, 9, none⟩,
      ⟨58, 8, none⟩,
      ⟨58, 9, none⟩
    ]⟩,
  ⟨⟨58, 58, 8, 8, 0, 0⟩, ⟨58, 8, none⟩, []⟩,
  ⟨⟨58, 58, 8, 8, 0, 0⟩, ⟨58, 8, none⟩, []⟩,
  ⟨⟨58, 58, 8, 8, 0, 0⟩, ⟨58, 8, none⟩, []⟩,
  ⟨⟨58, 58, 8, 9, 0, 0⟩, ⟨58, 8, none⟩, [
      ⟨58, 9, none⟩
    ]⟩,
  ⟨⟨58, 59, 8, 8, 0, 0⟩, ⟨58, 8, none⟩, [
      ⟨59, 8, none⟩
    ]⟩,
  ⟨⟨58, 59, 8, 8, 0, 0⟩, ⟨58, 8, none⟩, [
      ⟨59, 8, none⟩
    ]⟩,
  ⟨⟨58, 59, 8, 8, 0, 0⟩, ⟨58, 8, none⟩, [
      ⟨59, 8, none⟩
    ]⟩,
  ⟨⟨58, 59, 8, 9, 0, 0⟩, ⟨58, 8, none⟩, [
      ⟨58, 9, none⟩,
      ⟨59, 8, none⟩,
      ⟨59, 9, none⟩
    ]⟩,
  ⟨⟨59, 59, 8, 8, 0, 0⟩, ⟨59, 8, none⟩, []⟩,
  ⟨⟨59, 59, 8, 8, 0, 0⟩, ⟨59, 8, none⟩, []⟩,
  ⟨⟨59, 59, 8, 8, 0, 0⟩, ⟨59, 8, none⟩, []⟩,
  ⟨⟨59, 59, 8, 9, 0, 0⟩, ⟨59, 8, none⟩, [
      ⟨59, 9, none⟩
    ]⟩,
  ⟨⟨59, 60, 8, 8, 0, 0⟩, ⟨59, 8, none⟩, [
      ⟨60, 8, none⟩
    ]⟩,
  ⟨⟨59, 60, 8, 8, 0, 0⟩, ⟨59, 8, none⟩, [
      ⟨60, 8, none⟩
    ]⟩,
  ⟨⟨59, 60, 8, 8, 0, 0⟩, ⟨59, 8, none⟩, [
      ⟨60, 8, none⟩
    ]⟩,
  ⟨⟨59, 60, 8, 9, 0, 0⟩, ⟨59, 8, none⟩, [
      ⟨59, 9, none⟩,
      ⟨60, 8, none⟩,
      ⟨60, 9, none⟩
    ]⟩,
  ⟨⟨60, 60, 8, 8, 0, 0⟩, ⟨60, 8, none⟩, []⟩,
  ⟨⟨60, 60, 8, 8, 0, 0⟩, ⟨60, 8, none⟩, []⟩,
  ⟨⟨60, 60, 8, 8, 0, 0⟩, ⟨60, 8, none⟩, []⟩,
  ⟨⟨60, 60, 8, 9, 0, 0⟩, ⟨60, 8, none⟩, [
      ⟨60, 9, none⟩
    ]⟩,
  ⟨⟨60, 61, 8, 8, 0, 0⟩, ⟨60, 8, none⟩, [
      ⟨61, 8, none⟩
    ]⟩,
  ⟨⟨60, 61, 8, 8, 0, 0⟩, ⟨60, 8, none⟩, [
      ⟨61, 8, none⟩
    ]⟩,
  ⟨⟨60, 61, 8, 8, 0, 0⟩, ⟨60, 8, none⟩, [
      ⟨61, 8, none⟩
    ]⟩,
  ⟨⟨60, 61, 8, 9, 0, 0⟩, ⟨60, 8, none⟩, [
      ⟨60, 9, none⟩,
      ⟨61, 8, none⟩,
      ⟨61, 9, none⟩
    ]⟩,
  ⟨⟨61, 61, 8, 8, 0, 0⟩, ⟨61, 8, none⟩, []⟩,
  ⟨⟨61, 61, 8, 8, 0, 0⟩, ⟨61, 8, none⟩, []⟩,
  ⟨⟨61, 61, 8, 8, 0, 0⟩, ⟨61, 8, none⟩, []⟩,
  ⟨⟨61, 61, 8, 9, 0, 0⟩, ⟨61, 8, none⟩, [
      ⟨61, 9, none⟩
    ]⟩,
  ⟨⟨61, 62, 8, 8, 0, 0⟩, ⟨61, 8, none⟩, [
      ⟨62, 8, none⟩
    ]⟩,
  ⟨⟨61, 62, 8, 8, 0, 0⟩, ⟨61, 8, none⟩, [
      ⟨62, 8, none⟩
    ]⟩,
  ⟨⟨61, 62, 8, 8, 0, 0⟩, ⟨61, 8, none⟩, [
      ⟨62, 8, none⟩
    ]⟩,
  ⟨⟨61, 62, 8, 9, 0, 0⟩, ⟨61, 8, none⟩, [
      ⟨61, 9, none⟩,
      ⟨62, 8, none⟩,
      ⟨62, 9, none⟩
    ]⟩,
  ⟨⟨62, 62, 8, 8, 0, 0⟩, ⟨62, 8, none⟩, []⟩,
  ⟨⟨62, 62, 8, 8, 0, 0⟩, ⟨62, 8, none⟩, []⟩,
  ⟨⟨62, 62, 8, 8, 0, 0⟩, ⟨62, 8, none⟩, []⟩,
  ⟨⟨62, 62, 8, 9, 0, 0⟩, ⟨62, 8, none⟩, [
      ⟨62, 9, none⟩
    ]⟩,
  ⟨⟨62, 63, 8, 8, 0, 0⟩, ⟨62, 8, none⟩, [
      ⟨63, 8, none⟩
    ]⟩,
  ⟨⟨62, 63, 8, 8, 0, 0⟩, ⟨62, 8, none⟩, [
      ⟨63, 8, none⟩
    ]⟩,
  ⟨⟨62, 63, 8, 9, 0, 0⟩, ⟨62, 8, none⟩, [
      ⟨62, 9, none⟩,
      ⟨63, 8, none⟩,
      ⟨63, 9, none⟩
    ]⟩,
  ⟨⟨63, 63, 8, 8, 0, 0⟩, ⟨63, 8, none⟩, []⟩,
  ⟨⟨63, 63, 8, 8, 0, 0⟩, ⟨63, 8, none⟩, []⟩,
  ⟨⟨63, 63, 8, 9, 0, 0⟩, ⟨63, 8, none⟩, [
      ⟨63, 9, none⟩
    ]⟩,
  ⟨⟨63, 64, 8, 8, 0, 0⟩, ⟨63, 8, none⟩, [
      ⟨64, 8, none⟩
    ]⟩,
  ⟨⟨63, 64, 8, 8, 0, 0⟩, ⟨63, 8, none⟩, [
      ⟨64, 8, none⟩
    ]⟩,
  ⟨⟨63, 64, 8, 9, 0, 0⟩, ⟨63, 8, none⟩, [
      ⟨63, 9, none⟩,
      ⟨64, 8, none⟩,
      ⟨64, 9, none⟩
    ]⟩,
  ⟨⟨64, 64, 8, 8, 0, 0⟩, ⟨64, 8, none⟩, []⟩,
  ⟨⟨64, 64, 8, 8, 0, 0⟩, ⟨64, 8, none⟩, []⟩,
  ⟨⟨64, 64, 8, 9, 0, 0⟩, ⟨64, 8, none⟩, [
      ⟨64, 9, none⟩
    ]⟩,
  ⟨⟨64, 65, 8, 8, 0, 0⟩, ⟨64, 8, none⟩, [
      ⟨65, 8, none⟩
    ]⟩,
  ⟨⟨64, 65, 8, 8, 0, 0⟩, ⟨64, 8, none⟩, [
      ⟨65, 8, none⟩
    ]⟩,
  ⟨⟨64, 65, 8, 9, 0, 0⟩, ⟨64, 8, none⟩, [
      ⟨64, 9, none⟩,
      ⟨65, 8, none⟩,
      ⟨65, 9, none⟩
    ]⟩,
  ⟨⟨65, 65, 8, 8, 0, 0⟩, ⟨65, 8, none⟩, []⟩,
  ⟨⟨65, 65, 8, 9, 0, 0⟩, ⟨65, 8, none⟩, [
      ⟨65, 9, none⟩
    ]⟩,
  ⟨⟨65, 66, 8, 8, 0, 0⟩, ⟨65, 8, none⟩, [
      ⟨66, 8, none⟩
    ]⟩,
  ⟨⟨65, 66, 8, 9, 0, 0⟩, ⟨65, 8, none⟩, [
      ⟨65, 9, none⟩,
      ⟨66, 8, none⟩,
      ⟨66, 9, none⟩
    ]⟩,
  ⟨⟨66, 66, 8, 8, 0, 0⟩, ⟨66, 8, none⟩, []⟩,
  ⟨⟨66, 66, 8, 8, 0, 0⟩, ⟨66, 8, none⟩, []⟩,
  ⟨⟨66, 66, 8, 9, 0, 0⟩, ⟨66, 8, none⟩, [
      ⟨66, 9, none⟩
    ]⟩,
  ⟨⟨66, 67, 8, 8, 0, 0⟩, ⟨66, 8, none⟩, [
      ⟨67, 8, none⟩
    ]⟩,
  ⟨⟨66, 67, 8, 8, 0, 0⟩, ⟨66, 8, none⟩, [
      ⟨67, 8, none⟩
    ]⟩,
  ⟨⟨66, 67, 8, 9, 0, 0⟩, ⟨66, 8, none⟩, [
      ⟨66, 9, none⟩,
      ⟨67, 8, none⟩,
      ⟨67, 9, none⟩
    ]⟩,
  ⟨⟨67, 67, 8, 8, 0, 0⟩, ⟨67, 8, none⟩, []⟩,
  ⟨⟨67, 67, 8, 8, 0, 0⟩, ⟨67, 8, none⟩, []⟩,
  ⟨⟨67, 67, 8, 9, 0, 0⟩, ⟨67, 8, none⟩, [
      ⟨67, 9, none⟩
    ]⟩,
  ⟨⟨67, 68, 8, 8, 0, 0⟩, ⟨67, 8, none⟩, [
      ⟨68, 8, none⟩
    ]⟩,
  ⟨⟨67, 68, 8, 8, 0, 0⟩, ⟨67, 8, none⟩, [
      ⟨68, 8, none⟩
    ]⟩,
  ⟨⟨67, 68, 8, 9, 0, 0⟩, ⟨67, 8, none⟩, [
      ⟨67, 9, none⟩,
      ⟨68, 8, none⟩,
      ⟨68, 9, none⟩
    ]⟩,
  ⟨⟨0, 0, 8, 8, 0, 0⟩, ⟨0, 8, none⟩, []⟩,
  ⟨⟨0, 0, 8, 8, 0, 0⟩, ⟨0, 8, none⟩, []⟩,
  ⟨⟨0, 0, 8, 8, 0, 0⟩, ⟨0, 8, none⟩, []⟩,
  ⟨⟨0, 0, 8, 8, 0, 0⟩, ⟨0, 8, none⟩, []⟩,
  ⟨⟨0, 0, 8, 8, 0, 0⟩, ⟨0, 8, none⟩, []⟩,
  ⟨⟨0, 0, 8, 8, 0, 0⟩, ⟨0, 8, none⟩, []⟩,
  ⟨⟨0, 0, 8, 8, 0, 0⟩, ⟨0, 8, none⟩, []⟩,
  ⟨⟨0, 0, 8, 8, 0, 0⟩, ⟨0, 8, none⟩, []⟩,
  ⟨⟨0, 0, 8, 8, 0, 0⟩, ⟨0, 8, none⟩, []⟩,
  ⟨⟨0, 0, 8, 9, 0, 0⟩, ⟨0, 8, none⟩, [
      ⟨0, 9, none⟩
    ]⟩,
  ⟨⟨0, 1, 8, 8, 0, 0⟩, ⟨0, 8, none⟩, [
      ⟨1, 8, none⟩
    ]⟩,
  ⟨⟨0, 1, 8, 8, 0, 0⟩, ⟨0, 8, none⟩, [
      ⟨1, 8, none⟩
    ]⟩,
  ⟨⟨0, 1, 8, 9, 0, 0⟩, ⟨0, 8, none⟩, [
      ⟨0, 9, none⟩,
      ⟨1, 8, none⟩,
      ⟨1, 9, none⟩
    ]⟩,
  ⟨⟨0, 0, 8, 8, 0, 0⟩, ⟨0, 8, none⟩, []⟩,
  ⟨⟨0, 0, 8, 8, 0, 0⟩, ⟨0, 8, none⟩, []⟩,
  ⟨⟨0, 0, 8, 8, 0, 0⟩, ⟨0, 8, none⟩, []⟩,
  ⟨⟨0, 0, 8, 8, 0, 0⟩, ⟨0, 8, none⟩, []⟩,
  ⟨⟨0, 0, 8, 8, 0, 0⟩, ⟨0, 8, none⟩, []⟩,
  ⟨⟨0, 0, 8, 9, 0, 0⟩, ⟨0, 8, none⟩, [
      ⟨0, 9, none⟩
    ]⟩,
  ⟨⟨0, 0, 8, 8, 0, 0⟩, ⟨0, 8, none⟩, []⟩,
  ⟨⟨0, 0, 8, 9, 0, 0⟩, ⟨0, 8, none⟩, [
      ⟨0, 9, none⟩
    ]⟩,
  ⟨⟨0, 0, 8, 8, 0, 0⟩, ⟨0, 8, none⟩, []⟩,
  ⟨⟨0, 0, 8, 9, 0, 0⟩, ⟨0, 8, none⟩, [
      ⟨0, 9, none⟩
    ]⟩,
  ⟨⟨0, 0, 8, 8, 0, 0⟩, ⟨0, 8, none⟩, []⟩,
  ⟨⟨0, 0, 8, 9, 0, 0⟩, ⟨0, 8, none⟩, [
      ⟨0, 9, none⟩
    ]⟩
]

set_option maxRecDepth 1000000 in
set_option maxHeartbeats 0 in
theorem audit : canonicalGeometryRowsAuditB
    BryantVerification.Generated.MPFIEvaluatorData.knots
    BryantVerification.Generated.MPFIRowChunks.Chunk201.rows geometries = true := by rfl

set_option maxRecDepth 1000000 in
def certified : CertifiedCanonicalGeometryRows
    BryantVerification.Generated.MPFIEvaluatorData.knots where
  rows := BryantVerification.Generated.MPFIRowChunks.Chunk201.rows
  geometries := geometries
  audit := audit
  rowCount := 104
  rowCount_eq := by rfl
  caseCount := 86
  caseCount_eq := by rfl

end BryantVerification.Generated.MPFISelectorGeometryChunks.Chunk201
