import BryantSymmetry.Bootstrap
import DifferentialGeometry.Geometry.Flow.RicciFlow.Perelman.KappaSolutions.CylinderCoverScalarNormalization
import DifferentialGeometry.Geometry.Metric.ModelChange
import DifferentialGeometry.Geometry.Metric.RicciSoliton.Operations
import DifferentialGeometry.Geometry.Metric.PullbackCompleteness
import DifferentialGeometry.Geometry.Curvature.Naturality.Pullback.Cross
import DifferentialGeometry.Geometry.Curvature.DimensionThree.CurvatureOperator.Nonnegative

/-! Strict sectional positivity for the nonsymmetric steady class.

A null plane would put the pointed ancient kappa solution in the shrinking round
cylinder branch, whose scalar curvature `1 / (T - t)` changes in time. On the
steady flow the scalar curvature at time `t` is a pullback of the time-zero one.
The cylinder interfaces require a Euclidean model, reached by an explicit
continuous linear equivalence rather than by identifying the Pi and L2 norms. -/
noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.CheegerGromovCompactness DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.RicciFlow.Perelman
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.EternalFlow BryantVerification.Kappa
open BryantVerification.GlobalRadialChart

set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

section Generic

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]
  [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric I M} {f : C^∞⟮I, M; ℝ⟯}

private local instance : IsManifold I 1 M := IsManifold.of_le (n := ∞) (by decide)

