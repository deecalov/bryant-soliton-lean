import BryantVerification.CartesianChart

/-!
# The Cartesian chart is a metric, not just a symmetric tensor

The soliton equation is an equation on a symmetric `2`-tensor; calling its
solution a *metric* needs positive definiteness.  For the global Cartesian
chart it follows from the two facts the reconstruction exports anyway:
`A > 0` and the arclength normalisation `A + |x|²·B = 1`.

The quadratic form is `A·|v|² + B·⟨x,v⟩²`, so the two eigenvalues are `A`
(tangential, multiplicity `N−1`) and `A + |x|²B = 1` (radial).  The proof
below avoids diagonalising: when `B ≥ 0` the second term only helps, and when
`B < 0` the Cauchy–Schwarz bound `⟨x,v⟩² ≤ |x|²|v|²` turns the form into
`(A + |x|²B)·|v|² = |v|²`.
-/

namespace BryantVerification
namespace CartesianChart

open Finset

variable {N : ℕ}

/-- The quadratic form of the Cartesian metric. -/
lemma gCart_quadratic (A B : ℝ → ℝ) (x v : Fin N → ℝ) :
    ∑ i, ∑ j, gCart A B x i j * v i * v j
      = A (sq x) * sq v + B (sq x) * (∑ i, x i * v i) ^ 2 := by
  have hinner : ∀ i : Fin N, ∑ j, gCart A B x i j * v i * v j
      = A (sq x) * (v i * v i)
        + (B (sq x) * (x i * v i)) * ∑ j, x j * v j := by
    intro i
    have hstep : ∀ j : Fin N, gCart A B x i j * v i * v j
        = (A (sq x) * v i) * (if i = j then v j else 0)
          + (B (sq x) * (x i * v i)) * (x j * v j) := by
      intro j
      unfold gCart
      by_cases hij : i = j
      · subst hij
        simp
        ring
      · simp [hij]
        ring
    rw [Finset.sum_congr rfl (fun j _ => hstep j), Finset.sum_add_distrib,
      ← Finset.mul_sum, ← Finset.mul_sum, Finset.sum_ite_eq]
    simp
    ring
  have e1 : ∑ _i : Fin N, (A (sq x) * (v _i * v _i)) = A (sq x) * sq v := by
    rw [← Finset.mul_sum]
    rfl
  have e2 : ∑ i : Fin N, ((B (sq x) * (x i * v i)) * ∑ j, x j * v j)
      = B (sq x) * (∑ i, x i * v i) ^ 2 := by
    rw [← Finset.sum_mul, ← Finset.mul_sum]
    ring
  rw [Finset.sum_congr rfl (fun i _ => hinner i), Finset.sum_add_distrib, e1, e2]

lemma sq_nonneg' (v : Fin N → ℝ) : 0 ≤ sq v := by
  unfold sq
  exact Finset.sum_nonneg fun i _ => mul_self_nonneg (v i)

lemma sq_pos_of_ne_zero {v : Fin N → ℝ} (hv : v ≠ 0) : 0 < sq v := by
  obtain ⟨i, hi⟩ : ∃ i, v i ≠ 0 := by
    by_contra hcon
    exact hv (funext fun i => not_not.mp fun hne => hcon ⟨i, hne⟩)
  unfold sq
  refine Finset.sum_pos' (fun j _ => mul_self_nonneg (v j)) ⟨i, Finset.mem_univ i, ?_⟩
  exact mul_self_pos.mpr hi

/-- Cauchy–Schwarz in the coordinate form used here. -/
lemma inner_sq_le (x v : Fin N → ℝ) : (∑ i, x i * v i) ^ 2 ≤ sq x * sq v := by
  have h := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ x v
  unfold sq
  calc (∑ i, x i * v i) ^ 2 ≤ (∑ i, x i ^ 2) * ∑ i, v i ^ 2 := h
    _ = (∑ i, x i * x i) * ∑ i, v i * v i := by
        simp only [pow_two]

/-- **The Cartesian chart is positive definite.**  Only `A > 0` and the
arclength normalisation are needed. -/
theorem gCart_posdef {A B : ℝ → ℝ} (hApos : ∀ s, 0 < A s)
    (hnorm : ∀ s, A s + s * B s = 1) (x v : Fin N → ℝ) (hv : v ≠ 0) :
    0 < ∑ i, ∑ j, gCart A B x i j * v i * v j := by
  have hsqv : 0 < sq v := sq_pos_of_ne_zero hv
  have hA : 0 < A (sq x) := hApos _
  rw [gCart_quadratic]
  rcases le_or_gt 0 (B (sq x)) with hB | hB
  · have : 0 ≤ B (sq x) * (∑ i, x i * v i) ^ 2 := mul_nonneg hB (sq_nonneg _)
    nlinarith [mul_pos hA hsqv]
  · have hcs := inner_sq_le x v
    have hkey : B (sq x) * (sq x * sq v) ≤ B (sq x) * (∑ i, x i * v i) ^ 2 :=
      mul_le_mul_of_nonpos_left hcs hB.le
    have hnorm' : A (sq x) + sq x * B (sq x) = 1 := hnorm _
    nlinarith [hsqv, hkey, hnorm']

end CartesianChart
end BryantVerification
