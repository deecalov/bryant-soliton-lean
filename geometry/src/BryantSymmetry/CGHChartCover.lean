import BryantSymmetry.SteadyWeakSphereHeat

/-! A finite cover of a compact time window by common charts, and the weak sphere equations
of the limit of the normalized soliton fields on such a window.

* `exists_chart_cover`: for a compact set of times `T` and an axial height `ζ₀`, take for
  every `(t₀, θ₀)` the chart of the manifold at the point `e (θ₀, ζ₀)`, centred at the time
  `t₀`, with any set `K` containing the origin in its interior. Finitely many of these charts
  cover `T × S²` at the height `ζ₀` by the interiors of their sets.
* `steady_normalized_CGH_weakSphereHeat_window`: for the charts of this form with the closed
  parabolic cylinders of a quarter of the common radius, the cover is no longer a hypothesis
  of `steady_normalized_CGH_weakSphereHeat`. On every window `[a₁, c₁]`, `c₁ < 0`, uniform
  bounds and the decay of the sources in these charts give a finite family of charts, one
  sequence of indices, continuous chart limits and a rough field `(W, u)` of the sphere which
  solves the split equations weakly on `(a₁, c₁)` and is the reading of the chart limits. -/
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

/-! ### Closed parabolic cylinders -/

/-- A closed parabolic cylinder is connected. -/
theorem closedParabolicCylinder_isPreconnected (r : ℝ) :
    IsPreconnected (closedParabolicCylinder (V := E3) r) := by
  have hc : IsPreconnected (Icc (-r ^ 2) (r ^ 2) ×ˢ Metric.closedBall (0:E3) r) :=
    ((convex_Icc _ _).prod (convex_closedBall (0:E3) r)).isPreconnected
  exact (WithLp.homeomorphProd 2 ℝ E3).isPreconnected_preimage.mpr hc

/-- The open parabolic cylinder lies in the closed one. -/
theorem parabolicCylinder_subset_closed (r : ℝ) :
    parabolicCylinder (V := E3) r ⊆ closedParabolicCylinder r := by
  intro z hz
  refine ⟨abs_le.mp hz.1.le, ?_⟩
  change z.snd ∈ Metric.closedBall (0:E3) r
  simpa only [Metric.mem_closedBall, dist_zero_right] using hz.2.le

/-- The origin is an interior point of a closed parabolic cylinder of positive radius. -/
theorem zero_mem_interior_closedParabolicCylinder {r : ℝ} (hr : 0 < r) :
    (0 : ST) ∈ interior (closedParabolicCylinder (V := E3) r) := by
  refine mem_interior.mpr ⟨parabolicCylinder r, parabolicCylinder_subset_closed r,
    parabolicCylinder_open r, ?_⟩
  refine ⟨?_, ?_⟩
  · change |(0:ℝ)| < r ^ 2
    rw [abs_zero]
    positivity
  · change ‖(0:E3)‖ < r
    rw [norm_zero]
    exact hr

/-- The centre of the shifted coordinates is the image of the origin. -/
theorem shiftedRealHomeomorph_symm_center (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ)
    (y₀ : Model 3) : (shiftedRealHomeomorph b τ y₀).symm (τ, y₀) = 0 := by
  rw [Homeomorph.symm_apply_eq]
  change (τ, y₀) = (τ, y₀) + realSpaceTimeCoordinates b 0
  rw [map_zero, add_zero]

/-! ### The cover -/

section Manifold

variable {N : Type*} [TopologicalSpace N] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) N]
  [IsManifold I3 ∞ N]

attribute [local instance] cghSupCharted cghSup_isManifold

variable (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N)

