import BryantSymmetry.CurvatureOperatorPositive
open scoped Manifold ContDiff
namespace R19InputChecks
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Curvature.DimensionThree
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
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
    (x : M) (v : TangentSpace (model 3) x) (hv : v ≠ 0) :
    0 < ricciTensor g x v v :=
  steady_ricciTensor_positive ⟨inferInstance, hc, hs, hk, hcol, hnf⟩ x v hv

example (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯) (kappa : ℝ)
    (hc : RiemannianMetricComplete g) (hs : gradientRicciSoliton g f 0)
    (hk : 0 < kappa) (hcol : StaticNoncollapsed g kappa)
    (hnf : ¬ ∀ x : M, metricRm04At g x = 0)
    (x : M) (v : TangentSpace (model 3) x) (hv : v ≠ 0) :
    0 < metricRicciAt g x (vec2 v v) :=
  steady_ricci_positive ⟨inferInstance, hc, hs, hk, hcol, hnf⟩ x v hv

example (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯) (kappa : ℝ)
    (hc : RiemannianMetricComplete g) (hs : gradientRicciSoliton g f 0)
    (hk : 0 < kappa) (hcol : StaticNoncollapsed g kappa)
    (hnf : ¬ ∀ x : M, metricRm04At g x = 0)
    (x : M) :
    CurvatureOperatorPositiveAt g x :=
  steady_curvatureOperator_positive ⟨inferInstance, hc, hs, hk, hcol, hnf⟩ x

example (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯) (kappa : ℝ)
    (hc : RiemannianMetricComplete g) (hs : gradientRicciSoliton g f 0)
    (hk : 0 < kappa) (hcol : StaticNoncollapsed g kappa)
    (hnf : ¬ ∀ x : M, metricRm04At g x = 0)
    (x : M) :
    metricCurvatureOperatorRankAt g x (model3_tangent_finrank x) = 3 :=
  steady_curvatureOperatorRank_eq_three ⟨inferInstance, hc, hs, hk, hcol, hnf⟩ x

example (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯) (kappa : ℝ)
    (hc : RiemannianMetricComplete g) (hs : gradientRicciSoliton g f 0)
    (hk : 0 < kappa) (hcol : StaticNoncollapsed g kappa)
    (hnf : ¬ ∀ x : M, metricRm04At g x = 0)
    (x : M) :
    0 < leastCurvatureOperatorEigenvalueAt g x (metricAlgebraicCurvatureTensorAt g x) :=
  steady_leastCurvatureOperatorEigenvalue_pos ⟨inferInstance, hc, hs, hk, hcol, hnf⟩ x

end R19InputChecks
