import BryantVerification.BryantTailConvergence

/-!
# The dimension-six Bryant tail is divergent

This file closes the dimension-six obligation isolated in
`BryantTailConvergence`.  If `a` denotes the canonical formal tail
coefficients and `b k = -a k` for positive `k`, the proof establishes the
sharp elementary ratio bound

`(r / 2) * b r ≤ b (r + 1)` for every positive `r`.

Consequently the successive coefficient-norm ratios tend to infinity and
the scalar formal series has radius zero.
-/

namespace BryantVerification

open Filter Set Asymptotics Polynomial
open scoped Topology BigOperators

set_option maxHeartbeats 3200000

private noncomputable def sixMagnitude (k : ℕ) : ℝ :=
  if k = 0 then 1 else -formalTailCoefficients 6 k

@[simp] private theorem sixMagnitude_zero : sixMagnitude 0 = 1 := by
  simp [sixMagnitude]

private theorem sixMagnitude_of_pos {k : ℕ} (hk : 0 < k) :
    sixMagnitude k = -formalTailCoefficients 6 k := by
  simp [sixMagnitude, Nat.ne_of_gt hk]

private theorem formalTailCoefficients_six_of_pos {k : ℕ} (hk : 0 < k) :
    formalTailCoefficients 6 k = -sixMagnitude k := by
  rw [sixMagnitude_of_pos hk]
  ring

private noncomputable def sixSymWeight (r i : ℕ) : ℝ :=
  2 * ((i : ℝ) ^ 2 + ((r - i : ℕ) : ℝ) ^ 2 -
      (i : ℝ) * (r - i : ℕ)) + 4 * r - 2

private noncomputable def sixRawWeight (i j : ℕ) : ℝ :=
  2 * (j * (j - 1) : ℕ) + 6 * j + (5 - 6) - i * j

private noncomputable def sixInterior (r : ℕ) : ℝ :=
  ∑ i ∈ Finset.Icc 1 (r - 1),
    sixSymWeight r i * sixMagnitude i * sixMagnitude (r - i)

private theorem cast_mul_pred (j : ℕ) :
    ((j * (j - 1) : ℕ) : ℝ) = (j : ℝ) ^ 2 - j := by
  cases j with
  | zero => norm_num
  | succ j =>
      simp only [Nat.add_sub_cancel, Nat.cast_mul, Nat.cast_add,
        Nat.cast_one]
      ring

private theorem six_sym_weight_formula {r i : ℕ} (hi : i ≤ r) :
    sixRawWeight i (r - i) + sixRawWeight (r - i) i =
      sixSymWeight r i := by
  unfold sixRawWeight
  rw [cast_mul_pred i, cast_mul_pred (r - i)]
  have hir : ((i : ℕ) : ℝ) + (r - i : ℕ) = r := by
    exact_mod_cast Nat.add_sub_of_le hi
  dsimp [sixSymWeight]
  nlinarith

private theorem six_twice_nonlinear_eq_sym_sum (r : ℕ) :
    2 * tailJetNonlinearCoefficient 6 (formalTailCoefficients 6) r =
      ∑ i ∈ Finset.range (r + 1),
        sixSymWeight r i * formalTailCoefficients 6 i *
          formalTailCoefficients 6 (r - i) := by
  let a := formalTailCoefficients 6
  let f : ℕ → ℝ := fun i ↦
    sixRawWeight i (r - i) * a i * a (r - i)
  let g : ℕ → ℝ := fun i ↦
    sixRawWeight (r - i) i * a (r - i) * a i
  have hreflect :
      (∑ i ∈ Finset.range (r + 1), g i) =
        ∑ i ∈ Finset.range (r + 1), f i := by
    rw [← Finset.sum_range_reflect f (r + 1)]
    apply Finset.sum_congr rfl
    intro i hi
    have hir : i ≤ r := Nat.le_of_lt_succ (Finset.mem_range.1 hi)
    dsimp [f, g]
    rw [Nat.sub_sub_self hir]
  change 2 * (∑ i ∈ Finset.range (r + 1),
      sixRawWeight i (r - i) * a i * a (r - i)) = _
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
        sixSymWeight r i * a i * a (r - i) := by
      apply Finset.sum_congr rfl
      intro i hi
      have hir : i ≤ r := Nat.le_of_lt_succ (Finset.mem_range.1 hi)
      dsimp [f, g]
      rw [← six_sym_weight_formula hir]
      ring

