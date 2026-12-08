import BryantVerification.InvariantShadowing
import Mathlib.Analysis.Calculus.MeanValue

/-!
# Quantitative contraction of the unit-first-integral branch

For fixed `ξ > 0`, the physical scalar branch

`h ↦ unitFirstIntegralSlope n ξ h`

has an explicit negative derivative.  This file turns an upper enclosure of
the square root and a lower enclosure of the radicand derivative into the
strong one-sided contraction inequality consumed by
`sq_error_le_gronwall_of_strong_contraction`.

The final `InvariantContractionCell.Valid` predicate is deliberately made of
polynomial/rational endpoint inequalities.  Thus generated cell data can
discharge it with kernel reduction (`norm_num`) without evaluating `sqrt`.
-/

namespace BryantVerification

open Real Set

/-- Derivative of `unitFirstIntegralRadicand n ξ h` with respect to `h`. -/
noncomputable def unitFirstIntegralRadicandDh (n ξ h : ℝ) : ℝ :=
  (n - 2) ^ 2 * ξ + (n - 1) * (2 * h + (n - 2))

theorem unitFirstIntegralRadicand_hasDerivAt_h (n ξ h : ℝ) :
    HasDerivAt (fun y => unitFirstIntegralRadicand n ξ y)
      (unitFirstIntegralRadicandDh n ξ h) h := by
  have hid : HasDerivAt (fun y : ℝ => y) 1 h := hasDerivAt_id h
  have hlinear := hid.const_mul ((n - 2) ^ 2 * ξ)
  have hquadratic :=
    (hid.mul (hid.const_add (n - 2))).const_mul (n - 1)
  have htotal := hlinear.add hquadratic
  refine (htotal.congr_deriv ?_).congr_of_eventuallyEq
    (Filter.Eventually.of_forall fun y => ?_)
  · unfold unitFirstIntegralRadicandDh
    ring
  · unfold unitFirstIntegralRadicand
    dsimp only [id_eq, Pi.add_apply, Pi.mul_apply]
    ring

/-- Exact `h`-derivative of the physical unit-first-integral slope. -/
theorem unitFirstIntegralSlope_hasDerivAt_h
    {n ξ h : ℝ} (hξ : ξ ≠ 0)
    (hR : unitFirstIntegralRadicand n ξ h ≠ 0) :
    HasDerivAt (fun y => unitFirstIntegralSlope n ξ y)
      ((1 - unitFirstIntegralRadicandDh n ξ h /
          (2 * Real.sqrt (unitFirstIntegralRadicand n ξ h))) / ξ) h := by
  have hrad := unitFirstIntegralRadicand_hasDerivAt_h n ξ h
  have hsqrt := hrad.sqrt hR
  have hid : HasDerivAt (fun y : ℝ => y) 1 h := hasDerivAt_id h
  have hnum := (hid.const_add (n - 2)).sub hsqrt
  have hscaled := hnum.const_mul ξ⁻¹
  refine (hscaled.congr_deriv ?_).congr_of_eventuallyEq
    (Filter.Eventually.of_forall fun y => ?_)
  · field_simp [hξ]
  · unfold unitFirstIntegralSlope
    dsimp only [Pi.sub_apply]
    field_simp [hξ]

/-- The exact square-root inequality equivalent to a quantitative negative
derivative bound.  The two certificate formats below derive this inequality
using rational arithmetic only. -/
theorem unitFirstIntegralSlope_deriv_le_neg_of_root_certificate
    {n ξ h lam : ℝ} (hξ : 0 < ξ)
    (hR : 0 < unitFirstIntegralRadicand n ξ h)
    (hcertificate :
      2 * Real.sqrt (unitFirstIntegralRadicand n ξ h) *
          (1 + lam * ξ) ≤ unitFirstIntegralRadicandDh n ξ h) :
    deriv (fun y => unitFirstIntegralSlope n ξ y) h ≤ -lam := by
  have hsqrtPos : 0 < Real.sqrt (unitFirstIntegralRadicand n ξ h) :=
    Real.sqrt_pos.2 hR
  have hquot :
      1 + lam * ξ ≤ unitFirstIntegralRadicandDh n ξ h /
          (2 * Real.sqrt (unitFirstIntegralRadicand n ξ h)) := by
    apply (le_div_iff₀ (by positivity)).2
    simpa only [mul_assoc, mul_comm, mul_left_comm] using hcertificate
  rw [(unitFirstIntegralSlope_hasDerivAt_h
    (ne_of_gt hξ) (ne_of_gt hR)).deriv]
  apply (div_le_iff₀ hξ).2
  linarith

