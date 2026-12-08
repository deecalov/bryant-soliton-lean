import BryantSymmetry.CylinderInteriorEstimate
import Mathlib.Analysis.InnerProductSpace.Adjoint

noncomputable section
open MeasureTheory
open scoped ENNReal MatrixOrder
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ

def heatPrincipalLinear (b : OrthonormalBasis (Fin 3) ℝ E3) (A : M3) : E3 →ₗ[ℝ] E3 :=
  Matrix.toLin b.toBasis b.toBasis A

/-- The ordinary quadratic-form lower ellipticity bound in the given frame. -/
def HeatEllipticLower (b : OrthonormalBasis (Fin 3) ℝ E3) (A : M3) (ell : ℝ) : Prop :=
  ∀ x, ell * ‖x‖^2 ≤ inner ℝ x (heatPrincipalLinear b A x)

theorem heatSqrt_energy (b : OrthonormalBasis (Fin 3) ℝ E3) (A : M3) (hA : A.PosDef) (x : E3) :
    ‖heatMatrixFrame b (CFC.sqrt A) (heatMatrix_sqrt_det_unit hA) x‖^2 =
      inner ℝ x (heatPrincipalLinear b A x) := by
  let P := heatPrincipalLinear b (CFC.sqrt A)
  have hs : (CFC.sqrt A).conjTranspose = CFC.sqrt A :=
    (Matrix.nonneg_iff_posSemidef.mp (CFC.sqrt_nonneg A)).isHermitian.eq
  have hadj : P.adjoint = P := by
    dsimp [P, heatPrincipalLinear]
    rw [← Matrix.toLin_conjTranspose b b, hs]
  have hsq : P.comp P = heatPrincipalLinear b A := by
    dsimp [P, heatPrincipalLinear]
    rw [← Matrix.toLin_mul b.toBasis b.toBasis b.toBasis, ← pow_two,
      CFC.sq_sqrt A hA.posSemidef.nonneg]
  change ‖P x‖^2 = _
  rw [← real_inner_self_eq_norm_sq, ← P.adjoint_inner_right, hadj]
  exact congrArg (inner ℝ x) (LinearMap.congr_fun hsq x)

theorem heatSqrt_inverse_basis_square (b : OrthonormalBasis (Fin 3) ℝ E3)
    (A : M3) (hA : A.PosDef) {ell : ℝ} (hell0 : 0 < ell) (hell : HeatEllipticLower b A ell) (i : Fin 3) :
    ‖(heatMatrixFrame b (CFC.sqrt A) (heatMatrix_sqrt_det_unit hA)).symm (b i)‖^2 ≤ 1/ell := by
  let T := heatMatrixFrame b (CFC.sqrt A) (heatMatrix_sqrt_det_unit hA)
  have hh := hell (T.symm (b i))
  rw [← heatSqrt_energy b A hA, T.apply_symm_apply, b.orthonormal.norm_eq_one, one_pow] at hh
  exact (le_div_iff₀ hell0).mpr (by simpa only [mul_comm] using hh)

theorem heatSqrt_inverse_pair_bound (b : OrthonormalBasis (Fin 3) ℝ E3)
    (A : M3) (hA : A.PosDef) {ell : ℝ} (hell0 : 0 < ell) (hell : HeatEllipticLower b A ell) (i j : Fin 3) :
    ‖(heatMatrixFrame b (CFC.sqrt A) (heatMatrix_sqrt_det_unit hA)).symm (b i)‖ *
      ‖(heatMatrixFrame b (CFC.sqrt A) (heatMatrix_sqrt_det_unit hA)).symm (b j)‖ ≤ 1/ell := by
  have hi := heatSqrt_inverse_basis_square b A hA hell0 hell i
  have hj := heatSqrt_inverse_basis_square b A hA hell0 hell j
  nlinarith [sq_nonneg (‖(heatMatrixFrame b (CFC.sqrt A) (heatMatrix_sqrt_det_unit hA)).symm (b i)‖ -
    ‖(heatMatrixFrame b (CFC.sqrt A) (heatMatrix_sqrt_det_unit hA)).symm (b j)‖)]

end BryantVerification.ParabolicLp
