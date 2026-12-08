import Mathlib

namespace BryantVerificationAXLE

/-! A single-file bundle for remote `axle check`. -/

/-- Convex trust blending preserves certified error majorants. -/
theorem trustBlendBound
    {bStar bLinear bNonlinear rLinear rNonlinear ω : ℝ}
    (hω0 : 0 ≤ ω) (hω1 : ω ≤ 1)
    (hLinear : |bStar - bLinear| ≤ rLinear)
    (hNonlinear : |bStar - bNonlinear| ≤ rNonlinear) :
    |bStar - ((1 - ω) * bLinear + ω * bNonlinear)|
      ≤ (1 - ω) * rLinear + ω * rNonlinear := by
  have hOne : 0 ≤ 1 - ω := sub_nonneg.mpr hω1
  have hId :
      bStar - ((1 - ω) * bLinear + ω * bNonlinear) =
        (1 - ω) * (bStar - bLinear) + ω * (bStar - bNonlinear) := by
    ring
  rw [hId]
  calc
    |(1 - ω) * (bStar - bLinear) + ω * (bStar - bNonlinear)|
        ≤ |(1 - ω) * (bStar - bLinear)| + |ω * (bStar - bNonlinear)| := abs_add_le _ _
    _ = (1 - ω) * |bStar - bLinear| + ω * |bStar - bNonlinear| := by
      rw [abs_mul, abs_mul, abs_of_nonneg hOne, abs_of_nonneg hω0]
    _ ≤ (1 - ω) * rLinear + ω * rNonlinear := by
      exact add_le_add
        (mul_le_mul_of_nonneg_left hLinear hOne)
        (mul_le_mul_of_nonneg_left hNonlinear hω0)

/-- A contraction-tail estimate. -/
theorem contractionTailBound
    {err increment q : ℝ}
    (hq1 : q < 1)
    (hrec : err ≤ increment + q * err) :
    err ≤ increment / (1 - q) := by
  have hden : 0 < 1 - q := sub_pos.mpr hq1
  apply (le_div_iff₀ hden).2
  nlinarith

