import BryantSymmetry.ChartCoverAssembly

/-! The glued limit of the CGH charts is a weak solution on the sphere.

A family of common charts of the CGH data reading the same indices, with limits `v i` that
are continuous, axially invariant in their working domains and solve the weak heat system of
their chart (`CylinderChartWeak`, supplied by `cgh_cylinderChartWeak` from the conclusion of
`cgh_weak_heat_limit`). If over every `(t, θ)` of a window `(a₀, c₀)`, `c₀ ≤ 1`, the chart
point at a fixed axial height `ζ₀` is interior to the compact set of some chart of the
family, then the limits read on the cylinder at the height `ζ₀` define one rough field
`(W, u)` of the sphere, and it is a weak solution of the split equations on the window
(`cgh_weakSphereHeat_of_cover`): the input of `weak_cylinder_limit_window_estimate`.

The field is defined by choice of a chart; `chartCylField_eq_of_charts` makes it independent
of the chart, and the axial invariance in one chart (`chartCylField_axial_glue` on a segment)
identifies it with the reading at the nearby heights, as `weakSphereHeat_of_chart_cover`
requires. -/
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

section Cylinder

variable {N : Type*} [TopologicalSpace N] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) N]
  [IsManifold I3 ∞ N] [T2Space N]

attribute [local instance] cghSupCharted cghSup_isManifold

variable (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N)

omit [T2Space N] in
/-- The straightening map at the cylinder coordinates of a point. -/
theorem cylPsi_cylCoord (α : N) (θ : SpatialNeckSphere) (ζ : ℝ) :
    cylPsi e α θ (cylCoord θ (θ, ζ)) = extChartAt (model 3) α (e (θ, ζ)) := by
  unfold cylPsi
  rw [cylCoordInv_cylCoord θ (mem_extChartAt_source (I := 𝓡 2) θ)]
  rfl

omit [T2Space N] in
/-- **A point over an interior point lies in the working domain.** -/
theorem mem_workingDomain {α : N} {b : OrthonormalBasis (Fin 3) ℝ E3} {τ : ℝ} {y₀ : Model 3}
    {K : Set ST} {t : ℝ} {θ : SpatialNeckSphere} {ζ : ℝ}
    (hsrc : e (θ, ζ) ∈ (chartAt (Model 3) α).source)
    (hint : (shiftedRealHomeomorph b τ y₀).symm (t, extChartAt (model 3) α (e (θ, ζ))) ∈
      interior K) :
    (t, cylCoord θ (θ, ζ)) ∈ (cylStraightening e α θ).domain
      (modelDomain b τ y₀ K (cylStraightening e α θ).O) := by
  have hθ : θ ∈ (extChartAt (𝓡 2) θ).source := mem_extChartAt_source (I := 𝓡 2) θ
  have hw : cylCoord θ (θ, ζ) ∈ cylDomain' e α θ := by
    refine ⟨?_, ?_⟩
    · simp only [cylCoord, planeCoord_planeAxisCoord]
      exact (extChartAt (𝓡 2) θ).map_source hθ
    · rw [cylCoordInv_cylCoord θ hθ, extChartAt_source (I := model 3)]
      exact hsrc
  refine ⟨hw, ⟨?_, mapsTo_cylPsi e α θ hw⟩⟩
  refine ⟨_, hint, ?_⟩
  change shiftedRealHomeomorph b τ y₀ ((shiftedRealHomeomorph b τ y₀).symm
    (t, extChartAt (model 3) α (e (θ, ζ)))) = (t, cylPsi e α θ (cylCoord θ (θ, ζ)))
  rw [(shiftedRealHomeomorph b τ y₀).apply_symm_apply, cylPsi_cylCoord]