private theorem six_full_sum_split {r : ℕ} (hr : 0 < r) :
    (∑ i ∈ Finset.range (r + 1),
        sixSymWeight r i * formalTailCoefficients 6 i *
          formalTailCoefficients 6 (r - i)) =
      -2 * (2 * (r : ℝ) ^ 2 + 4 * r - 2) * sixMagnitude r +
        sixInterior r := by
  let F : ℕ → ℝ := fun i ↦
    sixSymWeight r i * formalTailCoefficients 6 i *
      formalTailCoefficients 6 (r - i)
  have hset : Finset.range (r + 1) =
      insert 0 (insert r (Finset.Icc 1 (r - 1))) := by
    ext i
    simp only [Finset.mem_range, Finset.mem_insert, Finset.mem_Icc]
    omega
  have hzero : 0 ∉ insert r (Finset.Icc 1 (r - 1)) := by
    simp only [Finset.mem_insert, Finset.mem_Icc, not_or]
    omega
  have hrnot : r ∉ Finset.Icc 1 (r - 1) := by
    simp
    omega
  change (∑ i ∈ Finset.range (r + 1), F i) = _
  rw [hset, Finset.sum_insert hzero, Finset.sum_insert hrnot]
  have hFzero : F 0 =
      -(2 * (r : ℝ) ^ 2 + 4 * r - 2) * sixMagnitude r := by
    dsimp [F, sixSymWeight]
    rw [formalTailCoefficients_zero,
      formalTailCoefficients_six_of_pos hr]
    simp
    ring
  have hFr : F r =
      -(2 * (r : ℝ) ^ 2 + 4 * r - 2) * sixMagnitude r := by
    dsimp [F]
    rw [Nat.sub_self, formalTailCoefficients_six_of_pos hr,
      formalTailCoefficients_zero]
    simp [sixSymWeight]
    ring
  rw [hFzero, hFr]
  have hinterior :
      (∑ i ∈ Finset.Icc 1 (r - 1), F i) = sixInterior r := by
    unfold sixInterior
    apply Finset.sum_congr rfl
    intro i hi
    have hi1 : 1 ≤ i := (Finset.mem_Icc.1 hi).1
    have hir1 : i ≤ r - 1 := (Finset.mem_Icc.1 hi).2
    have hipos : 0 < i := by omega
    have hir : i < r := by omega
    have hripos : 0 < r - i := Nat.sub_pos_of_lt hir
    dsimp [F]
    rw [formalTailCoefficients_six_of_pos hipos,
      formalTailCoefficients_six_of_pos hripos]
    ring
  rw [hinterior]
  ring

private theorem six_recurrence {r : ℕ} (hr : 0 < r) :
    sixMagnitude (r + 1) =
      ((2 * (r : ℝ) ^ 2 + 4 * r - 2) * sixMagnitude r -
        sixInterior r / 2) / (4 * (r + 1 : ℝ)) := by
  have htwice := six_twice_nonlinear_eq_sym_sum r
  rw [six_full_sum_split hr] at htwice
  have hnonlinear :
      tailJetNonlinearCoefficient 6 (formalTailCoefficients 6) r =
        -(2 * (r : ℝ) ^ 2 + 4 * r - 2) * sixMagnitude r +
          sixInterior r / 2 := by
    linarith
  rw [sixMagnitude_of_pos (by omega), formalTailCoefficients_succ,
    tailCoefficientStep, hnonlinear]
  norm_num
  ring

private theorem sixMagnitude_one : sixMagnitude 1 = 1 / 4 := by
  norm_num [sixMagnitude, formalTailCoefficients_succ, tailCoefficientStep,
    tailJetNonlinearCoefficient]

private theorem sixMagnitude_two : sixMagnitude 2 = 1 / 8 := by
  rw [show (2 : ℕ) = 1 + 1 by norm_num, six_recurrence (by norm_num)]
  norm_num [sixInterior, sixSymWeight, sixMagnitude_one]

private theorem sixMagnitude_three : sixMagnitude 3 = 1 / 8 := by
  rw [show (3 : ℕ) = 2 + 1 by norm_num, six_recurrence (by norm_num)]
  norm_num [sixInterior, sixSymWeight, sixMagnitude_one, sixMagnitude_two]

