import BryantVerification.DyadicExprEval
import BryantVerification.BryantFirstIntegral

/-!
# Dyadic chart programs and their exact semantics

The three spline-chart observable programs, rebuilt over `DExpr` with dyadic
payload constants, so that the per-cell certificates reduce entirely in
fixed-point integer arithmetic.  The programs mirror, node for node, the
expression trees validated by the exact-rational preflight
(`scripts/preflight_scalar_1d_certificates.py`), which fits all 1 281 tube
cells in this form.

The semantic theorems reprove, for the dyadic programs, the same generic
facts already established for the `ℚ`-expression programs: the
`invariantError` observable evaluates to `bryantFirstIntegral - 1` at the
program's own height and slope, and the `hXi` observable is the formal
coordinate derivative of the height (with the `-z²` factor in the reciprocal
tail chart).  The spline jets stay opaque in the invariant identities, so
every statement holds for every payload and cell.
-/

namespace BryantVerification.MPFIKernel.DyadicCentered

open DExpr

/-! ## Program building blocks -/

/-- Dyadic payload of one atlas slice: knots and cubic-in-`n` coefficient
words as mantissa/exponent pairs. -/
structure DyadicPayload where
  nKnot : Nat → Int × Nat
  tipKnot : Nat → Int × Nat
  tailKnot : Nat → Int × Nat
  tipCoefficient : Nat → Nat → Nat → Nat → Int × Nat
  tailCoefficient : Nat → Nat → Nat → Nat → Int × Nat

def constOf (value : Int × Nat) : DExpr := .const value.1 value.2
def intC (value : Int) : DExpr := .const value 0
def dSub (left right : DExpr) : DExpr := .add left (.neg right)
def dDiv (left right : DExpr) : DExpr := .mul left (.inv right)
def dSqr (term : DExpr) : DExpr := .mul term term
def dScaleInt (value : Int) (term : DExpr) : DExpr := .mul (intC value) term

def dCubicCoefficient (payload : DyadicPayload) (tail : Bool)
    (nCell power coordCell : Nat) : DExpr :=
  let coefficient := if tail then payload.tailCoefficient
    else payload.tipCoefficient
  let dn := dSub .n (constOf (payload.nKnot nCell))
  .add (.mul (.add (.mul (.add (.mul
    (constOf (coefficient 0 nCell power coordCell)) dn)
    (constOf (coefficient 1 nCell power coordCell))) dn)
    (constOf (coefficient 2 nCell power coordCell))) dn)
    (constOf (coefficient 3 nCell power coordCell))

structure DJet2 where
  value : DExpr
  first : DExpr

def dSplineJet (payload : DyadicPayload) (tail : Bool)
    (nCell coordCell : Nat) (coordExpr : DExpr) : DJet2 :=
  let knot := if tail then payload.tailKnot coordCell
    else payload.tipKnot coordCell
  let delta := dSub coordExpr (constOf knot)
  let coefficient := fun power =>
    dCubicCoefficient payload tail nCell power coordCell
  { value := .add (.mul (.add (.mul (.add (.mul (.add (.mul (.add (.mul
      (coefficient 0) delta) (coefficient 1)) delta)
      (coefficient 2)) delta) (coefficient 3)) delta)
      (coefficient 4)) delta) (coefficient 5)
    first := .add (.mul (.add (.mul (.add (.mul (.add (.mul
      (dScaleInt 5 (coefficient 0)) delta)
      (dScaleInt 4 (coefficient 1))) delta)
      (dScaleInt 3 (coefficient 2))) delta)
      (dScaleInt 2 (coefficient 3))) delta) (coefficient 4) }

def dSigma : DExpr :=
  dDiv (.neg (dSqr (dSub .n (intC 2)))) (.mul .n (dSub .n (intC 1)))

def dB1 : DExpr := dDiv (dSub (intC 5) .n) (dSub .n (intC 2))

