import BryantVerification.ConcreteMPFIRows
import BryantVerification.Generated.MPFICoverageChunks
import BryantVerification.Generated.MPFIDomainCoverageChunks

/-!
# Kernel-replayed intended-domain coverage for the concrete MPFI rows

The generated modules reconstruct every seed-box subdivision from exact
binary64 input rectangles and link every reconstructed leaf, position by
position, to the already audited concrete `RawRow` list.  This file proves
the real-valued semantic consequence of those finite checks.

No MPFI output enclosure is used here.  In particular, this closes
`RowsCover`; evaluator-level `RowsSound` remains a separate theorem.
-/

namespace BryantVerification
namespace MPFIKernel
namespace MPFIRowCoverage

open MPFIRowFormat

set_option maxRecDepth 100000

/-- Exact-real membership in a source-level binary64 rectangle. -/
def RawRectangle.Contains (rectangle : RawRectangle)
    (point : FrozenAtlasPoint) : Prop :=
  point.chartId = rectangle.chart ∧
  (binary64Rat rectangle.nLowerBits : ℝ) ≤ point.n ∧
  point.n ≤ (binary64Rat rectangle.nUpperBits : ℝ) ∧
  (binary64Rat rectangle.coordinateLowerBits : ℝ) ≤ point.coordinate ∧
  point.coordinate ≤
    (binary64Rat rectangle.coordinateUpperBits : ℝ)

theorem rawRow_covers_iff (row : RawRow) (point : FrozenAtlasPoint) :
    Covers row.toBox point ↔
      (RawRow.coverageCell row).rectangle.Contains point := by
  simp only [Covers, RatInterval.Contains, RawRectangle.Contains]
  tauto

/-- A successful finite split trace is a genuine cover of its root
rectangle by its listed leaf rectangles. -/
theorem SplitTrace.exists_leaf_of_audit :
    ∀ (trace : SplitTrace) (rectangle : RawRectangle)
      (leaves : List RawRectangle) (point : FrozenAtlasPoint),
      trace.auditB rectangle leaves = true →
      rectangle.Contains point →
      ∃ leaf ∈ leaves, leaf.Contains point := by
  intro trace
  induction trace with
  | leaf =>
      intro rectangle leaves point haudit hpoint
      cases leaves with
      | nil => simp [SplitTrace.auditB] at haudit
      | cons first rest =>
          cases rest with
          | nil =>
              simp only [SplitTrace.auditB, decide_eq_true_eq] at haudit
              subst first
              exact ⟨rectangle, by simp, hpoint⟩
          | cons second tail => simp [SplitTrace.auditB] at haudit
  | splitN boundary left right leftIH rightIH =>
      intro rectangle leaves point haudit hpoint
      simp only [SplitTrace.auditB, Bool.and_eq_true] at haudit
      rcases haudit with ⟨⟨⟨⟨_, _⟩, _⟩, hleft⟩, hright⟩
      rcases hpoint with ⟨hchart, hnLower, hnUpper, hcLower, hcUpper⟩
      rcases le_total point.n (binary64Rat boundary : ℝ) with hp | hp
      · rcases leftIH _ _ _ hleft
            ⟨hchart, hnLower, hp, hcLower, hcUpper⟩ with
          ⟨leaf, hleaf, hcontains⟩
        exact ⟨leaf, List.mem_of_mem_take hleaf, hcontains⟩
      · rcases rightIH _ _ _ hright
            ⟨hchart, hp, hnUpper, hcLower, hcUpper⟩ with
          ⟨leaf, hleaf, hcontains⟩
        exact ⟨leaf, List.mem_of_mem_drop hleaf, hcontains⟩
  | splitCoordinate boundary left right leftIH rightIH =>
      intro rectangle leaves point haudit hpoint
      simp only [SplitTrace.auditB, Bool.and_eq_true] at haudit
      rcases haudit with ⟨⟨⟨⟨_, _⟩, _⟩, hleft⟩, hright⟩
      rcases hpoint with ⟨hchart, hnLower, hnUpper, hcLower, hcUpper⟩
      rcases le_total point.coordinate
          (binary64Rat boundary : ℝ) with hp | hp
      · rcases leftIH _ _ _ hleft
            ⟨hchart, hnLower, hnUpper, hcLower, hp⟩ with
          ⟨leaf, hleaf, hcontains⟩
        exact ⟨leaf, List.mem_of_mem_take hleaf, hcontains⟩
      · rcases rightIH _ _ _ hright
            ⟨hchart, hnLower, hnUpper, hp, hcUpper⟩ with
          ⟨leaf, hleaf, hcontains⟩
        exact ⟨leaf, List.mem_of_mem_drop hleaf, hcontains⟩