omit [T2Space N] in
/-- The field of a chart read on the cylinder at the cylinder coordinates of a point. -/
theorem chartCylField_cylCoord (α : N) (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3)
    (v : ST → Model 3) (t : ℝ) (θ : SpatialNeckSphere) (ζ : ℝ) :
    chartCylField e α θ b τ y₀ v (t, cylCoord θ (θ, ζ)) =
      cylVector e α (extChartAt (model 3) α (e (θ, ζ)))
        (v ((shiftedRealHomeomorph b τ y₀).symm (t, extChartAt (model 3) α (e (θ, ζ))))) := by
  have hcong : ∀ y y' : Model 3, y = y' →
      (cylVector e α y (v ((shiftedRealHomeomorph b τ y₀).symm (t, y))) : E2 × ℝ) =
        cylVector e α y' (v ((shiftedRealHomeomorph b τ y₀).symm (t, y'))) := by
    intro y y' h
    subst h
    rfl
  exact hcong _ _ (cylPsi_cylCoord e α θ ζ)

end Cylinder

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

/-- **The chart data of a common CGH chart.** The limit of a common chart that solves the
weak heat system of the half-line limit (the conclusion of `cgh_weak_heat_limit`), on a limit
manifold carrying the classified shrinking cylinder, is a `CylinderChartWeak`. -/
theorem cgh_cylinderChartWeak (hD : X.D = ancientTimeInterval)
    (hmodel : ∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) e =
      scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num)))
    {τ₀ : ℝ} {α : P.M} {y₀ : Model 3} {b : OrthonormalBasis (Fin 3) ℝ E3}
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b) {K : Set ST} (hK : IsCompact K)
    (hKr : K ⊆ parabolicCylinder a.radius) (v : ST → Model 3)
    (hweak : ∀ φ : ST → ℝ, ContDiff ℝ 2 φ → HasCompactSupport φ → tsupport φ ⊆ K →
      ∀ k : Fin 3, ∫ z, weakHeatIntegrand (v z) (fderiv ℝ φ z (heatTimeDirection (V := E3)))
        (heatAdjointPrincipal (fun t => supMetric (co.gInf t)) α b τ₀ y₀ φ z)
        (heatAdjointFirst (fun t => supMetric (co.gInf t)) α b τ₀ y₀ φ k z)
        (heatAdjointZero (fun t => supMetric (co.gInf t)) α b τ₀ y₀ φ k z) k = 0) :
    CylinderChartWeak e (fun t => co.gInf t) X.D.regular α b τ₀ y₀
      (parabolicCylinder a.radius) K v := by
  have hreg : Iio (0:ℝ) ⊆ X.D.regular := by rw [hD]; exact Subset.rfl
  have hreg' : X.D.regular ⊆ Iio (0:ℝ) := by rw [hD]; exact Subset.rfl
  have hcarrier : X.D.carrier = Iic (0:ℝ) := by rw [hD]; rfl
  have hro : parabolicCylinder (V := E3) a.radius ⊆ parabolicCylinder a.outer :=
    parabolicCylinder_mono a.radius_pos.le a.radius_lt_outer.le
  have hlt : ∀ t ∈ X.D.regular, t < 1 := fun t ht => lt_trans (hreg' ht) one_pos
  exact
    { time_lt := hlt
      metric_eq := fun t ht => hmodel t (le_of_lt (hreg' ht))
      gram := metric_smooth_gram_joint _ (supMetric_smooth _ (co.metricSmooth Phi hcarrier hreg)) α
      isOpen := parabolicCylinder_open a.radius
      chart := fun z hz =>
        (cgh_common_chart_point Phi R bf hsrc htgt co α y₀ b a 0 z (hro hz)).1
      time := fun z hz => a.time z hz
      isCompact := hK
      subset := hKr
      weak := hweak }

/-- **The glued limit is a weak solution on the sphere.** -/
theorem cgh_weakSphereHeat_of_cover {ι : Type*}
    (U : ∀ k : ℕ, ℝ → SmoothVectorField (SourceDomain Phi k))
    (τ : ι → ℝ) (α : ι → P.M) (y₀ : ι → Model 3) (b : ι → OrthonormalBasis (Fin 3) ℝ E3)
    (a : ∀ i, CGHCommonCoefficients Phi R bf hsrc htgt co (τ i) (α i) (y₀ i) (b i))
    (K : ι → Set ST) (v : ι → ST → Model 3) {μ : ℕ → ℕ} {N₀ : ℕ} (s : Set ι)
    (hN : ∀ i ∈ s, (a i).start ≤ N₀) (hK : ∀ i ∈ s, K i ⊆ parabolicCylinder (a i).outer)
    (hconv : ∀ i ∈ s, ∀ z ∈ K i, Tendsto (fun n => localVectorCoordinates
      ((a i).center (μ n + N₀ - (a i).start))
      (U (co.φ ((a i).start + (μ n + N₀ - (a i).start)))
        (shiftedRealCoordinates (b i) (τ i) (y₀ i) z).1)
      (shiftedRealCoordinates (b i) (τ i) (y₀ i) z).2) atTop (𝓝 (v i z)))
    (hinv : ∀ i ∈ s, ∀ (θ : SpatialNeckSphere) (q : ℝ × Model 3) (r₁ : ℝ),
      (∀ r ∈ Icc (0:ℝ) 1, q + (r*r₁) • axialDir ∈ (cylStraightening e (α i) θ).domain
        (modelDomain (b i) (τ i) (y₀ i) (K i) (cylStraightening e (α i) θ).O)) →
      (cylStraightening e (α i) θ).field
        (fun x => v i ((shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm x)) (q + r₁ • axialDir) =
      (cylStraightening e (α i) θ).field
        (fun x => v i ((shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm x)) q)
    (γ : ℝ → SmoothRiemannianMetric I3 P.M) (S : ι → Set ℝ) (Ω : ι → Set ST)
    (hCW : ∀ i ∈ s, CylinderChartWeak e γ (S i) (α i) (b i) (τ i) (y₀ i) (Ω i) (K i) (v i))
    (hvc : ∀ i ∈ s, ContinuousOn (v i) (K i))
    {a₀ c₀ : ℝ} (hc : c₀ ≤ 1) (ζ₀ : ℝ)
    (hcover : ∀ t ∈ Ioo a₀ c₀, ∀ θ : SpatialNeckSphere, ∃ i ∈ s,
      e (θ, ζ₀) ∈ (chartAt (Model 3) (α i)).source ∧
      (shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm
        (t, extChartAt (model 3) (α i) (e (θ, ζ₀))) ∈ interior (K i)) :
    ∃ (W : ℝ → RoughSphereVector) (u : ℝ → SpatialNeckSphere → ℝ),
      WeakSphereVectorHeat a₀ c₀ W ∧ WeakSphereScalarHeat a₀ c₀ u ∧
      ∀ (t : ℝ) (θ : SpatialNeckSphere), ∀ i ∈ s,
        e (θ, ζ₀) ∈ (chartAt (Model 3) (α i)).source →
        (shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm
          (t, extChartAt (model 3) (α i) (e (θ, ζ₀))) ∈ interior (K i) →
        chartCylField e (α i) θ (b i) (τ i) (y₀ i) (v i) (t, cylCoord θ (θ, ζ₀)) =
          ((W t θ : E2), u t θ) := by
  classical
  -- the reading at the fixed height, in a chosen chart
  let Pr : ι → ℝ → SpatialNeckSphere → Prop := fun i t θ => i ∈ s ∧
    e (θ, ζ₀) ∈ (chartAt (Model 3) (α i)).source ∧
    (shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm
      (t, extChartAt (model 3) (α i) (e (θ, ζ₀))) ∈ interior (K i)
  let F : ℝ → SpatialNeckSphere → E2 × ℝ := fun t θ =>
    if h : ∃ i, Pr i t θ then
      chartCylField e (α h.choose) θ (b h.choose) (τ h.choose) (y₀ h.choose) (v h.choose)
        (t, cylCoord θ (θ, ζ₀))
    else 0
  have hread : ∀ (t : ℝ) (θ : SpatialNeckSphere) (i : ι), Pr i t θ →
      chartCylField e (α i) θ (b i) (τ i) (y₀ i) (v i) (t, cylCoord θ (θ, ζ₀)) = F t θ := by
    intro t θ i hP
    have h : ∃ i, Pr i t θ := ⟨i, hP⟩
    have hj := h.choose_spec
    have hF : F t θ = chartCylField e (α h.choose) θ (b h.choose) (τ h.choose) (y₀ h.choose)
        (v h.choose) (t, cylCoord θ (θ, ζ₀)) := dif_pos h
    rw [hF]
    exact chartCylField_eq_of_charts Phi R bf hsrc htgt co e U (a i) (a h.choose) (hN i hP.1)
      (hN _ hj.1) (hK i hP.1) (hK _ hj.1) (hconv i hP.1) (hconv _ hj.1)
      (mem_workingDomain e hP.2.1 hP.2.2) (mem_workingDomain e hj.2.1 hj.2.2) rfl
  refine ⟨fun t θ => (F t θ).1, fun t θ => (F t θ).2, ?_⟩
  have hmain := weakSphereHeat_of_chart_cover e (a := a₀) (c := c₀) hc (fun t θ => (F t θ).1)
    (fun t θ => (F t θ).2) ?_
  · exact ⟨hmain.1, hmain.2, fun t θ i hi h1 h2 => hread t θ i ⟨hi, h1, h2⟩⟩
  intro t₀ ht₀ θ₀
  obtain ⟨i, hi, hsrc_i, hint_i⟩ := hcover t₀ ht₀ θ₀
  obtain ⟨ε, hε, δ, hδ, B, hBc, hBθ, -, hIcc, hKN, hboxi⟩ :=
    exists_chart_box e hsrc_i hint_i (univ_mem : (univ : Set SpatialNeckSphere) ∈ 𝓝 θ₀) ht₀
  have hsrcE : (extChartAt (model 3) (α i)).source = (chartAt (Model 3) (α i)).source :=
    extChartAt_source (I := model 3) (α i)
  have hopen : IsOpen (extChartAt (model 3) (α i)).target :=
    isOpen_extChartAt_target (I := model 3) (α i)
  -- points of the box
  have hpt : ∀ t ∈ Icc (t₀-ε) (t₀+ε), ∀ θ ∈ B, ∀ ζ ∈ Icc (ζ₀-δ) (ζ₀+δ),
      e (θ, ζ) ∈ (chartAt (Model 3) (α i)).source ∧
      (shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm
        (t, extChartAt (model 3) (α i) (e (θ, ζ))) ∈ interior (K i) := by
    intro t ht θ hθ ζ hζ
    refine ⟨hKN ⟨(θ, ζ), ⟨hθ, hζ⟩, rfl⟩, hboxi (Set.mem_preimage.mpr ?_)⟩
    rw [(shiftedRealHomeomorph (b i) (τ i) (y₀ i)).apply_symm_apply]
    exact ⟨ht, ⟨e (θ, ζ), ⟨(θ, ζ), ⟨hθ, hζ⟩, rfl⟩, rfl⟩⟩
  have hζ₀ : ζ₀ ∈ Icc (ζ₀-δ) (ζ₀+δ) := ⟨by linarith, by linarith⟩
  -- an open set of space-time on which the reading is the rough field
  have hcrd : Continuous (shiftedRealCoordinates (b i) (τ i) (y₀ i)) :=
    (contDiff_shiftedRealCoordinates (b i) (τ i) (y₀ i) (n := 0)).continuous
  let πm : ST → ℝ × SpatialNeckCylinder := fun z =>
    ((shiftedRealCoordinates (b i) (τ i) (y₀ i) z).1,
      e.symm ((extChartAt (model 3) (α i)).symm (shiftedRealCoordinates (b i) (τ i) (y₀ i) z).2))
  have hT : IsOpen {z : ST | (shiftedRealCoordinates (b i) (τ i) (y₀ i) z).2 ∈
      (extChartAt (model 3) (α i)).target} := hopen.preimage (continuous_snd.comp hcrd)
  have hπ : ContinuousOn πm {z : ST | (shiftedRealCoordinates (b i) (τ i) (y₀ i) z).2 ∈
      (extChartAt (model 3) (α i)).target} :=
    (continuous_fst.comp hcrd).continuousOn.prodMk
      (e.symm.continuous.comp_continuousOn
        ((continuousOn_extChartAt_symm (I := model 3) (α i)).comp
          (continuous_snd.comp hcrd).continuousOn (fun z hz => hz)))
  have hV := hπ.isOpen_inter_preimage hT
    (isOpen_Ioo.prod (isOpen_interior.prod isOpen_Ioo) :
      IsOpen (Ioo (t₀-ε) (t₀+ε) ×ˢ (interior B ×ˢ Ioo (ζ₀-δ) (ζ₀+δ))))
  have hx₀ : e (θ₀, ζ₀) ∈ (extChartAt (model 3) (α i)).source := by rw [hsrcE]; exact hsrc_i
  have hc₀ : shiftedRealCoordinates (b i) (τ i) (y₀ i)
      ((shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm
        (t₀, extChartAt (model 3) (α i) (e (θ₀, ζ₀)))) =
      (t₀, extChartAt (model 3) (α i) (e (θ₀, ζ₀))) :=
    (shiftedRealHomeomorph (b i) (τ i) (y₀ i)).apply_symm_apply _
  have hπ₀ : πm ((shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm
      (t₀, extChartAt (model 3) (α i) (e (θ₀, ζ₀)))) = (t₀, ((θ₀, ζ₀) : SpatialNeckCylinder)) := by
    change ((shiftedRealCoordinates (b i) (τ i) (y₀ i)
        ((shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm
          (t₀, extChartAt (model 3) (α i) (e (θ₀, ζ₀))))).1,
      e.symm ((extChartAt (model 3) (α i)).symm (shiftedRealCoordinates (b i) (τ i) (y₀ i)
        ((shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm
          (t₀, extChartAt (model 3) (α i) (e (θ₀, ζ₀))))).2)) = _
    rw [hc₀]
    change (t₀, e.symm ((extChartAt (model 3) (α i)).symm
      (extChartAt (model 3) (α i) (e (θ₀, ζ₀))))) = _
    rw [(extChartAt (model 3) (α i)).left_inv hx₀, e.symm_apply_apply]
  have hz₀V : (shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm
      (t₀, extChartAt (model 3) (α i) (e (θ₀, ζ₀))) ∈
      {z : ST | (shiftedRealCoordinates (b i) (τ i) (y₀ i) z).2 ∈
        (extChartAt (model 3) (α i)).target} ∩
      πm ⁻¹' (Ioo (t₀-ε) (t₀+ε) ×ˢ (interior B ×ˢ Ioo (ζ₀-δ) (ζ₀+δ))) := by
    refine ⟨?_, ?_⟩
    · rw [Set.mem_ofPred_eq, hc₀]
      exact (extChartAt (model 3) (α i)).map_source hx₀
    · rw [Set.mem_preimage, hπ₀]
      exact ⟨⟨by linarith, by linarith⟩, mem_interior_iff_mem_nhds.mpr hBθ,
        ⟨by linarith, by linarith⟩⟩
  obtain ⟨K₁, hK₁c, hz₀K₁, hK₁sub⟩ := exists_compact_subset (hV.inter isOpen_interior)
    (⟨hz₀V, hint_i⟩ : _ ∈ _ ∩ interior (K i))
  have hK₁K : K₁ ⊆ K i := fun z hz => interior_subset (hK₁sub hz).2
  refine ⟨γ, S i, α i, b i, τ i, y₀ i, Ω i, K₁, v i, ζ₀, (hCW i hi).mono e hK₁c hK₁K,
    (hvc i hi).mono hK₁K, hsrc_i, hz₀K₁, ?_⟩
  intro z hz
  obtain ⟨⟨hy, ht, hθ, hζ⟩, hzK⟩ := hK₁sub hz
  -- the point of the cylinder under `z`
  have hq : e (πm z).2 = (extChartAt (model 3) (α i)).symm
      (shiftedRealCoordinates (b i) (τ i) (y₀ i) z).2 := e.apply_symm_apply _
  have hyq : extChartAt (model 3) (α i) (e ((πm z).2.1, (πm z).2.2)) =
      (shiftedRealCoordinates (b i) (τ i) (y₀ i) z).2 := by
    change extChartAt (model 3) (α i) (e (πm z).2) = _
    rw [hq, (extChartAt (model 3) (α i)).right_inv hy]
  have hθB : (πm z).2.1 ∈ B := interior_subset hθ
  have htI : (πm z).1 ∈ Icc (t₀-ε) (t₀+ε) := Ioo_subset_Icc_self ht
  have hζI : (πm z).2.2 ∈ Icc (ζ₀-δ) (ζ₀+δ) := Ioo_subset_Icc_self hζ
  -- (1) the reading at the point of `z`
  have h1 : (cylVector e (α i) (shiftedRealCoordinates (b i) (τ i) (y₀ i) z).2 (v i z) : E2 × ℝ) =
      chartCylField e (α i) (πm z).2.1 (b i) (τ i) (y₀ i) (v i)
        ((πm z).1, cylCoord (πm z).2.1 ((πm z).2.1, (πm z).2.2)) := by
    rw [chartCylField_cylCoord]
    have hcong : ∀ y y' : Model 3, y = y' →
        (cylVector e (α i) y (v i ((shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm
          ((πm z).1, y))) : E2 × ℝ) =
        cylVector e (α i) y' (v i ((shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm
          ((πm z).1, y'))) := by
      intro y y' h
      subst h
      rfl
    rw [hcong _ _ hyq]
    have hzz : (shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm
        ((πm z).1, (shiftedRealCoordinates (b i) (τ i) (y₀ i) z).2) = z :=
      (shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm_apply_apply z
    rw [hzz]
  -- (2) axial invariance in the chart, along the segment to the height `ζ₀`
  have hseg : uIcc (πm z).2.2 ζ₀ ⊆ Icc (ζ₀-δ) (ζ₀+δ) := uIcc_subset_Icc hζI hζ₀
  have hdom : ∀ ζ ∈ uIcc (πm z).2.2 ζ₀, ((πm z).1, cylCoord (πm z).2.1 ((πm z).2.1, ζ)) ∈
      (cylStraightening e (α i) (πm z).2.1).domain (modelDomain (b i) (τ i) (y₀ i) (K i)
        (cylStraightening e (α i) (πm z).2.1).O) := fun ζ hζ' =>
    mem_workingDomain e (hpt _ htI _ hθB ζ (hseg hζ')).1 (hpt _ htI _ hθB ζ (hseg hζ')).2
  have h2 := chartCylField_axial_glue Phi R bf hsrc htgt co e U τ α y₀ b a K v (μ := μ) (N := N₀)
    s hN hK hconv hinv (t := (πm z).1) (θ := (πm z).2.1) isPreconnected_uIcc
    (fun ζ hζ' => ⟨i, hi, hdom ζ hζ'⟩) left_mem_uIcc right_mem_uIcc hi hi
    (hdom _ left_mem_uIcc) (hdom _ right_mem_uIcc)
  -- (3) the reading at the height `ζ₀` is the rough field
  have h3 := hread (πm z).1 (πm z).2.1 i
    ⟨hi, (hpt _ htI _ hθB ζ₀ hζ₀).1, (hpt _ htI _ hθB ζ₀ hζ₀).2⟩
  exact (h1.trans (h2.trans h3))

/-- **The glued limit of the CGH charts is a weak solution on the sphere**, with the chart
data read from the CGH structure: the half-line limit is the classified shrinking cylinder,
and every chart limit solves the weak heat system of `cgh_weak_heat_limit` on its compact
set inside the parabolic cylinder of its common coefficients. -/
theorem cgh_weakSphereHeat (hD : X.D = ancientTimeInterval)
    (hmodel : ∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) e =
      scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num)))
    {ι : Type*} (U : ∀ k : ℕ, ℝ → SmoothVectorField (SourceDomain Phi k))
    (τ : ι → ℝ) (α : ι → P.M) (y₀ : ι → Model 3) (b : ι → OrthonormalBasis (Fin 3) ℝ E3)
    (a : ∀ i, CGHCommonCoefficients Phi R bf hsrc htgt co (τ i) (α i) (y₀ i) (b i))
    (K : ι → Set ST) (v : ι → ST → Model 3) {μ : ℕ → ℕ} {N₀ : ℕ} (s : Set ι)
    (hN : ∀ i ∈ s, (a i).start ≤ N₀) (hKc : ∀ i ∈ s, IsCompact (K i))
    (hKr : ∀ i ∈ s, K i ⊆ parabolicCylinder (a i).radius)
    (hconv : ∀ i ∈ s, ∀ z ∈ K i, Tendsto (fun n => localVectorCoordinates
      ((a i).center (μ n + N₀ - (a i).start))
      (U (co.φ ((a i).start + (μ n + N₀ - (a i).start)))
        (shiftedRealCoordinates (b i) (τ i) (y₀ i) z).1)
      (shiftedRealCoordinates (b i) (τ i) (y₀ i) z).2) atTop (𝓝 (v i z)))
    (hinv : ∀ i ∈ s, ∀ (θ : SpatialNeckSphere) (q : ℝ × Model 3) (r₁ : ℝ),
      (∀ r ∈ Icc (0:ℝ) 1, q + (r*r₁) • axialDir ∈ (cylStraightening e (α i) θ).domain
        (modelDomain (b i) (τ i) (y₀ i) (K i) (cylStraightening e (α i) θ).O)) →
      (cylStraightening e (α i) θ).field
        (fun x => v i ((shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm x)) (q + r₁ • axialDir) =
      (cylStraightening e (α i) θ).field
        (fun x => v i ((shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm x)) q)
    (hweak : ∀ i ∈ s, ∀ φ : ST → ℝ, ContDiff ℝ 2 φ → HasCompactSupport φ → tsupport φ ⊆ K i →
      ∀ k : Fin 3, ∫ z, weakHeatIntegrand (v i z) (fderiv ℝ φ z (heatTimeDirection (V := E3)))
        (heatAdjointPrincipal (fun t => supMetric (co.gInf t)) (α i) (b i) (τ i) (y₀ i) φ z)
        (heatAdjointFirst (fun t => supMetric (co.gInf t)) (α i) (b i) (τ i) (y₀ i) φ k z)
        (heatAdjointZero (fun t => supMetric (co.gInf t)) (α i) (b i) (τ i) (y₀ i) φ k z) k = 0)
    (hvc : ∀ i ∈ s, ContinuousOn (v i) (K i))
    {a₀ c₀ : ℝ} (hc : c₀ ≤ 1) (ζ₀ : ℝ)
    (hcover : ∀ t ∈ Ioo a₀ c₀, ∀ θ : SpatialNeckSphere, ∃ i ∈ s,
      e (θ, ζ₀) ∈ (chartAt (Model 3) (α i)).source ∧
      (shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm
        (t, extChartAt (model 3) (α i) (e (θ, ζ₀))) ∈ interior (K i)) :
    ∃ (W : ℝ → RoughSphereVector) (u : ℝ → SpatialNeckSphere → ℝ),
      WeakSphereVectorHeat a₀ c₀ W ∧ WeakSphereScalarHeat a₀ c₀ u ∧
      ∀ (t : ℝ) (θ : SpatialNeckSphere), ∀ i ∈ s,
        e (θ, ζ₀) ∈ (chartAt (Model 3) (α i)).source →
        (shiftedRealHomeomorph (b i) (τ i) (y₀ i)).symm
          (t, extChartAt (model 3) (α i) (e (θ, ζ₀))) ∈ interior (K i) →
        chartCylField e (α i) θ (b i) (τ i) (y₀ i) (v i) (t, cylCoord θ (θ, ζ₀)) =
          ((W t θ : E2), u t θ) :=
  cgh_weakSphereHeat_of_cover Phi R bf hsrc htgt co e U τ α y₀ b a K v s hN
    (fun i hi => (hKr i hi).trans
      (parabolicCylinder_mono (a i).radius_pos.le (a i).radius_lt_outer.le))
    hconv hinv (fun t => co.gInf t) (fun _ => X.D.regular)
    (fun i => parabolicCylinder (a i).radius)
    (fun i hi => cgh_cylinderChartWeak Phi R bf hsrc htgt co e hD hmodel (a i) (hKc i hi)
      (hKr i hi) (v i) (hweak i hi))
    hvc hc ζ₀ hcover

end Glue

end BryantVerification.VectorTransport
