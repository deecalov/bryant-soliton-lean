import BryantVerification.SemanticBridge
import BryantVerification.Generated.MPFIAuditData

/-!
# Kernel-side interface for the external MPFI artifact

This module imports the exact rationals, counts, chart-domain extrema, and
SHA-256 strings emitted by the external certificate audit and packages them
in typed structures.  Lean proves all arithmetic consistency, threshold,
domain-containment, row-count, and provenance-string equalities below.

There are three deliberately explicit external premises which this module
does **not** hide:

* parsing the CSV/seed binary files into `ParsedMPFIRows`;
* the SHA-256 computations which identify those files;
* soundness of the MPFI/MPFR interval evaluation (`RowsSound`).

In particular, a generated Boolean saying that an audit check passed is only
a claim imported from the audit report.  The theorem
`kernelManifest_internallyConsistent` is stronger where exact arithmetic is
available: it independently proves the numerical and combinatorial
consistency of the imported values in the Lean kernel.  The row-level theorem
`geometry_of_kernelRowCertificate` then turns the remaining typed row
premises into the strict published geometric inequalities.
-/

namespace BryantVerification

open BryantVerification.Generated
namespace MPFIKernel

/-! ## Exact audited metadata -/

/-- The six global outward extrema, separately imported from the exact audit
report. -/
structure ExactExtrema where
  supAbsResidual : ℚ
  supAbsInvariant : ℚ
  infH : ℚ
  supHXi : ℚ
  infKRad : ℚ
  infKOrb : ℚ
  deriving DecidableEq, Repr

def ExactExtrema.ofSummary (summary : MPFISummary) : ExactExtrema where
  supAbsResidual := summary.supAbsResidual
  supAbsInvariant := summary.supAbsInvariant
  infH := summary.infH
  supHXi := summary.supHXi
  infKRad := summary.infKRad
  infKOrb := summary.infKOrb

/-- Exact extrema recomputed by the external CSV audit. -/
def auditedExtrema : ExactExtrema where
  supAbsResidual := Generated.MPFIAudit.supAbsResidual
  supAbsInvariant := Generated.MPFIAudit.supAbsInvariant
  infH := Generated.MPFIAudit.infH
  supHXi := Generated.MPFIAudit.supHXi
  infKRad := Generated.MPFIAudit.infKRad
  infKOrb := Generated.MPFIAudit.infKOrb

/-- The independently generated audit extrema agree exactly with the summary
constants used by the existing publication theorems. -/
theorem auditedExtrema_eq_summary :
    auditedExtrema = ExactExtrema.ofSummary mpfiSummary := by
  rfl

/-- Exact bookkeeping results of the root/leaf partition audit. -/
structure PartitionAudit where
  rows : Nat
  roots : Nat
  leafRoots : Nat
  missingRoots : Nat
  outsideChildren : Nat
  interiorOverlapPairs : Nat
  exactAreaMismatches : Nat
  metadataMismatches : Nat
  maxChildren : Nat
  deriving DecidableEq, Repr

/-- Internal arithmetic consistency of the imported partition metadata.

This predicate checks the exact reported counts.  It does not itself reparse
the CSV rectangles; that parsing is one of the named external premises. -/
def PartitionAudit.ValidFor (partition : PartitionAudit)
    (summary : MPFISummary) : Prop :=
  partition.rows = summary.acceptedBoxes ∧
  partition.roots = summary.seedBoxes ∧
  partition.leafRoots = partition.roots ∧
  partition.missingRoots = 0 ∧
  partition.outsideChildren = 0 ∧
  partition.interiorOverlapPairs = 0 ∧
  partition.exactAreaMismatches = 0 ∧
  partition.metadataMismatches = 0 ∧
  summary.acceptedBoxes = summary.seedBoxes + summary.subdivisions ∧
  summary.evaluations = summary.acceptedBoxes + summary.subdivisions ∧
  partition.maxChildren ≤ 2 ^ (2 * summary.maxDepth)

def auditedPartition : PartitionAudit where
  rows := Generated.MPFIAudit.rows
  roots := Generated.MPFIAudit.coverageRoots
  leafRoots := Generated.MPFIAudit.coverageLeafRoots
  missingRoots := Generated.MPFIAudit.coverageMissingRoots
  outsideChildren := Generated.MPFIAudit.coverageOutsideChildren
  interiorOverlapPairs := Generated.MPFIAudit.coverageInteriorOverlapPairs
  exactAreaMismatches := Generated.MPFIAudit.coverageExactAreaMismatches
  metadataMismatches := Generated.MPFIAudit.coverageMetadataMismatches
  maxChildren := Generated.MPFIAudit.coverageMaxChildren

