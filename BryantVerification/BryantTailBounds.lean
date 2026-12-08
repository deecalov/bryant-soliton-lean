import Mathlib
import BryantVerification.BryantFirstIntegral

/-!
# Rigorous tail consequences of the Bryant first integral

This module records only conclusions forced by the unit first integral and
the physical phase inequalities.  In particular, it does **not** assume or
claim that `h` tends to zero.  If that convergence is supplied separately,
the quadratic first-integral bound gives a one-sided lower estimate on the
scale `ξ * h ξ`.
-/

namespace BryantVerification

/-- If `x * p x ^ 2` is eventually bounded above while `x → +∞`, then
`p x → 0`.  This elementary lemma is the limiting argument used for the
Bryant slope. -/
theorem tendsto_zero_of_eventually_mul_sq_le
    {p : ℝ → ℝ} {C : ℝ}
    (hbound : ∀ᶠ x in Filter.atTop, 0 < x ∧ x * (p x) ^ 2 ≤ C) :
    Filter.Tendsto p Filter.atTop (nhds 0) := by
  rw [Metric.tendsto_atTop]
  intro ε hε
  rcases (Filter.eventually_atTop.1 hbound) with ⟨R, hR⟩
  refine ⟨max R (C / ε ^ 2 + 1), ?_⟩
  intro x hx
  have hxR : R ≤ x := le_trans (le_max_left _ _) hx
  have hxlarge : C / ε ^ 2 + 1 ≤ x :=
    le_trans (le_max_right _ _) hx
  have hdata := hR x hxR
  have hxpos : 0 < x := hdata.1
  have hmul : x * (p x) ^ 2 ≤ C := hdata.2
  have hεsq : 0 < ε ^ 2 := sq_pos_of_pos hε
  have hClt : C < x * ε ^ 2 := by
    have : C / ε ^ 2 < x := by linarith
    exact (div_lt_iff₀ hεsq).mp this
  have hsq : (p x) ^ 2 < ε ^ 2 := by
    nlinarith
  rw [Real.dist_eq]
  simp only [sub_zero]
  nlinarith [sq_abs (p x), abs_nonneg (p x)]

/-- Eventual form of the slope-square estimate furnished by the unit first
integral on the physical phase region. -/
theorem bryantFirstIntegral_one_eventually_slopeSquareBound
    {n : ℝ} {h p : ℝ → ℝ}
    (hn : 3 ≤ n)
    (hh : ∀ᶠ ξ : ℝ in Filter.atTop, 0 < h ξ)
    (hh1 : ∀ᶠ ξ : ℝ in Filter.atTop, h ξ ≤ 1)
    (hp : ∀ᶠ ξ : ℝ in Filter.atTop, p ξ ≤ 0)
    (hI : ∀ᶠ ξ : ℝ in Filter.atTop,
      bryantFirstIntegral n ξ (h ξ) (p ξ) = 1) :
    ∀ᶠ ξ in Filter.atTop,
      ξ * (p ξ) ^ 2 ≤ (n - 2) ^ 2 * h ξ := by
  have hξ : ∀ᶠ ξ : ℝ in Filter.atTop, 0 < ξ :=
    Filter.eventually_gt_atTop 0
  filter_upwards [hξ, hh, hh1, hp, hI] with ξ hξ' hh' hh1' hp' hI'
  exact bryantFirstIntegral_one_slopeSquareBound
    hn hξ' hh' hh1' hp' hI'

/-- The slope of every global unit-level trajectory in the physical phase
region tends to zero.  No limit assumption on `h` is used: `h ≤ 1` turns the
first-integral estimate into `ξ * p ξ ^ 2 ≤ (n - 2)^2`. -/
theorem bryantFirstIntegral_one_slope_tendsto_zero
    {n : ℝ} {h p : ℝ → ℝ}
    (hn : 3 ≤ n)
    (hh : ∀ᶠ ξ : ℝ in Filter.atTop, 0 < h ξ)
    (hh1 : ∀ᶠ ξ : ℝ in Filter.atTop, h ξ ≤ 1)
    (hp : ∀ᶠ ξ : ℝ in Filter.atTop, p ξ ≤ 0)
    (hI : ∀ᶠ ξ : ℝ in Filter.atTop,
      bryantFirstIntegral n ξ (h ξ) (p ξ) = 1) :
    Filter.Tendsto p Filter.atTop (nhds 0) := by
  apply tendsto_zero_of_eventually_mul_sq_le
    (C := (n - 2) ^ 2)
  have hslope := bryantFirstIntegral_one_eventually_slopeSquareBound
    hn hh hh1 hp hI
  have hξ : ∀ᶠ ξ : ℝ in Filter.atTop, 0 < ξ :=
    Filter.eventually_gt_atTop 0
  filter_upwards [hξ, hh1, hslope] with ξ hξ' hh1' hslope'
  refine ⟨hξ', ?_⟩
  calc
    ξ * (p ξ) ^ 2 ≤ (n - 2) ^ 2 * h ξ := hslope'
    _ ≤ (n - 2) ^ 2 := by
      nlinarith [sq_nonneg (n - 2)]