private theorem sixMagnitude_four : sixMagnitude 4 = 3 / 16 := by
  rw [show (4 : ℕ) = 3 + 1 by norm_num, six_recurrence (by norm_num)]
  have hIcc : Finset.Icc 1 2 = {1, 2} := by decide
  simp only [sixInterior]
  rw [hIcc]
  norm_num [sixInterior, sixSymWeight, sixMagnitude_one, sixMagnitude_two,
    sixMagnitude_three]

private theorem sixMagnitude_five : sixMagnitude 5 = 97 / 256 := by
  rw [show (5 : ℕ) = 4 + 1 by norm_num, six_recurrence (by norm_num)]
  have hIcc : Finset.Icc 1 3 = {1, 2, 3} := by decide
  simp only [sixInterior]
  rw [hIcc]
  norm_num [sixInterior, sixSymWeight, sixMagnitude_one, sixMagnitude_two,
    sixMagnitude_three, sixMagnitude_four]

private theorem sixMagnitude_six : sixMagnitude 6 = 495 / 512 := by
  rw [show (6 : ℕ) = 5 + 1 by norm_num, six_recurrence (by norm_num)]
  have hIcc : Finset.Icc 1 4 = {1, 2, 3, 4} := by decide
  simp only [sixInterior]
  rw [hIcc]
  norm_num [sixInterior, sixSymWeight, sixMagnitude_one, sixMagnitude_two,
    sixMagnitude_three, sixMagnitude_four, sixMagnitude_five]

private def SixGoodUpTo (R : ℕ) : Prop :=
  ∀ k, 1 ≤ k → k ≤ R →
    0 < sixMagnitude k ∧
      (k : ℝ) / 2 * sixMagnitude k ≤ sixMagnitude (k + 1) ∧
      sixMagnitude (k + 1) ≤ (k + 1 : ℝ) / 2 * sixMagnitude k

private theorem six_good_five : SixGoodUpTo 5 := by
  intro k hk hk5
  interval_cases k <;>
    norm_num [sixMagnitude_one, sixMagnitude_two, sixMagnitude_three,
      sixMagnitude_four, sixMagnitude_five, sixMagnitude_six]

private theorem sixSymWeight_nonneg
    {r i : ℕ} (hr : 1 ≤ r) (hi : i ≤ r) :
    0 ≤ sixSymWeight r i := by
  have hcast : ((r - i : ℕ) : ℝ) = (r : ℝ) - i := by
    exact Nat.cast_sub hi
  have hsq1 : 0 ≤ ((i : ℝ) - (r - i : ℕ)) ^ 2 := sq_nonneg _
  have hsqi : 0 ≤ (i : ℝ) ^ 2 := sq_nonneg _
  have hsqj : 0 ≤ ((r - i : ℕ) : ℝ) ^ 2 := sq_nonneg _
  have hrR : (1 : ℝ) ≤ r := by exact_mod_cast hr
  dsimp [sixSymWeight]
  nlinarith

private theorem sixSymWeight_le_edge
    {r i : ℕ} (hi1 : 1 ≤ i) (hir : i ≤ r - 1) :
    sixSymWeight r i ≤ 2 * (r : ℝ) ^ 2 - 2 * r + 4 := by
  have hir' : i ≤ r := hir.trans (Nat.sub_le r 1)
  have hcast : ((r - i : ℕ) : ℝ) = (r : ℝ) - i := by
    exact Nat.cast_sub hir'
  have hiR : (1 : ℝ) ≤ i := by exact_mod_cast hi1
  have hrone : 1 ≤ r := by omega
  have hirR0 : (i : ℝ) ≤ (r - 1 : ℕ) := by exact_mod_cast hir
  have hr1cast : ((r - 1 : ℕ) : ℝ) = (r : ℝ) - 1 :=
    by simpa using (Nat.cast_sub hrone : ((r - 1 : ℕ) : ℝ) = _)
  rw [hr1cast] at hirR0
  have hprod : 0 ≤ ((i : ℝ) - 1) * ((r : ℝ) - 1 - i) :=
    mul_nonneg (by linarith) (by linarith)
  dsimp [sixSymWeight]
  nlinarith

