import BryantVerification.RadialTensorIsotropy

/-! # Tensor contraction under an actual Jacobian and isotropy at the fixed point -/

namespace BryantVerification

open CartesianChart Matrix

variable {N : ℕ}

theorem sum4_block_swap (T : Fin N → Fin N → Fin N → Fin N → ℝ) :
    (∑ i, ∑ j, ∑ a, ∑ b, T i j a b) = ∑ a, ∑ b, ∑ i, ∑ j, T i j a b := by
  calc
    _ = ∑ i, ∑ a, ∑ j, ∑ b, T i j a b := Finset.sum_congr rfl fun _ _ => Finset.sum_comm
    _ = ∑ a, ∑ i, ∑ j, ∑ b, T i j a b := Finset.sum_comm
    _ = ∑ a, ∑ i, ∑ b, ∑ j, T i j a b := Finset.sum_congr rfl fun _ _ =>
      Finset.sum_congr rfl fun _ _ => Finset.sum_comm
    _ = _ := Finset.sum_congr rfl fun _ _ => Finset.sum_comm

theorem tensorEvaluation_pullbackMetric
    (g J : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ)
    (ψ : (Fin N → ℝ) → (Fin N → ℝ)) (x v w : Fin N → ℝ) :
    tensorEvaluation (pullbackMetric g ψ J x) v w =
      tensorEvaluation (g (ψ x)) (J x *ᵥ v) (J x *ᵥ w) := by
  simp only [tensorEvaluation, pullbackMetric, Matrix.of_apply, Matrix.mulVec, dotProduct,
    Finset.sum_mul, Finset.mul_sum]
  rw [sum4_block_swap]
  refine Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun b _ => ?_
  rw [Finset.sum_comm]
  exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by ring

namespace GlobalRadialChart

theorem IsOrthogonallyInvariantTensor.zero_form
    {G : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ} (hG : IsOrthogonallyInvariantTensor G)
    (z : Fin N) (i j : Fin N) : G 0 i j = G 0 z z * (if i = j then 1 else 0) := by
  have haxis : axisPt z 0 = (0 : Fin N → ℝ) := by ext k; simp [axisPt]
  by_cases hij : i = j
  · subst j
    have h := hG (coordinatePermutation (Equiv.swap i z))
      (coordinatePermutation_orthogonal (Equiv.swap i z)) 0 (Pi.single i 1) (Pi.single i 1)
    have hzero : orthoMap (coordinatePermutation (Equiv.swap i z)) (0 : Fin N → ℝ) = 0 := by
      ext k; simp [orthoMap]
    rw [hzero, coordinatePermutation_basis] at h
    simpa [Equiv.symm_swap, tensorEvaluation, Pi.single_apply] using h.symm
  · rw [← haxis, hG.axis_offdiag z 0 hij]
    simp only [hij, ite_false, mul_zero]

theorem IsOrthogonallyInvariantTensor.zero_quadratic
    {G : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ} (hG : IsOrthogonallyInvariantTensor G)
    (z : Fin N) (v : Fin N → ℝ) :
    tensorEvaluation (G 0) v v = G 0 z z * CartesianChart.sq v := by
  have hmat : G 0 = fun i j => G 0 z z * (if i = j then 1 else 0) := by
    ext i j
    exact hG.zero_form z i j
  conv_lhs => rw [hmat]
  simp only [tensorEvaluation, mul_ite, mul_one, mul_zero, ite_mul, zero_mul,
    Finset.sum_ite_eq, Finset.mem_univ, ite_true, CartesianChart.sq, Finset.mul_sum, mul_assoc]

end GlobalRadialChart
end BryantVerification
