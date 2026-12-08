import BryantSymmetry.GlobalOrthogonalAction
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas

noncomputable section
open scoped BigOperators
open Matrix
namespace BryantVerification.GlobalRadialChart

set_option maxHeartbeats 1600000

abbrev SpecialOrthogonalMatrices (N : ℕ) := Matrix.specialOrthogonalGroup (Fin N) ℝ

/-- A nonzero normal to any two vectors in three dimensions. -/
theorem exists_normal_to_pair (x y : Fin 3 → ℝ) :
    ∃ n : Fin 3 → ℝ, n ≠ 0 ∧ (∑ i, n i * x i) = 0 ∧ (∑ i, n i * y i) = 0 := by
  let L : (Fin 3 → ℝ) →ₗ[ℝ] (Fin 2 → ℝ) :=
    { toFun := fun n => ![∑ i, n i * x i, ∑ i, n i * y i]
      map_add' := by intros; ext i; fin_cases i <;> simp [add_mul, Finset.sum_add_distrib]
      map_smul' := by intros; ext i; fin_cases i <;> simp [mul_assoc, Finset.mul_sum] }
  have hk : L.ker ≠ ⊥ := by
    intro heq
    have hd := L.finrank_range_add_finrank_ker
    have hr := Submodule.finrank_le L.range
    rw [heq, finrank_bot] at hd
    have hd3 : Module.finrank ℝ (Fin 3 → ℝ) = 3 := by simp
    have hd2 : Module.finrank ℝ (Fin 2 → ℝ) = 2 := by simp
    rw [hd3] at hd
    rw [hd2] at hr
    omega
  obtain ⟨n, hn, hne⟩ := Submodule.exists_mem_ne_zero_of_ne_bot hk
  have heq : L n = 0 := hn
  refine ⟨n, hne, ?_, ?_⟩
  · exact congrFun heq 0
  · exact congrFun heq 1

/-- The Householder reflection across the plane normal to `n`. -/
def pairReflectionMatrix (n : Fin 3 → ℝ) : Matrix (Fin 3) (Fin 3) ℝ :=
  fun i j => (if i = j then 1 else 0) - 2 * n i * n j / (∑ k, n k ^ 2)

theorem pairReflection_denominator_ne_zero {n : Fin 3 → ℝ} (hn : n ≠ 0) :
    (∑ k, n k ^ 2) ≠ 0 := by
  intro hz
  have hsq : ∀ k, n k ^ 2 = 0 := fun k =>
    (Finset.sum_eq_zero_iff_of_nonneg (fun i _ => sq_nonneg (n i))).mp hz k (Finset.mem_univ k)
  apply hn
  ext k
  change n k = 0
  nlinarith [hsq k]

theorem pairReflection_columns {n : Fin 3 → ℝ} (hn : n ≠ 0) :
    ∀ i j, ∑ c, pairReflectionMatrix n c i * pairReflectionMatrix n c j =
      if i = j then 1 else 0 := by
  have hs := pairReflection_denominator_ne_zero hn
  simp only [Fin.sum_univ_three] at hs
  intro i j
  fin_cases i <;> fin_cases j <;>
    simp [pairReflectionMatrix, Fin.sum_univ_three] <;>
    field_simp [hs] <;> ring

theorem pairReflection_det {n : Fin 3 → ℝ} (hn : n ≠ 0) :
    Matrix.det (pairReflectionMatrix n) = -1 := by
  have hs := pairReflection_denominator_ne_zero hn
  simp only [Fin.sum_univ_three] at hs
  rw [Matrix.det_fin_three]
  simp [pairReflectionMatrix, Fin.sum_univ_three]
  field_simp [hs]
  ring

theorem pairReflection_fixes {n x : Fin 3 → ℝ} (hnx : (∑ k, n k * x k) = 0) :
    pairReflectionMatrix n *ᵥ x = x := by
  ext i
  simp only [Matrix.mulVec, dotProduct, pairReflectionMatrix, sub_mul,
    Finset.sum_sub_distrib]
  have hlin : (∑ j, 2 * n i * n j / (∑ k, n k ^ 2) * x j) = 0 := by
    calc _ = (2 * n i / (∑ k, n k ^ 2)) * ∑ j, n j * x j := by
            rw [Finset.mul_sum]; apply Finset.sum_congr rfl; intros; ring
      _ = 0 := by rw [hnx, mul_zero]
  rw [hlin, sub_zero]
  simp

theorem orthogonal_det_eq_one_or_neg_one (Q : OrthogonalMatrices 3) :
    Matrix.det (Q : Matrix (Fin 3) (Fin 3) ℝ) = 1 ∨
      Matrix.det (Q : Matrix (Fin 3) (Fin 3) ℝ) = -1 := by
  have h := congrArg Matrix.det ((Matrix.mem_orthogonalGroup_iff' (Fin 3) ℝ).mp Q.property)
  rw [Matrix.det_mul, Matrix.det_transpose, Matrix.det_one] at h
  have hz : (Matrix.det (Q : Matrix (Fin 3) (Fin 3) ℝ) - 1) *
      (Matrix.det (Q : Matrix (Fin 3) (Fin 3) ℝ) + 1) = 0 := by nlinarith
  rcases mul_eq_zero.mp hz with h1 | h1
  · left; linarith
  · right; linarith

/-- Every orthogonal transformation agrees on any prescribed pair with a genuine
orientation-preserving rotation. In particular reflections are not an input. -/
theorem specialOrthogonal_agrees_on_pair (Q : OrthogonalMatrices 3) (x y : Fin 3 → ℝ) :
    ∃ R : SpecialOrthogonalMatrices 3,
      (R : Matrix (Fin 3) (Fin 3) ℝ) *ᵥ x = (Q : Matrix (Fin 3) (Fin 3) ℝ) *ᵥ x ∧
      (R : Matrix (Fin 3) (Fin 3) ℝ) *ᵥ y = (Q : Matrix (Fin 3) (Fin 3) ℝ) *ᵥ y := by
  rcases orthogonal_det_eq_one_or_neg_one Q with hQ | hQ
  · exact ⟨⟨Q, Matrix.mem_specialOrthogonalGroup_iff.mpr ⟨Q.property, hQ⟩⟩, rfl, rfl⟩
  · obtain ⟨n, hn, hnx, hny⟩ := exists_normal_to_pair x y
    let H := orthogonalOfColumns (pairReflectionMatrix n) (pairReflection_columns hn)
    let R : SpecialOrthogonalMatrices 3 :=
      ⟨(Q * H : OrthogonalMatrices 3), Matrix.mem_specialOrthogonalGroup_iff.mpr
        ⟨(Q * H).property, by
          change Matrix.det ((Q : Matrix (Fin 3) (Fin 3) ℝ) * pairReflectionMatrix n) = 1
          rw [Matrix.det_mul, hQ, pairReflection_det hn]; norm_num⟩⟩
    refine ⟨R, ?_, ?_⟩
    · change ((Q : Matrix (Fin 3) (Fin 3) ℝ) * pairReflectionMatrix n) *ᵥ x = _
      rw [← Matrix.mulVec_mulVec, pairReflection_fixes hnx]
    · change ((Q : Matrix (Fin 3) (Fin 3) ℝ) * pairReflectionMatrix n) *ᵥ y = _
      rw [← Matrix.mulVec_mulVec, pairReflection_fixes hny]

end BryantVerification.GlobalRadialChart