/-- The three certified observables of one cell. -/
structure DObservables where
  h : DExpr
  hXi : DExpr
  invariantError : DExpr

/-! ## The three chart programs -/

def dTipObservables (payload : DyadicPayload) (nCell xCell : Nat) :
    DObservables :=
  let jet := dSplineJet payload false nCell xCell .coordinate
  let x : DExpr := .coordinate
  let x2 := dSqr x
  let h := .add (.add (intC 1) (.mul dSigma x)) (.mul x2 jet.value)
  let hp := .add dSigma
    (.add (dScaleInt 2 (.mul x jet.value)) (.mul x2 jet.first))
  let m := dSub .n (intC 2)
  let m2 := dSqr m
  let u := dSub (.neg dSigma) (.mul x jet.value)
  let kRad := dDiv (.neg hp) m2
  let kOrb := dDiv u m2
  let scalar := .add (dScaleInt 2 (.mul (dSub .n (intC 1)) kRad))
    (.mul (.mul (dSub .n (intC 1)) m) kOrb)
  let phi := dDiv (.mul x (dSqr (dSub (.mul m u) hp))) (.mul m2 h)
  { h := h, hXi := hp, invariantError := dSub (.add scalar phi) (intC 1) }

def dTailObservables (payload : DyadicPayload) (nCell zCell : Nat) :
    DObservables :=
  let jet := dSplineJet payload true nCell zCell .coordinate
  let z : DExpr := .coordinate
  let z2 := dSqr z
  let auxH := .add (.add (intC 1) (.mul dB1 z)) (.mul z2 jet.value)
  let auxHz := .add dB1
    (.add (dScaleInt 2 (.mul z jet.value)) (.mul z2 jet.first))
  let h := .mul z auxH
  let hp := .neg (.mul z2 (.add auxH (.mul z auxHz)))
  let m := dSub .n (intC 2)
  let m2 := dSqr m
  let kRad := dDiv (.neg hp) m2
  let u := dSub z (.mul z2 auxH)
  let kOrb := dDiv u m2
  let scalar := .add (dScaleInt 2 (.mul (dSub .n (intC 1)) kRad))
    (.mul (.mul (dSub .n (intC 1)) m) kOrb)
  let inside := .add m
    (.mul z (.add (.mul (dSub (intC 1) m) auxH) (.mul z auxHz)))
  let phi := dDiv (dSqr inside) (.mul m2 auxH)
  { h := h, hXi := hp, invariantError := dSub (.add scalar phi) (intC 1) }

def dBlendObservables (payload : DyadicPayload)
    (nCell xCell zCell : Nat) : DObservables :=
  let x : DExpr := .coordinate
  let x2 := dSqr x
  let tipJet := dSplineJet payload false nCell xCell x
  let ht := .add (.add (intC 1) (.mul dSigma x)) (.mul x2 tipJet.value)
  let pt := .add dSigma
    (.add (dScaleInt 2 (.mul x tipJet.value)) (.mul x2 tipJet.first))
  let z := dDiv (intC 1) x
  let z2 := dSqr z
  let tailJet := dSplineJet payload true nCell zCell z
  let auxH := .add (.add (intC 1) (.mul dB1 z)) (.mul z2 tailJet.value)
  let auxHz := .add dB1
    (.add (dScaleInt 2 (.mul z tailJet.value)) (.mul z2 tailJet.first))
  let hh := .mul z auxH
  let ph := .neg (.mul z2 (.add auxH (.mul z auxHz)))
  let s := .mul (dSub x (intC 8)) (.const 1 2)
  let s2 := dSqr s
  let w := .mul (.mul s2 s)
    (.add (intC 10) (.add (dScaleInt (-15) s) (dScaleInt 6 s2)))
  let sm1 := dSub s (intC 1)
  let w1 := .mul (.const 15 1) (.mul s2 (dSqr sm1))
  let oneMinusW := dSub (intC 1) w
  let h := .add (.mul oneMinusW ht) (.mul w hh)
  let hp := .add (.add (.mul oneMinusW pt) (.mul w ph))
    (.mul w1 (dSub hh ht))
  let m := dSub .n (intC 2)
  let m2 := dSqr m
  let kRad := dDiv (.neg hp) m2
  let u := dDiv (dSub (intC 1) h) x
  let kOrb := dDiv u m2
  let scalar := .add (dScaleInt 2 (.mul (dSub .n (intC 1)) kRad))
    (.mul (.mul (dSub .n (intC 1)) m) kOrb)
  let phi := dDiv (.mul x (dSqr (dSub (.mul m u) hp))) (.mul m2 h)
  { h := h, hXi := hp, invariantError := dSub (.add scalar phi) (intC 1) }

