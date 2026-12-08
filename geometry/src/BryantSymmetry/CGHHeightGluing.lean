import BryantSymmetry.SteadyUniformLimit
import BryantSymmetry.CGHChartCover

/-! Gluing across axial heights and the sign of the limit axis.

* `cylVector_axis`, `cylVector_sub_smul`: the reading on the cylinder is linear, and the
  coordinates of the axial field read as `(0, 1)`.
* `chartCylField_axial_glue_diag`: the gluing along an axial interval for charts reading one
  diagonal sequence.
* `cgh_reading_all_heights`: if the glued field is read at one axial height, it is read at
  every height joined to it by an axial segment covered by the working domains of the charts.
* `cgh_limit_vector_eq_diag`: the limit vectors of two charts reading one diagonal sequence
  agree at a common point.
* `cgh_axis_sign_eq_of_overlap`: two charts in which the axes converge to `s₁√C` and `s₂√C`
  times the axial field have `s₁ = s₂` as soon as they share a point.
* `chart_region_isOpen`: the points of space-time whose chart point lies in the interior of
  the compact set of a chart form an open set.
* `exists_common_sign`: signs attached to open sets that agree on overlaps are one sign on a
  connected set covered by them. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter MeasureTheory Metric
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open DifferentialGeometry.Geometry.Metric DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.CylinderGradient
open BryantVerification.ParabolicLp BryantVerification.Killing
open BryantVerification.CGHCoordinates BryantVerification.UpstreamAdapter BryantVerification.Symmetry
open BryantVerification.CylinderVector BryantVerification.Angular
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "E2" => EuclideanSpace ℝ (Fin 2)
local notation "ST" => WithLp 2 (ℝ × E3)
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩
private local instance : MeasurableSpace SpatialNeckSphere := borel SpatialNeckSphere
private local instance : BorelSpace SpatialNeckSphere := ⟨rfl⟩
private local instance : ∀ y : SpatialNeckSphere, NormedAddCommGroup (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (EuclideanSpace ℝ (Fin 2)))
private local instance : ∀ y : SpatialNeckSphere, NormedSpace ℝ (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (EuclideanSpace ℝ (Fin 2)))

attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

section Cylinder

variable {N : Type*} [TopologicalSpace N] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) N]
  [IsManifold I3 ∞ N] [T2Space N]

attribute [local instance] cghSupCharted cghSup_isManifold

variable (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N)

omit [T2Space N] in
/-- **The coordinates of the axial field read as `(0, 1)` on the cylinder.** -/
theorem cylVector_axis (α : N) {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) :
    (cylVector e α y (localVectorCoordinates α (supAxisField e) y) : E2 × ℝ) =
      ((0 : E2), (1 : ℝ)) := by
  have hA := trivFromE_localVectorCoordinates α (supAxisField e) hy
  have hsup : r17EuclideanEquiv (supAxisField e ((extChartAt (model 3) α).symm y)) =
      classifiedAxisField e ((extChartAt (model 3) α).symm y) := by
    have ht := pullbackVector_transport (cghSupEquiv N) (classifiedAxisField e)
      ((extChartAt (model 3) α).symm y)
    rw [cghSupEquiv_mfderiv] at ht
    exact ht
  unfold cylVector
  rw [hA, hsup]
  exact pullbackVector_transport e.symm CylinderVector.axisSection
    ((extChartAt (model 3) α).symm y)

omit [T2Space N] in
/-- The reading on the cylinder is linear in the vector. -/
theorem cylVector_sub_smul (α : N) (y u w : Model 3) (c : ℝ) :
    (cylVector e α y (u - c • w) : E2 × ℝ) =
      (cylVector e α y u : E2 × ℝ) - c • (cylVector e α y w : E2 × ℝ) := by
  unfold cylVector
  simp only [map_sub, map_smul]

