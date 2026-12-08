import BryantVerification.BryantTailPoincare

/-!
# Third Poincare correction and a finite-order coefficient interface

The analytic part of this module proves one more forced term of the physical
Bryant tail.  The final section records the exact triangular recurrence for
arbitrary *formal* tail coefficients.  That recurrence is deliberately kept
separate from an all-orders analytic or convergence claim.
-/

namespace BryantVerification

open Filter Set Asymptotics Polynomial
open scoped Topology BigOperators

set_option maxHeartbeats 1600000

/-! ## Third formal coefficient -/

/-- The coefficient of `xi^-3` in `xi * h xi`. -/
noncomputable def thirdTailCoefficient (n : ℝ) : ℝ :=
  (5 - n) * (n ^ 2 - 19 * n + 86) / (n - 2) ^ 3

/-- The third coefficient is the unique cancellation dictated by the exact
scale-drift equation after the first two coefficients have been inserted. -/
theorem third_tail_coefficient_compatible {n : ℝ} (hn : 3 ≤ n) :
    ((5 - n) / 2) * secondTailCoefficient n +
        2 * secondTailCoefficient n +
        firstTailCoefficient n * (7 - n) / (n - 2) -
        ((n - 2) / 2) * thirdTailCoefficient n = 0 := by
  have hm : n - 2 ≠ 0 := ne_of_gt (by linarith)
  dsimp [firstTailCoefficient, secondTailCoefficient, thirdTailCoefficient]
  field_simp [hm]
  ring

theorem thirdTailCoefficient_at_three : thirdTailCoefficient 3 = 76 := by
  norm_num [thirdTailCoefficient]

/-! ## A cubic expansion of the exact square-root remainder -/