private theorem six_product_shift
    {R i j : ℕ} (hgood : SixGoodUpTo (R - 1))
    (hi : 2 ≤ i) (hij : i ≤ j) (hsum : i + j = R) :
    sixMagnitude i * sixMagnitude j ≤
      sixMagnitude (i - 1) * sixMagnitude (j + 1) := by
  have hiPredPos : 1 ≤ i - 1 := by omega
  have hiPredR : i - 1 ≤ R - 1 := by omega
  have hjPos : 1 ≤ j := by omega
  have hjR : j ≤ R - 1 := by omega
  have hupper := (hgood (i - 1) hiPredPos hiPredR).2.2
  have hlower := (hgood j hjPos hjR).2.1
  have hjnonneg := (hgood j hjPos hjR).1.le
  have hiprednonneg := (hgood (i - 1) hiPredPos hiPredR).1.le
  have hiPredSucc : i - 1 + 1 = i := by omega
  rw [hiPredSucc] at hupper
  have hiCast : ((i - 1 : ℕ) : ℝ) + 1 = (i : ℝ) := by
    rw [Nat.cast_sub (by omega : 1 ≤ i)]
    push_cast
    ring
  rw [hiCast] at hupper
  have hijR : (i : ℝ) ≤ j := by exact_mod_cast hij
  calc
    sixMagnitude i * sixMagnitude j ≤
        ((i : ℝ) / 2 * sixMagnitude (i - 1)) * sixMagnitude j :=
      mul_le_mul_of_nonneg_right hupper hjnonneg
    _ ≤ ((j : ℝ) / 2 * sixMagnitude (i - 1)) * sixMagnitude j := by
      gcongr
    _ = sixMagnitude (i - 1) *
        ((j : ℝ) / 2 * sixMagnitude j) := by ring
    _ ≤ sixMagnitude (i - 1) * sixMagnitude (j + 1) :=
      mul_le_mul_of_nonneg_left hlower hiprednonneg

private theorem six_product_le_edge_two_aux
    {R i j : ℕ} (hgood : SixGoodUpTo (R - 1))
    (hi : 2 ≤ i) (hij : i ≤ j) (hsum : i + j = R) :
    sixMagnitude i * sixMagnitude j ≤
      sixMagnitude 2 * sixMagnitude (R - 2) := by
  induction i using Nat.strong_induction_on generalizing j with
  | h i ih =>
      by_cases hi2 : i = 2
      · subst i
        have hj : j = R - 2 := by omega
        subst j
        exact le_rfl
      · have hi3 : 3 ≤ i := by omega
        have hshift := six_product_shift hgood hi hij hsum
        calc
          sixMagnitude i * sixMagnitude j ≤
              sixMagnitude (i - 1) * sixMagnitude (j + 1) := hshift
          _ ≤ sixMagnitude 2 * sixMagnitude (R - 2) := by
            apply ih (i - 1) (by omega) (j := j + 1)
            · omega
            · omega
            · omega

private theorem six_product_le_edge_two
    {R i : ℕ} (hgood : SixGoodUpTo (R - 1))
    (hi : 2 ≤ i) (hir : i ≤ R - 2) :
    sixMagnitude i * sixMagnitude (R - i) ≤
      sixMagnitude 2 * sixMagnitude (R - 2) := by
  have hiR : i ≤ R := hir.trans (Nat.sub_le R 2)
  have hjpos : 2 ≤ R - i := by omega
  by_cases hij : i ≤ R - i
  · exact six_product_le_edge_two_aux hgood hi hij (by omega)
  · have hji : R - i ≤ i := by omega
    have haux := six_product_le_edge_two_aux hgood hjpos hji (by omega)
    simpa [mul_comm] using haux

private theorem six_endpoint_product_scaled
    {R : ℕ} (hR : 3 ≤ R) (hgood : SixGoodUpTo (R - 1)) :
    2 * ((R - 1 : ℕ) : ℝ) *
        (sixMagnitude 1 * sixMagnitude (R - 1)) ≤ sixMagnitude R := by
  have hlow := (hgood (R - 1) (by omega) (by omega)).2.1
  have hsucc : R - 1 + 1 = R := by omega
  rw [hsucc] at hlow
  rw [sixMagnitude_one]
  norm_num
  calc
    2 * ((R - 1 : ℕ) : ℝ) *
        ((1 : ℝ) / 4 * sixMagnitude (R - 1)) =
        ((R - 1 : ℕ) : ℝ) / 2 * sixMagnitude (R - 1) := by ring
    _ ≤ sixMagnitude R := hlow

