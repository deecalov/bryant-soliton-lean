import BryantVerification.MPFIEvaluatorChunkCore
import BryantVerification.MPFIRowFormat

/-!
# Exact semantics of the frozen binary64 spline evaluator

This module supplies the proof-producing layer below `RowsSound`:

* stored C++ midpoints have explicit nearest/even binary64 semantics;
* spline cells use deterministic half-open ownership rather than an
  ambiguous value at a knot;
* a small expression language has an exact rational interval interpreter,
  with a theorem connecting successful interval evaluation to real-valued
  evaluation;
* the three C++ spline-chart formulas are compiled into that language.

The full MPFI centered Taylor evaluator is intentionally not postulated here.
Its row certificate can be discharged by a generated checker once the
Hessian/Taylor enclosure algorithm is mirrored in this language.
-/

namespace BryantVerification.MPFIKernel.MPFIEvaluator

open MPFIRowFormat

/-! ## Stored binary64 midpoint semantics -/

/-- Exact rational decoding of every finite binary64 value, including atlas
coefficients whose magnitude exceeds the nonnegative-precision range used by
`MPFIRowFormat.binary64Rat`. -/
abbrev binary64RatFull (bits : Nat) : ℚ :=
  let sign : Nat := bits / 2 ^ 63
  let exponentBits : Nat := (bits / 2 ^ 52) % 2 ^ 11
  let fraction : Nat := bits % 2 ^ 52
  let significand := if exponentBits = 0 then fraction else 2 ^ 52 + fraction
  let signedSignificand : Int :=
    if sign = 0 then significand else -(significand : Int)
  if exponentBits = 0 then
    (signedSignificand : ℚ) / (2 : ℚ) ^ 1074
  else if exponentBits ≤ 1075 then
    (signedSignificand : ℚ) / (2 : ℚ) ^ (1075 - exponentBits)
  else
    (signedSignificand : ℚ) * (2 : ℚ) ^ (exponentBits - 1075)

private theorem scaled_eq_scaled_up (mantissa : Int) {left right : Nat}
    (h : left ≤ right) :
    (mantissa : ℚ) / (2 : ℚ) ^ left =
      (mantissa * (2 : Int) ^ (right - left) : Int) /
        (2 : ℚ) ^ right := by
  apply (div_eq_div_iff (by positivity) (by positivity)).2
  norm_cast
  push_cast
  calc
    mantissa * (2 : Int) ^ right =
        mantissa * (2 : Int) ^ ((right - left) + left) := by
          rw [Nat.sub_add_cancel h]
    _ = mantissa * (2 : Int) ^ (right - left) * (2 : Int) ^ left := by
      rw [pow_add]
      ring

