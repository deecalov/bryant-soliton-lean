import BryantUpstreamAdapter.Ordinary
noncomputable section
open Bundle Manifold
open scoped Manifold ContDiff Bundle
open BryantVerification BryantVerification.UpstreamAdapter DifferentialGeometry
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Curvature
variable {N : ℕ} (g : SmoothRiemannianMetric (model N) (Model N))
  (f : C^∞⟮model N, Model N; ℝ⟯) (x : Model N) (i j : Fin N)

example : ricciTensor g x (Pi.single i 1) (Pi.single j 1) = ricci (coordinateMetric g) (fun y => (coordinateMetric g y)⁻¹) x i j := ricciTensor_coordinate g x i j
example : hessFun g f x (Pi.single i 1) (Pi.single j 1) = hess (coordinateMetric g) (fun y => (coordinateMetric g y)⁻¹) f x i j := hessFun_coordinate g f x i j
example (h : ∀ (y : Model N) (a b : Fin N),
  ricci (coordinateMetric g) (fun z => (coordinateMetric g z)⁻¹) y a b +
  hess (coordinateMetric g) (fun z => (coordinateMetric g z)⁻¹) f y a b = 0) : DifferentialGeometry.Geometry.gradientRicciSoliton g f 0 :=
  coordinate_steady_to_intrinsic g f h
example : basisConjugacy N (Pi.single i 1) = upstreamBasis N i := basisConjugacy_single N i
