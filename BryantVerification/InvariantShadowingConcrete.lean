import BryantVerification.InvariantShadowingContraction

/-!
# Compact exact-rational certificates for the concrete invariant tube

`RationalizedInvariantContractionCell.Valid` is stated over `Real`, which is
the right semantic API but an expensive format for thousands of concrete
`norm_num` proofs.  This module mirrors only its endpoint polynomial checks
over `Rat`, proves one generic cast theorem, and exposes a Boolean checker.

Generated data can therefore be checked as exact rational arithmetic while
the semantic theorem below is paid for only once.  No floating-point or
square-root evaluation is part of this checker.
-/

namespace BryantVerification

/-- Rational source form of one contraction cell. -/
structure RationalizedInvariantContractionCellQ where
  xiLower : ℚ
  xiUpper : ℚ
  hLower : ℚ
  hUpper : ℚ
  sqrtRadicandUpper : ℚ
  radicandDhUpper : ℚ
  contractionNumeratorLower : ℚ
  lambda : ℚ
  deriving DecidableEq, Repr

namespace RationalizedInvariantContractionCellQ

def radicand (n ξ h : ℚ) : ℚ :=
  (n - 2) ^ 2 * ξ * h + (n - 1) * h * (h + (n - 2))

def radicandDh (n ξ h : ℚ) : ℚ :=
  (n - 2) ^ 2 * ξ + (n - 1) * (2 * h + (n - 2))

def contractionGap (n ξ h : ℚ) : ℚ :=
  let m := n - 2
  m * (4 * h ^ 2 * m + 4 * h ^ 2 + 4 * h * m ^ 2 * ξ +
    4 * h * m ^ 2 + 4 * h * m + m ^ 3 * ξ ^ 2 +
    2 * m ^ 3 * ξ + m ^ 3 + 2 * m ^ 2 * ξ + 2 * m ^ 2 + m)

/-- Exact-rational counterpart of the real endpoint predicate. -/
def Valid (n : ℚ) (c : RationalizedInvariantContractionCellQ) : Prop :=
  3 ≤ n ∧
  0 ≤ c.xiLower ∧ c.xiLower < c.xiUpper ∧
  0 < c.hLower ∧ c.hLower ≤ c.hUpper ∧
  0 < c.sqrtRadicandUpper ∧ 0 < c.radicandDhUpper ∧
  0 < c.contractionNumeratorLower ∧ 0 < c.lambda ∧
  radicand n c.xiUpper c.hUpper ≤ c.sqrtRadicandUpper ^ 2 ∧
  radicandDh n c.xiUpper c.hUpper ≤ c.radicandDhUpper ∧
  c.contractionNumeratorLower ≤ contractionGap n c.xiLower c.hLower ∧
  c.lambda *
      (2 * c.sqrtRadicandUpper *
        (c.radicandDhUpper + 2 * c.sqrtRadicandUpper) * c.xiUpper) ≤
    c.contractionNumeratorLower

def validB (n : ℚ) (c : RationalizedInvariantContractionCellQ) : Bool :=
  decide (3 ≤ n) &&
  decide (0 ≤ c.xiLower) && decide (c.xiLower < c.xiUpper) &&
  decide (0 < c.hLower) && decide (c.hLower ≤ c.hUpper) &&
  decide (0 < c.sqrtRadicandUpper) && decide (0 < c.radicandDhUpper) &&
  decide (0 < c.contractionNumeratorLower) && decide (0 < c.lambda) &&
  decide (radicand n c.xiUpper c.hUpper ≤ c.sqrtRadicandUpper ^ 2) &&
  decide (radicandDh n c.xiUpper c.hUpper ≤ c.radicandDhUpper) &&
  decide (c.contractionNumeratorLower ≤
    contractionGap n c.xiLower c.hLower) &&
  decide (c.lambda *
      (2 * c.sqrtRadicandUpper *
        (c.radicandDhUpper + 2 * c.sqrtRadicandUpper) * c.xiUpper) ≤
    c.contractionNumeratorLower)

theorem validB_eq_true_iff {n : ℚ} {c : RationalizedInvariantContractionCellQ} :
    c.validB n = true ↔ c.Valid n := by
  simp [validB, Valid]
  tauto

