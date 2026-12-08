import BryantVerification.TipRegularization

/-!
# Convergent Taylor solution through the Bryant tip

After scaling `u(ξ) = a q(a ξ)`, the regularized equation for `q` is

`2 z (1 + z q) q'' + (n+2) q' + 2 z q q' - (n-1) q² - z² (q')² = 0`,

with `q(0)=1`.  This file constructs its Taylor coefficients recursively.
-/

namespace BryantVerification

set_option maxHeartbeats 400000

/-- Coefficient of the nonlinear right-hand side at order `k`. -/
noncomputable def tipSeriesNumerator (n : ℝ) (c : ℕ → ℝ) (k : ℕ) : ℝ :=
  (n - 1) * (∑ i ∈ Finset.range (k + 1), c i * c (k - i)) -
    2 * (∑ i ∈ Finset.range k, c i * (k - i : ℕ) * c (k - i)) -
    2 * (∑ i ∈ Finset.range (k - 1),
      c i * (k - i : ℕ) * (k - i - 1 : ℕ) * c (k - i)) +
    (∑ i ∈ Finset.range (k - 1),
      (i + 1 : ℕ) * c (i + 1) * (k - i - 1 : ℕ) * c (k - i - 1))

/-- Denominator of the linear coefficient at order `k`. -/
def tipSeriesDenominator (n : ℝ) (k : ℕ) : ℝ :=
  (k + 1 : ℕ) * (2 * k + n + 2)

/-- Universal Taylor coefficients after scaling the prescribed slope out of
the independent variable. -/
noncomputable def tipSeriesCoeff (n : ℝ) : ℕ → ℝ
  | 0 => 1
  | k + 1 =>
      let previous : ℕ → ℝ := fun i =>
        if _hi : i < k + 1 then tipSeriesCoeff n i else 0
      tipSeriesNumerator n previous k / tipSeriesDenominator n k
termination_by k => k
decreasing_by omega

/-- A convenient summable majorant. -/
noncomputable def tipSeriesMajorant (k : ℕ) : ℝ :=
  2 * (32 : ℝ) ^ k / ((k + 1 : ℕ) * (k + 2 : ℕ))

/-- The elementary telescoping estimate used for all convolution bounds. -/
theorem sum_one_div_consecutive_le_one (m : ℕ) :
    (∑ i ∈ Finset.range m,
      (1 : ℝ) / ((i + 1 : ℕ) * (i + 2 : ℕ))) ≤ 1 := by
  have htel : ∀ m : ℕ,
      (∑ i ∈ Finset.range m,
        (1 : ℝ) / ((i + 1 : ℕ) * (i + 2 : ℕ))) =
        1 - 1 / (m + 1 : ℕ) := by
    intro j
    induction j with
    | zero => norm_num
    | succ j ih =>
        rw [Finset.sum_range_succ, ih]
        field_simp
        push_cast
        ring
  rw [htel]
  have : 0 ≤ (1 : ℝ) / (m + 1 : ℕ) := by positivity
  linarith

/-- The convolution of the two first-derivative weights stays uniformly
bounded. -/
theorem sum_derivative_weights_le_half (k : ℕ) :
    (∑ i ∈ Finset.range (k - 1),
      (1 : ℝ) / ((i + 2 : ℕ) * (k - i : ℕ))) ≤ 1 / 2 := by
  by_cases hk : k < 2
  · interval_cases k <;> norm_num
  · have hk2 : 2 ≤ k := by omega
    calc
      (∑ i ∈ Finset.range (k - 1),
          (1 : ℝ) / ((i + 2 : ℕ) * (k - i : ℕ)))
          ≤ ∑ _i ∈ Finset.range (k - 1), (1 : ℝ) / (2 * k) := by
            apply Finset.sum_le_sum
            intro i hi
            have hi' : i < k - 1 := by simpa [Finset.mem_range] using hi
            have hsub : i ≤ k := by omega
            have hi2 : i + 2 ≤ k := by omega
            have hi2R : (i : ℝ) + 2 ≤ k := by exact_mod_cast hi2
            have hnonneg : 0 ≤ (i : ℝ) * ((k : ℝ) - i - 2) := by
              apply mul_nonneg (by positivity)
              linarith
            have hprodReal : (2 : ℝ) * k ≤
                (i + 2 : ℕ) * (k - i : ℕ) := by
              norm_num [Nat.cast_sub hsub]
              nlinarith
            apply one_div_le_one_div_of_le
            · positivity
            · exact hprodReal
      _ = (k - 1 : ℕ) * ((1 : ℝ) / (2 * k)) := by simp
      _ ≤ 1 / 2 := by
        rw [div_eq_mul_inv, ← mul_assoc]
        have hkpos : (0 : ℝ) < k := by positivity
        field_simp
        exact_mod_cast Nat.sub_le k 1

theorem tipSeriesMajorant_nonneg (k : ℕ) : 0 ≤ tipSeriesMajorant k := by
  unfold tipSeriesMajorant
  positivity

theorem tipSeriesMajorant_le_pow (k : ℕ) :
    tipSeriesMajorant k ≤ (32 : ℝ) ^ k := by
  unfold tipSeriesMajorant
  have hden : (0 : ℝ) < (k + 1 : ℕ) * (k + 2 : ℕ) := by positivity
  apply (div_le_iff₀ hden).2
  have hpow : 0 ≤ (32 : ℝ) ^ k := by positivity
  have hden2 : (2 : ℝ) ≤ (k + 1 : ℕ) * (k + 2 : ℕ) := by
    push_cast
    nlinarith [sq_nonneg (k : ℝ)]
  nlinarith

theorem nat_mul_tipSeriesMajorant_le_pow (k : ℕ) :
    (k : ℝ) * tipSeriesMajorant k ≤ (32 : ℝ) ^ k := by
  unfold tipSeriesMajorant
  have hden : (0 : ℝ) < (k + 1 : ℕ) * (k + 2 : ℕ) := by positivity
  rw [show (k : ℝ) * (2 * 32 ^ k / ((k + 1 : ℕ) * (k + 2 : ℕ))) =
    ((k : ℝ) * (2 * 32 ^ k)) / ((k + 1 : ℕ) * (k + 2 : ℕ)) by ring]
  apply (div_le_iff₀ hden).2
  have hpow : 0 ≤ (32 : ℝ) ^ k := by positivity
  have hpoly : (2 : ℝ) * k ≤ (k + 1 : ℕ) * (k + 2 : ℕ) := by
    push_cast
    nlinarith [sq_nonneg (k : ℝ)]
  nlinarith

theorem nat_mul_pred_mul_tipSeriesMajorant_le (k : ℕ) :
    (k : ℝ) * (k - 1 : ℕ) * tipSeriesMajorant k ≤
      2 * (32 : ℝ) ^ k := by
  unfold tipSeriesMajorant
  have hden : (0 : ℝ) < (k + 1 : ℕ) * (k + 2 : ℕ) := by positivity
  rw [show (k : ℝ) * (k - 1 : ℕ) *
      (2 * 32 ^ k / ((k + 1 : ℕ) * (k + 2 : ℕ))) =
    ((k : ℝ) * (k - 1 : ℕ) * (2 * 32 ^ k)) /
      ((k + 1 : ℕ) * (k + 2 : ℕ)) by ring]
  apply (div_le_iff₀ hden).2
  have hpow : 0 ≤ (32 : ℝ) ^ k := by positivity
  have hpred : (k - 1 : ℕ) ≤ k := Nat.sub_le k 1
  have hpoly : (k : ℝ) * (k - 1 : ℕ) ≤
      (k + 1 : ℕ) * (k + 2 : ℕ) := by
    exact_mod_cast (Nat.mul_le_mul (le_refl k) hpred |>.trans
      (Nat.mul_le_mul (by omega) (by omega)))
  nlinarith

theorem nat_mul_tipSeriesMajorant_le_refined (k : ℕ) :
    (k : ℝ) * tipSeriesMajorant k ≤
      2 * (32 : ℝ) ^ k / (k + 1 : ℕ) := by
  unfold tipSeriesMajorant
  have h1 : (0 : ℝ) < (k + 1 : ℕ) := by positivity
  have h2 : (0 : ℝ) < (k + 2 : ℕ) := by positivity
  field_simp
  have hpow : 0 ≤ (32 : ℝ) ^ k := by positivity
  push_cast
  nlinarith

theorem tipSeriesMajorant_mul_pow_sub {i k : ℕ} (hi : i ≤ k) :
    tipSeriesMajorant i * (32 : ℝ) ^ (k - i) =
      2 * (32 : ℝ) ^ k / ((i + 1 : ℕ) * (i + 2 : ℕ)) := by
  unfold tipSeriesMajorant
  rw [div_mul_eq_mul_div]
  congr 1
  rw [show 2 * (32 : ℝ) ^ i * 32 ^ (k - i) =
      2 * (32 ^ i * 32 ^ (k - i)) by ring,
    ← pow_add, Nat.add_sub_of_le hi]

theorem tip_convolution_zero_bound {c : ℕ → ℝ} {k : ℕ}
    (hc : ∀ i, i ≤ k → |c i| ≤ tipSeriesMajorant i) :
    |∑ i ∈ Finset.range (k + 1), c i * c (k - i)| ≤
      2 * (32 : ℝ) ^ k := by
  calc
    |∑ i ∈ Finset.range (k + 1), c i * c (k - i)|
        ≤ ∑ i ∈ Finset.range (k + 1), |c i * c (k - i)| :=
          Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ i ∈ Finset.range (k + 1),
        2 * (32 : ℝ) ^ k / ((i + 1 : ℕ) * (i + 2 : ℕ)) := by
      apply Finset.sum_le_sum
      intro i hi
      have hik : i ≤ k := by simpa [Finset.mem_range] using hi
      calc
        |c i * c (k - i)| = |c i| * |c (k - i)| := abs_mul _ _
        _ ≤ tipSeriesMajorant i * tipSeriesMajorant (k - i) := by
          exact mul_le_mul (hc i hik) (hc (k - i) (Nat.sub_le k i))
            (abs_nonneg _) (tipSeriesMajorant_nonneg i)
        _ ≤ tipSeriesMajorant i * (32 : ℝ) ^ (k - i) := by
          exact mul_le_mul_of_nonneg_left (tipSeriesMajorant_le_pow (k - i))
            (tipSeriesMajorant_nonneg i)
        _ = 2 * (32 : ℝ) ^ k /
            ((i + 1 : ℕ) * (i + 2 : ℕ)) :=
          tipSeriesMajorant_mul_pow_sub hik
    _ = 2 * (32 : ℝ) ^ k *
        (∑ i ∈ Finset.range (k + 1),
          (1 : ℝ) / ((i + 1 : ℕ) * (i + 2 : ℕ))) := by
      rw [Finset.mul_sum]
      apply Finset.sum_congr rfl
      intro i _
      ring
    _ ≤ 2 * (32 : ℝ) ^ k := by
      have hnonneg : 0 ≤ 2 * (32 : ℝ) ^ k := by positivity
      nlinarith [sum_one_div_consecutive_le_one (k + 1)]

