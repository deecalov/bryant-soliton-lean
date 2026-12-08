import BryantVerification.CartesianGlobal
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas

/-! # The standard infinitesimal rotation orbits have dimension N-1 -/

namespace BryantVerification
namespace GlobalRadialChart

open CartesianChart Finset Module

variable {N : ℕ}

theorem sq_add_vectors (v w : Fin N → ℝ) :
    CartesianChart.sq (v + w) = CartesianChart.sq v + 2 * (∑ i, v i * w i) + CartesianChart.sq w := by
  unfold CartesianChart.sq
  simp only [Pi.add_apply]
  have ht (i : Fin N) : (v i + w i) * (v i + w i) =
      v i * v i + 2 * (v i * w i) + w i * w i := by ring
  simp_rw [ht]
  rw [Finset.sum_add_distrib, Finset.sum_add_distrib, ← Finset.mul_sum]

theorem orthogonal_dot_product {Q : Matrix (Fin N) (Fin N) ℝ}
    (hQ : ∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) (v w : Fin N → ℝ) :
    (∑ i, orthoMap Q v i * orthoMap Q w i) = ∑ i, v i * w i := by
  have hadd : orthoMap Q (v + w) = orthoMap Q v + orthoMap Q w := by
    funext i
    simp [orthoMap, mul_add, Finset.sum_add_distrib]
  have h := ortho_sq hQ (v + w)
  rw [hadd, sq_add_vectors, sq_add_vectors, ortho_sq hQ v, ortho_sq hQ w] at h
  linarith

/-- The skew part of a matrix acts on an initial tangent vector. -/
noncomputable def rotationTangent (x : Fin N → ℝ) :
    Matrix (Fin N) (Fin N) ℝ →ₗ[ℝ] (Fin N → ℝ) where
  toFun K i := ∑ j, (K i j - K j i) * x j
  map_add' K L := by
    funext i
    simp only [Matrix.add_apply, Pi.add_apply]
    simp_rw [show ∀ a b c d t : ℝ, (a + b - (c + d)) * t = (a - c) * t + (b - d) * t by intros; ring]
    exact Finset.sum_add_distrib
  map_smul' a K := by
    funext i
    simp only [Matrix.smul_apply, Pi.smul_apply, smul_eq_mul, RingHom.id_apply]
    simp_rw [show ∀ b c t : ℝ, (a * b - a * c) * t = a * ((b - c) * t) by intros; ring]
    exact (Finset.mul_sum _ _ _).symm

theorem rotationTangent_orthogonal (x : Fin N → ℝ) (K : Matrix (Fin N) (Fin N) ℝ) :
    (∑ i, x i * rotationTangent x K i) = 0 := by
  have heq : (∑ i, ∑ j, x i * K i j * x j) = ∑ i, ∑ j, x i * K j i * x j := by
    rw [Finset.sum_comm]
    apply Finset.sum_congr rfl
    intro i _
    apply Finset.sum_congr rfl
    intro j _
    ring
  calc
    (∑ i, x i * rotationTangent x K i) =
        (∑ i, ∑ j, x i * K i j * x j) - ∑ i, ∑ j, x i * K j i * x j := by
      change (∑ i, x i * (∑ j, (K i j - K j i) * x j)) = _
      rw [← Finset.sum_sub_distrib]
      apply Finset.sum_congr rfl
      intro i _
      rw [← Finset.sum_sub_distrib, Finset.mul_sum]
      apply Finset.sum_congr rfl
      intro j _
      ring
    _ = 0 := sub_eq_zero.mpr heq

theorem angular_mem_rotation_range {x : Fin N → ℝ} (hx : x ≠ 0)
    (w : Fin N → ℝ) (hw : (∑ i, x i * w i) = 0) : w ∈ (rotationTangent x).range := by
  have hs : CartesianChart.sq x ≠ 0 := by
    intro h
    apply hx
    funext i
    exact sq_eq_zero' h i
  refine ⟨fun i j => w i * x j / CartesianChart.sq x, ?_⟩
  funext i
  change (∑ j, (w i * x j / CartesianChart.sq x - w j * x i / CartesianChart.sq x) * x j) = w i
  have ht (j : Fin N) :
      (w i * x j / CartesianChart.sq x - w j * x i / CartesianChart.sq x) * x j =
        w i / CartesianChart.sq x * (x j * x j) -
          x i / CartesianChart.sq x * (x j * w j) := by ring
  simp_rw [ht]
  rw [Finset.sum_sub_distrib, ← Finset.mul_sum, ← Finset.mul_sum, hw, mul_zero, sub_zero]
  change w i / CartesianChart.sq x * CartesianChart.sq x = w i
  exact div_mul_cancel₀ _ hs

noncomputable def radialCovector (x : Fin N → ℝ) : (Fin N → ℝ) →ₗ[ℝ] ℝ where
  toFun w := ∑ i, x i * w i
  map_add' a b := by simp only [Pi.add_apply, mul_add, Finset.sum_add_distrib]
  map_smul' a w := by
    simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply]
    simp_rw [show ∀ i : Fin N, x i * (a * w i) = a * (x i * w i) by intro i; ring]
    exact (Finset.mul_sum _ _ _).symm

theorem rotation_range_eq_radial_ker {x : Fin N → ℝ} (hx : x ≠ 0) :
    (rotationTangent x).range = (radialCovector x).ker := by
  ext w
  constructor
  · rintro ⟨K, rfl⟩
    exact rotationTangent_orthogonal x K
  · exact angular_mem_rotation_range hx w

theorem radialCovector_surjective {x : Fin N → ℝ} (hx : x ≠ 0) :
    Function.Surjective (radialCovector x) := by
  have hs : CartesianChart.sq x ≠ 0 := by
    intro h
    apply hx
    funext i
    exact sq_eq_zero' h i
  intro r
  refine ⟨(r / CartesianChart.sq x) • x, ?_⟩
  change (∑ i, x i * ((r / CartesianChart.sq x) * x i)) = r
  simp_rw [show ∀ i, x i * ((r / CartesianChart.sq x) * x i) =
    (r / CartesianChart.sq x) * (x i * x i) by intro i; ring]
  rw [← Finset.mul_sum]
  exact div_mul_cancel₀ _ hs

theorem rotationTangent_rank {x : Fin N → ℝ} (hx : x ≠ 0) :
    finrank ℝ (rotationTangent x).range = N - 1 := by
  rw [rotation_range_eq_radial_ker hx]
  have h := (radialCovector x).finrank_range_add_finrank_ker
  rw [LinearMap.range_eq_top.mpr (radialCovector_surjective hx), finrank_top,
    finrank_self, Module.finrank_pi_fintype] at h
  simp at h
  omega

end GlobalRadialChart
end BryantVerification
