import BryantSymmetry.LocalCoefficientBounds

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

def connectionFirstMatrix (Γ : Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (A : ι → Model 3) (i : Fin 3) : Matrix (Fin 3) (Fin 3) ℝ :=
  fun k l => connectionFirstCoefficient Γ A i (localModelBasis l) k

def connectionZeroMatrix
    (Γ : Model 3 → Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (A : ι → Model 3) (R : Model 3 →L[ℝ] Model 3) (y : Model 3) :
    Matrix (Fin 3) (Fin 3) ℝ :=
  fun k l => connectionZeroCoefficient Γ A R y (localModelBasis l) k

theorem local_clm_matrix_bound (L : Model 3 →L[ℝ] Model 3) {K : ℝ} (hL : ‖L‖ ≤ K)
    (k l : Fin 3) : |L (localModelBasis l) k| ≤ K := by
  refine (local_model_component_bound _ k).trans ((L.le_opNorm _).trans ?_)
  simpa only [localModelBasis_norm, mul_one] using hL

theorem connectionFirstMatrix_bound (Γ : Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (A : ι → Model 3) {G K : ℝ} (hG : 0 ≤ G) (hK : 0 ≤ K)
    (hΓ : ‖Γ‖ ≤ G) (hA : ∀ a, ‖A a‖ ≤ K) (i k l : Fin 3) :
    |connectionFirstMatrix Γ A i k l| ≤ 3*(Fintype.card ι : ℝ)*G*K^2 :=
  local_clm_matrix_bound _ (connectionFirstCoefficient_bound Γ A hG hK hΓ hA i) k l

theorem connectionZeroMatrix_bound
    (Γ : Model 3 → Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (A : ι → Model 3) (R : Model 3 →L[ℝ] Model 3) (y : Model 3)
    {G D K S : ℝ} (hG : 0 ≤ G) (hD0 : 0 ≤ D) (hK : 0 ≤ K)
    (hΓ : ‖Γ y‖ ≤ G)
    (hD : ∀ v w : Model 3, ‖(fderiv ℝ Γ y v) w‖ ≤ D*‖v‖*‖w‖)
    (hA : ∀ a, ‖A a‖ ≤ K) (hR : ‖R‖ ≤ S) (k l : Fin 3) :
    |connectionZeroMatrix Γ A R y k l| ≤ (Fintype.card ι : ℝ)*(D+2*G^2)*K^2+S :=
  local_clm_matrix_bound _ (connectionZeroCoefficient_bound Γ A R y hG hD0 hK hΓ hD hA hR) k l

end BryantVerification.VectorTransport
