import BryantSymmetry.Defs
import DifferentialGeometry.Geometry.Metric.LieDerivative.Cartan

/-! The paper uses Ric = Hess F; our potential is f = -F. -/
noncomputable section
open Bundle Manifold
open scoped Manifold ContDiff

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open BryantVerification.UpstreamAdapter

set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]

def paperPotential (f : C^∞⟮model 3, M; ℝ⟯) : C^∞⟮model 3, M; ℝ⟯ :=
  ⟨fun x => -f x, f.contMDiff.neg⟩

theorem paperPotential_hessian (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (hs : gradientRicciSoliton g f 0)
    (x : M) (v w : TangentSpace (model 3) x) :
    hessFun g (paperPotential f) x v w = ricciTensor g x v w := by
  have heq : (paperPotential f : M → ℝ) = (-1 : ℝ) • (f : M → ℝ) := by
    funext y
    simp [paperPotential]
  rw [heq, hessFun_smul]
  have h := hs x v w
  simp only [zero_div, zero_mul] at h
  change (-1 : ℝ) * hessFun g f x v w = _
  linarith

theorem lieDerivMetric_gradient (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (x : M) (v w : TangentSpace (model 3) x) :
    lieDerivMetric g
      (⟨fun y => gradFun g f y, gradFun_contMDiff_total_section g f.contMDiff⟩ :
        Cₛ^∞⟮model 3; Model 3, (TangentSpace (model 3) : M → Type _)⟯) x v w =
      2 * hessFun g f x v w := by
  rw [cartan_formula_for_lie_deriv_metric]
  change g.inner x ((LeviCivita g) (fun y => gradFun g f y) x v) w +
    g.inner x v ((LeviCivita g) (fun y => gradFun g f y) x w) = _
  rw [← hessFun_eq_cov_grad g f.contMDiff x v w, g.symm x v,
    ← hessFun_eq_cov_grad g f.contMDiff x w v,
    hessFun_symm_of_boundaryless g f.contMDiff x w v]
  ring

theorem paperPotential_lie_metric (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (hs : gradientRicciSoliton g f 0)
    (x : M) (v w : TangentSpace (model 3) x) :
    lieDerivMetric g
      (⟨fun y => gradFun g (paperPotential f) y,
        gradFun_contMDiff_total_section g (paperPotential f).contMDiff⟩ :
        Cₛ^∞⟮model 3; Model 3, (TangentSpace (model 3) : M → Type _)⟯) x v w =
      2 * ricciTensor g x v w := by
  rw [lieDerivMetric_gradient, paperPotential_hessian g f hs]

end BryantVerification.Symmetry
