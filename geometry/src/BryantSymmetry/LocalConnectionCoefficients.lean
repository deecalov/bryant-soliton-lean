import BryantSymmetry.LocalHessianExpansion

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

def localModelBasis (j : Fin 3) : Model 3 := Pi.single j 1

theorem localModelBasis_sum (v : Model 3) : (∑ j, v j • localModelBasis j) = v := by
  classical
  funext k
  simp [localModelBasis, Pi.single_apply, Finset.sum_apply]

def connectionPrincipalMatrix (A : ι → Model 3) : Matrix (Fin 3) (Fin 3) ℝ :=
  fun i j => ∑ a, A a i*A a j

def connectionFirstCoefficient (Γ : Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (A : ι → Model 3) (j : Fin 3) : Model 3 →L[ℝ] Model 3 :=
  2 • (∑ a, (A a j) • Γ (A a)) -
    (∑ a, (Γ (A a) (A a)) j) • ContinuousLinearMap.id ℝ (Model 3)

def connectionZeroCoefficient
    (Γ : Model 3 → Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (A : ι → Model 3) (R : Model 3 →L[ℝ] Model 3) (y : Model 3) :
    Model 3 →L[ℝ] Model 3 :=
  (∑ a, localHessianZeroth Γ (A a) (A a) y) + R

theorem connectionPrincipalMatrix_symmetric (A : ι → Model 3) :
    (connectionPrincipalMatrix A).IsHermitian := by
  apply Matrix.IsHermitian.ext
  intro i j
  simp only [connectionPrincipalMatrix, star_trivial]
  apply Finset.sum_congr rfl
  intro a ha
  exact mul_comm _ _

end BryantVerification.VectorTransport
