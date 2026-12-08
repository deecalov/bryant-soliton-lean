import BryantSymmetry.ReferenceCylinderVolume

/-! Test functions of the chart weak identity that pair with a field of the manifold.

The weak heat system of a chart is tested against one scalar function per component. For a
smooth field `Z` of the manifold with compact support inside the chart, the functions

`φ_k(z) = χ(t) · (reference density) · ⟨Z, ∂_k⟩_ref`

are smooth with compact support, and for chart coordinates `c` of a vector `X`,
`Σ_k c_k φ_k = χ(t) · (reference density) · ⟨Z, X⟩_ref`. So the sum over the components of
the weak identity pairs the source with `Z` in the reference metric, with the reference
volume: an integral that `chart_slice_integral` computes on the sphere and the axis. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter MeasureTheory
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
open DifferentialGeometry.Integral.Measure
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

section Manifold

variable {N : Type*} [TopologicalSpace N] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) N]
  [IsManifold I3 ∞ N] [T2Space N]

attribute [local instance] cghSupCharted cghSup_isManifold

variable (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N)

/-- The space part of the test function of the component `k`: the reference density times the
reference inner product of the field `Z` with the `k`-th coordinate vector, in the chart. -/
def chartTestSpace (Z : SmoothVectorField N) (α : N) (k : Fin 3) (y : Model 3) : ℝ :=
  chartDensity (supRefMetric e) α ((extChartAt (model 3) α).symm y) *
    (supRefMetric e).inner ((extChartAt (model 3) α).symm y) (Z ((extChartAt (model 3) α).symm y))
      (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (localModelBasis k)) *
    Set.indicator (extChartAt (model 3) α).target (fun _ => (1 : ℝ)) y

/-- **The pairing.** The sum over the components against chart coordinates `c` is the
reference inner product with the vector of coordinates `c`. -/
theorem chartTestSpace_pairing (Z : SmoothVectorField N) (α : N) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target) (c : Model 3) :
    ∑ k, c k * chartTestSpace e Z α k y =
      chartDensity (supRefMetric e) α ((extChartAt (model 3) α).symm y) *
        (supRefMetric e).inner ((extChartAt (model 3) α).symm y)
          (Z ((extChartAt (model 3) α).symm y))
          (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) c) := by
  have hc : trivFromE (model 3) α ((extChartAt (model 3) α).symm y) c =
      ∑ k, c k • trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (localModelBasis k) := by
    have h := congrArg (trivFromE (model 3) α ((extChartAt (model 3) α).symm y))
      (localModelBasis_sum c)
    simpa only [map_sum, map_smul] using h.symm
  rw [hc, map_sum, Finset.mul_sum]
  refine Finset.sum_congr rfl fun k _ => ?_
  unfold chartTestSpace
  rw [indicator_of_mem hy, mul_one, map_smul, smul_eq_mul]
  ring

/-- The space part vanishes off the image of a set outside which the field vanishes. -/
theorem chartTestSpace_eq_zero (Z : SmoothVectorField N) (α : N) {K : Set N}
    (hZ : ∀ x, x ∉ K → Z x = 0) (k : Fin 3) {y : Model 3}
    (hy : y ∉ (extChartAt (model 3) α) '' K) : chartTestSpace e Z α k y = 0 := by
  unfold chartTestSpace
  by_cases hyt : y ∈ (extChartAt (model 3) α).target
  · have hx : (extChartAt (model 3) α).symm y ∉ K := fun hx =>
      hy ⟨_, hx, (extChartAt (model 3) α).right_inv hyt⟩
    rw [hZ _ hx, map_zero]
    simp
  · rw [indicator_of_notMem hyt, mul_zero]

omit [T2Space N] in
/-- In the chart, the reference inner product with a coordinate vector through the metric
matrix. -/
theorem refInner_coordinate (g : SmoothRiemannianMetric (model 3) N) (Z : SmoothVectorField N)
    (α : N) (k : Fin 3) {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) :
    g.inner ((extChartAt (model 3) α).symm y) (Z ((extChartAt (model 3) α).symm y))
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (localModelBasis k)) =
      ∑ l, localVectorCoordinates α Z y l * localMetricMatrix g α y l k := by
  have h := localMetricMatrix_bilinear g α y (localVectorCoordinates α Z y) (localModelBasis k)
  rw [trivFromE_localVectorCoordinates α Z hy] at h
  rw [← h]
  simp [dotProduct, Matrix.mulVec, localModelBasis, Pi.single_apply]

