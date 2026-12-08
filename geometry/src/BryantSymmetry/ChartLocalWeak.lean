import BryantSymmetry.LocalSphereWeakIdentity
import BryantSymmetry.SphereWeakFromLocal

/-! The local weak equations of a rough field of the sphere from one chart.

A rough field `(W, u)` of the sphere whose pull-back to a chart, on a box of the chart, is
the field `v` of the chart: `cylVector e α y (v z) = (W t θ, u t θ)` (this is how the glued
limit `chartCylField` is read). If `v` solves the weak heat system of the chart
(`CylinderChartWeak`), `W` is expanded on the box in a frame `E₁, E₂` with coefficients that
have continuous extensions `w₁, w₂`, and `u` has a continuous extension `u₀`, then the weak
vector and scalar equations hold for tests supported in the box
(`localWeak_of_chart`): these are `LocalVectorWeak` and `LocalScalarWeak`, the inputs of
`sphereVectorWeakIdentity_of_local` and `sphereScalarWeakIdentity_of_local`. -/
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
open DifferentialGeometry.Integral.Measure DifferentialGeometry.Analysis.Laplacian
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
local notation "μS" =>
  riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) roundAngularMetric

/-! ### From pairings of coefficients to pairings of the rough field -/

/-- The pairing of a rough field that is expanded in a frame on a set, with a test field
vanishing off the set. -/
theorem spherePairing_frame_eq {W : ℝ → RoughSphereVector} {E₁ E₂ Z : SphereVector}
    {w₁ w₂ : SpatialNeckCylinder → ℝ} (hw₁ : Continuous w₁) (hw₂ : Continuous w₂)
    {B : Set SpatialNeckSphere} {I : Set ℝ} (hZ : ∀ θ, θ ∉ B → Z θ = 0)
    (hexp : ∀ θ ∈ B, ∀ t ∈ I, W t θ = w₁ (θ, t) • E₁ θ + w₂ (θ, t) • E₂ θ)
    {κ : ℝ → ℝ} (hκ : Continuous κ) (hκc : HasCompactSupport κ) (hκI : ∀ s, s ∉ I → κ s = 0) :
    spherePairing w₁ (fun θ => roundAngularMetric.inner θ (E₁ θ) (Z θ)) κ +
      spherePairing w₂ (fun θ => roundAngularMetric.inner θ (E₂ θ) (Z θ)) κ =
      ∫ s, (∫ x, roundAngularMetric.inner x (W s x) (Z x) ∂μS) * κ s := by
  have hμ : IsFiniteMeasure μS :=
    riemannianVolumeMeasure_isFiniteMeasure_of_compactSpace roundAngularMetric
  have hac : ∀ A : SphereVector,
      Continuous (fun θ => roundAngularMetric.inner θ (A θ) (Z θ)) := fun A =>
    (contMDiff_metric_inner roundAngularMetric A Z).continuous
  have hint : ∀ {w : SpatialNeckCylinder → ℝ}, Continuous w → ∀ (A : SphereVector) (s : ℝ),
      Integrable (fun θ => w (θ, s) * roundAngularMetric.inner θ (A θ) (Z θ)) μS :=
    fun hw A s => ((hw.comp (continuous_id.prodMk continuous_const)).mul
      (hac A)).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  unfold spherePairing
  rw [← integral_add (spherePairing_integrable hw₁ (hac E₁) hκ hκc)
    (spherePairing_integrable hw₂ (hac E₂) hκ hκc)]
  refine integral_congr_ae (Eventually.of_forall fun s => ?_)
  change (∫ θ, w₁ (θ, s) * roundAngularMetric.inner θ (E₁ θ) (Z θ) ∂μS) * κ s +
    (∫ θ, w₂ (θ, s) * roundAngularMetric.inner θ (E₂ θ) (Z θ) ∂μS) * κ s = _
  by_cases hs : s ∈ I
  · rw [← add_mul, ← integral_add (hint hw₁ E₁ s) (hint hw₂ E₂ s)]
    congr 1
    refine integral_congr_ae (Eventually.of_forall fun θ => ?_)
    by_cases hθ : θ ∈ B
    · change _ = roundAngularMetric.inner θ (W s θ) (Z θ)
      rw [hexp θ hθ s hs]
      simp only [map_add, map_smul, add_apply, smul_apply, smul_eq_mul]
    · change _ = roundAngularMetric.inner θ (W s θ) (Z θ)
      simp only [hZ θ hθ, map_zero, mul_zero, add_zero]
  · beta_reduce
    rw [hκI s hs, mul_zero, mul_zero, mul_zero, add_zero]

