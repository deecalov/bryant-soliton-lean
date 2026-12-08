import BryantSymmetry.CGHAxisEnergy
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
open BryantVerification.CGHCoordinates BryantVerification.UpstreamAdapter BryantVerification.Symmetry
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
variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

/-- Hamilton's positive energy and Ricci bound survive the actual CGH maps. -/
theorem steady_cgh_axis_energy_Ricci (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi) :
    ∃ C η : ℝ, 0 < C ∧ 1 ≤ η ∧ ∀ (k : ℕ) (t : ℝ) (y : SourceDomain Phi k),
      let r := (metricScalarAt g (x (phi k)))⁻¹
      let G := supMetric (sourceMetric Phi hsrc htgt k t)
      let Z := steadyCGHAxis h p x Phi k t
      G.inner y (Z y) (Z y)+r⁻¹*metricScalarAt G y=C ∧
      2*ricciTensor G y (Z y) (Z y) ≤ η/r*(metricScalarAt G y)^2 := by
  obtain ⟨C,η,hC,hη,hid⟩ := steadyNativeAxis_energy_Ricci h
  refine ⟨C,η,hC,hη,?_⟩
  intro k t y
  dsimp only
  unfold steadyCGHAxis
  rw [cghSupVector_inner,cghSupVector_ricci,cghSupMetric_scalar]
  rw [steadyNormalizedSeq_metric_scalar]
  simpa only [inv_inv] using hid (metricScalarAt g (x (phi k)))⁻¹
    (inv_pos.mpr (steady_scalar_positive h _)) t (Phi.map k (y : P.M))

end BryantVerification.VectorTransport
