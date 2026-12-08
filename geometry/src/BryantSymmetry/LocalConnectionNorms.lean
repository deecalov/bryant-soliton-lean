import BryantSymmetry.LocalConnectionCoefficients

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

theorem local_model_component_bound (v : Model 3) (j : Fin 3) : |v j| ≤ ‖v‖ := by
  simpa only [Real.norm_eq_abs] using norm_le_pi_norm v j

theorem localModelBasis_norm (j : Fin 3) : ‖localModelBasis j‖ = 1 := by
  simp only [localModelBasis, Pi.norm_single, norm_one]

theorem connectionPrincipalMatrix_bound (A : ι → Model 3) {K : ℝ} (hK : 0 ≤ K)
    (hA : ∀ a, ‖A a‖ ≤ K) (i j : Fin 3) :
    |connectionPrincipalMatrix A i j| ≤ (Fintype.card ι : ℝ)*K^2 := by
  unfold connectionPrincipalMatrix
  calc
    _ ≤ ∑ a, |A a i*A a j| := Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ _a : ι, K^2 := by
      apply Finset.sum_le_sum
      intro a ha
      rw [abs_mul, pow_two]
      exact mul_le_mul ((local_model_component_bound _ i).trans (hA a))
        ((local_model_component_bound _ j).trans (hA a)) (abs_nonneg _) hK
    _ = _ := by simp

theorem local_bilinear_norm_bound {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F]
    (L : Model 3 →L[ℝ] Model 3 →L[ℝ] F) {K : ℝ} (hL : ‖L‖ ≤ K) (v w : Model 3) :
    ‖L v w‖ ≤ K*‖v‖*‖w‖ := by
  exact ((L v).le_opNorm w).trans
    (mul_le_mul_of_nonneg_right ((L.le_opNorm v).trans
      (mul_le_mul_of_nonneg_right hL (norm_nonneg v))) (norm_nonneg w))

theorem localHessianZeroth_norm_bound
    (Γ : Model 3 → Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (v w y : Model 3) {G D : ℝ} (hG : 0 ≤ G) (hΓ : ‖Γ y‖ ≤ G)
    (hD : ∀ v w : Model 3, ‖(fderiv ℝ Γ y v) w‖ ≤ D*‖v‖*‖w‖) :
    ‖localHessianZeroth Γ v w y‖ ≤ (D+2*G^2)*‖v‖*‖w‖ := by
  have hv : ‖Γ y v‖ ≤ G*‖v‖ := (ContinuousLinearMap.le_opNorm _ _).trans
    (mul_le_mul_of_nonneg_right hΓ (norm_nonneg v))
  have hw : ‖Γ y w‖ ≤ G*‖w‖ := (ContinuousLinearMap.le_opNorm _ _).trans
    (mul_le_mul_of_nonneg_right hΓ (norm_nonneg w))
  have hcomp : ‖(Γ y v).comp (Γ y w)‖ ≤ G^2*‖v‖*‖w‖ := by
    calc
      _ ≤ ‖Γ y v‖*‖Γ y w‖ := ContinuousLinearMap.opNorm_comp_le _ _
      _ ≤ (G*‖v‖)*(G*‖w‖) := mul_le_mul hv hw (norm_nonneg _) (mul_nonneg hG (norm_nonneg v))
      _ = _ := by ring
  have hinner : ‖Γ y (Γ y v w)‖ ≤ G^2*‖v‖*‖w‖ := by
    calc
      _ ≤ G*‖Γ y v w‖ := (ContinuousLinearMap.le_opNorm _ _).trans
        (mul_le_mul_of_nonneg_right hΓ (norm_nonneg _))
      _ ≤ G*(G*‖v‖*‖w‖) := mul_le_mul_of_nonneg_left (local_bilinear_norm_bound (Γ y) hΓ v w) hG
      _ = _ := by ring
  calc
    _ ≤ ‖(fderiv ℝ Γ y v) w‖+‖(Γ y v).comp (Γ y w)‖+‖Γ y (Γ y v w)‖ :=
      (norm_sub_le _ _).trans (add_le_add (norm_add_le _ _) (le_refl _))
    _ ≤ D*‖v‖*‖w‖+G^2*‖v‖*‖w‖+G^2*‖v‖*‖w‖ :=
      add_le_add (add_le_add (hD v w) hcomp) hinner
    _ = _ := by ring

end BryantVerification.VectorTransport
