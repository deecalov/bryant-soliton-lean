import BryantVerification.BryantTailPoincareHigher

/-!
# Truth status of the canonical Bryant tail series

The all-orders Poincaré theorem is pointwise in every fixed truncation
order; it does not imply convergence as the truncation order tends to
infinity.  This file records the sharp facts currently proved in the kernel:

* a uniform Gevrey-1 upper bound for `3 ≤ n ≤ 6`;
* termination, entire convergence, and the exact branch `h(ξ) = 1 / ξ`
  in dimension five;
* factorial coefficient growth and radius zero for `3 ≤ n ≤ 4`.

Dimension six is deliberately not claimed below: finite exact computations
strongly suggest the same zero-radius conclusion, but the sign/convolution
estimate needed for an induction has not yet been kernel-closed.
-/

namespace BryantVerification

open Filter Set Asymptotics Polynomial
open scoped Topology BigOperators

set_option maxHeartbeats 1600000

private theorem scratch_choose_ge_left_of_pos_of_lt
    {r i : ℕ} (hi : 0 < i) (hir : i < r) :
    r ≤ r.choose i := by
  induction r using Nat.strong_induction_on generalizing i with
  | h r ih =>
      by_cases hi1 : i = 1
      · subst i
        simp
      by_cases hir1 : i + 1 = r
      · have hr : r = i + 1 := hir1.symm
        subst r
        simp
      · have hrpos : 0 < r := hi.trans hir
        have hrpred : r - 1 < r := by omega
        have hiPredPos : 0 < i - 1 := by omega
        have hiPredLt : i - 1 < r - 1 := by omega
        have hiLtPred : i < r - 1 := by omega
        have hleft := ih (r - 1) hrpred (i := i - 1) hiPredPos hiPredLt
        have hright := ih (r - 1) hrpred (i := i) hi hiLtPred
        rw [show r = (r - 1) + 1 by omega,
          show i = (i - 1) + 1 by omega,
          Nat.choose_succ_succ']
        calc
          r - 1 + 1 ≤ (r - 1) + (r - 1) := by omega
          _ ≤ (r - 1).choose (i - 1) + (r - 1).choose i :=
            Nat.add_le_add hleft hright
          _ = (r - 1).choose (i - 1) +
              (r - 1).choose (i - 1 + 1) := by
            (congr 2; omega)

private theorem scratch_factorial_mul_factorial_le_pred_factorial
    {r i : ℕ} (hi : 0 < i) (hir : i < r) :
    Nat.factorial i * Nat.factorial (r - i) ≤ Nat.factorial (r - 1) := by
  have hchoose := scratch_choose_ge_left_of_pos_of_lt hi hir
  have hmul := Nat.choose_mul_factorial_mul_factorial hir.le
  have hmul' : r.choose i *
      (Nat.factorial i * Nat.factorial (r - i)) = Nat.factorial r := by
    simpa [Nat.mul_assoc] using hmul
  have hprodPos : 0 < Nat.factorial i * Nat.factorial (r - i) := by positivity
  have hscaled : r * (Nat.factorial i * Nat.factorial (r - i)) ≤
      Nat.factorial r := by
    calc
      r * (Nat.factorial i * Nat.factorial (r - i)) ≤
          r.choose i * (Nat.factorial i * Nat.factorial (r - i)) :=
        Nat.mul_le_mul_right _ hchoose
      _ = Nat.factorial r := hmul'
  have hfacr : Nat.factorial r = r * Nat.factorial (r - 1) := by
    conv_lhs => rw [show r = (r - 1) + 1 by omega]
    rw [Nat.factorial_succ]
    (congr 1; omega)
  rw [hfacr] at hscaled
  exact Nat.le_of_mul_le_mul_left hscaled (hi.trans hir)

private noncomputable def scratchFactorialConvolution (r : ℕ) : ℝ :=
  ∑ i ∈ Finset.range (r + 1),
    (Nat.factorial i : ℝ) * (Nat.factorial (r - i) : ℝ)

private theorem scratch_factorialConvolution_le (r : ℕ) :
    scratchFactorialConvolution r ≤ 4 * (Nat.factorial r : ℝ) := by
  rcases r with _ | r
  · norm_num [scratchFactorialConvolution]
  let M : ℕ := r + 1
  have hterm : ∀ i ∈ Finset.range (M + 1),
      (Nat.factorial i : ℝ) * (Nat.factorial (M - i) : ℝ) ≤
        (Nat.factorial (M - 1) : ℝ) +
          (if i = 0 then (Nat.factorial M : ℝ) else 0) +
          (if i = M then (Nat.factorial M : ℝ) else 0) := by
    intro i hi
    have hiM : i ≤ M := Nat.le_of_lt_succ (Finset.mem_range.1 hi)
    by_cases hi0 : i = 0
    · subst i
      simp
    by_cases hiEq : i = M
    · subst i
      simp
    have hipos : 0 < i := Nat.pos_of_ne_zero hi0
    have hilt : i < M := lt_of_le_of_ne hiM hiEq
    have hnat := scratch_factorial_mul_factorial_le_pred_factorial hipos hilt
    simp [hi0, hiEq]
    exact_mod_cast hnat
  have hsum := Finset.sum_le_sum hterm
  simp only [scratchFactorialConvolution, M] at hsum ⊢
  rw [Finset.sum_add_distrib, Finset.sum_add_distrib] at hsum
  have hzeroMem : 0 ∈ Finset.range (r + 2) := by simp
  have hlastMem : r + 1 ∈ Finset.range (r + 2) := by simp
  rw [Finset.sum_ite_eq' (Finset.range (r + 2)) 0,
    Finset.sum_ite_eq' (Finset.range (r + 2)) (r + 1)] at hsum
  simp only [hzeroMem, hlastMem] at hsum
  simp only [Finset.sum_const, Finset.card_range, nsmul_eq_mul] at hsum
  push_cast at hsum
  rw [Nat.factorial_succ] at hsum ⊢
  push_cast at hsum ⊢
  have hfac : (0 : ℝ) < Nat.factorial r := by positivity
  nlinarith

private noncomputable def scratchTailJetWeight (n : ℝ) (i j : ℕ) : ℝ :=
  2 * (j * (j - 1) : ℕ) + 6 * j + (5 - n) - i * j

private theorem scratch_tailJetWeight_abs_le
    {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6)
    {r i j : ℕ} (hij : i + j = r) :
    |scratchTailJetWeight n i j| ≤ 4 * (r + 1 : ℝ) ^ 2 := by
  have hir : i ≤ r := by omega
  have hjr : j ≤ r := by omega
  have hjpred : j - 1 ≤ r := (Nat.sub_le j 1).trans hjr
  have hjmulNat : j * (j - 1) ≤ r * r :=
    Nat.mul_le_mul hjr hjpred
  have hijmulNat : i * j ≤ r * r := Nat.mul_le_mul hir hjr
  have hjmul : (j * (j - 1) : ℕ) ≤ (r * r : ℕ) := hjmulNat
  have hijmul : (i * j : ℕ) ≤ (r * r : ℕ) := hijmulNat
  have hirR : (i : ℝ) ≤ r := by exact_mod_cast hir
  have hjrR : (j : ℝ) ≤ r := by exact_mod_cast hjr
  have hjmulR : ((j * (j - 1) : ℕ) : ℝ) ≤ r * r := by
    exact_mod_cast hjmul
  have hijmulR : ((i * j : ℕ) : ℝ) ≤ r * r := by
    exact_mod_cast hijmul
  push_cast at hjmulR hijmulR
  rw [abs_le]
  constructor <;> dsimp [scratchTailJetWeight] <;> push_cast <;> nlinarith

private theorem scratch_abs_tailJetNonlinearCoefficient_le
    {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6)
    {a : ℕ → ℝ} {r : ℕ}
    (ha : ∀ k ≤ r,
      |a k| ≤ (16 : ℝ) ^ k * (Nat.factorial k : ℝ)) :
    |tailJetNonlinearCoefficient n a r| ≤
      16 * (r + 1 : ℝ) ^ 2 * (16 : ℝ) ^ r *
        (Nat.factorial r : ℝ) := by
  change |∑ i ∈ Finset.range (r + 1),
      scratchTailJetWeight n i (r - i) * a i * a (r - i)| ≤ _
  calc
    |∑ i ∈ Finset.range (r + 1),
        scratchTailJetWeight n i (r - i) * a i * a (r - i)| ≤
        ∑ i ∈ Finset.range (r + 1),
          |scratchTailJetWeight n i (r - i) * a i * a (r - i)| :=
      Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ i ∈ Finset.range (r + 1),
        4 * (r + 1 : ℝ) ^ 2 * (16 : ℝ) ^ r *
          ((Nat.factorial i : ℝ) * (Nat.factorial (r - i) : ℝ)) := by
      apply Finset.sum_le_sum
      intro i hi
      have hir : i ≤ r := Nat.le_of_lt_succ (Finset.mem_range.1 hi)
      have hjr : r - i ≤ r := Nat.sub_le r i
      have hw := scratch_tailJetWeight_abs_le hn3 hn6
        (r := r) (i := i) (j := r - i) (by omega)
      have hai := ha i hir
      have haj := ha (r - i) hjr
      rw [abs_mul, abs_mul]
      calc
        |scratchTailJetWeight n i (r - i)| * |a i| * |a (r - i)| ≤
            (4 * (r + 1 : ℝ) ^ 2) *
              ((16 : ℝ) ^ i * (Nat.factorial i : ℝ)) *
              ((16 : ℝ) ^ (r - i) *
                (Nat.factorial (r - i) : ℝ)) := by
          gcongr
        _ = 4 * (r + 1 : ℝ) ^ 2 * (16 : ℝ) ^ r *
            ((Nat.factorial i : ℝ) *
              (Nat.factorial (r - i) : ℝ)) := by
          have hpow : (16 : ℝ) ^ i * (16 : ℝ) ^ (r - i) =
              (16 : ℝ) ^ r := by
            rw [← pow_add, Nat.add_sub_of_le hir]
          rw [← hpow]
          ring
    _ = 4 * (r + 1 : ℝ) ^ 2 * (16 : ℝ) ^ r *
        scratchFactorialConvolution r := by
      simp only [scratchFactorialConvolution]
      rw [Finset.mul_sum]
    _ ≤ 4 * (r + 1 : ℝ) ^ 2 * (16 : ℝ) ^ r *
        (4 * (Nat.factorial r : ℝ)) := by
      gcongr
      exact scratch_factorialConvolution_le r
    _ = 16 * (r + 1 : ℝ) ^ 2 * (16 : ℝ) ^ r *
        (Nat.factorial r : ℝ) := by ring

/-- A concrete Gevrey-1 majorant. -/
private def ScratchGevreyOneBound (a : ℕ → ℝ) (C : ℝ) : Prop :=
  ∀ k, |a k| ≤ C ^ k * (Nat.factorial k : ℝ)

private theorem scratch_formalTailCoefficients_geveryOne
    {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    ScratchGevreyOneBound (formalTailCoefficients n) 16 := by
  intro k
  induction k using Nat.strong_induction_on with
  | h k ih =>
      cases k with
      | zero => simp
      | succ r =>
          have ha : ∀ j ≤ r,
              |formalTailCoefficients n j| ≤
                (16 : ℝ) ^ j * (Nat.factorial j : ℝ) := by
            intro j hj
            exact ih j (by omega)
          have hnum := scratch_abs_tailJetNonlinearCoefficient_le
            hn3 hn6 ha
          have hm : 1 ≤ n - 2 := by linarith
          have hrpos : (0 : ℝ) < r + 1 := by positivity
          have hdenpos : 0 < (n - 2) * (r + 1 : ℝ) :=
            mul_pos (by linarith) hrpos
          have hdenlower : (r + 1 : ℝ) ≤
              (n - 2) * (r + 1 : ℝ) := by
            nlinarith
          rw [formalTailCoefficients_succ, tailCoefficientStep,
            abs_div, abs_of_pos hdenpos]
          calc
            |tailJetNonlinearCoefficient n (formalTailCoefficients n) r| /
                ((n - 2) * (r + 1 : ℝ)) ≤
                (16 * (r + 1 : ℝ) ^ 2 * (16 : ℝ) ^ r *
                  (Nat.factorial r : ℝ)) /
                    ((n - 2) * (r + 1 : ℝ)) :=
              div_le_div_of_nonneg_right hnum hdenpos.le
            _ ≤ (16 * (r + 1 : ℝ) ^ 2 * (16 : ℝ) ^ r *
                  (Nat.factorial r : ℝ)) / (r + 1 : ℝ) :=
              div_le_div_of_nonneg_left (by positivity) hrpos hdenlower
            _ = (16 : ℝ) ^ (r + 1) *
                (Nat.factorial (r + 1) : ℝ) := by
              rw [Nat.factorial_succ, pow_succ]
              push_cast
              field_simp
              ring

private noncomputable def scratchFlatTailCoefficients : ℕ → ℝ :=
  fun k ↦ if k = 0 then 1 else 0

private theorem scratch_tailJetNonlinearCoefficient_five_flat (r : ℕ) :
    tailJetNonlinearCoefficient 5 scratchFlatTailCoefficients r = 0 := by
  unfold tailJetNonlinearCoefficient
  apply Finset.sum_eq_zero
  intro i hi
  have hir : i ≤ r := Nat.le_of_lt_succ (Finset.mem_range.1 hi)
  by_cases hi0 : i = 0
  · subst i
    by_cases hr0 : r = 0
    · subst r
      norm_num [scratchFlatTailCoefficients]
    · simp [scratchFlatTailCoefficients, hr0]
  · simp [scratchFlatTailCoefficients, hi0]

private theorem scratch_flatTailCoefficients_satisfies :
    SatisfiesFormalTailRecurrence 5 scratchFlatTailCoefficients := by
  rw [satisfiesFormalTailRecurrence_iff_steps (by norm_num)]
  constructor
  · simp [scratchFlatTailCoefficients]
  · intro r
    simp only [scratchFlatTailCoefficients, Nat.add_eq_zero_iff,
      Nat.one_ne_zero, and_false, tailCoefficientStep]
    rw [scratch_tailJetNonlinearCoefficient_five_flat]
    norm_num

private theorem scratch_satisfiesFormalTailRecurrence_unique
    {n : ℝ} (hn2 : n ≠ 2) {a b : ℕ → ℝ}
    (ha : SatisfiesFormalTailRecurrence n a)
    (hb : SatisfiesFormalTailRecurrence n b) :
    a = b := by
  have ha' := (satisfiesFormalTailRecurrence_iff_steps hn2 a).1 ha
  have hb' := (satisfiesFormalTailRecurrence_iff_steps hn2 b).1 hb
  funext k
  induction k using Nat.strong_induction_on with
  | h k ih =>
      cases k with
      | zero => rw [ha'.1, hb'.1]
      | succ r =>
          rw [ha'.2 r, hb'.2 r]
          apply tailCoefficientStep_congr_of_le
          intro j hj
          exact ih j (by omega)

private theorem scratch_formalTailCoefficients_five :
    formalTailCoefficients 5 = scratchFlatTailCoefficients := by
  exact scratch_satisfiesFormalTailRecurrence_unique (by norm_num)
    (formalTailCoefficients_satisfies (by norm_num))
    scratch_flatTailCoefficients_satisfies

private theorem scratch_formalTailPoincareSeries_five_hasSum (z : ℝ) :
    HasSum (fun k ↦ formalTailCoefficients 5 k * z ^ k) 1 := by
  rw [scratch_formalTailCoefficients_five]
  simpa +contextual [scratchFlatTailCoefficients, zero_pow] using
    (hasSum_ite_eq (0 : ℕ) (1 : ℝ))

private theorem scratch_formalTailSeries_five_radius_eq_top :
    (FormalMultilinearSeries.ofScalars ℝ
      (formalTailCoefficients 5)).radius = ⊤ := by
  rw [scratch_formalTailCoefficients_five]
  apply FormalMultilinearSeries.radius_eq_top_of_eventually_eq_zero
  filter_upwards [eventually_ge_atTop (1 : ℕ)] with k hk
  apply FormalMultilinearSeries.ofScalars_eq_zero_of_scalar_zero
  simp [scratchFlatTailCoefficients]
  omega

private theorem scratch_flatTail_familyResidual_five
    {ξ : ℝ} (hξ : ξ ≠ 0) :
    familyResidual 5 ξ (1 / ξ) (-1 / ξ ^ 2) (2 / ξ ^ 3) = 0 := by
  unfold familyResidual
  field_simp [hξ]
  ring

private theorem scratch_flatTail_firstIntegral_five
    {ξ : ℝ} (hξ : ξ ≠ 0) :
    bryantFirstIntegral 5 ξ (1 / ξ) (-1 / ξ ^ 2) = 1 := by
  unfold bryantFirstIntegral
  field_simp [hξ]
  ring

private theorem scratch_cast_mul_pred (j : ℕ) :
    ((j * (j - 1) : ℕ) : ℝ) = (j : ℝ) ^ 2 - j := by
  cases j with
  | zero => norm_num
  | succ j =>
      simp only [Nat.add_sub_cancel, Nat.cast_mul, Nat.cast_add,
        Nat.cast_one]
      ring

private noncomputable def scratchTailJetSymWeight (n : ℝ) (i j : ℕ) : ℝ :=
  scratchTailJetWeight n i j + scratchTailJetWeight n j i

private theorem scratch_tailJetSymWeight_formula
    (n : ℝ) {r i j : ℕ} (hij : i + j = r) :
    scratchTailJetSymWeight n i j =
      2 * ((i : ℝ) ^ 2 + (j : ℝ) ^ 2 - i * j) +
        4 * r + 2 * (5 - n) := by
  dsimp [scratchTailJetSymWeight, scratchTailJetWeight]
  rw [scratch_cast_mul_pred i, scratch_cast_mul_pred j]
  have hijR : (i : ℝ) + j = r := by exact_mod_cast hij
  nlinarith

private theorem scratch_tailJetSymWeight_lower
    {n : ℝ} (hn4 : n ≤ 4)
    {r i j : ℕ} (hij : i + j = r) :
    (r : ℝ) ^ 2 / 2 ≤ scratchTailJetSymWeight n i j := by
  rw [scratch_tailJetSymWeight_formula n hij]
  have hsquare : 0 ≤ ((i : ℝ) - j) ^ 2 := sq_nonneg _
  have hijR : (i : ℝ) + j = r := by exact_mod_cast hij
  nlinarith

private theorem scratch_tailJetNonlinearCoefficient_twice_eq_symSum
    (n : ℝ) (a : ℕ → ℝ) (r : ℕ) :
    2 * tailJetNonlinearCoefficient n a r =
      ∑ i ∈ Finset.range (r + 1),
        scratchTailJetSymWeight n i (r - i) * a i * a (r - i) := by
  let f : ℕ → ℝ := fun i ↦
    scratchTailJetWeight n i (r - i) * a i * a (r - i)
  let g : ℕ → ℝ := fun i ↦
    scratchTailJetWeight n (r - i) i * a (r - i) * a i
  have hreflect :
      (∑ i ∈ Finset.range (r + 1), g i) =
        ∑ i ∈ Finset.range (r + 1), f i := by
    rw [← Finset.sum_range_reflect f (r + 1)]
    apply Finset.sum_congr rfl
    intro i hi
    have hir : i ≤ r := Nat.le_of_lt_succ (Finset.mem_range.1 hi)
    dsimp [f, g]
    rw [Nat.sub_sub_self hir]
  change 2 * (∑ i ∈ Finset.range (r + 1), f i) = _
  calc
    2 * (∑ i ∈ Finset.range (r + 1), f i) =
        (∑ i ∈ Finset.range (r + 1), f i) +
          ∑ i ∈ Finset.range (r + 1), f i := by ring
    _ = (∑ i ∈ Finset.range (r + 1), f i) +
          ∑ i ∈ Finset.range (r + 1), g i := by rw [hreflect]
    _ = ∑ i ∈ Finset.range (r + 1), (f i + g i) := by
      rw [Finset.sum_add_distrib]
    _ = ∑ i ∈ Finset.range (r + 1),
        scratchTailJetSymWeight n i (r - i) * a i * a (r - i) := by
      apply Finset.sum_congr rfl
      intro i hi
      dsimp [f, g, scratchTailJetSymWeight]
      ring

private theorem scratch_tailCoefficientConvolution_lower
    {a : ℕ → ℝ} {r : ℕ} (hr : 0 < r)
    (ha0 : a 0 = 1) (ha : ∀ k ≤ r, 0 ≤ a k) :
    2 * a r ≤ ∑ i ∈ Finset.range (r + 1), a i * a (r - i) := by
  rw [Finset.sum_range_succ]
  have hprefix : a r ≤ ∑ i ∈ Finset.range r, a i * a (r - i) := by
    have hnonneg : ∀ i ∈ Finset.range r, 0 ≤ a i * a (r - i) := by
      intro i hi
      have hir : i ≤ r := (Nat.le_of_lt (Finset.mem_range.1 hi)).trans (by omega)
      exact mul_nonneg (ha i hir) (ha (r - i) (Nat.sub_le r i))
    have hzero : 0 ∈ Finset.range r := Finset.mem_range.2 hr
    have hsingle := Finset.single_le_sum hnonneg hzero
    simpa [ha0] using hsingle
  have hlast : a r * a (r - r) = a r := by simp [ha0]
  rw [hlast]
  linarith

private theorem scratch_tailJetNonlinearCoefficient_lower
    {n : ℝ} (hn4 : n ≤ 4) {a : ℕ → ℝ} {r : ℕ} (hr : 0 < r)
    (ha0 : a 0 = 1) (ha : ∀ k ≤ r, 0 ≤ a k) :
    (r : ℝ) ^ 2 / 2 * a r ≤ tailJetNonlinearCoefficient n a r := by
  have hterm : ∀ i ∈ Finset.range (r + 1),
      (r : ℝ) ^ 2 / 2 * (a i * a (r - i)) ≤
        scratchTailJetSymWeight n i (r - i) * a i * a (r - i) := by
    intro i hi
    have hir : i ≤ r := Nat.le_of_lt_succ (Finset.mem_range.1 hi)
    have hprod : 0 ≤ a i * a (r - i) :=
      mul_nonneg (ha i hir) (ha (r - i) (Nat.sub_le r i))
    simpa only [mul_assoc] using mul_le_mul_of_nonneg_right
      (scratch_tailJetSymWeight_lower hn4
        (r := r) (i := i) (j := r - i) (by omega)) hprod
  have hsum := Finset.sum_le_sum hterm
  rw [← Finset.mul_sum] at hsum
  have hconv := scratch_tailCoefficientConvolution_lower hr ha0 ha
  have hrSq : 0 ≤ (r : ℝ) ^ 2 / 2 := by positivity
  have hscaled : (r : ℝ) ^ 2 * a r ≤
      (r : ℝ) ^ 2 / 2 *
        (∑ i ∈ Finset.range (r + 1), a i * a (r - i)) := by
    have ht := mul_le_mul_of_nonneg_left hconv hrSq
    nlinarith
  rw [← scratch_tailJetNonlinearCoefficient_twice_eq_symSum n a r] at hsum
  nlinarith

private theorem scratch_formalTailCoefficients_one {n : ℝ} :
    formalTailCoefficients n 1 = (5 - n) / (n - 2) := by
  rw [show formalTailCoefficients n 1 =
      tailCoefficientStep n (formalTailCoefficients n) 0 by
        simpa using formalTailCoefficients_succ n 0]
  simp [tailCoefficientStep, tailJetNonlinearCoefficient,
    formalTailCoefficients_zero]

private theorem scratch_formalTailCoefficients_pos_of_three_le_four
    {n : ℝ} (hn3 : 3 ≤ n) (hn4 : n ≤ 4) :
    ∀ k, 0 < formalTailCoefficients n k := by
  intro k
  induction k using Nat.strong_induction_on with
  | h k ih =>
      cases k with
      | zero => simp
      | succ r =>
          by_cases hr0 : r = 0
          · subst r
            rw [scratch_formalTailCoefficients_one]
            exact div_pos (by linarith) (by linarith)
          · have hr : 0 < r := Nat.pos_of_ne_zero hr0
            have ha : ∀ j ≤ r, 0 ≤ formalTailCoefficients n j := by
              intro j hj
              exact (ih j (by omega)).le
            have hlow := scratch_tailJetNonlinearCoefficient_lower hn4 hr
              (formalTailCoefficients_zero n) ha
            have har : 0 < formalTailCoefficients n r := ih r (by omega)
            have hnum : 0 <
                tailJetNonlinearCoefficient n (formalTailCoefficients n) r := by
              have hrsq : 0 < (r : ℝ) ^ 2 := sq_pos_of_pos (by positivity)
              nlinarith
            rw [formalTailCoefficients_succ, tailCoefficientStep]
            exact div_pos hnum (mul_pos (by linarith) (by positivity))

private theorem scratch_formalTailCoefficients_step_lower
    {n : ℝ} (hn3 : 3 ≤ n) (hn4 : n ≤ 4) {r : ℕ} (hr : 0 < r) :
    (r : ℝ) / 8 * formalTailCoefficients n r ≤
      formalTailCoefficients n (r + 1) := by
  have hpos := scratch_formalTailCoefficients_pos_of_three_le_four hn3 hn4
  have ha : ∀ j ≤ r, 0 ≤ formalTailCoefficients n j := by
    intro j hj
    exact (hpos j).le
  have hlow := scratch_tailJetNonlinearCoefficient_lower hn4 hr
    (formalTailCoefficients_zero n) ha
  have har : 0 ≤ formalTailCoefficients n r := (hpos r).le
  have hdenpos : 0 < (n - 2) * (r + 1 : ℝ) :=
    mul_pos (by linarith) (by positivity)
  rw [formalTailCoefficients_succ, tailCoefficientStep]
  apply (le_div_iff₀ hdenpos).2
  calc
    (r : ℝ) / 8 * formalTailCoefficients n r *
          ((n - 2) * (r + 1 : ℝ)) ≤
        (r : ℝ) / 8 * formalTailCoefficients n r *
          (2 * (r + 1 : ℝ)) := by
      apply mul_le_mul_of_nonneg_left (by nlinarith)
      exact mul_nonneg (by positivity) har
    _ = ((r : ℝ) * formalTailCoefficients n r / 4) * (r + 1 : ℝ) := by
      ring
    _ ≤ ((r : ℝ) * formalTailCoefficients n r / 4) * (2 * r) := by
      apply mul_le_mul_of_nonneg_left
      · exact_mod_cast (show r + 1 ≤ 2 * r by omega)
      · exact div_nonneg (mul_nonneg (by positivity) har) (by norm_num)
    _ = (r : ℝ) ^ 2 / 2 * formalTailCoefficients n r := by ring
    _ ≤ tailJetNonlinearCoefficient n (formalTailCoefficients n) r := hlow

/-- In dimensions `3 ≤ n ≤ 4`, the canonical formal coefficients have an
explicit factorial lower bound.  In particular this formal series is not a
convergent power series away from the origin. -/
private theorem scratch_formalTailCoefficients_factorial_lower
    {n : ℝ} (hn3 : 3 ≤ n) (hn4 : n ≤ 4) :
    ∀ r : ℕ,
      (1 / 2 : ℝ) * (1 / 8 : ℝ) ^ r * (Nat.factorial r : ℝ) ≤
        formalTailCoefficients n (r + 1) := by
  intro r
  induction r with
  | zero =>
      norm_num only [pow_zero, Nat.factorial_zero, Nat.cast_one, mul_one]
      rw [scratch_formalTailCoefficients_one]
      apply (le_div_iff₀ (by linarith : 0 < n - 2)).2
      nlinarith
  | succ r ih =>
      have hstep := scratch_formalTailCoefficients_step_lower hn3 hn4
        (r := r + 1) (by omega)
      calc
        (1 / 2 : ℝ) * (1 / 8 : ℝ) ^ (r + 1) *
              (Nat.factorial (r + 1) : ℝ) =
            ((r + 1 : ℕ) : ℝ) / 8 *
              ((1 / 2 : ℝ) * (1 / 8 : ℝ) ^ r *
                (Nat.factorial r : ℝ)) := by
          rw [pow_succ, Nat.factorial_succ]
          push_cast
          ring
        _ ≤ ((r + 1 : ℕ) : ℝ) / 8 *
              formalTailCoefficients n (r + 1) := by
          exact mul_le_mul_of_nonneg_left ih (by positivity)
        _ ≤ formalTailCoefficients n ((r + 1) + 1) := hstep

private theorem scratch_formalTailCoefficients_ratio_tendsto_atTop
    {n : ℝ} (hn3 : 3 ≤ n) (hn4 : n ≤ 4) :
    Tendsto
      (fun r : ℕ ↦
        ‖formalTailCoefficients n (r + 1)‖ /
          ‖formalTailCoefficients n r‖)
      atTop atTop := by
  have hbase : Tendsto (fun r : ℕ ↦ (r : ℝ) / 8) atTop atTop :=
    (Filter.tendsto_div_const_atTop_of_pos (show (0 : ℝ) < 8 by norm_num)).2
      tendsto_natCast_atTop_atTop
  apply tendsto_atTop_mono' atTop _ hbase
  filter_upwards [eventually_ge_atTop (1 : ℕ)] with r hr
  have hpos := scratch_formalTailCoefficients_pos_of_three_le_four hn3 hn4
  have hstep := scratch_formalTailCoefficients_step_lower hn3 hn4
    (r := r) (by omega)
  rw [Real.norm_eq_abs, Real.norm_eq_abs, abs_of_pos (hpos (r + 1)),
    abs_of_pos (hpos r)]
  exact (le_div_iff₀ (hpos r)).2 hstep

/-- In dimensions `3 ≤ n ≤ 4`, the canonical scalar formal series has
radius of convergence exactly zero. -/
private theorem scratch_formalTailSeries_radius_eq_zero
    {n : ℝ} (hn3 : 3 ≤ n) (hn4 : n ≤ 4) :
    (FormalMultilinearSeries.ofScalars ℝ
      (formalTailCoefficients n)).radius = 0 := by
  exact FormalMultilinearSeries.ofScalars_radius_eq_zero_of_tendsto ℝ
    (formalTailCoefficients n)
    (scratch_formalTailCoefficients_ratio_tendsto_atTop hn3 hn4)

/-! ## Public truth-status API -/

/-- A coefficient sequence is Gevrey-1 with the concrete exponential
majorant `C`. -/
def GevreyOneBound (a : ℕ → ℝ) (C : ℝ) : Prop :=
  ∀ k, |a k| ≤ C ^ k * (Nat.factorial k : ℝ)

/-- Uniform, dimension-independent Gevrey-1 control on the canonical formal
tail coefficients throughout the geometric range `3 ≤ n ≤ 6`. -/
theorem formalTailCoefficients_gevreyOne
    {n : ℝ} (hn3 : 3 ≤ n) (hn6 : n ≤ 6) :
    GevreyOneBound (formalTailCoefficients n) 16 := by
  exact scratch_formalTailCoefficients_geveryOne hn3 hn6

/-- In dimension five the canonical recurrence terminates after its constant
coefficient. -/
theorem formalTailCoefficients_five_exact (k : ℕ) :
    formalTailCoefficients 5 k = if k = 0 then 1 else 0 := by
  rw [scratch_formalTailCoefficients_five]
  rfl

/-- The dimension-five formal series sums to `1` for every real argument. -/
theorem formalTailPoincareSeries_five_hasSum (z : ℝ) :
    HasSum (fun k ↦ formalTailCoefficients 5 k * z ^ k) 1 :=
  scratch_formalTailPoincareSeries_five_hasSum z

/-- Equivalently, the dimension-five scalar series is entire. -/
theorem formalTailSeries_five_radius_eq_top :
    (FormalMultilinearSeries.ofScalars ℝ
      (formalTailCoefficients 5)).radius = ⊤ :=
  scratch_formalTailSeries_five_radius_eq_top

/-- The exact dimension-five tail has the derivative used by the ODE
residual certificate. -/
theorem dimensionFiveExactTail_hasDerivAt
    {ξ : ℝ} (hξ : ξ ≠ 0) :
    HasDerivAt (fun x : ℝ ↦ 1 / x) (-1 / ξ ^ 2) ξ := by
  have hderiv : -1 / ξ ^ 2 = -(ξ ^ 2)⁻¹ := by ring
  rw [hderiv]
  simpa [one_div] using hasDerivAt_inv hξ

/-- The terminated dimension-five series gives the exact Bryant-family ODE
branch `h(ξ)=1/ξ` away from the singular coordinate `ξ=0`. -/
theorem dimensionFiveExactTail_familyResidual
    {ξ : ℝ} (hξ : ξ ≠ 0) :
    familyResidual 5 ξ (1 / ξ) (-1 / ξ ^ 2) (2 / ξ ^ 3) = 0 :=
  scratch_flatTail_familyResidual_five hξ

/-- The same exact dimension-five branch lies on first-integral level one. -/
theorem dimensionFiveExactTail_firstIntegral
    {ξ : ℝ} (hξ : ξ ≠ 0) :
    bryantFirstIntegral 5 ξ (1 / ξ) (-1 / ξ ^ 2) = 1 :=
  scratch_flatTail_firstIntegral_five hξ

/-- In dimensions three and four the coefficients have an explicit factorial
lower bound. -/
theorem formalTailCoefficients_factorial_lower
    {n : ℝ} (hn3 : 3 ≤ n) (hn4 : n ≤ 4) (r : ℕ) :
    (1 / 2 : ℝ) * (1 / 8 : ℝ) ^ r * (Nat.factorial r : ℝ) ≤
      formalTailCoefficients n (r + 1) :=
  scratch_formalTailCoefficients_factorial_lower hn3 hn4 r

/-- The successive coefficient-norm ratios in dimensions three and four
diverge to infinity. -/
theorem formalTailCoefficients_ratio_tendsto_atTop
    {n : ℝ} (hn3 : 3 ≤ n) (hn4 : n ≤ 4) :
    Tendsto
      (fun r : ℕ ↦
        ‖formalTailCoefficients n (r + 1)‖ /
          ‖formalTailCoefficients n r‖)
      atTop atTop :=
  scratch_formalTailCoefficients_ratio_tendsto_atTop hn3 hn4

/-- Thus the canonical scalar formal series has radius exactly zero in
dimensions three and four.  The all-orders Poincaré expansion is therefore
asymptotic, not a convergent Taylor series in `1/ξ`. -/
theorem formalTailSeries_radius_eq_zero_of_three_le_four
    {n : ℝ} (hn3 : 3 ≤ n) (hn4 : n ≤ 4) :
    (FormalMultilinearSeries.ofScalars ℝ
      (formalTailCoefficients n)).radius = 0 :=
  scratch_formalTailSeries_radius_eq_zero hn3 hn4

/-- Exact remaining dimension-six statement.  This is a proposition, not a
postulate or theorem: proving it requires the missing sign/convolution estimate
for the nonlinear recurrence. -/
def DimensionSixTailRatioDiverges : Prop :=
  Tendsto
    (fun r : ℕ ↦
      ‖formalTailCoefficients 6 (r + 1)‖ /
        ‖formalTailCoefficients 6 r‖)
    atTop atTop

/-- The isolated dimension-six obligation is sufficient for zero radius. -/
theorem formalTailSeries_six_radius_eq_zero_of_ratioDiverges
    (h : DimensionSixTailRatioDiverges) :
    (FormalMultilinearSeries.ofScalars ℝ
      (formalTailCoefficients 6)).radius = 0 := by
  exact FormalMultilinearSeries.ofScalars_radius_eq_zero_of_tendsto ℝ
    (formalTailCoefficients 6) h

#print axioms formalTailCoefficients_gevreyOne
#print axioms formalTailPoincareSeries_five_hasSum
#print axioms formalTailSeries_five_radius_eq_top
#print axioms dimensionFiveExactTail_hasDerivAt
#print axioms dimensionFiveExactTail_familyResidual
#print axioms dimensionFiveExactTail_firstIntegral
#print axioms formalTailCoefficients_factorial_lower
#print axioms formalTailSeries_radius_eq_zero_of_three_le_four
#print axioms formalTailSeries_six_radius_eq_zero_of_ratioDiverges

end BryantVerification