/-- A square-root-free sufficient condition for a pointwise derivative bound.
`sqrtUpper` is normally a dyadic/rational outward enclosure generated for a
cell. -/
theorem unitFirstIntegralSlope_deriv_le_neg_of_bounds
    {n ξ h lam sqrtUpper radicandDhLower : ℝ}
    (hξ : 0 < ξ) (hR : 0 < unitFirstIntegralRadicand n ξ h)
    (hlam : 0 ≤ lam) (hsqrtUpper : 0 ≤ sqrtUpper)
    (hRadUpper : unitFirstIntegralRadicand n ξ h ≤ sqrtUpper ^ 2)
    (hDhLower : radicandDhLower ≤ unitFirstIntegralRadicandDh n ξ h)
    (hcertificate :
      2 * sqrtUpper * (1 + lam * ξ) ≤ radicandDhLower) :
    deriv (fun y => unitFirstIntegralSlope n ξ y) h ≤ -lam := by
  have hsqrtLe : Real.sqrt (unitFirstIntegralRadicand n ξ h) ≤ sqrtUpper :=
    Real.sqrt_le_iff.mpr ⟨hsqrtUpper, hRadUpper⟩
  have hfactor : 0 ≤ 1 + lam * ξ := by positivity
  apply unitFirstIntegralSlope_deriv_le_neg_of_root_certificate hξ hR
  calc
    2 * Real.sqrt (unitFirstIntegralRadicand n ξ h) * (1 + lam * ξ) ≤
        2 * sqrtUpper * (1 + lam * ξ) := by gcongr
    _ ≤ radicandDhLower := hcertificate
    _ ≤ unitFirstIntegralRadicandDh n ξ h := hDhLower

/-- The rationalized certificate used by the invariant-tube audit.  It avoids
the potentially lossy direct comparison `2*sqrt(R) ≤ A`: the positive gap
`A² - 4R` is divided by the rigorously bounded denominator
`2*sqrt(R)*(A+2*sqrt(R))*ξ`.

All assumptions other than positivity are polynomial inequalities. -/
theorem unitFirstIntegralSlope_deriv_le_neg_of_rationalized_bounds
    {n ξ h xiUpper lam sqrtUpper radicandDhUpper gapLower : ℝ}
    (hξ : 0 < ξ) (hxiUpper : ξ ≤ xiUpper)
    (hR : 0 < unitFirstIntegralRadicand n ξ h)
    (hlam : 0 ≤ lam) (hsqrtUpper : 0 < sqrtUpper)
    (hRadUpper : unitFirstIntegralRadicand n ξ h ≤ sqrtUpper ^ 2)
    (hDhPos : 0 < unitFirstIntegralRadicandDh n ξ h)
    (hDhUpper : unitFirstIntegralRadicandDh n ξ h ≤ radicandDhUpper)
    (hgapLower : gapLower ≤
      unitFirstIntegralRadicandDh n ξ h ^ 2 -
        4 * unitFirstIntegralRadicand n ξ h)
    (hcertificate :
      lam * (2 * sqrtUpper * (radicandDhUpper + 2 * sqrtUpper) *
        xiUpper) ≤ gapLower) :
    deriv (fun y => unitFirstIntegralSlope n ξ y) h ≤ -lam := by
  let R := unitFirstIntegralRadicand n ξ h
  let A := unitFirstIntegralRadicandDh n ξ h
  let s := Real.sqrt R
  have hspos : 0 < s := by exact Real.sqrt_pos.2 hR
  have hsle : s ≤ sqrtUpper := by
    exact Real.sqrt_le_iff.mpr ⟨hsqrtUpper.le, hRadUpper⟩
  have hAupperPos : 0 < radicandDhUpper := hDhPos.trans_le hDhUpper
  have hxiUpperPos : 0 < xiUpper := hξ.trans_le hxiUpper
  have hsumUpper : A + 2 * s ≤ radicandDhUpper + 2 * sqrtUpper := by
    linarith
  have hdenUpper :
      2 * s * (A + 2 * s) * ξ ≤
        2 * sqrtUpper * (radicandDhUpper + 2 * sqrtUpper) * xiUpper := by
    have hAsPos : 0 < A + 2 * s := by positivity
    have hAqPos : 0 < radicandDhUpper + 2 * sqrtUpper := by positivity
    calc
      2 * s * (A + 2 * s) * ξ ≤
          2 * sqrtUpper * (A + 2 * s) * ξ := by gcongr
      _ ≤ 2 * sqrtUpper *
          (radicandDhUpper + 2 * sqrtUpper) * ξ := by gcongr
      _ ≤ 2 * sqrtUpper *
          (radicandDhUpper + 2 * sqrtUpper) * xiUpper := by gcongr
  have hgap :
      lam * (2 * s * (A + 2 * s) * ξ) ≤ A ^ 2 - 4 * R := by
    calc
      lam * (2 * s * (A + 2 * s) * ξ) ≤
          lam * (2 * sqrtUpper *
            (radicandDhUpper + 2 * sqrtUpper) * xiUpper) :=
        mul_le_mul_of_nonneg_left hdenUpper hlam
      _ ≤ gapLower := hcertificate
      _ ≤ A ^ 2 - 4 * R := hgapLower
  have hsquare : s ^ 2 = R := by
    exact Real.sq_sqrt hR.le
  have hfactorized : A ^ 2 - 4 * R = (A - 2 * s) * (A + 2 * s) := by
    rw [← hsquare]
    ring
  have hcancelInput :
      (lam * (2 * s * ξ)) * (A + 2 * s) ≤
        (A - 2 * s) * (A + 2 * s) := by
    calc
      (lam * (2 * s * ξ)) * (A + 2 * s) =
          lam * (2 * s * (A + 2 * s) * ξ) := by ring
      _ ≤ A ^ 2 - 4 * R := hgap
      _ = (A - 2 * s) * (A + 2 * s) := hfactorized
  have hsumPos : 0 < A + 2 * s := by positivity
  have hcancel : lam * (2 * s * ξ) ≤ A - 2 * s :=
    le_of_mul_le_mul_right hcancelInput hsumPos
  have hrootCertificate : 2 * s * (1 + lam * ξ) ≤ A := by
    calc
      2 * s * (1 + lam * ξ) = 2 * s + lam * (2 * s * ξ) := by ring
      _ ≤ A := by linarith
  exact unitFirstIntegralSlope_deriv_le_neg_of_root_certificate hξ hR
    (by simpa only [R, A, s] using hrootCertificate)

