import BryantSymmetry.CylindricalLimits
open scoped Manifold ContDiff Topology
open Filter
namespace R21InputChecks
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open BryantVerification.UpstreamAdapter BryantVerification.Kappa
open BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M] [ConnectedSpace M]

example (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯) (kappa : ℝ)
    (hc : RiemannianMetricComplete g) (hs : gradientRicciSoliton g f 0)
    (hk : 0 < kappa) (hcol : StaticNoncollapsed g kappa)
    (hnf : ¬ ∀ x : M, metricRm04At g x = 0) (p : M) (x : ℕ → M)
    (hescape : Tendsto (fun i => (riemannianEDistOf g p (x i)).toReal) atTop atTop) :
    Tendsto (fun i => Real.sqrt (metricScalarAt g (x i)) *
      (riemannianEDistOf g p (x i)).toReal) atTop atTop :=
  steady_scaled_distance_tendsto (⟨inferInstance, hc, hs, hk, hcol, hnf⟩ :
    SteadyNoncollapsed3 g f kappa) p x hescape

example (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯) (kappa : ℝ)
    (hc : RiemannianMetricComplete g) (hs : gradientRicciSoliton g f 0)
    (hk : 0 < kappa) (hcol : StaticNoncollapsed g kappa)
    (hnf : ¬ ∀ x : M, metricRm04At g x = 0) (p : M) (y : ℕ → M)
    (hesc : Tendsto (fun i => (riemannianEDistOf g p (y i)).toReal) atTop atTop) :=
  steady_cylinder_limit (⟨inferInstance, hc, hs, hk, hcol, hnf⟩ :
    SteadyNoncollapsed3 g f kappa) p y hesc

end R21InputChecks
