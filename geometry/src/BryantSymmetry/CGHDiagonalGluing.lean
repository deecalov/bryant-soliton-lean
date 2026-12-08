import BryantSymmetry.CGHWeakSphereHeat
import BryantSymmetry.DiagonalSubsequence

/-! Gluing the chart limits along a diagonal sequence.

`cgh_weakSphereHeat` glues a family of common charts that start at a common index and read
the CGH indices `co.φ (μ n + N)`. For a countable family there is no common start. Here every
chart reads the indices `co.φ (μ n)` of one increasing sequence `μ`: in the chart `i` the
`n`-th member is the member `μ n - start` of its own numbering, which is the same index as
soon as `μ n` has reached the start of the chart.

* `chartCylField_axial_single`: in one chart with an axially invariant limit the field on the
  cylinder is constant along a connected axial interval of the working domain; no convergence
  enters.
* `chartCylField_eq_of_charts_diag`: two charts reading one diagonal sequence give the same
  vector at the same time and point of the cylinder.
* `cgh_weakSphereHeat_of_cover_diag`, `cgh_weakSphereHeat_diag`: the glued limit is a weak
  solution of the split equations on the sphere. -/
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
/-- **In one chart the field on the cylinder is constant along a connected axial interval** of
the working domain, when the limit of the chart is axially invariant there. -/
theorem chartCylField_axial_single {α : N} {θ : SpatialNeckSphere}
    {b : OrthonormalBasis (Fin 3) ℝ E3} {τ : ℝ} {y₀ : Model 3} {K : Set ST} {v : ST → Model 3}
    (hinv : ∀ (q : ℝ × Model 3) (r₁ : ℝ),
      (∀ r ∈ Icc (0:ℝ) 1, q + (r*r₁) • axialDir ∈ (cylStraightening e α θ).domain
        (modelDomain b τ y₀ K (cylStraightening e α θ).O)) →
      (cylStraightening e α θ).field
        (fun x => v ((shiftedRealHomeomorph b τ y₀).symm x)) (q + r₁ • axialDir) =
      (cylStraightening e α θ).field
        (fun x => v ((shiftedRealHomeomorph b τ y₀).symm x)) q)
    {t : ℝ} {D : Set ℝ} (hD : IsPreconnected D)
    (hcov : ∀ z ∈ D, (t, cylCoord θ (θ, z)) ∈ (cylStraightening e α θ).domain
      (modelDomain b τ y₀ K (cylStraightening e α θ).O))
    {z₁ z₂ : ℝ} (hz₁ : z₁ ∈ D) (hz₂ : z₂ ∈ D) :
    chartCylField e α θ b τ y₀ v (t, cylCoord θ (θ, z₁)) =
      chartCylField e α θ b τ y₀ v (t, cylCoord θ (θ, z₂)) := by
  have hloc : ∀ z ∈ D, ∃ ε > 0, ∀ z' ∈ D, |z' - z| < ε →
      chartCylField e α θ b τ y₀ v (t, cylCoord θ (θ, z')) =
        chartCylField e α θ b τ y₀ v (t, cylCoord θ (θ, z)) := by
    intro z hz
    have hp := hcov z hz
    have hopen := (cylStraightening e α θ).isOpen_domain
      (isOpen_modelDomain b τ y₀ K (cylStraightening e α θ).isOpen_O)
    obtain ⟨ε, hε, hball⟩ := Metric.isOpen_iff.mp hopen _ hp
    refine ⟨ε, hε, fun z' _ hlt => ?_⟩
    have hseg : ∀ r ∈ Icc (0:ℝ) 1,
        ((t, cylCoord θ (θ, z)) + (r*(z'-z)) • axialDir : ℝ × Model 3) ∈
          (cylStraightening e α θ).domain (modelDomain b τ y₀ K
            (cylStraightening e α θ).O) := by
      intro r hr
      apply hball
      rw [mem_ball, dist_eq_norm, add_sub_cancel_left, norm_smul, norm_axialDir, mul_one,
        Real.norm_eq_abs, abs_mul, abs_of_nonneg hr.1]
      exact lt_of_le_of_lt (mul_le_of_le_one_left (abs_nonneg _) hr.2) hlt
    have hfield := hinv (t, cylCoord θ (θ, z)) (z'-z) hseg
    have hax := chartCylField_axial e hseg hfield
    have hc : cylCoord θ (θ, z) + (z'-z) • localModelBasis 2 = cylCoord θ (θ, z') := by
      have := planeAxisCoord_axis (extChartAt (𝓡 2) θ θ) z (z'-z)
      rw [add_sub_cancel] at this
      exact this.symm
    rw [hc] at hax
    exact hax
  exact eq_of_locally_constant_on
    (F := fun z => chartCylField e α θ b τ y₀ v (t, cylCoord θ (θ, z))) hD hloc hz₁ hz₂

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

/-- **Two charts reading one diagonal sequence give the same vector on the cylinder.** Both
charts read the CGH indices `co.φ (μ n)`; from the index at which `μ` has passed both starts
the two numberings agree, so `chartCylField_eq_of_charts` applies to the common tail. -/
theorem chartCylField_eq_of_charts_diag (U : ∀ k : ℕ, ℝ → SmoothVectorField (SourceDomain Phi k))
    {τ₁ τ₂ : ℝ} {α₁ α₂ : P.M} {y₁ y₂ : Model 3} {b₁ b₂ : OrthonormalBasis (Fin 3) ℝ E3}
    (a₁ : CGHCommonCoefficients Phi R bf hsrc htgt co τ₁ α₁ y₁ b₁)
    (a₂ : CGHCommonCoefficients Phi R bf hsrc htgt co τ₂ α₂ y₂ b₂)
    {μ : ℕ → ℕ} (hμ : StrictMono μ)
    {K₁ K₂ : Set ST} (hK₁ : K₁ ⊆ parabolicCylinder a₁.outer) (hK₂ : K₂ ⊆ parabolicCylinder a₂.outer)
    {v₁ v₂ : ST → Model 3}
    (hc₁ : ∀ z ∈ K₁, Tendsto (fun n => localVectorCoordinates (a₁.center (μ n - a₁.start))
      (U (co.φ (a₁.start + (μ n - a₁.start))) (shiftedRealCoordinates b₁ τ₁ y₁ z).1)
      (shiftedRealCoordinates b₁ τ₁ y₁ z).2) atTop (𝓝 (v₁ z)))
    (hc₂ : ∀ z ∈ K₂, Tendsto (fun n => localVectorCoordinates (a₂.center (μ n - a₂.start))
      (U (co.φ (a₂.start + (μ n - a₂.start))) (shiftedRealCoordinates b₂ τ₂ y₂ z).1)
      (shiftedRealCoordinates b₂ τ₂ y₂ z).2) atTop (𝓝 (v₂ z)))
    {θ₁ θ₂ : SpatialNeckSphere} {t : ℝ} {w₁ w₂ : Model 3}
    (hp₁ : (t, w₁) ∈ (cylStraightening e α₁ θ₁).domain
      (modelDomain b₁ τ₁ y₁ K₁ (cylStraightening e α₁ θ₁).O))
    (hp₂ : (t, w₂) ∈ (cylStraightening e α₂ θ₂).domain
      (modelDomain b₂ τ₂ y₂ K₂ (cylStraightening e α₂ θ₂).O))
    (hq : cylCoordInv θ₁ w₁ = cylCoordInv θ₂ w₂) :
    chartCylField e α₁ θ₁ b₁ τ₁ y₁ v₁ (t, w₁) = chartCylField e α₂ θ₂ b₂ τ₂ y₂ v₂ (t, w₂) := by
  have hge : ∀ n, max a₁.start a₂.start ≤ μ (n + max a₁.start a₂.start) := fun n =>
    (Nat.le_add_left _ n).trans (hμ.id_le _)
  have h₁ : a₁.start ≤ max a₁.start a₂.start := le_max_left _ _
  have h₂ : a₂.start ≤ max a₁.start a₂.start := le_max_right _ _
  refine chartCylField_eq_of_charts Phi R bf hsrc htgt co e U a₁ a₂
    (μ := fun n => μ (n + max a₁.start a₂.start) - max a₁.start a₂.start)
    (N := max a₁.start a₂.start) h₁ h₂ hK₁ hK₂ (fun z hz => ?_) (fun z hz => ?_) hp₁ hp₂ hq
  · refine tendsto_reindex (fun k => localVectorCoordinates (a₁.center k)
      (U (co.φ (a₁.start + k)) (shiftedRealCoordinates b₁ τ₁ y₁ z).1)
      (shiftedRealCoordinates b₁ τ₁ y₁ z).2) (σ := fun n => μ n - a₁.start)
      (σ' := fun n => μ (n + max a₁.start a₂.start) - max a₁.start a₂.start +
        max a₁.start a₂.start - a₁.start)
      (ρ := fun n => n + max a₁.start a₂.start) (tendsto_add_atTop_nat _) (fun n => ?_) (hc₁ z hz)
    have h3 := hge n
    show μ (n + max a₁.start a₂.start) - max a₁.start a₂.start + max a₁.start a₂.start -
      a₁.start = μ (n + max a₁.start a₂.start) - a₁.start
    omega
  · refine tendsto_reindex (fun k => localVectorCoordinates (a₂.center k)
      (U (co.φ (a₂.start + k)) (shiftedRealCoordinates b₂ τ₂ y₂ z).1)
      (shiftedRealCoordinates b₂ τ₂ y₂ z).2) (σ := fun n => μ n - a₂.start)
      (σ' := fun n => μ (n + max a₁.start a₂.start) - max a₁.start a₂.start +
        max a₁.start a₂.start - a₂.start)
      (ρ := fun n => n + max a₁.start a₂.start) (tendsto_add_atTop_nat _) (fun n => ?_) (hc₂ z hz)
    have h3 := hge n
    show μ (n + max a₁.start a₂.start) - max a₁.start a₂.start + max a₁.start a₂.start -
      a₂.start = μ (n + max a₁.start a₂.start) - a₂.start
    omega

/-- **The glued limit along a diagonal sequence is a weak solution on the sphere.** The
charts need not start at a common index: every chart reads the CGH indices `co.φ (μ n)` of
one increasing sequence `μ`, from the index of the sequence at which its own start is
reached. -/
theorem cgh_weakSphereHeat_of_cover_diag {ι : Type*}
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
    exact chartCylField_eq_of_charts_diag Phi R bf hsrc htgt co e U (a i) (a h.choose) hμ
      (hK i hP.1) (hK _ hj.1) (hconv i hP.1) (hconv _ hj.1)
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
  have h2 := chartCylField_axial_single e (hinv i hi (πm z).2.1) (t := (πm z).1)
    isPreconnected_uIcc hdom left_mem_uIcc right_mem_uIcc
  -- (3) the reading at the height `ζ₀` is the rough field
  have h3 := hread (πm z).1 (πm z).2.1 i
    ⟨hi, (hpt _ htI _ hθB ζ₀ hζ₀).1, (hpt _ htI _ hθB ζ₀ hζ₀).2⟩
  exact (h1.trans (h2.trans h3))

/-- **The glued limit of the CGH charts along a diagonal sequence is a weak solution on the
sphere**, with the chart
data read from the CGH structure: the half-line limit is the classified shrinking cylinder,
and every chart limit solves the weak heat system of `cgh_weak_heat_limit` on its compact
set inside the parabolic cylinder of its common coefficients. -/
theorem cgh_weakSphereHeat_diag (hD : X.D = ancientTimeInterval)
    (hmodel : ∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) e =
      scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num)))
    {ι : Type*} (U : ∀ k : ℕ, ℝ → SmoothVectorField (SourceDomain Phi k))
    (τ : ι → ℝ) (α : ι → P.M) (y₀ : ι → Model 3) (b : ι → OrthonormalBasis (Fin 3) ℝ E3)
    (a : ∀ i, CGHCommonCoefficients Phi R bf hsrc htgt co (τ i) (α i) (y₀ i) (b i))
    (K : ι → Set ST) (v : ι → ST → Model 3) {μ : ℕ → ℕ} (hμ : StrictMono μ)
    (s : Set ι) (hKc : ∀ i ∈ s, IsCompact (K i))
    (hKr : ∀ i ∈ s, K i ⊆ parabolicCylinder (a i).radius)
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
  cgh_weakSphereHeat_of_cover_diag Phi R bf hsrc htgt co e U τ α y₀ b a K v hμ s
    (fun i hi => (hKr i hi).trans
      (parabolicCylinder_mono (a i).radius_pos.le (a i).radius_lt_outer.le))
    hconv hinv (fun t => co.gInf t) (fun _ => X.D.regular)
    (fun i => parabolicCylinder (a i).radius)
    (fun i hi => cgh_cylinderChartWeak Phi R bf hsrc htgt co e hD hmodel (a i) (hKc i hi)
      (hKr i hi) (v i) (hweak i hi))
    hvc hc ζ₀ hcover

end Glue

end BryantVerification.VectorTransport