/-- Interval version of the rationalized derivative certificate. -/
theorem unitFirstIntegralSlope_strong_contraction_of_rationalized_bounds
    {n ξ xiUpper hLower hUpper lam sqrtUpper radicandDhUpper gapLower : ℝ}
    (hξ : 0 < ξ) (hxiUpper : ξ ≤ xiUpper) (hlam : 0 ≤ lam)
    (hsqrtUpper : 0 < sqrtUpper)
    (hR : ∀ h ∈ Icc hLower hUpper,
      0 < unitFirstIntegralRadicand n ξ h)
    (hRadUpper : ∀ h ∈ Icc hLower hUpper,
      unitFirstIntegralRadicand n ξ h ≤ sqrtUpper ^ 2)
    (hDhPos : ∀ h ∈ Icc hLower hUpper,
      0 < unitFirstIntegralRadicandDh n ξ h)
    (hDhUpper : ∀ h ∈ Icc hLower hUpper,
      unitFirstIntegralRadicandDh n ξ h ≤ radicandDhUpper)
    (hgapLower : ∀ h ∈ Icc hLower hUpper,
      gapLower ≤ unitFirstIntegralRadicandDh n ξ h ^ 2 -
        4 * unitFirstIntegralRadicand n ξ h)
    (hcertificate :
      lam * (2 * sqrtUpper * (radicandDhUpper + 2 * sqrtUpper) *
        xiUpper) ≤ gapLower) :
    ∀ h₁ ∈ Icc hLower hUpper, ∀ h₂ ∈ Icc hLower hUpper,
      (h₁ - h₂) *
          (unitFirstIntegralSlope n ξ h₁ -
            unitFirstIntegralSlope n ξ h₂) ≤
        -lam * (h₁ - h₂) ^ 2 := by
  let f : ℝ → ℝ := fun h => unitFirstIntegralSlope n ξ h
  have hfAt : ∀ h ∈ Icc hLower hUpper, DifferentiableAt ℝ f h := by
    intro h hh
    exact (unitFirstIntegralSlope_hasDerivAt_h (ne_of_gt hξ)
      (ne_of_gt (hR h hh))).differentiableAt
  have hfCont : ContinuousOn f (Icc hLower hUpper) :=
    fun h hh => (hfAt h hh).continuousAt.continuousWithinAt
  have hfDiff : DifferentiableOn ℝ f (interior (Icc hLower hUpper)) := by
    intro h hh
    exact (hfAt h (interior_subset hh)).differentiableWithinAt
  have hfDeriv : ∀ h ∈ interior (Icc hLower hUpper), deriv f h ≤ -lam := by
    intro h hh
    have hh' := interior_subset hh
    exact unitFirstIntegralSlope_deriv_le_neg_of_rationalized_bounds
      hξ hxiUpper (hR h hh') hlam hsqrtUpper (hRadUpper h hh')
        (hDhPos h hh') (hDhUpper h hh') (hgapLower h hh') hcertificate
  intro h₁ hh₁ h₂ hh₂
  rcases le_total h₁ h₂ with h₁₂ | h₂₁
  · have hmvt := (convex_Icc hLower hUpper).image_sub_le_mul_sub_of_deriv_le
      hfCont hfDiff hfDeriv h₁ hh₁ h₂ hh₂ h₁₂
    dsimp only [f] at hmvt ⊢
    nlinarith [sq_nonneg (h₁ - h₂)]
  · have hmvt := (convex_Icc hLower hUpper).image_sub_le_mul_sub_of_deriv_le
      hfCont hfDiff hfDeriv h₂ hh₂ h₁ hh₁ h₂₁
    dsimp only [f] at hmvt ⊢
    nlinarith [sq_nonneg (h₁ - h₂)]

/-- Pointwise derivative certificates on an `h`-interval imply the exact
secant inequality needed by the negative-Grönwall energy theorem. -/
theorem unitFirstIntegralSlope_strong_contraction_of_pointwise_bounds
    {n ξ hLower hUpper lam sqrtUpper radicandDhLower : ℝ}
    (hξ : 0 < ξ) (hlam : 0 ≤ lam)
    (hsqrtUpper : 0 ≤ sqrtUpper)
    (hR : ∀ h ∈ Icc hLower hUpper,
      0 < unitFirstIntegralRadicand n ξ h)
    (hRadUpper : ∀ h ∈ Icc hLower hUpper,
      unitFirstIntegralRadicand n ξ h ≤ sqrtUpper ^ 2)
    (hDhLower : ∀ h ∈ Icc hLower hUpper,
      radicandDhLower ≤ unitFirstIntegralRadicandDh n ξ h)
    (hcertificate :
      2 * sqrtUpper * (1 + lam * ξ) ≤ radicandDhLower) :
    ∀ h₁ ∈ Icc hLower hUpper, ∀ h₂ ∈ Icc hLower hUpper,
      (h₁ - h₂) *
          (unitFirstIntegralSlope n ξ h₁ -
            unitFirstIntegralSlope n ξ h₂) ≤
        -lam * (h₁ - h₂) ^ 2 := by
  let f : ℝ → ℝ := fun h => unitFirstIntegralSlope n ξ h
  have hfAt : ∀ h ∈ Icc hLower hUpper, DifferentiableAt ℝ f h := by
    intro h hh
    exact (unitFirstIntegralSlope_hasDerivAt_h (ne_of_gt hξ)
      (ne_of_gt (hR h hh))).differentiableAt
  have hfCont : ContinuousOn f (Icc hLower hUpper) :=
    fun h hh => (hfAt h hh).continuousAt.continuousWithinAt
  have hfDiff : DifferentiableOn ℝ f (interior (Icc hLower hUpper)) := by
    intro h hh
    exact (hfAt h (interior_subset hh)).differentiableWithinAt
  have hfDeriv : ∀ h ∈ interior (Icc hLower hUpper), deriv f h ≤ -lam := by
    intro h hh
    have hh' := interior_subset hh
    exact unitFirstIntegralSlope_deriv_le_neg_of_bounds
      hξ (hR h hh') hlam hsqrtUpper (hRadUpper h hh')
        (hDhLower h hh') hcertificate
  intro h₁ hh₁ h₂ hh₂
  rcases le_total h₁ h₂ with h₁₂ | h₂₁
  · have hmvt := (convex_Icc hLower hUpper).image_sub_le_mul_sub_of_deriv_le
      hfCont hfDiff hfDeriv h₁ hh₁ h₂ hh₂ h₁₂
    dsimp only [f] at hmvt ⊢
    nlinarith [sq_nonneg (h₁ - h₂)]
  · have hmvt := (convex_Icc hLower hUpper).image_sub_le_mul_sub_of_deriv_le
      hfCont hfDiff hfDeriv h₂ hh₂ h₁ hh₁ h₂₁
    dsimp only [f] at hmvt ⊢
    nlinarith [sq_nonneg (h₁ - h₂)]

/-! ## Endpoint-checkable cell certificate -/

/-- The small concrete schema emitted by a numerical invariant-tube audit.
All fields are intended to be exact dyadic/rational values. -/
structure InvariantContractionCell where
  xiLower : ℝ
  xiUpper : ℝ
  hLower : ℝ
  hUpper : ℝ
  sqrtUpper : ℝ
  radicandDhLower : ℝ
  lambda : ℝ

namespace InvariantContractionCell

/-- Kernel-checkable endpoint conditions for a contraction cell.  Notice
that neither this predicate nor its proof requires evaluation of `Real.sqrt`.
-/
def Valid (n : ℝ) (c : InvariantContractionCell) : Prop :=
  3 ≤ n ∧
  0 < c.xiLower ∧ c.xiLower ≤ c.xiUpper ∧
  0 < c.hLower ∧ c.hLower ≤ c.hUpper ∧
  0 < c.lambda ∧ 0 ≤ c.sqrtUpper ∧
  unitFirstIntegralRadicand n c.xiUpper c.hUpper ≤ c.sqrtUpper ^ 2 ∧
  c.radicandDhLower ≤
    unitFirstIntegralRadicandDh n c.xiLower c.hLower ∧
  2 * c.sqrtUpper * (1 + c.lambda * c.xiUpper) ≤
    c.radicandDhLower

theorem radicand_pos
    {n ξ h : ℝ} (hn : 3 ≤ n) (hξ : 0 < ξ) (hh : 0 < h) :
    0 < unitFirstIntegralRadicand n ξ h := by
  have hm : 0 < n - 2 := by linarith
  have hfirst : 0 < (n - 2) ^ 2 * ξ * h := by positivity
  have hn1 : 0 < n - 1 := by linarith
  have hhm : 0 < h + (n - 2) := add_pos hh hm
  have hsecond : 0 < (n - 1) * h * (h + (n - 2)) :=
    mul_pos (mul_pos hn1 hh) hhm
  unfold unitFirstIntegralRadicand
  linarith

theorem radicand_mono_xi
    {n ξ₁ ξ₂ h : ℝ} (hξ : ξ₁ ≤ ξ₂) (hh : 0 ≤ h) :
    unitFirstIntegralRadicand n ξ₁ h ≤
      unitFirstIntegralRadicand n ξ₂ h := by
  have hprod : 0 ≤ (n - 2) ^ 2 * h * (ξ₂ - ξ₁) := by positivity
  unfold unitFirstIntegralRadicand
  nlinarith

theorem radicand_mono_h
    {n ξ h₁ h₂ : ℝ} (hn : 3 ≤ n) (hξ : 0 < ξ)
    (hh₁ : 0 < h₁) (hh : h₁ ≤ h₂) :
    unitFirstIntegralRadicand n ξ h₁ ≤
      unitFirstIntegralRadicand n ξ h₂ := by
  have hm : 0 < n - 2 := by linarith
  have hh₂ : 0 < h₂ := hh₁.trans_le hh
  have hn1 : 0 ≤ n - 1 := by linarith
  have hsum : 0 ≤ h₂ + h₁ + (n - 2) := by linarith
  have hbracket :
      0 ≤ (n - 2) ^ 2 * ξ + (n - 1) * (h₂ + h₁ + (n - 2)) := by
    exact add_nonneg (mul_nonneg (sq_nonneg _) hξ.le)
      (mul_nonneg hn1 hsum)
  have hprod : 0 ≤ (h₂ - h₁) *
      ((n - 2) ^ 2 * ξ + (n - 1) * (h₂ + h₁ + (n - 2))) :=
    mul_nonneg (sub_nonneg.mpr hh) hbracket
  unfold unitFirstIntegralRadicand
  nlinarith

theorem radicandDh_mono
    {n ξ₁ ξ₂ h₁ h₂ : ℝ} (hn : 3 ≤ n)
    (hξ : ξ₁ ≤ ξ₂) (hh : h₁ ≤ h₂) :
    unitFirstIntegralRadicandDh n ξ₁ h₁ ≤
      unitFirstIntegralRadicandDh n ξ₂ h₂ := by
  have hm : 0 ≤ n - 1 := by linarith
  have hxiProd : 0 ≤ (n - 2) ^ 2 * (ξ₂ - ξ₁) := by positivity
  have hhProd : 0 ≤ (n - 1) * (2 * (h₂ - h₁)) := by positivity
  unfold unitFirstIntegralRadicandDh
  nlinarith

/-- A valid endpoint certificate supplies strong contraction uniformly for
every fixed `ξ` in the cell and every pair of heights in its `h` interval. -/
theorem Valid.strongContraction
    {n : ℝ} {c : InvariantContractionCell} (hc : c.Valid n) :
    ∀ ξ ∈ Icc c.xiLower c.xiUpper,
      ∀ h₁ ∈ Icc c.hLower c.hUpper,
        ∀ h₂ ∈ Icc c.hLower c.hUpper,
      (h₁ - h₂) *
          (unitFirstIntegralSlope n ξ h₁ -
            unitFirstIntegralSlope n ξ h₂) ≤
        -c.lambda * (h₁ - h₂) ^ 2 := by
  rcases hc with ⟨hn, hxiLower, hxiBounds, hhLower, hhBounds, hlambda,
    hsqrtUpper, hRadEndpoint, hDhEndpoint, hcertificate⟩
  intro ξ hξ h₁ hh₁ h₂ hh₂
  have hξpos : 0 < ξ := hxiLower.trans_le hξ.1
  have hR : ∀ h ∈ Icc c.hLower c.hUpper,
      0 < unitFirstIntegralRadicand n ξ h := by
    intro h hh
    exact radicand_pos hn hξpos (hhLower.trans_le hh.1)
  have hRadUpper : ∀ h ∈ Icc c.hLower c.hUpper,
      unitFirstIntegralRadicand n ξ h ≤ c.sqrtUpper ^ 2 := by
    intro h hh
    calc
      unitFirstIntegralRadicand n ξ h ≤
          unitFirstIntegralRadicand n c.xiUpper h :=
        radicand_mono_xi hξ.2 (hhLower.trans_le hh.1).le
      _ ≤ unitFirstIntegralRadicand n c.xiUpper c.hUpper :=
        radicand_mono_h hn (hxiLower.trans_le hxiBounds)
          (hhLower.trans_le hh.1) hh.2
      _ ≤ c.sqrtUpper ^ 2 := hRadEndpoint
  have hDhLower : ∀ h ∈ Icc c.hLower c.hUpper,
      c.radicandDhLower ≤ unitFirstIntegralRadicandDh n ξ h := by
    intro h hh
    exact hDhEndpoint.trans (radicandDh_mono hn hξ.1 hh.1)
  have hcertAt :
      2 * c.sqrtUpper * (1 + c.lambda * ξ) ≤
        c.radicandDhLower := by
    calc
      2 * c.sqrtUpper * (1 + c.lambda * ξ) ≤
          2 * c.sqrtUpper * (1 + c.lambda * c.xiUpper) := by
        apply mul_le_mul_of_nonneg_left
        · linarith [mul_le_mul_of_nonneg_left hξ.2 hlambda.le]
        · positivity
      _ ≤ c.radicandDhLower := hcertificate
  exact unitFirstIntegralSlope_strong_contraction_of_pointwise_bounds
    hξpos hlambda.le hsqrtUpper hR hRadUpper hDhLower hcertAt
      h₁ hh₁ h₂ hh₂

/-- In particular, every valid cell has a strictly decreasing physical
slope map at each fixed positive `ξ` in the cell. -/
theorem Valid.strictAntiOn
    {n : ℝ} {c : InvariantContractionCell} (hc : c.Valid n)
    {ξ : ℝ} (hξ : ξ ∈ Icc c.xiLower c.xiUpper) :
    StrictAntiOn (unitFirstIntegralSlope n ξ) (Icc c.hLower c.hUpper) := by
  intro h₁ hh₁ h₂ hh₂ hh₁₂
  have hcontract := hc.strongContraction ξ hξ h₂ hh₂ h₁ hh₁
  have hlam : 0 < c.lambda := hc.2.2.2.2.2.1
  have hdiff : 0 < h₂ - h₁ := sub_pos.mpr hh₁₂
  by_contra hnot
  have hslope :
      unitFirstIntegralSlope n ξ h₁ ≤ unitFirstIntegralSlope n ξ h₂ :=
    le_of_not_gt hnot
  have hproduct : 0 ≤ (h₂ - h₁) *
      (unitFirstIntegralSlope n ξ h₂ - unitFirstIntegralSlope n ξ h₁) :=
    mul_nonneg hdiff.le (sub_nonneg.mpr hslope)
  nlinarith [sq_pos_of_pos hdiff]

/-- Pointwise packaging convenient for discharging the `hcontract` premise
of `sq_error_le_gronwall_of_strong_contraction` along a time-dependent cell.
-/
theorem Valid.trajectoryStrongContraction
    {n : ℝ} {c : InvariantContractionCell} (hc : c.Valid n)
    {s : Set ℝ} {ξ exactHeight approxHeight : ℝ → ℝ}
    (hξ : ∀ t ∈ s, ξ t ∈ Icc c.xiLower c.xiUpper)
    (hexact : ∀ t ∈ s, exactHeight t ∈ Icc c.hLower c.hUpper)
    (happrox : ∀ t ∈ s, approxHeight t ∈ Icc c.hLower c.hUpper) :
    ∀ t ∈ s,
      (exactHeight t - approxHeight t) *
          (unitFirstIntegralSlope n (ξ t) (exactHeight t) -
            unitFirstIntegralSlope n (ξ t) (approxHeight t)) ≤
        -c.lambda * (exactHeight t - approxHeight t) ^ 2 := by
  intro t ht
  exact hc.strongContraction (ξ t) (hξ t ht)
    (exactHeight t) (hexact t ht) (approxHeight t) (happrox t ht)

/-! A tiny nondegenerate rational certificate checks that the schema is
directly executable by the kernel.  Production generators use the same
constructor with their outward-rounded rational endpoints. -/

noncomputable def rationalSchemaExample : InvariantContractionCell where
  xiLower := 1
  xiUpper := 11 / 10
  hLower := 1
  hUpper := 11 / 10
  sqrtUpper := 5 / 2
  radicandDhLower := 7
  lambda := 1 / 4

theorem rationalSchemaExample_valid : rationalSchemaExample.Valid 3 := by
  norm_num [rationalSchemaExample, Valid, unitFirstIntegralRadicand,
    unitFirstIntegralRadicandDh]

end InvariantContractionCell

/-! ## Rationalized schema matching `INVARIANT_SHADOWING_TUBE_AUDIT.json` -/

/-- Expanded positive polynomial used as `contraction_numerator_lower` by
`scripts/audit_invariant_shadowing_tube.py`. -/
noncomputable def unitFirstIntegralContractionGapPolynomial
    (n ξ h : ℝ) : ℝ :=
  let m := n - 2
  m * (4 * h ^ 2 * m + 4 * h ^ 2 + 4 * h * m ^ 2 * ξ +
    4 * h * m ^ 2 + 4 * h * m + m ^ 3 * ξ ^ 2 +
    2 * m ^ 3 * ξ + m ^ 3 + 2 * m ^ 2 * ξ + 2 * m ^ 2 + m)

/-- Algebraic identity justifying the audit's rationalized numerator. -/
theorem unitFirstIntegralContractionGapPolynomial_eq
    (n ξ h : ℝ) :
    unitFirstIntegralContractionGapPolynomial n ξ h =
      unitFirstIntegralRadicandDh n ξ h ^ 2 -
        4 * unitFirstIntegralRadicand n ξ h := by
  unfold unitFirstIntegralContractionGapPolynomial
    unitFirstIntegralRadicandDh unitFirstIntegralRadicand
  ring

theorem unitFirstIntegralContractionGapPolynomial_mono_xi
    {n ξ₁ ξ₂ h : ℝ} (hn : 3 ≤ n) (hξ₁ : 0 ≤ ξ₁)
    (hξ : ξ₁ ≤ ξ₂) (hh : 0 ≤ h) :
    unitFirstIntegralContractionGapPolynomial n ξ₁ h ≤
      unitFirstIntegralContractionGapPolynomial n ξ₂ h := by
  let m := n - 2
  have hm : 0 ≤ m := by dsimp [m]; linarith
  have hξ₂ : 0 ≤ ξ₂ := hξ₁.trans hξ
  have hbracket : 0 ≤
      4 * h * m ^ 2 + m ^ 3 * (ξ₂ + ξ₁) +
        2 * m ^ 3 + 2 * m ^ 2 := by positivity
  have hprod : 0 ≤ m * (ξ₂ - ξ₁) *
      (4 * h * m ^ 2 + m ^ 3 * (ξ₂ + ξ₁) +
        2 * m ^ 3 + 2 * m ^ 2) := by positivity
  unfold unitFirstIntegralContractionGapPolynomial
  dsimp only [m]
  nlinarith

theorem unitFirstIntegralContractionGapPolynomial_mono_h
    {n ξ h₁ h₂ : ℝ} (hn : 3 ≤ n) (hξ : 0 ≤ ξ)
    (hh₁ : 0 ≤ h₁) (hh : h₁ ≤ h₂) :
    unitFirstIntegralContractionGapPolynomial n ξ h₁ ≤
      unitFirstIntegralContractionGapPolynomial n ξ h₂ := by
  let m := n - 2
  have hm : 0 ≤ m := by dsimp [m]; linarith
  have hh₂ : 0 ≤ h₂ := hh₁.trans hh
  have hbracket : 0 ≤
      4 * (m + 1) * (h₂ + h₁) +
        4 * m ^ 2 * ξ + 4 * m ^ 2 + 4 * m := by positivity
  have hprod : 0 ≤ m * (h₂ - h₁) *
      (4 * (m + 1) * (h₂ + h₁) +
        4 * m ^ 2 * ξ + 4 * m ^ 2 + 4 * m) := by positivity
  unfold unitFirstIntegralContractionGapPolynomial
  dsimp only [m]
  nlinarith

/-- Exact fields written for each audit record: `sqrt_r_upper`, `a_upper`,
`contraction_numerator_lower`, and `contraction` become respectively the
last four numerical fields below. -/
structure RationalizedInvariantContractionCell where
  xiLower : ℝ
  xiUpper : ℝ
  hLower : ℝ
  hUpper : ℝ
  sqrtRadicandUpper : ℝ
  radicandDhUpper : ℝ
  contractionNumeratorLower : ℝ
  lambda : ℝ

namespace RationalizedInvariantContractionCell

/-- Endpoint-only validity predicate matching the exact-Fraction decisions
of `audit_invariant_shadowing_tube.py`. -/
def Valid (n : ℝ) (c : RationalizedInvariantContractionCell) : Prop :=
  3 ≤ n ∧
  0 ≤ c.xiLower ∧ c.xiLower < c.xiUpper ∧
  0 < c.hLower ∧ c.hLower ≤ c.hUpper ∧
  0 < c.sqrtRadicandUpper ∧ 0 < c.radicandDhUpper ∧
  0 < c.contractionNumeratorLower ∧ 0 < c.lambda ∧
  unitFirstIntegralRadicand n c.xiUpper c.hUpper ≤
    c.sqrtRadicandUpper ^ 2 ∧
  unitFirstIntegralRadicandDh n c.xiUpper c.hUpper ≤
    c.radicandDhUpper ∧
  c.contractionNumeratorLower ≤
    unitFirstIntegralContractionGapPolynomial n c.xiLower c.hLower ∧
  c.lambda *
      (2 * c.sqrtRadicandUpper *
        (c.radicandDhUpper + 2 * c.sqrtRadicandUpper) * c.xiUpper) ≤
    c.contractionNumeratorLower

theorem radicandDh_pos
    {n ξ h : ℝ} (hn : 3 ≤ n) (hξ : 0 ≤ ξ) (hh : 0 < h) :
    0 < unitFirstIntegralRadicandDh n ξ h := by
  have hm : 0 < n - 2 := by linarith
  have hn1 : 0 < n - 1 := by linarith
  have hsum : 0 < 2 * h + (n - 2) := by linarith
  unfold unitFirstIntegralRadicandDh
  have hfirst : 0 ≤ (n - 2) ^ 2 * ξ := mul_nonneg (sq_nonneg _) hξ
  have hsecond : 0 < (n - 1) * (2 * h + (n - 2)) :=
    mul_pos hn1 hsum
  linarith

/-- This theorem consumes exactly one rationalized JSON cell.  The only
extra hypothesis `0 < ξ` reflects the removable tip endpoint: the branch
formula contains division by `ξ`. -/
theorem Valid.strongContraction
    {n : ℝ} {c : RationalizedInvariantContractionCell} (hc : c.Valid n)
    {ξ : ℝ} (hξCell : ξ ∈ Icc c.xiLower c.xiUpper) (hξ : 0 < ξ) :
    ∀ h₁ ∈ Icc c.hLower c.hUpper,
      ∀ h₂ ∈ Icc c.hLower c.hUpper,
      (h₁ - h₂) *
          (unitFirstIntegralSlope n ξ h₁ -
            unitFirstIntegralSlope n ξ h₂) ≤
        -c.lambda * (h₁ - h₂) ^ 2 := by
  rcases hc with ⟨hn, hxiLower, hxiBounds, hhLower, hhBounds, hsqrtUpper,
    hDhUpperPos, hgapLowerPos, hlambda, hRadEndpoint, hDhEndpoint,
    hgapEndpoint, hcertificate⟩
  have hxiUpperPos : 0 < c.xiUpper := hξ.trans_le hξCell.2
  have hR : ∀ h ∈ Icc c.hLower c.hUpper,
      0 < unitFirstIntegralRadicand n ξ h := by
    intro h hh
    exact InvariantContractionCell.radicand_pos hn hξ
      (hhLower.trans_le hh.1)
  have hRadUpper : ∀ h ∈ Icc c.hLower c.hUpper,
      unitFirstIntegralRadicand n ξ h ≤ c.sqrtRadicandUpper ^ 2 := by
    intro h hh
    calc
      unitFirstIntegralRadicand n ξ h ≤
          unitFirstIntegralRadicand n c.xiUpper h :=
        InvariantContractionCell.radicand_mono_xi hξCell.2
          (hhLower.trans_le hh.1).le
      _ ≤ unitFirstIntegralRadicand n c.xiUpper c.hUpper :=
        InvariantContractionCell.radicand_mono_h hn hxiUpperPos
          (hhLower.trans_le hh.1) hh.2
      _ ≤ c.sqrtRadicandUpper ^ 2 := hRadEndpoint
  have hDhPos : ∀ h ∈ Icc c.hLower c.hUpper,
      0 < unitFirstIntegralRadicandDh n ξ h := by
    intro h hh
    exact radicandDh_pos hn hξ.le (hhLower.trans_le hh.1)
  have hDhUpper : ∀ h ∈ Icc c.hLower c.hUpper,
      unitFirstIntegralRadicandDh n ξ h ≤ c.radicandDhUpper := by
    intro h hh
    exact (InvariantContractionCell.radicandDh_mono hn hξCell.2 hh.2).trans
      hDhEndpoint
  have hgapLower : ∀ h ∈ Icc c.hLower c.hUpper,
      c.contractionNumeratorLower ≤
        unitFirstIntegralRadicandDh n ξ h ^ 2 -
          4 * unitFirstIntegralRadicand n ξ h := by
    intro h hh
    calc
      c.contractionNumeratorLower ≤
          unitFirstIntegralContractionGapPolynomial n c.xiLower c.hLower :=
        hgapEndpoint
      _ ≤ unitFirstIntegralContractionGapPolynomial n ξ c.hLower :=
        unitFirstIntegralContractionGapPolynomial_mono_xi hn hxiLower
          hξCell.1 hhLower.le
      _ ≤ unitFirstIntegralContractionGapPolynomial n ξ h :=
        unitFirstIntegralContractionGapPolynomial_mono_h hn hξ.le
          hhLower.le hh.1
      _ = unitFirstIntegralRadicandDh n ξ h ^ 2 -
          4 * unitFirstIntegralRadicand n ξ h :=
        unitFirstIntegralContractionGapPolynomial_eq n ξ h
  exact unitFirstIntegralSlope_strong_contraction_of_rationalized_bounds
    hξ hξCell.2 hlambda.le hsqrtUpper hR hRadUpper hDhPos hDhUpper
      hgapLower hcertificate

/-- Time-dependent wrapper for the Grönwall premise.  At `ξ=0` the exact
and approximate tip heights must coincide; for every positive point the
rationalized cell theorem applies. -/
theorem Valid.trajectoryStrongContraction
    {n : ℝ} {c : RationalizedInvariantContractionCell} (hc : c.Valid n)
    {s : Set ℝ} {ξ exactHeight approxHeight : ℝ → ℝ}
    (hξCell : ∀ t ∈ s, ξ t ∈ Icc c.xiLower c.xiUpper)
    (hexact : ∀ t ∈ s, exactHeight t ∈ Icc c.hLower c.hUpper)
    (happrox : ∀ t ∈ s, approxHeight t ∈ Icc c.hLower c.hUpper)
    (htip : ∀ t ∈ s, ξ t = 0 → exactHeight t = approxHeight t) :
    ∀ t ∈ s,
      (exactHeight t - approxHeight t) *
          (unitFirstIntegralSlope n (ξ t) (exactHeight t) -
            unitFirstIntegralSlope n (ξ t) (approxHeight t)) ≤
        -c.lambda * (exactHeight t - approxHeight t) ^ 2 := by
  intro t ht
  by_cases hzero : ξ t = 0
  · rw [htip t ht hzero]
    simp
  · have hnonneg : 0 ≤ ξ t :=
      hc.2.1.trans (hξCell t ht).1
    have hpos : 0 < ξ t := lt_of_le_of_ne hnonneg (Ne.symm hzero)
    exact hc.strongContraction (hξCell t ht) hpos
      (exactHeight t) (hexact t ht) (approxHeight t) (happrox t ht)

/-- Small first-cell-shaped certificate (`xiLower = 0`) proving that the
JSON-compatible schema reduces to exact rational arithmetic. -/
noncomputable def rationalizedSchemaExample :
    RationalizedInvariantContractionCell where
  xiLower := 0
  xiUpper := 1 / 10
  hLower := 1
  hUpper := 11 / 10
  sqrtRadicandUpper := 11 / 5
  radicandDhUpper := 13 / 2
  contractionNumeratorLower := 20
  lambda := 4

theorem rationalizedSchemaExample_valid :
    rationalizedSchemaExample.Valid 3 := by
  norm_num [rationalizedSchemaExample, Valid,
    unitFirstIntegralRadicand, unitFirstIntegralRadicandDh,
    unitFirstIntegralContractionGapPolynomial]

end RationalizedInvariantContractionCell

end BryantVerification