omit [IsManifold I3 ∞ N] [T2Space N] in
/-- The points of space-time whose chart point lies in the interior of a set form an open
set. -/
theorem chart_region_isOpen (α : N) (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3)
    (K : Set ST) :
    IsOpen {q : ℝ × SpatialNeckCylinder | e q.2 ∈ (chartAt (Model 3) α).source ∧
      (shiftedRealHomeomorph b τ y₀).symm (q.1, extChartAt (model 3) α (e q.2)) ∈
        interior K} := by
  have hsrcE : (extChartAt (model 3) α).source = (chartAt (Model 3) α).source :=
    extChartAt_source (I := model 3) α
  have hec : Continuous (fun q : ℝ × SpatialNeckCylinder => e q.2) :=
    e.continuous.comp continuous_snd
  have hU : IsOpen {q : ℝ × SpatialNeckCylinder | e q.2 ∈ (chartAt (Model 3) α).source} :=
    (chartAt (Model 3) α).open_source.preimage hec
  have hΦ : ContinuousOn (fun q : ℝ × SpatialNeckCylinder =>
      (shiftedRealHomeomorph b τ y₀).symm (q.1, extChartAt (model 3) α (e q.2)))
      {q : ℝ × SpatialNeckCylinder | e q.2 ∈ (chartAt (Model 3) α).source} :=
    (shiftedRealHomeomorph b τ y₀).symm.continuous.comp_continuousOn
      (continuous_fst.continuousOn.prodMk
        ((continuousOn_extChartAt (I := model 3) α).comp hec.continuousOn
          (fun p hp => by rw [hsrcE]; exact hp)))
  exact hΦ.isOpen_inter_preimage hU isOpen_interior (t := interior K)

end Cylinder

/-- **One sign on a connected set.** Signs attached to open sets of a space and agreeing on
overlaps inside a connected set covered by these open sets are one and the same sign for
all the open sets meeting it. -/
theorem exists_common_sign {α ι : Type*} [TopologicalSpace α] {Ω : Set α}
    (hΩ : IsPreconnected Ω) (O : ι → Set α) (hO : ∀ i, IsOpen (O i)) (sg : ι → ℝ) (s : Set ι)
    (hsg : ∀ i ∈ s, sg i = 1 ∨ sg i = -1) (hcov : Ω ⊆ ⋃ i ∈ s, O i)
    (hov : ∀ i ∈ s, ∀ j ∈ s, (Ω ∩ (O i ∩ O j)).Nonempty → sg i = sg j) :
    ∃ σ : ℝ, (σ = 1 ∨ σ = -1) ∧ ∀ i ∈ s, (Ω ∩ O i).Nonempty → sg i = σ := by
  have hu : IsOpen (⋃ i ∈ {i | i ∈ s ∧ sg i = 1}, O i) :=
    isOpen_biUnion fun i _ => hO i
  have hv : IsOpen (⋃ i ∈ {i | i ∈ s ∧ sg i = -1}, O i) :=
    isOpen_biUnion fun i _ => hO i
  have hsub : Ω ⊆ (⋃ i ∈ {i | i ∈ s ∧ sg i = 1}, O i) ∪ ⋃ i ∈ {i | i ∈ s ∧ sg i = -1}, O i := by
    intro x hx
    obtain ⟨i, hi, hxi⟩ := mem_iUnion₂.mp (hcov hx)
    rcases hsg i hi with h1 | h1
    · exact Or.inl (mem_iUnion₂.mpr ⟨i, ⟨hi, h1⟩, hxi⟩)
    · exact Or.inr (mem_iUnion₂.mpr ⟨i, ⟨hi, h1⟩, hxi⟩)
  have hdisj : Ω ∩ ((⋃ i ∈ {i | i ∈ s ∧ sg i = 1}, O i) ∩
      ⋃ i ∈ {i | i ∈ s ∧ sg i = -1}, O i) = ∅ := by
    rw [Set.eq_empty_iff_forall_notMem]
    rintro x ⟨hx, hx1, hx2⟩
    obtain ⟨i, ⟨hi, hi1⟩, hxi⟩ := mem_iUnion₂.mp hx1
    obtain ⟨j, ⟨hj, hj1⟩, hxj⟩ := mem_iUnion₂.mp hx2
    have := hov i hi j hj ⟨x, hx, hxi, hxj⟩
    rw [hi1, hj1] at this
    norm_num at this
  rcases (isPreconnected_iff_subset_of_disjoint.mp hΩ) _ _ hu hv hsub hdisj with h | h
  · refine ⟨1, Or.inl rfl, fun i hi ⟨x, hx, hxi⟩ => ?_⟩
    obtain ⟨j, ⟨hj, hj1⟩, hxj⟩ := mem_iUnion₂.mp (h hx)
    rw [hov i hi j hj ⟨x, hx, hxi, hxj⟩, hj1]
  · refine ⟨-1, Or.inr rfl, fun i hi ⟨x, hx, hxi⟩ => ?_⟩
    obtain ⟨j, ⟨hj, hj1⟩, hxj⟩ := mem_iUnion₂.mp (h hx)
    rw [hov i hi j hj ⟨x, hx, hxi, hxj⟩, hj1]

attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

section Glue

variable {X : PointedFlowSeq.{u,0,0} (I := I3)} {P : PointedRiemannianManifold.{u,0,0} I3}
  {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi) (R : SmoothRiemannianMetric I3 P.M)
  (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
  (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
  (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ P.M)

/-- **The limit vectors of two charts reading one diagonal sequence agree** at a common time
and point of the limit manifold. -/
theorem cgh_limit_vector_eq_diag (U : ∀ k : ℕ, ℝ → SmoothVectorField (SourceDomain Phi k))
    {τ₁ τ₂ : ℝ} {α₁ α₂ : P.M} {y₁ y₂ : Model 3} {b₁ b₂ : OrthonormalBasis (Fin 3) ℝ E3}
    (a₁ : CGHCommonCoefficients Phi R bf hsrc htgt co τ₁ α₁ y₁ b₁)
    (a₂ : CGHCommonCoefficients Phi R bf hsrc htgt co τ₂ α₂ y₂ b₂)
    {μ : ℕ → ℕ} (hμ : StrictMono μ)
    {z₁ z₂ : ST} (hz₁ : z₁ ∈ parabolicCylinder a₁.outer) (hz₂ : z₂ ∈ parabolicCylinder a₂.outer)
    {w₁ w₂ : Model 3}
    (h₁ : Tendsto (fun n => localVectorCoordinates (a₁.center (μ n - a₁.start))
      (U (co.φ (a₁.start + (μ n - a₁.start))) (shiftedRealCoordinates b₁ τ₁ y₁ z₁).1)
      (shiftedRealCoordinates b₁ τ₁ y₁ z₁).2) atTop (𝓝 w₁))
    (h₂ : Tendsto (fun n => localVectorCoordinates (a₂.center (μ n - a₂.start))
      (U (co.φ (a₂.start + (μ n - a₂.start))) (shiftedRealCoordinates b₂ τ₂ y₂ z₂).1)
      (shiftedRealCoordinates b₂ τ₂ y₂ z₂).2) atTop (𝓝 w₂))
    (ht : (shiftedRealCoordinates b₁ τ₁ y₁ z₁).1 = (shiftedRealCoordinates b₂ τ₂ y₂ z₂).1)
    (hpt : (extChartAt (model 3) α₁).symm (shiftedRealCoordinates b₁ τ₁ y₁ z₁).2 =
      (extChartAt (model 3) α₂).symm (shiftedRealCoordinates b₂ τ₂ y₂ z₂).2) :
    (trivFromE (model 3) α₁ ((extChartAt (model 3) α₁).symm
        (shiftedRealCoordinates b₁ τ₁ y₁ z₁).2) w₁ : Model 3) =
      trivFromE (model 3) α₂ ((extChartAt (model 3) α₂).symm
        (shiftedRealCoordinates b₂ τ₂ y₂ z₂).2) w₂ := by
  have hge : ∀ n, max a₁.start a₂.start ≤ μ (n + max a₁.start a₂.start) := fun n =>
    (Nat.le_add_left _ n).trans (hμ.id_le _)
  have hs₁ : a₁.start ≤ max a₁.start a₂.start := le_max_left _ _
  have hs₂ : a₂.start ≤ max a₁.start a₂.start := le_max_right _ _
  refine cgh_limit_vector_eq Phi R bf hsrc htgt co U a₁ a₂
    (μ := fun n => μ (n + max a₁.start a₂.start) - max a₁.start a₂.start)
    (N := max a₁.start a₂.start) hs₁ hs₂ hz₁ hz₂ ?_ ?_ ht hpt
  · refine tendsto_reindex (fun k => localVectorCoordinates (a₁.center k)
      (U (co.φ (a₁.start + k)) (shiftedRealCoordinates b₁ τ₁ y₁ z₁).1)
      (shiftedRealCoordinates b₁ τ₁ y₁ z₁).2) (σ := fun n => μ n - a₁.start)
      (σ' := fun n => μ (n + max a₁.start a₂.start) - max a₁.start a₂.start +
        max a₁.start a₂.start - a₁.start)
      (ρ := fun n => n + max a₁.start a₂.start) (tendsto_add_atTop_nat _) (fun n => ?_) h₁
    have h3 := hge n
    show μ (n + max a₁.start a₂.start) - max a₁.start a₂.start + max a₁.start a₂.start -
      a₁.start = μ (n + max a₁.start a₂.start) - a₁.start
    omega
  · refine tendsto_reindex (fun k => localVectorCoordinates (a₂.center k)
      (U (co.φ (a₂.start + k)) (shiftedRealCoordinates b₂ τ₂ y₂ z₂).1)
      (shiftedRealCoordinates b₂ τ₂ y₂ z₂).2) (σ := fun n => μ n - a₂.start)
      (σ' := fun n => μ (n + max a₁.start a₂.start) - max a₁.start a₂.start +
        max a₁.start a₂.start - a₂.start)
      (ρ := fun n => n + max a₁.start a₂.start) (tendsto_add_atTop_nat _) (fun n => ?_) h₂
    have h3 := hge n
    show μ (n + max a₁.start a₂.start) - max a₁.start a₂.start + max a₁.start a₂.start -
      a₂.start = μ (n + max a₁.start a₂.start) - a₂.start
    omega

/-- **Two charts sharing a point have the same sign of the limit axis.** If in two charts
reading one diagonal sequence the coordinates of fields `Z` converge, at chart points over the
same time and the same point of the limit manifold, to `s₁√C` and `s₂√C` times the coordinates
of the axial field, then `s₁ = s₂`. -/
theorem cgh_axis_sign_eq_of_overlap (Z : ∀ k : ℕ, ℝ → SmoothVectorField (SourceDomain Phi k))
    {τ₁ τ₂ : ℝ} {α₁ α₂ : P.M} {y₁ y₂ : Model 3} {b₁ b₂ : OrthonormalBasis (Fin 3) ℝ E3}
    (a₁ : CGHCommonCoefficients Phi R bf hsrc htgt co τ₁ α₁ y₁ b₁)
    (a₂ : CGHCommonCoefficients Phi R bf hsrc htgt co τ₂ α₂ y₂ b₂)
    {μ : ℕ → ℕ} (hμ : StrictMono μ)
    {z₁ z₂ : ST} (hz₁ : z₁ ∈ parabolicCylinder a₁.outer) (hz₂ : z₂ ∈ parabolicCylinder a₂.outer)
    {s₁ s₂ Cc : ℝ} (hC : 0 < Cc)
    (h₁ : Tendsto (fun n => localVectorCoordinates (a₁.center (μ n - a₁.start))
      (Z (co.φ (a₁.start + (μ n - a₁.start))) (shiftedRealCoordinates b₁ τ₁ y₁ z₁).1)
      (shiftedRealCoordinates b₁ τ₁ y₁ z₁).2) atTop
      (𝓝 ((s₁ * Real.sqrt Cc) • localVectorCoordinates α₁ (supAxisField e)
        (shiftedRealCoordinates b₁ τ₁ y₁ z₁).2)))
    (h₂ : Tendsto (fun n => localVectorCoordinates (a₂.center (μ n - a₂.start))
      (Z (co.φ (a₂.start + (μ n - a₂.start))) (shiftedRealCoordinates b₂ τ₂ y₂ z₂).1)
      (shiftedRealCoordinates b₂ τ₂ y₂ z₂).2) atTop
      (𝓝 ((s₂ * Real.sqrt Cc) • localVectorCoordinates α₂ (supAxisField e)
        (shiftedRealCoordinates b₂ τ₂ y₂ z₂).2)))
    (ht : (shiftedRealCoordinates b₁ τ₁ y₁ z₁).1 = (shiftedRealCoordinates b₂ τ₂ y₂ z₂).1)
    (hpt : (extChartAt (model 3) α₁).symm (shiftedRealCoordinates b₁ τ₁ y₁ z₁).2 =
      (extChartAt (model 3) α₂).symm (shiftedRealCoordinates b₂ τ₂ y₂ z₂).2) :
    s₁ = s₂ := by
  have hy₁ := (cgh_common_chart_point Phi R bf hsrc htgt co α₁ y₁ b₁ a₁ 0 z₁ hz₁).1
  have hy₂ := (cgh_common_chart_point Phi R bf hsrc htgt co α₂ y₂ b₂ a₂ 0 z₂ hz₂).1
  have hv := cgh_limit_vector_eq_diag Phi R bf hsrc htgt co Z a₁ a₂ hμ hz₁ hz₂ h₁ h₂ ht hpt
  rw [map_smul, map_smul, trivFromE_localVectorCoordinates α₁ (supAxisField e) hy₁,
    trivFromE_localVectorCoordinates α₂ (supAxisField e) hy₂] at hv
  have hax : (supAxisField e ((extChartAt (model 3) α₁).symm
      (shiftedRealCoordinates b₁ τ₁ y₁ z₁).2) : Model 3) =
      supAxisField e ((extChartAt (model 3) α₂).symm (shiftedRealCoordinates b₂ τ₂ y₂ z₂).2) :=
    congrArg (fun Xp : P.M => (supAxisField e Xp : Model 3)) hpt
  have hne : (supAxisField e ((extChartAt (model 3) α₂).symm
      (shiftedRealCoordinates b₂ τ₂ y₂ z₂).2) : Model 3) ≠ 0 := by
    intro h0
    have hc := cylVector_axis e α₂ hy₂
    unfold cylVector at hc
    rw [trivFromE_localVectorCoordinates α₂ (supAxisField e) hy₂] at hc
    have h0' : supAxisField e ((extChartAt (model 3) α₂).symm
        (shiftedRealCoordinates b₂ τ₂ y₂ z₂).2) = 0 := h0
    rw [h0', map_zero, map_zero] at hc
    have h1 := congrArg Prod.snd hc
    exact zero_ne_one h1
  rw [hax] at hv
  have h3 := smul_left_injective ℝ hne hv
  exact mul_right_cancel₀ (Real.sqrt_pos.mpr hC).ne' h3

/-- **Gluing along the axis, along a diagonal sequence.** A family of common charts reading the
CGH indices `co.φ (μ n)` of one increasing sequence, with
limits `v i` that are axially invariant in their working domains. Along an axial interval
`{θ} × D` with `D` connected, every point of which lies in the working domain of some chart of
the family, the field on the cylinder is constant: its values at two points of the interval,
read in any two charts whose working domains contain them, coincide. -/
theorem chartCylField_axial_glue_diag {ι : Type*}
    (U : ∀ k : ℕ, ℝ → SmoothVectorField (SourceDomain Phi k))
    (τ : ι → ℝ) (α : ι → P.M) (y₀ : ι → Model 3) (b : ι → OrthonormalBasis (Fin 3) ℝ E3)
    (a : ∀ i, CGHCommonCoefficients Phi R bf hsrc htgt co (τ i) (α i) (y₀ i) (b i))
    (K : ι → Set ST) (v : ι → ST → Model 3) {μ : ℕ → ℕ} (hμ : StrictMono μ)
    (s : Set ι) (hK : ∀ i ∈ s, K i ⊆ parabolicCylinder (a i).outer)
    (hconv : ∀ i ∈ s, ∀ z ∈ K i, Tendsto (fun n => localVectorCoordinates
      ((a i).center (μ n - (a i).start))
      (U (co.φ ((a i).start + (μ n - (a i).start)))
        (shiftedRealCoordinates (b i) (τ i) (y₀ i) z).1)
      (shiftedRealCoordinates (b i) (τ i) (y₀ i) z).2) atTop (𝓝 (v i z)))
    (hinv : ∀ i ∈ s, ∀ (θ : SpatialNeckSphere) (q : ℝ × Model 3) (r₁ : ℝ),
      (∀ r ∈ Icc (0:ℝ) 1, q + (r*r₁) • axialDir ∈ (cylStraightening e (α i) θ).domain
        (modelDomain (b i) (τ i) (y₀ i) (K i) (cylStraightening e (α i) θ).O)) →
      (cylStraightening e (α i) θ).field
        (fun x => v i ((shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm x)) (q + r₁ • axialDir) =
      (cylStraightening e (α i) θ).field
        (fun x => v i ((shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm x)) q)
    {t : ℝ} {θ : SpatialNeckSphere} {D : Set ℝ} (hD : IsPreconnected D)
    (hcov : ∀ z ∈ D, ∃ i ∈ s, (t, cylCoord θ (θ, z)) ∈ (cylStraightening e (α i) θ).domain
      (modelDomain (b i) (τ i) (y₀ i) (K i) (cylStraightening e (α i) θ).O))
    {z₁ z₂ : ℝ} (hz₁ : z₁ ∈ D) (hz₂ : z₂ ∈ D) {i₁ i₂ : ι} (hi₁ : i₁ ∈ s) (hi₂ : i₂ ∈ s)
    (hp₁ : (t, cylCoord θ (θ, z₁)) ∈ (cylStraightening e (α i₁) θ).domain
      (modelDomain (b i₁) (τ i₁) (y₀ i₁) (K i₁) (cylStraightening e (α i₁) θ).O))
    (hp₂ : (t, cylCoord θ (θ, z₂)) ∈ (cylStraightening e (α i₂) θ).domain
      (modelDomain (b i₂) (τ i₂) (y₀ i₂) (K i₂) (cylStraightening e (α i₂) θ).O)) :
    chartCylField e (α i₁) θ (b i₁) (τ i₁) (y₀ i₁) (v i₁) (t, cylCoord θ (θ, z₁)) =
      chartCylField e (α i₂) θ (b i₂) (τ i₂) (y₀ i₂) (v i₂) (t, cylCoord θ (θ, z₂)) := by
  classical
  have : Nonempty ι := ⟨i₁⟩
  choose! idx hidx using hcov
  -- the field read in the chosen chart
  let F : ℝ → E2 × ℝ := fun z => chartCylField e (α (idx z)) θ (b (idx z)) (τ (idx z))
    (y₀ (idx z)) (v (idx z)) (t, cylCoord θ (θ, z))
  -- independence of the chart at one point
  have hA : ∀ z ∈ D, ∀ i ∈ s, (t, cylCoord θ (θ, z)) ∈ (cylStraightening e (α i) θ).domain
      (modelDomain (b i) (τ i) (y₀ i) (K i) (cylStraightening e (α i) θ).O) →
      chartCylField e (α i) θ (b i) (τ i) (y₀ i) (v i) (t, cylCoord θ (θ, z)) = F z := by
    intro z hz i hi hp
    exact chartCylField_eq_of_charts_diag Phi R bf hsrc htgt co e U (a i) (a (idx z)) hμ
      (hK i hi) (hK _ (hidx z hz).1) (hconv i hi) (hconv _ (hidx z hz).1)
      hp (hidx z hz).2 rfl
  -- local constancy
  have hloc : ∀ z ∈ D, ∃ ε > 0, ∀ z' ∈ D, |z' - z| < ε → F z' = F z := by
    intro z hz
    have hi := (hidx z hz).1
    have hp := (hidx z hz).2
    have hopen := (cylStraightening e (α (idx z)) θ).isOpen_domain
      (isOpen_modelDomain (b (idx z)) (τ (idx z)) (y₀ (idx z)) (K (idx z))
        (cylStraightening e (α (idx z)) θ).isOpen_O)
    obtain ⟨ε, hε, hball⟩ := Metric.isOpen_iff.mp hopen _ hp
    refine ⟨ε, hε, fun z' hz' hlt => ?_⟩
    have hseg : ∀ r ∈ Icc (0:ℝ) 1,
        ((t, cylCoord θ (θ, z)) + (r*(z'-z)) • axialDir : ℝ × Model 3) ∈
          (cylStraightening e (α (idx z)) θ).domain (modelDomain (b (idx z)) (τ (idx z))
            (y₀ (idx z)) (K (idx z)) (cylStraightening e (α (idx z)) θ).O) := by
      intro r hr
      apply hball
      rw [mem_ball, dist_eq_norm, add_sub_cancel_left, norm_smul, norm_axialDir, mul_one,
        Real.norm_eq_abs, abs_mul, abs_of_nonneg hr.1]
      exact lt_of_le_of_lt (mul_le_of_le_one_left (abs_nonneg _) hr.2) hlt
    have hpt : ((t, cylCoord θ (θ, z)) + (z'-z) • axialDir : ℝ × Model 3) =
        (t, cylCoord θ (θ, z')) := by
      have hc : cylCoord θ (θ, z') = cylCoord θ (θ, z) + (z'-z) • localModelBasis 2 := by
        have := planeAxisCoord_axis (extChartAt (𝓡 2) θ θ) z (z'-z)
        rw [add_sub_cancel] at this
        exact this
      rw [hc]
      simp [axialDir]
    have hp' : (t, cylCoord θ (θ, z')) ∈ (cylStraightening e (α (idx z)) θ).domain
        (modelDomain (b (idx z)) (τ (idx z)) (y₀ (idx z)) (K (idx z))
          (cylStraightening e (α (idx z)) θ).O) := by
      have h1 := hseg 1 ⟨zero_le_one, le_rfl⟩
      rw [one_mul, hpt] at h1
      exact h1
    have hfield := hinv _ hi θ (t, cylCoord θ (θ, z)) (z'-z) hseg
    have hax := chartCylField_axial e hseg hfield
    have hc : cylCoord θ (θ, z) + (z'-z) • localModelBasis 2 = cylCoord θ (θ, z') := by
      have := planeAxisCoord_axis (extChartAt (𝓡 2) θ θ) z (z'-z)
      rw [add_sub_cancel] at this
      exact this.symm
    rw [hc] at hax
    exact (hA z' hz' _ hi hp').symm.trans hax
  have hconst := eq_of_locally_constant_on hD hloc hz₁ hz₂
  exact (hA z₁ hz₁ i₁ hi₁ hp₁).trans (hconst.trans (hA z₂ hz₂ i₂ hi₂ hp₂).symm)

/-- **The glued field is read at every height.** Suppose the readings of the chart limits at
the axial height `ζ₀` are a field `F`. If the axial segment from the height `ζ` to `ζ₀` over
`(t, θ)` is covered by the interiors of the compact sets of charts of the family, then every
chart of the family whose compact set has the point over `(t, θ, ζ)` in its interior reads
`F t θ` there. -/
theorem cgh_reading_all_heights {ι : Type*}
    (U : ∀ k : ℕ, ℝ → SmoothVectorField (SourceDomain Phi k))
    (τ : ι → ℝ) (α : ι → P.M) (y₀ : ι → Model 3) (b : ι → OrthonormalBasis (Fin 3) ℝ E3)
    (a : ∀ i, CGHCommonCoefficients Phi R bf hsrc htgt co (τ i) (α i) (y₀ i) (b i))
    (K : ι → Set ST) (v : ι → ST → Model 3) {μ : ℕ → ℕ} (hμ : StrictMono μ)
    (s : Set ι) (hK : ∀ i ∈ s, K i ⊆ parabolicCylinder (a i).outer)
    (hconv : ∀ i ∈ s, ∀ z ∈ K i, Tendsto (fun n => localVectorCoordinates
      ((a i).center (μ n - (a i).start))
      (U (co.φ ((a i).start + (μ n - (a i).start)))
        (shiftedRealCoordinates (b i) (τ i) (y₀ i) z).1)
      (shiftedRealCoordinates (b i) (τ i) (y₀ i) z).2) atTop (𝓝 (v i z)))
    (hinv : ∀ i ∈ s, ∀ (θ : SpatialNeckSphere) (q : ℝ × Model 3) (r₁ : ℝ),
      (∀ r ∈ Icc (0:ℝ) 1, q + (r*r₁) • axialDir ∈ (cylStraightening e (α i) θ).domain
        (modelDomain (b i) (τ i) (y₀ i) (K i) (cylStraightening e (α i) θ).O)) →
      (cylStraightening e (α i) θ).field
        (fun x => v i ((shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm x)) (q + r₁ • axialDir) =
      (cylStraightening e (α i) θ).field
        (fun x => v i ((shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm x)) q)
    {F : ℝ → SpatialNeckSphere → E2 × ℝ} {ζ₀ : ℝ}
    (hread : ∀ (t : ℝ) (θ : SpatialNeckSphere), ∀ i ∈ s,
      e (θ, ζ₀) ∈ (chartAt (Model 3) (α i)).source →
      (shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm
        (t, extChartAt (model 3) (α i) (e (θ, ζ₀))) ∈ interior (K i) →
      chartCylField e (α i) θ (b i) (τ i) (y₀ i) (v i) (t, cylCoord θ (θ, ζ₀)) = F t θ)
    {t : ℝ} {θ : SpatialNeckSphere} {ζ : ℝ}
    (hseg : ∀ ζ' ∈ uIcc ζ ζ₀, ∃ i ∈ s, e (θ, ζ') ∈ (chartAt (Model 3) (α i)).source ∧
      (shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm
        (t, extChartAt (model 3) (α i) (e (θ, ζ'))) ∈ interior (K i))
    {i : ι} (hi : i ∈ s) (h1 : e (θ, ζ) ∈ (chartAt (Model 3) (α i)).source)
    (h2 : (shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm
      (t, extChartAt (model 3) (α i) (e (θ, ζ))) ∈ interior (K i)) :
    chartCylField e (α i) θ (b i) (τ i) (y₀ i) (v i) (t, cylCoord θ (θ, ζ)) = F t θ := by
  obtain ⟨j, hj, hj1, hj2⟩ := hseg ζ₀ right_mem_uIcc
  have hg := chartCylField_axial_glue_diag Phi R bf hsrc htgt co e U τ α y₀ b a K v hμ s hK
    hconv hinv (t := t) (θ := θ) isPreconnected_uIcc
    (fun ζ' hζ' => by
      obtain ⟨i', hi', h1', h2'⟩ := hseg ζ' hζ'
      exact ⟨i', hi', mem_workingDomain e h1' h2'⟩)
    left_mem_uIcc right_mem_uIcc hi hj (mem_workingDomain e h1 h2) (mem_workingDomain e hj1 hj2)
  exact hg.trans (hread t θ j hj hj1 hj2)

end Glue

end BryantVerification.VectorTransport