omit [T2Space N] in
/-- The entries of the metric matrix of a chart are smooth. -/
theorem localMetricMatrix_contDiffAt (g : SmoothRiemannianMetric (model 3) N) (α : N)
    (l k : Fin 3) {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) :
    ContDiffAt ℝ ∞ (fun y => localMetricMatrix g α y l k) y := by
  have hopen : IsOpen (extChartAt (model 3) α).target := isOpen_extChartAt_target (I := model 3) α
  have hM : (fun y => localMetricMatrix g α y l k) = fun y =>
      ∑ j, (∑ i, basisCoordinates i l * chartGramOnE (I := model 3) g α i j y) *
        basisCoordinates j k := by
    funext y
    rw [localMetricMatrix_native]
    simp only [Matrix.mul_apply, Matrix.transpose_apply]
    rfl
  rw [hM]
  exact ContDiffAt.sum fun j _ => (ContDiffAt.sum fun i _ => contDiffAt_const.mul
    ((chartGramOnE_contDiffOn (I := model 3) g α i j).contDiffAt (hopen.mem_nhds hy))).mul
    contDiffAt_const

/-- **The space part is smooth** when the field vanishes off a compact set inside the chart. -/
theorem chartTestSpace_contDiff (Z : SmoothVectorField N) (α : N) {K : Set N}
    (hK : IsCompact K) (hKs : K ⊆ (chartAt (Model 3) α).source)
    (hZ : ∀ x, x ∉ K → Z x = 0) (k : Fin 3) :
    ContDiff ℝ ∞ (chartTestSpace e Z α k) := by
  have hopen : IsOpen (extChartAt (model 3) α).target := isOpen_extChartAt_target (I := model 3) α
  have hsrc : (extChartAt (model 3) α).source = (chartAt (Model 3) α).source :=
    extChartAt_source (I := model 3) α
  have hKc : IsCompact ((extChartAt (model 3) α) '' K) :=
    hK.image_of_continuousOn ((continuousOn_extChartAt (I := model 3) α).mono
      (by rw [hsrc]; exact hKs))
  rw [contDiff_iff_contDiffAt]
  intro y
  by_cases hyt : y ∈ (extChartAt (model 3) α).target
  · have hd : ContDiffAt ℝ ∞ (chartDensityOnE (I := model 3) (supRefMetric e) α) y :=
      (chartDensityOnE_contDiffOn (supRefMetric e) α).contDiffAt (hopen.mem_nhds hyt)
    have hi : ContDiffAt ℝ ∞ (fun y => ∑ l, localVectorCoordinates α Z y l *
        localMetricMatrix (supRefMetric e) α y l k) y :=
      ContDiffAt.sum fun l _ =>
        (contDiffAt_pi.1 (localVectorCoordinates_smoothAt α Z Z.contMDiff hyt) l).mul
          (localMetricMatrix_contDiffAt (supRefMetric e) α l k hyt)
    refine (hd.mul hi).congr_of_eventuallyEq ?_
    filter_upwards [hopen.mem_nhds hyt] with y' hy'
    unfold chartTestSpace
    rw [indicator_of_mem hy', mul_one, refInner_coordinate (supRefMetric e) Z α k hy']
    rfl
  · have hy : y ∉ (extChartAt (model 3) α) '' K := by
      rintro ⟨x, hx, rfl⟩
      exact hyt ((extChartAt (model 3) α).map_source (by rw [hsrc]; exact hKs hx))
    refine (contDiffAt_const (c := (0 : ℝ))).congr_of_eventuallyEq ?_
    filter_upwards [hKc.isClosed.isOpen_compl.mem_nhds hy] with y' hy'
    exact chartTestSpace_eq_zero e Z α hZ k hy'

/-- The test function of the component `k` on space-time. -/
def chartTest (χ : ℝ → ℝ) (Z : SmoothVectorField N) (α : N) (b : OrthonormalBasis (Fin 3) ℝ E3)
    (τ : ℝ) (y₀ : Model 3) (k : Fin 3) (z : ST) : ℝ :=
  χ (shiftedRealCoordinates b τ y₀ z).1 *
    chartTestSpace e Z α k (shiftedRealCoordinates b τ y₀ z).2

