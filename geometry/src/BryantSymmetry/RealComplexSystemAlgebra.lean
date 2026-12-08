import BryantSymmetry.ComplexCoordinateDifferentiation
import BryantSymmetry.LocalTraceAlgebra

noncomputable section
set_option autoImplicit false
open scoped BigOperators
namespace BryantVerification.ParabolicLp
open BryantVerification.UpstreamAdapter BryantVerification.VectorTransport
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false

def modelEndMatrix (L : Model 3 →L[ℝ] Model 3) : Matrix (Fin 3) (Fin 3) ℝ :=
  fun k l => L (localModelBasis l) k

theorem complexModelComponent_action (L : Model 3 →L[ℝ] Model 3) (v : Model 3) (k : Fin 3) :
    complexModelComponent k (L v) = ∑ l, (modelEndMatrix L k l : ℂ)*complexModelComponent l v := by
  rw [local_clm_basis_expand L v]
  simp only [map_sum, map_smul, complexModelComponent_apply, modelEndMatrix]
  apply Finset.sum_congr rfl
  intro l hl
  change (v l : ℂ)*(L (localModelBasis l) k : ℂ) = _
  ring

end BryantVerification.ParabolicLp
