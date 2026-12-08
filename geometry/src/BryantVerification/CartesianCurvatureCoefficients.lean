import BryantVerification.CartesianRiemann
import BryantVerification.CoefficientNormalization

/-!
# Curvature coefficients determined by the Bryant profile

Away from the tip, `C/A = (1-h)/ξ` and `C-sE = -p`.
At the tip the normalization is `3 A'(0) = h'(0)`.
All statements refer to the coefficients of the actual coordinate curvature.
-/

namespace BryantVerification.CartesianChart

open Set

variable {A A1 A2 B B1 B2 h p : ℝ → ℝ}

theorem curvature_metric_compatibility (hD : CoefficientData A A1 A2 B B1 B2) (s : ℝ) :
    curvatureD (coeffQ B A1) (coeffQ1 B1 A2) (coeffR A A1 B B1) s
      + B s * curvatureC (coeffP A A1) (coeffQ B A1) s
      = -A s * curvatureE (coeffP A A1) (coeffP1 A A1 A2) (coeffR A A1 B B1) s := by
  have hn := hD.hnorm s
  have hn1 := coefficientData_norm_deriv hD s
  by_cases hs : s = 0
  · subst s
    have hA0 : A 0 = 1 := by simpa using hn
    have hB0 : B 0 = -A1 0 := by
      simp only [zero_mul, add_zero] at hn1
      linarith
    simp only [curvatureC, curvatureD, curvatureE, coeffP, coeffP1, coeffQ, coeffQ1,
      coeffR, hA0, hB0, div_one, one_pow, mul_zero, add_zero, sub_zero]
    ring
  · have hb : B s = (1 - A s) / s := (eq_div_iff hs).mpr (by linarith)
    have hb1 : B1 s = -(A1 s + B s) / s := (eq_div_iff hs).mpr (by linarith)
    unfold curvatureC curvatureD curvatureE coeffP coeffP1 coeffQ coeffQ1 coeffR
    rw [hb1, hb]
    field_simp [hD.hAne s, hs]
    ring

