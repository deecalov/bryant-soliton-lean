import BryantSymmetry.LocalConnectionCoefficients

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
variable {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F]

theorem local_clm_basis_expand (D : Model 3 →L[ℝ] F) (v : Model 3) :
    D v = ∑ j, v j • D (localModelBasis j) := by
  calc
    D v = D (∑ j, v j • localModelBasis j) := congrArg D (localModelBasis_sum v).symm
    _ = _ := by simp only [map_sum, map_smul]

theorem local_bilinear_basis_expand (H : Model 3 →L[ℝ] Model 3 →L[ℝ] F) (v w : Model 3) :
    H v w = ∑ i, ∑ j, (v i*w j) • H (localModelBasis i) (localModelBasis j) := by
  rw [local_clm_basis_expand H v]
  simp only [sum_apply, smul_apply]
  apply Finset.sum_congr rfl
  intro i hi
  rw [local_clm_basis_expand (H (localModelBasis i)) w, Finset.smul_sum]
  simp only [smul_smul]

theorem local_trace_principal_expand (H : Model 3 →L[ℝ] Model 3 →L[ℝ] F) (A : ι → Model 3) :
    (∑ a, H (A a) (A a)) =
      ∑ i, ∑ j, connectionPrincipalMatrix A i j • H (localModelBasis i) (localModelBasis j) := by
  have he : (∑ a, H (A a) (A a)) =
      ∑ a, ∑ i, ∑ j, (A a i*A a j) • H (localModelBasis i) (localModelBasis j) :=
    Finset.sum_congr rfl (fun a _ => local_bilinear_basis_expand H (A a) (A a))
  rw [he]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro i hi
  rw [Finset.sum_comm]
  simp only [connectionPrincipalMatrix, Finset.sum_smul]

theorem local_trace_gradient_expand (Γ : Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (D : Model 3 →L[ℝ] Model 3) (A : ι → Model 3) :
    (∑ j, ∑ a, (A a j) • Γ (A a) (D (localModelBasis j))) = ∑ a, Γ (A a) (D (A a)) := by
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro a ha
  rw [local_clm_basis_expand D (A a), map_sum]
  simp only [map_smul]

theorem local_trace_drift_expand (Γ : Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (D : Model 3 →L[ℝ] Model 3) (A : ι → Model 3) :
    (∑ j, (∑ a, (Γ (A a) (A a)) j) • D (localModelBasis j)) =
      ∑ a, D (Γ (A a) (A a)) := by
  simp_rw [Finset.sum_smul]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro a ha
  exact (local_clm_basis_expand D (Γ (A a) (A a))).symm

theorem local_trace_first_expand (Γ : Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (D : Model 3 →L[ℝ] Model 3) (A : ι → Model 3) :
    (∑ j, connectionFirstCoefficient Γ A j (D (localModelBasis j))) =
      2 • (∑ a, Γ (A a) (D (A a))) - ∑ a, D (Γ (A a) (A a)) := by
  simp only [connectionFirstCoefficient, sub_apply, smul_apply, sum_apply,
    ContinuousLinearMap.id_apply]
  rw [Finset.sum_sub_distrib, ← Finset.smul_sum,
    local_trace_gradient_expand Γ D A, local_trace_drift_expand Γ D A]

end BryantVerification.VectorTransport
