import BryantSymmetry.LocalConnectionNorms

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

theorem connectionFirstCoefficient_bound (Γ : Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (A : ι → Model 3) {G K : ℝ} (hG : 0 ≤ G) (hK : 0 ≤ K)
    (hΓ : ‖Γ‖ ≤ G) (hA : ∀ a, ‖A a‖ ≤ K) (j : Fin 3) :
    ‖connectionFirstCoefficient Γ A j‖ ≤ 3*(Fintype.card ι : ℝ)*G*K^2 := by
  have hΓA (a : ι) : ‖Γ (A a)‖ ≤ G*K :=
    (Γ.le_opNorm _).trans (mul_le_mul hΓ (hA a) (norm_nonneg _) hG)
  have hm (a : ι) : ‖(A a j) • Γ (A a)‖ ≤ G*K^2 := by
    rw [norm_smul, Real.norm_eq_abs]
    calc
      _ ≤ K*(G*K) := mul_le_mul ((local_model_component_bound _ j).trans (hA a))
        (hΓA a) (norm_nonneg _) hK
      _ = _ := by ring
  have hS : ‖∑ a, (A a j) • Γ (A a)‖ ≤ (Fintype.card ι : ℝ)*G*K^2 := by
    exact (norm_sum_le _ _).trans ((Finset.sum_le_sum (fun a _ => hm a)).trans_eq (by simp; ring))
  have hb : |∑ a, (Γ (A a) (A a)) j| ≤ (Fintype.card ι : ℝ)*G*K^2 := by
    calc
      _ ≤ ∑ a, |(Γ (A a) (A a)) j| := Finset.abs_sum_le_sum_abs _ _
      _ ≤ ∑ _a : ι, G*K^2 := by
        apply Finset.sum_le_sum
        intro a ha
        apply (local_model_component_bound _ j).trans
        exact (local_bilinear_norm_bound Γ hΓ _ _).trans (by
          calc
            G*‖A a‖*‖A a‖ ≤ G*K*K := by gcongr <;> exact hA a
            _ = _ := by ring)
      _ = _ := by simp; ring
  unfold connectionFirstCoefficient
  calc
    _ ≤ ‖(2:ℕ) • (∑ a, (A a j) • Γ (A a))‖ +
        ‖(∑ a, (Γ (A a) (A a)) j) • ContinuousLinearMap.id ℝ (Model 3)‖ := norm_sub_le _ _
    _ ≤ 2*‖∑ a, (A a j) • Γ (A a)‖+|∑ a, (Γ (A a) (A a)) j| := by
      apply add_le_add (by simpa only [Nat.cast_ofNat] using (norm_nsmul_le (n := 2) (a := ∑ a, (A a j) • Γ (A a))))
      simp only [norm_smul, Real.norm_eq_abs, ContinuousLinearMap.norm_id, mul_one, le_refl]
    _ ≤ 2*((Fintype.card ι : ℝ)*G*K^2)+(Fintype.card ι : ℝ)*G*K^2 := by gcongr
    _ = _ := by ring

theorem connectionZeroCoefficient_bound
    (Γ : Model 3 → Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (A : ι → Model 3) (R : Model 3 →L[ℝ] Model 3) (y : Model 3)
    {G D K S : ℝ} (hG : 0 ≤ G) (hD0 : 0 ≤ D) (hK : 0 ≤ K)
    (hΓ : ‖Γ y‖ ≤ G)
    (hD : ∀ v w : Model 3, ‖(fderiv ℝ Γ y v) w‖ ≤ D*‖v‖*‖w‖)
    (hA : ∀ a, ‖A a‖ ≤ K) (hR : ‖R‖ ≤ S) :
    ‖connectionZeroCoefficient Γ A R y‖ ≤ (Fintype.card ι : ℝ)*(D+2*G^2)*K^2+S := by
  have hpos : 0 ≤ D+2*G^2 := by positivity
  calc
    _ ≤ ‖∑ a, localHessianZeroth Γ (A a) (A a) y‖+‖R‖ := norm_add_le _ _
    _ ≤ (∑ a, ‖localHessianZeroth Γ (A a) (A a) y‖)+S := add_le_add (norm_sum_le _ _) hR
    _ ≤ (∑ _a : ι, (D+2*G^2)*K^2)+S := by
      apply add_le_add _ (le_refl S)
      apply Finset.sum_le_sum
      intro a ha
      exact (localHessianZeroth_norm_bound Γ (A a) (A a) y hG hΓ hD).trans (by
        calc
          (D+2*G^2)*‖A a‖*‖A a‖ ≤ (D+2*G^2)*K*K := by gcongr <;> exact hA a
          _ = _ := by ring)
    _ = _ := by simp; ring

end BryantVerification.VectorTransport
