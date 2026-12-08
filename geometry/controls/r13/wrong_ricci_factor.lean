import BryantUpstreamAdapter.Ordinary
noncomputable section
open Bundle Manifold
open scoped Manifold ContDiff Bundle
open BryantVerification BryantVerification.UpstreamAdapter DifferentialGeometry
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Curvature
variable {N : ℕ} (g : SmoothRiemannianMetric (model N) (Model N))
  (f : C^∞⟮model N, Model N; ℝ⟯) (x : Model N) (i j : Fin N)
example : ricciTensor g x (Pi.single i 1) (Pi.single j 1) = 2 * (ricci (coordinateMetric g) (fun y => (coordinateMetric g y)⁻¹) x i j) := ricciTensor_coordinate g x i j