/-- The pairing of a function with a continuous extension. -/
theorem spherePairing_scalar_eq {u : ℝ → SpatialNeckSphere → ℝ} {u₀ : SpatialNeckCylinder → ℝ}
    {I : Set ℝ} (hu : ∀ θ, ∀ t ∈ I, u₀ (θ, t) = u t θ) (a : SpatialNeckSphere → ℝ)
    {κ : ℝ → ℝ} (hκI : ∀ s, s ∉ I → κ s = 0) :
    spherePairing u₀ a κ = ∫ s, (∫ x, u s x * a x ∂μS) * κ s := by
  unfold spherePairing
  refine integral_congr_ae (Eventually.of_forall fun s => ?_)
  by_cases hs : s ∈ I
  · change (∫ θ, u₀ (θ, s) * a θ ∂μS) * κ s = _
    simp only [hu _ s hs]
  · change (∫ θ, u₀ (θ, s) * a θ ∂μS) * κ s = _
    beta_reduce
    rw [hκI s hs, mul_zero, mul_zero]

section Manifold

variable {N : Type*} [TopologicalSpace N] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) N]
  [IsManifold I3 ∞ N] [T2Space N] [SigmaCompactSpace N]

attribute [local instance] cghSupCharted cghSup_isManifold

variable (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N)

omit [SigmaCompactSpace N] in
/-- The chart data restricted to a smaller compact set. -/
theorem CylinderChartWeak.mono {γ : ℝ → SmoothRiemannianMetric I3 N} {S : Set ℝ} {α : N}
    {b : OrthonormalBasis (Fin 3) ℝ E3} {τ : ℝ} {y₀ : Model 3} {Ω K K' : Set ST}
    {v : ST → Model 3} (hC : CylinderChartWeak e γ S α b τ y₀ Ω K v) (hK' : IsCompact K')
    (hsub : K' ⊆ K) : CylinderChartWeak e γ S α b τ y₀ Ω K' v where
  time_lt := hC.time_lt
  metric_eq := hC.metric_eq
  gram := hC.gram
  isOpen := hC.isOpen
  chart := hC.chart
  time := hC.time
  isCompact := hK'
  subset := hsub.trans hC.subset
  weak := fun φ hφ hφc hφK k => hC.weak φ hφ hφc (hφK.trans hsub) k

omit [T2Space N] [SigmaCompactSpace N] in
/-- Chart coordinates are recovered from the vector read on the cylinder. -/
theorem trivToE_supPush_cylVector (α : N) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target) (c : Model 3) :
    trivToE (model 3) α ((extChartAt (model 3) α).symm y)
      (supPush e ((extChartAt (model 3) α).symm y) (cylVector e α y c)) = c := by
  have hb := chartLeviCivitaGoodSet_mem_baseSet (chart_point_good α hy)
  have h1 : supPush e ((extChartAt (model 3) α).symm y) (cylVector e α y c) =
      trivFromE (model 3) α ((extChartAt (model 3) α).symm y) c := by
    unfold supPush cylVector
    rw [(diffeomorph_derivative_isInvertible e.symm
      ((extChartAt (model 3) α).symm y)).inverse_apply_self]
    have h2 := (diffeomorph_derivative_isInvertible (cghSupEquiv N)
      ((extChartAt (model 3) α).symm y)).inverse_apply_self
      (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) c)
    rw [cghSupEquiv_mfderiv] at h2
    rw [cghSupEquiv_mfderiv]
    exact h2
  rw [h1, trivToE_trivFromE (model 3) α hb]