theorem scaledAdd_toRat (left right : ScaledDyadic) :
    (scaledAdd left right).toRat = left.toRat + right.toRat := by
  unfold scaledAdd
  split
  · rename_i hzero
    simp [hzero, ScaledDyadic.toRat]
  · rename_i hleft
    split
    · rename_i hzero
      simp [hzero, ScaledDyadic.toRat]
    · rename_i hright
      split
      · rename_i hprec
        change
          ((left.mantissa * (2 : Int) ^
              (right.precision - left.precision) + right.mantissa : Int) : ℚ) /
                (2 : ℚ) ^ right.precision =
            (left.mantissa : ℚ) / (2 : ℚ) ^ left.precision +
              (right.mantissa : ℚ) / (2 : ℚ) ^ right.precision
        rw [scaled_eq_scaled_up left.mantissa hprec]
        push_cast
        ring
      · rename_i hprec
        have hprec' : right.precision ≤ left.precision := Nat.le_of_not_ge hprec
        change
          ((left.mantissa + right.mantissa * (2 : Int) ^
              (left.precision - right.precision) : Int) : ℚ) /
                (2 : ℚ) ^ left.precision =
            (left.mantissa : ℚ) / (2 : ℚ) ^ left.precision +
              (right.mantissa : ℚ) / (2 : ℚ) ^ right.precision
        rw [scaled_eq_scaled_up right.mantissa hprec']
        push_cast
        ring

/-- Exact rational average of the two source endpoints. -/
def CertifiedMidpoint.exactAverage (midpoint : CertifiedMidpoint) : ℚ :=
  (binary64Rat midpoint.lowerBits + binary64Rat midpoint.upperBits) / 2

/-- The actual binary64 center used by C++, interpreted as an exact rational. -/
def CertifiedMidpoint.storedValue (midpoint : CertifiedMidpoint) : ℚ :=
  binary64Rat midpoint.midpointBits

/-- The stored center lies in the exact nearest-neighbour Voronoi cell of the
endpoint average.  Equality at either face is separately resolved by the
even-LSB clause retained in `nearestEven`. -/
theorem CertifiedMidpoint.voronoi_bounds (midpoint : CertifiedMidpoint) :
    (binary64Rat (midpoint.midpointBits - 1) + midpoint.storedValue) / 2 ≤
        midpoint.exactAverage ∧
      midpoint.exactAverage ≤
        (midpoint.storedValue +
          binary64Rat (midpoint.midpointBits + 1)) / 2 := by
  have hv : midpointVoronoiB midpoint.lowerBits midpoint.upperBits
      midpoint.midpointBits = true :=
    ((Bool.and_eq_true _ _).mp midpoint.nearestEven).2
  simp only [midpointVoronoiB, Bool.and_eq_true] at hv
  have hl := (ScaledDyadic.ble_eq_true_iff _ _).mp hv.1.1
  have hu := (ScaledDyadic.ble_eq_true_iff _ _).mp hv.1.2
  rw [scaledAdd_toRat, scaledAdd_toRat] at hl hu
  constructor <;>
    dsimp [CertifiedMidpoint.exactAverage,
      CertifiedMidpoint.storedValue, binary64Rat] <;> linarith

/-- The key semantic distinction: the midpoint rounding error is an explicit
exact rational, and is not definitionally collapsed to zero. -/
def CertifiedMidpoint.roundingError (midpoint : CertifiedMidpoint) : ℚ :=
  midpoint.storedValue - midpoint.exactAverage

/-! ## Deterministic spline-cell ownership -/

/-- A nonterminal spline cell owns its left endpoint but not its right
endpoint.  Only the final cell owns the final knot. -/
def HalfOpenCellOwns (lower upper : ℝ) (isLast : Bool) (x : ℝ) : Prop :=
  lower ≤ x ∧ (x < upper ∨ (isLast = true ∧ x = upper))

theorem halfOpenCellOwns_lower {lower upper : ℝ} (h : lower < upper) :
    HalfOpenCellOwns lower upper false lower := by
  exact ⟨le_rfl, Or.inl h⟩

theorem not_halfOpenCellOwns_upper_nonlast {lower upper : ℝ} :
    ¬ HalfOpenCellOwns lower upper false upper := by
  simp [HalfOpenCellOwns]

theorem halfOpenCellOwns_upper_last {lower upper : ℝ} (h : lower ≤ upper) :
    HalfOpenCellOwns lower upper true upper := by
  exact ⟨h, Or.inr ⟨rfl, rfl⟩⟩

/-- At a common knot, ownership is assigned to the cell on the right. -/
theorem adjacent_knot_owned_on_right {left knot right : ℝ}
    (_hleft : left < knot) (hright : knot < right) :
    ¬ HalfOpenCellOwns left knot false knot ∧
      HalfOpenCellOwns knot right false knot := by
  exact ⟨not_halfOpenCellOwns_upper_nonlast,
    halfOpenCellOwns_lower hright⟩

/-! ## Exact rational interval expression evaluator -/

namespace ExactInterval

def add (left right : RatInterval) : RatInterval :=
  ⟨left.lower + right.lower, left.upper + right.upper⟩

def neg (interval : RatInterval) : RatInterval :=
  ⟨-interval.upper, -interval.lower⟩

def mul (left right : RatInterval) : RatInterval :=
  ⟨min (min (left.lower * right.lower) (left.lower * right.upper))
      (min (left.upper * right.lower) (left.upper * right.upper)),
    max (max (left.lower * right.lower) (left.lower * right.upper))
      (max (left.upper * right.lower) (left.upper * right.upper))⟩

def inv? (interval : RatInterval) : Option RatInterval :=
  if interval.upper < 0 then
    some ⟨1 / interval.upper, 1 / interval.lower⟩
  else if 0 < interval.lower then
    some ⟨1 / interval.upper, 1 / interval.lower⟩
  else
    none

theorem add_contains {left right : RatInterval} {x y : ℝ}
    (hx : left.Contains x) (hy : right.Contains y) :
    (add left right).Contains (x + y) := by
  rcases hx with ⟨hxLower, hxUpper⟩
  rcases hy with ⟨hyLower, hyUpper⟩
  constructor <;> norm_num [add] at * <;> linarith

theorem neg_contains {interval : RatInterval} {x : ℝ}
    (hx : interval.Contains x) : (neg interval).Contains (-x) := by
  rcases hx with ⟨hxLower, hxUpper⟩
  constructor <;> norm_num [neg] at * <;> linarith

private theorem mul_mem_bounds {a b c d x y : ℝ}
    (hxa : a ≤ x) (hxb : x ≤ b) (hyc : c ≤ y) (hyd : y ≤ d) :
    min (min (a * c) (a * d)) (min (b * c) (b * d)) ≤ x * y ∧
      x * y ≤ max (max (a * c) (a * d)) (max (b * c) (b * d)) := by
  let lo := min (min (a * c) (a * d)) (min (b * c) (b * d))
  let hi := max (max (a * c) (a * d)) (max (b * c) (b * d))
  have hlo_ac : lo ≤ a * c :=
    le_trans (min_le_left _ _) (min_le_left _ _)
  have hlo_ad : lo ≤ a * d :=
    le_trans (min_le_left _ _) (min_le_right _ _)
  have hlo_bc : lo ≤ b * c :=
    le_trans (min_le_right _ _) (min_le_left _ _)
  have hlo_bd : lo ≤ b * d :=
    le_trans (min_le_right _ _) (min_le_right _ _)
  have hac_hi : a * c ≤ hi :=
    le_trans (le_max_left _ _) (le_max_left _ _)
  have had_hi : a * d ≤ hi :=
    le_trans (le_max_right _ _) (le_max_left _ _)
  have hbc_hi : b * c ≤ hi :=
    le_trans (le_max_left _ _) (le_max_right _ _)
  have hbd_hi : b * d ≤ hi :=
    le_trans (le_max_right _ _) (le_max_right _ _)
  constructor
  · rcases le_total 0 y with hy | hy
    · rcases le_total 0 a with ha | ha
      · exact hlo_ac.trans <|
          (mul_le_mul_of_nonneg_left hyc ha).trans
            (mul_le_mul_of_nonneg_right hxa hy)
      · exact hlo_ad.trans <|
          (mul_le_mul_of_nonpos_left hyd ha).trans
            (mul_le_mul_of_nonneg_right hxa hy)
    · rcases le_total 0 b with hb | hb
      · exact hlo_bc.trans <|
          (mul_le_mul_of_nonneg_left hyc hb).trans
            (mul_le_mul_of_nonpos_right hxb hy)
      · exact hlo_bd.trans <|
          (mul_le_mul_of_nonpos_left hyd hb).trans
            (mul_le_mul_of_nonpos_right hxb hy)
  · rcases le_total 0 y with hy | hy
    · rcases le_total 0 b with hb | hb
      · exact ((mul_le_mul_of_nonneg_right hxb hy).trans
          (mul_le_mul_of_nonneg_left hyd hb)).trans hbd_hi
      · exact ((mul_le_mul_of_nonneg_right hxb hy).trans
          (mul_le_mul_of_nonpos_left hyc hb)).trans hbc_hi
    · rcases le_total 0 a with ha | ha
      · exact ((mul_le_mul_of_nonpos_right hxa hy).trans
          (mul_le_mul_of_nonneg_left hyd ha)).trans had_hi
      · exact ((mul_le_mul_of_nonpos_right hxa hy).trans
          (mul_le_mul_of_nonpos_left hyc ha)).trans hac_hi

theorem mul_contains {left right : RatInterval} {x y : ℝ}
    (hx : left.Contains x) (hy : right.Contains y) :
    (mul left right).Contains (x * y) := by
  rcases hx with ⟨hxLower, hxUpper⟩
  rcases hy with ⟨hyLower, hyUpper⟩
  unfold RatInterval.Contains mul
  simpa only [Rat.cast_min, Rat.cast_max, Rat.cast_mul] using
    (mul_mem_bounds hxLower hxUpper hyLower hyUpper)

theorem inv_contains {interval result : RatInterval} {x : ℝ}
    (hresult : inv? interval = some result)
    (hx : interval.Contains x) : result.Contains (x⁻¹) := by
  rcases hx with ⟨hxLower, hxUpper⟩
  unfold inv? at hresult
  split at hresult
  · rename_i hnegative
    simp only [Option.some.injEq] at hresult
    subst result
    have hnegativeReal : (interval.upper : ℝ) < 0 := by exact_mod_cast hnegative
    have hxNegative : x < 0 := lt_of_le_of_lt hxUpper hnegativeReal
    constructor
    · simpa only [one_div, Rat.cast_inv] using
        one_div_le_one_div_of_neg_of_le hnegativeReal hxUpper
    · simpa only [one_div, Rat.cast_inv] using
        one_div_le_one_div_of_neg_of_le hxNegative hxLower
  · split at hresult
    · rename_i hpositive
      simp only [Option.some.injEq] at hresult
      subst result
      have hpositiveReal : (0 : ℝ) < interval.lower := by exact_mod_cast hpositive
      have hxPositive : 0 < x := lt_of_lt_of_le hpositiveReal hxLower
      constructor
      · simpa only [one_div, Rat.cast_inv] using
          one_div_le_one_div_of_le hxPositive hxUpper
      · simpa only [one_div, Rat.cast_inv] using
          one_div_le_one_div_of_le hpositiveReal hxLower
    · contradiction

end ExactInterval

/-- Arithmetic expressions used by the exact frozen-atlas evaluator. -/
inductive ExactExpr where
  | const (value : ℚ)
  | n
  | coordinate
  | add (left right : ExactExpr)
  | neg (term : ExactExpr)
  | mul (left right : ExactExpr)
  | inv (term : ExactExpr)
  deriving Repr

namespace ExactExpr

instance (n : Nat) : OfNat ExactExpr n := ⟨.const n⟩
instance : Neg ExactExpr := ⟨.neg⟩
instance : Add ExactExpr := ⟨.add⟩
instance : Sub ExactExpr := ⟨fun left right => left + -right⟩
instance : Mul ExactExpr := ⟨.mul⟩
instance : Inv ExactExpr := ⟨.inv⟩
instance : Div ExactExpr := ⟨fun left right => left * right⁻¹⟩

noncomputable def eval (n coordinate : ℝ) : ExactExpr → ℝ
  | .const value => value
  | .n => n
  | .coordinate => coordinate
  | .add left right => eval n coordinate left + eval n coordinate right
  | .neg term => -eval n coordinate term
  | .mul left right => eval n coordinate left * eval n coordinate right
  | .inv term => (eval n coordinate term)⁻¹

def intervalEval (nRange coordinateRange : RatInterval) :
    ExactExpr → Option RatInterval
  | .const value => some ⟨value, value⟩
  | .n => some nRange
  | .coordinate => some coordinateRange
  | .add left right => do
      let leftInterval ← intervalEval nRange coordinateRange left
      let rightInterval ← intervalEval nRange coordinateRange right
      pure (ExactInterval.add leftInterval rightInterval)
  | .neg term => do
      let interval ← intervalEval nRange coordinateRange term
      pure (ExactInterval.neg interval)
  | .mul left right => do
      let leftInterval ← intervalEval nRange coordinateRange left
      let rightInterval ← intervalEval nRange coordinateRange right
      pure (ExactInterval.mul leftInterval rightInterval)
  | .inv term => do
      let interval ← intervalEval nRange coordinateRange term
      ExactInterval.inv? interval

theorem intervalEval_sound (expression : ExactExpr)
    (nRange coordinateRange result : RatInterval) (n coordinate : ℝ)
    (hresult : intervalEval nRange coordinateRange expression = some result)
    (hn : nRange.Contains n) (hcoordinate : coordinateRange.Contains coordinate) :
    result.Contains (expression.eval n coordinate) := by
  induction expression generalizing result with
  | const value =>
      simp only [intervalEval, Option.some.injEq] at hresult
      subst result
      simp [eval, RatInterval.Contains]
  | n =>
      simp only [intervalEval, Option.some.injEq] at hresult
      subst result
      exact hn
  | coordinate =>
      simp only [intervalEval, Option.some.injEq] at hresult
      subst result
      exact hcoordinate
  | add left right ihLeft ihRight =>
      cases hleft : intervalEval nRange coordinateRange left with
      | none => simp [intervalEval, hleft] at hresult
      | some leftInterval =>
          cases hright : intervalEval nRange coordinateRange right with
          | none => simp [intervalEval, hleft, hright] at hresult
          | some rightInterval =>
              simp [intervalEval, hleft, hright] at hresult
              subst result
              exact ExactInterval.add_contains
                (ihLeft leftInterval hleft)
                (ihRight rightInterval hright)
  | neg term ih =>
      cases hterm : intervalEval nRange coordinateRange term with
      | none => simp [intervalEval, hterm] at hresult
      | some interval =>
          simp [intervalEval, hterm] at hresult
          subst result
          exact ExactInterval.neg_contains (ih interval hterm)
  | mul left right ihLeft ihRight =>
      cases hleft : intervalEval nRange coordinateRange left with
      | none => simp [intervalEval, hleft] at hresult
      | some leftInterval =>
          cases hright : intervalEval nRange coordinateRange right with
          | none => simp [intervalEval, hleft, hright] at hresult
          | some rightInterval =>
              simp [intervalEval, hleft, hright] at hresult
              subst result
              exact ExactInterval.mul_contains
                (ihLeft leftInterval hleft)
                (ihRight rightInterval hright)
  | inv term ih =>
      cases hterm : intervalEval nRange coordinateRange term with
      | none => simp [intervalEval, hterm] at hresult
      | some interval =>
          simp only [intervalEval, hterm] at hresult
          exact ExactInterval.inv_contains hresult
            (ih interval hterm)

end ExactExpr

/-! ## Exact transcription of the three spline programs -/

/-- Exact rational interpretation of every binary64 knot and coefficient.
The four coefficient axes are `(n-power, n-cell, polynomial-power,
coordinate-cell)`, exactly as in the C++ `CT`/`CQ` accessors. -/
structure ExactSplinePayload where
  nKnot : Nat → ℚ
  tipKnot : Nat → ℚ
  tailKnot : Nat → ℚ
  tipCoefficient : Nat → Nat → Nat → Nat → ℚ
  tailCoefficient : Nat → Nat → Nat → Nat → ℚ

/-- Typed cell address.  A blend cell deliberately carries both its direct
`x` cell and its reciprocal `z=1/x` cell. -/
inductive CellAddress where
  | tip (nCell : Fin nCellCount) (xCell : Fin tipCellCount)
  | blend (nCell : Fin nCellCount) (xCell : Fin tipCellCount)
      (zCell : Fin tailCellCount)
  | tail (nCell : Fin nCellCount) (zCell : Fin tailCellCount)
  deriving DecidableEq, Repr

/-- Turn checked raw indices into the typed address consumed by the exact
program. -/
def EvaluatorMetadata.address? (chart : Nat)
    (metadata : EvaluatorMetadata) : Option CellAddress :=
  if hn : metadata.nIndex < nCellCount then
    if chart = 0 then
      if hc : metadata.coordinateIndex < tipCellCount then
        some (.tip ⟨metadata.nIndex, hn⟩ ⟨metadata.coordinateIndex, hc⟩)
      else none
    else if chart = 1 then
      if hc : metadata.coordinateIndex < tipCellCount then
        match metadata.coordinateIndex2 with
        | some second =>
            if hs : second < tailCellCount then
              some (.blend ⟨metadata.nIndex, hn⟩
                ⟨metadata.coordinateIndex, hc⟩ ⟨second, hs⟩)
            else none
        | none => none
      else none
    else if chart = 2 then
      if hc : metadata.coordinateIndex < tailCellCount then
        some (.tail ⟨metadata.nIndex, hn⟩ ⟨metadata.coordinateIndex, hc⟩)
      else none
    else none
  else none

namespace ExactSplineProgram

open ExactExpr

abbrev C (value : ℚ) : ExactExpr := .const value
abbrev N : ExactExpr := .n
abbrev X : ExactExpr := .coordinate
abbrev sqr (value : ExactExpr) : ExactExpr := value * value
abbrev scale (factor : ℚ) (value : ExactExpr) : ExactExpr := C factor * value

def cubicCoefficient (payload : ExactSplinePayload) (tail : Bool)
    (nCell polynomialPower coordinateCell : Nat) : ExactExpr :=
  let dn := N - C (payload.nKnot nCell)
  let coefficient := if tail then payload.tailCoefficient
    else payload.tipCoefficient
  (((C (coefficient 0 nCell polynomialPower coordinateCell) * dn +
      C (coefficient 1 nCell polynomialPower coordinateCell)) * dn +
      C (coefficient 2 nCell polynomialPower coordinateCell)) * dn +
      C (coefficient 3 nCell polynomialPower coordinateCell))

structure Jet2 where
  value : ExactExpr
  first : ExactExpr
  second : ExactExpr

def quinticJet (coefficients : Fin 6 → ExactExpr)
    (delta : ExactExpr) : Jet2 where
  value :=
    ((((coefficients 0 * delta + coefficients 1) * delta +
      coefficients 2) * delta + coefficients 3) * delta +
      coefficients 4) * delta + coefficients 5
  first :=
    (((scale 5 (coefficients 0) * delta + scale 4 (coefficients 1)) * delta +
      scale 3 (coefficients 2)) * delta + scale 2 (coefficients 3)) * delta +
      coefficients 4
  second :=
    ((scale 20 (coefficients 0) * delta + scale 12 (coefficients 1)) * delta +
      scale 6 (coefficients 2)) * delta + scale 2 (coefficients 3)

def splineJet (payload : ExactSplinePayload) (tail : Bool)
    (nCell coordinateCell : Nat) (coordExpr : ExactExpr) : Jet2 :=
  let knot := if tail then payload.tailKnot coordinateCell
    else payload.tipKnot coordinateCell
  quinticJet
    (fun power => cubicCoefficient payload tail nCell power coordinateCell)
    (coordExpr - C knot)

structure StateJet where
  h : ExactExpr
  hXi : ExactExpr
  hXiXi : ExactExpr
  auxiliary : ExactExpr
  auxiliaryFirst : ExactExpr
  auxiliarySecond : ExactExpr

def sigma : ExactExpr :=
  -(sqr (N - C 2)) / (N * (N - C 1))

def b1 : ExactExpr := (C 5 - N) / (N - C 2)

def tipState (payload : ExactSplinePayload) (nCell xCell : Nat)
    (x : ExactExpr := X) : StateJet :=
  let jet := splineJet payload false nCell xCell x
  let x2 := sqr x
  let h := C 1 + sigma * x + x2 * jet.value
  let hp := sigma + scale 2 (x * jet.value) + x2 * jet.first
  let hpp := scale 2 jet.value + scale 4 (x * jet.first) +
    x2 * jet.second
  ⟨h, hp, hpp, jet.value, sigma, C 0⟩

def tailState (payload : ExactSplinePayload) (nCell zCell : Nat)
    (z : ExactExpr := X) : StateJet :=
  let jet := splineJet payload true nCell zCell z
  let z2 := sqr z
  let H := C 1 + b1 * z + z2 * jet.value
  let Hz := b1 + scale 2 (z * jet.value) + z2 * jet.first
  let Hzz := scale 2 jet.value + scale 4 (z * jet.first) +
    z2 * jet.second
  let h := z * H
  let hp := -(z2 * (H + z * Hz))
  let hpp := scale 2 (z2 * z * H) + scale 4 (sqr z2 * Hz) +
    (sqr z2 * z) * Hzz
  ⟨h, hp, hpp, H, Hz, Hzz⟩

structure ObservableExprs where
  residual : ExactExpr
  invariantError : ExactExpr
  h : ExactExpr
  hXi : ExactExpr
  kRad : ExactExpr
  kOrb : ExactExpr

def tipOutputs (payload : ExactSplinePayload) (nCell xCell : Nat) :
    ObservableExprs :=
  let state := tipState payload nCell xCell
  let x := X
  let m := N - C 2
  let m2 := sqr m
  let raw := scale 2 (sqr x * state.h * state.hXiXi) -
    m * state.h * (state.h - C 1) -
    x * state.hXi * (x * state.hXi - m)
  let residual := sqr (x + C 1) * raw / m
  let u := -state.auxiliaryFirst - x * state.auxiliary
  let kRad := -state.hXi / m2
  let kOrb := u / m2
  let scalar := scale 2 ((N - C 1) * kRad) +
    (N - C 1) * m * kOrb
  let phi := x * sqr (m * u - state.hXi) / (m2 * state.h)
  ⟨residual, scalar + phi - C 1, state.h, state.hXi, kRad, kOrb⟩

def tailOutputs (payload : ExactSplinePayload) (nCell zCell : Nat) :
    ObservableExprs :=
  let state := tailState payload nCell zCell
  let z := X
  let z2 := sqr z
  let m := N - C 2
  let m2 := sqr m
  let F := scale 2 (z2 * state.auxiliary * state.auxiliarySecond) +
      scale 6 (z * state.auxiliary * state.auxiliaryFirst) +
      (C 5 - N) * sqr state.auxiliary -
      (m * state.auxiliaryFirst + z2 * sqr state.auxiliaryFirst)
  let residual := sqr (z + C 1) * F / m
  let kRad := -state.hXi / m2
  let u := z - z2 * state.auxiliary
  let kOrb := u / m2
  let scalar := scale 2 ((N - C 1) * kRad) +
    (N - C 1) * m * kOrb
  let inside := m + z * ((C 1 - m) * state.auxiliary +
    z * state.auxiliaryFirst)
  let phi := sqr inside / (m2 * state.auxiliary)
  ⟨residual, scalar + phi - C 1, state.h, state.hXi, kRad, kOrb⟩

def blendOutputs (payload : ExactSplinePayload) (nCell xCell zCell : Nat) :
    ObservableExprs :=
  let x := X
  let tip := tipState payload nCell xCell x
  let tail := tailState payload nCell zCell (C 1 / x)
  let s := (x - C 8) * C (1 / 4)
  let s2 := sqr s
  let w := s2 * s * (C 10 - scale 15 s + scale 6 s2)
  let sm1 := s - C 1
  let w1 := scale (15 / 2) (s2 * sqr sm1)
  let w2 := scale (15 / 4) (s * sm1 * (scale 2 s - C 1))
  let oneMinusW := C 1 - w
  let h := oneMinusW * tip.h + w * tail.h
  let hp := oneMinusW * tip.hXi + w * tail.hXi +
    w1 * (tail.h - tip.h)
  let hpp := oneMinusW * tip.hXiXi + w * tail.hXiXi +
    scale 2 (w1 * (tail.hXi - tip.hXi)) + w2 * (tail.h - tip.h)
  let m := N - C 2
  let m2 := sqr m
  let raw := scale 2 (sqr x * h * hpp) - m * h * (h - C 1) -
    x * hp * (x * hp - m)
  let residual := sqr (x + C 1) * raw / m
  let kRad := -hp / m2
  let u := (C 1 - h) / x
  let kOrb := u / m2
  let scalar := scale 2 ((N - C 1) * kRad) +
    (N - C 1) * m * kOrb
  let phi := x * sqr (m * u - hp) / (m2 * h)
  ⟨residual, scalar + phi - C 1, h, hp, kRad, kOrb⟩

def outputs (payload : ExactSplinePayload) : CellAddress → ObservableExprs
  | .tip nCell xCell => tipOutputs payload nCell xCell
  | .blend nCell xCell zCell => blendOutputs payload nCell xCell zCell
  | .tail nCell zCell => tailOutputs payload nCell zCell

end ExactSplineProgram

/-! ## Mechanical evaluator-to-row handoff -/

namespace ExactSplineProgram.ObservableExprs

noncomputable def observables (program : ExactSplineProgram.ObservableExprs) :
    AtlasObservables FrozenAtlasPoint where
  residual := fun point => program.residual.eval point.n point.coordinate
  invariantError := fun point =>
    program.invariantError.eval point.n point.coordinate
  h := fun point => program.h.eval point.n point.coordinate
  hXi := fun point => program.hXi.eval point.n point.coordinate
  kRad := fun point => program.kRad.eval point.n point.coordinate
  kOrb := fun point => program.kOrb.eval point.n point.coordinate

structure Intervals where
  residual : RatInterval
  invariantError : RatInterval
  h : RatInterval
  hXi : RatInterval
  kRad : RatInterval
  kOrb : RatInterval
  deriving DecidableEq, Repr

def intervalEval (program : ExactSplineProgram.ObservableExprs)
    (domain : MPFIChart) : Option Intervals := do
  let residual ← program.residual.intervalEval
    domain.nRange domain.coordinateRange
  let invariantError ← program.invariantError.intervalEval
    domain.nRange domain.coordinateRange
  let h ← program.h.intervalEval domain.nRange domain.coordinateRange
  let hXi ← program.hXi.intervalEval domain.nRange domain.coordinateRange
  let kRad ← program.kRad.intervalEval domain.nRange domain.coordinateRange
  let kOrb ← program.kOrb.intervalEval domain.nRange domain.coordinateRange
  pure ⟨residual, invariantError, h, hXi, kRad, kOrb⟩

def IntervalSubset (inner outer : RatInterval) : Prop :=
  outer.lower ≤ inner.lower ∧ inner.upper ≤ outer.upper

def Intervals.Fits (intervals : Intervals) (box : MPFIBox) : Prop :=
  IntervalSubset intervals.residual box.residualRange ∧
  IntervalSubset intervals.invariantError box.invariantErrorRange ∧
  IntervalSubset intervals.h box.hRange ∧
  IntervalSubset intervals.hXi box.hXiRange ∧
  IntervalSubset intervals.kRad box.kRadRange ∧
  IntervalSubset intervals.kOrb box.kOrbRange

theorem contains_mono {inner outer : RatInterval} {x : ℝ}
    (hsubset : IntervalSubset inner outer) (hx : inner.Contains x) :
    outer.Contains x := by
  rcases hsubset with ⟨hlower, hupper⟩
  rcases hx with ⟨hxlower, hxupper⟩
  constructor
  · exact (by exact_mod_cast hlower : (outer.lower : ℝ) ≤ inner.lower) |>.trans hxlower
  · exact hxupper.trans (by exact_mod_cast hupper : (inner.upper : ℝ) ≤ outer.upper)

/-- A successful exact interval run on any domain containing the point, whose
six ranges fit in the printed row, proves enclosure at that point. -/
theorem encloses_of_intervalEval_fits_on
    (program : ExactSplineProgram.ObservableExprs) (box : MPFIBox)
    (evaluationDomain : MPFIChart) (intervals : Intervals)
    (heval : intervalEval program evaluationDomain = some intervals)
    (hfits : intervals.Fits box) (point : FrozenAtlasPoint)
    (hn : evaluationDomain.nRange.Contains point.n)
    (hcoordinate : evaluationDomain.coordinateRange.Contains point.coordinate) :
    box.Encloses ⟨program.observables⟩ point := by
  unfold intervalEval at heval
  cases hres : ExactExpr.intervalEval evaluationDomain.nRange
      evaluationDomain.coordinateRange program.residual with
  | none => simp [hres] at heval
  | some residual =>
    cases hinv : ExactExpr.intervalEval evaluationDomain.nRange
        evaluationDomain.coordinateRange program.invariantError with
    | none => simp [hres, hinv] at heval
    | some invariantError =>
      cases hh : ExactExpr.intervalEval evaluationDomain.nRange
          evaluationDomain.coordinateRange program.h with
      | none => simp [hres, hinv, hh] at heval
      | some h =>
        cases hhp : ExactExpr.intervalEval evaluationDomain.nRange
            evaluationDomain.coordinateRange program.hXi with
        | none => simp [hres, hinv, hh, hhp] at heval
        | some hp =>
          cases hkr : ExactExpr.intervalEval evaluationDomain.nRange
              evaluationDomain.coordinateRange program.kRad with
          | none => simp [hres, hinv, hh, hhp, hkr] at heval
          | some kr =>
            cases hko : ExactExpr.intervalEval evaluationDomain.nRange
                evaluationDomain.coordinateRange program.kOrb with
            | none => simp [hres, hinv, hh, hhp, hkr, hko] at heval
            | some ko =>
              simp [hres, hinv, hh, hhp, hkr, hko] at heval
              subst intervals
              rcases hfits with ⟨hresFit, hinvFit, hhFit, hhpFit, hkrFit, hkoFit⟩
              exact ⟨
                contains_mono hresFit (ExactExpr.intervalEval_sound _ _ _ _ _ _
                  hres hn hcoordinate),
                contains_mono hinvFit (ExactExpr.intervalEval_sound _ _ _ _ _ _
                  hinv hn hcoordinate),
                contains_mono hhFit (ExactExpr.intervalEval_sound _ _ _ _ _ _
                  hh hn hcoordinate),
                contains_mono hhpFit (ExactExpr.intervalEval_sound _ _ _ _ _ _
                  hhp hn hcoordinate),
                contains_mono hkrFit (ExactExpr.intervalEval_sound _ _ _ _ _ _
                  hkr hn hcoordinate),
                contains_mono hkoFit (ExactExpr.intervalEval_sound _ _ _ _ _ _
                  hko hn hcoordinate)⟩

/-- Specialization to the row's complete closed input box. -/
theorem encloses_of_intervalEval_fits
    (program : ExactSplineProgram.ObservableExprs) (box : MPFIBox)
    (intervals : Intervals)
    (heval : intervalEval program box.domain = some intervals)
    (hfits : intervals.Fits box) (point : FrozenAtlasPoint)
    (hcover : Covers box point) :
    box.Encloses ⟨program.observables⟩ point := by
  rcases hcover with ⟨_, hn, hcoordinate⟩
  exact encloses_of_intervalEval_fits_on program box box.domain intervals
    heval hfits point hn hcoordinate

end ExactSplineProgram.ObservableExprs

/-! ## From cell programs to full `RowsSound` -/

/-- Exact frozen atlas obtained by selecting one half-open spline cell at
each point and evaluating the corresponding formula. -/
noncomputable def exactFrozenAtlas (payload : ExactSplinePayload)
    (select : FrozenAtlasPoint → CellAddress) : FrozenAtlas where
  observables := {
    residual := fun point =>
      (ExactSplineProgram.outputs payload (select point)).residual.eval
        point.n point.coordinate
    invariantError := fun point =>
      (ExactSplineProgram.outputs payload (select point)).invariantError.eval
        point.n point.coordinate
    h := fun point =>
      (ExactSplineProgram.outputs payload (select point)).h.eval
        point.n point.coordinate
    hXi := fun point =>
      (ExactSplineProgram.outputs payload (select point)).hXi.eval
        point.n point.coordinate
    kRad := fun point =>
      (ExactSplineProgram.outputs payload (select point)).kRad.eval
        point.n point.coordinate
    kOrb := fun point =>
      (ExactSplineProgram.outputs payload (select point)).kOrb.eval
        point.n point.coordinate
  }

/-- Fully mechanical per-row certificate for the program attached to one
typed cell address. -/
structure RowProgramCertificate (payload : ExactSplinePayload) (box : MPFIBox) where
  address : CellAddress
  intervals : ExactSplineProgram.ObservableExprs.Intervals
  evaluated :
    (ExactSplineProgram.outputs payload address).intervalEval box.domain =
      some intervals
  fits : intervals.Fits box

theorem RowProgramCertificate.encloses_owned
    {payload : ExactSplinePayload} {select : FrozenAtlasPoint → CellAddress}
    {box : MPFIBox} (certificate : RowProgramCertificate payload box)
    (point : FrozenAtlasPoint) (hcover : Covers box point)
    (howned : select point = certificate.address) :
    box.Encloses (exactFrozenAtlas payload select) point := by
  have hencloses :=
    ExactSplineProgram.ObservableExprs.encloses_of_intervalEval_fits
      (ExactSplineProgram.outputs payload certificate.address) box
      certificate.intervals certificate.evaluated certificate.fits point hcover
  simpa [MPFIBox.Encloses, exactFrozenAtlas,
    ExactSplineProgram.ObservableExprs.observables, howned] using hencloses

/-- Values selected from the other side of a knot are an explicit, separate
obligation.  This is necessary because the frozen PPoly cells are not assumed
to agree exactly at their common knot. -/
def BoundaryCompatible (payload : ExactSplinePayload)
    (select : FrozenAtlasPoint → CellAddress) (box : MPFIBox)
    (certificate : RowProgramCertificate payload box) : Prop :=
  ∀ point, Covers box point → select point ≠ certificate.address →
    box.Encloses (exactFrozenAtlas payload select) point

/-- Evaluator-level certificates plus the explicit knot-side compatibility
checks imply the original, closed-box `RowsSound` predicate. -/
theorem rowsSound_of_program_certificates
    {rows : Set MPFIBox} (payload : ExactSplinePayload)
    (select : FrozenAtlasPoint → CellAddress)
    (certificate : ∀ box ∈ rows, RowProgramCertificate payload box)
    (boundary : ∀ box (hbox : box ∈ rows),
      BoundaryCompatible payload select box (certificate box hbox)) :
    RowsSound rows (exactFrozenAtlas payload select) := by
  intro box hbox point hcover
  by_cases howned : select point = (certificate box hbox).address
  · exact (certificate box hbox).encloses_owned point hcover howned
  · exact boundary box hbox point hcover howned

end BryantVerification.MPFIKernel.MPFIEvaluator
