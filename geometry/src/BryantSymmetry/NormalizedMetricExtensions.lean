import BryantSymmetry.SpatialLimits
import DifferentialGeometry.Geometry.Flow.RicciFlow.Compactness.Limits.HalfLineMetricData
import DifferentialGeometry.Geometry.Flow.RicciFlow.Compactness.Fields.Open.HalfLineRegularity

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open BryantVerification.UpstreamAdapter
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
  PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact

/-- Genuine CGH maps, actual metric extensions and uniform smooth metric
convergence on every compact ancient time window. -/
def HasNormalizedMetricExtensions (X : PointedFlowSeq.{u,0,0} (I := I3)) : Prop :=
  ∃ (P : PointedRiemannianManifold.{u,0,0} I3) (phi : ℕ → ℕ), StrictMono phi ∧
    ∃ (Phi : PointedCGHMaps X P phi) (R : SmoothRiemannianMetric I3 P.M),
      R = P.metric ∧ RiemannianMetricComplete R ∧
      ∃ (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
        (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt),
        ConnectedSpace P.M ∧ ∀ t : ℝ, t ≤ 0 → MetricComplete ({P with metric := co.gInf t} : PointedRiemannianManifold I3)

theorem normalized_flow_metric_extensions (X : PointedFlowSeq.{u,0,0} (I := I3))
    (hD : X.D = ancientTimeInterval) {κ : ℝ} (hsource : ∀ i, KLim κ (X.term i))
    (hbase : ∀ i, PointedFlowScalarAtBase (X.term i) 1) : HasNormalizedMetricExtensions X := by
  have hdim : Module.finrank ℝ ThreeSpace = 3 := by simp [ThreeSpace]
  let : NeZero (Module.finrank ℝ ThreeSpace) := ⟨by omega⟩
  obtain ⟨C, _hC, hbound⟩ := exists_normalized_klim_local_curvature_constants (I := I3) hdim κ
  obtain ⟨iota, hiota, hinj⟩ := exists_normalized_klim_base_injectivity (I := I3) hdim κ (hsource 0).kappa_pos
  let hbaseInj : FlowScaleInjectivityBound X := {
    ρ := iota, pos := hiota, bound := fun i => hinj X.D (X.term i) (hsource i) (hbase i) }
  apply exists_complete_halfLineMetricConvergenceData_of_local_curvature_bound X hD
    ⟨fun i t ht => (hsource i).complete t ht⟩ (fun i => (hsource i).connected) hbaseInj
  · intro A _hA T _hT
    refine ⟨3*(C A)^2, by positivity, Filter.Eventually.of_forall ?_⟩
    intro i
    dsimp only
    intro t ht z hz
    exact (hbound X.D (X.term i) (hsource i) (hbase i) A z hz t ht.2).2
  · intro T _hT
    refine ⟨1, zero_lt_one, Filter.Eventually.of_forall ?_⟩
    intro i
    dsimp only
    intro t ht z v
    simpa only [one_mul] using (hsource i).metric_inner_le ht.2 le_rfl z v

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

theorem steady_normalized_metric_extensions (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M) :
    HasNormalizedMetricExtensions (steadyNormalizedSeq h p x) := by
  let F := steadyPointed h p
  let Y := steadyNormalizedSeq h p x
  have hQ : ∀ i, 0 < F.S.scalar 0 (x i) := fun i => steadyPointed_scalar_pos h p (x i)
  have hterms (i : ℕ) : IsAncientKappaSolution κ (Y.term i) :=
    isAncientKappaSolution_curvatureNormalizedFlow F (steady_three_kappa h p) 0
      (F.S.scalar 0 (x i)) (hQ i) (by simp) (x i) rfl
  have hsource (i : ℕ) : KLim κ (Y.term i) :=
    ancientKappaThree_toKLim (Y.term i) (hterms i) (by simp)
  exact normalized_flow_metric_extensions Y rfl hsource
    (terminalCurvatureNormalizedFlowSeq_scalar_base F (steadyPointed_klim h p) x hQ)

end BryantVerification.Symmetry
