import BryantSymmetry.CylindricalAsymptotics
open scoped Manifold ContDiff Topology
namespace R23InputChecks
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open BryantVerification.UpstreamAdapter BryantVerification.Kappa BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M] [ConnectedSpace M]
example (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯) (kappa : ℝ)
    (hc : RiemannianMetricComplete g) (hs : gradientRicciSoliton g f 0)
    (hk : 0 < kappa) (hcol : StaticNoncollapsed g kappa)
    (hnf : ¬ ∀ x : M, metricRm04At g x = 0) :=
  steady_cylindrical_gradient_convergence (⟨inferInstance, hc, hs, hk, hcol, hnf⟩ : SteadyNoncollapsed3 g f kappa)
end R23InputChecks
