import BryantSymmetry.HeatInverseEllipticity

noncomputable section
open scoped BigOperators Matrix
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ

theorem matrix_inverse_difference (A B : M3) (hA : A.PosDef) (hB : B.PosDef) :
    A⁻¹-B⁻¹ = A⁻¹*(B-A)*B⁻¹ := by
  have hAu : IsUnit A.det := isUnit_iff_ne_zero.mpr (ne_of_gt hA.det_pos)
  have hBu : IsUnit B.det := isUnit_iff_ne_zero.mpr (ne_of_gt hB.det_pos)
  rw [Matrix.mul_sub, Matrix.sub_mul, Matrix.mul_assoc,
    Matrix.mul_nonsing_inv B hBu, Matrix.mul_one,
    Matrix.nonsing_inv_mul A hAu, Matrix.one_mul]

/-- An entrywise C0 oscillation of the metric controls that of the
inverse. The dimensional factor is nine in three dimensions. -/
theorem inverse_metric_oscillation (b : OrthonormalBasis (Fin 3) ℝ E3)
    (A B : M3) (hA : A.PosDef) (hB : B.PosDef)
    {ell upper ε : ℝ} (hell : 0 < ell) (hupper : 0 < upper) (hε : 0 ≤ ε)
    (hAl : HeatEllipticLower b A ell) (hAu : HeatEllipticUpper b A upper)
    (hBl : HeatEllipticLower b B ell) (hBu : HeatEllipticUpper b B upper)
    (hosc : ∀ i j, |A i j-B i j| ≤ ε) (i j : Fin 3) :
    |A⁻¹ i j-B⁻¹ i j| ≤ 9*(1/ell)^2*ε := by
  obtain ⟨hAli, hAui⟩ := heat_inverse_ellipticity b A hA hell hupper hAl hAu
  obtain ⟨hBli, hBui⟩ := heat_inverse_ellipticity b B hB hell hupper hBl hBu
  have hAi := heatMatrix_entry_bound b A⁻¹ hA.inv.isHermitian
    (by positivity) (by positivity) hAli hAui
  have hBi := heatMatrix_entry_bound b B⁻¹ hB.inv.isHermitian
    (by positivity) (by positivity) hBli hBui
  have ht (k l : Fin 3) : |(A⁻¹ i l*(B l k-A l k))*B⁻¹ k j| ≤ (1/ell)*ε*(1/ell) := by
    rw [abs_mul, abs_mul]
    apply mul_le_mul _ (hBi k j) (abs_nonneg _) (by positivity)
    apply mul_le_mul (hAi i l) _ (abs_nonneg _) (by positivity)
    simpa only [abs_sub_comm] using hosc l k
  change |(A⁻¹-B⁻¹) i j| ≤ _
  rw [matrix_inverse_difference A B hA hB]
  simp only [Matrix.mul_apply, Matrix.sub_apply, Finset.sum_mul]
  calc
    _ ≤ ∑ k, |∑ l, (A⁻¹ i l*(B l k-A l k))*B⁻¹ k j| := Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ k, ∑ l, |(A⁻¹ i l*(B l k-A l k))*B⁻¹ k j| :=
      Finset.sum_le_sum (fun k _ => Finset.abs_sum_le_sum_abs _ _)
    _ ≤ ∑ _k : Fin 3, ∑ _l : Fin 3, (1/ell)*ε*(1/ell) :=
      Finset.sum_le_sum (fun k _ => Finset.sum_le_sum (fun l _ => ht k l))
    _ = _ := by simp; ring

end BryantVerification.ParabolicLp