/-- An exact rational parameter rectangle for one atlas chart. -/
structure ExactChartDomain where
  nRange : RatInterval
  coordinateRange : RatInterval
  deriving DecidableEq, Repr

/-- `outer.Covers inner` means rectangle containment, with exact rational
endpoints. -/
def ExactChartDomain.Covers (outer inner : ExactChartDomain) : Prop :=
  outer.nRange.lower ≤ inner.nRange.lower ∧
  inner.nRange.upper ≤ outer.nRange.upper ∧
  outer.coordinateRange.lower ≤ inner.coordinateRange.lower ∧
  inner.coordinateRange.upper ≤ outer.coordinateRange.upper

private def auditedChart0 : ExactChartDomain where
  nRange := ⟨Generated.MPFIAudit.chart0NLower, Generated.MPFIAudit.chart0NUpper⟩
  coordinateRange :=
    ⟨Generated.MPFIAudit.chart0CoordinateLower, Generated.MPFIAudit.chart0CoordinateUpper⟩

private def auditedChart1 : ExactChartDomain where
  nRange := ⟨Generated.MPFIAudit.chart1NLower, Generated.MPFIAudit.chart1NUpper⟩
  coordinateRange :=
    ⟨Generated.MPFIAudit.chart1CoordinateLower, Generated.MPFIAudit.chart1CoordinateUpper⟩

private def auditedChart2 : ExactChartDomain where
  nRange := ⟨Generated.MPFIAudit.chart2NLower, Generated.MPFIAudit.chart2NUpper⟩
  coordinateRange :=
    ⟨Generated.MPFIAudit.chart2CoordinateLower, Generated.MPFIAudit.chart2CoordinateUpper⟩

/-- Exact chart rectangles seen by the CSV auditor. -/
def auditedChartDomains : Fin 3 → ExactChartDomain :=
  ![auditedChart0, auditedChart1, auditedChart2]

private def intendedChart0 : ExactChartDomain where
  nRange := ⟨3, 6⟩
  coordinateRange := ⟨0, 8⟩

private def intendedChart1 : ExactChartDomain where
  nRange := ⟨3, 6⟩
  coordinateRange := ⟨8, 12⟩

private def intendedChart2 : ExactChartDomain where
  nRange := ⟨3, 6⟩
  coordinateRange := ⟨1 / 400, 1 / 12⟩

/-- The intended exact chart rectangles, including the non-binary tail
endpoints `1/400` and `1/12`. -/
def intendedChartDomains : Fin 3 → ExactChartDomain :=
  ![intendedChart0, intendedChart1, intendedChart2]

/-- The audited dyadic rectangles cover the intended rational domains.  For
the tail chart this kernel proof verifies that the widened binary64 lower
endpoint is below `1/400` and the upper endpoint is above `1/12`. -/
theorem auditedChartDomains_coverIntended :
    ∀ chart, (auditedChartDomains chart).Covers
      (intendedChartDomains chart) := by
  intro chart
  fin_cases chart <;>
    norm_num [auditedChartDomains, intendedChartDomains, auditedChart0,
      auditedChart1, auditedChart2, intendedChart0, intendedChart1,
      intendedChart2, ExactChartDomain.Covers,
      Generated.MPFIAudit.chart0NLower, Generated.MPFIAudit.chart0NUpper,
      Generated.MPFIAudit.chart0CoordinateLower, Generated.MPFIAudit.chart0CoordinateUpper,
      Generated.MPFIAudit.chart1NLower, Generated.MPFIAudit.chart1NUpper,
      Generated.MPFIAudit.chart1CoordinateLower, Generated.MPFIAudit.chart1CoordinateUpper,
      Generated.MPFIAudit.chart2NLower, Generated.MPFIAudit.chart2NUpper,
      Generated.MPFIAudit.chart2CoordinateLower, Generated.MPFIAudit.chart2CoordinateUpper]

/-- Hash strings reported by the exact audit.  Equality of these strings is
kernel checked below; computing a SHA-256 digest of the external files is not. -/
structure ArtifactHashes where
  certificate : String
  seed : String
  atlas : String
  generatorSource : String
  inputPreparerSource : String
  rawAtlasNPZ : String
  rawBallBoxes : String
  deriving DecidableEq, Repr

