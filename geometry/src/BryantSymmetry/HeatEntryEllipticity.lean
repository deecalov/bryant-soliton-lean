import BryantSymmetry.HeatInverseEllipticity

noncomputable section
set_option autoImplicit false
open scoped BigOperators MatrixOrder
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ

theorem heat_entry_upper (b : OrthonormalBasis (Fin 3) ℝ E3) (A : M3)
    {K : ℝ} (hK : 0 ≤ K) (hA : ∀ i j, |A i j| ≤ K) : HeatEllipticUpper b A (9*K) := by
  intro x
  have hc (i : Fin 3) : |b.repr x i| ≤ ‖x‖ := by
    rw [b.repr_apply_apply]
    exact (abs_real_inner_le_norm _ _).trans_eq (by rw [b.orthonormal.norm_eq_one,one_mul])
  have he : inner ℝ x (heatPrincipalLinear b A x) =
      ∑ i : Fin 3,∑ j : Fin 3, b.repr x i*A i j*b.repr x j := by
    rw [heatPrincipalLinear,Matrix.toLin_apply]
    simp only [inner_sum,inner_smul_right,Matrix.mulVec,dotProduct]
    apply Finset.sum_congr rfl; intro i _
    change (∑ j : Fin 3, A i j*b.repr x j)*inner ℝ x (b i) = _
    rw [real_inner_comm,← b.repr_apply_apply,Finset.sum_mul]
    apply Finset.sum_congr rfl; intro j _
    ring
  rw [he]
  calc
    _ ≤ ∑ i : Fin 3,∑ j : Fin 3, |b.repr x i*A i j*b.repr x j| :=
      Finset.sum_le_sum fun _ _ => Finset.sum_le_sum fun _ _ => le_abs_self _
    _ ≤ ∑ _i : Fin 3,∑ _j : Fin 3, ‖x‖*K*‖x‖ := by
      apply Finset.sum_le_sum; intro i _
      apply Finset.sum_le_sum; intro j _
      simp only [abs_mul]
      exact mul_le_mul (mul_le_mul (hc i) (hA i j) (abs_nonneg _) (norm_nonneg _)) (hc j)
        (abs_nonneg _) (mul_nonneg (norm_nonneg _) hK)
    _ = _ := by simp; ring

theorem heat_inverse_lower_from_upper (b : OrthonormalBasis (Fin 3) ℝ E3) (G : M3) (hG : G.PosDef)
    {upper : ℝ} (hupper : 0 < upper) (hhi : HeatEllipticUpper b G upper) :
    HeatEllipticLower b G⁻¹ (1/upper) := by
  have he (x : E3) :
      ‖heatMatrixFrame b (CFC.sqrt G) (heatMatrix_sqrt_det_unit hG) (heatPrincipalLinear b G⁻¹ x)‖^2 =
        inner ℝ x (heatPrincipalLinear b G⁻¹ x) := by
    rw [heatSqrt_energy b G hG,heatPrincipalLinear_inverse_cancel b G hG,real_inner_comm]
  have hs (x : E3) := (heatSqrt_square b G hG (heatPrincipalLinear b G⁻¹ x)).trans
    (heatPrincipalLinear_inverse_cancel b G hG x)
  intro x
  have hh := hhi (heatMatrixFrame b (CFC.sqrt G) (heatMatrix_sqrt_det_unit hG) (heatPrincipalLinear b G⁻¹ x))
  rw [← heatSqrt_energy b G hG,hs x,he x] at hh
  have hh' : ‖x‖^2/upper ≤ inner ℝ x (heatPrincipalLinear b G⁻¹ x) :=
    (div_le_iff₀ hupper).mpr (by nlinarith only [hh])
  simpa only [one_div,div_eq_mul_inv,mul_comm,mul_one] using hh'

/-- Bounds on a positive metric and its inverse give uniform ellipticity,
without an eigenvalue-selection assumption. -/
theorem heat_ellipticity_of_entries (b : OrthonormalBasis (Fin 3) ℝ E3) (G : M3) (hG : G.PosDef)
    {K : ℝ} (hK : 0 < K) (hGentry : ∀ i j, |G i j| ≤ K) (hInv : ∀ i j, |G⁻¹ i j| ≤ K) :
    HeatEllipticLower b G (1/(9*K)) ∧ HeatEllipticUpper b G (9*K) := by
  have hh := heat_inverse_lower_from_upper b G⁻¹ hG.inv (by positivity : 0 < 9*K)
    (heat_entry_upper b G⁻¹ hK.le hInv)
  have he : G⁻¹⁻¹ = G := Matrix.nonsing_inv_nonsing_inv G
    (isUnit_iff_ne_zero.mpr (ne_of_gt hG.det_pos))
  rw [he] at hh
  exact ⟨hh,heat_entry_upper b G hK.le hGentry⟩

end BryantVerification.ParabolicLp
