import BryantSymmetry.CylinderLimitField

/-! Gluing the chart limits on the cylinder, and independence of the axial coordinate.

Each common chart gives a limit `v` in its coordinates. Read through the chart trivialization
and pulled back by the identification `e`, it is a field on the cylinder
(`chartCylField`, written at a point of cylinder coordinates).

* Two charts that read the same CGH indices give the same vector at the same time and the
  same point of the cylinder (`chartCylField_eq_of_charts`).
* In one chart the field does not change along an axial segment of the working domain
  (`chartCylField_axial`).
* Hence along an axial interval `{θ} × D`, `D` connected, covered by the working domains of
  the charts, the field is locally constant, so constant: its values at any two points of the
  interval, read in any two charts, coincide (`chartCylField_axial_glue`). No Lebesgue number
  is needed. -/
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
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "E2" => EuclideanSpace ℝ (Fin 2)
local notation "ST" => WithLp 2 (ℝ × E3)

/-- A function that is locally constant along a connected set of reals is constant on it. -/
theorem eq_of_locally_constant_on {β : Type*} {F : ℝ → β} {D : Set ℝ} (hD : IsPreconnected D)
    (hloc : ∀ z ∈ D, ∃ ε > 0, ∀ z' ∈ D, |z' - z| < ε → F z' = F z) {z₁ z₂ : ℝ} (h₁ : z₁ ∈ D)
    (h₂ : z₂ ∈ D) : F z₁ = F z₂ := by
  have : PreconnectedSpace D := isPreconnected_iff_preconnectedSpace.mp hD
  have hlc : IsLocallyConstant (fun z : D => F z) := by
    rw [IsLocallyConstant.iff_eventually_eq]
    intro z
    obtain ⟨ε, hε, h⟩ := hloc z z.2
    filter_upwards [Metric.ball_mem_nhds z hε] with z' hz'
    refine h z' z'.2 ?_
    have hd : dist (z' : ℝ) (z : ℝ) < ε := hz'
    rwa [Real.dist_eq] at hd
  exact hlc.apply_eq_of_preconnectedSpace ⟨z₁, h₁⟩ ⟨z₂, h₂⟩

theorem planeAxisCoord_axis (p : E2) (z s : ℝ) :
    planeAxisCoord (p, z + s) = planeAxisCoord (p, z) + s • localModelBasis 2 := by
  have h : ((p, z + s) : E2 × ℝ) = (p, z) + s • ((0 : E2), (1 : ℝ)) := by
    simp
  have h2 : planeAxisCoord ((0 : E2), (1 : ℝ)) = localModelBasis 2 := by
    funext i
    fin_cases i <;> simp [planeAxisCoord, localModelBasis]
  rw [h, map_add, map_smul, h2]

theorem norm_axialDir : ‖axialDir‖ = 1 := by
  simp [axialDir, Prod.norm_def, norm_localModelBasis]

section Cylinder

variable {N : Type*} [TopologicalSpace N] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) N]
  [IsManifold I3 ∞ N] [T2Space N]

attribute [local instance] cghSupCharted cghSup_isManifold

variable (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N)

/-- The limit `v` of a chart `(α, b, τ, y₀)`, read on the cylinder at the point with cylinder
coordinates `p.2` (sphere chart `θ`) and time `p.1`. -/
def chartCylField (α : N) (θ : SpatialNeckSphere) (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ)
    (y₀ : Model 3) (v : ST → Model 3) (p : ℝ × Model 3) : E2 × ℝ :=
  cylVector e α (cylPsi e α θ p.2)
    (v ((shiftedRealHomeomorph b τ y₀).symm (p.1, cylPsi e α θ p.2)))