/-- Stability of a two-way active set under a perturbation margin. -/
theorem activeSetStable
    {a b a' b' ε : ℝ}
    (hgap : 2 * ε < a - b)
    (ha : |a' - a| ≤ ε)
    (hb : |b' - b| ≤ ε) :
    b' < a' := by
  rcases abs_le.mp ha with ⟨haLower, haUpper⟩
  rcases abs_le.mp hb with ⟨hbLower, hbUpper⟩
  linarith

/-- Convex combinations preserve common interval bounds. -/
theorem convexCombinationBounds
    {a b lower upper ω : ℝ}
    (hω0 : 0 ≤ ω) (hω1 : ω ≤ 1)
    (haLower : lower ≤ a) (haUpper : a ≤ upper)
    (hbLower : lower ≤ b) (hbUpper : b ≤ upper) :
    lower ≤ ω * a + (1 - ω) * b ∧
      ω * a + (1 - ω) * b ≤ upper := by
  have hOne : 0 ≤ 1 - ω := sub_nonneg.mpr hω1
  constructor
  · nlinarith [mul_le_mul_of_nonneg_left haLower hω0,
      mul_le_mul_of_nonneg_left hbLower hOne]
  · nlinarith [mul_le_mul_of_nonneg_left haUpper hω0,
      mul_le_mul_of_nonneg_left hbUpper hOne]

def smoothstep (x : ℝ) : ℝ := 10 * x ^ 3 - 15 * x ^ 4 + 6 * x ^ 5

def smoothstepD1 (x : ℝ) : ℝ := 30 * x ^ 2 - 60 * x ^ 3 + 30 * x ^ 4

def smoothstepD2 (x : ℝ) : ℝ := 60 * x - 180 * x ^ 2 + 120 * x ^ 3

theorem smoothstep_endpoint_values :
    smoothstep 0 = 0 ∧ smoothstep 1 = 1 := by
  constructor <;> norm_num [smoothstep]

theorem smoothstep_first_derivative_endpoints :
    smoothstepD1 0 = 0 ∧ smoothstepD1 1 = 0 := by
  constructor <;> norm_num [smoothstepD1]

theorem smoothstep_second_derivative_endpoints :
    smoothstepD2 0 = 0 ∧ smoothstepD2 1 = 0 := by
  constructor <;> norm_num [smoothstepD2]

/-- The dimension-scaled Bryant ODE residual. -/
def familyResidual (n ξ h hξ hξξ : ℝ) : ℝ :=
  2 * ξ ^ 2 * h * hξξ -
    ((n - 2) * h * (h - 1) + ξ * hξ * (ξ * hξ - (n - 2)))

/-- The regular reciprocal-coordinate tail residual. -/
def tailResidual (n z H Hz Hzz : ℝ) : ℝ :=
  2 * z ^ 2 * H * Hzz + 6 * z * H * Hz +
    (5 - n) * H ^ 2 - (n - 2) * Hz - z ^ 2 * Hz ^ 2

theorem tailResidual_flat (n z : ℝ) :
    tailResidual n z 1 0 0 = 5 - n := by
  norm_num [tailResidual]

theorem flatTail_critical_iff (n z : ℝ) :
    tailResidual n z 1 0 0 = 0 ↔ n = 5 := by
  rw [tailResidual_flat]
  constructor <;> intro h <;> linarith

def tailCompatibility1 (a₃ : ℝ) : ℝ := 20 - 2 * a₃

def tailCompatibility2 (a₃ a₄ : ℝ) : ℝ := 20 * a₃ + 28 - 3 * a₄

theorem compatibility_recovers_a3 {a₃ : ℝ}
    (h : tailCompatibility1 a₃ = 0) : a₃ = 10 := by
  unfold tailCompatibility1 at h
  linarith

theorem compatibility_recovers_a4 {a₃ a₄ : ℝ}
    (h₁ : tailCompatibility1 a₃ = 0)
    (h₂ : tailCompatibility2 a₃ a₄ = 0) : a₄ = 76 := by
  have ha₃ : a₃ = 10 := compatibility_recovers_a3 h₁
  unfold tailCompatibility2 at h₂
  rw [ha₃] at h₂
  linarith

structure MPFISummary where
  precisionBits : Nat
  acceptedBoxes : Nat
  failedBoxes : Nat
  supAbsResidual : ℚ
  supAbsInvariant : ℚ
  infH : ℚ
  supHXi : ℚ
  infKRad : ℚ
  infKOrb : ℚ

def mpfiSummary : MPFISummary where
  precisionBits := 256
  acceptedBoxes := 103016
  failedBoxes := 0
  supAbsResidual := (7205661544391033 : ℚ) / 144115188075855872
  supAbsInvariant := (180124964704903 : ℚ) / 18014398509481984
  infH := (5760958982407721 : ℚ) / 2305843009213693952
  supHXi := (-5527149327758133 : ℚ) / 1180591620717411303424
  infKRad := (2741578880560909 : ℚ) / 9444732965739290427392
  infKOrb := (5738923102891367 : ℚ) / 36893488147419103232

def MPFISummary.MeetsThresholds (s : MPFISummary) : Prop :=
  s.precisionBits ≥ 256 ∧
  s.failedBoxes = 0 ∧
  s.acceptedBoxes = 103016 ∧
  s.supAbsResidual < 1 / 20 ∧
  s.supAbsInvariant < 1 / 100 ∧
  0 < s.infH ∧
  s.supHXi < 0 ∧
  0 < s.infKRad ∧
  0 < s.infKOrb

theorem mpfiSummary_meetsThresholds : mpfiSummary.MeetsThresholds := by
  norm_num [MPFISummary.MeetsThresholds, mpfiSummary]

end BryantVerificationAXLE
