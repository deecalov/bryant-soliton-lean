import BryantKappa

/-! The nonsymmetric input class. Symmetry is a future conclusion. -/
noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open BryantVerification.UpstreamAdapter BryantVerification.Kappa

set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]

/-- Completeness and spatial kappa noncollapse have their literal metric meanings.
No curvature sign, curvature bound, tip, asymptotic model or rotation is supplied. -/
structure SteadyNoncollapsed3
    (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯) (kappa : ℝ) : Prop where
  connected : ConnectedSpace M
  complete : RiemannianMetricComplete g
  steady : gradientRicciSoliton g f 0
  kappa_pos : 0 < kappa
  noncollapsed : StaticNoncollapsed g kappa
  nonflat : ¬ ∀ x : M, metricRm04At g x = 0

end BryantVerification.Symmetry