private theorem six_middle_product_scaled
    {R i : ℕ} (hR : 4 ≤ R) (hgood : SixGoodUpTo (R - 1))
    (hi : 2 ≤ i) (hir : i ≤ R - 2) :
    2 * ((R - 1 : ℕ) : ℝ) * ((R - 2 : ℕ) : ℝ) *
        (sixMagnitude i * sixMagnitude (R - i)) ≤ sixMagnitude R := by
  have hedge := six_product_le_edge_two hgood hi hir
  rw [sixMagnitude_two] at hedge
  have hR2pos : 1 ≤ R - 2 := by omega
  have hR2le : R - 2 ≤ R - 1 := by omega
  have hR1pos : 1 ≤ R - 1 := by omega
  have hlow2 := (hgood (R - 2) hR2pos hR2le).2.1
  have hlow1 := (hgood (R - 1) hR1pos (by omega)).2.1
  have hsucc2 : R - 2 + 1 = R - 1 := by omega
  have hsucc1 : R - 1 + 1 = R := by omega
  rw [hsucc2] at hlow2
  rw [hsucc1] at hlow1
  have hR1nonneg : 0 ≤ ((R - 1 : ℕ) : ℝ) / 2 := by positivity
  have hscaled := mul_le_mul_of_nonneg_left hlow2 hR1nonneg
  have hchain :
      ((R - 1 : ℕ) : ℝ) * ((R - 2 : ℕ) : ℝ) / 4 *
          sixMagnitude (R - 2) ≤ sixMagnitude R := by
    calc
      ((R - 1 : ℕ) : ℝ) * ((R - 2 : ℕ) : ℝ) / 4 *
          sixMagnitude (R - 2) =
          ((R - 1 : ℕ) : ℝ) / 2 *
            (((R - 2 : ℕ) : ℝ) / 2 * sixMagnitude (R - 2)) := by ring
      _ ≤ ((R - 1 : ℕ) : ℝ) / 2 * sixMagnitude (R - 1) := hscaled
      _ ≤ sixMagnitude R := hlow1
  have hDnonneg :
      0 ≤ 2 * ((R - 1 : ℕ) : ℝ) * ((R - 2 : ℕ) : ℝ) := by positivity
  have hedgeScaled := mul_le_mul_of_nonneg_left hedge hDnonneg
  calc
    2 * ((R - 1 : ℕ) : ℝ) * ((R - 2 : ℕ) : ℝ) *
        (sixMagnitude i * sixMagnitude (R - i)) ≤
        2 * ((R - 1 : ℕ) : ℝ) * ((R - 2 : ℕ) : ℝ) *
          (1 / 8 * sixMagnitude (R - 2)) := hedgeScaled
    _ = ((R - 1 : ℕ) : ℝ) * ((R - 2 : ℕ) : ℝ) / 4 *
          sixMagnitude (R - 2) := by ring
    _ ≤ sixMagnitude R := hchain

private theorem sixMagnitude_pos_of_good
    {R : ℕ} (hR : 2 ≤ R) (hgood : SixGoodUpTo (R - 1)) :
    0 < sixMagnitude R := by
  have hprev := hgood (R - 1) (by omega) (by omega)
  have hsucc : R - 1 + 1 = R := by omega
  have hlow := hprev.2.1
  rw [hsucc] at hlow
  have hRpred : 0 < R - 1 := by omega
  have hfactor : (0 : ℝ) < ((R - 1 : ℕ) : ℝ) / 2 :=
    div_pos (by exact_mod_cast hRpred) (by norm_num)
  exact (mul_pos hfactor hprev.1).trans_le hlow

private theorem sixInterior_nonneg
    {R : ℕ} (hR : 2 ≤ R) (hgood : SixGoodUpTo (R - 1)) :
    0 ≤ sixInterior R := by
  unfold sixInterior
  apply Finset.sum_nonneg
  intro i hi
  have hi1 : 1 ≤ i := (Finset.mem_Icc.1 hi).1
  have hir : i ≤ R - 1 := (Finset.mem_Icc.1 hi).2
  have hiR : i ≤ R := hir.trans (Nat.sub_le R 1)
  have hj1 : 1 ≤ R - i := by omega
  have hjR : R - i ≤ R - 1 := by omega
  have hwi : 0 ≤ sixSymWeight R i :=
    sixSymWeight_nonneg (by omega) hiR
  exact mul_nonneg (mul_nonneg hwi (hgood i hi1 hir).1.le)
    (hgood (R - i) hj1 hjR).1.le

