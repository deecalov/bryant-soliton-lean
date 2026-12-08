import BryantSymmetry.CompactInterpolation

/-!
# Integrable rates of all orders from a rate of order zero and borderline bounds

Let `γ_s` be a family of Riemannian metrics on a compact manifold and `h_s` a family of `(0, 2)`
tensor fields.  Write `RateBound γ h s₀ j a` for a uniform bound

  `|∇_{γ_s}^j h_s|_{γ_s} ≤ A s^(-(1 + a))`  for `s ≥ s₀`.

With the interpolation on a compact manifold of `CompactInterpolation`, a rate `a` of order `j`
and a rate `b ≤ a` of order `j + 2` give the rate `(a + b) / 2` of order `j + 1`
(`RateBound.interpolate`).  Hence a rate `ε` of order zero and the borderline rate `0` in all
orders give the rate `ε / 2^j` of order `j` (`RateBound.all`), and a second pass gives the rate
`5 ε / 8` of order one.  In the form of the hypotheses of the evolving bounds of Part 80
(`evolving_rates_of_interpolation`): for every `l` all orders `j ≤ l` have a common integrable
rate, and the orders `0, 1` have the rate `5 ε / 8`.

This is the step "by standard interpolation" from equation (8) to the bounds of the derivative
of the level metrics in the proof of Proposition 3.1 of
[Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264).
-/

set_option autoImplicit false
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators ENNReal
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Interpolation
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.CheegerGromovCompactness
open BryantVerification.TensorPullback
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [CompleteSpace E] [NeZero (Module.finrank ℝ E)]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  {N : Type*} [TopologicalSpace N] [ChartedSpace H N] [IsManifold I ∞ N] [T2Space N]
  [CompactSpace N]

/-- **A uniform bound with the rate `s^(-(1 + a))`** of the covariant derivative of order `j` of
the family `h_s` with respect to `γ_s`, for `s ≥ s₀`. -/
def RateBound (γ : ℝ → SmoothRiemannianMetric I N)
    (h : ℝ → Tensor0SField (I := I) (M := N) ∞ 2) (s₀ : ℝ) (j : ℕ) (a : ℝ) : Prop :=
  ∃ A : ℝ, 0 ≤ A ∧ ∀ s, s₀ ≤ s → ∀ x : N,
    tensor02CovDerivNormWith (I := I) j (h s) (γ s) (γ s) x ≤ A * s ^ (-(1 + a))

variable {γ : ℝ → SmoothRiemannianMetric I N} {h : ℝ → Tensor0SField (I := I) (M := N) ∞ 2}
  {s₀ : ℝ}

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] [CompactSpace N] in
/-- A rate gives every smaller rate, for `s₀ ≥ 1`. -/
theorem RateBound.mono {j : ℕ} {a b : ℝ} (hs₀ : 1 ≤ s₀) (hab : b ≤ a)
    (hr : RateBound γ h s₀ j a) : RateBound γ h s₀ j b := by
  obtain ⟨A, hA, hb⟩ := hr
  refine ⟨A, hA, fun s hs x => (hb s hs x).trans (mul_le_mul_of_nonneg_left ?_ hA)⟩
  exact Real.rpow_le_rpow_of_exponent_le (hs₀.trans hs) (by linarith)

