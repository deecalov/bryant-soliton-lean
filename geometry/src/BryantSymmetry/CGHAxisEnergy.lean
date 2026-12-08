import BryantSymmetry.SteadyAxisEnergy
import BryantSymmetry.CGHVectorEuclidean

noncomputable section
set_option autoImplicit false
open Bundle Manifold
open scoped Manifold ContDiff
universe u
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open BryantVerification.CGHCoordinates BryantVerification.UpstreamAdapter
set_option maxHeartbeats 1200000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold
variable {X : PointedFlowSeq.{u,0,0} (I := I3)} {P : PointedRiemannianManifold.{u,0,0} I3}
  {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi)


/-- Metric contractions use the very same fixed CGH inverse differential. -/
theorem cghSupVector_inner (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (k : ℕ) (t : ℝ) (V : VectorSection I3 (X.term (phi k)).M) (x : SourceDomain Phi k) :
    (supMetric (sourceMetric Phi hsrc htgt k t)).inner x
      (cghSupVector Phi k V x) (cghSupVector Phi k V x) =
      ((X.term (phi k)).S.base.metric t).inner (Phi.map k (x : P.M))
        (V (Phi.map k (x : P.M))) (V (Phi.map k (x : P.M))) := by
  unfold supMetric cghSupVector
  rw [pullbackVector_inner]
  rw [sourceMetric_eq_vector_pullback]
  unfold cghVector
  rw [pullbackVector_inner]
  simp only [openVector, restrictOpenTangentSection_apply, SmoothRiemannianMetric.restrictOpen_inner]
  rfl

theorem cghSupMetric_scalar (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (k : ℕ) (t : ℝ) (x : SourceDomain Phi k) :
    metricScalarAt (supMetric (sourceMetric Phi hsrc htgt k t)) x =
      metricScalarAt ((X.term (phi k)).S.base.metric t) (Phi.map k (x : P.M)) := by
  unfold supMetric
  rw [metricScalar_cross,sourceMetric_eq_vector_pullback,metricScalar_cross,metricScalarAt_restrictOpen]
  rfl

theorem cghSupVector_ricci (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (k : ℕ) (t : ℝ) (V : VectorSection I3 (X.term (phi k)).M) (x : SourceDomain Phi k) :
    ricciTensor (supMetric (sourceMetric Phi hsrc htgt k t)) x
      (cghSupVector Phi k V x) (cghSupVector Phi k V x) =
      ricciTensor ((X.term (phi k)).S.base.metric t) (Phi.map k (x : P.M))
        (V (Phi.map k (x : P.M))) (V (Phi.map k (x : P.M))) := by
  unfold supMetric cghSupVector
  rw [ricciTensor_cross,pullbackVector_transport]
  rw [sourceMetric_eq_vector_pullback]
  unfold cghVector
  rw [ricciTensor_cross,pullbackVector_transport,DifferentialGeometry.Geometry.Curvature.ricciTensor_restrictOpen]
  simp only [mfderiv_subtype_val_apply,openVector,restrictOpenTangentSection_apply]
  rfl

end BryantVerification.VectorTransport