omit [FiniteDimensional ℝ E] [CompleteSpace E] [I.Boundaryless] [SigmaCompactSpace M] in
theorem tangentBundle_t2Space_of_model : T2Space (TangentBundle I M) := by
  apply t2Space_iff_disjoint_nhds.mpr
  intro x y hne
  by_cases hb : x.proj = y.proj
  · let e := trivializationAt E (TangentSpace I) x.proj
    have hx : x ∈ e.source := e.mem_source.mpr (FiberBundle.mem_baseSet_trivializationAt' x.proj)
    have hy : y ∈ e.source := e.mem_source.mpr (hb ▸ FiberBundle.mem_baseSet_trivializationAt' x.proj)
    have hxy : e x ≠ e y := fun h => hne (e.injOn hx hy h)
    exact (e.toOpenPartialHomeomorph.continuousAt hx).disjoint
      (disjoint_nhds_nhds.mpr hxy) (e.toOpenPartialHomeomorph.continuousAt hy)
  · exact (FiberBundle.continuous_proj E (TangentSpace I)).continuousAt.disjoint
      (disjoint_nhds_nhds.mpr hb)
      (FiberBundle.continuous_proj E (TangentSpace I)).continuousAt

abbrev modelPointedFlow [T2Space (TangentBundle I M)] (F : EternalRicciFlow g f) (p : M) :
    PointedFlowData (I := I) ancientTimeInterval where
  M := M
  basepoint := p
  S := F.solution.timeRestrict ancientTimeInterval
  isSolution := isSolutionOn_timeRestrict F.isSolution (fun _ _ => mem_univ _)
    (fun _ _ => mem_univ _)

omit [SigmaCompactSpace M] in
theorem eternal_operator_nonnegative_of_model (hdim : Module.finrank ℝ E = 3)
    (F : EternalRicciFlow g f) (t : ℝ) (x : M) :
    metricAlgebraicCurvatureTensorAt (F.solution.base.metric t) x ∈
      algebraicCurvatureOperatorNonnegativeCone (I := I) := by
  let : SigmaCompactSpace M := F.sigmaCompact
  exact curvatureOperator_nonnegative_of_complete_ancient F.solution F.isSolution
    (fun _ _ => mem_univ _) (fun _ _ => mem_univ _)
    (fun s _ => F.complete s) hdim x

/-- The R17 pointed adapter, for any inner product model of dimension three. -/
theorem steady_pointed_model_of_model [T2Space (TangentBundle I M)]
    (hdim : Module.finrank ℝ E = 3) {kappa : ℝ}
    (hconnected : ConnectedSpace M) (hsteady : gradientRicciSoliton g f 0)
    (hkappa : 0 < kappa) (hnoncollapsed : StaticNoncollapsed g kappa)
    (hflat : ¬ ∀ x : M, metricRm04At g x = 0)
    (F : EternalRicciFlow g f) (p : M) :
    IsAncientKappaSolution kappa (modelPointedFlow F p) := by
  let : ConnectedSpace M := hconnected
  obtain ⟨C, hC, hbound⟩ := steady_scalar_upper_bound g f hsteady
  refine {
    kappa_pos := hkappa
    carrier_eq := rfl
    regular_eq := rfl
    connected := hconnected
    complete := fun t _ => (F.complete t).complete
    nonnegativeCurvatureOperator := ?_
    globalScalarBound := ?_
    noncollapsed := ?_
    notFlat := ?_ }
  · intro t _ x n c v w
    have hop := eternal_operator_nonnegative_of_model hdim F t x
    rw [metricAlgebraicCurvatureTensorAt_mem_curvatureOperatorNonnegativeCone_iff] at hop
    change 0 ≤ ∑ i, ∑ j, c i * c j *
      metricRm04At (F.solution.base.metric t) x (vec4 (v i) (w i) (w j) (v j))
    simpa only [metricRm04StandardAt_apply] using hop n c v w
  · refine ⟨C, fun t _ x => ⟨?_, ?_⟩⟩
    · exact metricScalarAt_nonnegative_of_curvatureOperator_nonnegative _ x
        (eternal_operator_nonnegative_of_model hdim F t x)
    · change metricScalarAt (F.solution.base.metric t) x ≤ C
      rw [F.metric_pullback t, ← Diffeomorph.pullbackMetricCross_eq_pullbackMetric,
        metricScalar_cross]
      exact hbound (F.phi t x)
  · intro t B hB
    have hp := (staticNoncollapsed_pullbackCross_iff g (F.phi t) rfl kappa).mpr hnoncollapsed
    rw [Diffeomorph.pullbackMetricCross_eq_pullbackMetric, ← F.metric_pullback t] at hp
    exact ⟨hkappa, hp B.center B.radius B.radius_pos hB⟩
  · classical
    obtain ⟨x, hx⟩ := not_forall.mp hflat
    refine ⟨0, (by change (0 : ℝ) ≤ 0; exact le_rfl), x, ?_⟩
    change normSq0S (F.solution.base.metric 0) x 4
      (metricRm04At (F.solution.base.metric 0) x) ≠ 0
    rw [F.initial]
    exact fun hz => hx ((normSq0S_eq_zero_iff g x 4 _).mp hz)

/-- A time-zero null plane gives the shrinking cylinder branch, whose scalar
curvature is `1 / (T - t)`. The steady flow has the same values at times `0`
and `-T`, while the cylinder has `1 / T` and `1 / (2T)`. -/
theorem steady_no_null_plane_of_model [T2Space (TangentBundle I M)]
    (hdim : Module.finrank ℝ E = 3) {kappa : ℝ}
    (hconnected : ConnectedSpace M) (hsteady : gradientRicciSoliton g f 0)
    (hkappa : 0 < kappa) (hnoncollapsed : StaticNoncollapsed g kappa)
    (hflat : ¬ ∀ x : M, metricRm04At g x = 0)
    (F : EternalRicciFlow g f) (x : M) (v w : TangentSpace I x)
    (hplane : 0 < g.inner x v v * g.inner x w w - (g.inner x v w) ^ 2)
    (hnull : metricRm04StandardAt g x v w w v = 0) : False := by
  have hP := steady_pointed_model_of_model hdim hconnected hsteady hkappa hnoncollapsed
    hflat F x
  obtain ⟨C, -⟩ := ancientKappa_null_plane_cylinder_branch (modelPointedFlow F x) hP hdim
    0 le_rfl x v w
    (by
      change 0 < (F.solution.base.metric 0).inner x v v *
        (F.solution.base.metric 0).inner x w w - ((F.solution.base.metric 0).inner x v w) ^ 2
      rw [F.initial]
      exact hplane)
    (by
      change metricRm04At (F.solution.base.metric 0) x (vec4 (I := I) v w w v) = 0
      rw [F.initial]
      simpa only [metricRm04StandardAt_apply] using hnull)
  have hT := C.extinctionTime_pos
  have h0 := C.metricScalarAt_eq_inv_sub 0 le_rfl (F.phi (-C.extinctionTime) x)
  have h1 := C.metricScalarAt_eq_inv_sub (-C.extinctionTime) (by linarith) x
  change metricScalarAt (F.solution.base.metric 0) (F.phi (-C.extinctionTime) x) = _ at h0
  change metricScalarAt (F.solution.base.metric (-C.extinctionTime)) x = _ at h1
  rw [F.initial] at h0
  rw [F.metric_pullback, ← Diffeomorph.pullbackMetricCross_eq_pullbackMetric,
    metricScalar_cross, h0, sub_zero, sub_neg_eq_add, one_div, one_div, inv_inj] at h1
  linarith

end Generic

/-- The R17 coordinate model and Euclidean space, identified only as normed
vector spaces by an explicit continuous linear equivalence. -/
def r17EuclideanEquiv : Model 3 ≃L[ℝ] EuclideanSpace ℝ (Fin 3) :=
  (PiLp.continuousLinearEquiv 2 ℝ (fun _ : Fin 3 => ℝ)).symm

abbrev r17EuclideanModel : ModelWithCorners ℝ (EuclideanSpace ℝ (Fin 3)) (Model 3) :=
  (model 3).transContinuousLinearEquiv r17EuclideanEquiv

/-- The identity of `M`, from the Euclidean model to the R17 model. -/
abbrev r17FromEuclidean (M : Type*) [TopologicalSpace M] [ChartedSpace (Model 3) M]
    [IsManifold (model 3) ∞ M] : M ≃ₘ⟮r17EuclideanModel, model 3⟯ M :=
  (ContinuousLinearEquiv.toTransContinuousLinearEquiv (n := ∞) (model 3) M
    r17EuclideanEquiv).symm

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯}

private local instance : IsManifold (model 3) 1 M := IsManifold.of_le (n := ∞) (by decide)

omit [T2Space M] [SigmaCompactSpace M] in
theorem r17FromEuclidean_mfderiv (x : M) (u : TangentSpace r17EuclideanModel x) :
    mfderiv r17EuclideanModel (model 3) (r17FromEuclidean M : M → M) x u =
      r17EuclideanEquiv.symm u := by
  change mfderiv r17EuclideanModel (model 3) (id : M → M) x u = _
  rw [DifferentialGeometry.Manifold.mfderiv_id_transContinuousLinearEquiv]
  try rfl

/-- Strict sectional positivity, derived from the original nonsymmetric input.
No curvature sign, splitting, rotation or cylinder certificate is supplied. -/
theorem steady_sectional_positive {kappa : ℝ} (h : SteadyNoncollapsed3 g f kappa)
    (x : M) (v w : TangentSpace (model 3) x)
    (hplane : 0 < g.inner x v v * g.inner x w w - (g.inner x v w) ^ 2) :
    0 < metricRm04StandardAt g x v w w v := by
  let : ConnectedSpace M := h.connected
  have hnonneg : 0 ≤ metricRm04StandardAt g x v w w v := by
    obtain ⟨F, _⟩ := nonsymmetric_steady_kappa_model h
    exact (metricAlgebraicCurvatureTensorAt_mem_curvatureOperatorNonnegativeCone_iff_sectional
      g x (by simp [Model])).mp (initial_operator_nonnegative F x) v w
  refine lt_of_le_of_ne hnonneg (fun hzero => ?_)
  let L := r17EuclideanEquiv
  let Phi := r17FromEuclidean M
  let gE : SmoothRiemannianMetric r17EuclideanModel M := g.transContinuousLinearEquiv L
  let : IsManifold r17EuclideanModel 1 M := IsManifold.of_le (n := ∞) (by decide)
  let : T2Space (TangentBundle r17EuclideanModel M) := tangentBundle_t2Space_of_model
  have hcompleteE : RiemannianMetricComplete gE :=
    RiemannianMetricComplete.pullbackCross g Phi h.complete
  have hsteadyE : gradientRicciSoliton gE (f.comp Phi.toContMDiffMap) 0 :=
    gradientRicciSoliton_pullbackCross h.steady Phi
  have hnoncollapsedE : StaticNoncollapsed gE kappa :=
    (staticNoncollapsed_pullbackCross_iff g Phi (by simp [Model]) kappa).mpr h.noncollapsed
  have hflatE : ¬ ∀ y : M, metricRm04At gE y = 0 := by
    intro hz
    apply h.nonflat
    intro y
    apply (normSq0S_eq_zero_iff g y 4 _).mp
    have hy := (normSq0S_eq_zero_iff gE y 4 _).mpr (hz y)
    exact (metricRmNormSq_pullbackCross g Phi y).symm.trans hy
  have hinner (a b : TangentSpace r17EuclideanModel x) :
      gE.inner x a b = g.inner x (L.symm a) (L.symm b) :=
    SmoothRiemannianMetric.transContinuousLinearEquiv_inner g L x a b
  have hplaneE : 0 < gE.inner x (L v) (L v) * gE.inner x (L w) (L w) -
      (gE.inner x (L v) (L w)) ^ 2 := by
    simp only [hinner, ContinuousLinearEquiv.symm_apply_apply]
    exact hplane
  have hnullE : metricRm04StandardAt gE x (L v) (L w) (L w) (L v) = 0 := by
    have hpull := metricRm04Standard_pullbackCross g Phi x (L v) (L w) (L w) (L v)
    simp only [Phi, r17FromEuclidean_mfderiv, L, ContinuousLinearEquiv.symm_apply_apply]
      at hpull
    exact hpull.trans hzero.symm
  exact steady_no_null_plane_of_model (by simp) h.connected hsteadyE h.kappa_pos
    hnoncollapsedE hflatE (steadyEternalRicciFlow gE _ hcompleteE hsteadyE) x (L v) (L w)
    hplaneE hnullE

end BryantVerification.Symmetry