def auditedArtifactHashes : ArtifactHashes where
  certificate := Generated.MPFIAudit.certificateSHA256
  seed := Generated.MPFIAudit.seedSHA256
  atlas := Generated.MPFIAudit.atlasSHA256
  generatorSource := Generated.MPFIAudit.generatorSourceSHA256
  inputPreparerSource := Generated.MPFIAudit.inputPreparerSourceSHA256
  rawAtlasNPZ := Generated.MPFIAudit.rawAtlasNPZSHA256
  rawBallBoxes := Generated.MPFIAudit.rawBallBoxesSHA256

def summaryArtifactHashes : ArtifactHashes where
  certificate := Generated.certificateSHA256
  seed := Generated.seedSHA256
  atlas := Generated.atlasSHA256
  generatorSource := Generated.generatorSourceSHA256
  inputPreparerSource := Generated.inputPreparerSourceSHA256
  rawAtlasNPZ := Generated.rawAtlasNPZSHA256
  rawBallBoxes := Generated.rawBallBoxesSHA256

theorem auditedArtifactHashes_eq_summary :
    auditedArtifactHashes = summaryArtifactHashes := by
  rfl

/-! ## A kernel-checked manifest -/

structure KernelManifest where
  summary : MPFISummary
  extrema : ExactExtrema
  partition : PartitionAudit
  chartDomains : Fin 3 → ExactChartDomain
  hashes : ArtifactHashes

def KernelManifest.InternallyConsistent (manifest : KernelManifest) : Prop :=
  manifest.summary.MeetsThresholds ∧
  manifest.extrema = ExactExtrema.ofSummary manifest.summary ∧
  manifest.partition.ValidFor manifest.summary ∧
  (∀ chart, (manifest.chartDomains chart).Covers
    (intendedChartDomains chart)) ∧
  manifest.hashes = summaryArtifactHashes

def kernelManifest : KernelManifest where
  summary := mpfiSummary
  extrema := auditedExtrema
  partition := auditedPartition
  chartDomains := auditedChartDomains
  hashes := auditedArtifactHashes

/-- Exact arithmetic and string equality establish the internal consistency
of the generated audit manifest in the kernel. -/
theorem kernelManifest_internallyConsistent :
    kernelManifest.InternallyConsistent := by
  refine ⟨mpfiSummary_meetsThresholds, auditedExtrema_eq_summary, ?_,
    auditedChartDomains_coverIntended, auditedArtifactHashes_eq_summary⟩
  norm_num [PartitionAudit.ValidFor, kernelManifest, auditedPartition,
    mpfiSummary, Generated.MPFIAudit.rows, Generated.MPFIAudit.coverageRoots,
    Generated.MPFIAudit.coverageLeafRoots, Generated.MPFIAudit.coverageMissingRoots,
    Generated.MPFIAudit.coverageOutsideChildren, Generated.MPFIAudit.coverageInteriorOverlapPairs,
    Generated.MPFIAudit.coverageExactAreaMismatches, Generated.MPFIAudit.coverageMetadataMismatches,
    Generated.MPFIAudit.coverageMaxChildren, Generated.seedBoxes,
    Generated.acceptedBoxes, Generated.evaluations,
    Generated.subdivisions, Generated.maxDepth]

/-- All external audit checks as claims encoded in the generated JSON report.
The next theorem checks that no claim was lost or silently changed while
generating Lean source; it is not a reimplementation of those checks. -/
def externalAuditClaims : List Bool :=
  [Generated.MPFIAudit.reportPass,
   Generated.MPFIAudit.coveragePass,
   Generated.MPFIAudit.checkCertificateSHA256,
   Generated.MPFIAudit.checkSeedSHA256,
   Generated.MPFIAudit.checkAtlasSHA256,
   Generated.MPFIAudit.checkGeneratorSourceSHA256,
   Generated.MPFIAudit.checkInputPreparerSourceSHA256,
   Generated.MPFIAudit.checkRawAtlasNPZSHA256,
   Generated.MPFIAudit.checkRawBallBoxesSHA256,
   Generated.MPFIAudit.checkMPFIBackend,
   Generated.MPFIAudit.checkPrecisionAtLeast256,
   Generated.MPFIAudit.checkRowCount,
   Generated.MPFIAudit.checkNoFailedBoxes,
   Generated.MPFIAudit.checkExactExtremaMatch,
   Generated.MPFIAudit.checkResidualThreshold,
   Generated.MPFIAudit.checkInvariantThreshold,
   Generated.MPFIAudit.checkPositiveH,
   Generated.MPFIAudit.checkMonotoneH,
   Generated.MPFIAudit.checkPositiveKRad,
   Generated.MPFIAudit.checkPositiveKOrb,
   Generated.MPFIAudit.checkIntendedDomainsCovered,
   Generated.MPFIAudit.checkExactRootPartition]

