import BryantSymmetry.HeatHessianInterpolation
import BryantSymmetry.LsixDuality

noncomputable section
open MeasureTheory Set Filter Real
open scoped ENNReal
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean

set_option maxHeartbeats 1200000
set_option backward.isDefEq.respectTransparency false
local notation "ST" => WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))

/-- The genuine heat Hessian multiplier satisfies the strong L6 bound. -/
theorem heatHessianL2_Lsix (v w : EuclideanSpace ℝ (Fin 3))
    (f : Lp ℂ 2 (volume : Measure ST)) :
    eLpNorm (fun x => heatHessL2 v w f x) 6 volume ≤
      ENNReal.ofReal (heatHessianInterpolationConstant v w) * eLpNorm (fun x => f x) 6 volume :=
  L2_operator_Lsix_duality (heatHessianL2Operator v w)
    (heatHessianInterpolationConstant v w) (heatHessianAdjoint_Lsix_fifths v w) f

theorem heatHessianL2_mem_Lsix (v w : EuclideanSpace ℝ (Fin 3))
    (f : Lp ℂ 2 (volume : Measure ST)) (hf : MemLp (fun x => f x) 6 volume) :
    MemLp (fun x => heatHessL2 v w f x) 6 volume :=
  ⟨Lp.aestronglyMeasurable _, (heatHessianL2_Lsix v w f).trans_lt
    (ENNReal.mul_lt_top ENNReal.ofReal_lt_top hf.eLpNorm_lt_top)⟩

end BryantVerification.ParabolicLp
