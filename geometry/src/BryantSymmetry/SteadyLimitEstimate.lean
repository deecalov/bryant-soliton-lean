import BryantSymmetry.CGHChartCover
import BryantSymmetry.CGHLimitNormBound
import BryantSymmetry.WeakWindowReparam
import BryantSymmetry.CGHSourceDecayWindow

/-! The cylinder estimate for the limit of the normalized soliton fields.

`steady_normalized_CGH_limit_estimate` assembles the chain for the actual soliton. From the
soliton and an escaping sequence alone, on the CGH data carrying the classified shrinking
cylinder: fix a window `[1-λ, c₁]` of negative times, `1 - c₁ < λ`, and an axial height `ζ₀`.
Suppose that in every common chart at a point `e (θ₀, ζ₀)` centred at a time of the window

* the squared norms of the normalized fields in the source metrics are at most `C` at the
  points of the working cylinder,
* the components of the sources are uniformly bounded and tend to zero.

Then there are finitely many such charts, one sequence of indices and continuous chart limits,
and a rough field `(W, u)` of the sphere read from them, such that `(W, u)` is a weak solution
of the split equations on `(1-λ, c₁)`, `2(1-t)|W|² + u² ≤ C` on the window, and on
`[1-λ/2, c₁)` the field is within `(1-c₁)·weakWindowConstant·C·(1-t)/λ` of a multiple of the
axial field. No bound on derivatives of the fields is assumed, and the cover by charts, the
continuity and axial invariance of the chart limits and their weak heat identities are all
derived.

`steady_normalized_CGH_limit_estimate_of_window` replaces the hypotheses on the sources by
the decay of the drift, the normalization of `d`, scales at least one and the potential window
at the chart points (`steady_cgh_source_uniform_of_window`,
`steady_cgh_source_decay_of_window`). -/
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

/-- The round inner product of a fixed vector does not depend on how the point is written. -/
theorem roundAngular_inner_congr {θ θ' : SpatialNeckSphere} (hθ : θ' = θ) (w : E2) :
    roundAngularMetric.inner θ' w w = roundAngularMetric.inner θ w w := by
  subst hθ
  rfl

attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

