import BryantSymmetry.LocalZeroTrace
import BryantSymmetry.LocalMatrixBounds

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

def canonicalConnectionFirst (a : Matrix (Fin 3) (Fin 3) ℝ)
    (Γ : Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3) (j : Fin 3) : Model 3 →L[ℝ] Model 3 :=
  2 • (∑ l, (a j l) • Γ (localModelBasis l)) -
    (∑ k, ∑ l, a k l*(Γ (localModelBasis k) (localModelBasis l)) j) •
      ContinuousLinearMap.id ℝ (Model 3)

def canonicalConnectionZero (a : Matrix (Fin 3) (Fin 3) ℝ)
    (Γ : Model 3 → Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (R : Model 3 →L[ℝ] Model 3) (y : Model 3) : Model 3 →L[ℝ] Model 3 :=
  (∑ i, ∑ j, a i j • localHessianZeroth Γ (localModelBasis i) (localModelBasis j) y) + R

theorem local_trace_connection_expand (Γ : Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (A : ι → Model 3) (j : Fin 3) :
    (∑ a, (A a j) • Γ (A a)) =
      ∑ l, connectionPrincipalMatrix A j l • Γ (localModelBasis l) := by
  have he : (∑ a, (A a j) • Γ (A a)) =
      ∑ a, ∑ l, (A a j*A a l) • Γ (localModelBasis l) := by
    apply Finset.sum_congr rfl
    intro a ha
    rw [local_clm_basis_expand Γ (A a), Finset.smul_sum]
    simp only [smul_smul]
  rw [he, Finset.sum_comm]
  simp only [connectionPrincipalMatrix, Finset.sum_smul]

theorem connectionFirstCoefficient_eq_principal_contraction
    (Γ : Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3) (A : ι → Model 3) (j : Fin 3) :
    connectionFirstCoefficient Γ A j = canonicalConnectionFirst (connectionPrincipalMatrix A) Γ j := by
  have hh := congrArg (fun v : Model 3 => v j) (local_trace_principal_expand Γ A)
  simp only [Finset.sum_apply, Pi.smul_apply, smul_eq_mul] at hh
  unfold connectionFirstCoefficient canonicalConnectionFirst
  rw [local_trace_connection_expand Γ A j, hh]

theorem connectionZeroCoefficient_eq_canonical
    (Γ : Model 3 → Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (A : ι → Model 3) (R : Model 3 →L[ℝ] Model 3) (y : Model 3) :
    connectionZeroCoefficient Γ A R y = canonicalConnectionZero (connectionPrincipalMatrix A) Γ R y :=
  connectionZeroCoefficient_eq_principal_contraction Γ A R y

end BryantVerification.VectorTransport
