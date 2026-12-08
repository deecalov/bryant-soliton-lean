import BryantVerification.ScalarTubeBootstrap

/-!
# The scalar slope is Lipschitz in the height, with the certified constant

The recurrence certificates carry a `slopeLipschitz` field, tied by
`Valid` to the lower square root of the radicand and, through
`EndpointAligned`, to the certified upper bound of the radicand's
`h`-derivative:

* `slopeLipschitz * (2 * sqrtRLower * xiLower) = aUpper`;
* `sqrtRLower ^ 2 ≤ lowerRadicand n cell`;
* `radicandDh n xiUpper hUpper ≤ radicandDhUpper = aUpper`.

This module proves that these rational data really do bound the modulus of
continuity of `unitFirstIntegralSlope` in `h`.  That is the missing analytic
step turning the certified `pError = defect + slopeLipschitz * cellRadius`
into a genuine slope enclosure, and hence the strict `pMargin` into a
statement about the exact trajectory rather than about the atlas.

The proof rationalizes the square-root difference.  Its one nonobvious
ingredient is that the radicand's `h`-derivative always dominates twice its
own square root, which is what makes the difference quotient one-signed and
lets the crude `|1 - u| ≤ u` step be sharp enough.
-/

namespace BryantVerification

open Real

/-! ## The radicand derivative dominates twice the square root -/

/-- `∂R/∂h ≥ 2√R` on the physical quadrant.  Equivalently `A² - 4R` is a
sum of two manifestly nonnegative terms; the displayed identity is exact. -/
theorem two_sqrt_radicand_le_radicandDh {n ξ h : ℝ}
    (hn : 3 ≤ n) (hξ : 0 ≤ ξ) (hh : 0 ≤ h) :
    2 * Real.sqrt (unitFirstIntegralRadicand n ξ h) ≤
      (n - 2) ^ 2 * ξ + (n - 1) * (2 * h + (n - 2)) := by
  have hm : (1 : ℝ) ≤ n - 2 := by linarith
  have hb : (2 : ℝ) ≤ n - 1 := by linarith
  set A : ℝ := (n - 2) ^ 2 * ξ + (n - 1) * (2 * h + (n - 2)) with hAdef
  have hA0 : 0 ≤ A := by
    rw [hAdef]
    have h1 : 0 ≤ (n - 2) ^ 2 * ξ := by positivity
    nlinarith
  -- The exact algebraic identity behind the estimate.
  have hident : A ^ 2 - 4 * unitFirstIntegralRadicand n ξ h =
      ((n - 2) ^ 2 * ξ + (n - 1) * (n - 2)) ^ 2 +
        4 * h * (n - 2) *
          ((n - 2) ^ 2 * ξ + (n - 1) * h + (n - 1) * (n - 2)) := by
    unfold unitFirstIntegralRadicand
    rw [hAdef]
    ring
  have hterm1 : (0 : ℝ) ≤ ((n - 2) ^ 2 * ξ + (n - 1) * (n - 2)) ^ 2 :=
    sq_nonneg _
  have hterm2 : (0 : ℝ) ≤ 4 * h * (n - 2) *
      ((n - 2) ^ 2 * ξ + (n - 1) * h + (n - 1) * (n - 2)) := by
    have hinner : (0 : ℝ) ≤
        (n - 2) ^ 2 * ξ + (n - 1) * h + (n - 1) * (n - 2) := by
      have h1 : 0 ≤ (n - 2) ^ 2 * ξ := by positivity
      nlinarith
    have houter : (0 : ℝ) ≤ 4 * h * (n - 2) := by nlinarith
    exact mul_nonneg houter hinner
  have hfour : 4 * unitFirstIntegralRadicand n ξ h ≤ A ^ 2 := by linarith
  have hhalf : unitFirstIntegralRadicand n ξ h ≤ (A / 2) ^ 2 := by
    have : (A / 2) ^ 2 = A ^ 2 / 4 := by ring
    rw [this]
    linarith
  have hsqrt := Real.sqrt_le_sqrt hhalf
  rw [Real.sqrt_sq (by positivity)] at hsqrt
  linarith

/-! ## The Lipschitz estimate with the certified constant -/

/-- **The certified slope modulus of continuity.**