/-- **The cylinder estimate for the limit of the normalized soliton fields.** -/
theorem steady_normalized_CGH_limit_estimate (h : SteadyNoncollapsed3 g f κ) (p : M)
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
        ∀ (b₀ : OrthonormalBasis (Fin 3) ℝ E3) {lam c₁ C : ℝ} (hc₁ : c₁ < 0)
          (_ : 1 - c₁ < lam) (_ : 0 ≤ C) (ζ₀ : ℝ),
        (∀ (τ₀ : ℝ) (hτ₀ : τ₀ ∈ Icc (1-lam) c₁) (θ₀ : SpatialNeckSphere),
          let a := A τ₀ (lt_of_le_of_lt hτ₀.2 hc₁) (e (θ₀, ζ₀))
            (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀)))
            (mem_extChartAt_target (I := model 3) (e (θ₀, ζ₀))) b₀
          (∀ n, ∀ z ∈ parabolicCylinder a.radius,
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
          ∃ S : ℝ, 0 ≤ S ∧
            (∀ n k z, z ∈ parabolicCylinder a.radius →
              ‖vectorFamilyEuclidean (Q (co.φ (a.start+n))) (a.center n) b₀ τ₀
                (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) k z‖ ≤ S) ∧
            ∃ src : ℕ → ℝ, Tendsto src atTop (𝓝 0) ∧ ∀ᶠ n in atTop, ∀ k z,
              z ∈ parabolicCylinder a.radius →
              ‖vectorFamilyEuclidean (Q (co.φ (a.start+n))) (a.center n) b₀ τ₀
                (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) k z‖ ≤ src n) →
        ∃ (s : Finset ↥(Icc (1-lam) c₁ ×ˢ (univ : Set SpatialNeckSphere))) (N : ℕ) (μ : ℕ → ℕ)
          (v : ↥(Icc (1-lam) c₁ ×ˢ (univ : Set SpatialNeckSphere)) → ST → Model 3), StrictMono μ ∧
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
            WeakSphereVectorHeat (1-lam) c₁ W ∧ WeakSphereScalarHeat (1-lam) c₁ u ∧
            (∀ t ∈ Icc (1-lam) c₁, ∀ θ : SpatialNeckSphere, ∃ i ∈ s,
              e (θ, ζ₀) ∈ (chartAt (Model 3) (e (i.1.2, ζ₀))).source ∧
              (shiftedRealHomeomorph b₀ i.1.1
                (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀)))).symm
                (t, extChartAt (model 3) (e (i.1.2, ζ₀)) (e (θ, ζ₀))) ∈
                interior (closedParabolicCylinder (V := E3) ((A i.1.1 (lt_of_le_of_lt i.2.1.2 hc₁) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).radius/4)) ∧
              chartCylField e (e (i.1.2, ζ₀)) θ b₀ i.1.1
                (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (v i)
                (t, cylCoord θ (θ, ζ₀)) = ((W t θ : E2), u t θ)) ∧
            (∀ t ∈ Icc (1-lam) c₁, ∀ θ : SpatialNeckSphere,
              2*(1-t)*roundAngularMetric.inner θ (W t θ) (W t θ) + (u t θ)^2 ≤ C) ∧
            ∀ t ∈ Ico (1-lam/2) c₁, ∃ c₀ : ℝ, ∀ θ : SpatialNeckSphere,
              2*(1-t)*roundAngularMetric.inner θ (W t θ) (W t θ) + (u t θ - c₀)^2 ≤
                (1-c₁)*weakWindowConstant*C*((1-t)/lam) := by
  classical
  obtain ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,mark,e,hmark,hmodel,A,H⟩ :=
    steady_normalized_CGH_weakSphereHeat_window h p x hescape
  refine ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,mark,e,hmark,hmodel,A,?_⟩
  intro V d
  dsimp only
  intro b₀ lam c₁ C hc₁ hlam hC ζ₀ hgeo
  have key := H V d b₀ (a₁ := 1-lam) hc₁ ζ₀ (by
    dsimp only
    intro τ₀ hτ₀ θ₀
    obtain ⟨hfield, S, hS, hQ, hdecay⟩ := hgeo τ₀ hτ₀ θ₀
    refine ⟨Real.sqrt (9*(A τ₀ (lt_of_le_of_lt hτ₀.2 hc₁) (e (θ₀, ζ₀)) (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) (mem_extChartAt_target (I := model 3) (e (θ₀, ζ₀))) b₀).A*C), S, Real.sqrt_nonneg _, hS, ?_, hQ, hdecay⟩
    intro n k z hz
    have hro : parabolicCylinder (V := E3) (A τ₀ (lt_of_le_of_lt hτ₀.2 hc₁) (e (θ₀, ζ₀)) (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) (mem_extChartAt_target (I := model 3) (e (θ₀, ζ₀))) b₀).radius ⊆ parabolicCylinder (A τ₀ (lt_of_le_of_lt hτ₀.2 hc₁) (e (θ₀, ζ₀)) (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) (mem_extChartAt_target (I := model 3) (e (θ₀, ζ₀))) b₀).outer :=
      parabolicCylinder_mono (A τ₀ (lt_of_le_of_lt hτ₀.2 hc₁) (e (θ₀, ζ₀)) (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) (mem_extChartAt_target (I := model 3) (e (θ₀, ζ₀))) b₀).radius_pos.le (A τ₀ (lt_of_le_of_lt hτ₀.2 hc₁) (e (θ₀, ζ₀)) (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) (mem_extChartAt_target (I := model 3) (e (θ₀, ζ₀))) b₀).radius_lt_outer.le
    have hbound := (A τ₀ (lt_of_le_of_lt hτ₀.2 hc₁) (e (θ₀, ζ₀)) (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) (mem_extChartAt_target (I := model 3) (e (θ₀, ζ₀))) b₀).bounds n z hz
    have hh := localVectorCoordinates_bound _ ((A τ₀ (lt_of_le_of_lt hτ₀.2 hc₁) (e (θ₀, ζ₀)) (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) (mem_extChartAt_target (I := model 3) (e (θ₀, ζ₀))) b₀).center n) b₀ _ ((A τ₀ (lt_of_le_of_lt hτ₀.2 hc₁) (e (θ₀, ζ₀)) (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) (mem_extChartAt_target (I := model 3) (e (θ₀, ζ₀))) b₀).chart n z (hro hz))
      (A τ₀ (lt_of_le_of_lt hτ₀.2 hc₁) (e (θ₀, ζ₀)) (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) (mem_extChartAt_target (I := model 3) (e (θ₀, ζ₀))) b₀).A_pos hC hbound.1 hbound.2.1 (hfield n z hz) k
    simpa only [vectorFamilyEuclidean, complexCoordinateLift, complexModelComponent_apply,
      Complex.norm_real, Real.norm_eq_abs] using hh)
  dsimp only at key
  obtain ⟨s, N, μ, v, hμ, hfam, W, u, hW, hu, hread⟩ := key
  -- the bound of the fields passes to the reading
  have hWu : ∀ t ∈ Icc (1-lam) c₁, ∀ θ : SpatialNeckSphere,
      2*(1-t)*roundAngularMetric.inner θ (W t θ) (W t θ) + (u t θ)^2 ≤ C := by
    intro t ht θ
    obtain ⟨i, hi, hsrc_i, hint_i, hrd⟩ := hread t ht θ
    obtain ⟨hN, -, hconv⟩ := hfam i hi
    have hr := (A i.1.1 (lt_of_le_of_lt i.2.1.2 hc₁) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).radius_pos
    have hzK := interior_subset hint_i
    have hz : (shiftedRealHomeomorph b₀ i.1.1 (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀)))).symm
        (t, extChartAt (model 3) (e (i.1.2, ζ₀)) (e (θ, ζ₀))) ∈
        parabolicCylinder (V := E3) (A i.1.1 (lt_of_le_of_lt i.2.1.2 hc₁) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).radius :=
      closedParabolicCylinder_subset (by linarith) (by linarith) hzK
    have hsh : shiftedRealCoordinates b₀ i.1.1 (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀)))
        ((shiftedRealHomeomorph b₀ i.1.1 (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀)))).symm
          (t, extChartAt (model 3) (e (i.1.2, ζ₀)) (e (θ, ζ₀)))) =
        (t, extChartAt (model 3) (e (i.1.2, ζ₀)) (e (θ, ζ₀))) :=
      (shiftedRealHomeomorph b₀ i.1.1 (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀)))).apply_symm_apply _
    have hc := hconv _ hzK
    rw [hsh] at hc
    obtain ⟨hfield, -⟩ := hgeo i.1.1 i.2.1 i.1.2
    have hb := cgh_reading_bound Phi R bf hsrc htgt co e rfl hmodel (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) b₀
      (A i.1.1 (lt_of_le_of_lt i.2.1.2 hc₁) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀)
      (fun k t => cghSupVector Phi k
        (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) (d k) (V k) t))
      (strictMono_shift hμ hN) hz hsh hc (C := C) (fun n => by
        have h1 := hfield (μ n + N - (A i.1.1 (lt_of_le_of_lt i.2.1.2 hc₁) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).start) _ hz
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
  refine ⟨s, N, μ, v, hμ, hfam, W, u, hW, hu, hread, hWu, ?_⟩
  exact weakWindowConstant_spec hc₁.le hlam W u hW hu hC
    (fun t ht θ => hWu t (Ioo_subset_Icc_self ht) θ)

/-- **The cylinder estimate for the limit of the normalized soliton fields, with the sources
controlled by the drift.** The hypotheses on the sources of
`steady_normalized_CGH_limit_estimate` are replaced by the decay of the actual drift
`|Q| ≤ B u^{-9/16}`, the normalization `d ≥ r^{15/32}`, normalization scales at least one and
the potential window `c r ≤ u` at the points of the charts of the window. What remains as
input is the bound `C` of the normalized fields and the potential window. -/
theorem steady_normalized_CGH_limit_estimate_of_window (h : SteadyNoncollapsed3 g f κ) (p : M)
    (x : ℕ → M)
    (hescape : Tendsto (fun n => (riemannianEDistOf g p (x n)).toReal) atTop atTop)
    (hr : ∀ k, 1 ≤ (metricScalarAt g (x k))⁻¹) :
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
        ∀ (b₀ : OrthonormalBasis (Fin 3) ℝ E3) {lam c₁ C : ℝ} (hc₁ : c₁ < 0)
          (_ : 1 - c₁ < lam) (_ : 0 ≤ C) (ζ₀ : ℝ) (p₀ : M) {c B : ℝ} (_ : 0 < c) (_ : 0 ≤ B),
        (∀ k (q : M), Real.sqrt (g.inner q (vectorDrift g f (V k) q)
          (vectorDrift g f (V k) q)) ≤ B*(shiftedPotential f p₀ q)^(-(9/16:ℝ))) →
        (∀ k, ((metricScalarAt g (x (phi k)))⁻¹)^(15/32:ℝ) ≤ d k) →
        (∀ (τ₀ : ℝ) (hτ₀ : τ₀ ∈ Icc (1-lam) c₁) (θ₀ : SpatialNeckSphere),
          let a := A τ₀ (lt_of_le_of_lt hτ₀.2 hc₁) (e (θ₀, ζ₀))
            (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀)))
            (mem_extChartAt_target (I := model 3) (e (θ₀, ζ₀))) b₀
          (∀ n, ∀ z ∈ parabolicCylinder a.radius,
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
          ∀ n, ∀ z ∈ parabolicCylinder a.radius,
            c*(metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹ ≤
              shiftedPotential f p₀ ((r17ThreeEquiv M) (Phi.map (co.φ (a.start+n))
                (((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b₀ τ₀
                  (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) z).2 :
                  SourceDomain Phi (co.φ (a.start+n))) : P.M)))) →
        ∃ (s : Finset ↥(Icc (1-lam) c₁ ×ˢ (univ : Set SpatialNeckSphere))) (N : ℕ) (μ : ℕ → ℕ)
          (v : ↥(Icc (1-lam) c₁ ×ˢ (univ : Set SpatialNeckSphere)) → ST → Model 3), StrictMono μ ∧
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
            WeakSphereVectorHeat (1-lam) c₁ W ∧ WeakSphereScalarHeat (1-lam) c₁ u ∧
            (∀ t ∈ Icc (1-lam) c₁, ∀ θ : SpatialNeckSphere, ∃ i ∈ s,
              e (θ, ζ₀) ∈ (chartAt (Model 3) (e (i.1.2, ζ₀))).source ∧
              (shiftedRealHomeomorph b₀ i.1.1
                (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀)))).symm
                (t, extChartAt (model 3) (e (i.1.2, ζ₀)) (e (θ, ζ₀))) ∈
                interior (closedParabolicCylinder (V := E3) ((A i.1.1 (lt_of_le_of_lt i.2.1.2 hc₁) (e (i.1.2, ζ₀)) (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (mem_extChartAt_target (I := model 3) (e (i.1.2, ζ₀))) b₀).radius/4)) ∧
              chartCylField e (e (i.1.2, ζ₀)) θ b₀ i.1.1
                (extChartAt (model 3) (e (i.1.2, ζ₀)) (e (i.1.2, ζ₀))) (v i)
                (t, cylCoord θ (θ, ζ₀)) = ((W t θ : E2), u t θ)) ∧
            (∀ t ∈ Icc (1-lam) c₁, ∀ θ : SpatialNeckSphere,
              2*(1-t)*roundAngularMetric.inner θ (W t θ) (W t θ) + (u t θ)^2 ≤ C) ∧
            ∀ t ∈ Ico (1-lam/2) c₁, ∃ c₀ : ℝ, ∀ θ : SpatialNeckSphere,
              2*(1-t)*roundAngularMetric.inner θ (W t θ) (W t θ) + (u t θ - c₀)^2 ≤
                (1-c₁)*weakWindowConstant*C*((1-t)/lam) := by
  obtain ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,mark,e,hmark,hmodel,A,H⟩ :=
    steady_normalized_CGH_limit_estimate h p x hescape
  refine ⟨P,phi,hphi,Phi,R,bf,hsrc,htgt,co,mark,e,hmark,hmodel,A,?_⟩
  intro V d
  dsimp only
  intro b₀ lam c₁ C hc₁ hlam hC ζ₀ p₀ c B hc hB hsource hd hwin
  exact H V d b₀ hc₁ hlam hC ζ₀ (by
    dsimp only
    intro τ₀ hτ₀ θ₀
    obtain ⟨hfield, hw⟩ := hwin τ₀ hτ₀ θ₀
    exact ⟨hfield, Real.sqrt (9*(A τ₀ (lt_of_le_of_lt hτ₀.2 hc₁) (e (θ₀, ζ₀)) (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) (mem_extChartAt_target (I := model 3) (e (θ₀, ζ₀))) b₀).A*(B*c^(-(9/16:ℝ)))^2), Real.sqrt_nonneg _,
      steady_cgh_source_uniform_of_window h p x Phi R bf hsrc htgt co _ _ b₀ (A τ₀ (lt_of_le_of_lt hτ₀.2 hc₁) (e (θ₀, ζ₀)) (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) (mem_extChartAt_target (I := model 3) (e (θ₀, ζ₀))) b₀) V d p₀ hc hB
        hsource hd (fun k => hr _) hw,
      steady_cgh_source_decay_of_window h p x hescape hphi Phi R bf hsrc htgt co _ _ b₀ (A τ₀ (lt_of_le_of_lt hτ₀.2 hc₁) (e (θ₀, ζ₀)) (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀))) (mem_extChartAt_target (I := model 3) (e (θ₀, ζ₀))) b₀)
        V d p₀ hc hB hsource hd hw⟩)

end BryantVerification.VectorTransport