/-- Every valid root group covers its root rectangle by one of its exact
source-level leaf cells. -/
theorem RootGroup.exists_leaf_of_valid
    (group : RootGroup) (hvalid : group.Valid)
    (point : FrozenAtlasPoint)
    (hpoint : group.root.rectangle.Contains point) :
    ∃ leaf ∈ group.leaves, leaf.rectangle.Contains point := by
  simp only [RootGroup.Valid, RootGroup.validB, Bool.and_eq_true] at hvalid
  rcases hvalid with ⟨⟨⟨⟨⟨_, _⟩, _⟩, _⟩, htrace⟩, _⟩
  rcases group.trace.exists_leaf_of_audit group.root.rectangle
      (group.leaves.map RawCell.rectangle) point htrace hpoint with
    ⟨rectangle, hrectangle, hcontains⟩
  rcases List.mem_map.mp hrectangle with ⟨leaf, hleaf, rfl⟩
  exact ⟨leaf, hleaf, hcontains⟩

/-- Semantic coverage of every certified seed root by a concrete MPFI row.
The returned row belongs to the exact source-row list carried by the same
certificate. -/
theorem CertifiedCoverage.exists_sourceRow_covering
    (certificate : CertifiedCoverage)
    (group : RootGroup) (hgroup : group ∈ certificate.groups)
    (point : FrozenAtlasPoint)
    (hpoint : group.root.rectangle.Contains point) :
    ∃ row ∈ certificate.sourceRows, Covers row.toBox point := by
  have hvalid := List.forall_iff_forall_mem.mp certificate.valid group hgroup
  rcases group.exists_leaf_of_valid hvalid point hpoint with
    ⟨leaf, hleaf, hcontains⟩
  have hleafAll : leaf ∈ certificate.groups.flatMap RootGroup.leaves :=
    List.mem_flatMap.mpr ⟨group, hgroup, hleaf⟩
  rw [certificate.sourceProjection] at hleafAll
  rcases List.mem_map.mp hleafAll with ⟨row, hrow, hrowLeaf⟩
  refine ⟨row, hrow, (rawRow_covers_iff row point).2 ?_⟩
  simpa [hrowLeaf] using hcontains

theorem DomainChunk.exists_group_of_valid
    (chunk : DomainChunk) (hvalid : chunk.Valid)
    (point : FrozenAtlasPoint) (hpoint : chunk.outer.Contains point) :
    ∃ group ∈ chunk.groups, group.root.rectangle.Contains point := by
  simp only [DomainChunk.Valid, DomainChunk.validB,
    Bool.and_eq_true] at hvalid
  rcases hvalid with ⟨⟨⟨_, _⟩, _⟩, htrace⟩
  rcases chunk.trace.exists_leaf_of_audit chunk.outer
      (chunk.groups.map fun group => group.root.rectangle)
      point htrace hpoint with ⟨rectangle, hrectangle, hcontains⟩
  rcases List.mem_map.mp hrectangle with ⟨group, hgroup, rfl⟩
  exact ⟨group, hgroup, hcontains⟩

theorem DomainChart.exists_chunk_of_valid
    (chart : DomainChart) (hvalid : chart.Valid)
    (point : FrozenAtlasPoint) (hpoint : chart.outer.Contains point) :
    ∃ chunk ∈ chart.chunks, chunk.data.outer.Contains point := by
  simp only [DomainChart.Valid, DomainChart.validB,
    Bool.and_eq_true] at hvalid
  rcases hvalid with ⟨⟨⟨_, _⟩, _⟩, htrace⟩
  rcases chart.trace.exists_leaf_of_audit chart.outer
      (chart.chunks.map fun chunk => chunk.data.outer)
      point htrace hpoint with ⟨rectangle, hrectangle, hcontains⟩
  rcases List.mem_map.mp hrectangle with ⟨chunk, hchunk, rfl⟩
  exact ⟨chunk, hchunk, hcontains⟩