/-- **The local weak equations of a rough field from one chart.** -/
theorem localWeak_of_chart {γ : ℝ → SmoothRiemannianMetric I3 N} {S : Set ℝ} {α : N}
    {b : OrthonormalBasis (Fin 3) ℝ E3} {τ : ℝ} {y₀ : Model 3} {Ω K : Set ST}
    {v : ST → Model 3} (hC : CylinderChartWeak e γ S α b τ y₀ Ω K v)
    (W : ℝ → RoughSphereVector) (u : ℝ → SpatialNeckSphere → ℝ)
    {t₀ ε : ℝ} (hε : 0 < ε) (hε1 : t₀ + ε ≤ 1) {B : Set SpatialNeckSphere} (hB : IsCompact B)
    {θ₀ : SpatialNeckSphere} (hBθ : B ∈ 𝓝 θ₀) {J : Set ℝ} (hJ : IsCompact J)
    {ζ : ℝ → ℝ} (hζ : ContDiff ℝ ∞ ζ) (hζc : HasCompactSupport ζ) (hζ0 : ∫ s, ζ s ≠ 0)
    (hζJ : tsupport ζ ⊆ J)
    (hKN : e '' (B ×ˢ J) ⊆ (chartAt (Model 3) α).source)
    (hbox : (shiftedRealHomeomorph b τ y₀) ⁻¹'
      (Icc (t₀-ε) (t₀+ε) ×ˢ ((extChartAt (model 3) α) '' (e '' (B ×ˢ J)))) ⊆ K)
    (hrep : ∀ z ∈ (shiftedRealHomeomorph b τ y₀) ⁻¹'
        (Icc (t₀-ε) (t₀+ε) ×ˢ ((extChartAt (model 3) α) '' (e '' (B ×ˢ J)))),
      (cylVector e α (shiftedRealCoordinates b τ y₀ z).2 (v z) : E2 × ℝ) =
        (W (shiftedRealCoordinates b τ y₀ z).1
          (e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)).1,
        u (shiftedRealCoordinates b τ y₀ z).1
          (e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)).1))
    (E₁ E₂ : SphereVector) (w₁ w₂ u₀ : SpatialNeckCylinder → ℝ)
    (hw₁ : Continuous w₁) (hw₂ : Continuous w₂) (hu₀ : Continuous u₀)
    (hexp : ∀ θ ∈ B, ∀ t ∈ Icc (t₀-ε) (t₀+ε), W t θ = w₁ (θ, t) • E₁ θ + w₂ (θ, t) • E₂ θ)
    (hu₀e : ∀ θ, ∀ t ∈ Icc (t₀-ε) (t₀+ε), u₀ (θ, t) = u t θ) :
    LocalVectorWeak W t₀ θ₀ ∧ LocalScalarWeak u t₀ θ₀ := by
  set K' : Set ST := (shiftedRealHomeomorph b τ y₀) ⁻¹'
    (Icc (t₀-ε) (t₀+ε) ×ˢ ((extChartAt (model 3) α) '' (e '' (B ×ˢ J)))) with hK'def
  have hsrc : (extChartAt (model 3) α).source = (chartAt (Model 3) α).source :=
    extChartAt_source (I := model 3) α
  have hKNc : IsCompact (e '' (B ×ˢ J)) := (hB.prod hJ).image e.continuous
  have hKimg : IsCompact ((extChartAt (model 3) α) '' (e '' (B ×ˢ J))) :=
    hKNc.image_of_continuousOn ((continuousOn_extChartAt (I := model 3) α).mono
      (by rw [hsrc]; exact hKN))
  have hK'c : IsCompact K' :=
    (shiftedRealHomeomorph b τ y₀).isCompact_preimage.mpr (isCompact_Icc.prod hKimg)
  have hC' := hC.mono e hK'c hbox
  -- the points of the box
  have hpts : ∀ z ∈ K', (shiftedRealCoordinates b τ y₀ z).1 ∈ Icc (t₀-ε) (t₀+ε) ∧
      (shiftedRealCoordinates b τ y₀ z).2 ∈ (extChartAt (model 3) α).target ∧
      (e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)).1 ∈ B := by
    rintro z ⟨ht, x, ⟨q, hq, rfl⟩, hy⟩
    have hx : e q ∈ (extChartAt (model 3) α).source := by
      rw [hsrc]
      exact hKN ⟨q, hq, rfl⟩
    refine ⟨ht, ?_, ?_⟩
    · have hy' : (shiftedRealCoordinates b τ y₀ z).2 = extChartAt (model 3) α (e q) := hy.symm
      rw [hy']
      exact (extChartAt (model 3) α).map_source hx
    · have hy' : (shiftedRealCoordinates b τ y₀ z).2 = extChartAt (model 3) α (e q) := hy.symm
      rw [hy', (extChartAt (model 3) α).left_inv hx, e.symm_apply_apply]
      exact hq.1
  -- the chart field is the chart expression of the frame expansion
  have hrep' : ChartRepresents e α b τ y₀ K' v E₁ E₂ w₁ w₂ u₀ := by
    intro z hz
    obtain ⟨ht, hy, hθ⟩ := hpts z hz
    have hinv := trivToE_supPush_cylVector e α hy (v z)
    have hval : (cylVector e α (shiftedRealCoordinates b τ y₀ z).2 (v z) : E2 × ℝ) =
        w₁ ((e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)).1,
            (shiftedRealCoordinates b τ y₀ z).1) •
          horizontalLift E₁
            (e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)) +
        w₂ ((e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)).1,
            (shiftedRealCoordinates b τ y₀ z).1) •
          horizontalLift E₂
            (e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)) +
        u₀ ((e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)).1,
            (shiftedRealCoordinates b τ y₀ z).1) •
          axisSection
            (e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)) := by
      rw [hrep z hz, hexp _ hθ _ ht, ← hu₀e _ _ ht]
      generalize (e.symm ((extChartAt (model 3) α).symm
        (shiftedRealCoordinates b τ y₀ z).2)) = q
      generalize (shiftedRealCoordinates b τ y₀ z).1 = t
      change ((w₁ (q.1, t) • E₁ q.1 + w₂ (q.1, t) • E₂ q.1, u₀ (q.1, t)) : E2 × ℝ) =
        w₁ (q.1, t) • ((E₁ q.1, (0:ℝ)) : E2 × ℝ) + w₂ (q.1, t) • ((E₂ q.1, (0:ℝ)) : E2 × ℝ) +
          u₀ (q.1, t) • (((0 : E2), (1:ℝ)) : E2 × ℝ)
      simp only [Prod.smul_mk, Prod.mk_add_mk, smul_zero, add_zero, smul_eq_mul, mul_one,
        mul_zero, zero_add]
    rw [← hinv, hval, supPush_add, supPush_add, supPush_smul, supPush_smul, supPush_smul,
      map_add, map_add, map_smul, map_smul, map_smul,
      ← localVectorCoordinates_supCylField e _ α hy, ← localVectorCoordinates_supCylField e _ α hy,
      ← localVectorCoordinates_supCylField e _ α hy]
  -- supports
  have hKN' : e '' (B ×ˢ tsupport ζ) ⊆ (chartAt (Model 3) α).source :=
    (image_mono (prod_mono Subset.rfl hζJ)).trans hKN
  have hIoo : Ioo (t₀-ε) (t₀+ε) ⊆ Icc (t₀-ε) (t₀+ε) := Ioo_subset_Icc_self
  have hbox' : ∀ {χ : ℝ → ℝ}, tsupport χ ⊆ Ioo (t₀-ε) (t₀+ε) →
      (shiftedRealHomeomorph b τ y₀) ⁻¹'
        (tsupport χ ×ˢ ((extChartAt (model 3) α) '' (e '' (B ×ˢ tsupport ζ)))) ⊆ K' := fun hχ =>
    preimage_mono (prod_mono (hχ.trans hIoo)
      (image_mono (image_mono (prod_mono Subset.rfl hζJ))))
  have hχ1 : ∀ {χ : ℝ → ℝ}, tsupport χ ⊆ Ioo (t₀-ε) (t₀+ε) → tsupport χ ⊆ Iio 1 := fun hχ s hs =>
    lt_of_lt_of_le (hχ hs).2 hε1
  have hzero : ∀ {κ χ : ℝ → ℝ}, tsupport χ ⊆ Ioo (t₀-ε) (t₀+ε) → tsupport κ ⊆ tsupport χ →
      ∀ s, s ∉ Icc (t₀-ε) (t₀+ε) → κ s = 0 := fun hχ hκ s hs =>
    image_eq_zero_of_notMem_tsupport (fun h => hs (hIoo (hχ (hκ h))))
  refine ⟨⟨ε, hε, B, hBθ, ?_⟩, ⟨ε, hε, B, hBθ, ?_⟩⟩
  · intro Y hY χ hχ hχc hχs
    have hid := local_vector_pairing_identity e hC' hw₁ hw₂ hu₀ hrep' Y hB hY hχ hχc (hχ1 hχs)
      hζ hζc hζ0 hKN' (hbox' hχs)
    have hZ : ∀ θ, θ ∉ B → (sphereLap roundAngularMetric Y + Y) θ = 0 := by
      intro θ hθ
      change sphereLap roundAngularMetric Y θ + Y θ = 0
      rw [sphereLap_eq_zero_of_vanish roundAngularMetric Y hB.isClosed.isOpen_compl hθ
        (fun y hy => hY y hy), hY θ hθ, add_zero]
    rw [spherePairing_frame_eq hw₁ hw₂ hY hexp (hχ.continuous_deriv (by simp)) hχc.deriv
        (hzero hχs (tsupport_deriv_subset (𝕜 := ℝ))),
      spherePairing_frame_eq hw₁ hw₂ hZ hexp
        (continuous_shrink_kernel hχ.continuous (hχ1 hχs)) (hasCompactSupport_shrink_kernel hχc)
        (hzero hχs (tsupport_shrink_kernel_subset χ))] at hid
    exact hid
  · intro φ hφ χ hχ hχc hχs
    have hid := local_scalar_pairing_identity e hC' hw₁ hw₂ hu₀ hrep' φ hB hφ hχ hχc (hχ1 hχs)
      hζ hζc hζ0 hKN' (hbox' hχs)
    rw [spherePairing_scalar_eq hu₀e φ.toFun (hzero hχs (tsupport_deriv_subset (𝕜 := ℝ))),
      spherePairing_scalar_eq hu₀e φ.laplacian.toFun
        (hzero hχs (tsupport_shrink_kernel_subset χ))] at hid
    exact hid

end Manifold

end BryantVerification.VectorTransport
