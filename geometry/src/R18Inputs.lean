import BryantSymmetry.StrictSectional
open scoped Manifold ContDiff
namespace R18InputChecks
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open BryantVerification.UpstreamAdapter BryantVerification.Kappa
open BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M] [ConnectedSpace M]

example (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯) (kappa : ℝ)
    (hc : RiemannianMetricComplete g) (hs : gradientRicciSoliton g f 0)
    (hk : 0 < kappa) (hcol : StaticNoncollapsed g kappa)
    (hnf : ¬ ∀ x : M, metricRm04At g x = 0)
    (x : M) (v w : TangentSpace (model 3) x)
    (hp : 0 < g.inner x v v * g.inner x w w - (g.inner x v w) ^ 2) :
    0 < metricRm04StandardAt g x v w w v :=
  steady_sectional_positive ⟨inferInstance, hc, hs, hk, hcol, hnf⟩ x v w hp

end R18InputChecks