/-! ## The concrete generated coverage certificate -/

/-- The 203 independently reduced coverage chunks, assembled in source-row
order. -/
noncomputable def concreteCoverage : CertifiedCoverage :=
  BryantVerification.Generated.MPFICoverageChunks.certified

/-- Every source row referenced by a coverage chunk is a row of the existing
kernel-audited `ConcreteRows.rows`.  The generated proof uses only membership
under `take`, `drop`, and the original certified-row append spine. -/
theorem concreteCoverage_sourceRows_subset :
    concreteCoverage.sourceRows.Forall
      (fun row => row ∈ ConcreteRows.rows) := by
  exact BryantVerification.Generated.MPFICoverageChunks.certified_sourceRows_subset_concrete

/-- A certified chart plus the generated root-reference proof returns an
actual concrete source row covering every point of the chart rectangle. -/
theorem CertifiedDomainChart.exists_concreteRow_covering
    (chart : CertifiedDomainChart)
    (hsubset : chart.data.chunks.Forall fun chunk =>
      chunk.data.groups.Forall fun group =>
        group ∈ concreteCoverage.groups)
    (point : FrozenAtlasPoint) (hpoint : chart.data.outer.Contains point) :
    ∃ row ∈ ConcreteRows.rows, Covers row.toBox point := by
  rcases chart.data.exists_chunk_of_valid chart.valid point hpoint with
    ⟨chunk, hchunk, hchunkPoint⟩
  rcases chunk.data.exists_group_of_valid chunk.valid point hchunkPoint with
    ⟨group, hgroup, hgroupPoint⟩
  have hchunkSubset := List.forall_iff_forall_mem.mp hsubset chunk hchunk
  have hgroupGlobal :=
    List.forall_iff_forall_mem.mp hchunkSubset group hgroup
  rcases concreteCoverage.exists_sourceRow_covering group hgroupGlobal
      point hgroupPoint with ⟨row, hrow, hcover⟩
  have hrowConcrete := List.forall_iff_forall_mem.mp
    concreteCoverage_sourceRows_subset row hrow
  exact ⟨row, hrowConcrete, hcover⟩

/-! ## The exact intended three-chart domain -/

/-- The intended frozen-atlas domain used by the external certificate:
`n ∈ [3,6]`, together with the tip, blend, or inverse-radius coordinate
range. -/
def IntendedDomain : Set FrozenAtlasPoint := fun point =>
  (point.chartId = 0 ∧ 3 ≤ point.n ∧ point.n ≤ 6 ∧
      0 ≤ point.coordinate ∧ point.coordinate ≤ 8) ∨
  (point.chartId = 1 ∧ 3 ≤ point.n ∧ point.n ≤ 6 ∧
      8 ≤ point.coordinate ∧ point.coordinate ≤ 12) ∨
  (point.chartId = 2 ∧ 3 ≤ point.n ∧ point.n ≤ 6 ∧
      (1 / 400 : ℝ) ≤ point.coordinate ∧
      point.coordinate ≤ (1 / 12 : ℝ))

private theorem intended_chart0_contains
    (point : FrozenAtlasPoint)
    (h : point.chartId = 0 ∧ 3 ≤ point.n ∧ point.n ≤ 6 ∧
      0 ≤ point.coordinate ∧ point.coordinate ≤ 8) :
    BryantVerification.Generated.MPFIDomainCoverageChunks.chart0.data.outer.Contains
      point := by
  rcases h with ⟨hchart, hnLower, hnUpper, hcLower, hcUpper⟩
  norm_num [RawRectangle.Contains,
    BryantVerification.Generated.MPFIDomainCoverageChunks.chart0,
    CertifiedDomainChart.ofBoolAudit,
    BryantVerification.Generated.MPFIDomainCoverageChunks.chart0Data,
    BryantVerification.Generated.MPFIDomainCoverageChunks.chart0Outer,
    binary64Rat, binary64Scaled, ScaledDyadic.toRat] at ⊢
  exact ⟨hchart, hnLower, hnUpper, hcLower, hcUpper⟩