theorem tip_convolution_first_bound {c : ℕ → ℝ} {k : ℕ}
    (hc : ∀ i, i ≤ k → |c i| ≤ tipSeriesMajorant i) :
    |∑ i ∈ Finset.range k, c i * (k - i : ℕ) * c (k - i)| ≤
      2 * (32 : ℝ) ^ k := by
  calc
    |∑ i ∈ Finset.range k, c i * (k - i : ℕ) * c (k - i)|
        ≤ ∑ i ∈ Finset.range k,
          |c i * (k - i : ℕ) * c (k - i)| :=
            Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ i ∈ Finset.range k,
        2 * (32 : ℝ) ^ k / ((i + 1 : ℕ) * (i + 2 : ℕ)) := by
      apply Finset.sum_le_sum
      intro i hi
      have hik : i ≤ k := by
        have : i < k := by simpa [Finset.mem_range] using hi
        omega
      have hjk : k - i ≤ k := Nat.sub_le k i
      have hj : ((k - i : ℕ) : ℝ) * |c (k - i)| ≤
          (32 : ℝ) ^ (k - i) :=
        calc
          ((k - i : ℕ) : ℝ) * |c (k - i)|
              ≤ ((k - i : ℕ) : ℝ) * tipSeriesMajorant (k - i) := by
                exact mul_le_mul_of_nonneg_left (hc (k - i) hjk) (by positivity)
          _ ≤ (32 : ℝ) ^ (k - i) :=
            nat_mul_tipSeriesMajorant_le_pow (k - i)
      calc
        |c i * (k - i : ℕ) * c (k - i)| =
            |c i| * (((k - i : ℕ) : ℝ) * |c (k - i)|) := by
              have habs : |(((k - i : ℕ) : ℝ))| = (k - i : ℕ) :=
                abs_of_nonneg (by positivity)
              rw [abs_mul, abs_mul, habs]
              ring
        _ ≤ tipSeriesMajorant i * (32 : ℝ) ^ (k - i) := by
          exact mul_le_mul (hc i hik) hj (by positivity)
            (tipSeriesMajorant_nonneg i)
        _ = 2 * (32 : ℝ) ^ k /
            ((i + 1 : ℕ) * (i + 2 : ℕ)) :=
          tipSeriesMajorant_mul_pow_sub hik
    _ = 2 * (32 : ℝ) ^ k *
        (∑ i ∈ Finset.range k,
          (1 : ℝ) / ((i + 1 : ℕ) * (i + 2 : ℕ))) := by
      rw [Finset.mul_sum]
      apply Finset.sum_congr rfl
      intro i _
      ring
    _ ≤ 2 * (32 : ℝ) ^ k := by
      have hnonneg : 0 ≤ 2 * (32 : ℝ) ^ k := by positivity
      nlinarith [sum_one_div_consecutive_le_one k]

theorem tip_convolution_second_bound {c : ℕ → ℝ} {k : ℕ}
    (hc : ∀ i, i ≤ k → |c i| ≤ tipSeriesMajorant i) :
    |∑ i ∈ Finset.range (k - 1),
        c i * (k - i : ℕ) * (k - i - 1 : ℕ) * c (k - i)| ≤
      4 * (32 : ℝ) ^ k := by
  calc
    |∑ i ∈ Finset.range (k - 1),
        c i * (k - i : ℕ) * (k - i - 1 : ℕ) * c (k - i)|
        ≤ ∑ i ∈ Finset.range (k - 1),
          |c i * (k - i : ℕ) * (k - i - 1 : ℕ) * c (k - i)| :=
            Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ i ∈ Finset.range (k - 1),
        4 * (32 : ℝ) ^ k / ((i + 1 : ℕ) * (i + 2 : ℕ)) := by
      apply Finset.sum_le_sum
      intro i hi
      have hi' : i < k - 1 := by simpa [Finset.mem_range] using hi
      have hik : i ≤ k := by omega
      have hjk : k - i ≤ k := Nat.sub_le k i
      have hj : ((k - i : ℕ) : ℝ) * (k - i - 1 : ℕ) * |c (k - i)| ≤
          2 * (32 : ℝ) ^ (k - i) := calc
        ((k - i : ℕ) : ℝ) * (k - i - 1 : ℕ) * |c (k - i)|
            ≤ ((k - i : ℕ) : ℝ) * (k - i - 1 : ℕ) *
                tipSeriesMajorant (k - i) := by
              exact mul_le_mul_of_nonneg_left (hc (k - i) hjk) (by positivity)
        _ ≤ 2 * (32 : ℝ) ^ (k - i) :=
          nat_mul_pred_mul_tipSeriesMajorant_le (k - i)
      calc
        |c i * (k - i : ℕ) * (k - i - 1 : ℕ) * c (k - i)| =
            |c i| * (((k - i : ℕ) : ℝ) * (k - i - 1 : ℕ) *
              |c (k - i)|) := by
              have habs₁ : |(((k - i : ℕ) : ℝ))| = (k - i : ℕ) :=
                abs_of_nonneg (by positivity)
              have habs₂ : |(((k - i - 1 : ℕ) : ℝ))| = (k - i - 1 : ℕ) :=
                abs_of_nonneg (by positivity)
              rw [abs_mul, abs_mul, abs_mul, habs₁, habs₂]
              ring
        _ ≤ tipSeriesMajorant i * (2 * (32 : ℝ) ^ (k - i)) := by
          exact mul_le_mul (hc i hik) hj (by positivity)
            (tipSeriesMajorant_nonneg i)
        _ = 2 * (tipSeriesMajorant i * (32 : ℝ) ^ (k - i)) := by ring
        _ = 2 * (2 * (32 : ℝ) ^ k /
            ((i + 1 : ℕ) * (i + 2 : ℕ))) := by
          rw [tipSeriesMajorant_mul_pow_sub hik]
        _ = 4 * (32 : ℝ) ^ k /
            ((i + 1 : ℕ) * (i + 2 : ℕ)) := by ring
    _ = 4 * (32 : ℝ) ^ k *
        (∑ i ∈ Finset.range (k - 1),
          (1 : ℝ) / ((i + 1 : ℕ) * (i + 2 : ℕ))) := by
      rw [Finset.mul_sum]
      apply Finset.sum_congr rfl
      intro i _
      ring
    _ ≤ 4 * (32 : ℝ) ^ k := by
      have hnonneg : 0 ≤ 4 * (32 : ℝ) ^ k := by positivity
      nlinarith [sum_one_div_consecutive_le_one (k - 1)]

theorem tip_convolution_derivatives_bound {c : ℕ → ℝ} {k : ℕ}
    (hc : ∀ i, i ≤ k → |c i| ≤ tipSeriesMajorant i) :
    |∑ i ∈ Finset.range (k - 1),
        (i + 1 : ℕ) * c (i + 1) * (k - i - 1 : ℕ) * c (k - i - 1)| ≤
      2 * (32 : ℝ) ^ k := by
  calc
    |∑ i ∈ Finset.range (k - 1),
        (i + 1 : ℕ) * c (i + 1) * (k - i - 1 : ℕ) * c (k - i - 1)|
        ≤ ∑ i ∈ Finset.range (k - 1),
          |(i + 1 : ℕ) * c (i + 1) * (k - i - 1 : ℕ) *
            c (k - i - 1)| := Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ i ∈ Finset.range (k - 1),
        4 * (32 : ℝ) ^ k / ((i + 2 : ℕ) * (k - i : ℕ)) := by
      apply Finset.sum_le_sum
      intro i hi
      have hi' : i < k - 1 := by simpa [Finset.mem_range] using hi
      have hir : i + 1 ≤ k := by omega
      have his : k - i - 1 ≤ k := by omega
      have hr : ((i + 1 : ℕ) : ℝ) * |c (i + 1)| ≤
          2 * (32 : ℝ) ^ (i + 1) / (i + 2 : ℕ) := calc
        ((i + 1 : ℕ) : ℝ) * |c (i + 1)|
            ≤ ((i + 1 : ℕ) : ℝ) * tipSeriesMajorant (i + 1) := by
              exact mul_le_mul_of_nonneg_left (hc (i + 1) hir) (by positivity)
        _ ≤ 2 * (32 : ℝ) ^ (i + 1) / (i + 2 : ℕ) := by
          simpa only [Nat.add_assoc, Nat.add_left_comm, Nat.add_comm] using
            nat_mul_tipSeriesMajorant_le_refined (i + 1)
      have hs : ((k - i - 1 : ℕ) : ℝ) * |c (k - i - 1)| ≤
          2 * (32 : ℝ) ^ (k - i - 1) / (k - i : ℕ) := calc
        ((k - i - 1 : ℕ) : ℝ) * |c (k - i - 1)|
            ≤ ((k - i - 1 : ℕ) : ℝ) *
                tipSeriesMajorant (k - i - 1) := by
              exact mul_le_mul_of_nonneg_left (hc (k - i - 1) his) (by positivity)
        _ ≤ 2 * (32 : ℝ) ^ (k - i - 1) / (k - i : ℕ) := by
          have heq : k - i - 1 + 1 = k - i := by omega
          simpa only [heq] using
            nat_mul_tipSeriesMajorant_le_refined (k - i - 1)
      calc
        |(i + 1 : ℕ) * c (i + 1) * (k - i - 1 : ℕ) * c (k - i - 1)| =
            (((i + 1 : ℕ) : ℝ) * |c (i + 1)|) *
              (((k - i - 1 : ℕ) : ℝ) * |c (k - i - 1)|) := by
                have habs₁ : |(((i + 1 : ℕ) : ℝ))| = (i + 1 : ℕ) :=
                  abs_of_nonneg (by positivity)
                have habs₂ : |(((k - i - 1 : ℕ) : ℝ))| = (k - i - 1 : ℕ) :=
                  abs_of_nonneg (by positivity)
                rw [abs_mul, abs_mul, abs_mul, habs₁, habs₂]
                ring
        _ ≤ (2 * (32 : ℝ) ^ (i + 1) / (i + 2 : ℕ)) *
            (2 * (32 : ℝ) ^ (k - i - 1) / (k - i : ℕ)) := by
          exact mul_le_mul hr hs (by positivity) (by positivity)
        _ = 4 * (32 : ℝ) ^ k / ((i + 2 : ℕ) * (k - i : ℕ)) := by
          rw [show (2 * (32 : ℝ) ^ (i + 1) / (i + 2 : ℕ)) *
              (2 * 32 ^ (k - i - 1) / (k - i : ℕ)) =
              4 * (32 ^ (i + 1) * 32 ^ (k - i - 1)) /
                ((i + 2 : ℕ) * (k - i : ℕ)) by ring,
            ← pow_add, show (i + 1) + (k - i - 1) = k by omega]
    _ = 4 * (32 : ℝ) ^ k *
        (∑ i ∈ Finset.range (k - 1),
          (1 : ℝ) / ((i + 2 : ℕ) * (k - i : ℕ))) := by
      rw [Finset.mul_sum]
      apply Finset.sum_congr rfl
      intro i _
      ring
    _ ≤ 2 * (32 : ℝ) ^ k := by
      have hnonneg : 0 ≤ 4 * (32 : ℝ) ^ k := by positivity
      nlinarith [sum_derivative_weights_le_half k]

theorem tipSeriesNumerator_abs_le {n : ℝ} {c : ℕ → ℝ} {k : ℕ}
    (hn3 : 3 ≤ n) (hn6 : n ≤ 6)
    (hc : ∀ i, i ≤ k → |c i| ≤ tipSeriesMajorant i) :
    |tipSeriesNumerator n c k| ≤ 24 * (32 : ℝ) ^ k := by
  let s₀ := ∑ i ∈ Finset.range (k + 1), c i * c (k - i)
  let s₁ := ∑ i ∈ Finset.range k, c i * (k - i : ℕ) * c (k - i)
  let s₂ := ∑ i ∈ Finset.range (k - 1),
    c i * (k - i : ℕ) * (k - i - 1 : ℕ) * c (k - i)
  let s₃ := ∑ i ∈ Finset.range (k - 1),
    (i + 1 : ℕ) * c (i + 1) * (k - i - 1 : ℕ) * c (k - i - 1)
  have hs₀ : |s₀| ≤ 2 * (32 : ℝ) ^ k := tip_convolution_zero_bound hc
  have hs₁ : |s₁| ≤ 2 * (32 : ℝ) ^ k := tip_convolution_first_bound hc
  have hs₂ : |s₂| ≤ 4 * (32 : ℝ) ^ k := tip_convolution_second_bound hc
  have hs₃ : |s₃| ≤ 2 * (32 : ℝ) ^ k := tip_convolution_derivatives_bound hc
  have hn : |n - 1| ≤ 5 := by
    rw [abs_of_nonneg (by linarith)]
    linarith
  have htri : |(n - 1) * s₀ - 2 * s₁ - 2 * s₂ + s₃| ≤
      |(n - 1) * s₀| + |2 * s₁| + |2 * s₂| + |s₃| := by
    calc
      |(n - 1) * s₀ - 2 * s₁ - 2 * s₂ + s₃| =
          |(n - 1) * s₀ + (-(2 * s₁)) + (-(2 * s₂)) + s₃| := by
            rfl
      _ ≤ |(n - 1) * s₀ + (-(2 * s₁)) + (-(2 * s₂))| + |s₃| :=
        abs_add_le _ _
      _ ≤ (|(n - 1) * s₀ + (-(2 * s₁))| + |-(2 * s₂)|) + |s₃| := by
        gcongr
        exact abs_add_le _ _
      _ ≤ ((|(n - 1) * s₀| + |-(2 * s₁)|) + |-(2 * s₂)|) + |s₃| := by
        gcongr
        exact abs_add_le _ _
      _ = |(n - 1) * s₀| + |2 * s₁| + |2 * s₂| + |s₃| := by simp
  have hpow : 0 ≤ (32 : ℝ) ^ k := by positivity
  have hterm₀ : |n - 1| * |s₀| ≤ 10 * (32 : ℝ) ^ k := by
    have := mul_le_mul hn hs₀ (abs_nonneg s₀) (by norm_num : (0 : ℝ) ≤ 5)
    nlinarith
  rw [tipSeriesNumerator]
  change |(n - 1) * s₀ - 2 * s₁ - 2 * s₂ + s₃| ≤ _
  calc
    |(n - 1) * s₀ - 2 * s₁ - 2 * s₂ + s₃|
        ≤ |(n - 1) * s₀| + |2 * s₁| + |2 * s₂| + |s₃| := htri
    _ = |n - 1| * |s₀| + 2 * |s₁| + 2 * |s₂| + |s₃| := by norm_num [abs_mul]
    _ ≤ 24 * (32 : ℝ) ^ k := by nlinarith

