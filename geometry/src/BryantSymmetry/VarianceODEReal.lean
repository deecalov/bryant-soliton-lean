import Mathlib.Analysis.SpecialFunctions.Pow.Real

/-!
The real arithmetic of the differential inequality of the variance.

With `lo = 99 C / (100 u)`, `hi = 101 C / (100 u)`, `m ∈ [0, hi]`, `δ₀ = 1/10` and
`η = C / (100 K u)`, the coefficient of `V` in the lower bound of `V'` is nonnegative once
`u ≥ 3200`; then `V' ≥ -(2 P + T) A`.
-/

noncomputable section

namespace BryantVerification.LevelGeometry

/-- The coefficient of the variance is nonnegative on the high levels. -/
theorem variance_coefficient_nonneg {C u m K : ℝ} (hC : 0 < C) (hu : 3200 ≤ u) (hK : 0 < K)
    (hm0 : 0 ≤ m) (hm : m ≤ 101 * C / (100 * u)) :
    0 ≤ (2 - (101 * C / (100 * u) - 99 * C / (100 * u)) / (C - 101 * C / (100 * u))) *
          ((2 - 1 / 10) / u) -
        (2 * m ^ 2 / ((C - 101 * C / (100 * u)) * (C - 101 * C / (100 * u))) +
          (3 * m + (101 * C / (100 * u) - 99 * C / (100 * u))) /
            (C - 101 * C / (100 * u))) -
        K * (C / (100 * K * u)) / (C - 101 * C / (100 * u)) := by
  have hu0 : 0 < u := by linarith
  set d := C - 101 * C / (100 * u) with hdd
  have hhi : 101 * C / (100 * u) ≤ C / 1000 := by
    rw [div_le_div_iff₀ (by positivity) (by norm_num)]
    nlinarith
  have hd : 999 / 1000 * C ≤ d := by rw [hdd]; linarith
  have hd2 : C / 2 ≤ d := by linarith
  have hdpos : 0 < d := by linarith
  have hgap : 101 * C / (100 * u) - 99 * C / (100 * u) = C / (50 * u) := by
    field_simp
    ring
  -- the factor of the gradient term
  have hσ : C / (50 * u) / d ≤ 1 / 100 := by
    rw [div_le_iff₀ hdpos, div_le_iff₀ (by positivity)]
    nlinarith
  have ht1 : 199 / 100 * ((19 / 10) / u) ≤
      (2 - C / (50 * u) / d) * ((2 - 1 / 10) / u) := by
    have hpos : 0 ≤ (2 - 1 / 10) / u := by positivity
    have := mul_le_mul_of_nonneg_right (show 199 / 100 ≤ 2 - C / (50 * u) / d by linarith) hpos
    calc 199 / 100 * ((19 / 10) / u) = 199 / 100 * ((2 - 1 / 10) / u) := by norm_num
      _ ≤ _ := this
  -- the quadratic term
  have hm2 : m ≤ 2 * C / u := by
    calc m ≤ 101 * C / (100 * u) := hm
      _ ≤ 2 * C / u := by
        rw [div_le_div_iff₀ (by positivity) hu0]
        nlinarith
  have ht2 : 2 * m ^ 2 / (d * d) ≤ 1 / 100 / u := by
    rw [div_le_iff₀ (mul_pos hdpos hdpos)]
    have hmm : m ^ 2 ≤ (2 * C / u) ^ 2 := pow_le_pow_left₀ hm0 hm2 2
    have hdd2 : C / 2 * (C / 2) ≤ d * d := mul_le_mul hd2 hd2 (by positivity) hdpos.le
    have e : (2 * C / u) ^ 2 = 4 * C ^ 2 / u ^ 2 := by field_simp; ring
    have h1 : 2 * (4 * C ^ 2 / u ^ 2) ≤ 1 / 100 / u * (C / 2 * (C / 2)) := by
      have ht : C / u ≤ C / 3200 := div_le_div_of_nonneg_left hC.le (by norm_num) hu
      have htpos : 0 < C / u := div_pos hC hu0
      have e1 : 2 * (4 * C ^ 2 / u ^ 2) = 8 * (C / u) ^ 2 := by ring
      have e2 : 1 / 100 / u * (C / 2 * (C / 2)) = C / u * C / 400 := by ring
      rw [e1, e2]
      nlinarith
    have h2 : 1 / 100 / u * (C / 2 * (C / 2)) ≤ 1 / 100 / u * (d * d) :=
      mul_le_mul_of_nonneg_left hdd2 (by positivity)
    nlinarith
  -- the linear term
  have ht3 : (3 * m + C / (50 * u)) / d ≤ 306 / 100 / u := by
    rw [div_le_iff₀ hdpos]
    have h1 : 3 * m + C / (50 * u) ≤ 305 * C / (100 * u) := by
      have : 3 * m ≤ 303 * C / (100 * u) := by
        calc 3 * m ≤ 3 * (101 * C / (100 * u)) := by linarith
          _ = 303 * C / (100 * u) := by ring
      have e : 305 * C / (100 * u) = 303 * C / (100 * u) + C / (50 * u) := by
        field_simp
        ring
      linarith
    have h2 : 305 * C / (100 * u) ≤ 306 / 100 / u * (999 / 1000 * C) := by
      have e1 : 305 * C / (100 * u) = 305 / 100 * (C / u) := by ring
      have e2 : 306 / 100 / u * (999 / 1000 * C) = 306 / 100 * (999 / 1000) * (C / u) := by ring
      rw [e1, e2]
      exact mul_le_mul_of_nonneg_right (by norm_num) (div_pos hC hu0).le
    have h3 : 306 / 100 / u * (999 / 1000 * C) ≤ 306 / 100 / u * d :=
      mul_le_mul_of_nonneg_left hd (by positivity)
    linarith
  -- the error term
  have ht4 : K * (C / (100 * K * u)) / d ≤ 2 / 100 / u := by
    have e : K * (C / (100 * K * u)) = C / (100 * u) := by field_simp
    rw [e, div_le_iff₀ hdpos]
    have h2 : C / (100 * u) ≤ 2 / 100 / u * (C / 2) := by
      have e1 : 2 / 100 / u * (C / 2) = C / (100 * u) := by ring
      rw [e1]
    have h3 : 2 / 100 / u * (C / 2) ≤ 2 / 100 / u * d :=
      mul_le_mul_of_nonneg_left hd2 (by positivity)
    linarith
  rw [hgap]
  have hfin : 0 ≤ 199 / 100 * ((19 / 10) / u) - (1 / 100 / u + 306 / 100 / u) - 2 / 100 / u := by
    have e : 199 / 100 * ((19 / 10) / u) - (1 / 100 / u + 306 / 100 / u) - 2 / 100 / u =
        (199 / 100 * (19 / 10) - 309 / 100) / u := by ring
    rw [e]
    exact div_nonneg (by norm_num) hu0.le
  linarith

/-- The combination of the bounds. -/
theorem variance_ode_combination {D G1 G2 E IwN V A s g0 P B₁ k1 T K : ℝ}
    (hD : G1 + G2 - 2 * K * E ≤ D) (hG1 : s * IwN ≤ G1) (hs : 0 ≤ s) (hs2 : s ≤ 2)
    (hgap : g0 * V - P * A ≤ IwN) (hG2 : -(B₁ * V) ≤ G2) (hE : 2 * K * E ≤ k1 * V + T * A)
    (hQ : 0 ≤ s * g0 - B₁ - k1) (hV : 0 ≤ V) (hA : 0 ≤ A) (hP : 0 ≤ P) :
    -((2 * P + T) * A) ≤ D := by
  have h1 : s * (g0 * V - P * A) ≤ s * IwN := mul_le_mul_of_nonneg_left hgap hs
  have h2 : 0 ≤ (s * g0 - B₁ - k1) * V := mul_nonneg hQ hV
  have h3 : s * (P * A) ≤ 2 * (P * A) := mul_le_mul_of_nonneg_right hs2 (mul_nonneg hP hA)
  nlinarith

end BryantVerification.LevelGeometry