theorem externalAuditClaims_allTrue :
    ∀ claim ∈ externalAuditClaims, claim = true := by
  decide

/-! ## Typed rows and the exact semantic handoff -/

/-- The exact number of leaf rows and roots is reflected in the index types.
Constructing a value of this structure from the CSV is intentionally left to
a parser/certificate generator. -/
abbrev AuditRowIndex := Fin kernelManifest.partition.rows
abbrev AuditRootIndex := Fin kernelManifest.partition.roots

structure ParsedMPFIRows where
  row : AuditRowIndex → MPFIBox
  rootOf : AuditRowIndex → AuditRootIndex
  rootId_eq : ∀ index, (row index).rootId = (rootOf index).val
  depth_le : ∀ index, (row index).depth ≤ kernelManifest.summary.maxDepth
  injective : Function.Injective row

namespace ParsedMPFIRows

def asSet (parsed : ParsedMPFIRows) : Set MPFIBox := Set.range parsed.row

/-- Injectivity plus the `Fin 103016` index makes the parsed row cardinality
equal to the audited row count. -/
theorem ncard_asSet (parsed : ParsedMPFIRows) :
    parsed.asSet.ncard = kernelManifest.partition.rows := by
  change (Set.range parsed.row).ncard = kernelManifest.partition.rows
  rw [Set.ncard_range_of_injective parsed.injective]
  simp [AuditRowIndex]

end ParsedMPFIRows

/-- Exact global rational bounds which every parsed row must satisfy.  This
property can in principle be discharged by generating all rows as Lean data;
currently it is established by the external exact CSV parser. -/
def BoxBoundedBySummary (box : MPFIBox) (summary : MPFISummary) : Prop :=
  -summary.supAbsResidual ≤ box.residualRange.lower ∧
  box.residualRange.upper ≤ summary.supAbsResidual ∧
  -summary.supAbsInvariant ≤ box.invariantErrorRange.lower ∧
  box.invariantErrorRange.upper ≤ summary.supAbsInvariant ∧
  summary.infH ≤ box.hRange.lower ∧
  box.hXiRange.upper ≤ summary.supHXi ∧
  summary.infKRad ≤ box.kRadRange.lower ∧
  summary.infKOrb ≤ box.kOrbRange.lower

def RowsBoundedBySummary (rows : Set MPFIBox)
    (summary : MPFISummary) : Prop :=
  ∀ box ∈ rows, BoxBoundedBySummary box summary

/-- The three semantic premises still needed after parsing.  `covers` and
`bounded` are exact rational/finite claims; `sound` is the MPFI evaluation
claim and remains outside the kernel until MPFI itself (or an equivalent
interval evaluator) is formalized. -/
structure KernelRowCertificate (parsed : ParsedMPFIRows)
    (domain : Set FrozenAtlasPoint) (atlas : FrozenAtlas) where
  covers : RowsCover parsed.asSet domain
  sound : RowsSound parsed.asSet atlas
  bounded : RowsBoundedBySummary parsed.asSet kernelManifest.summary

/-- Domain-restricted version of the global MPFI enclosure interface. -/
def EnclosedBySummaryOn {D : Type*} (summary : MPFISummary)
    (domain : Set D) (observables : AtlasObservables D) : Prop :=
  ∀ point ∈ domain,
    |observables.residual point| ≤ (summary.supAbsResidual : ℝ) ∧
    |observables.invariantError point| ≤
      (summary.supAbsInvariant : ℝ) ∧
    (summary.infH : ℝ) ≤ observables.h point ∧
    observables.hXi point ≤ (summary.supHXi : ℝ) ∧
    (summary.infKRad : ℝ) ≤ observables.kRad point ∧
    (summary.infKOrb : ℝ) ≤ observables.kOrb point