theorem curvature_coefficients_of_profile
    (hD : CoefficientData A A1 A2 B B1 B2)
    (hApos : ∀ s, 0 < A s)
    (hhpos : ∀ s, 0 < s → 0 < h (s * A s))
    (hR1 : ∀ s, 0 < s → A s + s * A1 s = Real.sqrt (A s) * Real.sqrt (h (s * A s)))
    (hR3 : ∀ s, 0 < s → 2 * s ^ 2 * A2 s = s * A s * p (s * A s) + h (s * A s)
      - 5 * Real.sqrt (A s) * Real.sqrt (h (s * A s)) + 4 * A s)
    {s : ℝ} (hs : 0 < s) :
    curvatureC (coeffP A A1) (coeffQ B A1) s = (1 - h (s * A s)) / s ∧
    curvatureC (coeffP A A1) (coeffQ B A1) s
      - s * curvatureE (coeffP A A1) (coeffP1 A A1 A2) (coeffR A A1 B B1) s = -p (s * A s) ∧
    curvatureD (coeffQ B A1) (coeffQ1 B1 A2) (coeffR A A1 B B1) s
      + B s * curvatureC (coeffP A A1) (coeffQ B A1) s
      = -A s * curvatureE (coeffP A A1) (coeffP1 A A1 A2) (coeffR A A1 B B1) s := by
  have hn := hD.hnorm s
  have hn1 := coefficientData_norm_deriv hD s
  have hb : B s = (1 - A s) / s := (eq_div_iff hs.ne').mpr (by linarith)
  have hb1 : B1 s = -(A1 s + B s) / s := (eq_div_iff hs.ne').mpr (by linarith)
  have hsq := congrArg (fun z : ℝ => z ^ 2) (hR1 s hs)
  rw [mul_pow, Real.sq_sqrt (hApos s).le, Real.sq_sqrt (hhpos s hs).le] at hsq
  have hh : h (s * A s) = (A s + s * A1 s) ^ 2 / A s :=
    (eq_div_iff (hD.hAne s)).mpr (by nlinarith [hsq])
  have ha2 : A2 s = (s * A s * p (s * A s) + h (s * A s) - A s - 5 * s * A1 s)
      / (2 * s ^ 2) := by
    apply (eq_div_iff (by positivity : (2 : ℝ) * s ^ 2 ≠ 0)).mpr
    nlinarith [hR3 s hs, hR1 s hs]
  constructor
  · unfold curvatureC coeffP coeffQ
    rw [hb, hh]
    field_simp [hD.hAne s, hs.ne']
    ring
  constructor
  · unfold curvatureC curvatureE coeffP coeffP1 coeffQ coeffR
    rw [hb1, ha2, hh, hb]
    field_simp [hD.hAne s, hs.ne']
    ring
  · unfold curvatureC curvatureD curvatureE coeffP coeffP1 coeffQ coeffQ1 coeffR
    rw [hb1, hb]
    field_simp [hD.hAne s, hs.ne']
    ring

/-- The scale conversion at the regular tip, obtained by differentiating
`(A+sA')² = A h(sA)` from the right. -/
theorem profile_tip_slope_eq_three
    (hD : CoefficientData A A1 A2 B B1 B2) (hA0 : A 0 = 1)
    (hApos : ∀ s, 0 < A s) (hh0 : h 0 = 1)
    {a : ℝ} (hhd : HasDerivAt h a 0)
    (hhpos : ∀ s, 0 < s → 0 < h (s * A s))
    (hR1 : ∀ s, 0 < s → A s + s * A1 s = Real.sqrt (A s) * Real.sqrt (h (s * A s))) :
    a = 3 * A1 0 := by
  have heq : EqOn (fun s => (A s + s * A1 s) ^ 2) (fun s => A s * h (s * A s)) (Ici 0) := by
    intro s hs
    change 0 ≤ s at hs
    rcases eq_or_lt_of_le hs with rfl | hs
    · simp [hA0, hh0]
    · have hh := congrArg (fun z : ℝ => z ^ 2) (hR1 s hs)
      simpa only [mul_pow, Real.sq_sqrt (hApos s).le, Real.sq_sqrt (hhpos s hs).le] using hh
  have hX : HasDerivAt (fun s => s * A s) 1 0 := by
    refine ((hasDerivAt_id' (x := (0 : ℝ))).mul (hD.hAd 0)).congr_deriv ?_
    rw [hA0]
    ring
  have hcomp : HasDerivAt (fun s => h (s * A s)) a 0 := by
    have hh : HasDerivAt h a (0 * A 0) := by rw [zero_mul]; exact hhd
    have hc := hh.comp 0 hX
    rw [mul_one] at hc
    exact hc
  have hl : HasDerivAt (fun s => (A s + s * A1 s) ^ 2) (4 * A1 0) 0 := by
    refine (((hD.hAd 0).add ((hasDerivAt_id' (x := (0 : ℝ))).mul (hD.hA1d 0))).pow 2).congr_deriv ?_
    dsimp only [Pi.add_apply, Pi.mul_apply]
    rw [hA0]
    norm_num
    ring
  have hr : HasDerivAt (fun s => A s * h (s * A s)) (A1 0 + a) 0 := by
    refine ((hD.hAd 0).mul hcomp).congr_deriv ?_
    rw [zero_mul, hh0, hA0]
    ring
  have hl' := hl.hasDerivWithinAt.congr_of_mem heq.symm (show (0 : ℝ) ∈ Ici 0 from by simp)
  have hder := UniqueDiffWithinAt.eq_deriv (Ici 0) (uniqueDiffWithinAt_Ici 0) hl' hr.hasDerivWithinAt
  linarith

theorem curvatureC_at_tip (hD : CoefficientData A A1 A2 B B1 B2) (hA0 : A 0 = 1) :
    curvatureC (coeffP A A1) (coeffQ B A1) 0 = -3 * A1 0 := by
  have hd := coefficientData_norm_deriv hD 0
  simp only [zero_mul, add_zero] at hd
  simp only [curvatureC, coeffP, coeffQ, hA0, div_one, mul_zero, add_zero]
  linarith

end BryantVerification.CartesianChart
