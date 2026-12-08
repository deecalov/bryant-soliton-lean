import BryantUpstreamAdapter.Ordinary
noncomputable section
open Bundle Manifold
open scoped Manifold ContDiff Bundle
open BryantVerification BryantVerification.UpstreamAdapter DifferentialGeometry
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Curvature
variable {N : ℕ} (g : SmoothRiemannianMetric (model N) (Model N))
  (f : C^∞⟮model N, Model N; ℝ⟯) (x : Model N) (i j : Fin N)
example : hessFun g f x (Pi.single i 1) (Pi.single j 1) =
  hess (coordinateMetric g) (fun y => (coordinateMetric g y)⁻¹)
    (fun y => f (basisConjugacy N y)) x i j := hessFun_coordinate g f x i j