private theorem six_scalar_budget {R : ℕ} (hR : 4 ≤ R) :
    2 * ((2 * (R : ℝ) ^ 2 - 2 * R + 4) /
        (2 * ((R - 1 : ℕ) : ℝ))) +
      ((R - 3 : ℕ) : ℝ) *
        ((2 * (R : ℝ) ^ 2 - 2 * R + 4) /
          (2 * ((R - 1 : ℕ) : ℝ) * ((R - 2 : ℕ) : ℝ))) ≤
      4 * ((R - 1 : ℕ) : ℝ) := by
  have hR1 : 1 ≤ R := by omega
  have hR2 : 2 ≤ R := by omega
  have hR3 : 3 ≤ R := by omega
  rw [Nat.cast_sub hR1, Nat.cast_sub hR2, Nat.cast_sub hR3]
  push_cast
  have hRR : (4 : ℝ) ≤ R := by exact_mod_cast hR
  have h1 : (0 : ℝ) < R - 1 := by linarith
  have h2 : (0 : ℝ) < R - 2 := by linarith
  have hpoly : 0 ≤ (R : ℝ) ^ 2 - 3 * R - 2 := by
    nlinarith [mul_nonneg (show (0 : ℝ) ≤ R - 4 by linarith)
      (show (0 : ℝ) ≤ R + 1 by linarith)]
  field_simp
  nlinarith [mul_nonneg (show (0 : ℝ) ≤ R - 3 by linarith) hpoly]

