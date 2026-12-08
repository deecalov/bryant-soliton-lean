import BryantSymmetry.LocalCanonicalCoefficients

noncomputable section
open scoped BigOperators
namespace BryantVerification.VectorTransport
open BryantVerification.UpstreamAdapter
set_option maxHeartbeats 2400000
set_option synthInstance.maxHeartbeats 200000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

theorem canonicalConnectionFirst_bound (a : Matrix (Fin 3) (Fin 3) ℝ)
    (Γ : Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3) {M G : ℝ} (hM : 0 ≤ M)
    (ha : ∀ i j, |a i j| ≤ M) (hΓ : ‖Γ‖ ≤ G) (j : Fin 3) :
    ‖canonicalConnectionFirst a Γ j‖ ≤ 15*M*G := by
  have hm (l : Fin 3) : ‖a j l • Γ (localModelBasis l)‖ ≤ M*G := by
    rw [norm_smul, Real.norm_eq_abs]
    apply mul_le_mul (ha j l) _ (norm_nonneg _) hM
    simpa only [localModelBasis_norm, mul_one] using (Γ.le_opNorm (localModelBasis l)).trans
      (mul_le_mul_of_nonneg_right hΓ (norm_nonneg (localModelBasis l)))
  have hS : ‖∑ l, a j l • Γ (localModelBasis l)‖ ≤ 3*M*G := by
    exact (norm_sum_le _ _).trans ((Finset.sum_le_sum (fun l _ => hm l)).trans_eq (by simp; ring))
  have hb : |∑ k, ∑ l, a k l*(Γ (localModelBasis k) (localModelBasis l)) j| ≤ 9*M*G := by
    have hc (k l : Fin 3) : |a k l*(Γ (localModelBasis k) (localModelBasis l)) j| ≤ M*G := by
      rw [abs_mul]
      apply mul_le_mul (ha k l) _ (abs_nonneg _) hM
      exact (local_model_component_bound _ j).trans
        ((local_bilinear_norm_bound Γ hΓ _ _).trans_eq (by simp only [localModelBasis_norm, mul_one]))
    calc
      _ ≤ ∑ k, |∑ l, a k l*(Γ (localModelBasis k) (localModelBasis l)) j| := Finset.abs_sum_le_sum_abs _ _
      _ ≤ ∑ k, ∑ l, |a k l*(Γ (localModelBasis k) (localModelBasis l)) j| :=
        Finset.sum_le_sum (fun k _ => Finset.abs_sum_le_sum_abs _ _)
      _ ≤ ∑ _k : Fin 3, ∑ _l : Fin 3, M*G :=
        Finset.sum_le_sum (fun k _ => Finset.sum_le_sum (fun l _ => hc k l))
      _ = _ := by simp; ring
  unfold canonicalConnectionFirst
  calc
    _ ≤ ‖(2:ℕ) • (∑ l, a j l • Γ (localModelBasis l))‖+
        ‖(∑ k, ∑ l, a k l*(Γ (localModelBasis k) (localModelBasis l)) j) •
          ContinuousLinearMap.id ℝ (Model 3)‖ := norm_sub_le _ _
    _ ≤ 2*‖∑ l, a j l • Γ (localModelBasis l)‖+
        |∑ k, ∑ l, a k l*(Γ (localModelBasis k) (localModelBasis l)) j| := by
      apply add_le_add (by simpa only [Nat.cast_ofNat] using
        (norm_nsmul_le (n := 2) (a := ∑ l, a j l • Γ (localModelBasis l))))
      simp only [norm_smul, Real.norm_eq_abs, ContinuousLinearMap.norm_id, mul_one, le_refl]
    _ ≤ 2*(3*M*G)+9*M*G := by gcongr
    _ = _ := by ring

theorem canonicalConnectionZero_bound (a : Matrix (Fin 3) (Fin 3) ℝ)
    (Γ : Model 3 → Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (R : Model 3 →L[ℝ] Model 3) (y : Model 3) {M G D S : ℝ}
    (hM : 0 ≤ M) (hG : 0 ≤ G) (hD0 : 0 ≤ D) (ha : ∀ i j, |a i j| ≤ M)
    (hΓ : ‖Γ y‖ ≤ G)
    (hD : ∀ v w : Model 3, ‖(fderiv ℝ Γ y v) w‖ ≤ D*‖v‖*‖w‖) (hR : ‖R‖ ≤ S) :
    ‖canonicalConnectionZero a Γ R y‖ ≤ 9*M*(D+2*G^2)+S := by
  have hpos : 0 ≤ D+2*G^2 := by positivity
  have hm (i j : Fin 3) :
      ‖a i j • localHessianZeroth Γ (localModelBasis i) (localModelBasis j) y‖ ≤ M*(D+2*G^2) := by
    rw [norm_smul, Real.norm_eq_abs]
    apply mul_le_mul (ha i j) _ (norm_nonneg _) hM
    exact (localHessianZeroth_norm_bound Γ _ _ y hG hΓ hD).trans_eq (by simp only [localModelBasis_norm, mul_one])
  calc
    _ ≤ ‖∑ i, ∑ j, a i j • localHessianZeroth Γ (localModelBasis i) (localModelBasis j) y‖+‖R‖ := norm_add_le _ _
    _ ≤ (∑ i, ‖∑ j, a i j • localHessianZeroth Γ (localModelBasis i) (localModelBasis j) y‖)+S :=
      add_le_add (norm_sum_le _ _) hR
    _ ≤ (∑ i, ∑ j, ‖a i j • localHessianZeroth Γ (localModelBasis i) (localModelBasis j) y‖)+S :=
      add_le_add (Finset.sum_le_sum (fun i _ => norm_sum_le _ _)) (le_refl _)
    _ ≤ (∑ _i : Fin 3, ∑ _j : Fin 3, M*(D+2*G^2))+S :=
      add_le_add (Finset.sum_le_sum (fun i _ => Finset.sum_le_sum (fun j _ => hm i j))) (le_refl _)
    _ = _ := by simp; ring

end BryantVerification.VectorTransport
