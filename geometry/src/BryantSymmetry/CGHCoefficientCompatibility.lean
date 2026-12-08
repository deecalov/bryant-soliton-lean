import BryantSymmetry.CGHMetricGerms

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.CGHCoordinates
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open BryantVerification.UpstreamAdapter BryantVerification.VectorTransport
set_option maxHeartbeats 800000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  cghSupCharted cghSup_isManifold
variable {X : PointedFlowSeq.{u,0,0} (I := I3)} {P : PointedRiemannianManifold.{u,0,0} I3}
  {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi) (R : SmoothRiemannianMetric I3 P.M)
  (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)

/-- All actual coordinate coefficients and the true connection derivative
agree between SourceDomain and the metric extension on a bump core. -/
theorem cgh_geometric_coefficients_eq (k : ℕ) (α : SourceDomain Phi k) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target)
    (hgrow : (extChartAt (model 3) (α : P.M)).symm y ∈ bf.grow k) (t : ℝ) :
    let g := supMetric (sourceMetric Phi hsrc htgt k t)
    let h := supMetric (gSeqExt Phi R bf hsrc htgt k t)
    localMetricMatrix g α y = localMetricMatrix h (α : P.M) y ∧
    localConnectionForm g α y = localConnectionForm h (α : P.M) y ∧
    fderiv ℝ (localConnectionForm g α) y = fderiv ℝ (localConnectionForm h (α : P.M)) y ∧
    localRicciEndomorphism g α y = localRicciEndomorphism h (α : P.M) y := by
  dsimp only
  have hg := cgh_metric_coordinate_germ Phi R bf hsrc htgt k α hy hgrow t
  have hyP := ((cghSup_open_target (sourceOpen Phi k) α y).mp hy).1
  have hc := connectionForm_germ _ _ α (α : P.M) hy hyP hg
  exact ⟨(metricMatrix_germ _ _ α (α : P.M) hg).eq_of_nhds,
    hc.eq_of_nhds,hc.fderiv_eq,(ricciEndomorphism_germ _ _ α (α : P.M) hy hyP hg).eq_of_nhds⟩

end BryantVerification.CGHCoordinates