private theorem sixInterior_le
    {R : ℕ} (hR : 4 ≤ R) (hgood : SixGoodUpTo (R - 1)) :
    sixInterior R ≤ 4 * ((R - 1 : ℕ) : ℝ) * sixMagnitude R := by
  let S : ℝ := 2 * (R : ℝ) ^ 2 - 2 * R + 4
  let D₁ : ℝ := 2 * ((R - 1 : ℕ) : ℝ)
  let D₂ : ℝ :=
    2 * ((R - 1 : ℕ) : ℝ) * ((R - 2 : ℕ) : ℝ)
  let F : ℕ → ℝ := fun i ↦
    sixSymWeight R i * sixMagnitude i * sixMagnitude (R - i)
  let B₁ : ℝ := S * sixMagnitude R / D₁
  let B₂ : ℝ := S * sixMagnitude R / D₂
  have hRpos : 0 < sixMagnitude R := sixMagnitude_pos_of_good (by omega) hgood
  have hD1 : 0 < D₁ := by
    dsimp [D₁]
    have : 0 < R - 1 := by omega
    positivity
  have hD2 : 0 < D₂ := by
    dsimp [D₂]
    have h1 : 0 < R - 1 := by omega
    have h2 : 0 < R - 2 := by omega
    positivity
  have hprodEnd := six_endpoint_product_scaled (R := R) (by omega) hgood
  have hweightOne : sixSymWeight R 1 ≤ S := by
    exact sixSymWeight_le_edge (by omega) (by omega)
  have hweightOneNonneg : 0 ≤ sixSymWeight R 1 :=
    sixSymWeight_nonneg (by omega) (by omega)
  have htermOne : F 1 ≤ B₁ := by
    apply (le_div_iff₀ hD1).2
    calc
      F 1 * D₁ = sixSymWeight R 1 *
          (D₁ * (sixMagnitude 1 * sixMagnitude (R - 1))) := by
        dsimp [F]
        rw [show R - 1 = R - 1 by rfl]
        ring
      _ ≤ sixSymWeight R 1 * sixMagnitude R :=
        mul_le_mul_of_nonneg_left hprodEnd hweightOneNonneg
      _ ≤ S * sixMagnitude R :=
        mul_le_mul_of_nonneg_right hweightOne hRpos.le
  have hRsub : R - (R - 1) = 1 := by omega
  have hweightLast : sixSymWeight R (R - 1) ≤ S := by
    exact sixSymWeight_le_edge (by omega) (by omega)
  have hweightLastNonneg : 0 ≤ sixSymWeight R (R - 1) :=
    sixSymWeight_nonneg (by omega) (by omega)
  have htermLast : F (R - 1) ≤ B₁ := by
    apply (le_div_iff₀ hD1).2
    calc
      F (R - 1) * D₁ = sixSymWeight R (R - 1) *
          (D₁ * (sixMagnitude 1 * sixMagnitude (R - 1))) := by
        dsimp [F]
        rw [hRsub]
        ring
      _ ≤ sixSymWeight R (R - 1) * sixMagnitude R :=
        mul_le_mul_of_nonneg_left hprodEnd hweightLastNonneg
      _ ≤ S * sixMagnitude R :=
        mul_le_mul_of_nonneg_right hweightLast hRpos.le
  have htermMiddle : ∀ i ∈ Finset.Icc 2 (R - 2), F i ≤ B₂ := by
    intro i hi
    have hi2 : 2 ≤ i := (Finset.mem_Icc.1 hi).1
    have hir2 : i ≤ R - 2 := (Finset.mem_Icc.1 hi).2
    have hweight : sixSymWeight R i ≤ S :=
      sixSymWeight_le_edge (by omega) (by omega)
    have hweightNonneg : 0 ≤ sixSymWeight R i :=
      sixSymWeight_nonneg (by omega) (by omega)
    have hprod := six_middle_product_scaled hR hgood hi2 hir2
    apply (le_div_iff₀ hD2).2
    calc
      F i * D₂ = sixSymWeight R i *
          (D₂ * (sixMagnitude i * sixMagnitude (R - i))) := by
        dsimp [F]
        ring
      _ ≤ sixSymWeight R i * sixMagnitude R :=
        mul_le_mul_of_nonneg_left hprod hweightNonneg
      _ ≤ S * sixMagnitude R :=
        mul_le_mul_of_nonneg_right hweight hRpos.le
  have hset : Finset.Icc 1 (R - 1) =
      insert 1 (insert (R - 1) (Finset.Icc 2 (R - 2))) := by
    ext i
    simp only [Finset.mem_Icc, Finset.mem_insert]
    omega
  have hOneNot : 1 ∉ insert (R - 1) (Finset.Icc 2 (R - 2)) := by
    simp only [Finset.mem_insert, Finset.mem_Icc, not_or]
    omega
  have hLastNot : R - 1 ∉ Finset.Icc 2 (R - 2) := by
    simp only [Finset.mem_Icc, not_and_or]
    omega
  have hsumMiddle :
      (∑ i ∈ Finset.Icc 2 (R - 2), F i) ≤
        ∑ _i ∈ Finset.Icc 2 (R - 2), B₂ :=
    Finset.sum_le_sum htermMiddle
  have hcard : (Finset.Icc 2 (R - 2)).card = R - 3 := by
    simp
    omega
  unfold sixInterior
  change (∑ i ∈ Finset.Icc 1 (R - 1), F i) ≤ _
  rw [hset, Finset.sum_insert hOneNot, Finset.sum_insert hLastNot]
  calc
    F 1 + (F (R - 1) + ∑ i ∈ Finset.Icc 2 (R - 2), F i) ≤
        B₁ + (B₁ + ∑ _i ∈ Finset.Icc 2 (R - 2), B₂) :=
      add_le_add htermOne (add_le_add htermLast hsumMiddle)
    _ = (2 * (S / D₁) + ((R - 3 : ℕ) : ℝ) * (S / D₂)) *
        sixMagnitude R := by
      rw [Finset.sum_const, hcard]
      simp only [nsmul_eq_mul]
      dsimp [B₁, B₂]
      ring
    _ ≤ (4 * ((R - 1 : ℕ) : ℝ)) * sixMagnitude R := by
      apply mul_le_mul_of_nonneg_right _ hRpos.le
      simpa [S, D₁, D₂] using six_scalar_budget hR
    _ = 4 * ((R - 1 : ℕ) : ℝ) * sixMagnitude R := by ring