omit [T2Space N] in
/-- The pullback to the cylinder depends only on the point and the vector. -/
theorem cylVector_congr {α α' : N} {y y' u u' : Model 3}
    (hX : (extChartAt (model 3) α).symm y = (extChartAt (model 3) α').symm y')
    (hu : (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) u : Model 3) =
      trivFromE (model 3) α' ((extChartAt (model 3) α').symm y') u') :
    (cylVector e α y u : E2 × ℝ) = cylVector e α' y' u' := by
  have key : ∀ (X X' : N) (_ : X = X') (w w' : Model 3) (_ : w = w'),
      (mfderiv I3 SpatialNeckCylinderModel e.symm X (r17EuclideanEquiv w) : E2 × ℝ) =
        mfderiv I3 SpatialNeckCylinderModel e.symm X' (r17EuclideanEquiv w') := by
    intro X X' hXX w w' hww
    subst hXX
    subst hww
    rfl
  exact key _ _ hX _ _ hu

omit [T2Space N] in
/-- The same, with the chart points given up to equality. -/
theorem cylVector_congr_of_eq {α α' : N} {y y' u u' Y Y' : Model 3} (hY : Y = y) (hY' : Y' = y')
    (hX : (extChartAt (model 3) α).symm Y = (extChartAt (model 3) α').symm Y')
    (hu : (trivFromE (model 3) α ((extChartAt (model 3) α).symm Y) u : Model 3) =
      trivFromE (model 3) α' ((extChartAt (model 3) α').symm Y') u') :
    (cylVector e α y u : E2 × ℝ) = cylVector e α' y' u' := by
  subst hY
  subst hY'
  exact cylVector_congr e hX hu

omit [T2Space N] in
/-- The point of the manifold with cylinder coordinates `w`. -/
theorem extChartAt_symm_cylPsi {α : N} {θ : SpatialNeckSphere} {w : Model 3}
    (hw : w ∈ cylDomain' e α θ) :
    (extChartAt (model 3) α).symm (cylPsi e α θ w) = e (cylCoordInv θ w) := by
  simp only [cylPsi]
  rw [(extChartAt (model 3) α).left_inv hw.2]
  rfl

omit [T2Space N] in
/-- A point of the working domain: its cylinder coordinates lie in the domain of the
straightening, and it is the image of a point of the compact set. -/
theorem mem_cylDomain_unpack {α : N} {θ : SpatialNeckSphere}
    {b : OrthonormalBasis (Fin 3) ℝ E3} {τ : ℝ} {y₀ : Model 3} {K : Set ST} {t : ℝ}
    {w : Model 3}
    (hp : (t, w) ∈ (cylStraightening e α θ).domain
      (modelDomain b τ y₀ K (cylStraightening e α θ).O)) :
    w ∈ cylDomain' e α θ ∧ ∃ z ∈ K, shiftedRealCoordinates b τ y₀ z = (t, cylPsi e α θ w) := by
  obtain ⟨hw, ⟨z, hz, hcz⟩, _⟩ := hp
  exact ⟨hw, z, interior_subset hz, hcz⟩

omit [T2Space N] in
/-- The field of a chart at the image of a point `z` of the space-time. -/
theorem chartCylField_of_point {α : N} {θ : SpatialNeckSphere}
    {b : OrthonormalBasis (Fin 3) ℝ E3} {τ : ℝ} {y₀ : Model 3} (v : ST → Model 3) {t : ℝ}
    {w : Model 3} {z : ST} (hcz : shiftedRealCoordinates b τ y₀ z = (t, cylPsi e α θ w)) :
    chartCylField e α θ b τ y₀ v (t, w) = cylVector e α (cylPsi e α θ w) (v z) := by
  have hs : (shiftedRealHomeomorph b τ y₀).symm (t, cylPsi e α θ w) = z := by
    rw [← hcz]
    exact (shiftedRealHomeomorph b τ y₀).symm_apply_apply z
  unfold chartCylField
  rw [hs]

omit [T2Space N] in
/-- **In one chart the field on the cylinder does not change along an axial segment.** -/
theorem chartCylField_axial {α : N} {θ : SpatialNeckSphere} {b : OrthonormalBasis (Fin 3) ℝ E3}
    {τ : ℝ} {y₀ : Model 3} {v : ST → Model 3} {Ω : Set (ℝ × Model 3)} {t : ℝ} {w : Model 3}
    {s : ℝ}
    (hseg : ∀ r ∈ Icc (0:ℝ) 1, ((t, w) + (r*s) • axialDir : ℝ × Model 3) ∈
      (cylStraightening e α θ).domain Ω)
    (hinv : (cylStraightening e α θ).field (fun x => v ((shiftedRealHomeomorph b τ y₀).symm x))
        ((t, w) + s • axialDir) =
      (cylStraightening e α θ).field (fun x => v ((shiftedRealHomeomorph b τ y₀).symm x)) (t, w)) :
    chartCylField e α θ b τ y₀ v (t, w + s • localModelBasis 2) =
      chartCylField e α θ b τ y₀ v (t, w) :=
  cylVector_axial_of_field e α θ hseg hinv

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

/-- **Two charts give the same vector on the cylinder.** Two common charts reading the same
CGH indices, two points of their working domains with the same time and the same point of the
cylinder: the two limits, read on the cylinder, coincide. -/
theorem chartCylField_eq_of_charts (U : ∀ k : ℕ, ℝ → SmoothVectorField (SourceDomain Phi k))
    {τ₁ τ₂ : ℝ} {α₁ α₂ : P.M} {y₁ y₂ : Model 3} {b₁ b₂ : OrthonormalBasis (Fin 3) ℝ E3}
    (a₁ : CGHCommonCoefficients Phi R bf hsrc htgt co τ₁ α₁ y₁ b₁)
    (a₂ : CGHCommonCoefficients Phi R bf hsrc htgt co τ₂ α₂ y₂ b₂)
    {μ : ℕ → ℕ} {N : ℕ} (hN₁ : a₁.start ≤ N) (hN₂ : a₂.start ≤ N)
    {K₁ K₂ : Set ST} (hK₁ : K₁ ⊆ parabolicCylinder a₁.outer) (hK₂ : K₂ ⊆ parabolicCylinder a₂.outer)
    {v₁ v₂ : ST → Model 3}
    (hc₁ : ∀ z ∈ K₁, Tendsto (fun n => localVectorCoordinates (a₁.center (μ n + N - a₁.start))
      (U (co.φ (a₁.start + (μ n + N - a₁.start))) (shiftedRealCoordinates b₁ τ₁ y₁ z).1)
      (shiftedRealCoordinates b₁ τ₁ y₁ z).2) atTop (𝓝 (v₁ z)))
    (hc₂ : ∀ z ∈ K₂, Tendsto (fun n => localVectorCoordinates (a₂.center (μ n + N - a₂.start))
      (U (co.φ (a₂.start + (μ n + N - a₂.start))) (shiftedRealCoordinates b₂ τ₂ y₂ z).1)
      (shiftedRealCoordinates b₂ τ₂ y₂ z).2) atTop (𝓝 (v₂ z)))
    {θ₁ θ₂ : SpatialNeckSphere} {t : ℝ} {w₁ w₂ : Model 3}
    (hp₁ : (t, w₁) ∈ (cylStraightening e α₁ θ₁).domain
      (modelDomain b₁ τ₁ y₁ K₁ (cylStraightening e α₁ θ₁).O))
    (hp₂ : (t, w₂) ∈ (cylStraightening e α₂ θ₂).domain
      (modelDomain b₂ τ₂ y₂ K₂ (cylStraightening e α₂ θ₂).O))
    (hq : cylCoordInv θ₁ w₁ = cylCoordInv θ₂ w₂) :
    chartCylField e α₁ θ₁ b₁ τ₁ y₁ v₁ (t, w₁) = chartCylField e α₂ θ₂ b₂ τ₂ y₂ v₂ (t, w₂) := by
  obtain ⟨hw₁, z₁, hzK₁, hcz₁⟩ := mem_cylDomain_unpack e hp₁
  obtain ⟨hw₂, z₂, hzK₂, hcz₂⟩ := mem_cylDomain_unpack e hp₂
  have hX : (extChartAt (model 3) α₁).symm (cylPsi e α₁ θ₁ w₁) =
      (extChartAt (model 3) α₂).symm (cylPsi e α₂ θ₂ w₂) := by
    rw [extChartAt_symm_cylPsi e hw₁, extChartAt_symm_cylPsi e hw₂, hq]
  have hy₁ : (shiftedRealCoordinates b₁ τ₁ y₁ z₁).2 = cylPsi e α₁ θ₁ w₁ :=
    congrArg Prod.snd hcz₁
  have hy₂ : (shiftedRealCoordinates b₂ τ₂ y₂ z₂).2 = cylPsi e α₂ θ₂ w₂ :=
    congrArg Prod.snd hcz₂
  have ht : (shiftedRealCoordinates b₁ τ₁ y₁ z₁).1 = (shiftedRealCoordinates b₂ τ₂ y₂ z₂).1 :=
    (congrArg Prod.fst hcz₁).trans (congrArg Prod.fst hcz₂).symm
  have hpt : (extChartAt (model 3) α₁).symm (shiftedRealCoordinates b₁ τ₁ y₁ z₁).2 =
      (extChartAt (model 3) α₂).symm (shiftedRealCoordinates b₂ τ₂ y₂ z₂).2 :=
    ((congrArg (extChartAt (model 3) α₁).symm hy₁).trans hX).trans
      (congrArg (extChartAt (model 3) α₂).symm hy₂).symm
  have hvec := cgh_limit_vector_eq Phi R bf hsrc htgt co U a₁ a₂ hN₁ hN₂ (hK₁ hzK₁) (hK₂ hzK₂)
    (hc₁ z₁ hzK₁) (hc₂ z₂ hzK₂) ht hpt
  rw [chartCylField_of_point e v₁ hcz₁, chartCylField_of_point e v₂ hcz₂]
  exact cylVector_congr_of_eq e hy₁ hy₂ hpt hvec

/-- **Gluing along the axis.** A family of common charts reading the same CGH indices, with
limits `v i` that are axially invariant in their working domains. Along an axial interval
`{θ} × D` with `D` connected, every point of which lies in the working domain of some chart of
the family, the field on the cylinder is constant: its values at two points of the interval,
read in any two charts whose working domains contain them, coincide. -/
theorem chartCylField_axial_glue {ι : Type*}
    (U : ∀ k : ℕ, ℝ → SmoothVectorField (SourceDomain Phi k))
    (τ : ι → ℝ) (α : ι → P.M) (y₀ : ι → Model 3) (b : ι → OrthonormalBasis (Fin 3) ℝ E3)
    (a : ∀ i, CGHCommonCoefficients Phi R bf hsrc htgt co (τ i) (α i) (y₀ i) (b i))
    (K : ι → Set ST) (v : ι → ST → Model 3) {μ : ℕ → ℕ} {N : ℕ} (s : Set ι)
    (hN : ∀ i ∈ s, (a i).start ≤ N) (hK : ∀ i ∈ s, K i ⊆ parabolicCylinder (a i).outer)
    (hconv : ∀ i ∈ s, ∀ z ∈ K i, Tendsto (fun n => localVectorCoordinates
      ((a i).center (μ n + N - (a i).start))
      (U (co.φ ((a i).start + (μ n + N - (a i).start)))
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
    exact chartCylField_eq_of_charts Phi R bf hsrc htgt co e U (a i) (a (idx z)) (hN i hi)
      (hN _ (hidx z hz).1) (hK i hi) (hK _ (hidx z hz).1) (hconv i hi) (hconv _ (hidx z hz).1)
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

end Glue

end BryantVerification.VectorTransport
