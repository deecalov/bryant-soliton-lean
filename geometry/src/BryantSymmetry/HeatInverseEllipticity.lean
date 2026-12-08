import BryantSymmetry.HeatEntryBounds

noncomputable section
open scoped MatrixOrder
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ

theorem heatSqrt_square (b : OrthonormalBasis (Fin 3) ℝ E3) (G : M3) (hG : G.PosDef) (x : E3) :
    heatMatrixFrame b (CFC.sqrt G) (heatMatrix_sqrt_det_unit hG)
      (heatMatrixFrame b (CFC.sqrt G) (heatMatrix_sqrt_det_unit hG) x) =
      heatPrincipalLinear b G x := by
  have hs : (heatPrincipalLinear b (CFC.sqrt G)).comp (heatPrincipalLinear b (CFC.sqrt G)) =
      heatPrincipalLinear b G := by
    dsimp [heatPrincipalLinear]
    rw [← Matrix.toLin_mul b.toBasis b.toBasis b.toBasis, ← pow_two,
      CFC.sq_sqrt G hG.posSemidef.nonneg]
  exact LinearMap.congr_fun hs x

theorem heatPrincipalLinear_inverse_cancel (b : OrthonormalBasis (Fin 3) ℝ E3)
    (G : M3) (hG : G.PosDef) (x : E3) :
    heatPrincipalLinear b G (heatPrincipalLinear b G⁻¹ x) = x := by
  have hunit : IsUnit G.det := isUnit_iff_ne_zero.mpr (ne_of_gt hG.det_pos)
  change ((Matrix.toLin b.toBasis b.toBasis G).comp (Matrix.toLin b.toBasis b.toBasis G⁻¹)) x = x
  rw [← Matrix.toLin_mul b.toBasis b.toBasis b.toBasis, Matrix.mul_nonsing_inv G hunit]
  simp

theorem heat_inverse_ellipticity (b : OrthonormalBasis (Fin 3) ℝ E3) (G : M3) (hG : G.PosDef)
    {ell upper : ℝ} (hell : 0 < ell) (hupper : 0 < upper)
    (hlo : HeatEllipticLower b G ell) (hhi : HeatEllipticUpper b G upper) :
    HeatEllipticLower b G⁻¹ (1/upper) ∧ HeatEllipticUpper b G⁻¹ (1/ell) := by
  have he (x : E3) :
      ‖heatMatrixFrame b (CFC.sqrt G) (heatMatrix_sqrt_det_unit hG) (heatPrincipalLinear b G⁻¹ x)‖^2 =
        inner ℝ x (heatPrincipalLinear b G⁻¹ x) := by
    rw [heatSqrt_energy b G hG, heatPrincipalLinear_inverse_cancel b G hG, real_inner_comm]
  have hs (x : E3) := (heatSqrt_square b G hG (heatPrincipalLinear b G⁻¹ x)).trans
    (heatPrincipalLinear_inverse_cancel b G hG x)
  constructor
  · intro x
    have hh := hhi (heatMatrixFrame b (CFC.sqrt G) (heatMatrix_sqrt_det_unit hG) (heatPrincipalLinear b G⁻¹ x))
    rw [← heatSqrt_energy b G hG, hs x, he x] at hh
    have hh' : ‖x‖^2/upper ≤ inner ℝ x (heatPrincipalLinear b G⁻¹ x) :=
      (div_le_iff₀ hupper).mpr (by nlinarith only [hh])
    simpa only [one_div, div_eq_mul_inv, mul_comm, mul_one, one_mul] using hh'
  · intro x
    have hh := hlo (heatMatrixFrame b (CFC.sqrt G) (heatMatrix_sqrt_det_unit hG) (heatPrincipalLinear b G⁻¹ x))
    rw [← heatSqrt_energy b G hG, hs x, he x] at hh
    have hh' : inner ℝ x (heatPrincipalLinear b G⁻¹ x) ≤ ‖x‖^2/ell :=
      (le_div_iff₀ hell).mpr (by nlinarith only [hh])
    simpa only [one_div, div_eq_mul_inv, mul_comm, mul_one, one_mul] using hh'

end BryantVerification.ParabolicLp
