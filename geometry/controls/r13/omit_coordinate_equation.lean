import BryantUpstreamAdapter.Ordinary
noncomputable section
open Bundle Manifold
open scoped Manifold ContDiff Bundle
open BryantVerification BryantVerification.UpstreamAdapter DifferentialGeometry
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Curvature
variable {N : ℕ} (g : SmoothRiemannianMetric (model N) (Model N))
  (f : C^∞⟮model N, Model N; ℝ⟯) (x : Model N) (i j : Fin N)
example : DifferentialGeometry.Geometry.gradientRicciSoliton g f 0 :=
  coordinate_steady_to_intrinsic g f