/-! ## The invariant observable is exactly `I - 1` -/

/-- Variable-level schema of the tip/blend invariant formula.  The chart
lemmas below instantiate `h`, `p`, `u` with their program subtree
evaluations, so no field normalization ever touches a large tree. -/
theorem invariant_schema_u {n x h p u : ℝ}
    (hn2 : n ≠ 2) (hx : x ≠ 0) (hh : h ≠ 0) (hu : x * u = 1 - h) :
    2 * ((n - 1) * (-p / ((n - 2) * (n - 2)))) +
        (n - 1) * (n - 2) * (u / ((n - 2) * (n - 2))) +
        x * (((n - 2) * u - p) * ((n - 2) * u - p)) /
          ((n - 2) * (n - 2) * h) - 1 =
      bryantFirstIntegral n x h p - 1 := by
  have hm : n - 2 ≠ 0 := sub_ne_zero.mpr hn2
  have hu' : u = (1 - h) / x := by
    rw [eq_div_iff hx]
    linear_combination hu
  subst hu'
  unfold bryantFirstIntegral
  field_simp

/-- Variable-level schema of the reciprocal tail invariant formula, stated
at the physical point `ξ = z⁻¹`. -/
theorem invariant_schema_tail {n z H Hz : ℝ}
    (hn2 : n ≠ 2) (hz : z ≠ 0) (hH : H ≠ 0) :
    2 * ((n - 1) * (-(-((z * z) * (H + z * Hz))) / ((n - 2) * (n - 2)))) +
        (n - 1) * (n - 2) * ((z - (z * z) * H) / ((n - 2) * (n - 2))) +
        (((n - 2) + z * ((1 - (n - 2)) * H + z * Hz)) *
            ((n - 2) + z * ((1 - (n - 2)) * H + z * Hz))) /
          ((n - 2) * (n - 2) * H) - 1 =
      bryantFirstIntegral n z⁻¹ (z * H) (-((z * z) * (H + z * Hz))) - 1 := by
  have hm : n - 2 ≠ 0 := sub_ne_zero.mpr hn2
  have hzinv : z⁻¹ ≠ 0 := inv_ne_zero hz
  unfold bryantFirstIntegral
  field_simp
  ring

set_option maxRecDepth 100000 in
set_option maxHeartbeats 1000000 in
theorem dTipObservables_invariantError_eval
    (payload : DyadicPayload) (nCell xCell : Nat) {n x : ℝ}
    (hn2 : n ≠ 2) (hx : x ≠ 0)
    (hh : (dTipObservables payload nCell xCell).h.eval n x ≠ 0) :
    (dTipObservables payload nCell xCell).invariantError.eval n x =
      bryantFirstIntegral n x
        ((dTipObservables payload nCell xCell).h.eval n x)
        ((dTipObservables payload nCell xCell).hXi.eval n x) - 1 := by
  simp only [dTipObservables, dSub, dDiv, dSqr, dScaleInt, intC,
    DExpr.eval, dyadicReal, pow_zero, div_one] at hh ⊢
  push_cast at hh ⊢
  exact invariant_schema_u hn2 hx hh (by ring)