/-- **Interpolation of the rates**: the rate `a` of order `j` and the rate `b ≤ a` of order
`j + 2` give the rate `(a + b) / 2` of order `j + 1`. -/
theorem RateBound.interpolate {j : ℕ} {a b : ℝ} (hs₀ : 1 ≤ s₀) (hba : b ≤ a)
    (hr0 : RateBound γ h s₀ j a) (hr2 : RateBound γ h s₀ (j + 2) b) :
    RateBound γ h s₀ (j + 1) ((a + b) / 2) := by
  obtain ⟨A, hA, h0⟩ := hr0
  obtain ⟨A', hA', h2⟩ := hr2
  refine ⟨Real.sqrt ((Module.finrank ℝ E : ℝ) ^ (j + 1 + 2)) *
    (3 * Real.sqrt (A * A') + 3 * A), by positivity, fun s hs x => ?_⟩
  have hs1 : 1 ≤ s := hs₀.trans hs
  have hs0 : 0 < s := lt_of_lt_of_le one_pos hs1
  have hB₀ : 0 ≤ A * s ^ (-(1 + a)) := mul_nonneg hA (Real.rpow_nonneg hs0.le _)
  have hB₂ : 0 ≤ A' * s ^ (-(1 + b)) := mul_nonneg hA' (Real.rpow_nonneg hs0.le _)
  have hint := tensor02CovDerivNorm_interpolation (γ s) (h s) j hB₀ hB₂ (h0 s hs) (h2 s hs) x
  have hpow : s ^ (-(1 + a)) * s ^ (-(1 + b)) = (s ^ (-(1 + (a + b) / 2))) ^ 2 := by
    rw [← Real.rpow_add hs0, ← Real.rpow_natCast, ← Real.rpow_mul hs0.le]
    congr 1
    push_cast
    ring
  have hsq : Real.sqrt (A * s ^ (-(1 + a)) * (A' * s ^ (-(1 + b)))) =
      Real.sqrt (A * A') * s ^ (-(1 + (a + b) / 2)) := by
    rw [show A * s ^ (-(1 + a)) * (A' * s ^ (-(1 + b))) =
        A * A' * (s ^ (-(1 + a)) * s ^ (-(1 + b))) by ring, hpow,
      Real.sqrt_mul (mul_nonneg hA hA'), Real.sqrt_sq (Real.rpow_nonneg hs0.le _)]
  have hmono : A * s ^ (-(1 + a)) ≤ A * s ^ (-(1 + (a + b) / 2)) :=
    mul_le_mul_of_nonneg_left (Real.rpow_le_rpow_of_exponent_le hs1 (by linarith)) hA
  rw [hsq] at hint
  refine hint.trans ?_
  have hc : 0 ≤ Real.sqrt ((Module.finrank ℝ E : ℝ) ^ (j + 1 + 2)) := Real.sqrt_nonneg _
  calc Real.sqrt ((Module.finrank ℝ E : ℝ) ^ (j + 1 + 2)) *
        (3 * (Real.sqrt (A * A') * s ^ (-(1 + (a + b) / 2))) + 3 * (A * s ^ (-(1 + a))))
      ≤ Real.sqrt ((Module.finrank ℝ E : ℝ) ^ (j + 1 + 2)) *
        (3 * (Real.sqrt (A * A') * s ^ (-(1 + (a + b) / 2))) +
          3 * (A * s ^ (-(1 + (a + b) / 2)))) :=
        mul_le_mul_of_nonneg_left (by linarith) hc
    _ = Real.sqrt ((Module.finrank ℝ E : ℝ) ^ (j + 1 + 2)) *
        (3 * Real.sqrt (A * A') + 3 * A) * s ^ (-(1 + (a + b) / 2)) := by ring

/-- **The rate `ε / 2^j` of order `j`** from the rate `ε` of order zero and the borderline rate
`0` in all orders. -/
theorem RateBound.all (hs₀ : 1 ≤ s₀) {ε : ℝ} (hε : 0 ≤ ε) (h0 : RateBound γ h s₀ 0 ε)
    (hall : ∀ j : ℕ, RateBound γ h s₀ j 0) (j : ℕ) : RateBound γ h s₀ j (ε / 2 ^ j) := by
  induction j with
  | zero =>
    rw [pow_zero, div_one]
    exact h0
  | succ j ih =>
    have h1 := RateBound.interpolate hs₀ (by positivity : (0 : ℝ) ≤ ε / 2 ^ j) ih (hall (j + 2))
    have he : (ε / 2 ^ j + 0) / 2 = ε / 2 ^ (j + 1) := by
      rw [add_zero, pow_succ, div_div]
    rw [he] at h1
    exact h1

/-- **Integrable rates of all orders by interpolation**, in the form of the hypotheses of the
evolving bounds of Part 80: from the rate `ε > 0` of order zero and the borderline bounds
`A_j / s` of all orders, every finite range of orders has a common integrable rate, and the
orders `0` and `1` have the rate `5 ε / 8`. -/
theorem evolving_rates_of_interpolation (γ : ℝ → SmoothRiemannianMetric I N)
    (h : ℝ → Tensor0SField (I := I) (M := N) ∞ 2) {s₀ : ℝ} (hs₀ : 1 ≤ s₀) {ε : ℝ} (hε : 0 < ε)
    (h0 : RateBound γ h s₀ 0 ε) (hall : ∀ j : ℕ, RateBound γ h s₀ j 0) :
    (∀ l : ℕ, ∃ A ε' : ℝ, 0 ≤ A ∧ 0 < ε' ∧ ∀ s, s₀ ≤ s → ∀ x : N, ∀ j, j ≤ l →
      tensor02CovDerivNormWith (I := I) j (h s) (γ s) (γ s) x ≤ A * s ^ (-(1 + ε'))) ∧
    ∃ A₁ : ℝ, 0 ≤ A₁ ∧ ∀ s, s₀ ≤ s → ∀ x : N, ∀ j, j ≤ 1 →
      tensor02CovDerivNormWith (I := I) j (h s) (γ s) (γ s) x ≤ A₁ * s ^ (-(1 + 5 * ε / 8)) := by
  have hQ := fun j : ℕ => RateBound.all hs₀ hε.le h0 hall j
  refine ⟨fun l => ?_, ?_⟩
  · have hR : ∀ l : ℕ, ∃ A : ℝ, 0 ≤ A ∧ ∀ s, s₀ ≤ s → ∀ x : N, ∀ j, j ≤ l →
        tensor02CovDerivNormWith (I := I) j (h s) (γ s) (γ s) x ≤
          A * s ^ (-(1 + ε / 2 ^ l)) := by
      intro l
      induction l with
      | zero =>
        obtain ⟨A, hA, hb⟩ := hQ 0
        refine ⟨A, hA, fun s hs x j hj => ?_⟩
        obtain rfl : j = 0 := Nat.le_zero.mp hj
        exact hb s hs x
      | succ l ih =>
        obtain ⟨A, hA, hb⟩ := ih
        obtain ⟨A', hA', hb'⟩ := hQ (l + 1)
        refine ⟨A + A', add_nonneg hA hA', fun s hs x j hj => ?_⟩
        have hs1 : 1 ≤ s := hs₀.trans hs
        have hs0 : 0 < s := lt_of_lt_of_le one_pos hs1
        have hpn : 0 ≤ s ^ (-(1 + ε / 2 ^ (l + 1))) := Real.rpow_nonneg hs0.le _
        rcases Nat.lt_or_ge j (l + 1) with hlt | hge
        · have h1 := hb s hs x j (Nat.lt_succ_iff.mp hlt)
          have hhalf : ε / 2 ^ (l + 1) ≤ ε / 2 ^ l := by
            rw [pow_succ, ← div_div]
            exact half_le_self (by positivity)
          have hmono : s ^ (-(1 + ε / 2 ^ l)) ≤ s ^ (-(1 + ε / 2 ^ (l + 1))) :=
            Real.rpow_le_rpow_of_exponent_le hs1 (by linarith)
          have h2 : A * s ^ (-(1 + ε / 2 ^ l)) ≤ A * s ^ (-(1 + ε / 2 ^ (l + 1))) :=
            mul_le_mul_of_nonneg_left hmono hA
          have h3 : 0 ≤ A' * s ^ (-(1 + ε / 2 ^ (l + 1))) := mul_nonneg hA' hpn
          rw [add_mul]
          linarith
        · obtain rfl : j = l + 1 := le_antisymm hj hge
          have h1 := hb' s hs x
          have h3 : 0 ≤ A * s ^ (-(1 + ε / 2 ^ (l + 1))) := mul_nonneg hA hpn
          rw [add_mul]
          linarith
    obtain ⟨A, hA, hb⟩ := hR l
    exact ⟨A, ε / 2 ^ l, hA, by positivity, hb⟩
  · have h2 : RateBound γ h s₀ 2 (ε / 4) := by
      have hq := hQ 2
      rwa [show ε / 2 ^ 2 = ε / 4 by norm_num] at hq
    have h1 := RateBound.interpolate hs₀ (by linarith : ε / 4 ≤ ε) h0 h2
    rw [show (ε + ε / 4) / 2 = 5 * ε / 8 by ring] at h1
    obtain ⟨A, hA, hb⟩ := h0
    obtain ⟨A', hA', hb'⟩ := h1
    refine ⟨A + A', add_nonneg hA hA', fun s hs x j hj => ?_⟩
    have hs1 : 1 ≤ s := hs₀.trans hs
    have hs0 : 0 < s := lt_of_lt_of_le one_pos hs1
    have hpn : 0 ≤ s ^ (-(1 + 5 * ε / 8)) := Real.rpow_nonneg hs0.le _
    rcases Nat.lt_or_ge j 1 with hlt | hge
    · obtain rfl : j = 0 := Nat.lt_one_iff.mp hlt
      have h1' := hb s hs x
      have hmono : s ^ (-(1 + ε)) ≤ s ^ (-(1 + 5 * ε / 8)) :=
        Real.rpow_le_rpow_of_exponent_le hs1 (by linarith)
      have h2' : A * s ^ (-(1 + ε)) ≤ A * s ^ (-(1 + 5 * ε / 8)) :=
        mul_le_mul_of_nonneg_left hmono hA
      have h3 : 0 ≤ A' * s ^ (-(1 + 5 * ε / 8)) := mul_nonneg hA' hpn
      rw [add_mul]
      linarith
    · obtain rfl : j = 1 := le_antisymm hj hge
      have h1' := hb' s hs x
      have h3 : 0 ≤ A * s ^ (-(1 + 5 * ε / 8)) := mul_nonneg hA hpn
      rw [add_mul]
      linarith

end BryantVerification.Interpolation