omit [IsManifold I3 ∞ N] in
/-- The points `(t, θ)` whose chart point at the height `ζ₀` is interior to `K` form a
neighbourhood of each of them. -/
theorem chart_cover_nhds {α : N} {b : OrthonormalBasis (Fin 3) ℝ E3} {τ : ℝ} {y₀ : Model 3}
    {K : Set ST} {t₀ : ℝ} {θ₀ : SpatialNeckSphere} (ζ₀ : ℝ)
    (hsrc : e (θ₀, ζ₀) ∈ (chartAt (Model 3) α).source)
    (hint : (shiftedRealHomeomorph b τ y₀).symm (t₀, extChartAt (model 3) α (e (θ₀, ζ₀))) ∈
      interior K) :
    {q : ℝ × SpatialNeckSphere | e (q.2, ζ₀) ∈ (chartAt (Model 3) α).source ∧
      (shiftedRealHomeomorph b τ y₀).symm (q.1, extChartAt (model 3) α (e (q.2, ζ₀))) ∈
        interior K} ∈ 𝓝 (t₀, θ₀) := by
  have hsrcE : (extChartAt (model 3) α).source = (chartAt (Model 3) α).source :=
    extChartAt_source (I := model 3) α
  let Φ : ℝ × SpatialNeckSphere → ST := fun q =>
    (shiftedRealHomeomorph b τ y₀).symm (q.1, extChartAt (model 3) α (e (q.2, ζ₀)))
  have hec : Continuous (fun q : ℝ × SpatialNeckSphere => e (q.2, ζ₀)) :=
    e.continuous.comp (continuous_snd.prodMk continuous_const)
  have hU : IsOpen {q : ℝ × SpatialNeckSphere | e (q.2, ζ₀) ∈ (chartAt (Model 3) α).source} :=
    (chartAt (Model 3) α).open_source.preimage hec
  have hΦ : ContinuousOn Φ
      {q : ℝ × SpatialNeckSphere | e (q.2, ζ₀) ∈ (chartAt (Model 3) α).source} :=
    (shiftedRealHomeomorph b τ y₀).symm.continuous.comp_continuousOn
      (continuous_fst.continuousOn.prodMk
        ((continuousOn_extChartAt (I := model 3) α).comp hec.continuousOn
          (fun p hp => by rw [hsrcE]; exact hp)))
  exact (hΦ.isOpen_inter_preimage hU isOpen_interior (t := interior K)).mem_nhds ⟨hsrc, hint⟩

omit [IsManifold I3 ∞ N] in
/-- **A finite cover by charts centred on the cylinder.** For a compact set of times `T` and
an axial height `ζ₀`: the charts at the points `e (θ₀, ζ₀)`, centred at the times `t₀ ∈ T`,
each with a set containing the origin in its interior, have a finite subfamily whose interiors
contain the chart point over every `(t, θ)`, `t ∈ T`, at the height `ζ₀`. -/
theorem exists_chart_cover (b₀ : OrthonormalBasis (Fin 3) ℝ E3) (ζ₀ : ℝ) {T : Set ℝ}
    (hT : IsCompact T) (K : ↥(T ×ˢ (univ : Set SpatialNeckSphere)) → Set ST)
    (hK : ∀ i, (0 : ST) ∈ interior (K i)) :
    ∃ s : Finset ↥(T ×ˢ (univ : Set SpatialNeckSphere)), ∀ t ∈ T, ∀ θ : SpatialNeckSphere,
      ∃ i ∈ s, e (θ, ζ₀) ∈ (chartAt (Model 3) (e (i.1.2, ζ₀))).source ∧
        (shiftedRealHomeomorph b₀ i.1.1
          (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀)))).symm
          (t, extChartAt (model 3) (e (i.1.2, ζ₀)) (e (θ, ζ₀))) ∈ interior (K i) := by
  have hcomp : IsCompact (T ×ˢ (univ : Set SpatialNeckSphere)) := hT.prod isCompact_univ
  obtain ⟨s, hs⟩ := hcomp.elim_nhds_subcover'
    (fun p hp => {q : ℝ × SpatialNeckSphere |
      e (q.2, ζ₀) ∈ (chartAt (Model 3) (e (p.2, ζ₀))).source ∧
      (shiftedRealHomeomorph b₀ p.1 (extChartAt (model 3) (e (p.2, ζ₀)) (e (p.2, ζ₀)))).symm
        (q.1, extChartAt (model 3) (e (p.2, ζ₀)) (e (q.2, ζ₀))) ∈ interior (K ⟨p, hp⟩)})
    (fun p hp => chart_cover_nhds e ζ₀ (mem_chart_source (Model 3) (e (p.2, ζ₀))) (by
      rw [shiftedRealHomeomorph_symm_center]
      exact hK ⟨p, hp⟩))
  refine ⟨s, fun t ht θ => ?_⟩
  have hmem := hs (⟨ht, mem_univ θ⟩ : (t, θ) ∈ T ×ˢ (univ : Set SpatialNeckSphere))
  obtain ⟨i, hi, h1, h2⟩ := mem_iUnion₂.mp hmem
  exact ⟨i, hi, h1, h2⟩

end Manifold

/-! ### The limit of the normalized soliton fields on a compact window -/

attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