theorem tip_majorant_step_closes {n : ℝ} (hn3 : 3 ≤ n) (k : ℕ) :
    24 * (32 : ℝ) ^ k / tipSeriesDenominator n k ≤
      tipSeriesMajorant (k + 1) := by
  unfold tipSeriesDenominator tipSeriesMajorant
  have hd₁ : (0 : ℝ) < (k + 1 : ℕ) * (2 * k + n + 2) := by positivity
  have hd₂ : (0 : ℝ) < (k + 2 : ℕ) * (k + 3 : ℕ) := by positivity
  rw [div_le_div_iff₀ hd₁ hd₂, pow_succ]
  have hpow : 0 ≤ (32 : ℝ) ^ k := by positivity
  push_cast
  have hpoly : 24 * ((k : ℝ) + 2) * (k + 3) ≤
      64 * (k + 1) * (2 * k + n + 2) := by
    nlinarith [sq_nonneg (k : ℝ)]
  have hmul := mul_le_mul_of_nonneg_right hpoly hpow
  nlinarith

@[simp] theorem tipSeriesCoeff_zero (n : ℝ) : tipSeriesCoeff n 0 = 1 := by
  rw [tipSeriesCoeff]

/-- The order-`k` numerator depends only on coefficients with index at most
`k`. -/
theorem tipSeriesNumerator_congr_prefix {n : ℝ} {c d : ℕ → ℝ} {k : ℕ}
    (h : ∀ i, i ≤ k → c i = d i) :
    tipSeriesNumerator n c k = tipSeriesNumerator n d k := by
  have h₁ : (∑ i ∈ Finset.range (k + 1), c i * c (k - i)) =
      ∑ i ∈ Finset.range (k + 1), d i * d (k - i) := by
    apply Finset.sum_congr rfl
    intro i hi
    have hik : i ≤ k := by simpa [Finset.mem_range] using hi
    rw [h i hik, h (k - i) (Nat.sub_le k i)]
  have h₂ : (∑ i ∈ Finset.range k, c i * (k - i : ℕ) * c (k - i)) =
      ∑ i ∈ Finset.range k, d i * (k - i : ℕ) * d (k - i) := by
    apply Finset.sum_congr rfl
    intro i hi
    have hik : i ≤ k := by
      have : i < k := by simpa [Finset.mem_range] using hi
      omega
    rw [h i hik, h (k - i) (Nat.sub_le k i)]
  have h₃ : (∑ i ∈ Finset.range (k - 1),
      c i * (k - i : ℕ) * (k - i - 1 : ℕ) * c (k - i)) =
      ∑ i ∈ Finset.range (k - 1),
        d i * (k - i : ℕ) * (k - i - 1 : ℕ) * d (k - i) := by
    apply Finset.sum_congr rfl
    intro i hi
    have hik : i ≤ k := by
      have : i < k - 1 := by simpa [Finset.mem_range] using hi
      omega
    rw [h i hik, h (k - i) (Nat.sub_le k i)]
  have h₄ : (∑ i ∈ Finset.range (k - 1),
      (i + 1 : ℕ) * c (i + 1) * (k - i - 1 : ℕ) * c (k - i - 1)) =
      ∑ i ∈ Finset.range (k - 1),
        (i + 1 : ℕ) * d (i + 1) * (k - i - 1 : ℕ) * d (k - i - 1) := by
    apply Finset.sum_congr rfl
    intro i hi
    have hi' : i < k - 1 := by simpa [Finset.mem_range] using hi
    rw [h (i + 1) (by omega), h (k - i - 1) (by omega)]
  unfold tipSeriesNumerator
  rw [h₁, h₂, h₃, h₄]

/-- Every index used by the recurrence is strictly earlier than `k+1`, so the
guarded structural definition reduces to the transparent coefficient formula. -/
theorem tipSeriesCoeff_succ (n : ℝ) (k : ℕ) :
    tipSeriesCoeff n (k + 1) =
      tipSeriesNumerator n (tipSeriesCoeff n) k / tipSeriesDenominator n k := by
  rw [tipSeriesCoeff]
  congr 1
  apply tipSeriesNumerator_congr_prefix
  intro i hi
  simp [Nat.lt_succ_iff.mpr hi]

/-- The first universal coefficient is the already-proved compatibility
coefficient with normalized constant term `1`. -/
theorem tipSeriesCoeff_one (n : ℝ) :
    tipSeriesCoeff n 1 = (n - 1) / (n + 2) := by
  rw [tipSeriesCoeff_succ]
  norm_num [tipSeriesNumerator, tipSeriesDenominator]

/-- The coefficient of the universal differential-equation residual.  The
recursive definition was chosen precisely so that every such coefficient is
zero. -/
noncomputable def tipSeriesResidualCoeff (n : ℝ) (k : ℕ) : ℝ :=
  tipSeriesDenominator n k * tipSeriesCoeff n (k + 1) -
    tipSeriesNumerator n (tipSeriesCoeff n) k

theorem tipSeriesResidualCoeff_eq_zero {n : ℝ} (hn3 : 3 ≤ n) (k : ℕ) :
    tipSeriesResidualCoeff n k = 0 := by
  have hden : tipSeriesDenominator n k ≠ 0 := by
    unfold tipSeriesDenominator
    positivity
  rw [tipSeriesResidualCoeff, tipSeriesCoeff_succ]
  field_simp
  ring