/-- Once the second correction of `xi*h xi` is known, the exact quadratic
identity for the square-root remainder exposes its next coefficient. -/
theorem tailScaleDriftRemainder_thirdOrder_eventually
    {n R : ℝ} {h p : ℝ → ℝ}
    (hn : 3 ≤ n) (hR : 0 < R)
    (hh : ∀ ξ, R ≤ ξ → 0 < h ξ)
    (hh1 : ∀ ξ, R ≤ ξ → h ξ ≤ 1)
    (hp : ∀ ξ, R ≤ ξ → p ξ ≤ 0)
    (hI : ∀ ξ, R ≤ ξ → bryantFirstIntegral n ξ (h ξ) (p ξ) = 1)
    (hhp : ∀ ξ, R ≤ ξ → HasDerivAt h (p ξ) ξ) :
    ∃ K > 0, ∀ᶠ ξ : ℝ in atTop,
      |tailScaleDriftRemainder n (ξ * h ξ) (h ξ) -
          ((5 - n) / (2 * (n - 2))) / ξ ^ 2 -
          (firstTailCoefficient n * (7 - n) / (n - 2)) / ξ ^ 3| ≤
        K / ξ ^ 4 := by
  let m := n - 2
  let lam := m / 2
  let b := (5 - n) / 2
  let q := (5 - n) / (2 * m)
  let q₃ := firstTailCoefficient n * (7 - n) / m
  let A := firstTailCoefficient n
  let B := secondTailCoefficient n
  let y : ℝ → ℝ := fun ξ ↦ ξ * h ξ
  let e : ℝ → ℝ := fun ξ ↦ y ξ - 1
  let r : ℝ → ℝ := fun ξ ↦ e ξ - A / ξ
  let s : ℝ → ℝ := fun ξ ↦ r ξ - B / ξ ^ 2
  let f : ℝ → ℝ := fun ξ ↦ tailScaleDrift n (y ξ) (h ξ)
  let rem : ℝ → ℝ := fun ξ ↦ tailScaleDriftRemainder n (y ξ) (h ξ)
  have hm : 0 < m := by dsimp [m]; linarith
  have hmn : n - 2 ≠ 0 := by dsimp [m] at hm; exact ne_of_gt hm
  have hlam : 0 < lam := by dsimp [lam]; positivity
  have hcancel : -lam * A + b = 0 := by
    change -((n - 2) / 2) * ((5 - n) / (n - 2)) + (5 - n) / 2 = 0
    field_simp [hmn]
    ring
  have hcoeff : b * A + A - lam * B + q = 0 := by
    dsimp [b, A, B, q, lam, m, firstTailCoefficient,
      secondTailCoefficient]
    field_simp [hmn]
    ring
  obtain ⟨K₁, hK₁, heInvRaw⟩ :=
    bryantFirstIntegral_one_tailScaleError_eventually_inv
      hn hR hh hh1 hp hI hhp
  obtain ⟨K₂, hK₂, hrInvRaw⟩ :=
    bryantFirstIntegral_one_tailFirstCorrection_eventually
      hn hR hh hh1 hp hI hhp
  obtain ⟨K₃, hK₃, hsInvRaw⟩ :=
    bryantFirstIntegral_one_tailSecondCorrection_eventually
      hn hR hh hh1 hp hI hhp
  obtain ⟨K₄, hK₄, hremInvRaw⟩ :=
    tailScaleDriftRemainder_secondOrder_eventually
      hn hR hh hh1 hp hI hhp
  have heInv : ∀ᶠ ξ : ℝ in atTop, |e ξ| ≤ K₁ / ξ := by
    simpa [e, y] using heInvRaw
  have hrInv : ∀ᶠ ξ : ℝ in atTop, |r ξ| ≤ K₂ / ξ ^ 2 := by
    simpa [r, e, y, A] using hrInvRaw
  have hsInv : ∀ᶠ ξ : ℝ in atTop, |s ξ| ≤ K₃ / ξ ^ 3 := by
    simpa [s, r, e, y, A, B] using hsInvRaw
  have hremInv : ∀ᶠ ξ : ℝ in atTop,
      |rem ξ - q / ξ ^ 2| ≤ K₄ / ξ ^ 3 := by
    simpa [rem, q, m, y] using hremInvRaw
  let H : ℝ := 1 + K₁
  let G : ℝ := lam * K₃ + |b| * K₂ + K₄
  let F : ℝ := |A| + G
  let Qh : ℝ := 2 * K₂ + K₁ ^ 2
  let Qhf : ℝ := H * G + |A| * K₁
  let Q : ℝ := |5 - n| * Qh + 4 * Qhf + F ^ 2
  let K : ℝ := Q / (2 * m) + 1
  have hH : 0 < H := by dsimp [H]; linarith
  have hG : 0 ≤ G := by dsimp [G]; positivity
  have hF : 0 ≤ F := by dsimp [F]; positivity
  have hQh : 0 ≤ Qh := by dsimp [Qh]; positivity
  have hQhf : 0 ≤ Qhf := by dsimp [Qhf]; positivity
  have hQ : 0 ≤ Q := by dsimp [Q]; positivity
  have hK : 0 < K := by dsimp [K]; positivity
  refine ⟨K, hK, ?_⟩
  filter_upwards [eventually_ge_atTop (1 : ℝ), eventually_ge_atTop R,
      heInv, hrInv, hsInv, hremInv]
      with ξ hξ1 hξR heInvξ hrInvξ hsInvξ hremInvξ
  have hξ : 0 < ξ := lt_of_lt_of_le one_pos hξ1
  have hhξ := hh ξ hξR
  have hy0 : 0 ≤ y ξ := (mul_pos hξ hhξ).le
  have hhRel : h ξ = (1 + e ξ) / ξ := by
    apply (eq_div_iff (ne_of_gt hξ)).2
    dsimp [e, y]
    ring
  have hhBound : h ξ ≤ H / ξ := by
    rw [hhRel]
    apply (div_le_div_iff_of_pos_right hξ).2
    have heUpper : e ξ ≤ K₁ / ξ := (le_abs_self _).trans heInvξ
    have hK₁div : K₁ / ξ ≤ K₁ := by
      apply (div_le_iff₀ hξ).2
      nlinarith [hK₁]
    dsimp [H]
    linarith
  have hhDiff : |h ξ - 1 / ξ| ≤ K₁ / ξ ^ 2 := by
    have hid : h ξ - 1 / ξ = e ξ / ξ := by rw [hhRel]; ring
    rw [hid, abs_div, abs_of_pos hξ]
    calc
      |e ξ| / ξ ≤ (K₁ / ξ) / ξ :=
        div_le_div_of_nonneg_right heInvξ hξ.le
      _ = K₁ / ξ ^ 2 := by field_simp [ne_of_gt hξ]
  have hhDiffA : |h ξ - 1 / ξ - A / ξ ^ 2| ≤ K₂ / ξ ^ 3 := by
    have hid : h ξ - 1 / ξ - A / ξ ^ 2 = r ξ / ξ := by
      rw [hhRel]
      dsimp [r]
      ring
    rw [hid, abs_div, abs_of_pos hξ]
    calc
      |r ξ| / ξ ≤ (K₂ / ξ ^ 2) / ξ :=
        div_le_div_of_nonneg_right hrInvξ hξ.le
      _ = K₂ / ξ ^ 3 := by field_simp [ne_of_gt hξ]
  have hhSqId : (h ξ) ^ 2 - 1 / ξ ^ 2 - 2 * A / ξ ^ 3 =
      (2 * r ξ + (e ξ) ^ 2) / ξ ^ 2 := by
    rw [hhRel]
    dsimp [r]
    field_simp [ne_of_gt hξ, hmn]
    ring
  have heSq : (e ξ) ^ 2 ≤ K₁ ^ 2 / ξ ^ 2 := by
    have hsquare := (sq_le_sq₀ (abs_nonneg _)
      (div_nonneg hK₁.le hξ.le)).2 heInvξ
    rw [sq_abs] at hsquare
    simpa [div_pow] using hsquare
  have hhSqDiff : |(h ξ) ^ 2 - 1 / ξ ^ 2 - 2 * A / ξ ^ 3| ≤
      Qh / ξ ^ 4 := by
    rw [hhSqId, abs_div, abs_of_pos (sq_pos_of_pos hξ)]
    have hnum : |2 * r ξ + (e ξ) ^ 2| ≤ Qh / ξ ^ 2 := by
      calc
        |2 * r ξ + (e ξ) ^ 2| ≤ 2 * |r ξ| + (e ξ) ^ 2 := by
          calc
            |2 * r ξ + (e ξ) ^ 2| ≤ |2 * r ξ| + |(e ξ) ^ 2| :=
              abs_add_le _ _
            _ = 2 * |r ξ| + (e ξ) ^ 2 := by simp
        _ ≤ 2 * (K₂ / ξ ^ 2) + K₁ ^ 2 / ξ ^ 2 := by linarith
        _ = Qh / ξ ^ 2 := by dsimp [Qh]; ring
    calc
      |2 * r ξ + (e ξ) ^ 2| / ξ ^ 2 ≤
          (Qh / ξ ^ 2) / ξ ^ 2 :=
        div_le_div_of_nonneg_right hnum (sq_nonneg ξ)
      _ = Qh / ξ ^ 4 := by field_simp [ne_of_gt hξ]
  have hlin := tailScaleDrift_eq_linear_add_remainder hn hy0 hhξ.le
  have hfLinear : f ξ = -lam * e ξ + b * h ξ + rem ξ := by
    simpa [f, e, lam, b, m, rem] using hlin
  have hfLeadEq : f ξ + A / ξ ^ 2 =
      -lam * s ξ + b * (h ξ - 1 / ξ - A / ξ ^ 2) +
        (rem ξ - q / ξ ^ 2) := by
    rw [hfLinear, hhRel]
    change -lam * e ξ + b * ((1 + e ξ) / ξ) + rem ξ + A / ξ ^ 2 =
      -lam * (e ξ - A / ξ - B / ξ ^ 2) +
        b * ((1 + e ξ) / ξ - 1 / ξ - A / ξ ^ 2) +
          (rem ξ - q / ξ ^ 2)
    calc
      -lam * e ξ + b * ((1 + e ξ) / ξ) + rem ξ + A / ξ ^ 2 =
          (-lam * (e ξ - A / ξ - B / ξ ^ 2) +
            b * ((1 + e ξ) / ξ - 1 / ξ - A / ξ ^ 2) +
              (rem ξ - q / ξ ^ 2)) +
            (-lam * A + b) / ξ +
            (b * A + A - lam * B + q) / ξ ^ 2 := by ring
      _ = -lam * (e ξ - A / ξ - B / ξ ^ 2) +
          b * ((1 + e ξ) / ξ - 1 / ξ - A / ξ ^ 2) +
            (rem ξ - q / ξ ^ 2) := by rw [hcancel, hcoeff]; ring
  have hfLead : |f ξ + A / ξ ^ 2| ≤ G / ξ ^ 3 := by
    calc
      |f ξ + A / ξ ^ 2| =
          |-lam * s ξ + b * (h ξ - 1 / ξ - A / ξ ^ 2) +
            (rem ξ - q / ξ ^ 2)| := by rw [hfLeadEq]
      _ ≤ lam * |s ξ| + |b| * |h ξ - 1 / ξ - A / ξ ^ 2| +
            |rem ξ - q / ξ ^ 2| := by
        calc
          _ ≤ |-lam * s ξ| + |b * (h ξ - 1 / ξ - A / ξ ^ 2)| +
                |rem ξ - q / ξ ^ 2| := by
            linarith [abs_add_le
              (-lam * s ξ + b * (h ξ - 1 / ξ - A / ξ ^ 2))
              (rem ξ - q / ξ ^ 2),
              abs_add_le (-lam * s ξ)
                (b * (h ξ - 1 / ξ - A / ξ ^ 2))]
          _ = lam * |s ξ| + |b| * |h ξ - 1 / ξ - A / ξ ^ 2| +
                |rem ξ - q / ξ ^ 2| := by
            rw [abs_mul, abs_neg, abs_of_pos hlam, abs_mul]
      _ ≤ lam * (K₃ / ξ ^ 3) + |b| * (K₂ / ξ ^ 3) +
            K₄ / ξ ^ 3 := by gcongr
      _ = G / ξ ^ 3 := by dsimp [G]; ring
  have hfBound : |f ξ| ≤ F / ξ ^ 2 := by
    have hGdiv : G / ξ ^ 3 ≤ G / ξ ^ 2 := by
      exact div_le_div_of_nonneg_left hG (pow_pos hξ 2)
        (by nlinarith [sq_nonneg ξ] : ξ ^ 2 ≤ ξ ^ 3)
    calc
      |f ξ| = |(f ξ + A / ξ ^ 2) - A / ξ ^ 2| := by ring_nf
      _ ≤ |f ξ + A / ξ ^ 2| + |A / ξ ^ 2| := abs_sub _ _
      _ ≤ G / ξ ^ 3 + |A| / ξ ^ 2 := by
        rw [abs_div, abs_of_pos (pow_pos hξ 2)]
        linarith
      _ ≤ G / ξ ^ 2 + |A| / ξ ^ 2 := by linarith
      _ = F / ξ ^ 2 := by dsimp [F]; ring
  have hhfId : h ξ * f ξ + A / ξ ^ 3 =
      h ξ * (f ξ + A / ξ ^ 2) - A * (h ξ - 1 / ξ) / ξ ^ 2 := by
    field_simp [ne_of_gt hξ]
    ring
  have hhfDiff : |h ξ * f ξ + A / ξ ^ 3| ≤ Qhf / ξ ^ 4 := by
    rw [hhfId]
    calc
      |h ξ * (f ξ + A / ξ ^ 2) - A * (h ξ - 1 / ξ) / ξ ^ 2| ≤
          h ξ * |f ξ + A / ξ ^ 2| +
            |A| * |h ξ - 1 / ξ| / ξ ^ 2 := by
        calc
          _ ≤ |h ξ * (f ξ + A / ξ ^ 2)| +
                |A * (h ξ - 1 / ξ) / ξ ^ 2| := abs_sub _ _
          _ = h ξ * |f ξ + A / ξ ^ 2| +
                |A| * |h ξ - 1 / ξ| / ξ ^ 2 := by
            rw [abs_mul, abs_of_pos hhξ, abs_div, abs_mul,
              abs_of_pos (pow_pos hξ 2)]
      _ ≤ (H / ξ) * (G / ξ ^ 3) +
            |A| * (K₁ / ξ ^ 2) / ξ ^ 2 := by
        have hmul₁ : h ξ * |f ξ + A / ξ ^ 2| ≤
            (H / ξ) * (G / ξ ^ 3) := by
          calc
            h ξ * |f ξ + A / ξ ^ 2| ≤
                (H / ξ) * |f ξ + A / ξ ^ 2| :=
              mul_le_mul_of_nonneg_right hhBound (abs_nonneg _)
            _ ≤ (H / ξ) * (G / ξ ^ 3) :=
              mul_le_mul_of_nonneg_left hfLead
                (div_nonneg hH.le hξ.le)
        have hmul₂ := mul_le_mul_of_nonneg_left hhDiff (abs_nonneg A)
        linarith [div_le_div_of_nonneg_right hmul₂ (sq_nonneg ξ)]
      _ = Qhf / ξ ^ 4 := by dsimp [Qhf]; field_simp [ne_of_gt hξ]
  have hfSq : (f ξ) ^ 2 ≤ F ^ 2 / ξ ^ 4 := by
    have hsquare := (sq_le_sq₀ (abs_nonneg _)
      (div_nonneg hF (sq_nonneg ξ))).2 hfBound
    calc
      (f ξ) ^ 2 = |f ξ| ^ 2 := by rw [sq_abs]
      _ ≤ (F / ξ ^ 2) ^ 2 := hsquare
      _ = F ^ 2 / ξ ^ 4 := by field_simp [ne_of_gt hξ]
  have hquad := tailScaleDriftRemainder_quadraticIdentity hn hy0 hhξ.le
  have hquad' : 2 * m * rem ξ =
      (5 - n) * (h ξ) ^ 2 - 4 * h ξ * f ξ + (f ξ) ^ 2 := by
    simpa [m, rem, f, y] using hquad
  have hremEq : rem ξ - q / ξ ^ 2 - q₃ / ξ ^ 3 =
      ((5 - n) * ((h ξ) ^ 2 - 1 / ξ ^ 2 - 2 * A / ξ ^ 3) -
          4 * (h ξ * f ξ + A / ξ ^ 3) + (f ξ) ^ 2) / (2 * m) := by
    have hm0 := ne_of_gt hm
    apply (eq_div_iff (mul_ne_zero (by norm_num) hm0)).2
    calc
      (rem ξ - q / ξ ^ 2 - q₃ / ξ ^ 3) * (2 * m) =
          2 * m * rem ξ - (5 - n) / ξ ^ 2 -
            2 * A * (7 - n) / ξ ^ 3 := by
        dsimp [q, q₃]
        field_simp [hm0, ne_of_gt hξ]
        ring
      _ = (5 - n) * ((h ξ) ^ 2 - 1 / ξ ^ 2 - 2 * A / ξ ^ 3) -
          4 * (h ξ * f ξ + A / ξ ^ 3) + (f ξ) ^ 2 := by
        rw [hquad']
        field_simp [ne_of_gt hξ]
        ring
  rw [hremEq, abs_div, abs_of_pos (mul_pos (by norm_num) hm)]
  have hnum : |(5 - n) * ((h ξ) ^ 2 - 1 / ξ ^ 2 - 2 * A / ξ ^ 3) -
        4 * (h ξ * f ξ + A / ξ ^ 3) + (f ξ) ^ 2| ≤ Q / ξ ^ 4 := by
    calc
      _ ≤ |5 - n| * |(h ξ) ^ 2 - 1 / ξ ^ 2 - 2 * A / ξ ^ 3| +
          4 * |h ξ * f ξ + A / ξ ^ 3| + (f ξ) ^ 2 := by
        calc
          _ ≤ |(5 - n) * ((h ξ) ^ 2 - 1 / ξ ^ 2 - 2 * A / ξ ^ 3)| +
              |4 * (h ξ * f ξ + A / ξ ^ 3)| + |(f ξ) ^ 2| := by
            linarith [abs_add_le
              ((5 - n) * ((h ξ) ^ 2 - 1 / ξ ^ 2 - 2 * A / ξ ^ 3) -
                4 * (h ξ * f ξ + A / ξ ^ 3)) ((f ξ) ^ 2),
              abs_sub
                ((5 - n) * ((h ξ) ^ 2 - 1 / ξ ^ 2 - 2 * A / ξ ^ 3))
                (4 * (h ξ * f ξ + A / ξ ^ 3))]
          _ = |5 - n| * |(h ξ) ^ 2 - 1 / ξ ^ 2 - 2 * A / ξ ^ 3| +
              4 * |h ξ * f ξ + A / ξ ^ 3| + (f ξ) ^ 2 := by
            simp only [abs_mul, abs_sq]
            norm_num
      _ ≤ |5 - n| * (Qh / ξ ^ 4) + 4 * (Qhf / ξ ^ 4) +
          F ^ 2 / ξ ^ 4 := by
        exact add_le_add
          (add_le_add
            (mul_le_mul_of_nonneg_left hhSqDiff (abs_nonneg (5 - n)))
            (mul_le_mul_of_nonneg_left hhfDiff (by norm_num))) hfSq
      _ = Q / ξ ^ 4 := by dsimp [Q]; ring
  calc
    |(5 - n) * ((h ξ) ^ 2 - 1 / ξ ^ 2 - 2 * A / ξ ^ 3) -
          4 * (h ξ * f ξ + A / ξ ^ 3) + (f ξ) ^ 2| / (2 * m) ≤
        (Q / ξ ^ 4) / (2 * m) :=
      div_le_div_of_nonneg_right hnum (mul_pos (by norm_num) hm).le
    _ ≤ K / ξ ^ 4 := by
      dsimp [K]
      calc
        (Q / ξ ^ 4) / (2 * m) = (Q / (2 * m)) / ξ ^ 4 := by ring
        _ ≤ (Q / (2 * m) + 1) / ξ ^ 4 :=
          div_le_div_of_nonneg_right (by linarith) (pow_pos hξ 4).le

/-! ## The third Poincare correction -/

/-- The third tail coefficient is forced without any new analytic premise. -/
theorem bryantFirstIntegral_one_tailThirdCorrection_eventually
    {n R : ℝ} {h p : ℝ → ℝ}
    (hn : 3 ≤ n) (hR : 0 < R)
    (hh : ∀ ξ, R ≤ ξ → 0 < h ξ)
    (hh1 : ∀ ξ, R ≤ ξ → h ξ ≤ 1)
    (hp : ∀ ξ, R ≤ ξ → p ξ ≤ 0)
    (hI : ∀ ξ, R ≤ ξ → bryantFirstIntegral n ξ (h ξ) (p ξ) = 1)
    (hhp : ∀ ξ, R ≤ ξ → HasDerivAt h (p ξ) ξ) :
    ∃ K > 0, ∀ᶠ ξ : ℝ in atTop,
      |ξ * h ξ - 1 - firstTailCoefficient n / ξ -
          secondTailCoefficient n / ξ ^ 2 -
          thirdTailCoefficient n / ξ ^ 3| ≤ K / ξ ^ 4 := by
  let m := n - 2
  let lam := m / 2
  let b := (5 - n) / 2
  let q := (5 - n) / (2 * m)
  let q₃ := firstTailCoefficient n * (7 - n) / m
  let A := firstTailCoefficient n
  let B := secondTailCoefficient n
  let C := thirdTailCoefficient n
  let y : ℝ → ℝ := fun ξ ↦ ξ * h ξ
  let e : ℝ → ℝ := fun ξ ↦ y ξ - 1
  let r : ℝ → ℝ := fun ξ ↦ e ξ - A / ξ
  let s : ℝ → ℝ := fun ξ ↦ r ξ - B / ξ ^ 2
  let t : ℝ → ℝ := fun ξ ↦ s ξ - C / ξ ^ 3
  let f : ℝ → ℝ := fun ξ ↦ tailScaleDrift n (y ξ) (h ξ)
  let rem : ℝ → ℝ := fun ξ ↦ tailScaleDriftRemainder n (y ξ) (h ξ)
  let td : ℝ → ℝ := fun ξ ↦ f ξ + A / ξ ^ 2 + 2 * B / ξ ^ 3 +
    3 * C / ξ ^ 4
  let u : ℝ → ℝ := fun ξ ↦ (t ξ) ^ 2
  let ud : ℝ → ℝ := fun ξ ↦ 2 * t ξ * td ξ
  have hm : 0 < m := by dsimp [m]; linarith
  have hmn : n - 2 ≠ 0 := by dsimp [m] at hm; exact ne_of_gt hm
  have hlam : 0 < lam := by dsimp [lam]; positivity
  have hcancel : -lam * A + b = 0 := by
    dsimp [lam, A, b, m, firstTailCoefficient]
    field_simp [hmn]
    ring
  have hcoeff : b * A + A - lam * B + q = 0 := by
    dsimp [b, A, B, q, lam, m, firstTailCoefficient,
      secondTailCoefficient]
    field_simp [hmn]
    ring
  have hcoeff₃ : b * B + 2 * B + q₃ - lam * C = 0 := by
    simpa [b, B, q₃, lam, C, m, A] using
      (third_tail_coefficient_compatible hn)
  have hy1 :=
    bryantFirstIntegral_one_tailScale_tendsto_one_of_physicalDerivative
      hn hR hh hh1 hp hI hhp
  have he0 : Tendsto e atTop (nhds 0) := by
    simpa [e, y] using hy1.sub_const 1
  have hAdiv0 : Tendsto (fun ξ : ℝ ↦ A / ξ) atTop (nhds 0) :=
    Tendsto.const_div_atTop tendsto_id A
  have hr0 : Tendsto r atTop (nhds 0) := by
    simpa [r] using he0.sub hAdiv0
  have hBdiv0 : Tendsto (fun ξ : ℝ ↦ B / ξ) atTop (nhds 0) :=
    Tendsto.const_div_atTop tendsto_id B
  have honeDiv0 : Tendsto (fun ξ : ℝ ↦ 1 / ξ) atTop (nhds 0) :=
    Tendsto.const_div_atTop tendsto_id 1
  have hBdivSq0 : Tendsto (fun ξ : ℝ ↦ B / ξ ^ 2) atTop (nhds 0) := by
    have ht := hBdiv0.mul honeDiv0
    convert ht using 1
    · funext ξ
      ring
    · norm_num
  have hs0 : Tendsto s atTop (nhds 0) := by
    simpa [s] using hr0.sub hBdivSq0
  have hCdiv0 : Tendsto (fun ξ : ℝ ↦ C / ξ) atTop (nhds 0) :=
    Tendsto.const_div_atTop tendsto_id C
  have hCdivCube0 : Tendsto (fun ξ : ℝ ↦ C / ξ ^ 3) atTop (nhds 0) := by
    have ht := (hCdiv0.mul honeDiv0).mul honeDiv0
    convert ht using 1
    · funext ξ
      ring
    · norm_num
  have ht0 : Tendsto t atTop (nhds 0) := by
    simpa [t] using hs0.sub hCdivCube0
  have hu0 : Tendsto u atTop (nhds 0) := by
    simpa [u] using ht0.pow 2
  obtain ⟨K₃, hK₃, hsInvRaw⟩ :=
    bryantFirstIntegral_one_tailSecondCorrection_eventually
      hn hR hh hh1 hp hI hhp
  have hsInv : ∀ᶠ ξ : ℝ in atTop, |s ξ| ≤ K₃ / ξ ^ 3 := by
    simpa [s, r, e, y, A, B] using hsInvRaw
  obtain ⟨K₄, hK₄, hremRaw⟩ :=
    tailScaleDriftRemainder_thirdOrder_eventually
      hn hR hh hh1 hp hI hhp
  have hrem : ∀ᶠ ξ : ℝ in atTop,
      |rem ξ - q / ξ ^ 2 - q₃ / ξ ^ 3| ≤ K₄ / ξ ^ 4 := by
    simpa [rem, q, q₃, m, y] using hremRaw
  have hRtop : ∀ᶠ ξ : ℝ in atTop, R ≤ ξ := eventually_ge_atTop R
  have hξpos : ∀ᶠ ξ : ℝ in atTop, 0 < ξ := eventually_gt_atTop 0
  have huDeriv : ∀ᶠ ξ : ℝ in atTop, HasDerivAt u (ud ξ) ξ := by
    filter_upwards [hRtop, hξpos] with ξ hξR hξ
    have hyDeriv := bryantFirstIntegral_one_tailScale_hasDerivAt
      hn (hR.trans_le hξR) (hh ξ hξR) (hp ξ hξR)
        (hI ξ hξR) (hhp ξ hξR)
    have heDeriv : HasDerivAt e (f ξ) ξ := by
      simpa [e, y, f, tailScaleDrift, tailScaleRadicand] using
        hyDeriv.sub_const 1
    have hAderiv : HasDerivAt (fun x : ℝ ↦ A / x) (-A / ξ ^ 2) ξ := by
      have hi := (hasDerivAt_inv (ne_of_gt hξ)).const_mul A
      simpa only [div_eq_mul_inv, mul_neg, neg_mul] using hi
    have hrDeriv : HasDerivAt r (f ξ + A / ξ ^ 2) ξ := by
      change HasDerivAt (fun x : ℝ ↦ e x - A / x) (f ξ + A / ξ ^ 2) ξ
      exact (heDeriv.sub hAderiv).congr_deriv (by ring)
    have hInvSqDeriv : HasDerivAt (fun x : ℝ ↦ 1 / x ^ 2)
        (-2 / ξ ^ 3) ξ := by
      have hquot := (hasDerivAt_const ξ (1 : ℝ)).div
        ((hasDerivAt_id ξ).pow 2) (pow_ne_zero 2 (ne_of_gt hξ))
      simp only [Function.id_def, Pi.pow_apply, one_mul, zero_mul, zero_sub] at hquot
      exact hquot.congr_deriv (by field_simp [ne_of_gt hξ]; ring)
    have hBderiv : HasDerivAt (fun x : ℝ ↦ B / x ^ 2)
        (-2 * B / ξ ^ 3) ξ := by
      have hb := hInvSqDeriv.const_mul B
      simp only [div_eq_mul_inv, one_mul] at hb ⊢
      exact hb.congr_deriv (by ring)
    have hsDeriv : HasDerivAt s
        (f ξ + A / ξ ^ 2 + 2 * B / ξ ^ 3) ξ := by
      change HasDerivAt (fun x : ℝ ↦ r x - B / x ^ 2)
        (f ξ + A / ξ ^ 2 + 2 * B / ξ ^ 3) ξ
      exact (hrDeriv.sub hBderiv).congr_deriv (by ring)
    have hInvCubeDeriv : HasDerivAt (fun x : ℝ ↦ 1 / x ^ 3)
        (-3 / ξ ^ 4) ξ := by
      have hquot := (hasDerivAt_const ξ (1 : ℝ)).div
        ((hasDerivAt_id ξ).pow 3) (pow_ne_zero 3 (ne_of_gt hξ))
      simp only [Function.id_def, Pi.pow_apply, one_mul, zero_mul, zero_sub] at hquot
      exact hquot.congr_deriv (by field_simp [ne_of_gt hξ]; ring)
    have hCderiv : HasDerivAt (fun x : ℝ ↦ C / x ^ 3)
        (-3 * C / ξ ^ 4) ξ := by
      have hc := hInvCubeDeriv.const_mul C
      simp only [div_eq_mul_inv, one_mul] at hc ⊢
      exact hc.congr_deriv (by ring)
    have htDeriv : HasDerivAt t (td ξ) ξ := by
      change HasDerivAt (fun x : ℝ ↦ s x - C / x ^ 3)
        (f ξ + A / ξ ^ 2 + 2 * B / ξ ^ 3 + 3 * C / ξ ^ 4) ξ
      exact (hsDeriv.sub hCderiv).congr_deriv (by ring)
    have huDeriv' : HasDerivAt (fun x : ℝ ↦ t x * t x)
        (td ξ * t ξ + t ξ * td ξ) ξ := htDeriv.mul htDeriv
    have huDeriv'' : HasDerivAt (fun x : ℝ ↦ (t x) ^ 2)
        (2 * t ξ * td ξ) ξ := by
      convert huDeriv' using 1 <;> ring_nf
    exact huDeriv''
  let G : ℝ := |b| * K₃ + K₄ + 3 * |C|
  have hG : 0 ≤ G := by dsimp [G]; positivity
  let D : ℝ := G ^ 2 / lam
  have hD : 0 ≤ D := by dsimp [D]; positivity
  have hstable : ∀ᶠ ξ : ℝ in atTop,
      ud ξ ≤ -lam * u ξ + D / ξ ^ 8 := by
    filter_upwards [hRtop, hξpos, hsInv, hrem]
      with ξ hξR hξ hsInvξ hremξ
    have hhξ := hh ξ hξR
    have hy0 : 0 ≤ y ξ := (mul_pos hξ hhξ).le
    have hhRel : h ξ = (1 + e ξ) / ξ := by
      apply (eq_div_iff (ne_of_gt hξ)).2
      dsimp [e, y]
      ring
    have hlin := tailScaleDrift_eq_linear_add_remainder hn hy0 hhξ.le
    have hfLinear : f ξ = -lam * e ξ + b * h ξ + rem ξ := by
      simpa [f, e, lam, b, m, rem] using hlin
    let force : ℝ := b * s ξ / ξ +
      (rem ξ - q / ξ ^ 2 - q₃ / ξ ^ 3) + 3 * C / ξ ^ 4
    have htdEq : td ξ = -lam * t ξ + force := by
      dsimp [td, t, force]
      rw [hfLinear, hhRel]
      dsimp [s, r]
      field_simp [ne_of_gt hξ]
      linear_combination ξ ^ 3 * hcancel + ξ ^ 2 * hcoeff + ξ * hcoeff₃
    have hbterm : |b * s ξ / ξ| ≤ |b| * K₃ / ξ ^ 4 := by
      rw [abs_div, abs_mul, abs_of_pos hξ]
      have hmul := mul_le_mul_of_nonneg_left hsInvξ (abs_nonneg b)
      have hdiv := div_le_div_of_nonneg_right hmul hξ.le
      calc
        |b| * |s ξ| / ξ ≤ (|b| * (K₃ / ξ ^ 3)) / ξ := hdiv
        _ = |b| * K₃ / ξ ^ 4 := by field_simp [ne_of_gt hξ]
    have hCterm : |3 * C / ξ ^ 4| = 3 * |C| / ξ ^ 4 := by
      rw [abs_div, abs_mul, abs_of_pos (pow_pos hξ 4)]
      norm_num
    have hforce : |force| ≤ G / ξ ^ 4 := by
      calc
        |force| ≤ |b * s ξ / ξ| +
            |rem ξ - q / ξ ^ 2 - q₃ / ξ ^ 3| + |3 * C / ξ ^ 4| := by
          dsimp [force]
          linarith [abs_add_le
            (b * s ξ / ξ + (rem ξ - q / ξ ^ 2 - q₃ / ξ ^ 3))
            (3 * C / ξ ^ 4),
            abs_add_le (b * s ξ / ξ)
              (rem ξ - q / ξ ^ 2 - q₃ / ξ ^ 3)]
        _ ≤ |b| * K₃ / ξ ^ 4 + K₄ / ξ ^ 4 +
            3 * |C| / ξ ^ 4 := by rw [hCterm]; linarith
        _ = G / ξ ^ 4 := by dsimp [G]; ring
    have hforceSq : force ^ 2 ≤ G ^ 2 / ξ ^ 8 := by
      have hsquare := (sq_le_sq₀ (abs_nonneg force)
        (div_nonneg hG (by positivity : 0 ≤ ξ ^ 4))).2 hforce
      calc
        force ^ 2 = |force| ^ 2 := by rw [sq_abs]
        _ ≤ (G / ξ ^ 4) ^ 2 := hsquare
        _ = G ^ 2 / ξ ^ 8 := by field_simp [ne_of_gt hξ]
    have hyoung : 2 * t ξ * force ≤
        lam * (t ξ) ^ 2 + force ^ 2 / lam := by
      have hsquare := sq_nonneg (lam * t ξ - force)
      rw [show lam * (t ξ) ^ 2 + force ^ 2 / lam =
        (lam ^ 2 * (t ξ) ^ 2 + force ^ 2) / lam by
          field_simp [ne_of_gt hlam]]
      apply (le_div_iff₀ hlam).2
      nlinarith
    dsimp [ud, u]
    rw [htdEq]
    have henergy : 2 * t ξ * (-lam * t ξ + force) =
        -2 * lam * (t ξ) ^ 2 + 2 * t ξ * force := by ring
    rw [henergy]
    have hforceD : force ^ 2 / lam ≤ D / ξ ^ 8 := by
      calc
        force ^ 2 / lam ≤ (G ^ 2 / ξ ^ 8) / lam :=
          div_le_div_of_nonneg_right hforceSq hlam.le
        _ = D / ξ ^ 8 := by dsimp [D]; ring
    nlinarith [hyoung, hforceD]
  obtain ⟨M, hM, hMbound⟩ := stableEnergy_eventually_invPow
    (w := u) (wd := ud) (lam := lam) (D := D) 8
      hlam hD hu0 (Eventually.of_forall fun ξ ↦ sq_nonneg (t ξ))
      huDeriv hstable
  let K : ℝ := M + 1
  have hK : 0 < K := by dsimp [K]; linarith
  refine ⟨K, hK, ?_⟩
  filter_upwards [hMbound, eventually_gt_atTop (0 : ℝ)] with ξ huBound hξ
  have hsq : |t ξ| ^ 2 ≤ M / ξ ^ 8 := by
    simpa [u, sq_abs] using huBound
  have hMleK2 : M ≤ K ^ 2 := by
    dsimp [K]
    nlinarith [sq_nonneg M]
  have hrightSq : M / ξ ^ 8 ≤ (K / ξ ^ 4) ^ 2 := by
    rw [show (K / ξ ^ 4) ^ 2 = K ^ 2 / ξ ^ 8 by
      field_simp [ne_of_gt hξ]]
    exact div_le_div_of_nonneg_right hMleK2 (by positivity)
  have habs : |t ξ| ≤ K / ξ ^ 4 := by
    apply (sq_le_sq₀ (abs_nonneg _) (div_nonneg hK.le (by positivity))).1
    exact hsq.trans hrightSq
  simpa [t, s, r, e, y, A, B, C] using habs

/-- The same third correction in the original variable `h`. -/
theorem bryantFirstIntegral_one_h_thirdCorrection_eventually
    {n R : ℝ} {h p : ℝ → ℝ}
    (hn : 3 ≤ n) (hR : 0 < R)
    (hh : ∀ ξ, R ≤ ξ → 0 < h ξ)
    (hh1 : ∀ ξ, R ≤ ξ → h ξ ≤ 1)
    (hp : ∀ ξ, R ≤ ξ → p ξ ≤ 0)
    (hI : ∀ ξ, R ≤ ξ → bryantFirstIntegral n ξ (h ξ) (p ξ) = 1)
    (hhp : ∀ ξ, R ≤ ξ → HasDerivAt h (p ξ) ξ) :
    ∃ K > 0, ∀ᶠ ξ : ℝ in atTop,
      |h ξ - 1 / ξ - firstTailCoefficient n / ξ ^ 2 -
          secondTailCoefficient n / ξ ^ 3 -
          thirdTailCoefficient n / ξ ^ 4| ≤ K / ξ ^ 5 := by
  obtain ⟨K, hK, hrem⟩ :=
    bryantFirstIntegral_one_tailThirdCorrection_eventually
      hn hR hh hh1 hp hI hhp
  refine ⟨K, hK, ?_⟩
  filter_upwards [hrem, eventually_gt_atTop (0 : ℝ)] with ξ hbound hξ
  have hid : h ξ - 1 / ξ - firstTailCoefficient n / ξ ^ 2 -
        secondTailCoefficient n / ξ ^ 3 - thirdTailCoefficient n / ξ ^ 4 =
      (ξ * h ξ - 1 - firstTailCoefficient n / ξ -
        secondTailCoefficient n / ξ ^ 2 - thirdTailCoefficient n / ξ ^ 3) /
        ξ := by
    field_simp [ne_of_gt hξ]
  rw [hid, abs_div, abs_of_pos hξ]
  calc
    |ξ * h ξ - 1 - firstTailCoefficient n / ξ -
        secondTailCoefficient n / ξ ^ 2 - thirdTailCoefficient n / ξ ^ 3| /
          ξ ≤ (K / ξ ^ 4) / ξ :=
      div_le_div_of_nonneg_right hbound hξ.le
    _ = K / ξ ^ 5 := by field_simp [ne_of_gt hξ]

/-! ## Honest finite-order foundation for arbitrary formal coefficients -/

/-- The nonlinear part of the coefficient of `z^r` in `tailResidual` for a
formal jet `H(z)=sum a_k z^k`.  Only entries `a_0,...,a_r` occur. -/
noncomputable def tailJetNonlinearCoefficient
    (n : ℝ) (a : ℕ → ℝ) (r : ℕ) : ℝ :=
  ∑ i ∈ Finset.range (r + 1),
    let j := r - i
    (2 * (j * (j - 1) : ℕ) + 6 * j + (5 - n) - i * j : ℝ) *
      a i * a j

/-- The full formal `z^r` coefficient of `tailResidual`. -/
noncomputable def tailJetResidualCoefficient
    (n : ℝ) (a : ℕ → ℝ) (r : ℕ) : ℝ :=
  tailJetNonlinearCoefficient n a r -
    (n - 2) * (r + 1) * a (r + 1)

/-- The triangular step forced by vanishing of the `r`-th residual
coefficient.  This is algebraic data, not a convergence assertion. -/
noncomputable def tailCoefficientStep
    (n : ℝ) (a : ℕ → ℝ) (r : ℕ) : ℝ :=
  tailJetNonlinearCoefficient n a r / ((n - 2) * (r + 1))

/-- Away from the singular dimension `n=2`, cancellation at order `r` is
equivalent to the explicit next-coefficient recurrence. -/
theorem tailJetResidualCoefficient_eq_zero_iff
    {n : ℝ} (hn : n ≠ 2) (a : ℕ → ℝ) (r : ℕ) :
    tailJetResidualCoefficient n a r = 0 ↔
      a (r + 1) = tailCoefficientStep n a r := by
  have hnsub : n - 2 ≠ 0 := sub_ne_zero.mpr hn
  have hrpos : (0 : ℝ) < r + 1 := by positivity
  have hden : (n - 2) * (r + 1 : ℝ) ≠ 0 :=
    mul_ne_zero hnsub (ne_of_gt hrpos)
  rw [tailJetResidualCoefficient, tailCoefficientStep]
  constructor
  · intro hzero
    apply (eq_div_iff hden).2
    nlinarith
  · intro hstep
    rw [eq_div_iff hden] at hstep
    nlinarith

/-- A sequence satisfies the all-orders *formal* tail recurrence when it is
normalised by `a_0=1` and every finite residual coefficient vanishes. -/
def SatisfiesFormalTailRecurrence (n : ℝ) (a : ℕ → ℝ) : Prop :=
  a 0 = 1 ∧ ∀ r, tailJetResidualCoefficient n a r = 0

/-- The residual and step formulations of the formal recurrence agree. -/
theorem satisfiesFormalTailRecurrence_iff_steps
    {n : ℝ} (hn : n ≠ 2) (a : ℕ → ℝ) :
    SatisfiesFormalTailRecurrence n a ↔
      a 0 = 1 ∧ ∀ r, a (r + 1) = tailCoefficientStep n a r := by
  simp only [SatisfiesFormalTailRecurrence]
  constructor
  · rintro ⟨hzero, hres⟩
    exact ⟨hzero, fun r ↦ (tailJetResidualCoefficient_eq_zero_iff hn a r).1
      (hres r)⟩
  · rintro ⟨hzero, hstep⟩
    exact ⟨hzero, fun r ↦ (tailJetResidualCoefficient_eq_zero_iff hn a r).2
      (hstep r)⟩

/-- The triangular coefficient step depends only on the already constructed
coefficients `a_0,...,a_r`. -/
theorem tailCoefficientStep_congr_of_le
    {n : ℝ} {a b : ℕ → ℝ} {r : ℕ}
    (h : ∀ k ≤ r, a k = b k) :
    tailCoefficientStep n a r = tailCoefficientStep n b r := by
  unfold tailCoefficientStep tailJetNonlinearCoefficient
  congr 1
  apply Finset.sum_congr rfl
  intro i hi
  have hir : i ≤ r := Nat.le_of_lt_succ (Finset.mem_range.1 hi)
  simp only
  rw [h i hir, h (r - i) (Nat.sub_le r i)]

/-- The canonical formal tail coefficients, constructed one triangular step
at a time.  This definition is formal: it makes no convergence claim. -/
noncomputable def formalTailCoefficients (n : ℝ) : ℕ → ℝ :=
  WellFounded.fix Nat.lt_wfRel.wf fun r rec ↦
    if _hr : r = 0 then 1
    else tailCoefficientStep n
      (fun k ↦ if hk : k < r then rec k hk else 0) (r - 1)

@[simp] theorem formalTailCoefficients_zero (n : ℝ) :
    formalTailCoefficients n 0 = 1 := by
  rw [formalTailCoefficients, WellFounded.fix_eq]
  simp

theorem formalTailCoefficients_succ (n : ℝ) (r : ℕ) :
    formalTailCoefficients n (r + 1) =
      tailCoefficientStep n (formalTailCoefficients n) r := by
  rw [formalTailCoefficients, WellFounded.fix_eq]
  simp only [Nat.add_eq_zero_iff, Nat.one_ne_zero, and_false, ↓reduceDIte,
    Nat.add_sub_cancel]
  apply tailCoefficientStep_congr_of_le
  intro k hk
  simp only [show k < r + 1 from Nat.lt_succ_iff.mpr hk, ↓reduceDIte]

/-- The canonical coefficients solve every formal residual equation whenever
the triangular denominator is nonzero. -/
theorem formalTailCoefficients_satisfies
    {n : ℝ} (hn : n ≠ 2) :
    SatisfiesFormalTailRecurrence n (formalTailCoefficients n) := by
  rw [satisfiesFormalTailRecurrence_iff_steps hn]
  exact ⟨formalTailCoefficients_zero n, formalTailCoefficients_succ n⟩

/-! ## Uniform tail stability and finite-order analytic bootstrapping

The comparison theorem below is order-independent.  It turns any finite jet
whose exact scale-drift defect is O(xi^(-k)) into an O(xi^(-k)) approximation
to every physical unit-level Bryant trajectory.  Thus the only remaining
all-orders input is the finite algebraic jet-defect bridge isolated at the end
of this section; no convergence of the infinite formal series is asserted.
-/

noncomputable def tailScaleComparisonFactor
    (n ξ u v : ℝ) : ℝ :=
  let m := n - 2
  2 / ξ -
    (m ^ 2 + (n - 1) * (u / ξ + v / ξ + m) / ξ) /
      (Real.sqrt (tailScaleRadicand n u (u / ξ)) +
        Real.sqrt (tailScaleRadicand n v (v / ξ)))

theorem tailScaleDrift_sub_eq_mul_comparisonFactor
    {n ξ u v : ℝ} (hn : 3 ≤ n) (hξ : 0 < ξ)
    (hu : 0 < u) (hv : 0 < v) :
    tailScaleDrift n u (u / ξ) - tailScaleDrift n v (v / ξ) =
      (u - v) * tailScaleComparisonFactor n ξ u v := by
  let m := n - 2
  let ru := tailScaleRadicand n u (u / ξ)
  let rv := tailScaleRadicand n v (v / ξ)
  let su := Real.sqrt ru
  let sv := Real.sqrt rv
  have hm : 0 < m := by dsimp [m]; linarith
  have hn1 : 0 ≤ n - 1 := by linarith
  have hru : 0 < ru := by
    dsimp [ru, tailScaleRadicand, m]
    have : 0 ≤ (n - 1) * (u / ξ) * (u / ξ + (n - 2)) := by positivity
    nlinarith [sq_pos_of_pos hm, mul_pos (sq_pos_of_pos hm) hu]
  have hrv : 0 < rv := by
    dsimp [rv, tailScaleRadicand, m]
    have : 0 ≤ (n - 1) * (v / ξ) * (v / ξ + (n - 2)) := by positivity
    nlinarith [sq_pos_of_pos hm, mul_pos (sq_pos_of_pos hm) hv]
  have hsu : 0 < su := by dsimp [su]; exact Real.sqrt_pos.2 hru
  have hsv : 0 < sv := by dsimp [sv]; exact Real.sqrt_pos.2 hrv
  have hsu2 : su ^ 2 = ru := by dsimp [su]; exact Real.sq_sqrt hru.le
  have hsv2 : sv ^ 2 = rv := by dsimp [sv]; exact Real.sq_sqrt hrv.le
  have hradDiff : ru - rv = (u - v) *
      (m ^ 2 + (n - 1) * (u / ξ + v / ξ + m) / ξ) := by
    dsimp [ru, rv, tailScaleRadicand, m]
    field_simp [ne_of_gt hξ]
    ring
  have hsqrtDiff : su - sv = (u - v) *
      (m ^ 2 + (n - 1) * (u / ξ + v / ξ + m) / ξ) /
        (su + sv) := by
    apply (eq_div_iff (ne_of_gt (add_pos hsu hsv))).2
    rw [show (su - sv) * (su + sv) = su ^ 2 - sv ^ 2 by ring,
      hsu2, hsv2, hradDiff]
  dsimp [tailScaleDrift, tailScaleComparisonFactor]
  change m + 2 * (u / ξ) - su - (m + 2 * (v / ξ) - sv) =
    (u - v) * (2 / ξ -
      (m ^ 2 + (n - 1) * (u / ξ + v / ξ + m) / ξ) / (su + sv))
  calc
    m + 2 * (u / ξ) - su - (m + 2 * (v / ξ) - sv) =
        2 * (u - v) / ξ - (su - sv) := by ring
    _ = (u - v) * (2 / ξ -
        (m ^ 2 + (n - 1) * (u / ξ + v / ξ + m) / ξ) / (su + sv)) := by
      rw [hsqrtDiff]
      ring

theorem tailScaleComparisonFactor_tendsto
    {n : ℝ} (hn : 3 ≤ n) {u v : ℝ → ℝ}
    (hu : Tendsto u atTop (nhds 1))
    (hv : Tendsto v atTop (nhds 1)) :
    Tendsto (fun ξ ↦ tailScaleComparisonFactor n ξ (u ξ) (v ξ))
      atTop (nhds (-((n - 2) / 2))) := by
  let m := n - 2
  have hm : 0 < m := by dsimp [m]; linarith
  have hz : Tendsto (fun ξ : ℝ ↦ 1 / ξ) atTop (nhds 0) := by
    simpa only [one_div] using (tendsto_inv_atTop_zero :
      Tendsto (fun ξ : ℝ ↦ ξ⁻¹) atTop (nhds 0))
  have huDiv : Tendsto (fun ξ ↦ u ξ / ξ) atTop (nhds 0) := by
    convert hu.mul hz using 1
    · funext ξ; ring
    · norm_num
  have hvDiv : Tendsto (fun ξ ↦ v ξ / ξ) atTop (nhds 0) := by
    convert hv.mul hz using 1
    · funext ξ; ring
    · norm_num
  have hru : Tendsto
      (fun ξ ↦ tailScaleRadicand n (u ξ) (u ξ / ξ))
      atTop (nhds (m ^ 2)) := by
    have hm2 : Tendsto (fun _ : ℝ ↦ m ^ 2) atTop (nhds (m ^ 2)) :=
      tendsto_const_nhds
    have hn1 : Tendsto (fun _ : ℝ ↦ n - 1) atTop (nhds (n - 1)) :=
      tendsto_const_nhds
    have hm' : Tendsto (fun _ : ℝ ↦ m) atTop (nhds m) :=
      tendsto_const_nhds
    convert (hm2.mul hu).add ((hn1.mul huDiv).mul (huDiv.add hm')) using 1
    · funext ξ; simp [tailScaleRadicand, m]
    · norm_num
  have hrv : Tendsto
      (fun ξ ↦ tailScaleRadicand n (v ξ) (v ξ / ξ))
      atTop (nhds (m ^ 2)) := by
    have hm2 : Tendsto (fun _ : ℝ ↦ m ^ 2) atTop (nhds (m ^ 2)) :=
      tendsto_const_nhds
    have hn1 : Tendsto (fun _ : ℝ ↦ n - 1) atTop (nhds (n - 1)) :=
      tendsto_const_nhds
    have hm' : Tendsto (fun _ : ℝ ↦ m) atTop (nhds m) :=
      tendsto_const_nhds
    convert (hm2.mul hv).add ((hn1.mul hvDiv).mul (hvDiv.add hm')) using 1
    · funext ξ; simp [tailScaleRadicand, m]
    · norm_num
  have hsu : Tendsto
      (fun ξ ↦ Real.sqrt (tailScaleRadicand n (u ξ) (u ξ / ξ)))
      atTop (nhds m) := by
    have ht := hru.sqrt
    convert ht using 1
    simp [Real.sqrt_sq_eq_abs, abs_of_pos hm]
  have hsv : Tendsto
      (fun ξ ↦ Real.sqrt (tailScaleRadicand n (v ξ) (v ξ / ξ)))
      atTop (nhds m) := by
    have ht := hrv.sqrt
    convert ht using 1
    simp [Real.sqrt_sq_eq_abs, abs_of_pos hm]
  have hL : Tendsto (fun ξ ↦
      m ^ 2 + (n - 1) * (u ξ / ξ + v ξ / ξ + m) / ξ)
      atTop (nhds (m ^ 2)) := by
    have hm2 : Tendsto (fun _ : ℝ ↦ m ^ 2) atTop (nhds (m ^ 2)) :=
      tendsto_const_nhds
    have hn1 : Tendsto (fun _ : ℝ ↦ n - 1) atTop (nhds (n - 1)) :=
      tendsto_const_nhds
    have hm' : Tendsto (fun _ : ℝ ↦ m) atTop (nhds m) :=
      tendsto_const_nhds
    convert hm2.add (((hn1.mul (huDiv.add (hvDiv.add hm'))).mul hz)) using 1
    · funext ξ; ring
    · norm_num
  have hquot := hL.div (hsu.add hsv) (by nlinarith [hm])
  have htwo : Tendsto (fun ξ : ℝ ↦ 2 / ξ) atTop (nhds 0) := by
    have hc : Tendsto (fun _ : ℝ ↦ (2 : ℝ)) atTop (nhds 2) :=
      tendsto_const_nhds
    simpa [div_eq_mul_inv] using hc.mul hz
  have hout := htwo.sub hquot
  have hlim : 0 - m ^ 2 / (m + m) = -(m / 2) := by
    field_simp [ne_of_gt hm]
    ring
  rw [hlim] at hout
  simpa [tailScaleComparisonFactor, m] using hout

theorem tailScaleDrift_strongContraction_eventually
    {n : ℝ} (hn : 3 ≤ n) {u v : ℝ → ℝ}
    (hu : Tendsto u atTop (nhds 1))
    (hv : Tendsto v atTop (nhds 1)) :
    ∃ μ > 0, ∀ᶠ ξ : ℝ in atTop,
      (u ξ - v ξ) *
          (tailScaleDrift n (u ξ) (u ξ / ξ) -
            tailScaleDrift n (v ξ) (v ξ / ξ)) ≤
        -μ * (u ξ - v ξ) ^ 2 := by
  let m := n - 2
  let μ := m / 4
  have hm : 0 < m := by dsimp [m]; linarith
  have hμ : 0 < μ := by dsimp [μ]; positivity
  have hfac := tailScaleComparisonFactor_tendsto hn hu hv
  have hfacLt : ∀ᶠ ξ : ℝ in atTop,
      tailScaleComparisonFactor n ξ (u ξ) (v ξ) < -μ := by
    apply (tendsto_order.1 hfac).2
    dsimp [μ, m]
    linarith
  have huPos : ∀ᶠ ξ : ℝ in atTop, 0 < u ξ :=
    (tendsto_order.1 hu).1 0 zero_lt_one
  have hvPos : ∀ᶠ ξ : ℝ in atTop, 0 < v ξ :=
    (tendsto_order.1 hv).1 0 zero_lt_one
  refine ⟨μ, hμ, ?_⟩
  filter_upwards [hfacLt, huPos, hvPos, eventually_gt_atTop (0 : ℝ)]
      with ξ hfacξ huξ hvξ hξ
  rw [tailScaleDrift_sub_eq_mul_comparisonFactor hn hξ huξ hvξ]
  calc
    (u ξ - v ξ) *
        ((u ξ - v ξ) * tailScaleComparisonFactor n ξ (u ξ) (v ξ)) =
      tailScaleComparisonFactor n ξ (u ξ) (v ξ) * (u ξ - v ξ) ^ 2 := by
        ring
    _ ≤ -μ * (u ξ - v ξ) ^ 2 :=
      mul_le_mul_of_nonneg_right hfacξ.le (sq_nonneg _)

theorem bryantFirstIntegral_one_tracks_tailApproximation
    {n R : ℝ} {h p v vd : ℝ → ℝ} (k : ℕ)
    (hn : 3 ≤ n) (hR : 0 < R)
    (hh : ∀ ξ, R ≤ ξ → 0 < h ξ)
    (hh1 : ∀ ξ, R ≤ ξ → h ξ ≤ 1)
    (hp : ∀ ξ, R ≤ ξ → p ξ ≤ 0)
    (hI : ∀ ξ, R ≤ ξ → bryantFirstIntegral n ξ (h ξ) (p ξ) = 1)
    (hhp : ∀ ξ, R ≤ ξ → HasDerivAt h (p ξ) ξ)
    (hv : Tendsto v atTop (nhds 1))
    (hvd : ∀ᶠ ξ : ℝ in atTop, HasDerivAt v (vd ξ) ξ)
    {D : ℝ} (hD : 0 < D)
    (hdefect : ∀ᶠ ξ : ℝ in atTop,
      |vd ξ - tailScaleDrift n (v ξ) (v ξ / ξ)| ≤ D / ξ ^ k) :
    ∃ K > 0, ∀ᶠ ξ : ℝ in atTop,
      |ξ * h ξ - v ξ| ≤ K / ξ ^ k := by
  let y : ℝ → ℝ := fun ξ ↦ ξ * h ξ
  let f : ℝ → ℝ := fun ξ ↦ tailScaleDrift n (y ξ) (y ξ / ξ)
  let r : ℝ → ℝ := fun ξ ↦ y ξ - v ξ
  let rd : ℝ → ℝ := fun ξ ↦ f ξ - vd ξ
  let w : ℝ → ℝ := fun ξ ↦ (r ξ) ^ 2
  let wd : ℝ → ℝ := fun ξ ↦ 2 * r ξ * rd ξ
  have hy :=
    bryantFirstIntegral_one_tailScale_tendsto_one_of_physicalDerivative
      hn hR hh hh1 hp hI hhp
  have hy' : Tendsto y atTop (nhds 1) := by simpa [y] using hy
  have hr0 : Tendsto r atTop (nhds 0) := by simpa [r] using hy'.sub hv
  have hw0 : Tendsto w atTop (nhds 0) := by simpa [w] using hr0.pow 2
  obtain ⟨μ, hμ, hcontract⟩ := tailScaleDrift_strongContraction_eventually hn hy' hv
  have hRtop : ∀ᶠ ξ : ℝ in atTop, R ≤ ξ := eventually_ge_atTop R
  have hξpos : ∀ᶠ ξ : ℝ in atTop, 0 < ξ := eventually_gt_atTop 0
  have hwDeriv : ∀ᶠ ξ : ℝ in atTop, HasDerivAt w (wd ξ) ξ := by
    filter_upwards [hRtop, hξpos, hvd] with ξ hξR hξ hvdξ
    have hyDeriv := bryantFirstIntegral_one_tailScale_hasDerivAt
      hn (hR.trans_le hξR) (hh ξ hξR) (hp ξ hξR)
        (hI ξ hξR) (hhp ξ hξR)
    have hhRel : h ξ = y ξ / ξ := by
      apply (eq_div_iff (ne_of_gt hξ)).2
      dsimp [y]
      ring
    have hyDeriv' : HasDerivAt y (f ξ) ξ := by
      rw [show f ξ = tailScaleDrift n (y ξ) (h ξ) by rw [hhRel]]
      simpa [y, tailScaleDrift, tailScaleRadicand] using hyDeriv
    have hrDeriv : HasDerivAt r (rd ξ) ξ := by
      exact hyDeriv'.sub hvdξ
    have hwDeriv' : HasDerivAt (fun x : ℝ ↦ r x * r x)
        (rd ξ * r ξ + r ξ * rd ξ) ξ := hrDeriv.mul hrDeriv
    have hwDeriv'' : HasDerivAt (fun x : ℝ ↦ (r x) ^ 2)
        (2 * r ξ * rd ξ) ξ := by
      convert hwDeriv' using 1 <;> ring_nf
    exact hwDeriv''
  let E : ℝ := D ^ 2 / μ
  have hE : 0 ≤ E := by dsimp [E]; positivity
  have hstable : ∀ᶠ ξ : ℝ in atTop,
      wd ξ ≤ -μ * w ξ + E / ξ ^ (k * 2) := by
    filter_upwards [hcontract, hdefect, hξpos]
      with ξ hcontractξ hdefectξ hξ
    let driftV := tailScaleDrift n (v ξ) (v ξ / ξ)
    let force := driftV - vd ξ
    have hforce : |force| ≤ D / ξ ^ k := by
      have habs : |force| = |vd ξ - driftV| := by
        dsimp [force]
        rw [show driftV - vd ξ = -(vd ξ - driftV) by ring, abs_neg]
      rw [habs]
      simpa [driftV] using hdefectξ
    have hforceSq : force ^ 2 ≤ D ^ 2 / ξ ^ (k * 2) := by
      have hsquare := (sq_le_sq₀ (abs_nonneg force)
        (div_nonneg hD.le (pow_nonneg hξ.le k))).2 hforce
      calc
        force ^ 2 = |force| ^ 2 := by rw [sq_abs]
        _ ≤ (D / ξ ^ k) ^ 2 := hsquare
        _ = D ^ 2 / ξ ^ (k * 2) := by rw [div_pow, pow_mul]
    have hyoung : 2 * r ξ * force ≤
        μ * (r ξ) ^ 2 + force ^ 2 / μ := by
      have hsquare := sq_nonneg (μ * r ξ - force)
      rw [show μ * (r ξ) ^ 2 + force ^ 2 / μ =
        (μ ^ 2 * (r ξ) ^ 2 + force ^ 2) / μ by
          field_simp [ne_of_gt hμ]]
      apply (le_div_iff₀ hμ).2
      nlinarith
    have hrdEq : rd ξ =
        (tailScaleDrift n (y ξ) (y ξ / ξ) - driftV) + force := by
      dsimp [rd, f, force]
      ring
    have hforceE : force ^ 2 / μ ≤ E / ξ ^ (k * 2) := by
      calc
        force ^ 2 / μ ≤ (D ^ 2 / ξ ^ (k * 2)) / μ :=
          div_le_div_of_nonneg_right hforceSq hμ.le
        _ = E / ξ ^ (k * 2) := by dsimp [E]; ring
    dsimp [wd, w]
    rw [hrdEq]
    have hsplit : 2 * r ξ *
        ((tailScaleDrift n (y ξ) (y ξ / ξ) - driftV) + force) =
      2 * (r ξ * (tailScaleDrift n (y ξ) (y ξ / ξ) - driftV)) +
        2 * r ξ * force := by ring
    rw [hsplit]
    dsimp [r] at hcontractξ ⊢
    nlinarith [hcontractξ, hyoung, hforceE]
  obtain ⟨M, hM, hMbound⟩ := stableEnergy_eventually_invPow
    (w := w) (wd := wd) (lam := μ) (D := E) (k * 2)
      hμ hE hw0 (Eventually.of_forall fun ξ ↦ sq_nonneg (r ξ))
      hwDeriv hstable
  let K : ℝ := M + 1
  have hK : 0 < K := by dsimp [K]; linarith
  refine ⟨K, hK, ?_⟩
  filter_upwards [hMbound, hξpos] with ξ hwBound hξ
  have hsq : |r ξ| ^ 2 ≤ M / ξ ^ (k * 2) := by
    simpa [w, sq_abs] using hwBound
  have hMleK2 : M ≤ K ^ 2 := by
    dsimp [K]
    nlinarith [sq_nonneg M]
  have hrightSq : M / ξ ^ (k * 2) ≤ (K / ξ ^ k) ^ 2 := by
    rw [div_pow, pow_mul]
    exact div_le_div_of_nonneg_right hMleK2 (by positivity)
  have habs : |r ξ| ≤ K / ξ ^ k := by
    apply (sq_le_sq₀ (abs_nonneg _)
      (div_nonneg hK.le (pow_nonneg hξ.le k))).1
    exact hsq.trans hrightSq
  simpa [r, y] using habs

noncomputable def tailJetValue (a : ℕ → ℝ) (N : ℕ) (ξ : ℝ) : ℝ :=
  ∑ j ∈ Finset.range (N + 1), a j / ξ ^ j

noncomputable def tailJetVelocity (a : ℕ → ℝ) (N : ℕ) (ξ : ℝ) : ℝ :=
  ∑ j ∈ Finset.range (N + 1), -(j : ℝ) * a j / ξ ^ (j + 1)

theorem tendsto_const_div_pow_atTop_zero (c : ℝ) {k : ℕ} (hk : 0 < k) :
    Tendsto (fun ξ : ℝ ↦ c / ξ ^ k) atTop (nhds 0) := by
  exact Tendsto.const_div_atTop (tendsto_pow_atTop hk.ne') c

theorem tailJetValue_tendsto
    {a : ℕ → ℝ} {N : ℕ} (ha0 : a 0 = 1) :
    Tendsto (tailJetValue a N) atTop (nhds 1) := by
  have hterm : ∀ j ∈ Finset.range (N + 1),
      Tendsto (fun ξ : ℝ ↦ a j / ξ ^ j) atTop
        (nhds (if j = 0 then a j else 0)) := by
    intro j hj
    by_cases hj0 : j = 0
    · subst j
      simpa using (tendsto_const_nhds :
        Tendsto (fun _ : ℝ ↦ a 0) atTop (nhds (a 0)))
    · simpa [hj0] using tendsto_const_div_pow_atTop_zero (a j)
        (Nat.pos_of_ne_zero hj0)
  have hsum := tendsto_finsetSum (Finset.range (N + 1)) hterm
  convert hsum using 1
  · funext ξ
    simp [tailJetValue]
  · simp [ha0]

theorem tailJetValue_hasDerivAt
    {a : ℕ → ℝ} {N : ℕ} {ξ : ℝ} (hξ : ξ ≠ 0) :
    HasDerivAt (tailJetValue a N) (tailJetVelocity a N ξ) ξ := by
  have hterm : ∀ j ∈ Finset.range (N + 1),
      HasDerivAt (fun x : ℝ ↦ a j / x ^ j)
        (-(j : ℝ) * a j / ξ ^ (j + 1)) ξ := by
    intro j hj
    by_cases hj0 : j = 0
    · subst j
      simpa using (hasDerivAt_const ξ (a 0))
    · obtain ⟨q, rfl⟩ := Nat.exists_eq_succ_of_ne_zero hj0
      have hquot := (hasDerivAt_const ξ (a (q + 1))).div
        ((hasDerivAt_id ξ).pow (q + 1)) (pow_ne_zero (q + 1) hξ)
      simp only [Function.id_def, Pi.pow_apply, zero_mul, zero_sub] at hquot
      exact hquot.congr_deriv (by
        field_simp [hξ]
        simp [Nat.succ_eq_add_one, pow_succ]
        ring)
  change HasDerivAt
    (fun x : ℝ ↦ ∑ j ∈ Finset.range (N + 1), a j / x ^ j)
    (tailJetVelocity a N ξ) ξ
  simpa [tailJetVelocity] using
    HasDerivAt.fun_sum hterm

def TailJetDriftDefectEstimate
    (n : ℝ) (a : ℕ → ℝ) (N : ℕ) : Prop :=
  ∃ D > 0, ∀ᶠ ξ : ℝ in atTop,
    |tailJetVelocity a N ξ -
        tailScaleDrift n (tailJetValue a N ξ)
          (tailJetValue a N ξ / ξ)| ≤ D / ξ ^ (N + 1)

theorem bryantFirstIntegral_one_tailFiniteOrder_of_jetDefect
    {n R : ℝ} {h p : ℝ → ℝ} {a : ℕ → ℝ} (N : ℕ)
    (hn : 3 ≤ n) (hR : 0 < R)
    (hh : ∀ ξ, R ≤ ξ → 0 < h ξ)
    (hh1 : ∀ ξ, R ≤ ξ → h ξ ≤ 1)
    (hp : ∀ ξ, R ≤ ξ → p ξ ≤ 0)
    (hI : ∀ ξ, R ≤ ξ → bryantFirstIntegral n ξ (h ξ) (p ξ) = 1)
    (hhp : ∀ ξ, R ≤ ξ → HasDerivAt h (p ξ) ξ)
    (ha0 : a 0 = 1)
    (hjet : TailJetDriftDefectEstimate n a N) :
    ∃ K > 0, ∀ᶠ ξ : ℝ in atTop,
      |ξ * h ξ - ∑ j ∈ Finset.range (N + 1), a j / ξ ^ j| ≤
        K / ξ ^ (N + 1) := by
  rcases hjet with ⟨D, hD, hdefect⟩
  have hv := tailJetValue_tendsto (N := N) ha0
  have hvd : ∀ᶠ ξ : ℝ in atTop,
      HasDerivAt (tailJetValue a N) (tailJetVelocity a N ξ) ξ := by
    filter_upwards [eventually_gt_atTop (0 : ℝ)] with ξ hξ
    exact tailJetValue_hasDerivAt (ne_of_gt hξ)
  simpa [tailJetValue] using
    bryantFirstIntegral_one_tracks_tailApproximation (v := tailJetValue a N)
      (vd := tailJetVelocity a N) (N + 1)
      hn hR hh hh1 hp hI hhp hv hvd hD hdefect

noncomputable def tailHJetValue (a : ℕ → ℝ) (N : ℕ) (ξ : ℝ) : ℝ :=
  ∑ j ∈ Finset.range (N + 1), a j / ξ ^ (j + 1)

theorem tailHJetValue_eq_tailJetValue_div
    {a : ℕ → ℝ} {N : ℕ} {ξ : ℝ} (hξ : ξ ≠ 0) :
    tailHJetValue a N ξ = tailJetValue a N ξ / ξ := by
  simp only [tailHJetValue, tailJetValue, Finset.sum_div]
  apply Finset.sum_congr rfl
  intro j hj
  field_simp [hξ]
  simp [pow_succ]
  ring

theorem bryantFirstIntegral_one_h_finiteOrder_of_jetDefect
    {n R : ℝ} {h p : ℝ → ℝ} {a : ℕ → ℝ} (N : ℕ)
    (hn : 3 ≤ n) (hR : 0 < R)
    (hh : ∀ ξ, R ≤ ξ → 0 < h ξ)
    (hh1 : ∀ ξ, R ≤ ξ → h ξ ≤ 1)
    (hp : ∀ ξ, R ≤ ξ → p ξ ≤ 0)
    (hI : ∀ ξ, R ≤ ξ → bryantFirstIntegral n ξ (h ξ) (p ξ) = 1)
    (hhp : ∀ ξ, R ≤ ξ → HasDerivAt h (p ξ) ξ)
    (ha0 : a 0 = 1)
    (hjet : TailJetDriftDefectEstimate n a N) :
    ∃ K > 0, ∀ᶠ ξ : ℝ in atTop,
      |h ξ - ∑ j ∈ Finset.range (N + 1), a j / ξ ^ (j + 1)| ≤
        K / ξ ^ (N + 2) := by
  obtain ⟨K, hK, hbound⟩ := bryantFirstIntegral_one_tailFiniteOrder_of_jetDefect
    N hn hR hh hh1 hp hI hhp ha0 hjet
  refine ⟨K, hK, ?_⟩
  filter_upwards [hbound, eventually_gt_atTop (0 : ℝ)] with ξ hboundξ hξ
  have hjetDiv := tailHJetValue_eq_tailJetValue_div
    (a := a) (N := N) (ξ := ξ) (ne_of_gt hξ)
  have hid : h ξ - tailHJetValue a N ξ =
      (ξ * h ξ - tailJetValue a N ξ) / ξ := by
    rw [hjetDiv]
    field_simp [ne_of_gt hξ]
  change |h ξ - tailHJetValue a N ξ| ≤ K / ξ ^ (N + 2)
  rw [hid, abs_div, abs_of_pos hξ]
  calc
    |ξ * h ξ - tailJetValue a N ξ| / ξ ≤
        (K / ξ ^ (N + 1)) / ξ :=
      div_le_div_of_nonneg_right (by simpa [tailJetValue] using hboundξ)
        hξ.le
    _ = K / ξ ^ (N + 2) := by
      field_simp [ne_of_gt hξ]
      simp [pow_succ]

/-- Every finite truncation has the drift defect required by the uniform
tracking theorem.  This says nothing about convergence as `N -> infinity`. -/
def AllOrdersTailJetDefects (n : ℝ) (a : ℕ → ℝ) : Prop :=
  ∀ N, TailJetDriftDefectEstimate n a N

noncomputable def bridgeTailJetPolynomial (a : ℕ → ℝ) (N : ℕ) : ℝ[X] :=
  ∑ j ∈ Finset.range (N + 1), Polynomial.C (a j) * Polynomial.X ^ j

@[simp] theorem bridge_coeff_tailJetPolynomial
    (a : ℕ → ℝ) (N j : ℕ) :
    (bridgeTailJetPolynomial a N).coeff j = if j ≤ N then a j else 0 := by
  simp only [bridgeTailJetPolynomial, map_sum, coeff_sum, coeff_mul,
    coeff_C, coeff_X_pow]
  simp

noncomputable def bridgeTailSeries (a : ℕ → ℝ) : PowerSeries ℝ :=
  PowerSeries.mk a

noncomputable def bridgeTailResidualSeriesMC
    (m c : ℝ) (H : PowerSeries ℝ) : PowerSeries ℝ :=
  PowerSeries.C 2 * (H * (PowerSeries.X ^ 2 *
      PowerSeries.derivative ℝ (PowerSeries.derivative ℝ H))) +
    PowerSeries.C 6 * (H * (PowerSeries.X *
      PowerSeries.derivative ℝ H)) +
    PowerSeries.C c * (H ^ 2) -
    PowerSeries.C m * PowerSeries.derivative ℝ H -
    (PowerSeries.X * PowerSeries.derivative ℝ H) ^ 2

noncomputable def bridgeTailResidualSeries
    (n : ℝ) (H : PowerSeries ℝ) : PowerSeries ℝ :=
  bridgeTailResidualSeriesMC (n - 2) (5 - n) H

@[simp] theorem bridge_coeff_X_mul_derivative_mk
    (a : ℕ → ℝ) (j : ℕ) :
    PowerSeries.coeff j
      (PowerSeries.X * PowerSeries.derivative ℝ (PowerSeries.mk a)) =
        (j : ℝ) * a j := by
  cases j with
  | zero => simp
  | succ q =>
      rw [show PowerSeries.X = (PowerSeries.X : PowerSeries ℝ) ^ 1 by simp]
      simpa [PowerSeries.coeff_derivative, mul_comm] using
        (PowerSeries.coeff_X_pow_mul
          (PowerSeries.derivative ℝ (PowerSeries.mk a)) 1 q)

@[simp] theorem bridge_coeff_X_sq_mul_secondDerivative_mk
    (a : ℕ → ℝ) (j : ℕ) :
    PowerSeries.coeff j
      (PowerSeries.X ^ 2 *
        PowerSeries.derivative ℝ (PowerSeries.derivative ℝ
          (PowerSeries.mk a))) =
        (j * (j - 1) : ℕ) * a j := by
  cases j with
  | zero => simp
  | succ j =>
      cases j with
      | zero =>
          rw [PowerSeries.coeff_X_pow_mul']
          simp
      | succ q =>
          rw [show q + 1 + 1 = q + 2 by omega,
            PowerSeries.coeff_X_pow_mul]
          simp only [PowerSeries.coeff_derivative, PowerSeries.coeff_mk]
          push_cast
          ring

theorem bridge_coeff_tailResidualSeriesMC
    (m c : ℝ) (a : ℕ → ℝ) (r : ℕ) :
    PowerSeries.coeff r
        (bridgeTailResidualSeriesMC m c (bridgeTailSeries a)) =
      (∑ i ∈ Finset.range (r + 1),
        let j := r - i
        (2 * (j * (j - 1) : ℕ) + 6 * j + c - i * j : ℝ) * a i * a j) -
        m * (r + 1) * a (r + 1) := by
  unfold bridgeTailResidualSeriesMC bridgeTailSeries
  rw [map_sub, map_sub, map_add, map_add]
  simp only [PowerSeries.coeff_C_mul]
  rw [show (PowerSeries.mk a) ^ 2 =
      (PowerSeries.mk a) * (PowerSeries.mk a) by ring,
    show (PowerSeries.X * PowerSeries.derivative ℝ (PowerSeries.mk a)) ^ 2 =
      (PowerSeries.X * PowerSeries.derivative ℝ (PowerSeries.mk a)) *
        (PowerSeries.X * PowerSeries.derivative ℝ (PowerSeries.mk a)) by ring]
  rw [PowerSeries.coeff_mul r (PowerSeries.mk a)
      (PowerSeries.X ^ 2 * PowerSeries.derivative ℝ
        (PowerSeries.derivative ℝ (PowerSeries.mk a))),
    PowerSeries.coeff_mul r (PowerSeries.mk a)
      (PowerSeries.X * PowerSeries.derivative ℝ (PowerSeries.mk a)),
    PowerSeries.coeff_mul r (PowerSeries.mk a) (PowerSeries.mk a),
    PowerSeries.coeff_mul r
      (PowerSeries.X * PowerSeries.derivative ℝ (PowerSeries.mk a))
      (PowerSeries.X * PowerSeries.derivative ℝ (PowerSeries.mk a))]
  simp only [Finset.Nat.sum_antidiagonal_eq_sum_range_succ_mk,
    PowerSeries.coeff_mk, bridge_coeff_X_mul_derivative_mk,
    bridge_coeff_X_sq_mul_secondDerivative_mk,
    PowerSeries.coeff_derivative]
  simp_rw [Finset.mul_sum]
  rw [← Finset.sum_add_distrib, ← Finset.sum_add_distrib,
    sub_right_comm, ← Finset.sum_sub_distrib]
  congr 1
  · apply Finset.sum_congr rfl
    intro i hi
    have hir : i ≤ r := Nat.le_of_lt_succ (Finset.mem_range.1 hi)
    push_cast
    ring
  · push_cast
    ring

theorem bridge_coeff_tailResidualSeries
    (n : ℝ) (a : ℕ → ℝ) (r : ℕ) :
    PowerSeries.coeff r (bridgeTailResidualSeries n (bridgeTailSeries a)) =
      tailJetResidualCoefficient n a r := by
  rw [bridgeTailResidualSeries]
  simpa [tailJetResidualCoefficient, tailJetNonlinearCoefficient] using
    bridge_coeff_tailResidualSeriesMC (n - 2) (5 - n) a r

noncomputable def bridgeScaleResidualSeriesMC
    (m c : ℝ) (H : PowerSeries ℝ) : PowerSeries ℝ :=
  let G := -(PowerSeries.X ^ 2 * PowerSeries.derivative ℝ H)
  let q := PowerSeries.X * H
  PowerSeries.C 2 * PowerSeries.C m * G +
      PowerSeries.C m ^ 2 * (H - 1) -
      PowerSeries.C m * PowerSeries.C c * q -
      PowerSeries.C c * q ^ 2 + PowerSeries.C 4 * q * G - G ^ 2

noncomputable def bridgeScaleResidualSeries
    (n : ℝ) (H : PowerSeries ℝ) : PowerSeries ℝ :=
  bridgeScaleResidualSeriesMC (n - 2) (5 - n) H

theorem bridge_residual_differential_identityMC
    (m c : ℝ) (H : PowerSeries ℝ) :
    H * PowerSeries.derivative ℝ (bridgeScaleResidualSeriesMC m c H) +
        (PowerSeries.C m + 2 * PowerSeries.X * H +
          PowerSeries.X ^ 2 * PowerSeries.derivative ℝ H) *
          bridgeTailResidualSeriesMC m c H -
        PowerSeries.derivative ℝ H * bridgeScaleResidualSeriesMC m c H = 0 := by
  simp only [bridgeScaleResidualSeriesMC, bridgeTailResidualSeriesMC]
  simp only [map_add, map_sub, map_neg, PowerSeries.derivative_C,
    PowerSeries.derivative_X, PowerSeries.derivative_one,
    Derivation.leibniz, PowerSeries.derivative_pow]
  simp only [map_ofNat]
  ring

theorem bridge_residual_differential_identity
    (n : ℝ) (H : PowerSeries ℝ) :
    H * PowerSeries.derivative ℝ (bridgeScaleResidualSeries n H) +
        (PowerSeries.C (n - 2) + 2 * PowerSeries.X * H +
          PowerSeries.X ^ 2 * PowerSeries.derivative ℝ H) *
          bridgeTailResidualSeries n H -
        PowerSeries.derivative ℝ H * bridgeScaleResidualSeries n H = 0 := by
  exact bridge_residual_differential_identityMC (n - 2) (5 - n) H

theorem bridge_tailResidualSeries_eq_zero_of_recurrence
    {n : ℝ} {a : ℕ → ℝ}
    (hrec : SatisfiesFormalTailRecurrence n a) :
    bridgeTailResidualSeries n (bridgeTailSeries a) = 0 := by
  apply PowerSeries.ext
  intro r
  rw [bridge_coeff_tailResidualSeries]
  simpa using hrec.2 r

theorem bridge_coeff_zero_scaleResidualSeries
    {n : ℝ} {a : ℕ → ℝ} (ha0 : a 0 = 1) :
    PowerSeries.coeff 0
      (bridgeScaleResidualSeries n (bridgeTailSeries a)) = 0 := by
  simp [bridgeScaleResidualSeries, bridgeScaleResidualSeriesMC,
    bridgeTailSeries, PowerSeries.coeff_mul, PowerSeries.coeff_derivative,
    PowerSeries.coeff_X_pow, ha0]

theorem bridge_powerSeries_eq_zero_of_crossDerivative_eq
    {H S : PowerSeries ℝ}
    (hH0 : PowerSeries.coeff 0 H = 1)
    (hS0 : PowerSeries.coeff 0 S = 0)
    (hcross : H * PowerSeries.derivative ℝ S =
      PowerSeries.derivative ℝ H * S) :
    S = 0 := by
  apply PowerSeries.ext
  intro k
  suffices PowerSeries.coeff k S = 0 by simpa using this
  induction k using Nat.strong_induction_on with
  | h k ih =>
      cases k with
      | zero => exact hS0
      | succ r =>
          have hc := congrArg (PowerSeries.coeff r) hcross
          simp only [PowerSeries.coeff_mul] at hc
          have hleft :
              (∑ p ∈ Finset.HasAntidiagonal.antidiagonal r,
                PowerSeries.coeff p.1 H *
                  PowerSeries.coeff p.2 (PowerSeries.derivative ℝ S)) =
                (r + 1 : ℝ) * PowerSeries.coeff (r + 1) S := by
            rw [Finset.sum_eq_single (0, r)]
            · simp [hH0, PowerSeries.coeff_derivative, mul_comm]
            · rintro ⟨i, j⟩ hp hne
              have hij : i + j = r :=
                (Finset.HasAntidiagonal.mem_antidiagonal (A := ℕ)).mp hp
              have hi0 : i ≠ 0 := by
                intro hi
                subst i
                simp only [zero_add] at hij
                exact hne (Prod.ext rfl hij)
              have hjlt : j + 1 < r + 1 := by omega
              rw [PowerSeries.coeff_derivative, ih (j + 1) hjlt]
              simp
            · simp
          have hright :
              (∑ p ∈ Finset.HasAntidiagonal.antidiagonal r,
                PowerSeries.coeff p.1 (PowerSeries.derivative ℝ H) *
                  PowerSeries.coeff p.2 S) = 0 := by
            apply Finset.sum_eq_zero
            rintro ⟨i, j⟩ hp
            have hij : i + j = r :=
              (Finset.HasAntidiagonal.mem_antidiagonal (A := ℕ)).mp hp
            have hjlt : j < r + 1 := by omega
            rw [ih j hjlt]
            simp
          rw [hleft, hright] at hc
          have hrpos : (0 : ℝ) < r + 1 := by positivity
          exact (mul_eq_zero.mp hc).resolve_left (ne_of_gt hrpos)

theorem bridge_scaleResidualSeries_eq_zero_of_recurrence
    {n : ℝ} {a : ℕ → ℝ}
    (hrec : SatisfiesFormalTailRecurrence n a) :
    bridgeScaleResidualSeries n (bridgeTailSeries a) = 0 := by
  let H := bridgeTailSeries a
  let S := bridgeScaleResidualSeries n H
  have hT : bridgeTailResidualSeries n H = 0 :=
    bridge_tailResidualSeries_eq_zero_of_recurrence hrec
  have hid := bridge_residual_differential_identity n H
  rw [hT, mul_zero, add_zero] at hid
  apply bridge_powerSeries_eq_zero_of_crossDerivative_eq
      (H := H) (S := S)
  · simpa [H, bridgeTailSeries] using hrec.1
  · exact bridge_coeff_zero_scaleResidualSeries hrec.1
  · exact sub_eq_zero.mp hid

def BridgeSeriesAgreeThrough
    (r : ℕ) (F G : PowerSeries ℝ) : Prop :=
  ∀ k ≤ r, PowerSeries.coeff k F = PowerSeries.coeff k G

namespace BridgeSeriesAgreeThrough

theorem refl (r : ℕ) (F : PowerSeries ℝ) :
    BridgeSeriesAgreeThrough r F F := fun _ _ ↦ rfl

theorem add {r : ℕ} {F F' G G' : PowerSeries ℝ}
    (hF : BridgeSeriesAgreeThrough r F F')
    (hG : BridgeSeriesAgreeThrough r G G') :
    BridgeSeriesAgreeThrough r (F + G) (F' + G') := by
  intro k hk
  simp only [map_add]
  rw [hF k hk, hG k hk]

theorem neg {r : ℕ} {F F' : PowerSeries ℝ}
    (hF : BridgeSeriesAgreeThrough r F F') :
    BridgeSeriesAgreeThrough r (-F) (-F') := by
  intro k hk
  simp only [map_neg]
  rw [hF k hk]

theorem sub {r : ℕ} {F F' G G' : PowerSeries ℝ}
    (hF : BridgeSeriesAgreeThrough r F F')
    (hG : BridgeSeriesAgreeThrough r G G') :
    BridgeSeriesAgreeThrough r (F - G) (F' - G') := by
  intro k hk
  simp only [map_sub]
  rw [hF k hk, hG k hk]

theorem mul {r : ℕ} {F F' G G' : PowerSeries ℝ}
    (hF : BridgeSeriesAgreeThrough r F F')
    (hG : BridgeSeriesAgreeThrough r G G') :
    BridgeSeriesAgreeThrough r (F * G) (F' * G') := by
  intro k hk
  simp only [PowerSeries.coeff_mul]
  apply Finset.sum_congr rfl
  rintro ⟨i, j⟩ hp
  have hij : i + j = k :=
    (Finset.HasAntidiagonal.mem_antidiagonal (A := ℕ)).mp hp
  rw [hF i (by omega), hG j (by omega)]

theorem pow {r e : ℕ} {F F' : PowerSeries ℝ}
    (hF : BridgeSeriesAgreeThrough r F F') :
    BridgeSeriesAgreeThrough r (F ^ e) (F' ^ e) := by
  induction e with
  | zero => exact refl r 1
  | succ e ih =>
      simpa [pow_succ] using mul ih hF

end BridgeSeriesAgreeThrough

@[simp] theorem bridge_coeff_X_sq_mul_derivative_mk
    (a : ℕ → ℝ) (j : ℕ) :
    PowerSeries.coeff j
      (PowerSeries.X ^ 2 * PowerSeries.derivative ℝ (PowerSeries.mk a)) =
        if 2 ≤ j then (j - 1 : ℕ) * a (j - 1) else 0 := by
  rw [PowerSeries.coeff_X_pow_mul']
  split_ifs with hj
  · rw [PowerSeries.coeff_derivative]
    have hj1 : j - 2 + 1 = j - 1 := by omega
    rw [hj1, PowerSeries.coeff_mk]
    rw [← hj1]
    push_cast
    ring
  · rfl

theorem bridge_scaleResidualSeries_agreeThrough_of_mk
    {n : ℝ} {a b : ℕ → ℝ} {r : ℕ}
    (hab : ∀ k ≤ r, a k = b k) :
    BridgeSeriesAgreeThrough r
      (bridgeScaleResidualSeries n (PowerSeries.mk a))
      (bridgeScaleResidualSeries n (PowerSeries.mk b)) := by
  have hH : BridgeSeriesAgreeThrough r (PowerSeries.mk a) (PowerSeries.mk b) := by
    intro k hk
    simp [hab k hk]
  have hq : BridgeSeriesAgreeThrough r
      (PowerSeries.X * PowerSeries.mk a)
      (PowerSeries.X * PowerSeries.mk b) := by
    intro k hk
    rw [show PowerSeries.X = (PowerSeries.X : PowerSeries ℝ) ^ 1 by simp,
      PowerSeries.coeff_X_pow_mul', PowerSeries.coeff_X_pow_mul']
    split_ifs with hk1
    · simp only [PowerSeries.coeff_mk]
      rw [hab (k - 1) (Nat.sub_le k 1 |>.trans hk)]
    · rfl
  have hG : BridgeSeriesAgreeThrough r
      (-(PowerSeries.X ^ 2 * PowerSeries.derivative ℝ (PowerSeries.mk a)))
      (-(PowerSeries.X ^ 2 * PowerSeries.derivative ℝ (PowerSeries.mk b))) := by
    intro k hk
    simp only [map_neg, bridge_coeff_X_sq_mul_derivative_mk]
    split_ifs with hk2
    · rw [hab (k - 1) (Nat.sub_le k 1 |>.trans hk)]
    · rfl
  simp only [bridgeScaleResidualSeries, bridgeScaleResidualSeriesMC]
  have h2 := BridgeSeriesAgreeThrough.refl r (PowerSeries.C 2)
  have hm := BridgeSeriesAgreeThrough.refl r (PowerSeries.C (n - 2))
  have hc := BridgeSeriesAgreeThrough.refl r (PowerSeries.C (5 - n))
  have h4 := BridgeSeriesAgreeThrough.refl r (PowerSeries.C 4)
  have h1 := BridgeSeriesAgreeThrough.refl r (1 : PowerSeries ℝ)
  exact ((((((h2.mul hm).mul hG).add
      ((BridgeSeriesAgreeThrough.pow (e := 2) hm).mul (hH.sub h1))).sub
      ((hm.mul hc).mul hq)).sub
      (hc.mul (BridgeSeriesAgreeThrough.pow (e := 2) hq))).add
      ((h4.mul hq).mul hG)).sub
      (BridgeSeriesAgreeThrough.pow (e := 2) hG)

noncomputable def bridgeScaleResidualPolynomialMC
    (m c : ℝ) (H : ℝ[X]) : ℝ[X] :=
  let G := -(Polynomial.X ^ 2 * H.derivative)
  let q := Polynomial.X * H
  Polynomial.C 2 * Polynomial.C m * G +
      Polynomial.C m ^ 2 * (H - 1) -
      Polynomial.C m * Polynomial.C c * q -
      Polynomial.C c * q ^ 2 + Polynomial.C 4 * q * G - G ^ 2

noncomputable def bridgeScaleResidualPolynomial
    (n : ℝ) (H : ℝ[X]) : ℝ[X] :=
  bridgeScaleResidualPolynomialMC (n - 2) (5 - n) H

theorem bridge_coe_scaleResidualPolynomialMC
    (m c : ℝ) (H : ℝ[X]) :
    ((bridgeScaleResidualPolynomialMC m c H : ℝ[X]) : PowerSeries ℝ) =
      bridgeScaleResidualSeriesMC m c (H : PowerSeries ℝ) := by
  simp [bridgeScaleResidualPolynomialMC, bridgeScaleResidualSeriesMC,
    PowerSeries.derivative_coe]

theorem bridge_coe_scaleResidualPolynomial
    (n : ℝ) (H : ℝ[X]) :
    ((bridgeScaleResidualPolynomial n H : ℝ[X]) : PowerSeries ℝ) =
      bridgeScaleResidualSeries n (H : PowerSeries ℝ) := by
  exact bridge_coe_scaleResidualPolynomialMC (n - 2) (5 - n) H

theorem bridge_coe_tailJetPolynomial
    (a : ℕ → ℝ) (N : ℕ) :
    ((bridgeTailJetPolynomial a N : ℝ[X]) : PowerSeries ℝ) =
      PowerSeries.mk (fun k ↦ if k ≤ N then a k else 0) := by
  apply PowerSeries.ext
  intro k
  simp [bridge_coeff_tailJetPolynomial]

theorem bridge_scaleResidualPolynomial_coeff_eq_zero
    {n : ℝ} {a : ℕ → ℝ} {N k : ℕ}
    (hrec : SatisfiesFormalTailRecurrence n a) (hk : k ≤ N) :
    (bridgeScaleResidualPolynomial n (bridgeTailJetPolynomial a N)).coeff k = 0 := by
  let b : ℕ → ℝ := fun j ↦ if j ≤ N then a j else 0
  have hab : ∀ j ≤ N, b j = a j := by
    intro j hj
    simp [b, hj]
  have hagree := bridge_scaleResidualSeries_agreeThrough_of_mk
    (n := n) (a := b) (b := a) hab
  have hfull := bridge_scaleResidualSeries_eq_zero_of_recurrence hrec
  have hfull' : bridgeScaleResidualSeries n (PowerSeries.mk a) = 0 := by
    simpa [bridgeTailSeries] using hfull
  have hkseries := hagree k hk
  rw [hfull'] at hkseries
  have hcoeJet :
      ((bridgeTailJetPolynomial a N : ℝ[X]) : PowerSeries ℝ) =
        PowerSeries.mk b := by
    simpa [b] using bridge_coe_tailJetPolynomial a N
  rw [← Polynomial.coeff_coe]
  rw [bridge_coe_scaleResidualPolynomial, hcoeJet]
  simpa using hkseries

theorem bridge_polynomial_eval_inv_bound_of_coeff_zero
    (P : ℝ[X]) (N : ℕ)
    (hzero : ∀ k ≤ N, P.coeff k = 0) :
    ∃ D > 0, ∀ᶠ ξ : ℝ in atTop,
      |P.eval (1 / ξ)| ≤ D / ξ ^ (N + 1) := by
  have hdvd : Polynomial.X ^ (N + 1) ∣ P := by
    rw [Polynomial.X_pow_dvd_iff]
    intro k hk
    exact hzero k (by omega)
  rcases hdvd with ⟨Q, hQ⟩
  let D : ℝ := |Q.eval 0| + 1
  have hD : 0 < D := by
    dsimp [D]
    positivity
  refine ⟨D, hD, ?_⟩
  have hz : Tendsto (fun ξ : ℝ ↦ 1 / ξ) atTop (nhds 0) :=
    by simpa using tendsto_const_div_pow_atTop_zero 1 (k := 1) (by norm_num)
  have hQcont : Tendsto (fun z : ℝ ↦ Q.eval z) (nhds 0)
      (nhds (Q.eval 0)) := Q.continuousAt
  have hQlim : Tendsto (fun ξ : ℝ ↦ Q.eval (1 / ξ)) atTop
      (nhds (Q.eval 0)) := hQcont.comp hz
  have hlower : ∀ᶠ ξ : ℝ in atTop, Q.eval 0 - 1 < Q.eval (1 / ξ) :=
    (tendsto_order.1 hQlim).1 _ (by linarith)
  have hupper : ∀ᶠ ξ : ℝ in atTop, Q.eval (1 / ξ) < Q.eval 0 + 1 :=
    (tendsto_order.1 hQlim).2 _ (by linarith)
  filter_upwards [hlower, hupper, eventually_gt_atTop (1 : ℝ)] with ξ hlo hup hξ
  have hQabs : |Q.eval (1 / ξ)| ≤ D := by
    rw [abs_le]
    dsimp [D]
    constructor
    · nlinarith [neg_abs_le (Q.eval 0)]
    · nlinarith [le_abs_self (Q.eval 0)]
  rw [hQ, Polynomial.eval_mul, Polynomial.eval_pow, Polynomial.eval_X,
    abs_mul, abs_pow, abs_of_pos (one_div_pos.mpr (by linarith))]
  calc
    (1 / ξ) ^ (N + 1) * |Q.eval (1 / ξ)| ≤
        (1 / ξ) ^ (N + 1) * D :=
      mul_le_mul_of_nonneg_left hQabs (by positivity)
    _ = D / ξ ^ (N + 1) := by
      rw [one_div, inv_pow]
      field_simp

theorem bridge_eval_tailJetPolynomial_inv
    (a : ℕ → ℝ) (N : ℕ) {ξ : ℝ} (hξ : ξ ≠ 0) :
    (bridgeTailJetPolynomial a N).eval (1 / ξ) = tailJetValue a N ξ := by
  rw [bridgeTailJetPolynomial, Polynomial.eval_finsetSum]
  simp only [Polynomial.eval_mul, Polynomial.eval_C, Polynomial.eval_pow,
    Polynomial.eval_X, tailJetValue]
  apply Finset.sum_congr rfl
  intro j hj
  rw [div_pow]
  simp [div_eq_mul_inv]

theorem bridge_eval_tailJetPolynomial_drift_inv
    (a : ℕ → ℝ) (N : ℕ) {ξ : ℝ} (hξ : ξ ≠ 0) :
    (-(Polynomial.X ^ 2 * (bridgeTailJetPolynomial a N).derivative)).eval
        (1 / ξ) = tailJetVelocity a N ξ := by
  rw [Polynomial.eval_neg, Polynomial.eval_mul, Polynomial.eval_pow,
    Polynomial.eval_X]
  simp only [bridgeTailJetPolynomial, Polynomial.derivative_sum,
    Polynomial.derivative_mul, Polynomial.derivative_C,
    zero_mul, zero_add, Polynomial.derivative_pow,
    Polynomial.derivative_X, mul_one, Polynomial.eval_finsetSum,
    Polynomial.eval_mul, Polynomial.eval_C, Polynomial.eval_pow,
    Polynomial.eval_X, tailJetVelocity]
  rw [Finset.mul_sum, ← Finset.sum_neg_distrib]
  apply Finset.sum_congr rfl
  intro j hj
  cases j with
  | zero => norm_num
  | succ q =>
      simp only [Nat.cast_add, Nat.cast_one, Nat.add_sub_cancel,
        pow_succ, one_div]
      field_simp [hξ]
      have hcancel : (1 / ξ) ^ q * ξ ^ q = 1 := by
        rw [← mul_pow]
        field_simp [hξ]
        simp
      calc
        -(a (q + 1) * (1 / ξ) ^ q * ξ ^ q) =
            -(a (q + 1) * ((1 / ξ) ^ q * ξ ^ q)) := by ring
        _ = -a (q + 1) := by rw [hcancel]; ring

theorem bridge_eval_scaleResidualPolynomial
    (n z : ℝ) (H : ℝ[X]) :
    (bridgeScaleResidualPolynomial n H).eval z =
      tailScaleRadicand n (H.eval z) (z * H.eval z) -
        ((n - 2) + 2 * (z * H.eval z) -
          (-(z ^ 2 * H.derivative.eval z))) ^ 2 := by
  simp [bridgeScaleResidualPolynomial, bridgeScaleResidualPolynomialMC,
    tailScaleRadicand]
  ring

theorem bridge_tailJetVelocity_tendsto
    (a : ℕ → ℝ) (N : ℕ) :
    Tendsto (tailJetVelocity a N) atTop (nhds 0) := by
  have hterm : ∀ j ∈ Finset.range (N + 1),
      Tendsto (fun ξ : ℝ ↦ -(j : ℝ) * a j / ξ ^ (j + 1))
        atTop (nhds 0) := by
    intro j hj
    exact tendsto_const_div_pow_atTop_zero (-(j : ℝ) * a j)
      (Nat.succ_pos j)
  have hsum := tendsto_finsetSum (Finset.range (N + 1)) hterm
  convert hsum using 1
  · funext ξ
    simp [tailJetVelocity]
  · simp

/-- The formal residual recurrence closes the exact square-root drift defect
at every fixed truncation order.  The estimate is pointwise in `N`; it makes
no assertion that the infinite formal series converges as `N → ∞`. -/
theorem tailJetDriftDefectEstimate_of_recurrence
    {n : ℝ} (hn : 3 ≤ n) {a : ℕ → ℝ}
    (hrec : SatisfiesFormalTailRecurrence n a) (N : ℕ) :
    TailJetDriftDefectEstimate n a N := by
  let m : ℝ := n - 2
  let P : ℝ[X] := bridgeTailJetPolynomial a N
  let S : ℝ[X] := bridgeScaleResidualPolynomial n P
  let v : ℝ → ℝ := tailJetValue a N
  let g : ℝ → ℝ := tailJetVelocity a N
  let q : ℝ → ℝ := fun ξ ↦ v ξ / ξ
  let A : ℝ → ℝ := fun ξ ↦ m + 2 * q ξ - g ξ
  let rad : ℝ → ℝ := fun ξ ↦ tailScaleRadicand n (v ξ) (q ξ)
  have hm : 0 < m := by dsimp [m]; linarith
  have hzero : ∀ k ≤ N, S.coeff k = 0 := by
    intro k hk
    exact bridge_scaleResidualPolynomial_coeff_eq_zero hrec hk
  obtain ⟨D, hD, hSbound⟩ :=
    bridge_polynomial_eval_inv_bound_of_coeff_zero S N hzero
  have hv : Tendsto v atTop (nhds 1) := by
    simpa [v] using tailJetValue_tendsto (N := N) hrec.1
  have hg : Tendsto g atTop (nhds 0) := by
    simpa [g] using bridge_tailJetVelocity_tendsto a N
  have hz : Tendsto (fun ξ : ℝ ↦ 1 / ξ) atTop (nhds 0) := by
    simpa using tendsto_const_div_pow_atTop_zero 1 (k := 1) (by norm_num)
  have hq : Tendsto q atTop (nhds 0) := by
    have ht := hv.mul hz
    convert ht using 1
    · funext ξ
      simp [q, div_eq_mul_inv]
    · norm_num
  have hA : Tendsto A atTop (nhds m) := by
    have htwo : Tendsto (fun ξ : ℝ ↦ 2 * q ξ) atTop (nhds 0) := by
      simpa using (tendsto_const_nhds.mul hq :
        Tendsto (fun ξ : ℝ ↦ 2 * q ξ) atTop (nhds (2 * 0)))
    have hmconst : Tendsto (fun _ : ℝ ↦ m) atTop (nhds m) :=
      tendsto_const_nhds
    have ht := (hmconst.add htwo).sub hg
    simpa [A] using ht
  have hrad : Tendsto rad atTop (nhds (m ^ 2)) := by
    have hmconst : Tendsto (fun _ : ℝ ↦ m) atTop (nhds m) :=
      tendsto_const_nhds
    have hm2const : Tendsto (fun _ : ℝ ↦ m ^ 2) atTop (nhds (m ^ 2)) :=
      tendsto_const_nhds
    have hn1const : Tendsto (fun _ : ℝ ↦ n - 1) atTop (nhds (n - 1)) :=
      tendsto_const_nhds
    have ht := (hm2const.mul hv).add
      ((hn1const.mul hq).mul (hq.add hmconst))
    convert ht using 1
    · funext ξ
      simp [rad, tailScaleRadicand, m]
    · ring
  have hAlower : ∀ᶠ ξ : ℝ in atTop, m / 2 < A ξ :=
    (tendsto_order.1 hA).1 _ (by linarith)
  have hradpos : ∀ᶠ ξ : ℝ in atTop, 0 < rad ξ :=
    (tendsto_order.1 hrad).1 _ (sq_pos_of_pos hm)
  let E : ℝ := D / (m / 2)
  have hE : 0 < E := by dsimp [E]; positivity
  refine ⟨E, hE, ?_⟩
  filter_upwards [hSbound, hAlower, hradpos,
      eventually_gt_atTop (0 : ℝ)] with ξ hS hAlow hradp hξpos
  have hξne : ξ ≠ 0 := ne_of_gt hξpos
  have hP : P.eval (1 / ξ) = v ξ := by
    simpa [P, v] using bridge_eval_tailJetPolynomial_inv a N hξne
  have hG : (-(Polynomial.X ^ 2 * P.derivative)).eval (1 / ξ) = g ξ := by
    simpa [P, g] using bridge_eval_tailJetPolynomial_drift_inv a N hξne
  have hG' : -((1 / ξ) ^ 2 * P.derivative.eval (1 / ξ)) = g ξ := by
    simpa [Polynomial.eval_neg, Polynomial.eval_mul, Polynomial.eval_pow,
      Polynomial.eval_X] using hG
  have hSidentity : S.eval (1 / ξ) = rad ξ - (A ξ) ^ 2 := by
    rw [show S.eval (1 / ξ) =
      (bridgeScaleResidualPolynomial n P).eval (1 / ξ) by rfl,
      bridge_eval_scaleResidualPolynomial, hP, hG']
    simp only [q, A, rad]
    congr 2 <;> field_simp [hξne] <;> simp [m] <;> ring
  have hsqrtSq : (Real.sqrt (rad ξ)) ^ 2 = rad ξ :=
    Real.sq_sqrt hradp.le
  have hdenLower : m / 2 < Real.sqrt (rad ξ) + A ξ := by
    nlinarith [Real.sqrt_nonneg (rad ξ)]
  have hdenPos : 0 < Real.sqrt (rad ξ) + A ξ :=
    (by linarith : 0 < m / 2).trans hdenLower
  have hfactor :
      (Real.sqrt (rad ξ) - A ξ) *
          (Real.sqrt (rad ξ) + A ξ) = S.eval (1 / ξ) := by
    rw [hSidentity]
    nlinarith
  have hquot : Real.sqrt (rad ξ) - A ξ =
      S.eval (1 / ξ) / (Real.sqrt (rad ξ) + A ξ) :=
    (eq_div_iff (ne_of_gt hdenPos)).2 hfactor
  have hdefect : g ξ - tailScaleDrift n (v ξ) (q ξ) =
      Real.sqrt (rad ξ) - A ξ := by
    simp [tailScaleDrift, A, rad]
    ring
  rw [hdefect, hquot, abs_div, abs_of_pos hdenPos]
  calc
    |S.eval (1 / ξ)| / (Real.sqrt (rad ξ) + A ξ) ≤
        |S.eval (1 / ξ)| / (m / 2) :=
      div_le_div_of_nonneg_left (abs_nonneg _) (by positivity) hdenLower.le
    _ ≤ (D / ξ ^ (N + 1)) / (m / 2) :=
      div_le_div_of_nonneg_right hS (by positivity)
    _ = E / ξ ^ (N + 1) := by
      dsimp [E]
      field_simp [ne_of_gt hm, hξne]

/-- The precise remaining algebraic bridge for a completely premise-free
all-orders theorem: the residual-coefficient recurrence must be connected to
the square-root drift defect of each finite jet.  All analytic estimates after
this statement are already closed below. -/
def FormalTailRecurrenceClosesJetDefects (n : ℝ) : Prop :=
  ∀ a : ℕ → ℝ, SatisfiesFormalTailRecurrence n a →
    AllOrdersTailJetDefects n a

theorem bryantFirstIntegral_one_allOrders_of_formalRecurrence_and_jetDefectBridge
    {n R : ℝ} {h p : ℝ → ℝ} {a : ℕ → ℝ}
    (hn : 3 ≤ n) (hR : 0 < R)
    (hh : ∀ ξ, R ≤ ξ → 0 < h ξ)
    (hh1 : ∀ ξ, R ≤ ξ → h ξ ≤ 1)
    (hp : ∀ ξ, R ≤ ξ → p ξ ≤ 0)
    (hI : ∀ ξ, R ≤ ξ → bryantFirstIntegral n ξ (h ξ) (p ξ) = 1)
    (hhp : ∀ ξ, R ≤ ξ → HasDerivAt h (p ξ) ξ)
    (hrec : SatisfiesFormalTailRecurrence n a)
    (hbridge : FormalTailRecurrenceClosesJetDefects n) :
    (∀ N, ∃ K > 0, ∀ᶠ ξ : ℝ in atTop,
      |ξ * h ξ - ∑ j ∈ Finset.range (N + 1), a j / ξ ^ j| ≤
        K / ξ ^ (N + 1)) ∧
    (∀ N, ∃ K > 0, ∀ᶠ ξ : ℝ in atTop,
      |h ξ - ∑ j ∈ Finset.range (N + 1), a j / ξ ^ (j + 1)| ≤
        K / ξ ^ (N + 2)) := by
  have hdefects := hbridge a hrec
  constructor
  · intro N
    exact bryantFirstIntegral_one_tailFiniteOrder_of_jetDefect N hn hR hh hh1 hp hI hhp
      hrec.1 (hdefects N)
  · intro N
    exact bryantFirstIntegral_one_h_finiteOrder_of_jetDefect N hn hR hh hh1 hp hI hhp
      hrec.1 (hdefects N)

theorem formalTailRecurrence_closesJetDefects
    {n : ℝ} (hn : 3 ≤ n) :
    FormalTailRecurrenceClosesJetDefects n := by
  intro a hrec N
  exact tailJetDriftDefectEstimate_of_recurrence hn hrec N

theorem formalTailCoefficients_allOrdersTailJetDefects
    {n : ℝ} (hn : 3 ≤ n) :
    AllOrdersTailJetDefects n (formalTailCoefficients n) := by
  exact formalTailRecurrence_closesJetDefects hn _
    (formalTailCoefficients_satisfies (by linarith))

/-- Every fixed Poincaré truncation of the canonical formal coefficients
tracks an exact physical Bryant tail at the corresponding remainder order.
This is not convergence of the sequence of truncations as `N → ∞`. -/
theorem bryantFirstIntegral_one_formalTailCoefficients_allOrders
    {n R : ℝ} {h p : ℝ → ℝ}
    (hn : 3 ≤ n) (hR : 0 < R)
    (hh : ∀ ξ, R ≤ ξ → 0 < h ξ)
    (hh1 : ∀ ξ, R ≤ ξ → h ξ ≤ 1)
    (hp : ∀ ξ, R ≤ ξ → p ξ ≤ 0)
    (hI : ∀ ξ, R ≤ ξ → bryantFirstIntegral n ξ (h ξ) (p ξ) = 1)
    (hhp : ∀ ξ, R ≤ ξ → HasDerivAt h (p ξ) ξ) :
    (∀ N, ∃ K > 0, ∀ᶠ ξ : ℝ in atTop,
      |ξ * h ξ - ∑ j ∈ Finset.range (N + 1),
        formalTailCoefficients n j / ξ ^ j| ≤ K / ξ ^ (N + 1)) ∧
    (∀ N, ∃ K > 0, ∀ᶠ ξ : ℝ in atTop,
      |h ξ - ∑ j ∈ Finset.range (N + 1),
        formalTailCoefficients n j / ξ ^ (j + 1)| ≤ K / ξ ^ (N + 2)) := by
  exact bryantFirstIntegral_one_allOrders_of_formalRecurrence_and_jetDefectBridge
    hn hR hh hh1 hp hI hhp
      (formalTailCoefficients_satisfies (by linarith))
      (formalTailRecurrence_closesJetDefects hn)

#print axioms tailScaleDriftRemainder_thirdOrder_eventually
#print axioms bryantFirstIntegral_one_tailThirdCorrection_eventually
#print axioms bryantFirstIntegral_one_h_thirdCorrection_eventually
#print axioms tailJetResidualCoefficient_eq_zero_iff
#print axioms tailScaleDrift_strongContraction_eventually
#print axioms bryantFirstIntegral_one_tracks_tailApproximation
#print axioms bryantFirstIntegral_one_tailFiniteOrder_of_jetDefect
#print axioms bryantFirstIntegral_one_allOrders_of_formalRecurrence_and_jetDefectBridge
#print axioms tailJetDriftDefectEstimate_of_recurrence
#print axioms formalTailRecurrence_closesJetDefects
#print axioms formalTailCoefficients_allOrdersTailJetDefects
#print axioms bryantFirstIntegral_one_formalTailCoefficients_allOrders

end BryantVerification
