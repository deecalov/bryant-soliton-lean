import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Calculus.Deriv.Inv

/-!
Bounds for `C / m` from bounds of its derivative, with `u = c + s`.

* If `-(C m' / m²) ≤ 1 + K / √u` on `(a, ∞)`, then
  `C / m(c) ≤ C / m(c₁) - c₁ + c + 2 K √u - 2 K √u₁` for `a < c₁ ≤ c`.
* If `-(C m' / m²) ≥ 1 - K₄ / √u - K₅ u² V' / A`, with `0 ≤ V`, `0 < A`, `u A' ≤ K₁ A` and
  `u V / A ≤ K₃ / √u`, then the function `C / m - c + K₅ u² V / A + 2 (K₄ + K₅ K₁ K₃) √u` is
  nondecreasing; this bounds `C / m` from below.
* `|C / m - u| ≤ E` gives `|m - C / u| ≤ m E / u`.

These are the steps of the integration of the equation `m' ≈ -m² / C` of the mean of the
scalar curvature on the levels.
-/

noncomputable section
open Filter Topology Set

namespace BryantVerification.LevelGeometry

/-- The upper bound for `C / m`. -/
theorem inverse_upper_of_deriv {m m' : ℝ → ℝ} {a s C K : ℝ} (has : 0 ≤ a + s)
    (hm : ∀ c, a < c → 0 < m c) (hd : ∀ c, a < c → HasDerivAt m (m' c) c)
    (hup : ∀ c, a < c → -(C * m' c / m c ^ 2) ≤ 1 + K / Real.sqrt (c + s)) :
    ∀ c₁ c, a < c₁ → c₁ ≤ c →
      C / m c ≤ C / m c₁ - c₁ + c + 2 * K * Real.sqrt (c + s) -
        2 * K * Real.sqrt (c₁ + s) := by
  set W : ℝ → ℝ := fun x => C / m x - x - 2 * K * Real.sqrt (x + s) with hW
  have hWd (c : ℝ) (hc : a < c) : HasDerivAt W
      ((0 * m c - C * m' c) / m c ^ 2 - 1 - 2 * K * (1 / (2 * Real.sqrt (c + s)))) c := by
    have hcs : 0 < c + s := by linarith
    have h1 : HasDerivAt (fun x => C / m x) ((0 * m c - C * m' c) / m c ^ 2) c :=
      HasDerivAt.div (hasDerivAt_const c C) (hd c hc) (hm c hc).ne'
    have hl : HasDerivAt (fun x : ℝ => x + s) 1 c := HasDerivAt.add_const s (hasDerivAt_id' c)
    have h2 : HasDerivAt (fun x : ℝ => Real.sqrt (x + s)) (1 / (2 * Real.sqrt (c + s))) c :=
      HasDerivAt.sqrt hl hcs.ne'
    exact HasDerivAt.sub (HasDerivAt.sub h1 (hasDerivAt_id' c))
      (HasDerivAt.const_mul (2 * K) h2)
  have hanti : AntitoneOn W (Ioi a) := by
    apply antitoneOn_of_deriv_nonpos (convex_Ioi a)
    · intro x hx
      exact (hWd x hx).continuousAt.continuousWithinAt
    · rw [interior_Ioi]
      intro x hx
      exact (hWd x hx).differentiableAt.differentiableWithinAt
    · rw [interior_Ioi]
      intro x hx
      rw [(hWd x hx).deriv]
      have hu := hup x hx
      have e1 : (0 * m x - C * m' x) / m x ^ 2 = -(C * m' x / m x ^ 2) := by ring
      have e2 : 2 * K * (1 / (2 * Real.sqrt (x + s))) = K / Real.sqrt (x + s) := by
        rw [mul_one_div, mul_div_mul_left _ _ two_ne_zero]
      rw [e1, e2]
      linarith
  intro c₁ c hc₁ hc
  have hc' : a < c := lt_of_lt_of_le hc₁ hc
  have hle : W c ≤ W c₁ := hanti hc₁ hc' hc
  simp only [hW] at hle
  linarith

/-- The lower bound for `C / m`. -/
theorem inverse_lower_of_deriv {m m' A A' V V' : ℝ → ℝ} {a s C K₁ K₃ K₄ K₅ : ℝ}
    (has : 0 ≤ a + s) (hK₁ : 0 ≤ K₁) (hK₅ : 0 ≤ K₅)
    (hm : ∀ c, a < c → 0 < m c) (hA : ∀ c, a < c → 0 < A c)
    (hmd : ∀ c, a < c → HasDerivAt m (m' c) c)
    (hAd : ∀ c, a < c → HasDerivAt A (A' c) c)
    (hVd : ∀ c, a < c → HasDerivAt V (V' c) c)
    (hV0 : ∀ c, a < c → 0 ≤ V c)
    (hA' : ∀ c, a < c → (c + s) * A' c ≤ K₁ * A c)
    (hVA : ∀ c, a < c → (c + s) * V c / A c ≤ K₃ / Real.sqrt (c + s))
    (hlow : ∀ c, a < c →
      1 - K₄ / Real.sqrt (c + s) - K₅ * ((c + s) * (c + s) * V' c / A c) ≤
        -(C * m' c / m c ^ 2)) :
    ∀ c₁ c, a < c₁ → c₁ ≤ c →
      C / m c₁ - c₁ + K₅ * ((c₁ + s) * (c₁ + s) * V c₁ / A c₁) +
          2 * (K₄ + K₅ * K₁ * K₃) * Real.sqrt (c₁ + s) + c -
        K₅ * ((c + s) * (c + s) * V c / A c) -
          2 * (K₄ + K₅ * K₁ * K₃) * Real.sqrt (c + s) ≤
      C / m c := by
  set K₆ := K₄ + K₅ * K₁ * K₃ with hK₆
  set W : ℝ → ℝ := fun x => C / m x - x + K₅ * ((x + s) * (x + s) * V x / A x) +
    2 * K₆ * Real.sqrt (x + s) with hW
  have hWd (c : ℝ) (hc : a < c) : HasDerivAt W
      ((0 * m c - C * m' c) / m c ^ 2 - 1 +
        K₅ * ((((1 * (c + s) + (c + s) * 1) * V c + (c + s) * (c + s) * V' c) * A c -
          (c + s) * (c + s) * V c * A' c) / A c ^ 2) +
        2 * K₆ * (1 / (2 * Real.sqrt (c + s)))) c := by
    have hcs : 0 < c + s := by linarith
    have h1 : HasDerivAt (fun x => C / m x) ((0 * m c - C * m' c) / m c ^ 2) c :=
      HasDerivAt.div (hasDerivAt_const c C) (hmd c hc) (hm c hc).ne'
    have hl : HasDerivAt (fun x : ℝ => x + s) 1 c := HasDerivAt.add_const s (hasDerivAt_id' c)
    have h3 : HasDerivAt (fun x => (x + s) * (x + s) * V x / A x)
        ((((1 * (c + s) + (c + s) * 1) * V c + (c + s) * (c + s) * V' c) * A c -
          (c + s) * (c + s) * V c * A' c) / A c ^ 2) c :=
      HasDerivAt.div (HasDerivAt.mul (HasDerivAt.mul hl hl) (hVd c hc)) (hAd c hc)
        (hA c hc).ne'
    have h2 : HasDerivAt (fun x : ℝ => Real.sqrt (x + s)) (1 / (2 * Real.sqrt (c + s))) c :=
      HasDerivAt.sqrt hl hcs.ne'
    exact HasDerivAt.add (HasDerivAt.add (HasDerivAt.sub h1 (hasDerivAt_id' c))
      (HasDerivAt.const_mul K₅ h3)) (HasDerivAt.const_mul (2 * K₆) h2)
  have hmono : MonotoneOn W (Ioi a) := by
    apply monotoneOn_of_deriv_nonneg (convex_Ioi a)
    · intro x hx
      exact (hWd x hx).continuousAt.continuousWithinAt
    · rw [interior_Ioi]
      intro x hx
      exact (hWd x hx).differentiableAt.differentiableWithinAt
    · rw [interior_Ioi]
      intro x hx
      rw [(hWd x hx).deriv]
      have hx' : a < x := hx
      have hxs : 0 < x + s := by linarith
      have hAx := hA x hx'
      have hl := hlow x hx'
      have hqK := hVA x hx'
      have hAA := hA' x hx'
      have hV := hV0 x hx'
      have hq0 : 0 ≤ (x + s) * V x / A x := div_nonneg (mul_nonneg hxs.le hV) hAx.le
      have hr1 : (x + s) * A' x / A x ≤ K₁ := by
        rw [div_le_iff₀ hAx]
        exact hAA
      have hqr : (x + s) * V x / A x * ((x + s) * A' x / A x) ≤
          K₁ * (K₃ / Real.sqrt (x + s)) := by
        calc (x + s) * V x / A x * ((x + s) * A' x / A x)
            ≤ (x + s) * V x / A x * K₁ := mul_le_mul_of_nonneg_left hr1 hq0
          _ = K₁ * ((x + s) * V x / A x) := by ring
          _ ≤ K₁ * (K₃ / Real.sqrt (x + s)) := mul_le_mul_of_nonneg_left hqK hK₁
      have e1 : (0 * m x - C * m' x) / m x ^ 2 = -(C * m' x / m x ^ 2) := by ring
      have e2 : 2 * K₆ * (1 / (2 * Real.sqrt (x + s))) = K₆ / Real.sqrt (x + s) := by
        rw [mul_one_div, mul_div_mul_left _ _ two_ne_zero]
      have e3 : (((1 * (x + s) + (x + s) * 1) * V x + (x + s) * (x + s) * V' x) * A x -
          (x + s) * (x + s) * V x * A' x) / A x ^ 2 =
          2 * ((x + s) * V x / A x) + (x + s) * (x + s) * V' x / A x -
            (x + s) * V x / A x * ((x + s) * A' x / A x) := by
        field_simp
        ring
      have e4 : K₆ / Real.sqrt (x + s) =
          K₄ / Real.sqrt (x + s) + K₅ * (K₁ * (K₃ / Real.sqrt (x + s))) := by
        rw [hK₆, add_div]
        ring
      rw [e1, e2, e3, e4]
      have t1 : 0 ≤ K₅ * (2 * ((x + s) * V x / A x)) := mul_nonneg hK₅ (by linarith)
      have t2 : K₅ * ((x + s) * V x / A x * ((x + s) * A' x / A x)) ≤
          K₅ * (K₁ * (K₃ / Real.sqrt (x + s))) := mul_le_mul_of_nonneg_left hqr hK₅
      have e5 : K₅ * (2 * ((x + s) * V x / A x) + (x + s) * (x + s) * V' x / A x -
          (x + s) * V x / A x * ((x + s) * A' x / A x)) =
          K₅ * (2 * ((x + s) * V x / A x)) + K₅ * ((x + s) * (x + s) * V' x / A x) -
            K₅ * ((x + s) * V x / A x * ((x + s) * A' x / A x)) := by ring
      rw [e5]
      linarith
  intro c₁ c hc₁ hc
  have hc' : a < c := lt_of_lt_of_le hc₁ hc
  have hle : W c₁ ≤ W c := hmono hc₁ hc' hc
  simp only [hW] at hle
  linarith

/-- From `|C / m - u| ≤ E`, `|m - C / u| ≤ m E / u`. -/
theorem mean_close_of_inverse_close {C m u E : ℝ} (hm : 0 < m) (hu : 0 < u)
    (h : |C / m - u| ≤ E) : |m - C / u| ≤ m * E / u := by
  have e : m - C / u = m * (u - C / m) / u := by
    field_simp
  rw [e, abs_div, abs_mul, abs_of_pos hm, abs_of_pos hu, abs_sub_comm]
  exact div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left h hm.le) hu.le

end BryantVerification.LevelGeometry