/-- Cast the compact rational payload to the semantic real cell. -/
noncomputable abbrev toReal (c : RationalizedInvariantContractionCellQ) :
    RationalizedInvariantContractionCell where
  xiLower := c.xiLower
  xiUpper := c.xiUpper
  hLower := c.hLower
  hUpper := c.hUpper
  sqrtRadicandUpper := c.sqrtRadicandUpper
  radicandDhUpper := c.radicandDhUpper
  contractionNumeratorLower := c.contractionNumeratorLower
  lambda := c.lambda

/-- One generic proof connects every exact-rational Boolean certificate to
the real contraction theorem used by the ODE shadowing layer. -/
theorem Valid.toReal {n : ℚ} {c : RationalizedInvariantContractionCellQ}
    (hc : c.Valid n) : c.toReal.Valid (n : ℝ) := by
  rcases hc with
    ⟨hn, hxiLower, hxiBounds, hhLower, hhBounds, hsqrtUpper,
      hDhUpper, hgapLower, hlambda, hRad, hDh, hgap, hcertificate⟩
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · exact_mod_cast hn
  · simpa [toReal] using
      (show (0 : ℝ) ≤ (c.xiLower : ℝ) by exact_mod_cast hxiLower)
  · simpa [toReal] using
      (show (c.xiLower : ℝ) < (c.xiUpper : ℝ) by exact_mod_cast hxiBounds)
  · simpa [toReal] using
      (show (0 : ℝ) < (c.hLower : ℝ) by exact_mod_cast hhLower)
  · simpa [toReal] using
      (show (c.hLower : ℝ) ≤ (c.hUpper : ℝ) by exact_mod_cast hhBounds)
  · simpa [toReal] using
      (show (0 : ℝ) < (c.sqrtRadicandUpper : ℝ) by
        exact_mod_cast hsqrtUpper)
  · simpa [toReal] using
      (show (0 : ℝ) < (c.radicandDhUpper : ℝ) by
        exact_mod_cast hDhUpper)
  · simpa [toReal] using
      (show (0 : ℝ) < (c.contractionNumeratorLower : ℝ) by
        exact_mod_cast hgapLower)
  · simpa [toReal] using
      (show (0 : ℝ) < (c.lambda : ℝ) by exact_mod_cast hlambda)
  · simpa [toReal, radicand, unitFirstIntegralRadicand] using
      (show ((radicand n c.xiUpper c.hUpper : ℚ) : ℝ) ≤
          ((c.sqrtRadicandUpper ^ 2 : ℚ) : ℝ) by exact_mod_cast hRad)
  · simpa [toReal, radicandDh, unitFirstIntegralRadicandDh] using
      (show ((radicandDh n c.xiUpper c.hUpper : ℚ) : ℝ) ≤
          (c.radicandDhUpper : ℝ) by exact_mod_cast hDh)
  · simpa [toReal, contractionGap,
      unitFirstIntegralContractionGapPolynomial] using
      (show (c.contractionNumeratorLower : ℝ) ≤
          ((contractionGap n c.xiLower c.hLower : ℚ) : ℝ) by
        exact_mod_cast hgap)
  · simpa [toReal] using
      (show
        ((c.lambda *
          (2 * c.sqrtRadicandUpper *
            (c.radicandDhUpper + 2 * c.sqrtRadicandUpper) *
              c.xiUpper) : ℚ) : ℝ) ≤
            (c.contractionNumeratorLower : ℝ) by
        exact_mod_cast hcertificate)

theorem valid_of_validB {n : ℚ} {c : RationalizedInvariantContractionCellQ}
    (hc : c.validB n = true) : c.toReal.Valid (n : ℝ) :=
  (validB_eq_true_iff.mp hc).toReal

/-- List-level reflection used by generated chunks. -/
theorem valid_of_mem_of_all_validB {n : ℚ}
    {cells : List RationalizedInvariantContractionCellQ}
    (hall : cells.all (validB n) = true)
    {c : RationalizedInvariantContractionCellQ} (hc : c ∈ cells) :
    c.toReal.Valid (n : ℝ) := by
  apply valid_of_validB
  exact (List.all_eq_true.mp hall) c hc

end RationalizedInvariantContractionCellQ

end BryantVerification
