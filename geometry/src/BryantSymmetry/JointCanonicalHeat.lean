import BryantSymmetry.ComplexHeatSystemAdapter
import BryantSymmetry.CanonicalGeometricPDE

noncomputable section
set_option autoImplicit false
open scoped ContDiff BigOperators
namespace BryantVerification.ParabolicLp
open BryantVerification.UpstreamAdapter BryantVerification.VectorTransport
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false

theorem realJointHeatSystem_eq_canonical
    (a : Matrix (Fin 3) (Fin 3) ℝ)
    (Γ : Model 3 → Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (R : Model 3 →L[ℝ] Model 3) (u : (ℝ × Model 3) → Model 3) (p : ℝ × Model 3)
    (hu : ContDiffAt ℝ ∞ u p) :
    realJointHeatSystem a (canonicalConnectionFirst a (Γ p.2)) (canonicalConnectionZero a Γ R p.2) u p =
      fderiv ℝ u p (1,0) - canonicalVectorOperator a Γ R (fun y => u (p.1,y)) p.2 := by
  unfold realJointHeatSystem canonicalVectorOperator
  simp_rw [joint_space_second_derivative u p _ _ hu]
  have hd := hu.differentiableAt (by simp)
  have he (j : Fin 3) : realJointSpaceDerivative u j p =
      fderiv ℝ (fun y => u (p.1,y)) p.2 (localModelBasis j) :=
    (joint_space_derivative u p (localModelBasis j) hd).symm
  simp_rw [he]
  abel

end BryantVerification.ParabolicLp