/-- The recursively constructed universal coefficients have a uniform
exponential majorant for every geometric dimension `3 ≤ n ≤ 6`. -/
theorem tipSeriesCoeff_le_majorant {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    ∀ k, |tipSeriesCoeff n k| ≤ tipSeriesMajorant k := by
  intro k
  induction k using Nat.strong_induction_on with
  | h k ih =>
      cases k with
      | zero => norm_num [tipSeriesCoeff_zero, tipSeriesMajorant]
      | succ k =>
          rw [tipSeriesCoeff_succ, abs_div]
          have hc : ∀ i, i ≤ k → |tipSeriesCoeff n i| ≤ tipSeriesMajorant i := by
            intro i hi
            exact ih i (by omega)
          have hnum := tipSeriesNumerator_abs_le hn3 hn6 hc
          have hden : 0 < tipSeriesDenominator n k := by
            unfold tipSeriesDenominator
            positivity
          rw [abs_of_pos hden]
          exact (div_le_div_of_nonneg_right hnum hden.le).trans
            (tip_majorant_step_closes hn3 k)

/-- The formal multilinear series associated with the recursively constructed
scalar coefficients. -/
noncomputable def tipFormalSeries (n : ℝ) : FormalMultilinearSeries ℝ ℝ ℝ :=
  FormalMultilinearSeries.ofScalars ℝ (tipSeriesCoeff n)

/-- Explicit positive radius used below. -/
noncomputable def tipGuaranteedRadius : NNReal := ⟨1 / 32, by norm_num⟩

/-- The majorant gives a kernel-checked lower bound `1/32` for the convergence
radius of the universal scaled series. -/
theorem tipFormalSeries_radius {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    (tipGuaranteedRadius : ENNReal) ≤ (tipFormalSeries n).radius := by
  apply FormalMultilinearSeries.le_radius_of_bound (tipFormalSeries n) 1
  intro k
  rw [tipFormalSeries, FormalMultilinearSeries.ofScalars_norm]
  change |tipSeriesCoeff n k| * ((1 / 32 : ℝ) ^ k) ≤ 1
  calc
    |tipSeriesCoeff n k| * ((1 / 32 : ℝ) ^ k)
        ≤ (32 : ℝ) ^ k * (1 / 32 : ℝ) ^ k := by
          gcongr
          exact (tipSeriesCoeff_le_majorant hn3 hn6 k).trans
            (tipSeriesMajorant_le_pow k)
    _ = 1 := by rw [← mul_pow]; norm_num

/-- The universal analytic function `q(z)=Σ cₖzᵏ`. -/
noncomputable def tipUniversalSolution (n : ℝ) : ℝ → ℝ :=
  (tipFormalSeries n).sum

theorem tipUniversalSolution_hasFPowerSeries {n : ℝ}
    (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    HasFPowerSeriesOnBall (tipUniversalSolution n) (tipFormalSeries n) 0
      (tipFormalSeries n).radius := by
  apply FormalMultilinearSeries.hasFPowerSeriesOnBall
  have hrpos : (0 : ENNReal) < (tipGuaranteedRadius : ENNReal) := by
    apply ENNReal.coe_pos.mpr
    change (0 : ℝ) < 1 / 32
    norm_num
  exact lt_of_lt_of_le hrpos (tipFormalSeries_radius hn3 hn6)

theorem tipUniversalSolution_analyticAt {n : ℝ}
    (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    AnalyticAt ℝ (tipUniversalSolution n) 0 :=
  (tipUniversalSolution_hasFPowerSeries hn3 hn6).analyticAt

theorem tipUniversalSolution_zero (n : ℝ) : tipUniversalSolution n 0 = 1 := by
  change FormalMultilinearSeries.ofScalarsSum (tipSeriesCoeff n) 0 = 1
  simp

/-- The ordinary scalar terms of `q`, `q'`, and `q''`. -/
noncomputable def tipSeriesTerm (n z : ℝ) (k : ℕ) : ℝ :=
  tipSeriesCoeff n k * z ^ k

noncomputable def tipSeriesD1Term (n z : ℝ) (k : ℕ) : ℝ :=
  (k + 1 : ℕ) * tipSeriesCoeff n (k + 1) * z ^ k

noncomputable def tipSeriesD2Term (n z : ℝ) (k : ℕ) : ℝ :=
  (k + 2 : ℕ) * (k + 1 : ℕ) * tipSeriesCoeff n (k + 2) * z ^ k

noncomputable def tipUniversalD1 (n z : ℝ) : ℝ := ∑' k, tipSeriesD1Term n z k
noncomputable def tipUniversalD2 (n z : ℝ) : ℝ := ∑' k, tipSeriesD2Term n z k

theorem tipSeriesTerm_summable {n z : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6)
    (hz : |z| < 1 / 32) : Summable (tipSeriesTerm n z) := by
  have hratio : ‖(32 : ℝ) * |z|‖ < 1 := by
    rw [Real.norm_eq_abs, abs_mul, abs_of_nonneg (by norm_num : (0 : ℝ) ≤ 32),
      abs_abs]
    nlinarith
  have hgeom : Summable (fun k : ℕ => ((32 : ℝ) * |z|) ^ k) :=
    summable_geometric_of_norm_lt_one hratio
  apply Summable.of_norm_bounded hgeom
  intro k
  rw [tipSeriesTerm, Real.norm_eq_abs, abs_mul, abs_pow]
  calc
    |tipSeriesCoeff n k| * |z| ^ k ≤ (32 : ℝ) ^ k * |z| ^ k := by
      gcongr
      exact (tipSeriesCoeff_le_majorant hn3 hn6 k).trans
        (tipSeriesMajorant_le_pow k)
    _ = ((32 : ℝ) * |z|) ^ k := by rw [mul_pow]

theorem tipSeriesD1Term_summable {n z : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6)
    (hz : |z| < 1 / 32) : Summable (tipSeriesD1Term n z) := by
  have hratio : ‖(32 : ℝ) * |z|‖ < 1 := by
    rw [Real.norm_eq_abs, abs_mul, abs_of_nonneg (by norm_num : (0 : ℝ) ≤ 32),
      abs_abs]
    nlinarith
  have hgeom : Summable (fun k : ℕ => (32 : ℝ) * ((32 : ℝ) * |z|) ^ k) :=
    (summable_geometric_of_norm_lt_one hratio).mul_left 32
  apply Summable.of_norm_bounded hgeom
  intro k
  have hcoef : ((k + 1 : ℕ) : ℝ) * |tipSeriesCoeff n (k + 1)| ≤
      (32 : ℝ) ^ (k + 1) := calc
    ((k + 1 : ℕ) : ℝ) * |tipSeriesCoeff n (k + 1)|
        ≤ ((k + 1 : ℕ) : ℝ) * tipSeriesMajorant (k + 1) := by
          exact mul_le_mul_of_nonneg_left
            (tipSeriesCoeff_le_majorant hn3 hn6 (k + 1)) (by positivity)
    _ ≤ (32 : ℝ) ^ (k + 1) := nat_mul_tipSeriesMajorant_le_pow (k + 1)
  rw [tipSeriesD1Term, Real.norm_eq_abs]
  have habs : |(((k + 1 : ℕ) : ℝ))| = (k + 1 : ℕ) :=
    abs_of_nonneg (by positivity)
  rw [abs_mul, abs_mul, abs_pow, habs]
  calc
    ((k + 1 : ℕ) : ℝ) * |tipSeriesCoeff n (k + 1)| * |z| ^ k
        ≤ (32 : ℝ) ^ (k + 1) * |z| ^ k := by gcongr
    _ = (32 : ℝ) * ((32 : ℝ) * |z|) ^ k := by
      rw [pow_succ, mul_pow]
      ring

theorem tipSeriesD2Term_summable {n z : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6)
    (hz : |z| < 1 / 32) : Summable (tipSeriesD2Term n z) := by
  have hratio : ‖(32 : ℝ) * |z|‖ < 1 := by
    rw [Real.norm_eq_abs, abs_mul, abs_of_nonneg (by norm_num : (0 : ℝ) ≤ 32),
      abs_abs]
    nlinarith
  have hgeom : Summable (fun k : ℕ => (2048 : ℝ) * ((32 : ℝ) * |z|) ^ k) :=
    (summable_geometric_of_norm_lt_one hratio).mul_left 2048
  apply Summable.of_norm_bounded hgeom
  intro k
  have hcoef : ((k + 2 : ℕ) : ℝ) * (k + 1 : ℕ) *
      |tipSeriesCoeff n (k + 2)| ≤ 2 * (32 : ℝ) ^ (k + 2) := calc
    ((k + 2 : ℕ) : ℝ) * (k + 1 : ℕ) * |tipSeriesCoeff n (k + 2)|
        ≤ ((k + 2 : ℕ) : ℝ) * (k + 1 : ℕ) *
            tipSeriesMajorant (k + 2) := by
          exact mul_le_mul_of_nonneg_left
            (tipSeriesCoeff_le_majorant hn3 hn6 (k + 2)) (by positivity)
    _ ≤ 2 * (32 : ℝ) ^ (k + 2) := by
      simpa only [show k + 2 - 1 = k + 1 by omega] using
        nat_mul_pred_mul_tipSeriesMajorant_le (k + 2)
  rw [tipSeriesD2Term, Real.norm_eq_abs]
  have habs₁ : |(((k + 2 : ℕ) : ℝ))| = (k + 2 : ℕ) :=
    abs_of_nonneg (by positivity)
  have habs₂ : |(((k + 1 : ℕ) : ℝ))| = (k + 1 : ℕ) :=
    abs_of_nonneg (by positivity)
  rw [abs_mul, abs_mul, abs_mul, abs_pow, habs₁, habs₂]
  calc
    ((k + 2 : ℕ) : ℝ) * (k + 1 : ℕ) *
        |tipSeriesCoeff n (k + 2)| * |z| ^ k
        ≤ (2 * (32 : ℝ) ^ (k + 2)) * |z| ^ k := by gcongr
    _ = (2048 : ℝ) * ((32 : ℝ) * |z|) ^ k := by
      rw [show k + 2 = k + 1 + 1 by omega, pow_succ, pow_succ, mul_pow]
      ring

theorem tipUniversalSolution_eq_tsum (n z : ℝ) :
    tipUniversalSolution n z = ∑' k, tipSeriesTerm n z k := by
  change FormalMultilinearSeries.ofScalarsSum (tipSeriesCoeff n) z =
    ∑' k, tipSeriesTerm n z k
  rw [FormalMultilinearSeries.ofScalars_sum_eq]
  rfl

/-- Inside the explicit convergence disk, the first shifted Taylor series is
the actual derivative of the universal solution. -/
theorem tipUniversalSolution_hasDerivAt {n z : ℝ}
    (hn3 : 3 ≤ n) (hn6 : n ≤ 6) (hz : |z| < 1 / 32) :
    HasDerivAt (tipUniversalSolution n) (tipUniversalD1 n z) z := by
  let r : ℝ := (|z| + 1 / 32) / 2
  have hzr : |z| < r := by dsimp [r]; linarith
  have hrR : r < 1 / 32 := by dsimp [r]; linarith
  have hrpos : 0 < r := by
    dsimp [r]
    have : 0 ≤ |z| := abs_nonneg z
    norm_num at hz ⊢
    linarith
  let u : ℕ → ℝ := fun k => 32 * (32 * r) ^ k
  let g : ℕ → ℝ → ℝ := fun k y => tipSeriesCoeff n (k + 1) * y ^ (k + 1)
  let g' : ℕ → ℝ → ℝ := fun k y => tipSeriesD1Term n y k
  have hratio : ‖(32 : ℝ) * r‖ < 1 := by
    rw [Real.norm_eq_abs, abs_mul, abs_of_nonneg (by norm_num : (0 : ℝ) ≤ 32),
      abs_of_pos hrpos]
    nlinarith
  have hu : Summable u := by
    exact (summable_geometric_of_norm_lt_one hratio).mul_left 32
  have hg : ∀ k y, y ∈ Set.Ioo (-r) r → HasDerivAt (g k) (g' k y) y := by
    intro k y _hy
    dsimp [g, g', tipSeriesD1Term]
    simpa only [Nat.add_sub_cancel, Nat.cast_add, Nat.cast_one, mul_assoc,
      mul_left_comm, mul_comm] using
      HasDerivAt.const_mul (tipSeriesCoeff n (k + 1))
        (hasDerivAt_pow (k + 1) y)
  have hg' : ∀ k y, y ∈ Set.Ioo (-r) r → ‖g' k y‖ ≤ u k := by
    intro k y hy
    have hyabs : |y| < r := (abs_lt).2 hy
    have hcoef : ((k + 1 : ℕ) : ℝ) * |tipSeriesCoeff n (k + 1)| ≤
        (32 : ℝ) ^ (k + 1) := calc
      ((k + 1 : ℕ) : ℝ) * |tipSeriesCoeff n (k + 1)|
          ≤ ((k + 1 : ℕ) : ℝ) * tipSeriesMajorant (k + 1) := by
            exact mul_le_mul_of_nonneg_left
              (tipSeriesCoeff_le_majorant hn3 hn6 (k + 1)) (by positivity)
      _ ≤ (32 : ℝ) ^ (k + 1) := nat_mul_tipSeriesMajorant_le_pow (k + 1)
    dsimp [g', u, tipSeriesD1Term]
    rw [abs_mul, abs_mul, abs_pow,
      abs_of_nonneg (by positivity : (0 : ℝ) ≤ (k + 1 : ℕ))]
    calc
      ((k + 1 : ℕ) : ℝ) * |tipSeriesCoeff n (k + 1)| * |y| ^ k
          ≤ (32 : ℝ) ^ (k + 1) * r ^ k := by
            exact mul_le_mul hcoef (pow_le_pow_left₀ (abs_nonneg y) hyabs.le k)
              (by positivity) (by positivity)
      _ = 32 * (32 * r) ^ k := by rw [pow_succ, mul_pow]; ring
  have hzero : (0 : ℝ) ∈ Set.Ioo (-r) r := by simp [hrpos]
  have hg0 : Summable (fun k => g k 0) := by
    simp [g]
  have hzmem : z ∈ Set.Ioo (-r) r := (abs_lt).1 hzr
  have hshift : HasDerivAt (fun y => ∑' k, g k y)
      (∑' k, g' k z) z :=
    hasDerivAt_tsum_of_isPreconnected hu isOpen_Ioo isPreconnected_Ioo
      hg hg' hzero hg0 hzmem
  have hlocal : HasDerivAt (fun y => 1 + ∑' k, g k y)
      (tipUniversalD1 n z) z := by
    change HasDerivAt
      ((fun _ : ℝ => (1 : ℝ)) + (fun y => ∑' k, g k y))
      (∑' k, tipSeriesD1Term n z k) z
    have hs := (hasDerivAt_const z (1 : ℝ)).add hshift
    simpa only [g'] using hs.congr_deriv (zero_add _)
  apply hlocal.congr_of_eventuallyEq
  filter_upwards [Ioo_mem_nhds hzmem.1 hzmem.2] with y hy
  rw [tipUniversalSolution_eq_tsum,
    (tipSeriesTerm_summable hn3 hn6 ((abs_lt).2 hy |>.trans hrR)).tsum_eq_zero_add]
  simp only [tipSeriesTerm, tipSeriesCoeff_zero, one_mul, pow_zero]
  rfl

/-- Inside the same disk, the first derivative series is differentiable and
its derivative is the second shifted Taylor series. -/
theorem tipUniversalD1_hasDerivAt {n z : ℝ}
    (hn3 : 3 ≤ n) (hn6 : n ≤ 6) (hz : |z| < 1 / 32) :
    HasDerivAt (tipUniversalD1 n) (tipUniversalD2 n z) z := by
  let r : ℝ := (|z| + 1 / 32) / 2
  have hzr : |z| < r := by dsimp [r]; linarith
  have hrR : r < 1 / 32 := by dsimp [r]; linarith
  have hrpos : 0 < r := by
    dsimp [r]
    have : 0 ≤ |z| := abs_nonneg z
    norm_num at hz ⊢
    linarith
  let u : ℕ → ℝ := fun k => 2048 * (32 * r) ^ k
  let g : ℕ → ℝ → ℝ := fun k y => tipSeriesD1Term n y (k + 1)
  let g' : ℕ → ℝ → ℝ := fun k y => tipSeriesD2Term n y k
  have hratio : ‖(32 : ℝ) * r‖ < 1 := by
    rw [Real.norm_eq_abs, abs_mul, abs_of_nonneg (by norm_num : (0 : ℝ) ≤ 32),
      abs_of_pos hrpos]
    nlinarith
  have hu : Summable u := by
    exact (summable_geometric_of_norm_lt_one hratio).mul_left 2048
  have hg : ∀ k y, y ∈ Set.Ioo (-r) r → HasDerivAt (g k) (g' k y) y := by
    intro k y _hy
    dsimp [g, g', tipSeriesD1Term, tipSeriesD2Term]
    have hp := HasDerivAt.const_mul
      (((k + 2 : ℕ) : ℝ) * tipSeriesCoeff n (k + 2))
      (hasDerivAt_pow (k + 1) y)
    change HasDerivAt
      (fun x => ((k + 2 : ℕ) : ℝ) * tipSeriesCoeff n (k + 2) * x ^ (k + 1))
      (((k + 2 : ℕ) : ℝ) * (k + 1 : ℕ) *
        tipSeriesCoeff n (k + 2) * y ^ k) y
    apply hp.congr_deriv
    simp only [Nat.add_sub_cancel]
    ring
  have hg' : ∀ k y, y ∈ Set.Ioo (-r) r → ‖g' k y‖ ≤ u k := by
    intro k y hy
    have hyabs : |y| < r := (abs_lt).2 hy
    have hcoef : ((k + 2 : ℕ) : ℝ) * (k + 1 : ℕ) *
        |tipSeriesCoeff n (k + 2)| ≤ 2 * (32 : ℝ) ^ (k + 2) := calc
      ((k + 2 : ℕ) : ℝ) * (k + 1 : ℕ) * |tipSeriesCoeff n (k + 2)|
          ≤ ((k + 2 : ℕ) : ℝ) * (k + 1 : ℕ) *
              tipSeriesMajorant (k + 2) := by
            exact mul_le_mul_of_nonneg_left
              (tipSeriesCoeff_le_majorant hn3 hn6 (k + 2)) (by positivity)
      _ ≤ 2 * (32 : ℝ) ^ (k + 2) := by
        simpa only [show k + 2 - 1 = k + 1 by omega] using
          nat_mul_pred_mul_tipSeriesMajorant_le (k + 2)
    dsimp [g', u, tipSeriesD2Term]
    rw [abs_mul, abs_mul, abs_mul, abs_pow,
      abs_of_nonneg (by positivity : (0 : ℝ) ≤ (k + 2 : ℕ)),
      abs_of_nonneg (by positivity : (0 : ℝ) ≤ (k + 1 : ℕ))]
    calc
      ((k + 2 : ℕ) : ℝ) * (k + 1 : ℕ) *
          |tipSeriesCoeff n (k + 2)| * |y| ^ k
          ≤ (2 * (32 : ℝ) ^ (k + 2)) * r ^ k := by
            exact mul_le_mul hcoef (pow_le_pow_left₀ (abs_nonneg y) hyabs.le k)
              (by positivity) (by positivity)
      _ = 2048 * (32 * r) ^ k := by
        rw [show k + 2 = k + 1 + 1 by omega, pow_succ, pow_succ, mul_pow]
        ring
  have hzero : (0 : ℝ) ∈ Set.Ioo (-r) r := by simp [hrpos]
  have hg0 : Summable (fun k => g k 0) := by
    simp [g, tipSeriesD1Term]
  have hzmem : z ∈ Set.Ioo (-r) r := (abs_lt).1 hzr
  have hshift : HasDerivAt (fun y => ∑' k, g k y)
      (∑' k, g' k z) z :=
    hasDerivAt_tsum_of_isPreconnected hu isOpen_Ioo isPreconnected_Ioo
      hg hg' hzero hg0 hzmem
  have hlocal : HasDerivAt
      (fun y => tipSeriesCoeff n 1 + ∑' k, g k y)
      (tipUniversalD2 n z) z := by
    change HasDerivAt
      ((fun _ : ℝ => tipSeriesCoeff n 1) + (fun y => ∑' k, g k y))
      (∑' k, tipSeriesD2Term n z k) z
    have hs := (hasDerivAt_const z (tipSeriesCoeff n 1)).add hshift
    simpa only [g'] using hs.congr_deriv (zero_add _)
  apply hlocal.congr_of_eventuallyEq
  filter_upwards [Ioo_mem_nhds hzmem.1 hzmem.2] with y hy
  rw [tipUniversalD1,
    (tipSeriesD1Term_summable hn3 hn6 ((abs_lt).2 hy |>.trans hrR)).tsum_eq_zero_add]
  simp [g, tipSeriesD1Term]

/-- A sequence prefixed by `m` zero terms. -/
noncomputable def zerosThenShift (m : ℕ) (f : ℕ → ℝ) (k : ℕ) : ℝ :=
  if m ≤ k then f (k - m) else 0

/-- Inserting finitely many zero terms does not change a convergent sum. -/
theorem tsum_zeros_then_shift {f : ℕ → ℝ} (m : ℕ) (hf : Summable f) :
    (∑' k, zerosThenShift m f k) = ∑' k, f k := by
  let F : ℕ → ℝ := zerosThenShift m f
  have htail : (fun k => F (k + m)) = f := by
    funext k
    simp [F, zerosThenShift]
  have hF : Summable F := by
    apply (summable_nat_add_iff m).mp
    simpa only [htail] using hf
  calc
    (∑' k, zerosThenShift m f k) = ∑' k, F k := rfl
    _ = (∑ k ∈ Finset.range m, F k) + ∑' k, F (k + m) :=
      (hF.sum_add_tsum_nat_add m).symm
    _ = ∑' k, f k := by
      have hfirst : (∑ k ∈ Finset.range m, F k) = 0 := by
        apply Finset.sum_eq_zero
        intro k hk
        have hkm : k < m := by simpa [Finset.mem_range] using hk
        simp [F, zerosThenShift, show ¬m ≤ k by omega]
      rw [hfirst, zero_add, htail]

theorem summable_zeros_then_shift {f : ℕ → ℝ} (m : ℕ) (hf : Summable f) :
    Summable (zerosThenShift m f) := by
  apply (summable_nat_add_iff m).mp
  simpa [zerosThenShift] using hf

/-- Cauchy-product coefficient sequences used by the universal ODE. -/
noncomputable def tipQSqCoeff (n : ℝ) (k : ℕ) : ℝ :=
  ∑ i ∈ Finset.range (k + 1),
    tipSeriesCoeff n i * tipSeriesCoeff n (k - i)

noncomputable def tipQD1Coeff (n : ℝ) (k : ℕ) : ℝ :=
  ∑ i ∈ Finset.range (k + 1),
    tipSeriesCoeff n i * (k - i + 1 : ℕ) * tipSeriesCoeff n (k - i + 1)

noncomputable def tipQD2Coeff (n : ℝ) (k : ℕ) : ℝ :=
  ∑ i ∈ Finset.range (k + 1),
    tipSeriesCoeff n i * (k - i + 2 : ℕ) * (k - i + 1 : ℕ) *
      tipSeriesCoeff n (k - i + 2)

noncomputable def tipD1SqCoeff (n : ℝ) (k : ℕ) : ℝ :=
  ∑ i ∈ Finset.range (k + 1),
    (i + 1 : ℕ) * tipSeriesCoeff n (i + 1) * (k - i + 1 : ℕ) *
      tipSeriesCoeff n (k - i + 1)

theorem cauchy_power_term (a b : ℕ → ℝ) (z : ℝ) (k : ℕ) :
    (∑ i ∈ Finset.range (k + 1),
      (a i * z ^ i) * (b (k - i) * z ^ (k - i))) =
      (∑ i ∈ Finset.range (k + 1), a i * b (k - i)) * z ^ k := by
  rw [Finset.sum_mul]
  apply Finset.sum_congr rfl
  intro i hi
  have hik : i ≤ k := by simpa [Finset.mem_range] using hi
  have hpow : z ^ i * z ^ (k - i) = z ^ k := by
    rw [← pow_add, Nat.add_sub_of_le hik]
  calc
    (a i * z ^ i) * (b (k - i) * z ^ (k - i)) =
        (a i * b (k - i)) * (z ^ i * z ^ (k - i)) := by ring
    _ = (a i * b (k - i)) * z ^ k := by rw [hpow]

theorem tipQSqCoeff_summable {n z : ℝ}
    (hn3 : 3 ≤ n) (hn6 : n ≤ 6) (hz : |z| < 1 / 32) :
    Summable (fun k => tipQSqCoeff n k * z ^ k) := by
  have hs := tipSeriesTerm_summable (n := n) (z := z) hn3 hn6 hz
  have hraw :=
    (summable_norm_sum_mul_range_of_summable_norm hs.norm hs.norm).of_norm
  apply hraw.congr
  intro k
  simpa only [tipSeriesTerm, tipQSqCoeff] using
    cauchy_power_term (tipSeriesCoeff n) (tipSeriesCoeff n) z k

theorem tipQD1Coeff_summable {n z : ℝ}
    (hn3 : 3 ≤ n) (hn6 : n ≤ 6) (hz : |z| < 1 / 32) :
    Summable (fun k => tipQD1Coeff n k * z ^ k) := by
  have hs := tipSeriesTerm_summable (n := n) (z := z) hn3 hn6 hz
  have hd := tipSeriesD1Term_summable (n := n) (z := z) hn3 hn6 hz
  have hraw :=
    (summable_norm_sum_mul_range_of_summable_norm hs.norm hd.norm).of_norm
  apply hraw.congr
  intro k
  simpa only [tipSeriesTerm, tipSeriesD1Term, tipQD1Coeff, mul_assoc] using
    cauchy_power_term (tipSeriesCoeff n)
      (fun j => ((j + 1 : ℕ) : ℝ) * tipSeriesCoeff n (j + 1)) z k

theorem tipQD2Coeff_summable {n z : ℝ}
    (hn3 : 3 ≤ n) (hn6 : n ≤ 6) (hz : |z| < 1 / 32) :
    Summable (fun k => tipQD2Coeff n k * z ^ k) := by
  have hs := tipSeriesTerm_summable (n := n) (z := z) hn3 hn6 hz
  have hd := tipSeriesD2Term_summable (n := n) (z := z) hn3 hn6 hz
  have hraw :=
    (summable_norm_sum_mul_range_of_summable_norm hs.norm hd.norm).of_norm
  apply hraw.congr
  intro k
  simpa only [tipSeriesTerm, tipSeriesD2Term, tipQD2Coeff, mul_assoc] using
    cauchy_power_term (tipSeriesCoeff n)
      (fun j => ((j + 2 : ℕ) : ℝ) * (j + 1 : ℕ) *
        tipSeriesCoeff n (j + 2)) z k

theorem tipD1SqCoeff_summable {n z : ℝ}
    (hn3 : 3 ≤ n) (hn6 : n ≤ 6) (hz : |z| < 1 / 32) :
    Summable (fun k => tipD1SqCoeff n k * z ^ k) := by
  have hd := tipSeriesD1Term_summable (n := n) (z := z) hn3 hn6 hz
  have hraw :=
    (summable_norm_sum_mul_range_of_summable_norm hd.norm hd.norm).of_norm
  apply hraw.congr
  intro k
  simpa only [tipSeriesD1Term, tipD1SqCoeff, mul_assoc] using
    cauchy_power_term
      (fun j => ((j + 1 : ℕ) : ℝ) * tipSeriesCoeff n (j + 1))
      (fun j => ((j + 1 : ℕ) : ℝ) * tipSeriesCoeff n (j + 1)) z k

/-- Cauchy product for `q²`, with every rearrangement justified by absolute
convergence. -/
theorem tipUniversalSolution_sq_eq_tsum {n z : ℝ}
    (hn3 : 3 ≤ n) (hn6 : n ≤ 6) (hz : |z| < 1 / 32) :
    tipUniversalSolution n z * tipUniversalSolution n z =
      ∑' k, tipQSqCoeff n k * z ^ k := by
  have hs := tipSeriesTerm_summable (n := n) (z := z) hn3 hn6 hz
  rw [tipUniversalSolution_eq_tsum,
    tsum_mul_tsum_eq_tsum_sum_range_of_summable_norm hs.norm hs.norm]
  apply tsum_congr
  intro k
  rw [tipQSqCoeff, Finset.sum_mul]
  apply Finset.sum_congr rfl
  intro i hi
  have hik : i ≤ k := by simpa [Finset.mem_range] using hi
  rw [tipSeriesTerm, tipSeriesTerm]
  have hpow : z ^ i * z ^ (k - i) = z ^ k := by
    rw [← pow_add, Nat.add_sub_of_le hik]
  calc
    tipSeriesCoeff n i * z ^ i *
        (tipSeriesCoeff n (k - i) * z ^ (k - i)) =
      tipSeriesCoeff n i * tipSeriesCoeff n (k - i) *
        (z ^ i * z ^ (k - i)) := by ring
    _ = tipSeriesCoeff n i * tipSeriesCoeff n (k - i) * z ^ k := by rw [hpow]

theorem tipUniversalSolution_mul_D1_eq_tsum {n z : ℝ}
    (hn3 : 3 ≤ n) (hn6 : n ≤ 6) (hz : |z| < 1 / 32) :
    tipUniversalSolution n z * tipUniversalD1 n z =
      ∑' k, tipQD1Coeff n k * z ^ k := by
  have hs := tipSeriesTerm_summable (n := n) (z := z) hn3 hn6 hz
  have hd := tipSeriesD1Term_summable (n := n) (z := z) hn3 hn6 hz
  rw [tipUniversalSolution_eq_tsum, tipUniversalD1,
    tsum_mul_tsum_eq_tsum_sum_range_of_summable_norm hs.norm hd.norm]
  apply tsum_congr
  intro k
  rw [tipQD1Coeff, Finset.sum_mul]
  apply Finset.sum_congr rfl
  intro i hi
  have hik : i ≤ k := by simpa [Finset.mem_range] using hi
  rw [tipSeriesTerm, tipSeriesD1Term]
  have hpow : z ^ i * z ^ (k - i) = z ^ k := by
    rw [← pow_add, Nat.add_sub_of_le hik]
  calc
    tipSeriesCoeff n i * z ^ i *
        (((k - i + 1 : ℕ) : ℝ) * tipSeriesCoeff n (k - i + 1) *
          z ^ (k - i)) =
      (tipSeriesCoeff n i * (k - i + 1 : ℕ) *
        tipSeriesCoeff n (k - i + 1)) * (z ^ i * z ^ (k - i)) := by ring
    _ = (tipSeriesCoeff n i * (k - i + 1 : ℕ) *
        tipSeriesCoeff n (k - i + 1)) * z ^ k := by rw [hpow]

theorem tipUniversalSolution_mul_D2_eq_tsum {n z : ℝ}
    (hn3 : 3 ≤ n) (hn6 : n ≤ 6) (hz : |z| < 1 / 32) :
    tipUniversalSolution n z * tipUniversalD2 n z =
      ∑' k, tipQD2Coeff n k * z ^ k := by
  have hs := tipSeriesTerm_summable (n := n) (z := z) hn3 hn6 hz
  have hd := tipSeriesD2Term_summable (n := n) (z := z) hn3 hn6 hz
  rw [tipUniversalSolution_eq_tsum, tipUniversalD2,
    tsum_mul_tsum_eq_tsum_sum_range_of_summable_norm hs.norm hd.norm]
  apply tsum_congr
  intro k
  rw [tipQD2Coeff, Finset.sum_mul]
  apply Finset.sum_congr rfl
  intro i hi
  have hik : i ≤ k := by simpa [Finset.mem_range] using hi
  rw [tipSeriesTerm, tipSeriesD2Term]
  have hpow : z ^ i * z ^ (k - i) = z ^ k := by
    rw [← pow_add, Nat.add_sub_of_le hik]
  calc
    tipSeriesCoeff n i * z ^ i *
        (((k - i + 2 : ℕ) : ℝ) * (k - i + 1 : ℕ) *
          tipSeriesCoeff n (k - i + 2) * z ^ (k - i)) =
      (tipSeriesCoeff n i * (k - i + 2 : ℕ) * (k - i + 1 : ℕ) *
        tipSeriesCoeff n (k - i + 2)) * (z ^ i * z ^ (k - i)) := by ring
    _ = (tipSeriesCoeff n i * (k - i + 2 : ℕ) * (k - i + 1 : ℕ) *
        tipSeriesCoeff n (k - i + 2)) * z ^ k := by rw [hpow]

theorem tipUniversalD1_sq_eq_tsum {n z : ℝ}
    (hn3 : 3 ≤ n) (hn6 : n ≤ 6) (hz : |z| < 1 / 32) :
    tipUniversalD1 n z * tipUniversalD1 n z =
      ∑' k, tipD1SqCoeff n k * z ^ k := by
  have hd := tipSeriesD1Term_summable (n := n) (z := z) hn3 hn6 hz
  rw [tipUniversalD1,
    tsum_mul_tsum_eq_tsum_sum_range_of_summable_norm hd.norm hd.norm]
  apply tsum_congr
  intro k
  rw [tipD1SqCoeff, Finset.sum_mul]
  apply Finset.sum_congr rfl
  intro i hi
  have hik : i ≤ k := by simpa [Finset.mem_range] using hi
  rw [tipSeriesD1Term, tipSeriesD1Term]
  have hpow : z ^ i * z ^ (k - i) = z ^ k := by
    rw [← pow_add, Nat.add_sub_of_le hik]
  calc
    (((i + 1 : ℕ) : ℝ) * tipSeriesCoeff n (i + 1) * z ^ i) *
        (((k - i + 1 : ℕ) : ℝ) * tipSeriesCoeff n (k - i + 1) *
          z ^ (k - i)) =
      (((i + 1 : ℕ) : ℝ) * tipSeriesCoeff n (i + 1) *
        (k - i + 1 : ℕ) * tipSeriesCoeff n (k - i + 1)) *
          (z ^ i * z ^ (k - i)) := by ring
    _ = (((i + 1 : ℕ) : ℝ) * tipSeriesCoeff n (i + 1) *
        (k - i + 1 : ℕ) * tipSeriesCoeff n (k - i + 1)) * z ^ k := by
      rw [hpow]

theorem tipQD1Coeff_pred {n : ℝ} {k : ℕ} (hk : 1 ≤ k) :
    tipQD1Coeff n (k - 1) =
      ∑ i ∈ Finset.range k,
        tipSeriesCoeff n i * (k - i : ℕ) * tipSeriesCoeff n (k - i) := by
  unfold tipQD1Coeff
  rw [show k - 1 + 1 = k by omega]
  apply Finset.sum_congr rfl
  intro i hi
  have hi' : i < k := by simpa [Finset.mem_range] using hi
  rw [show k - 1 - i + 1 = k - i by omega]

theorem tipQD2Coeff_pred_pred {n : ℝ} {k : ℕ} (hk : 2 ≤ k) :
    tipQD2Coeff n (k - 2) =
      ∑ i ∈ Finset.range (k - 1),
        tipSeriesCoeff n i * (k - i : ℕ) * (k - i - 1 : ℕ) *
          tipSeriesCoeff n (k - i) := by
  unfold tipQD2Coeff
  rw [show k - 2 + 1 = k - 1 by omega]
  apply Finset.sum_congr rfl
  intro i hi
  have hi' : i < k - 1 := by simpa [Finset.mem_range] using hi
  rw [show k - 2 - i + 2 = k - i by omega,
    show k - 2 - i + 1 = k - i - 1 by omega]

theorem tipD1SqCoeff_pred_pred {n : ℝ} {k : ℕ} (hk : 2 ≤ k) :
    tipD1SqCoeff n (k - 2) =
      ∑ i ∈ Finset.range (k - 1),
        (i + 1 : ℕ) * tipSeriesCoeff n (i + 1) * (k - i - 1 : ℕ) *
          tipSeriesCoeff n (k - i - 1) := by
  unfold tipD1SqCoeff
  rw [show k - 2 + 1 = k - 1 by omega]
  apply Finset.sum_congr rfl
  intro i hi
  have hi' : i < k - 1 := by simpa [Finset.mem_range] using hi
  rw [show k - 2 - i + 1 = k - i - 1 by omega]

/-- Coefficient sequence obtained by expanding the analytic universal ODE. -/
noncomputable def tipUniversalODECoeff (n : ℝ) (k : ℕ) : ℝ :=
  (n + 2) * (k + 1 : ℕ) * tipSeriesCoeff n (k + 1) +
    (if 1 ≤ k then
      2 * (k : ℝ) * (k + 1 : ℕ) * tipSeriesCoeff n (k + 1) else 0) +
    (if 2 ≤ k then 2 * tipQD2Coeff n (k - 2) else 0) +
    (if 1 ≤ k then 2 * tipQD1Coeff n (k - 1) else 0) -
    (n - 1) * tipQSqCoeff n k -
    (if 2 ≤ k then tipD1SqCoeff n (k - 2) else 0)

noncomputable def tipODEA (n z : ℝ) (k : ℕ) : ℝ :=
  (n + 2) * tipSeriesD1Term n z k

noncomputable def tipODEB (n z : ℝ) (k : ℕ) : ℝ :=
  zerosThenShift 1 (fun j => 2 * z * tipSeriesD2Term n z j) k

noncomputable def tipODECBase (n z : ℝ) (k : ℕ) : ℝ :=
  2 * z ^ 2 * (tipQD2Coeff n k * z ^ k)

noncomputable def tipODEC (n z : ℝ) (k : ℕ) : ℝ :=
  zerosThenShift 2 (tipODECBase n z) k

noncomputable def tipODEDBase (n z : ℝ) (k : ℕ) : ℝ :=
  2 * z * (tipQD1Coeff n k * z ^ k)

noncomputable def tipODED (n z : ℝ) (k : ℕ) : ℝ :=
  zerosThenShift 1 (tipODEDBase n z) k

noncomputable def tipODEE (n z : ℝ) (k : ℕ) : ℝ :=
  (n - 1) * (tipQSqCoeff n k * z ^ k)

noncomputable def tipODEFBase (n z : ℝ) (k : ℕ) : ℝ :=
  z ^ 2 * (tipD1SqCoeff n k * z ^ k)

noncomputable def tipODEF (n z : ℝ) (k : ℕ) : ℝ :=
  zerosThenShift 2 (tipODEFBase n z) k

noncomputable def tipODETerm (n z : ℝ) (k : ℕ) : ℝ :=
  tipODEA n z k + tipODEB n z k + tipODEC n z k + tipODED n z k -
    tipODEE n z k - tipODEF n z k

theorem tipODETerm_eq (n z : ℝ) (k : ℕ) :
    tipODETerm n z k = tipUniversalODECoeff n k * z ^ k := by
  by_cases hk1 : 1 ≤ k
  · by_cases hk2 : 2 ≤ k
    · have hz1 : z * z ^ (k - 1) = z ^ k := by
        nth_rewrite 2 [show k = 1 + (k - 1) by omega]
        rw [pow_add, pow_one]
      have hz2 : z ^ 2 * z ^ (k - 2) = z ^ k := by
        rw [← pow_add, show 2 + (k - 2) = k by omega]
      rw [tipODETerm, tipODEA, tipODEB, tipODEC, tipODED, tipODEE, tipODEF,
        tipUniversalODECoeff]
      simp only [zerosThenShift, if_pos hk1, if_pos hk2, tipODECBase,
        tipODEDBase, tipODEFBase, tipSeriesD1Term, tipSeriesD2Term]
      simp only [show k - 1 + 2 = k + 1 by omega,
        show k - 1 + 1 = k by omega]
      linear_combination
        (2 * (k : ℝ) * (k + 1 : ℕ) * tipSeriesCoeff n (k + 1) +
          2 * tipQD1Coeff n (k - 1)) * hz1 +
        (2 * tipQD2Coeff n (k - 2) - tipD1SqCoeff n (k - 2)) * hz2
    · have hk : k = 1 := by omega
      subst k
      norm_num [tipODETerm, tipODEA, tipODEB, tipODEC, tipODECBase,
        tipODED, tipODEDBase, tipODEE, tipODEF, tipODEFBase,
        zerosThenShift, tipUniversalODECoeff, tipSeriesD1Term, tipSeriesD2Term]
      ring
  · have hk : k = 0 := by omega
    subst k
    norm_num [tipODETerm, tipODEA, tipODEB, tipODEC, tipODECBase,
      tipODED, tipODEDBase, tipODEE, tipODEF, tipODEFBase,
      zerosThenShift, tipUniversalODECoeff, tipSeriesD1Term]

theorem tipUniversalODECoeff_eq_residual {n : ℝ} (k : ℕ) :
    tipUniversalODECoeff n k = tipSeriesResidualCoeff n k := by
  by_cases hk1 : 1 ≤ k
  · by_cases hk2 : 2 ≤ k
    · rw [tipUniversalODECoeff, if_pos hk1, if_pos hk2,
        tipQD1Coeff_pred hk1, tipQD2Coeff_pred_pred hk2,
        tipD1SqCoeff_pred_pred hk2]
      unfold tipSeriesResidualCoeff tipSeriesDenominator tipSeriesNumerator tipQSqCoeff
      simp only [if_pos hk1, if_pos hk2]
      push_cast
      ring
    · have hk : k = 1 := by omega
      subst k
      norm_num [tipUniversalODECoeff, tipSeriesResidualCoeff, tipSeriesDenominator,
        tipSeriesNumerator, tipQSqCoeff, tipQD1Coeff]
      ring
  · have hk : k = 0 := by omega
    subst k
    norm_num [tipUniversalODECoeff, tipSeriesResidualCoeff, tipSeriesDenominator,
      tipSeriesNumerator, tipQSqCoeff]

theorem tipUniversalODECoeff_eq_zero {n : ℝ} (hn3 : 3 ≤ n) (k : ℕ) :
    tipUniversalODECoeff n k = 0 := by
  rw [tipUniversalODECoeff_eq_residual, tipSeriesResidualCoeff_eq_zero hn3]

theorem tipODEA_summable {n z : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6)
    (hz : |z| < 1 / 32) : Summable (tipODEA n z) := by
  change Summable (fun k => (n + 2) * tipSeriesD1Term n z k)
  exact Summable.const_smul (n + 2)
    (tipSeriesD1Term_summable (n := n) (z := z) hn3 hn6 hz)

theorem tipODEB_summable {n z : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6)
    (hz : |z| < 1 / 32) : Summable (tipODEB n z) := by
  unfold tipODEB
  exact summable_zeros_then_shift
    (f := fun j => 2 * z * tipSeriesD2Term n z j) 1
    (Summable.const_smul (2 * z)
    (tipSeriesD2Term_summable (n := n) (z := z) hn3 hn6 hz))

theorem tipODEC_summable {n z : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6)
    (hz : |z| < 1 / 32) : Summable (tipODEC n z) := by
  unfold tipODEC
  apply summable_zeros_then_shift 2
  unfold tipODECBase
  exact Summable.const_smul (2 * z ^ 2)
    (tipQD2Coeff_summable (n := n) (z := z) hn3 hn6 hz)

theorem tipODED_summable {n z : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6)
    (hz : |z| < 1 / 32) : Summable (tipODED n z) := by
  unfold tipODED
  apply summable_zeros_then_shift 1
  unfold tipODEDBase
  exact Summable.const_smul (2 * z)
    (tipQD1Coeff_summable (n := n) (z := z) hn3 hn6 hz)

theorem tipODEE_summable {n z : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6)
    (hz : |z| < 1 / 32) : Summable (tipODEE n z) := by
  change Summable (fun k => (n - 1) * (tipQSqCoeff n k * z ^ k))
  exact Summable.const_smul (n - 1)
    (tipQSqCoeff_summable (n := n) (z := z) hn3 hn6 hz)

theorem tipODEF_summable {n z : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6)
    (hz : |z| < 1 / 32) : Summable (tipODEF n z) := by
  unfold tipODEF
  apply summable_zeros_then_shift 2
  unfold tipODEFBase
  exact Summable.const_smul (z ^ 2)
    (tipD1SqCoeff_summable (n := n) (z := z) hn3 hn6 hz)

theorem tsum_tipODEA {n z : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6)
    (hz : |z| < 1 / 32) :
    (∑' k, tipODEA n z k) = (n + 2) * tipUniversalD1 n z := by
  simpa only [tipODEA, tipUniversalD1] using
    (tipSeriesD1Term_summable (n := n) (z := z) hn3 hn6 hz).tsum_mul_left (n + 2)

theorem tsum_tipODEB {n z : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6)
    (hz : |z| < 1 / 32) :
    (∑' k, tipODEB n z k) = 2 * z * tipUniversalD2 n z := by
  have hd := tipSeriesD2Term_summable (n := n) (z := z) hn3 hn6 hz
  calc
    (∑' k, tipODEB n z k) =
        ∑' k, if 1 ≤ k then (2 * z) * tipSeriesD2Term n z (k - 1) else 0 := rfl
    _ = ∑' k, (2 * z) * tipSeriesD2Term n z k :=
      tsum_zeros_then_shift 1 (hd.mul_left (2 * z))
    _ = 2 * z * tipUniversalD2 n z := hd.tsum_mul_left (2 * z)

theorem tsum_tipODEC {n z : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6)
    (hz : |z| < 1 / 32) :
    (∑' k, tipODEC n z k) =
      2 * z ^ 2 * (tipUniversalSolution n z * tipUniversalD2 n z) := by
  have hc := tipQD2Coeff_summable (n := n) (z := z) hn3 hn6 hz
  calc
    (∑' k, tipODEC n z k) =
        ∑' k, if 2 ≤ k then (2 * z ^ 2) *
          (tipQD2Coeff n (k - 2) * z ^ (k - 2)) else 0 := rfl
    _ = ∑' k, (2 * z ^ 2) * (tipQD2Coeff n k * z ^ k) :=
      tsum_zeros_then_shift 2 (hc.mul_left (2 * z ^ 2))
    _ = 2 * z ^ 2 * (∑' k, tipQD2Coeff n k * z ^ k) :=
      hc.tsum_mul_left (2 * z ^ 2)
    _ = 2 * z ^ 2 * (tipUniversalSolution n z * tipUniversalD2 n z) := by
      rw [tipUniversalSolution_mul_D2_eq_tsum hn3 hn6 hz]

theorem tsum_tipODED {n z : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6)
    (hz : |z| < 1 / 32) :
    (∑' k, tipODED n z k) =
      2 * z * (tipUniversalSolution n z * tipUniversalD1 n z) := by
  have hc := tipQD1Coeff_summable (n := n) (z := z) hn3 hn6 hz
  calc
    (∑' k, tipODED n z k) =
        ∑' k, if 1 ≤ k then (2 * z) *
          (tipQD1Coeff n (k - 1) * z ^ (k - 1)) else 0 := rfl
    _ = ∑' k, (2 * z) * (tipQD1Coeff n k * z ^ k) :=
      tsum_zeros_then_shift 1 (hc.mul_left (2 * z))
    _ = 2 * z * (∑' k, tipQD1Coeff n k * z ^ k) :=
      hc.tsum_mul_left (2 * z)
    _ = 2 * z * (tipUniversalSolution n z * tipUniversalD1 n z) := by
      rw [tipUniversalSolution_mul_D1_eq_tsum hn3 hn6 hz]

theorem tsum_tipODEE {n z : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6)
    (hz : |z| < 1 / 32) :
    (∑' k, tipODEE n z k) =
      (n - 1) * (tipUniversalSolution n z * tipUniversalSolution n z) := by
  have hc := tipQSqCoeff_summable (n := n) (z := z) hn3 hn6 hz
  calc
    (∑' k, tipODEE n z k) =
        ∑' k, (n - 1) * (tipQSqCoeff n k * z ^ k) := rfl
    _ = (n - 1) * (∑' k, tipQSqCoeff n k * z ^ k) :=
      hc.tsum_mul_left (n - 1)
    _ = (n - 1) * (tipUniversalSolution n z * tipUniversalSolution n z) := by
      rw [tipUniversalSolution_sq_eq_tsum hn3 hn6 hz]

theorem tsum_tipODEF {n z : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6)
    (hz : |z| < 1 / 32) :
    (∑' k, tipODEF n z k) = z ^ 2 *
      (tipUniversalD1 n z * tipUniversalD1 n z) := by
  have hc := tipD1SqCoeff_summable (n := n) (z := z) hn3 hn6 hz
  calc
    (∑' k, tipODEF n z k) =
        ∑' k, if 2 ≤ k then z ^ 2 *
          (tipD1SqCoeff n (k - 2) * z ^ (k - 2)) else 0 := rfl
    _ = ∑' k, z ^ 2 * (tipD1SqCoeff n k * z ^ k) :=
      tsum_zeros_then_shift 2 (hc.mul_left (z ^ 2))
    _ = z ^ 2 * (∑' k, tipD1SqCoeff n k * z ^ k) := hc.tsum_mul_left (z ^ 2)
    _ = z ^ 2 * (tipUniversalD1 n z * tipUniversalD1 n z) := by
      rw [tipUniversalD1_sq_eq_tsum hn3 hn6 hz]

/-- The convergent universal Taylor sum satisfies the regularized nonlinear
ODE pointwise on the guaranteed disk, including at the tip. -/
theorem tipUniversalSolution_regularizedODE {n z : ℝ}
    (hn3 : 3 ≤ n) (hn6 : n ≤ 6) (hz : |z| < 1 / 32) :
    regularizedTipResidual n z (tipUniversalSolution n z)
      (tipUniversalD1 n z) (tipUniversalD2 n z) = 0 := by
  have hA := tipODEA_summable (n := n) (z := z) hn3 hn6 hz
  have hB := tipODEB_summable (n := n) (z := z) hn3 hn6 hz
  have hC := tipODEC_summable (n := n) (z := z) hn3 hn6 hz
  have hD := tipODED_summable (n := n) (z := z) hn3 hn6 hz
  have hE := tipODEE_summable (n := n) (z := z) hn3 hn6 hz
  have hF := tipODEF_summable (n := n) (z := z) hn3 hn6 hz
  have hAB := hA.add hB
  have hABC := hAB.add hC
  have hABCD := hABC.add hD
  have hABCDE := hABCD.sub hE
  have hsum : (∑' k, tipODETerm n z k) =
      (∑' k, tipODEA n z k) + (∑' k, tipODEB n z k) +
        (∑' k, tipODEC n z k) + (∑' k, tipODED n z k) -
          (∑' k, tipODEE n z k) - (∑' k, tipODEF n z k) := by
    simp only [tipODETerm]
    rw [hABCDE.tsum_sub hF, hABCD.tsum_sub hE,
      hABC.tsum_add hD, hAB.tsum_add hC, hA.tsum_add hB]
  have hzero : (∑' k, tipODETerm n z k) = 0 := by
    calc
      (∑' k, tipODETerm n z k) = ∑' _k : ℕ, (0 : ℝ) := by
        apply tsum_congr
        intro k
        rw [tipODETerm_eq, tipUniversalODECoeff_eq_zero hn3, zero_mul]
      _ = 0 := tsum_zero
  rw [hsum, tsum_tipODEA hn3 hn6 hz, tsum_tipODEB hn3 hn6 hz,
    tsum_tipODEC hn3 hn6 hz, tsum_tipODED hn3 hn6 hz,
    tsum_tipODEE hn3 hn6 hz, tsum_tipODEF hn3 hn6 hz] at hzero
  unfold regularizedTipResidual
  linear_combination hzero

/-! ## Scaling back to the prescribed tip slope -/

noncomputable def tipAnalyticU (n a ξ : ℝ) : ℝ :=
  a * tipUniversalSolution n (a * ξ)

noncomputable def tipAnalyticU1 (n a ξ : ℝ) : ℝ :=
  a ^ 2 * tipUniversalD1 n (a * ξ)

noncomputable def tipAnalyticU2 (n a ξ : ℝ) : ℝ :=
  a ^ 3 * tipUniversalD2 n (a * ξ)

/-- The analytic solution in the original value coordinate `h=1+ξu`. -/
noncomputable def tipAnalyticSolution (n a ξ : ℝ) : ℝ :=
  tipH ξ (tipAnalyticU n a ξ)

noncomputable def tipAnalyticSolutionD1 (n a ξ : ℝ) : ℝ :=
  tipHXi ξ (tipAnalyticU n a ξ) (tipAnalyticU1 n a ξ)

noncomputable def tipAnalyticSolutionD2 (n a ξ : ℝ) : ℝ :=
  tipHXiXi ξ (tipAnalyticU1 n a ξ) (tipAnalyticU2 n a ξ)

theorem tipAnalyticU_hasDerivAt {n a ξ : ℝ}
    (hn3 : 3 ≤ n) (hn6 : n ≤ 6) (hξ : |a * ξ| < 1 / 32) :
    HasDerivAt (tipAnalyticU n a) (tipAnalyticU1 n a ξ) ξ := by
  have hlin : HasDerivAt (fun x : ℝ => a * x) a ξ := by
    exact hasDerivAt_const_mul a
  have hq := (tipUniversalSolution_hasDerivAt hn3 hn6 hξ).comp ξ hlin
  unfold tipAnalyticU tipAnalyticU1
  exact (HasDerivAt.const_mul a hq).congr_deriv (by ring)

theorem tipAnalyticU1_hasDerivAt {n a ξ : ℝ}
    (hn3 : 3 ≤ n) (hn6 : n ≤ 6) (hξ : |a * ξ| < 1 / 32) :
    HasDerivAt (tipAnalyticU1 n a) (tipAnalyticU2 n a ξ) ξ := by
  have hlin : HasDerivAt (fun x : ℝ => a * x) a ξ := by
    exact hasDerivAt_const_mul a
  have hq := (tipUniversalD1_hasDerivAt hn3 hn6 hξ).comp ξ hlin
  unfold tipAnalyticU1 tipAnalyticU2
  exact (HasDerivAt.const_mul (a ^ 2) hq).congr_deriv (by ring)

theorem tipAnalyticSolution_hasDerivAt {n a ξ : ℝ}
    (hn3 : 3 ≤ n) (hn6 : n ≤ 6) (hξ : |a * ξ| < 1 / 32) :
    HasDerivAt (tipAnalyticSolution n a) (tipAnalyticSolutionD1 n a ξ) ξ := by
  have hu := tipAnalyticU_hasDerivAt hn3 hn6 hξ
  unfold tipAnalyticSolution tipAnalyticSolutionD1 tipH tipHXi
  convert (hasDerivAt_const ξ (1 : ℝ)).add ((hasDerivAt_id ξ).mul hu) using 1
  all_goals try rfl
  all_goals simp only [id_eq]
  all_goals ring

theorem tipAnalyticSolutionD1_hasDerivAt {n a ξ : ℝ}
    (hn3 : 3 ≤ n) (hn6 : n ≤ 6) (hξ : |a * ξ| < 1 / 32) :
    HasDerivAt (tipAnalyticSolutionD1 n a) (tipAnalyticSolutionD2 n a ξ) ξ := by
  have hu := tipAnalyticU_hasDerivAt hn3 hn6 hξ
  have hu1 := tipAnalyticU1_hasDerivAt hn3 hn6 hξ
  unfold tipAnalyticSolutionD1 tipAnalyticSolutionD2 tipHXi tipHXiXi
  convert hu.add ((hasDerivAt_id ξ).mul hu1) using 1
  all_goals try rfl
  all_goals simp only [id_eq]
  all_goals ring

theorem tipAnalyticSolution_zero (n a : ℝ) :
    tipAnalyticSolution n a 0 = 1 := by
  simp [tipAnalyticSolution, tipH]

theorem tipAnalyticSolutionD1_zero (n a : ℝ) :
    tipAnalyticSolutionD1 n a 0 = a := by
  simp [tipAnalyticSolutionD1, tipAnalyticU, tipHXi,
    tipUniversalSolution_zero]

theorem tipAnalyticSolutionD2_zero {n a : ℝ} :
    tipAnalyticSolutionD2 n a 0 = 2 * tipQuadraticCoefficient n a := by
  have hd1 : tipUniversalD1 n 0 = tipSeriesCoeff n 1 := by
    unfold tipUniversalD1
    rw [tsum_eq_single 0]
    · simp [tipSeriesD1Term]
    · intro k hk
      simp [tipSeriesD1Term, zero_pow hk]
  rw [tipAnalyticSolutionD2, tipHXiXi]
  simp only [zero_mul, add_zero, tipAnalyticU1, mul_zero]
  rw [hd1, tipSeriesCoeff_one]
  unfold tipQuadraticCoefficient
  ring

theorem tipAnalyticU_regularizedODE {n a ξ : ℝ}
    (hn3 : 3 ≤ n) (hn6 : n ≤ 6) (hξ : |a * ξ| < 1 / 32) :
    regularizedTipResidual n ξ (tipAnalyticU n a ξ)
      (tipAnalyticU1 n a ξ) (tipAnalyticU2 n a ξ) = 0 := by
  have hq := tipUniversalSolution_regularizedODE hn3 hn6 hξ
  unfold regularizedTipResidual at hq ⊢
  unfold tipAnalyticU tipAnalyticU1 tipAnalyticU2
  linear_combination a ^ 2 * hq

/-- The restored analytic function solves the original polynomial family
equation, not merely its divided regularization, at every point of the
guaranteed interval and in particular at `ξ=0`. -/
theorem tipAnalyticSolution_familyResidual {n a ξ : ℝ}
    (hn3 : 3 ≤ n) (hn6 : n ≤ 6) (hξ : |a * ξ| < 1 / 32) :
    familyResidual n ξ (tipAnalyticSolution n a ξ)
      (tipAnalyticSolutionD1 n a ξ) (tipAnalyticSolutionD2 n a ξ) = 0 := by
  rw [tipAnalyticSolution, tipAnalyticSolutionD1, tipAnalyticSolutionD2,
    familyResidual_tip_factorization, tipAnalyticU_regularizedODE hn3 hn6 hξ,
    mul_zero]

theorem tipAnalyticU_analyticAt {n a : ℝ}
    (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    AnalyticAt ℝ (tipAnalyticU n a) 0 := by
  have hlin : AnalyticAt ℝ (fun ξ : ℝ => a * ξ) 0 := by fun_prop
  have hcomp := AnalyticAt.comp_of_eq (f := fun ξ : ℝ => a * ξ)
    (tipUniversalSolution_analyticAt hn3 hn6) hlin (by ring)
  have hconst : AnalyticAt ℝ (fun _ : ℝ => a) 0 := analyticAt_const
  unfold tipAnalyticU
  change AnalyticAt ℝ
    ((fun _ : ℝ => a) * (tipUniversalSolution n ∘ fun ξ : ℝ => a * ξ)) 0
  exact hconst.mul hcomp

theorem tipAnalyticSolution_analyticAt {n a : ℝ}
    (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    AnalyticAt ℝ (tipAnalyticSolution n a) 0 := by
  have hu := tipAnalyticU_analyticAt (n := n) (a := a) hn3 hn6
  unfold tipAnalyticSolution tipH
  fun_prop

/-- Taylor coefficients of the restored solution `h`; the coefficient at
order `k+1` is obtained from the universal coefficient at order `k`. -/
noncomputable def tipAnalyticTaylorCoeff (n a : ℝ) : ℕ → ℝ
  | 0 => 1
  | k + 1 => a ^ (k + 1) * tipSeriesCoeff n k

noncomputable def tipAnalyticTaylorTerm (n a ξ : ℝ) (k : ℕ) : ℝ :=
  tipAnalyticTaylorCoeff n a k * ξ ^ k

@[simp] theorem tipAnalyticTaylorCoeff_zero (n a : ℝ) :
    tipAnalyticTaylorCoeff n a 0 = 1 := by rw [tipAnalyticTaylorCoeff]

@[simp] theorem tipAnalyticTaylorCoeff_succ (n a : ℝ) (k : ℕ) :
    tipAnalyticTaylorCoeff n a (k + 1) =
      a ^ (k + 1) * tipSeriesCoeff n k := by rw [tipAnalyticTaylorCoeff]

theorem tipAnalyticTaylorCoeff_one (n a : ℝ) :
    tipAnalyticTaylorCoeff n a 1 = a := by
  simp [tipAnalyticTaylorCoeff]

theorem tipAnalyticTaylorCoeff_two (n a : ℝ) :
    tipAnalyticTaylorCoeff n a 2 = tipQuadraticCoefficient n a := by
  rw [show 2 = 1 + 1 by omega, tipAnalyticTaylorCoeff_succ,
    tipSeriesCoeff_one]
  unfold tipQuadraticCoefficient
  ring

theorem tipAnalyticTaylor_summable {n a ξ : ℝ}
    (hn3 : 3 ≤ n) (hn6 : n ≤ 6) (hξ : |a * ξ| < 1 / 32) :
    Summable (tipAnalyticTaylorTerm n a ξ) := by
  have hs := tipSeriesTerm_summable (n := n) (z := a * ξ) hn3 hn6 hξ
  have hscaled : Summable (fun k => (ξ * a) * tipSeriesTerm n (a * ξ) k) :=
    Summable.const_smul (ξ * a) hs
  have htail : Summable (fun k => tipAnalyticTaylorTerm n a ξ (k + 1)) := by
    apply hscaled.congr
    intro k
    rw [tipAnalyticTaylorTerm, tipAnalyticTaylorCoeff_succ, tipSeriesTerm,
      pow_succ, mul_pow]
    ring
  apply (summable_nat_add_iff 1).mp
  simpa only [Nat.add_comm] using htail

/-- The exact solution is equal to its complete Taylor series, with a
kernel-checked convergence interval `|a ξ| < 1/32`. -/
theorem tipAnalyticSolution_eq_taylor {n a ξ : ℝ}
    (hn3 : 3 ≤ n) (hn6 : n ≤ 6) (hξ : |a * ξ| < 1 / 32) :
    tipAnalyticSolution n a ξ = ∑' k, tipAnalyticTaylorTerm n a ξ k := by
  have hs := tipSeriesTerm_summable (n := n) (z := a * ξ) hn3 hn6 hξ
  have hall := tipAnalyticTaylor_summable (n := n) (a := a) (ξ := ξ) hn3 hn6 hξ
  calc
    tipAnalyticSolution n a ξ =
        1 + (ξ * a) * tipUniversalSolution n (a * ξ) := by
          unfold tipAnalyticSolution tipAnalyticU tipH
          ring
    _ = 1 + (ξ * a) * (∑' k, tipSeriesTerm n (a * ξ) k) := by
      rw [tipUniversalSolution_eq_tsum]
    _ = 1 + ∑' k, (ξ * a) * tipSeriesTerm n (a * ξ) k := by
      rw [hs.tsum_mul_left]
    _ = tipAnalyticTaylorTerm n a ξ 0 +
        ∑' k, tipAnalyticTaylorTerm n a ξ (k + 1) := by
      have htail : (∑' k, (ξ * a) * tipSeriesTerm n (a * ξ) k) =
          ∑' k, tipAnalyticTaylorTerm n a ξ (k + 1) := by
        apply tsum_congr
        intro k
        rw [tipAnalyticTaylorTerm, tipAnalyticTaylorCoeff_succ, tipSeriesTerm,
          pow_succ, mul_pow]
        ring
      rw [htail]
      simp [tipAnalyticTaylorTerm]
    _ = ∑' k, tipAnalyticTaylorTerm n a ξ k := hall.tsum_eq_zero_add.symm

/-- End-to-end local existence statement: the witnesses are analytic at the
tip, carry the prescribed initial jet, have the displayed first two
derivatives, and solve the original family equation on the explicit
convergence interval. -/
theorem exists_exact_analytic_tip_solution {n a : ℝ}
    (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    ∃ h h₁ h₂ : ℝ → ℝ,
      AnalyticAt ℝ h 0 ∧
      h 0 = 1 ∧ h₁ 0 = a ∧ h₂ 0 = 2 * tipQuadraticCoefficient n a ∧
      ∀ ξ, |a * ξ| < 1 / 32 →
        HasDerivAt h (h₁ ξ) ξ ∧
        HasDerivAt h₁ (h₂ ξ) ξ ∧
        familyResidual n ξ (h ξ) (h₁ ξ) (h₂ ξ) = 0 := by
  refine ⟨tipAnalyticSolution n a, tipAnalyticSolutionD1 n a,
    tipAnalyticSolutionD2 n a, tipAnalyticSolution_analyticAt hn3 hn6,
    tipAnalyticSolution_zero n a, tipAnalyticSolutionD1_zero n a,
    tipAnalyticSolutionD2_zero, ?_⟩
  intro ξ hξ
  exact ⟨tipAnalyticSolution_hasDerivAt hn3 hn6 hξ,
    tipAnalyticSolutionD1_hasDerivAt hn3 hn6 hξ,
    tipAnalyticSolution_familyResidual hn3 hn6 hξ⟩

end BryantVerification
