import BryantSymmetry.SteadyLimitEstimate
import BryantSymmetry.SteadyDiagonalLimit
import BryantSymmetry.CGHPotentialWindow

/-! The cylinder estimate for the limit of the normalized soliton fields on the whole window.

`steady_normalized_CGH_limit_estimate` stops at a time `c₁ < 0`, asks for the bounds at every
index, and its companion asks for the potential window and for scales at least one. Here:

* the window is `(1-λ, 0)`, `λ > 1`: the charts centred at the times of `[1-λ, 0)` have a
  countable subfamily covering it (`exists_countable_chart_cover`), and the limit is taken
  along a diagonal sequence (`steady_normalized_CGH_weakSphereHeat_diag`);
* the bound `C` of the squared norms of the normalized fields at the chart points is required
  only from some index on, separately in every chart;
* in `steady_normalized_CGH_limit_estimate_of_drift` the sources are controlled by the decay
  of the drift `|Q| ≤ B u^{-9/16}` and the normalization `d ≥ r^{15/32}` alone: the potential
  window at the chart points is derived (`steady_cgh_flowed_potential_window`) and the scales
  are at least one from some index on.

The conclusion: a countable family of charts, one sequence of CGH indices `co.φ (μ n)` along
which the fields converge in every chart of the family, and a rough field `(W, u)` of the
sphere read from the limits, such that `(W, u)` is a weak solution of the split equations on
`(1-λ, 0)`, `2(1-t)|W|² + u² ≤ C` on `[1-λ, 0)`, and on `[1-λ/2, 0)` the field is within
`weakWindowConstant·C·(1-t)/λ` of a multiple of the axial field. -/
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

/-! ### A countable cover -/

section Manifold

variable {N : Type*} [TopologicalSpace N] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) N]
  [IsManifold I3 ∞ N]

attribute [local instance] cghSupCharted cghSup_isManifold

variable (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N)

omit [IsManifold I3 ∞ N] in
/-- **A countable cover by charts centred on the cylinder.** For any set of times `T` and an
axial height `ζ₀`: the charts at the points `e (θ₀, ζ₀)`, centred at the times `t₀ ∈ T`, each
with a set containing the origin in its interior, have a countable subfamily whose interiors
contain the chart point over every `(t, θ)`, `t ∈ T`, at the height `ζ₀`. -/
theorem exists_countable_chart_cover (b₀ : OrthonormalBasis (Fin 3) ℝ E3) (ζ₀ : ℝ) (T : Set ℝ)
    (K : ↥(T ×ˢ (univ : Set SpatialNeckSphere)) → Set ST)
    (hK : ∀ i, (0 : ST) ∈ interior (K i)) :
    ∃ s : Set ↥(T ×ˢ (univ : Set SpatialNeckSphere)), s.Countable ∧
      ∀ t ∈ T, ∀ θ : SpatialNeckSphere,
      ∃ i ∈ s, e (θ, ζ₀) ∈ (chartAt (Model 3) (e (i.1.2, ζ₀))).source ∧
        (shiftedRealHomeomorph b₀ i.1.1
          (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀)))).symm
          (t, extChartAt (model 3) (e (i.1.2, ζ₀)) (e (θ, ζ₀))) ∈ interior (K i) := by
  obtain ⟨s, hsc, hsU⟩ := TopologicalSpace.countable_cover_nhds
    (f := fun i : ↥(T ×ˢ (univ : Set SpatialNeckSphere)) =>
      (Subtype.val ⁻¹' {q : ℝ × SpatialNeckSphere |
        e (q.2, ζ₀) ∈ (chartAt (Model 3) (e (i.1.2, ζ₀))).source ∧
        (shiftedRealHomeomorph b₀ i.1.1
          (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀)))).symm
          (q.1, extChartAt (model 3) (e (i.1.2, ζ₀)) (e (q.2, ζ₀))) ∈ interior (K i)} :
        Set ↥(T ×ˢ (univ : Set SpatialNeckSphere))))
    (fun i => continuous_subtype_val.continuousAt.preimage_mem_nhds
      (chart_cover_nhds e ζ₀ (mem_chart_source (Model 3) (e (i.1.2, ζ₀))) (by
        rw [shiftedRealHomeomorph_symm_center]
        exact hK i)))
  refine ⟨s, hsc, fun t ht θ => ?_⟩
  have hmem : (⟨(t, θ), ⟨ht, mem_univ θ⟩⟩ : ↥(T ×ˢ (univ : Set SpatialNeckSphere))) ∈
      (univ : Set ↥(T ×ˢ (univ : Set SpatialNeckSphere))) := mem_univ _
  rw [← hsU] at hmem
  obtain ⟨i, hi, h1, h2⟩ := mem_iUnion₂.mp hmem
  exact ⟨i, hi, h1, h2⟩

