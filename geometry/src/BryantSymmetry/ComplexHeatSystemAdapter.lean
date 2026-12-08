import BryantSymmetry.RealComplexSystemAlgebra
import BryantSymmetry.SpaceTimePartialDerivatives

noncomputable section
set_option autoImplicit false
open scoped ContDiff BigOperators
namespace BryantVerification.ParabolicLp
open BryantVerification.UpstreamAdapter BryantVerification.VectorTransport
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "D3" => ℝ × Model 3
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ

def realJointHeatSystem (a : M3) (B : Fin 3 → Model 3 →L[ℝ] Model 3)
    (C : Model 3 →L[ℝ] Model 3) (u : D3 → Model 3) (p : D3) : Model 3 :=
  fderiv ℝ u p (1,0) -
    (∑ i, ∑ j, a i j • fderiv ℝ (realJointSpaceDerivative u j) p (0,localModelBasis i)) -
    ((∑ j, B j (realJointSpaceDerivative u j p)) + C (u p))

/-- The raw complex Euclidean operator is the complexification of the
genuine real system, including its mixing lower matrix terms. -/
theorem complexHeatSystem_coordinate_adapter (b : OrthonormalBasis (Fin 3) ℝ E3)
    (τ : ℝ) (y₀ : Model 3) (a : ST3 → M3)
    (B : ST3 → Fin 3 → Model 3 →L[ℝ] Model 3) (C : ST3 → Model 3 →L[ℝ] Model 3)
    (u : D3 → Model 3) (k : Fin 3) (z : ST3)
    (hu : ContDiffAt ℝ ∞ u (shiftedRealCoordinates b τ y₀ z)) :
    rawHeatSystemOperator b a (fun z j => modelEndMatrix (B z j)) (fun z => modelEndMatrix (C z))
      (complexCoordinateLift b τ y₀ u) k z =
      complexModelComponent k (realJointHeatSystem (a z) (B z) (C z) u
        (shiftedRealCoordinates b τ y₀ z)) := by
  have hd := hu.differentiableAt (by simp)
  unfold rawHeatSystemOperator realJointHeatSystem
  rw [complexCoordinateLift_time b τ y₀ u k z hd]
  simp_rw [complexCoordinateLift_second b τ y₀ u k _ _ z hu,
    fun j l => complexCoordinateLift_first b τ y₀ u l j z hd]
  simp only [map_sub, map_sum, map_add, map_smul, complexModelComponent_action,
    complexCoordinateLift]
  rfl

end BryantVerification.ParabolicLp
