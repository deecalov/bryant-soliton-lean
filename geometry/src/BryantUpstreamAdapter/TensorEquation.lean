import BryantUpstreamAdapter.Hessian
import DifferentialGeometry.Geometry.Metric.RicciSoliton.TensorForm

noncomputable section
open Bundle Manifold
open scoped Manifold ContDiff

namespace BryantVerification.UpstreamAdapter

open DifferentialGeometry
open DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ}

theorem metricRicciAt_coordinate
    (g : SmoothRiemannianMetric (model N) (Model N)) (x : Model N) (i j : Fin N) :
    metricRicciAt (I := model N) g x (vec2 (I := model N) (Pi.single i 1) (Pi.single j 1)) =
      ricci (coordinateMetric g) (fun y => (coordinateMetric g y)⁻¹) x i j := by
  rw [metricRicciAt_apply_eq_ricciTensor]
  exact ricciTensor_coordinate g x i j

theorem hessianSec_coordinate
    (g : SmoothRiemannianMetric (model N) (Model N)) (f : C^∞⟮model N, Model N; ℝ⟯)
    (x : Model N) (i j : Fin N) :
    hessianSec (I := model N) (metricCov (I := model N) g) (metricCov_smooth (I := model N) g)
      (f : Model N → ℝ) f.contMDiff x (vec2 (I := model N) (Pi.single i 1) (Pi.single j 1)) =
      hess (coordinateMetric g) (fun y => (coordinateMetric g y)⁻¹) f x i j := by
  rw [DifferentialGeometry.Geometry.hessianSec_metricCov_eq_hessFun]
  exact hessFun_coordinate g f x i j

theorem intrinsic_steady_tensor_equation
    {M : Type*} [TopologicalSpace M] [ChartedSpace (Model N) M]
    [IsManifold (model N) ∞ M] [T2Space M]
    (g : SmoothRiemannianMetric (model N) M) (f : C^∞⟮model N, M; ℝ⟯)
    (h : DifferentialGeometry.Geometry.gradientRicciSoliton g f 0) :
    ∀ (x : M) (v w : TangentSpace (model N) x),
      metricRicciAt (I := model N) g x (vec2 (I := model N) v w) +
        hessianSec (I := model N) (metricCov (I := model N) g) (metricCov_smooth (I := model N) g)
          (f : M → ℝ) f.contMDiff x (vec2 (I := model N) v w) = 0 := by
  have heq := (DifferentialGeometry.Geometry.metricRicciAt_add_hessianSec_eq_iff_gradientRicciSoliton
    g f 0).mpr h
  simpa only [zero_div, zero_mul] using heq

end BryantVerification.UpstreamAdapter