end Manifold

/-! ### The estimate -/

attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

/-- **The cylinder estimate for the limit of the normalized soliton fields, on the whole
window.** From the soliton and an escaping sequence alone, on the CGH data carrying the
classified shrinking cylinder: fix `λ > 1` and an axial height `ζ₀`, and suppose that in every
common chart at a point `e (θ₀, ζ₀)` centred at a time of `[1-λ, 0)`, from some index on, the
squared norms of the normalized fields in the source metrics are at most `C` at the points of
the working cylinder and the components of the sources are bounded by a sequence tending to
zero. Then there are a countable family of such charts, one sequence of CGH indices and
continuous chart limits, and a rough field `(W, u)` of the sphere read from them, which is a
weak solution of the split equations on `(1-λ, 0)`, satisfies `2(1-t)|W|² + u² ≤ C` on
`[1-λ, 0)`, and on `[1-λ/2, 0)` is within `weakWindowConstant·C·(1-t)/λ` of a multiple of the
axial field. -/
theorem steady_normalized_CGH_limit_estimate_halfline (h : SteadyNoncollapsed3 g f κ) (p : M)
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
        ∀ (b₀ : OrthonormalBasis (Fin 3) ℝ E3) {lam C : ℝ} (_ : 1 < lam) (_ : 0 ≤ C) (ζ₀ : ℝ),
        (∀ (τ₀ : ℝ) (hτ₀ : τ₀ ∈ Ico (1-lam) (0:ℝ)) (θ₀ : SpatialNeckSphere),
          let a := A τ₀ hτ₀.2 (e (θ₀, ζ₀))
            (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀)))
            (mem_extChartAt_target (I := model 3) (e (θ₀, ζ₀))) b₀
          (∀ᶠ n in atTop, ∀ z ∈ parabolicCylinder a.radius,
            (supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+n))
              (shiftedRealCoordinates b₀ τ₀
                (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) z).1)).inner
              ((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b₀ τ₀
                (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) z).2)
              (U (co.φ (a.start+n)) (shiftedRealCoordinates b₀ τ₀
                  (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) z).1
                ((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b₀ τ₀
                  (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) z).2))
              (U (co.φ (a.start+n)) (shiftedRealCoordinates b₀ τ₀
                  (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) z).1
                ((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b₀ τ₀
                  (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) z).2)) ≤ C) ∧
          ∃ src : ℕ → ℝ, Tendsto src atTop (𝓝 0) ∧ ∀ᶠ n in atTop, ∀ k z,
            z ∈ parabolicCylinder a.radius →
            ‖vectorFamilyEuclidean (Q (co.φ (a.start+n))) (a.center n) b₀ τ₀
              (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) k z‖ ≤ src n) →
        ∃ (s : Set ↥(Ico (1-lam) (0:ℝ) ×ˢ (univ : Set SpatialNeckSphere))) (μ : ℕ → ℕ)
          (v : ↥(Ico (1-lam) (0:ℝ) ×ˢ (univ : Set SpatialNeckSphere)) → ST → Model 3), s.Countable ∧ StrictMono μ ∧
          (∀ i ∈ s,
            let a := A i.1.1 i.2.1.2 (e (i.1.2, ζ₀))
              (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀)))
              (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀
            ContinuousOn (v i) (closedParabolicCylinder (V := E3) (a.radius/4)) ∧
            ∀ z ∈ closedParabolicCylinder (V := E3) (a.radius/4),
              Tendsto (fun n => localVectorCoordinates (a.center (μ n - a.start))
                (U (co.φ (a.start + (μ n - a.start)))
                  (shiftedRealCoordinates b₀ i.1.1
                    (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) z).1)
                (shiftedRealCoordinates b₀ i.1.1
                  (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) z).2)
                atTop (𝓝 (v i z))) ∧
          ∃ (W : ℝ → RoughSphereVector) (u : ℝ → SpatialNeckSphere → ℝ),
            WeakSphereVectorHeat (1-lam) 0 W ∧ WeakSphereScalarHeat (1-lam) 0 u ∧
            (∀ t ∈ Ico (1-lam) (0:ℝ), ∀ θ : SpatialNeckSphere, ∃ i ∈ s,
              e (θ, ζ₀) ∈ (chartAt (Model 3) (e (i.1.2, ζ₀))).source ∧
              (shiftedRealHomeomorph b₀ i.1.1
                (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀)))).symm
                (t, extChartAt (model 3) (e (i.1.2, ζ₀)) (e (θ, ζ₀))) ∈
                interior (closedParabolicCylinder (V := E3) ((A i.1.1 i.2.1.2 (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).radius/4)) ∧
              chartCylField e (e (i.1.2, ζ₀)) θ b₀ i.1.1
                (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (v i)
                (t, cylCoord θ (θ, ζ₀)) = ((W t θ : E2), u t θ)) ∧
            (∀ t ∈ Ico (1-lam) (0:ℝ), ∀ θ : SpatialNeckSphere,
              2*(1-t)*roundAngularMetric.inner θ (W t θ) (W t θ) + (u t θ)^2 ≤ C) ∧
            ∀ t ∈ Ico (1-lam/2) (0:ℝ), ∃ c₀ : ℝ, ∀ θ : SpatialNeckSphere,
              2*(1-t)*roundAngularMetric.inner θ (W t θ) (W t θ) + (u t θ - c₀)^2 ≤
                weakWindowConstant*C*((1-t)/lam) := by
  classical
  obtain ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,mark,e,hmark,hmodel,A,H⟩ :=
    steady_normalized_CGH_weakSphereHeat_diag h p x hescape
  refine ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,mark,e,hmark,hmodel,A,?_⟩
  intro V d
  dsimp only
  intro b₀ lam C hlam hC ζ₀ hgeo
  -- the family of charts
  have hτ : ∀ i : ↥(Ico (1-lam) (0:ℝ) ×ˢ (univ : Set SpatialNeckSphere)), i.1.1 < 0 := fun i => i.2.1.2
  have hrad : ∀ i : ↥(Ico (1-lam) (0:ℝ) ×ˢ (univ : Set SpatialNeckSphere)), 0 < (A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).radius := fun i => (A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).radius_pos
  obtain ⟨s, hsc, hs⟩ := exists_countable_chart_cover e b₀ ζ₀ (Ico (1-lam) (0:ℝ))
    (fun i => closedParabolicCylinder (V := E3) ((A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).radius/4))
    (fun i => zero_mem_interior_closedParabolicCylinder (by linarith [hrad i]))
  have key := H V d s hsc (fun i => i.1.1) hτ (fun i => e (i.1.2, ζ₀))
    (fun i => extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀)))
    (fun i => mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) (fun _ => b₀)
    (fun i => closedParabolicCylinder (V := E3) ((A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).radius/4))
    (fun i => Real.sqrt (9*(A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).A*C))
    (fun i hi => by
      obtain ⟨hfield, hdecay⟩ := hgeo i.1.1 i.2.1 i.1.2
      refine ⟨Real.sqrt_nonneg _, closedParabolicCylinder_compact _,
        closedParabolicCylinder_isPreconnected _,
        closedParabolicCylinder_subset (by linarith [hrad i]) (by linarith [hrad i]), ?_, hdecay⟩
      filter_upwards [hfield] with n hn
      intro k z hz
      have hro : parabolicCylinder (V := E3) (A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).radius ⊆ parabolicCylinder (A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).outer :=
        parabolicCylinder_mono (A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).radius_pos.le (A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).radius_lt_outer.le
      have hbound := (A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).bounds n z hz
      have hh := localVectorCoordinates_bound _ ((A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).center n) b₀ _ ((A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).chart n z (hro hz))
        (A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).A_pos hC hbound.1 hbound.2.1 (hn z hz) k
      simpa only [vectorFamilyEuclidean, complexCoordinateLift, complexModelComponent_apply,
        Complex.norm_real, Real.norm_eq_abs] using hh)
  dsimp only at key
  obtain ⟨μ, hμ, v, hv, Hw⟩ := key
  obtain ⟨W, u, hW, hu, hread⟩ := Hw (a₀ := 1-lam) (c₀ := 0) (by norm_num) ζ₀
    (fun t ht θ => hs t (Ioo_subset_Ico_self ht) θ)
  have hreadI : ∀ t ∈ Ico (1-lam) (0:ℝ), ∀ θ : SpatialNeckSphere, ∃ i ∈ s,
      e (θ, ζ₀) ∈ (chartAt (Model 3) (e (i.1.2, ζ₀))).source ∧
      (shiftedRealHomeomorph b₀ i.1.1 (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀)))).symm
        (t, extChartAt (model 3) (e (i.1.2, ζ₀)) (e (θ, ζ₀))) ∈
        interior (closedParabolicCylinder (V := E3) ((A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).radius/4)) ∧
      chartCylField e (e (i.1.2, ζ₀)) θ b₀ i.1.1 (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (v i)
        (t, cylCoord θ (θ, ζ₀)) = ((W t θ : E2), u t θ) := by
    intro t ht θ
    obtain ⟨i, hi, h1, h2⟩ := hs t ht θ
    exact ⟨i, hi, h1, h2, hread t θ i hi h1 h2⟩
  -- the bound of the fields passes to the reading
  have hWu : ∀ t ∈ Ico (1-lam) (0:ℝ), ∀ θ : SpatialNeckSphere,
      2*(1-t)*roundAngularMetric.inner θ (W t θ) (W t θ) + (u t θ)^2 ≤ C := by
    intro t ht θ
    obtain ⟨i, hi, hsrc_i, hint_i, hrd⟩ := hreadI t ht θ
    obtain ⟨-, hconv⟩ := hv i hi
    obtain ⟨hfield, -⟩ := hgeo i.1.1 i.2.1 i.1.2
    obtain ⟨m₀, hm₀⟩ := eventually_atTop.mp hfield
    have hstart : (A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).start ≤ μ ((A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).start + m₀) := (Nat.le_add_right _ _).trans (hμ.id_le _)
    have hσ : StrictMono (fun n => μ (n + ((A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).start + m₀)) - (A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).start) :=
      strictMono_tail_sub hμ hstart
    have hge : ∀ n, m₀ ≤ μ (n + ((A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).start + m₀)) - (A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).start := by
      intro n
      have h1 : n + ((A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).start + m₀) ≤ μ (n + ((A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).start + m₀)) := hμ.id_le _
      omega
    have hr := hrad i
    have hzK := interior_subset hint_i
    have hz : (shiftedRealHomeomorph b₀ i.1.1 (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀)))).symm
        (t, extChartAt (model 3) (e (i.1.2, ζ₀)) (e (θ, ζ₀))) ∈
        parabolicCylinder (V := E3) (A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).radius :=
      closedParabolicCylinder_subset (by linarith) (by linarith) hzK
    have hsh : shiftedRealCoordinates b₀ i.1.1 (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀)))
        ((shiftedRealHomeomorph b₀ i.1.1 (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀)))).symm
          (t, extChartAt (model 3) (e (i.1.2, ζ₀)) (e (θ, ζ₀)))) =
        (t, extChartAt (model 3) (e (i.1.2, ζ₀)) (e (θ, ζ₀))) :=
      (shiftedRealHomeomorph b₀ i.1.1 (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀)))).apply_symm_apply _
    have hc := hconv _ hzK
    rw [hsh] at hc
    have hc' := tendsto_reindex (fun j => localVectorCoordinates ((A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).center j)
      (cghSupVector Phi (co.φ ((A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).start + j))
        (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi (co.φ ((A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).start + j)))))⁻¹)
          (d (co.φ ((A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).start + j))) (V (co.φ ((A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).start + j))) t))
      (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (θ, ζ₀))))
      (σ := fun n => μ n - (A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).start)
      (σ' := fun n => μ (n + ((A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).start + m₀)) - (A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).start)
      (ρ := fun n => n + ((A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).start + m₀)) (tendsto_add_atTop_nat _) (fun n => rfl) hc
    have hb := cgh_reading_bound Phi R bf hsrc htgt co e rfl hmodel (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) b₀
      (A i.1.1 (hτ i) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀)
      (fun k t => cghSupVector Phi k
        (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t))
      hσ hz hsh hc' (C := C) (fun n => by
        have h1 := hm₀ _ (hge n) _ hz
        rw [hsh] at h1
        exact h1)
    have hV : (cylVector e (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (θ, ζ₀)))
        (v i ((shiftedRealHomeomorph b₀ i.1.1 (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀)))).symm
          (t, extChartAt (model 3) (e (i.1.2, ζ₀)) (e (θ, ζ₀))))) : E2 × ℝ) =
        ((W t θ : E2), u t θ) :=
      (chartCylField_cylCoord e (e (i.1.2, ζ₀)) b₀ i.1.1 (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (v i) t θ ζ₀).symm.trans hrd
    rw [hV] at hb
    have hpt : (e.symm ((extChartAt (model 3) (e (i.1.2, ζ₀))).symm
        (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (θ, ζ₀))))).1 = θ := by
      rw [(extChartAt (model 3) (e (i.1.2, ζ₀))).left_inv (by
        rw [extChartAt_source (I := model 3)]
        exact hsrc_i), e.symm_apply_apply]
    have hcg := roundAngular_inner_congr hpt (W t θ)
    change 2*(1-t)*roundAngularMetric.inner (e.symm ((extChartAt (model 3) (e (i.1.2, ζ₀))).symm
      (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (θ, ζ₀))))).1 (W t θ) (W t θ) + (u t θ)^2 ≤ C at hb
    rw [hcg] at hb
    exact hb
  refine ⟨s, μ, v, hsc, hμ, fun i hi => hv i hi, W, u, hW, hu, hreadI, hWu, ?_⟩
  have hest := weakWindowConstant_spec (le_refl (0:ℝ)) (by linarith : 1 - (0:ℝ) < lam) W u hW hu
    hC (fun t ht θ => hWu t (Ioo_subset_Ico_self ht) θ)
  intro t ht
  obtain ⟨c₀, hc₀⟩ := hest t ht
  refine ⟨c₀, fun θ => ?_⟩
  have h1 := hc₀ θ
  rw [sub_zero, one_mul] at h1
  exact h1