set_option maxRecDepth 100000 in
set_option maxHeartbeats 1000000 in
theorem dTailObservables_invariantError_eval
    (payload : DyadicPayload) (nCell zCell : Nat) {n z : ℝ}
    (hn2 : n ≠ 2) (hz : z ≠ 0)
    (hh : (dTailObservables payload nCell zCell).h.eval n z ≠ 0) :
    (dTailObservables payload nCell zCell).invariantError.eval n z =
      bryantFirstIntegral n z⁻¹
        ((dTailObservables payload nCell zCell).h.eval n z)
        ((dTailObservables payload nCell zCell).hXi.eval n z) - 1 := by
  simp only [dTailObservables, dSub, dDiv, dSqr, dScaleInt, intC,
    DExpr.eval, dyadicReal, pow_zero, div_one] at hh ⊢
  push_cast at hh ⊢
  exact invariant_schema_tail hn2 hz (mul_ne_zero_iff.mp hh).2

set_option maxRecDepth 400000 in
set_option maxHeartbeats 2000000 in
theorem dBlendObservables_invariantError_eval
    (payload : DyadicPayload) (nCell xCell zCell : Nat) {n x : ℝ}
    (hn2 : n ≠ 2) (hx : x ≠ 0)
    (hh : (dBlendObservables payload nCell xCell zCell).h.eval n x ≠ 0) :
    (dBlendObservables payload nCell xCell zCell).invariantError.eval n x =
      bryantFirstIntegral n x
        ((dBlendObservables payload nCell xCell zCell).h.eval n x)
        ((dBlendObservables payload nCell xCell zCell).hXi.eval n x) - 1 := by
  simp only [dBlendObservables, dSub, dDiv, dSqr, dScaleInt, intC,
    DExpr.eval, dyadicReal, pow_zero, div_one] at hh ⊢
  push_cast at hh ⊢
  exact invariant_schema_u hn2 hx hh (by field_simp; ring)

/-! ## The slope observable is the formal derivative of the height -/

set_option maxRecDepth 100000 in
set_option maxHeartbeats 2000000 in
theorem dTipObservables_dCoord_h_eval
    (payload : DyadicPayload) (nCell xCell : Nat) (n x : ℝ) :
    ((dTipObservables payload nCell xCell).h.dCoord).eval n x =
      (dTipObservables payload nCell xCell).hXi.eval n x := by
  simp only [dTipObservables, dSplineJet, dCubicCoefficient, dSigma,
    constOf, dSub, dDiv, dSqr, dScaleInt, intC, DExpr.dCoord, DExpr.eval,
    dyadicReal]
  push_cast
  ring

set_option maxRecDepth 100000 in
set_option maxHeartbeats 2000000 in
theorem dTailObservables_dCoord_h_eval
    (payload : DyadicPayload) (nCell zCell : Nat) (n z : ℝ) :
    (dTailObservables payload nCell zCell).hXi.eval n z =
      -(z * z) *
        ((dTailObservables payload nCell zCell).h.dCoord).eval n z := by
  simp only [dTailObservables, dSplineJet, dCubicCoefficient, dB1,
    constOf, dSub, dDiv, dSqr, dScaleInt, intC, DExpr.dCoord, DExpr.eval,
    dyadicReal]
  push_cast
  ring

set_option maxRecDepth 400000 in
set_option maxHeartbeats 4000000 in
theorem dBlendObservables_dCoord_h_eval
    (payload : DyadicPayload) (nCell xCell zCell : Nat) (n x : ℝ) :
    ((dBlendObservables payload nCell xCell zCell).h.dCoord).eval n x =
      (dBlendObservables payload nCell xCell zCell).hXi.eval n x := by
  simp only [dBlendObservables, dSplineJet, dCubicCoefficient, dSigma,
    dB1, constOf, dSub, dDiv, dSqr, dScaleInt, intC, DExpr.dCoord,
    DExpr.eval, dyadicReal]
  push_cast
  ring

end BryantVerification.MPFIKernel.DyadicCentered