private theorem intended_chart1_contains
    (point : FrozenAtlasPoint)
    (h : point.chartId = 1 ∧ 3 ≤ point.n ∧ point.n ≤ 6 ∧
      8 ≤ point.coordinate ∧ point.coordinate ≤ 12) :
    BryantVerification.Generated.MPFIDomainCoverageChunks.chart1.data.outer.Contains
      point := by
  rcases h with ⟨hchart, hnLower, hnUpper, hcLower, hcUpper⟩
  norm_num [RawRectangle.Contains,
    BryantVerification.Generated.MPFIDomainCoverageChunks.chart1,
    CertifiedDomainChart.ofBoolAudit,
    BryantVerification.Generated.MPFIDomainCoverageChunks.chart1Data,
    BryantVerification.Generated.MPFIDomainCoverageChunks.chart1Outer,
    binary64Rat, binary64Scaled, ScaledDyadic.toRat] at ⊢
  exact ⟨hchart, hnLower, hnUpper, hcLower, hcUpper⟩

private theorem intended_chart2_contains
    (point : FrozenAtlasPoint)
    (h : point.chartId = 2 ∧ 3 ≤ point.n ∧ point.n ≤ 6 ∧
      (1 / 400 : ℝ) ≤ point.coordinate ∧
      point.coordinate ≤ (1 / 12 : ℝ)) :
    BryantVerification.Generated.MPFIDomainCoverageChunks.chart2.data.outer.Contains
      point := by
  rcases h with ⟨hchart, hnLower, hnUpper, hcLower, hcUpper⟩
  norm_num [RawRectangle.Contains,
    BryantVerification.Generated.MPFIDomainCoverageChunks.chart2,
    CertifiedDomainChart.ofBoolAudit,
    BryantVerification.Generated.MPFIDomainCoverageChunks.chart2Data,
    BryantVerification.Generated.MPFIDomainCoverageChunks.chart2Outer,
    binary64Rat, binary64Scaled, ScaledDyadic.toRat] at ⊢
  exact ⟨hchart, hnLower, hnUpper, le_trans (by norm_num) hcLower,
    le_trans hcUpper (by norm_num)⟩

/-- The concrete generated MPFI boxes cover the complete intended disjoint
union of the tip, blend, and tail chart rectangles. -/
theorem concrete_rowsCover_intended :
    RowsCover ConcreteRows.asSet IntendedDomain := by
  intro point hpoint
  rcases hpoint with htip | hblend | htail
  · rcases BryantVerification.Generated.MPFIDomainCoverageChunks.chart0
        |>.exists_concreteRow_covering
          BryantVerification.Generated.MPFIDomainCoverageChunks.chart0GroupsSubset
          point (intended_chart0_contains point htip) with
      ⟨row, hrow, hcover⟩
    refine ⟨row.toBox, ?_, hcover⟩
    rw [ConcreteRows.asSet]
    simp only [Finset.mem_coe, List.mem_toFinset, ConcreteRows.boxes,
      List.mem_map]
    exact ⟨row, hrow, rfl⟩
  · rcases BryantVerification.Generated.MPFIDomainCoverageChunks.chart1
        |>.exists_concreteRow_covering
          BryantVerification.Generated.MPFIDomainCoverageChunks.chart1GroupsSubset
          point (intended_chart1_contains point hblend) with
      ⟨row, hrow, hcover⟩
    refine ⟨row.toBox, ?_, hcover⟩
    rw [ConcreteRows.asSet]
    simp only [Finset.mem_coe, List.mem_toFinset, ConcreteRows.boxes,
      List.mem_map]
    exact ⟨row, hrow, rfl⟩
  · rcases BryantVerification.Generated.MPFIDomainCoverageChunks.chart2
        |>.exists_concreteRow_covering
          BryantVerification.Generated.MPFIDomainCoverageChunks.chart2GroupsSubset
          point (intended_chart2_contains point htail) with
      ⟨row, hrow, hcover⟩
    refine ⟨row.toBox, ?_, hcover⟩
    rw [ConcreteRows.asSet]
    simp only [Finset.mem_coe, List.mem_toFinset, ConcreteRows.boxes,
      List.mem_map]
    exact ⟨row, hrow, rfl⟩

end MPFIRowCoverage
end MPFIKernel
end BryantVerification