/-- **The limit of the normalized soliton fields on a compact window of negative times.** From
the soliton and an escaping sequence alone. Fix an orthonormal basis, a window `[a₁, c₁]`,
`c₁ < 0`, and an axial height `ζ₀`, and suppose that in every common chart at a point
`e (θ₀, ζ₀)` centred at a time of the window the components of field and source are uniformly
bounded and the components of the source tend to zero. Then there are finitely many such
charts (indexed by their centres `(τ₀, θ₀)`), each with the closed parabolic cylinder of a
quarter of its common radius, one sequence of indices and continuous limits `v i` of the
fields on these cylinders, and a rough field `(W, u)` of the sphere which solves the split
equations weakly on `(a₁, c₁)` and such that over every `(t, θ)` of the window some chart of
the family has its point at the height `ζ₀` in the interior of its cylinder and reads
`(W t θ, u t θ)` there. -/
theorem steady_normalized_CGH_weakSphereHeat_window (h : SteadyNoncollapsed3 g f κ) (p : M)
    (x : ℕ → M)
    (hescape : Tendsto (fun n => (riemannianEDistOf g p (x n)).toReal) atTop atTop) :
    ∃ (P : PointedRiemannianManifold.{u,0,0} I3) (phi : ℕ → ℕ), StrictMono phi ∧
      ∃ (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
        (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
        (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
        (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
        (mark : SpatialNeckSphere)
        (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ P.M),
        e (mark, 0) = P.basepoint ∧
        (∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) e =
          scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num))) ∧
        ∃ A : ∀ (τ₀ : ℝ), τ₀ < 0 → ∀ (α : P.M) (y₀ : Model 3),
          y₀ ∈ (extChartAt (model 3) α).target → ∀ b : OrthonormalBasis (Fin 3) ℝ E3,
          CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b,
        ∀ (V : ℕ → SmoothVectorField M) (d : ℕ → ℝ),
        let U := fun k t => cghSupVector Phi k
          (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
        let Q := fun k t => cghSupVector Phi k
          (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t)
        ∀ (b₀ : OrthonormalBasis (Fin 3) ℝ E3) {a₁ c₁ : ℝ} (hc₁ : c₁ < 0) (ζ₀ : ℝ),
        (∀ (τ₀ : ℝ) (hτ₀ : τ₀ ∈ Icc a₁ c₁) (θ₀ : SpatialNeckSphere),
          let a := A τ₀ (lt_of_le_of_lt hτ₀.2 hc₁) (e (θ₀, ζ₀))
            (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀)))
            (mem_extChartAt_target (I := model 3) (e (θ₀, ζ₀))) b₀
          ∃ B S : ℝ, 0 ≤ B ∧ 0 ≤ S ∧
            (∀ n k z, z ∈ parabolicCylinder a.radius →
              ‖vectorFamilyEuclidean (U (co.φ (a.start+n))) (a.center n) b₀ τ₀
                (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) k z‖ ≤ B) ∧
            (∀ n k z, z ∈ parabolicCylinder a.radius →
              ‖vectorFamilyEuclidean (Q (co.φ (a.start+n))) (a.center n) b₀ τ₀
                (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) k z‖ ≤ S) ∧
            ∃ src : ℕ → ℝ, Tendsto src atTop (𝓝 0) ∧ ∀ᶠ n in atTop, ∀ k z,
              z ∈ parabolicCylinder a.radius →
              ‖vectorFamilyEuclidean (Q (co.φ (a.start+n))) (a.center n) b₀ τ₀
                (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) k z‖ ≤ src n) →
        ∃ (s : Finset ↥(Icc a₁ c₁ ×ˢ (univ : Set SpatialNeckSphere))) (N : ℕ) (μ : ℕ → ℕ)
          (v : ↥(Icc a₁ c₁ ×ˢ (univ : Set SpatialNeckSphere)) → ST → Model 3), StrictMono μ ∧
          (∀ i ∈ s,
            let a := A i.1.1 (lt_of_le_of_lt i.2.1.2 hc₁) (e (i.1.2, ζ₀))
              (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀)))
              (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀
            a.start ≤ N ∧ ContinuousOn (v i) (closedParabolicCylinder (V := E3) (a.radius/4)) ∧
            ∀ z ∈ closedParabolicCylinder (V := E3) (a.radius/4),
              Tendsto (fun n => localVectorCoordinates (a.center (μ n + N - a.start))
                (U (co.φ (a.start + (μ n + N - a.start)))
                  (shiftedRealCoordinates b₀ i.1.1
                    (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) z).1)
                (shiftedRealCoordinates b₀ i.1.1
                  (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) z).2)
                atTop (𝓝 (v i z))) ∧
          ∃ (W : ℝ → RoughSphereVector) (u : ℝ → SpatialNeckSphere → ℝ),
            WeakSphereVectorHeat a₁ c₁ W ∧ WeakSphereScalarHeat a₁ c₁ u ∧
            ∀ t ∈ Icc a₁ c₁, ∀ θ : SpatialNeckSphere, ∃ i ∈ s,
              e (θ, ζ₀) ∈ (chartAt (Model 3) (e (i.1.2, ζ₀))).source ∧
              (shiftedRealHomeomorph b₀ i.1.1
                (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀)))).symm
                (t, extChartAt (model 3) (e (i.1.2, ζ₀)) (e (θ, ζ₀))) ∈
                interior (closedParabolicCylinder (V := E3) ((A i.1.1 (lt_of_le_of_lt i.2.1.2 hc₁) (e (i.1.2, ζ₀))
                  (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀)))
                  (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).radius/4)) ∧
              chartCylField e (e (i.1.2, ζ₀)) θ b₀ i.1.1
                (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (v i)
                (t, cylCoord θ (θ, ζ₀)) = ((W t θ : E2), u t θ) := by
  classical
  obtain ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,mark,e,hmark,hmodel,A,H⟩ :=
    steady_normalized_CGH_weakSphereHeat h p x hescape
  refine ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,mark,e,hmark,hmodel,A,?_⟩
  intro V d
  dsimp only
  intro b₀ a₁ c₁ hc₁ ζ₀ hbd
  -- the family of charts
  have hτ : ∀ i : ↥(Icc a₁ c₁ ×ˢ (univ : Set SpatialNeckSphere)), i.1.1 < 0 :=
    fun i => lt_of_le_of_lt i.2.1.2 hc₁
  have hrad : ∀ i : ↥(Icc a₁ c₁ ×ˢ (univ : Set SpatialNeckSphere)),
      0 < (A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀)))
        (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).radius := fun i =>
    (A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀)))
      (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).radius_pos
  obtain ⟨s, hs⟩ := exists_chart_cover e b₀ ζ₀ (isCompact_Icc (a := a₁) (b := c₁))
    (fun i => closedParabolicCylinder (V := E3)
      ((A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀)))
        (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).radius/4))
    (fun i => zero_mem_interior_closedParabolicCylinder (by linarith [hrad i]))
  choose B S hBS using fun i : ↥(Icc a₁ c₁ ×ˢ (univ : Set SpatialNeckSphere)) =>
    hbd i.1.1 i.2.1 i.1.2
  obtain ⟨μ, hμ, v, hv, Hw⟩ := H V d s (fun i => i.1.1) hτ (fun i => e (i.1.2, ζ₀))
    (fun i => extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀)))
    (fun i => mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) (fun _ => b₀)
    (fun i => closedParabolicCylinder (V := E3)
      ((A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀)))
        (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).radius/4))
    B S
    (s.sup fun i => (A i.1.1 (hτ i) (e (i.1.2, ζ₀))
      (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀)))
      (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).start)
    (fun i hi => ⟨(hBS i).1, (hBS i).2.1, closedParabolicCylinder_compact _,
      closedParabolicCylinder_isPreconnected _,
      closedParabolicCylinder_subset (by linarith [hrad i]) (by linarith [hrad i]),
      Finset.le_sup (f := fun i : ↥(Icc a₁ c₁ ×ˢ (univ : Set SpatialNeckSphere)) =>
        (A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀)))
          (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).start) hi,
      (hBS i).2.2.1, (hBS i).2.2.2.1⟩)
    (fun i _ => (hBS i).2.2.2.2)
  obtain ⟨W, u, hW, hu, hread⟩ := Hw (a₀ := a₁) (c₀ := c₁) (by linarith) ζ₀
    (fun t ht θ => hs t (Ioo_subset_Icc_self ht) θ)
  refine ⟨s, s.sup fun i => (A i.1.1 (hτ i) (e (i.1.2, ζ₀))
      (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀)))
      (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).start,
    μ, v, hμ, ?_, W, u, hW, hu, ?_⟩
  · intro i hi
    exact ⟨Finset.le_sup (f := fun i : ↥(Icc a₁ c₁ ×ˢ (univ : Set SpatialNeckSphere)) =>
        (A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀)))
          (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).start) hi,
      (hv i hi).1, (hv i hi).2⟩
  · intro t ht θ
    obtain ⟨i, hi, h1, h2⟩ := hs t ht θ
    exact ⟨i, hi, h1, h2, hread t θ i hi h1 h2⟩

end BryantVerification.VectorTransport
