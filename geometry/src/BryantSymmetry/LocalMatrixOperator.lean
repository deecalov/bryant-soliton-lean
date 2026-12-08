import BryantSymmetry.LocalTraceAlgebra

noncomputable section
open scoped BigOperators ContDiff
namespace BryantVerification.VectorTransport
open BryantVerification.UpstreamAdapter
set_option maxHeartbeats 2400000
set_option synthInstance.maxHeartbeats 200000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {ι : Type*} [Fintype ι]

theorem localHessianPrincipal_eq_derivative (u : Model 3 → Model 3) (v w y : Model 3)
    (hu : DifferentiableAt ℝ (fderiv ℝ u) y) :
    localHessianPrincipal u v w y = fderiv ℝ (fderiv ℝ u) y v w := by
  unfold localHessianPrincipal
  rw [fderiv_clm_apply hu (differentiableAt_const w)]
  simp only [fderiv_fun_const, Pi.zero_apply, ContinuousLinearMap.comp_zero,
    zero_add, ContinuousLinearMap.flip_apply]

theorem local_principal_sum_expand (u : Model 3 → Model 3) (A : ι → Model 3) (y : Model 3)
    (hu : DifferentiableAt ℝ (fderiv ℝ u) y) :
    (∑ a, localHessianPrincipal u (A a) (A a) y) =
      ∑ i, ∑ j, connectionPrincipalMatrix A i j •
        localHessianPrincipal u (localModelBasis i) (localModelBasis j) y := by
  simp only [localHessianPrincipal_eq_derivative u _ _ y hu]
  exact local_trace_principal_expand (fderiv ℝ (fderiv ℝ u) y) A

def connectionVectorOperator
    (Γ : Model 3 → Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (A : ι → Model 3) (R : Model 3 →L[ℝ] Model 3) (u : Model 3 → Model 3) (y : Model 3) : Model 3 :=
  (∑ i, ∑ j, connectionPrincipalMatrix A i j •
    localHessianPrincipal u (localModelBasis i) (localModelBasis j) y) +
    (∑ j, connectionFirstCoefficient (Γ y) A j (fderiv ℝ u y (localModelBasis j))) +
    connectionZeroCoefficient Γ A R y (u y)

theorem connectionVectorOperator_eq_trace
    (Γ : Model 3 → Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (A : ι → Model 3) (R : Model 3 →L[ℝ] Model 3) (u : Model 3 → Model 3) (y : Model 3)
    (hu : ContDiffAt ℝ ∞ u y) (hΓ : DifferentiableAt ℝ Γ y) :
    connectionVectorOperator Γ A R u y =
      (∑ a, localCovariantHessian Γ u (A a) (A a) y) + R (u y) := by
  have hdu := (hu.fderiv_right (m := 1) (by decide)).differentiableAt (by norm_num)
  have hd (w : Model 3) :=
    ((hu.fderiv_right (m := 1) (by decide)).clm_apply (contDiffAt_const (c := w))).differentiableAt (by norm_num)
  unfold connectionVectorOperator
  rw [← local_principal_sum_expand u A y hdu,
    local_trace_first_expand (Γ y) (fderiv ℝ u y) A]
  simp_rw [localCovariantHessian_expand Γ u _ _ y (hu.differentiableAt (by simp)) (hd _) hΓ]
  simp only [connectionZeroCoefficient, add_apply, sum_apply, Finset.sum_add_distrib,
    Finset.sum_sub_distrib]
  abel

end BryantVerification.VectorTransport
