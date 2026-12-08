import BryantSymmetry.LocalMatrixOperator

noncomputable section
open scoped BigOperators
namespace BryantVerification.VectorTransport
open BryantVerification.UpstreamAdapter
set_option maxHeartbeats 2400000
set_option synthInstance.maxHeartbeats 200000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {ι : Type*} [Fintype ι]

def localZeroBilinear (Γ : Model 3 → Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3) (y : Model 3) :
    Model 3 →ₗ[ℝ] Model 3 →ₗ[ℝ] (Model 3 →L[ℝ] Model 3) where
  toFun v := {
    toFun := fun w => localHessianZeroth Γ v w y
    map_add' := by
      intro w w'
      simp only [localHessianZeroth, map_add, ContinuousLinearMap.comp_add]
      abel
    map_smul' := by
      intro a w
      simp only [localHessianZeroth, map_smul, ContinuousLinearMap.comp_smul,
        smul_add, smul_sub, RingHom.id_apply]
  }
  map_add' := by
    intro v v'
    apply LinearMap.ext
    intro w
    change localHessianZeroth Γ (v+v') w y =
      localHessianZeroth Γ v w y + localHessianZeroth Γ v' w y
    simp only [localHessianZeroth, map_add, add_apply,
      ContinuousLinearMap.add_comp]
    abel
  map_smul' := by
    intro a v
    apply LinearMap.ext
    intro w
    change localHessianZeroth Γ (a • v) w y = a • localHessianZeroth Γ v w y
    simp only [localHessianZeroth, map_smul, smul_apply,
      ContinuousLinearMap.smul_comp, smul_add, smul_sub]

theorem local_linear_basis_expand {F : Type*} [AddCommMonoid F] [Module ℝ F]
    (L : Model 3 →ₗ[ℝ] F) (v : Model 3) : L v = ∑ j, v j • L (localModelBasis j) := by
  calc
    L v = L (∑ j, v j • localModelBasis j) := congrArg L (localModelBasis_sum v).symm
    _ = _ := by simp only [map_sum, map_smul]

theorem local_linear_bilinear_expand {F : Type*} [AddCommMonoid F] [Module ℝ F]
    (H : Model 3 →ₗ[ℝ] Model 3 →ₗ[ℝ] F) (v w : Model 3) :
    H v w = ∑ i, ∑ j, (v i*w j) • H (localModelBasis i) (localModelBasis j) := by
  rw [local_linear_basis_expand H v]
  simp only [LinearMap.sum_apply, LinearMap.smul_apply]
  apply Finset.sum_congr rfl
  intro i hi
  rw [local_linear_basis_expand (H (localModelBasis i)) w, Finset.smul_sum]
  simp only [smul_smul]

theorem connectionZeroCoefficient_eq_principal_contraction
    (Γ : Model 3 → Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (A : ι → Model 3) (R : Model 3 →L[ℝ] Model 3) (y : Model 3) :
    connectionZeroCoefficient Γ A R y =
      (∑ i, ∑ j, connectionPrincipalMatrix A i j •
        localHessianZeroth Γ (localModelBasis i) (localModelBasis j) y) + R := by
  unfold connectionZeroCoefficient
  congr 1
  have he : (∑ a, localHessianZeroth Γ (A a) (A a) y) =
      ∑ a, ∑ i, ∑ j, (A a i*A a j) •
        localHessianZeroth Γ (localModelBasis i) (localModelBasis j) y :=
    Finset.sum_congr rfl (fun a _ => local_linear_bilinear_expand (localZeroBilinear Γ y) (A a) (A a))
  rw [he, Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro i hi
  rw [Finset.sum_comm]
  simp only [connectionPrincipalMatrix, Finset.sum_smul]

end BryantVerification.VectorTransport
