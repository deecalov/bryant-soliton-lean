import BryantSymmetry
open scoped Manifold ContDiff
namespace R17InputChecks
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.PDE.RicciFlow.Perelman
open BryantVerification.UpstreamAdapter BryantVerification.EternalFlow BryantVerification.Kappa
open BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M] [ConnectedSpace M]

example (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯) (kappa : ℝ)
    (hc : RiemannianMetricComplete g) (hs : gradientRicciSoliton g f 0)
    (hk : 0 < kappa) (hcol : StaticNoncollapsed g kappa)
    (hnf : ¬ ∀ x : M, metricRm04At g x = 0) :
    ∃ F : EternalRicciFlow g f, KappaSolution (kappa := kappa) (ancientSolution F) :=
  nonsymmetric_steady_kappa_model ⟨inferInstance, hc, hs, hk, hcol, hnf⟩

end R17InputChecks