/-- Coverage, row soundness, and exact row/global-bound comparisons produce a
global frozen-atlas enclosure on the intended domain. -/
theorem enclosedBySummaryOn_of_kernelRowCertificate
    {parsed : ParsedMPFIRows} {domain : Set FrozenAtlasPoint}
    {atlas : FrozenAtlas}
    (certificate : KernelRowCertificate parsed domain atlas) :
    EnclosedBySummaryOn kernelManifest.summary domain atlas.observables := by
  intro point hpoint
  rcases certificate.covers point hpoint with ⟨box, hbox, hcover⟩
  have hencl := certificate.sound box hbox point hcover
  have hbound := certificate.bounded box hbox
  rcases hencl with ⟨hres, hinv, hh, hhp, hkr, hko⟩
  rcases hbound with
    ⟨hresLower, hresUpper, hinvLower, hinvUpper,
      hhLower, hhpUpper, hkrLower, hkoLower⟩
  have hresLower' :
      -(kernelManifest.summary.supAbsResidual : ℝ) ≤
        (box.residualRange.lower : ℝ) := by
    exact_mod_cast hresLower
  have hresUpper' :
      (box.residualRange.upper : ℝ) ≤
        (kernelManifest.summary.supAbsResidual : ℝ) := by
    exact_mod_cast hresUpper
  have hinvLower' :
      -(kernelManifest.summary.supAbsInvariant : ℝ) ≤
        (box.invariantErrorRange.lower : ℝ) := by
    exact_mod_cast hinvLower
  have hinvUpper' :
      (box.invariantErrorRange.upper : ℝ) ≤
        (kernelManifest.summary.supAbsInvariant : ℝ) := by
    exact_mod_cast hinvUpper
  have hhLower' :
      (kernelManifest.summary.infH : ℝ) ≤ (box.hRange.lower : ℝ) := by
    exact_mod_cast hhLower
  have hhpUpper' :
      (box.hXiRange.upper : ℝ) ≤
        (kernelManifest.summary.supHXi : ℝ) := by
    exact_mod_cast hhpUpper
  have hkrLower' :
      (kernelManifest.summary.infKRad : ℝ) ≤
        (box.kRadRange.lower : ℝ) := by
    exact_mod_cast hkrLower
  have hkoLower' :
      (kernelManifest.summary.infKOrb : ℝ) ≤
        (box.kOrbRange.lower : ℝ) := by
    exact_mod_cast hkoLower
  refine ⟨?_, ?_, le_trans hhLower' hh.1,
    le_trans hhp.2 hhpUpper', le_trans hkrLower' hkr.1,
    le_trans hkoLower' hko.1⟩
  · rw [abs_le]
    exact ⟨le_trans hresLower' hres.1, le_trans hres.2 hresUpper'⟩
  · rw [abs_le]
    exact ⟨le_trans hinvLower' hinv.1, le_trans hinv.2 hinvUpper'⟩

/-- Final strict geometric consequences for every point in the covered
frozen-atlas domain.  No exact ODE trajectory is asserted here. -/
theorem geometry_of_kernelRowCertificate
    {parsed : ParsedMPFIRows} {domain : Set FrozenAtlasPoint}
    {atlas : FrozenAtlas}
    (certificate : KernelRowCertificate parsed domain atlas)
    (point : FrozenAtlasPoint) (hpoint : point ∈ domain) :
    |atlas.observables.residual point| < 1 / 20 ∧
    |atlas.observables.invariantError point| < 1 / 100 ∧
    0 < atlas.observables.h point ∧
    atlas.observables.hXi point < 0 ∧
    0 < atlas.observables.kRad point ∧
    0 < atlas.observables.kOrb point := by
  have henclosed :=
    enclosedBySummaryOn_of_kernelRowCertificate certificate point hpoint
  rcases henclosed with ⟨hres, hinv, hh, hhp, hkr, hko⟩
  have hresThreshold :
      (kernelManifest.summary.supAbsResidual : ℝ) < 1 / 20 := by
    norm_num [kernelManifest, mpfiSummary, Generated.supAbsResidual]
  have hinvThreshold :
      (kernelManifest.summary.supAbsInvariant : ℝ) < 1 / 100 := by
    norm_num [kernelManifest, mpfiSummary, Generated.supAbsInvariant]
  have hhPositive : (0 : ℝ) < (kernelManifest.summary.infH : ℝ) := by
    norm_num [kernelManifest, mpfiSummary, Generated.infH]
  have hhpNegative :
      (kernelManifest.summary.supHXi : ℝ) < 0 := by
    norm_num [kernelManifest, mpfiSummary, Generated.supHXi]
  have hkrPositive :
      (0 : ℝ) < (kernelManifest.summary.infKRad : ℝ) := by
    norm_num [kernelManifest, mpfiSummary, Generated.infKRad]
  have hkoPositive :
      (0 : ℝ) < (kernelManifest.summary.infKOrb : ℝ) := by
    norm_num [kernelManifest, mpfiSummary, Generated.infKOrb]
  exact ⟨lt_of_le_of_lt hres hresThreshold,
    lt_of_le_of_lt hinv hinvThreshold,
    lt_of_lt_of_le hhPositive hh,
    lt_of_le_of_lt hhp hhpNegative,
    lt_of_lt_of_le hkrPositive hkr,
    lt_of_lt_of_le hkoPositive hko⟩

end MPFIKernel
end BryantVerification