/-- **The cylinder estimate for the limit of the normalized soliton fields, from the decay
of the drift.** The hypothesis on the sources of
`steady_normalized_CGH_limit_estimate_halfline` is replaced by the decay of the actual drift
`|Q| ≤ B u^{-9/16}`, in the potential with any base point, and the normalization
`d ≥ r^{15/32}`. The only remaining hypothesis in the charts is the bound `C` of the
normalized fields from some index on. -/
theorem steady_normalized_CGH_limit_estimate_of_drift (h : SteadyNoncollapsed3 g f κ) (p : M)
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
        ∀ (b₀ : OrthonormalBasis (Fin 3) ℝ E3) {lam C : ℝ} (_ : 1 < lam) (_ : 0 ≤ C) (ζ₀ : ℝ)
          (p₀ : M) {B : ℝ} (_ : 0 ≤ B),
        (∀ k (q : M), Real.sqrt (g.inner q (vectorDrift g f (V k) q)
          (vectorDrift g f (V k) q)) ≤ B*(shiftedPotential f p₀ q)^(-(9/16:ℝ))) →
        (∀ k, ((metricScalarAt g (x (phi k)))⁻¹)^(15/32:ℝ) ≤ d k) →
        (∀ (τ₀ : ℝ) (hτ₀ : τ₀ ∈ Ico (1-lam) (0:ℝ)) (θ₀ : SpatialNeckSphere),
          let a := A τ₀ hτ₀.2 (e (θ₀, ζ₀))
            (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀)))
            (mem_extChartAt_target (I := model 3) (e (θ₀, ζ₀))) b₀
          (∀ᶠ n in atTop, ∀ z ∈ parabolicCylinder a.radius,
            (supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+n))
              (shiftedRealCoordinates b₀ τ₀
                (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) z).1)).inner
              ((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b₀ τ₀
                (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) z).2)
              (U (co.φ (a.start+n)) (shiftedRealCoordinates b₀ τ₀
                  (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) z).1
                ((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b₀ τ₀
                  (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) z).2))
              (U (co.φ (a.start+n)) (shiftedRealCoordinates b₀ τ₀
                  (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) z).1
                ((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b₀ τ₀
                  (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) z).2)) ≤ C)) →
        ∃ (s : Set ↥(Ico (1-lam) (0:ℝ) ×ˢ (univ : Set SpatialNeckSphere))) (μ : ℕ → ℕ)
          (v : ↥(Ico (1-lam) (0:ℝ) ×ˢ (univ : Set SpatialNeckSphere)) → ST → Model 3), s.Countable ∧ StrictMono μ ∧
          (∀ i ∈ s,
            let a := A i.1.1 i.2.1.2 (e (i.1.2, ζ₀))
              (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀)))
              (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀
            ContinuousOn (v i) (closedParabolicCylinder (V := E3) (a.radius/4)) ∧
            ∀ z ∈ closedParabolicCylinder (V := E3) (a.radius/4),
              Tendsto (fun n => localVectorCoordinates (a.center (μ n - a.start))
                (U (co.φ (a.start + (μ n - a.start)))
                  (shiftedRealCoordinates b₀ i.1.1
                    (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) z).1)
                (shiftedRealCoordinates b₀ i.1.1
                  (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) z).2)
                atTop (𝓝 (v i z))) ∧
          ∃ (W : ℝ → RoughSphereVector) (u : ℝ → SpatialNeckSphere → ℝ),
            WeakSphereVectorHeat (1-lam) 0 W ∧ WeakSphereScalarHeat (1-lam) 0 u ∧
            (∀ t ∈ Ico (1-lam) (0:ℝ), ∀ θ : SpatialNeckSphere, ∃ i ∈ s,
              e (θ, ζ₀) ∈ (chartAt (Model 3) (e (i.1.2, ζ₀))).source ∧
              (shiftedRealHomeomorph b₀ i.1.1
                (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀)))).symm
                (t, extChartAt (model 3) (e (i.1.2, ζ₀)) (e (θ, ζ₀))) ∈
                interior (closedParabolicCylinder (V := E3) ((A i.1.1 i.2.1.2 (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).radius/4)) ∧
              chartCylField e (e (i.1.2, ζ₀)) θ b₀ i.1.1
                (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (v i)
                (t, cylCoord θ (θ, ζ₀)) = ((W t θ : E2), u t θ)) ∧
            (∀ t ∈ Ico (1-lam) (0:ℝ), ∀ θ : SpatialNeckSphere,
              2*(1-t)*roundAngularMetric.inner θ (W t θ) (W t θ) + (u t θ)^2 ≤ C) ∧
            ∀ t ∈ Ico (1-lam/2) (0:ℝ), ∃ c₀ : ℝ, ∀ θ : SpatialNeckSphere,
              2*(1-t)*roundAngularMetric.inner θ (W t θ) (W t θ) + (u t θ - c₀)^2 ≤
                weakWindowConstant*C*((1-t)/lam) := by
  obtain ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,mark,e,hmark,hmodel,A,H⟩ :=
    steady_normalized_CGH_limit_estimate_halfline h p x hescape
  refine ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,mark,e,hmark,hmodel,A,?_⟩
  intro V d
  dsimp only
  intro b₀ lam C hlam hC ζ₀ p₀ B hB hsource hd hfield
  exact H V d b₀ hlam hC ζ₀ (by
    dsimp only
    intro τ₀ hτ₀ θ₀
    exact ⟨hfield τ₀ hτ₀ θ₀,
      steady_cgh_source_decay_of_drift h p x hescape hphi Phi R bf hsrc htgt co
        (A τ₀ hτ₀.2 (e (θ₀, ζ₀)) (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) (mem_extChartAt_target (I := model 3) (e (θ₀, ζ₀))) b₀) V d p₀ hB hsource hd⟩)

end BryantVerification.VectorTransport