/-- A generic lower-tail consequence of the quadratic inequality.  The
restriction `ε ≤ 1` is essential: the expression `(1 - ε)^2` is not a useful
lower approximation to one for arbitrary large `ε`. -/
theorem eventually_one_sub_sq_le_mul_of_tendsto_zero
    {h : ℝ → ℝ}
    (hh0 : Filter.Tendsto h Filter.atTop (nhds 0))
    (hquad : ∀ᶠ ξ in Filter.atTop, (1 - h ξ) ^ 2 ≤ ξ * h ξ)
    {ε : ℝ} (hε : 0 < ε) (hε1 : ε ≤ 1) :
    ∀ᶠ ξ in Filter.atTop, (1 - ε) ^ 2 ≤ ξ * h ξ := by
  have hevent : ∀ᶠ ξ in Filter.atTop, dist (h ξ) 0 < ε :=
    (Metric.tendsto_nhds.1 hh0) ε hε
  filter_upwards [hevent, hquad] with ξ hdist hquad'
  rw [Real.dist_eq, sub_zero] at hdist
  have hhε : h ξ < ε := lt_of_le_of_lt (le_abs_self (h ξ)) hdist
  have hleft : 0 ≤ 1 - ε := by linarith
  have hmono : 1 - ε ≤ 1 - h ξ := by linarith
  have hsq : (1 - ε) ^ 2 ≤ (1 - h ξ) ^ 2 := by nlinarith
  exact hsq.trans hquad'

/-- Specialization of the preceding lower-tail estimate to the unit first
integral.  The convergence `h → 0` is an explicit hypothesis; it is not
deduced from the first integral. -/
theorem bryantFirstIntegral_one_eventually_tailScaleLower
    {n : ℝ} {h p : ℝ → ℝ}
    (hn : 3 ≤ n)
    (hh : ∀ᶠ ξ : ℝ in Filter.atTop, 0 < h ξ)
    (hh1 : ∀ᶠ ξ : ℝ in Filter.atTop, h ξ ≤ 1)
    (hp : ∀ᶠ ξ : ℝ in Filter.atTop, p ξ ≤ 0)
    (hI : ∀ᶠ ξ : ℝ in Filter.atTop,
      bryantFirstIntegral n ξ (h ξ) (p ξ) = 1)
    (hh0 : Filter.Tendsto h Filter.atTop (nhds 0))
    {ε : ℝ} (hε : 0 < ε) (hε1 : ε ≤ 1) :
    ∀ᶠ ξ in Filter.atTop, (1 - ε) ^ 2 ≤ ξ * h ξ := by
  have hξ : ∀ᶠ ξ : ℝ in Filter.atTop, 0 < ξ :=
    Filter.eventually_gt_atTop 0
  have hquad : ∀ᶠ ξ in Filter.atTop, (1 - h ξ) ^ 2 ≤ ξ * h ξ := by
    filter_upwards [hξ, hh, hh1, hp, hI] with ξ hξ' hh' hh1' hp' hI'
    exact bryantFirstIntegral_one_hQuadraticBound
      hn hξ' hh' hh1' hp' hI'
  exact eventually_one_sub_sq_le_mul_of_tendsto_zero
    hh0 hquad hε hε1

/-- A fixed, strictly positive eventual lower bound on the tail scale.  It is
often convenient when applying compactness or nonvanishing arguments. -/
theorem bryantFirstIntegral_one_eventually_quarter_le_tailScale
    {n : ℝ} {h p : ℝ → ℝ}
    (hn : 3 ≤ n)
    (hh : ∀ᶠ ξ : ℝ in Filter.atTop, 0 < h ξ)
    (hh1 : ∀ᶠ ξ : ℝ in Filter.atTop, h ξ ≤ 1)
    (hp : ∀ᶠ ξ : ℝ in Filter.atTop, p ξ ≤ 0)
    (hI : ∀ᶠ ξ : ℝ in Filter.atTop,
      bryantFirstIntegral n ξ (h ξ) (p ξ) = 1)
    (hh0 : Filter.Tendsto h Filter.atTop (nhds 0)) :
    ∀ᶠ ξ in Filter.atTop, (1 : ℝ) / 4 ≤ ξ * h ξ := by
  have htail := bryantFirstIntegral_one_eventually_tailScaleLower
    hn hh hh1 hp hI hh0 (ε := (1 : ℝ) / 2) (by norm_num) (by norm_num)
  norm_num at htail ⊢
  exact htail

end BryantVerification