With `sLo` a certified lower square root of the radicand at the lower box
corner, `aUp` a certified upper bound of the radicand's `h`-derivative on
the box, and `L` the recorded quotient, the scalar slope is `L`-Lipschitz in
the height throughout the cell. -/
theorem abs_unitFirstIntegralSlope_sub_le
    {n ξ h₁ h₂ xiLo hLo sLo aUp L : ℝ}
    (hn : 3 ≤ n)
    (hxiLo : 0 < xiLo) (hξ : xiLo ≤ ξ)
    (hhLo : 0 < hLo) (hh₁ : hLo ≤ h₁) (hh₂ : hLo ≤ h₂)
    (hsLo : 0 < sLo)
    (hsq : sLo ^ 2 ≤
      (n - 2) ^ 2 * xiLo * hLo + (n - 1) * hLo * (hLo + (n - 2)))
    (hA : (n - 2) ^ 2 * ξ + (n - 1) * (h₁ + h₂ + (n - 2)) ≤ aUp)
    (hL : L * (2 * sLo * xiLo) = aUp) :
    |unitFirstIntegralSlope n ξ h₁ - unitFirstIntegralSlope n ξ h₂| ≤
      L * |h₁ - h₂| := by
  have hm : (1 : ℝ) ≤ n - 2 := by linarith
  have hb : (2 : ℝ) ≤ n - 1 := by linarith
  have hξpos : 0 < ξ := lt_of_lt_of_le hxiLo hξ
  have hh₁pos : 0 < h₁ := lt_of_lt_of_le hhLo hh₁
  have hh₂pos : 0 < h₂ := lt_of_lt_of_le hhLo hh₂
  -- The radicand dominates the certified lower square, at both heights.
  have hmono : ∀ y : ℝ, hLo ≤ y →
      sLo ^ 2 ≤ unitFirstIntegralRadicand n ξ y := by
    intro y hy
    unfold unitFirstIntegralRadicand
    have hypos : 0 < y := lt_of_lt_of_le hhLo hy
    have hstep1 : (n - 2) ^ 2 * xiLo * hLo ≤ (n - 2) ^ 2 * ξ * y := by
      have hxy : xiLo * hLo ≤ ξ * y := mul_le_mul hξ hy hhLo.le hξpos.le
      calc (n - 2) ^ 2 * xiLo * hLo = (n - 2) ^ 2 * (xiLo * hLo) := by ring
        _ ≤ (n - 2) ^ 2 * (ξ * y) :=
            mul_le_mul_of_nonneg_left hxy (sq_nonneg _)
        _ = (n - 2) ^ 2 * ξ * y := by ring
    have hstep2 : (n - 1) * hLo * (hLo + (n - 2)) ≤
        (n - 1) * y * (y + (n - 2)) := by
      have hfac : hLo * (hLo + (n - 2)) ≤ y * (y + (n - 2)) := by nlinarith
      calc (n - 1) * hLo * (hLo + (n - 2))
          = (n - 1) * (hLo * (hLo + (n - 2))) := by ring
        _ ≤ (n - 1) * (y * (y + (n - 2))) :=
            mul_le_mul_of_nonneg_left hfac (by linarith)
        _ = (n - 1) * y * (y + (n - 2)) := by ring
    linarith
  have hR₁ : sLo ^ 2 ≤ unitFirstIntegralRadicand n ξ h₁ := hmono h₁ hh₁
  have hR₂ : sLo ^ 2 ≤ unitFirstIntegralRadicand n ξ h₂ := hmono h₂ hh₂
  set s₁ : ℝ := Real.sqrt (unitFirstIntegralRadicand n ξ h₁) with hs₁def
  set s₂ : ℝ := Real.sqrt (unitFirstIntegralRadicand n ξ h₂) with hs₂def
  have hs₁sq : s₁ ^ 2 = unitFirstIntegralRadicand n ξ h₁ :=
    Real.sq_sqrt (le_trans (sq_nonneg _) hR₁)
  have hs₂sq : s₂ ^ 2 = unitFirstIntegralRadicand n ξ h₂ :=
    Real.sq_sqrt (le_trans (sq_nonneg _) hR₂)
  have hs₁ : sLo ≤ s₁ := by
    rw [hs₁def, show sLo = Real.sqrt (sLo ^ 2) from (Real.sqrt_sq hsLo.le).symm]
    exact Real.sqrt_le_sqrt hR₁
  have hs₂ : sLo ≤ s₂ := by
    rw [hs₂def, show sLo = Real.sqrt (sLo ^ 2) from (Real.sqrt_sq hsLo.le).symm]
    exact Real.sqrt_le_sqrt hR₂
  have hsumpos : 0 < s₁ + s₂ := by linarith
  set d : ℝ := h₁ - h₂ with hddef
  set e : ℝ := s₁ - s₂ with hedef
  set A : ℝ := (n - 2) ^ 2 * ξ + (n - 1) * (h₁ + h₂ + (n - 2)) with hAdef
  -- Rationalized difference of the two square roots.
  have hprod : e * (s₁ + s₂) = d * A := by
    have hexpand : e * (s₁ + s₂) = s₁ ^ 2 - s₂ ^ 2 := by rw [hedef]; ring
    rw [hexpand, hs₁sq, hs₂sq, hddef, hAdef]
    unfold unitFirstIntegralRadicand
    ring
  -- The derivative bound makes the quotient at least one.
  have hsum : s₁ + s₂ ≤ A := by
    have hd₁ := two_sqrt_radicand_le_radicandDh (n := n) (ξ := ξ) (h := h₁)
      hn hξpos.le hh₁pos.le
    have hd₂ := two_sqrt_radicand_le_radicandDh (n := n) (ξ := ξ) (h := h₂)
      hn hξpos.le hh₂pos.le
    rw [← hs₁def] at hd₁
    rw [← hs₂def] at hd₂
    rw [hAdef]
    linarith
  -- Hence the two increments have the same sign and the root one is larger.
  have hde : d ^ 2 ≤ d * e := by
    have hstep : d ^ 2 * (s₁ + s₂) ≤ d * e * (s₁ + s₂) := by
      have : d * e * (s₁ + s₂) = d ^ 2 * A := by
        rw [show d * e * (s₁ + s₂) = d * (e * (s₁ + s₂)) from by ring, hprod]
        ring
      rw [this]
      exact mul_le_mul_of_nonneg_left hsum (sq_nonneg d)
    exact le_of_mul_le_mul_right hstep hsumpos
  have hclose : |d - e| ≤ |e| := by
    refine abs_le_of_sq_le_sq_of_nonneg ?_ (abs_nonneg e)
    rw [sq_abs]
    nlinarith [hde, sq_nonneg d]
  -- The root increment is bounded by the certified constant.
  have hApos : 0 < A := by
    rw [hAdef]
    have h1 : 0 < (n - 2) ^ 2 * ξ := by positivity
    nlinarith
  have hLpos : 0 < L := by
    have haUp : 0 < aUp := lt_of_lt_of_le hApos hA
    have hden : 0 < 2 * sLo * xiLo := by positivity
    nlinarith [hL]
  have habs : |e| * (2 * sLo) ≤ |d| * aUp := by
    have habsprod : |e| * (s₁ + s₂) = |d| * A := by
      have := congrArg abs hprod
      rwa [abs_mul, abs_mul, abs_of_pos hsumpos, abs_of_pos hApos] at this
    have h1 : |e| * (2 * sLo) ≤ |e| * (s₁ + s₂) :=
      mul_le_mul_of_nonneg_left (by linarith) (abs_nonneg e)
    have h2 : |d| * A ≤ |d| * aUp :=
      mul_le_mul_of_nonneg_left hA (abs_nonneg d)
    linarith [habsprod]
  have heBound : |e| ≤ L * |d| * xiLo := by
    have hden : 0 < 2 * sLo := by positivity
    have hgoal : |e| * (2 * sLo) ≤ (L * |d| * xiLo) * (2 * sLo) := by
      have hrewrite : (L * |d| * xiLo) * (2 * sLo) = |d| * aUp := by
        rw [← hL]; ring
      rw [hrewrite]
      exact habs
    exact le_of_mul_le_mul_right hgoal hden
  -- Assemble.
  have hslope : unitFirstIntegralSlope n ξ h₁ - unitFirstIntegralSlope n ξ h₂ =
      (d - e) / ξ := by
    unfold unitFirstIntegralSlope
    rw [← hs₁def, ← hs₂def, hddef, hedef]
    field_simp
    ring
  rw [hslope, abs_div, abs_of_pos hξpos, div_le_iff₀ hξpos]
  have hstep : L * |d| * xiLo ≤ L * |d| * ξ :=
    mul_le_mul_of_nonneg_left hξ (by positivity)
  calc |d - e| ≤ |e| := hclose
    _ ≤ L * |d| * xiLo := heBound
    _ ≤ L * |d| * ξ := hstep
    _ = L * |h₁ - h₂| * ξ := by rw [hddef]

end BryantVerification