private theorem six_good_all (R : ℕ) : SixGoodUpTo R := by
  induction R using Nat.strong_induction_on with
  | h R ih =>
      by_cases hsmall : R ≤ 5
      · intro k hk hkR
        exact six_good_five k hk (hkR.trans hsmall)
      have hR6 : 6 ≤ R := by omega
      have hRpred : R - 1 < R := by omega
      have hprev : SixGoodUpTo (R - 1) := ih (R - 1) hRpred
      intro k hk hkR
      by_cases hkr : k < R
      · exact hprev k hk (by omega)
      have hkR' : k = R := by omega
      subst k
      have hRpos : 0 < sixMagnitude R :=
        sixMagnitude_pos_of_good (by omega) hprev
      have hInonneg : 0 ≤ sixInterior R :=
        sixInterior_nonneg (by omega) hprev
      have hIupper := sixInterior_le (R := R) (by omega) hprev
      have hRone : 1 ≤ R := by omega
      have hR1cast : ((R - 1 : ℕ) : ℝ) = (R : ℝ) - 1 := by
        simpa using (Nat.cast_sub hRone : ((R - 1 : ℕ) : ℝ) = _)
      rw [hR1cast] at hIupper
      have hrec := six_recurrence (r := R) (by omega)
      have hden : 0 < 4 * (R + 1 : ℝ) := by positivity
      have hlower :
          (R : ℝ) / 2 * sixMagnitude R ≤ sixMagnitude (R + 1) := by
        rw [hrec]
        apply (le_div_iff₀ hden).2
        nlinarith
      have hupper :
          sixMagnitude (R + 1) ≤
            (R + 1 : ℝ) / 2 * sixMagnitude R := by
        rw [hrec]
        apply (div_le_iff₀ hden).2
        nlinarith
      exact ⟨hRpos, hlower, hupper⟩

/-! ## Public dimension-six closure -/

/-- Every nonconstant coefficient of the canonical dimension-six tail is
strictly negative. -/
theorem formalTailCoefficients_six_neg {k : ℕ} (hk : 0 < k) :
    formalTailCoefficients 6 k < 0 := by
  rw [formalTailCoefficients_six_of_pos hk]
  exact neg_lt_zero.mpr (six_good_all k k (by omega) le_rfl).1

/-- The dimension-six coefficient ratios have the explicit linear lower
bound `r/2`. -/
theorem formalTailCoefficients_six_ratio_lower
    {r : ℕ} (hr : 0 < r) :
    (r : ℝ) / 2 ≤
      ‖formalTailCoefficients 6 (r + 1)‖ /
        ‖formalTailCoefficients 6 r‖ := by
  have hgood := six_good_all r r (by omega) le_rfl
  have hrnext : 0 < r + 1 := by omega
  rw [formalTailCoefficients_six_of_pos hr,
    formalTailCoefficients_six_of_pos hrnext]
  simp only [norm_neg, Real.norm_eq_abs, abs_of_pos hgood.1]
  have hnextpos : 0 < sixMagnitude (r + 1) :=
    (mul_pos (by positivity : (0 : ℝ) < r / 2) hgood.1).trans_le hgood.2.1
  rw [abs_of_pos hnextpos]
  exact (le_div_iff₀ hgood.1).2 hgood.2.1

/-- The isolated dimension-six ratio obligation from
`BryantTailConvergence` is true. -/
theorem dimensionSixTailRatioDiverges : DimensionSixTailRatioDiverges := by
  have hbase : Tendsto (fun r : ℕ ↦ (r : ℝ) / 2) atTop atTop :=
    (Filter.tendsto_div_const_atTop_of_pos
      (show (0 : ℝ) < 2 by norm_num)).2 tendsto_natCast_atTop_atTop
  apply tendsto_atTop_mono' atTop _ hbase
  filter_upwards [eventually_ge_atTop (1 : ℕ)] with r hr
  exact formalTailCoefficients_six_ratio_lower (by omega)

/-- The canonical dimension-six scalar formal tail series has radius zero.
Thus its all-orders Poincaré expansion is asymptotic rather than convergent. -/
theorem formalTailSeries_six_radius_eq_zero :
    (FormalMultilinearSeries.ofScalars ℝ
      (formalTailCoefficients 6)).radius = 0 :=
  formalTailSeries_six_radius_eq_zero_of_ratioDiverges
    dimensionSixTailRatioDiverges

#print axioms formalTailCoefficients_six_neg
#print axioms formalTailCoefficients_six_ratio_lower
#print axioms dimensionSixTailRatioDiverges
#print axioms formalTailSeries_six_radius_eq_zero

end BryantVerification
