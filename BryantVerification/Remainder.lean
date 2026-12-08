import Mathlib

/-!
# Scalar core of the full-chain trust/remainder argument

These lemmas formalize the order-theoretic consequences used after a
Newton--Kantorovich or full-chain Taylor estimate has supplied numerical
majorants.  The analytic production of those majorants is deliberately kept
outside this first formal release.
-/

namespace BryantVerification

/-- Convex trust blending preserves certified error majorants. -/
theorem trustBlendBound
    {bStar bLinear bNonlinear rLinear rNonlinear ω : ℝ}
    (hω0 : 0 ≤ ω) (hω1 : ω ≤ 1)
    (_hrLinear : 0 ≤ rLinear) (_hrNonlinear : 0 ≤ rNonlinear)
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
        ≤ |(1 - ω) * (bStar - bLinear)| + |ω * (bStar - bNonlinear)| :=
          abs_add_le _ _
    _ = (1 - ω) * |bStar - bLinear| + ω * |bStar - bNonlinear| := by
          rw [abs_mul, abs_mul, abs_of_nonneg hOne, abs_of_nonneg hω0]
    _ ≤ (1 - ω) * rLinear + ω * rNonlinear := by
          exact add_le_add
            (mul_le_mul_of_nonneg_left hLinear hOne)
            (mul_le_mul_of_nonneg_left hNonlinear hω0)

/-- A standard contraction-tail estimate used by inter-iterate certificates. -/
theorem contractionTailBound
    {err increment q : ℝ}
    (_herr : 0 ≤ err) (_hincrement : 0 ≤ increment)
    (_hq0 : 0 ≤ q) (hq1 : q < 1)
    (hrec : err ≤ increment + q * err) :
    err ≤ increment / (1 - q) := by
  have hden : 0 < 1 - q := sub_pos.mpr hq1
  apply (le_div_iff₀ hden).2
  nlinarith

/-- Stability of a two-way active set under a certified perturbation margin. -/
theorem activeSetStable
    {a b a' b' ε : ℝ}
    (_hε : 0 ≤ ε)
    (hgap : 2 * ε < a - b)
    (ha : |a' - a| ≤ ε)
    (hb : |b' - b| ≤ ε) :
    b' < a' := by
  rcases abs_le.mp ha with ⟨haLower, haUpper⟩
  rcases abs_le.mp hb with ⟨hbLower, hbUpper⟩
  linarith

/-- A finite second-order remainder majorant is monotone in the certified radius. -/
theorem quadraticRemainderMonotone
    {M₁ M₂ ε δ : ℝ}
    (hM₁ : 0 ≤ M₁) (hM₂ : 0 ≤ M₂)
    (hε : 0 ≤ ε) (hεδ : ε ≤ δ) :
    M₁ * ε + (M₂ / 2) * ε ^ 2
      ≤ M₁ * δ + (M₂ / 2) * δ ^ 2 := by
  have hδ : 0 ≤ δ := le_trans hε hεδ
  have hsq : ε ^ 2 ≤ δ ^ 2 := by nlinarith
  have hhalf : 0 ≤ M₂ / 2 := div_nonneg hM₂ (by norm_num)
  exact add_le_add
    (mul_le_mul_of_nonneg_left hεδ hM₁)
    (mul_le_mul_of_nonneg_left hsq hhalf)

end BryantVerification
