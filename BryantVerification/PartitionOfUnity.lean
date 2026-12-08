import Mathlib

/-!
# Partition-of-unity and smooth blending identities
-/

namespace BryantVerification

open scoped BigOperators

/-- Convex combinations preserve a common lower and upper bound. -/
theorem convexCombinationBounds
    {a b lower upper ω : ℝ}
    (hω0 : 0 ≤ ω) (hω1 : ω ≤ 1)
    (haLower : lower ≤ a) (haUpper : a ≤ upper)
    (hbLower : lower ≤ b) (hbUpper : b ≤ upper) :
    lower ≤ ω * a + (1 - ω) * b ∧
      ω * a + (1 - ω) * b ≤ upper := by
  have hOne : 0 ≤ 1 - ω := sub_nonneg.mpr hω1
  constructor <;> nlinarith [mul_le_mul_of_nonneg_left haLower hω0,
    mul_le_mul_of_nonneg_left haUpper hω0,
    mul_le_mul_of_nonneg_left hbLower hOne,
    mul_le_mul_of_nonneg_left hbUpper hOne]

/-- A finite nonnegative partition of unity preserves interval bounds. -/
theorem partitionOfUnityBounds
    {ι : Type*} [DecidableEq ι]
    (s : Finset ι) (w value : ι → ℝ) {lower upper : ℝ}
    (hw : ∀ i ∈ s, 0 ≤ w i)
    (hsum : ∑ i ∈ s, w i = 1)
    (hlower : ∀ i ∈ s, lower ≤ value i)
    (hupper : ∀ i ∈ s, value i ≤ upper) :
    lower ≤ ∑ i ∈ s, w i * value i ∧
      ∑ i ∈ s, w i * value i ≤ upper := by
  constructor
  · calc
      lower = ∑ i ∈ s, w i * lower := by
        rw [← Finset.sum_mul, hsum, one_mul]
      _ ≤ ∑ i ∈ s, w i * value i := by
        exact Finset.sum_le_sum fun i hi =>
          mul_le_mul_of_nonneg_left (hlower i hi) (hw i hi)
  · calc
      ∑ i ∈ s, w i * value i ≤ ∑ i ∈ s, w i * upper := by
        exact Finset.sum_le_sum fun i hi =>
          mul_le_mul_of_nonneg_left (hupper i hi) (hw i hi)
      _ = upper := by
        rw [← Finset.sum_mul, hsum, one_mul]

/-- Quintic smoothstep used to blend the tip and tail charts. -/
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

/-- The displayed polynomial really is the derivative of `smoothstep`. -/
theorem hasDerivAt_smoothstep (x : ℝ) :
    HasDerivAt smoothstep (smoothstepD1 x) x := by
  unfold smoothstep smoothstepD1
  convert
    (((hasDerivAt_const x (10 : ℝ)).mul ((hasDerivAt_id x).pow 3)).sub
      ((hasDerivAt_const x (15 : ℝ)).mul ((hasDerivAt_id x).pow 4))).add
      ((hasDerivAt_const x (6 : ℝ)).mul ((hasDerivAt_id x).pow 5)) using 1 <;>
        first | rfl | (simp only [Pi.pow_apply, id_eq]; ring)

/-- The displayed second derivative is the derivative of `smoothstepD1`. -/
theorem hasDerivAt_smoothstepD1 (x : ℝ) :
    HasDerivAt smoothstepD1 (smoothstepD2 x) x := by
  unfold smoothstepD1 smoothstepD2
  convert
    (((hasDerivAt_const x (30 : ℝ)).mul ((hasDerivAt_id x).pow 2)).sub
      ((hasDerivAt_const x (60 : ℝ)).mul ((hasDerivAt_id x).pow 3))).add
      ((hasDerivAt_const x (30 : ℝ)).mul ((hasDerivAt_id x).pow 4)) using 1 <;>
        first | rfl | (simp only [Pi.pow_apply, id_eq]; ring)

end BryantVerification
