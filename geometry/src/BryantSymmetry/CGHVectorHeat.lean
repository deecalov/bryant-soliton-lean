import BryantSymmetry.VectorHeatOpenRestriction
import BryantSymmetry.NormalizedCommonBounds

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2
variable {X : PointedFlowSeq.{u,0,0} (I := I3)} {P : PointedRiemannianManifold.{u,0,0} I3}
  {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi)

/-- Actual inverse-differential pullback through the same CGH map as the metric. -/
def cghVector (k : ℕ) (V : VectorSection I3 (X.term (phi k)).M) :
    VectorSection I3 (SourceDomain Phi k) :=
  pullbackVector (sourceTargetDiff Phi k) (openVector (targetOpen Phi k) V)

theorem cghVector_norm (k : ℕ) (g : SmoothRiemannianMetric I3 (X.term (phi k)).M)
    (V : VectorSection I3 (X.term (phi k)).M) (x : SourceDomain Phi k) :
    (Diffeomorph.pullbackMetricCross (g.restrictOpen (targetOpen Phi k))
      (sourceTargetDiff Phi k)).inner x (cghVector Phi k V x) (cghVector Phi k V x) =
      g.inner (Phi.map k (x : P.M)) (V (Phi.map k (x : P.M))) (V (Phi.map k (x : P.M))) := by
  rw [cghVector,pullbackVector_inner]
  simp only [openVector,restrictOpenTangentSection_apply,SmoothRiemannianMetric.restrictOpen_inner]
  rfl

theorem sourceMetric_eq_vector_pullback (hsrc : SourceIsSigmaCompact Phi)
    (htgt : TargetIsSigmaCompact Phi) (k : ℕ) (t : ℝ) :
    sourceMetric Phi hsrc htgt k t =
      Diffeomorph.pullbackMetricCross (((X.term (phi k)).S.base.metric t).restrictOpen (targetOpen Phi k))
        (sourceTargetDiff Phi k) := by
  rw [Diffeomorph.pullbackMetricCross_eq_pullbackMetric]
  rfl

theorem cghVector_heat_family (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (k : ℕ) (U Q : ℝ → VectorSection I3 (X.term (phi k)).M)
    (t : ℝ) (x : SourceDomain Phi k)
    (h : HasDerivAt (fun s => U s (Phi.map k (x : P.M)))
      (heatVector ((X.term (phi k)).S.base.metric t) (U t) (Phi.map k (x : P.M))-
        Q t (Phi.map k (x : P.M))) t) :
    HasDerivAt (fun s => cghVector Phi k (U s) x)
      (heatVector (sourceMetric Phi hsrc htgt k t) (cghVector Phi k (U t)) x-
        cghVector Phi k (Q t) x) t := by
  have hh := openVector_heat_family (fun s => (X.term (phi k)).S.base.metric s)
    (targetOpen Phi k) U Q t (sourceTargetDiff Phi k x) h
  have hp := pullbackVector_heat_family
    (fun s => ((X.term (phi k)).S.base.metric s).restrictOpen (targetOpen Phi k))
    (sourceTargetDiff Phi k) (fun s => openVector (targetOpen Phi k) (U s))
    (fun s => openVector (targetOpen Phi k) (Q s)) t x hh
  rwa [← sourceMetric_eq_vector_pullback Phi hsrc htgt k t] at hp

end BryantVerification.VectorTransport