/-- The test functions are smooth. -/
theorem chartTest_contDiff {χ : ℝ → ℝ} (hχ : ContDiff ℝ ∞ χ) (Z : SmoothVectorField N) (α : N)
    {K : Set N} (hK : IsCompact K) (hKs : K ⊆ (chartAt (Model 3) α).source)
    (hZ : ∀ x, x ∉ K → Z x = 0) (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3)
    (k : Fin 3) : ContDiff ℝ ∞ (chartTest e χ Z α b τ y₀ k) := by
  have hc : ContDiff ℝ ∞ (shiftedRealCoordinates b τ y₀) := contDiff_shiftedRealCoordinates b τ y₀
  exact (hχ.comp (contDiff_fst.comp hc)).mul
    ((chartTestSpace_contDiff e Z α hK hKs hZ k).comp (contDiff_snd.comp hc))

/-- The test functions vanish off the preimage of the product of the support in time and the
image of the support in space. -/
theorem chartTest_eq_zero (χ : ℝ → ℝ) (Z : SmoothVectorField N) (α : N) {K : Set N}
    (hZ : ∀ x, x ∉ K → Z x = 0) (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3)
    (k : Fin 3) {z : ST}
    (hz : z ∉ (shiftedRealHomeomorph b τ y₀) ⁻¹' (tsupport χ ×ˢ ((extChartAt (model 3) α) '' K))) :
    chartTest e χ Z α b τ y₀ k z = 0 := by
  unfold chartTest
  by_cases ht : (shiftedRealCoordinates b τ y₀ z).1 ∈ tsupport χ
  · have hy : (shiftedRealCoordinates b τ y₀ z).2 ∉ (extChartAt (model 3) α) '' K := fun hy =>
      hz ⟨ht, hy⟩
    rw [chartTestSpace_eq_zero e Z α hZ k hy, mul_zero]
  · rw [image_eq_zero_of_notMem_tsupport ht, zero_mul]

/-- **Compact support of the test functions**, inside the preimage of the product of the
support in time and the image of the support in space. -/
theorem chartTest_support {χ : ℝ → ℝ} (hχc : HasCompactSupport χ) (Z : SmoothVectorField N)
    (α : N) {K : Set N} (hK : IsCompact K) (hKs : K ⊆ (chartAt (Model 3) α).source)
    (hZ : ∀ x, x ∉ K → Z x = 0) (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3)
    (k : Fin 3) :
    HasCompactSupport (chartTest e χ Z α b τ y₀ k) ∧
      tsupport (chartTest e χ Z α b τ y₀ k) ⊆
        (shiftedRealHomeomorph b τ y₀) ⁻¹' (tsupport χ ×ˢ ((extChartAt (model 3) α) '' K)) := by
  have hsrc : (extChartAt (model 3) α).source = (chartAt (Model 3) α).source :=
    extChartAt_source (I := model 3) α
  have hKc : IsCompact ((extChartAt (model 3) α) '' K) :=
    hK.image_of_continuousOn ((continuousOn_extChartAt (I := model 3) α).mono
      (by rw [hsrc]; exact hKs))
  have hS : IsCompact ((shiftedRealHomeomorph b τ y₀) ⁻¹'
      (tsupport χ ×ˢ ((extChartAt (model 3) α) '' K))) :=
    (shiftedRealHomeomorph b τ y₀).isCompact_preimage.mpr (hχc.isCompact.prod hKc)
  refine ⟨HasCompactSupport.intro hS fun z hz => chartTest_eq_zero e χ Z α hZ b τ y₀ k hz, ?_⟩
  refine closure_minimal (fun z hz => ?_) hS.isClosed
  by_contra hcon
  exact hz (chartTest_eq_zero e χ Z α hZ b τ y₀ k hcon)

/-- **The pairing on space-time.** -/
theorem chartTest_pairing (χ : ℝ → ℝ) (Z : SmoothVectorField N) (α : N)
    (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3) {z : ST}
    (hy : (shiftedRealCoordinates b τ y₀ z).2 ∈ (extChartAt (model 3) α).target) (c : Model 3) :
    ∑ k, c k * chartTest e χ Z α b τ y₀ k z =
      χ (shiftedRealCoordinates b τ y₀ z).1 *
        (chartDensity (supRefMetric e) α
            ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2) *
          (supRefMetric e).inner ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)
            (Z ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2))
            (trivFromE (model 3) α
              ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2) c)) := by
  rw [← chartTestSpace_pairing e Z α hy c, Finset.mul_sum]
  refine Finset.sum_congr rfl fun k _ => ?_
  unfold chartTest
  ring

end Manifold

end BryantVerification.VectorTransport
