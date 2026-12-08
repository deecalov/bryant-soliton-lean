import BryantSymmetry.LpLtwoExtension

noncomputable section
open MeasureTheory
open scoped ENNReal
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean

set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
local notation "ST" => WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))
local notation "Q" => ((6 : ℝ≥0∞) / 5)

local instance : Fact (1 ≤ (6 : ℝ≥0∞)) := ⟨by norm_num⟩

local instance : Fact (1 ≤ Q) := ⟨by
  apply (ENNReal.le_div_iff_mul_le (Or.inl (by norm_num)) (Or.inl (by norm_num))).mpr
  norm_num⟩

def heatHessianLsixOperator (v w : EuclideanSpace ℝ (Fin 3)) :
    Lp ℂ 6 (volume : Measure ST) →L[ℂ] Lp ℂ 6 (volume : Measure ST) :=
  lpLtwoExtension 6 (heatHessianL2Operator v w) (heatHessianInterpolationConstant v w)
    (heatHessianL2_Lsix v w)

def heatHessianLsixFifthsOperator (v w : EuclideanSpace ℝ (Fin 3)) :
    Lp ℂ Q (volume : Measure ST) →L[ℂ] Lp ℂ Q (volume : Measure ST) :=
  lpLtwoExtension Q (heatHessianL2Operator v w) (heatHessianInterpolationConstant v w)
    (heatHessianL2_Lsix_fifths v w)

def heatHessianAdjointLsixFifthsOperator (v w : EuclideanSpace ℝ (Fin 3)) :
    Lp ℂ Q (volume : Measure ST) →L[ℂ] Lp ℂ Q (volume : Measure ST) :=
  lpLtwoExtension Q (heatHessianL2Operator v w).adjoint (heatHessianInterpolationConstant v w)
    (heatHessianAdjoint_Lsix_fifths v w)

theorem heatHessianLsixOperator_norm (v w : EuclideanSpace ℝ (Fin 3)) :
    ‖heatHessianLsixOperator v w‖ ≤ heatHessianInterpolationConstant v w :=
  lpLtwoExtension_norm 6 _ _ _ (lpLtwoDomain_dense 6 (by norm_num))
    (heatHessianInterpolationConstant_pos v w).le

theorem heatHessianLsixFifthsOperator_norm (v w : EuclideanSpace ℝ (Fin 3)) :
    ‖heatHessianLsixFifthsOperator v w‖ ≤ heatHessianInterpolationConstant v w :=
  lpLtwoExtension_norm Q _ _ _ (lpLtwoDomain_dense Q (by finiteness))
    (heatHessianInterpolationConstant_pos v w).le

theorem heatHessianAdjointLsixFifthsOperator_norm (v w : EuclideanSpace ℝ (Fin 3)) :
    ‖heatHessianAdjointLsixFifthsOperator v w‖ ≤ heatHessianInterpolationConstant v w :=
  lpLtwoExtension_norm Q _ _ _ (lpLtwoDomain_dense Q (by finiteness))
    (heatHessianInterpolationConstant_pos v w).le

theorem heatHessianLsixOperator_agrees (v w : EuclideanSpace ℝ (Fin 3))
    (f : Lp ℂ 6 (volume : Measure ST)) (hf : MemLp (fun x => f x) 2 volume) :
    heatHessianLsixOperator v w f =ᵐ[volume]
      fun x => heatHessL2 v w (hf.toLp (fun x => f x)) x :=
  lpLtwoExtension_agrees 6 _ _ _ (lpLtwoDomain_dense 6 (by norm_num))
    (heatHessianInterpolationConstant_pos v w).le f hf

theorem heatHessianLsixFifthsOperator_agrees (v w : EuclideanSpace ℝ (Fin 3))
    (f : Lp ℂ Q (volume : Measure ST)) (hf : MemLp (fun x => f x) 2 volume) :
    heatHessianLsixFifthsOperator v w f =ᵐ[volume]
      fun x => heatHessL2 v w (hf.toLp (fun x => f x)) x :=
  lpLtwoExtension_agrees Q _ _ _ (lpLtwoDomain_dense Q (by finiteness))
    (heatHessianInterpolationConstant_pos v w).le f hf

theorem heatHessianAdjointLsixFifthsOperator_agrees (v w : EuclideanSpace ℝ (Fin 3))
    (f : Lp ℂ Q (volume : Measure ST)) (hf : MemLp (fun x => f x) 2 volume) :
    heatHessianAdjointLsixFifthsOperator v w f =ᵐ[volume]
      fun x => (heatHessianL2Operator v w).adjoint (hf.toLp (fun x => f x)) x :=
  lpLtwoExtension_agrees Q _ _ _ (lpLtwoDomain_dense Q (by finiteness))
    (heatHessianInterpolationConstant_pos v w).le f hf

end BryantVerification.ParabolicLp
