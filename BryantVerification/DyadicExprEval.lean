import BryantVerification.ScalarAtlasCellWitness
import BryantVerification.MPFICompactCertificateCore
import Mathlib.Analysis.Calculus.Deriv.Inv

/-!
# Kernel-reducible dyadic certificate expressions

`ExactExprDeriv` provides the analytic layer of the fixed-dimension centered
certificates, but its `ℚ`-valued interval evaluator cannot be reduced by the
kernel: core `Rat` arithmetic on `(a : ℚ) / b` literals is not
kernel-reducible in this toolchain.  Mass arithmetic in this project has
always run on scaled integers for exactly that reason.

This module is the fixed-point port.  `DExpr` is the same expression language
with dyadic constants `mantissa / 2^exponent`, evaluated over
`MPFIFixedCentered.Interval` (integer endpoints at scale `2^96`), whose
arithmetic the kernel reduces through its accelerated `Int` primitives — the
pattern already proven at scale by the bounded shared-SSA replays.  The
analytic side — the formal derivative, its honesty theorem, the
`InvSafe`-from-evaluation extraction, and the centered expansion — is
mirrored verbatim; the enclosure side reuses the existing
`fixed_*_sound` lemmas of the compact certificate core.

The endpoint is `dCenteredFitsB`: one Boolean per observable per cell whose
kernel reduction performs the five fixed-point interval evaluations and the
final dyadic budget comparison, and whose soundness theorem
`le_of_dCenteredFitsB` turns `= true` into two-sided real bounds on the
observable over the whole cell.
-/

namespace BryantVerification.MPFIKernel

open Set
open MPFIFixedCentered MPFICompactCertificate

namespace DyadicCentered

/-! ## Scaled-integer semantics helpers -/

/-- Real value denoted by a fixed-scale integer. -/
noncomputable def scaledReal (value : Int) : ℝ :=
  (((value : ℚ) / (denominator : ℚ) : ℚ) : ℝ)

/-- Real value denoted by a dyadic mantissa/exponent pair. -/
noncomputable def dyadicReal (mantissa : Int) (exponent : Nat) : ℝ :=
  (mantissa : ℝ) / 2 ^ exponent

theorem denominatorQ_pos : (0 : ℚ) < (denominator : ℚ) := by
  norm_num [denominator, MPFIFixedCentered.scale,
    MPFIFixedCentered.scaleNat, MPFIFixedCentered.precision]

theorem denominatorR_pos : (0 : ℝ) < ((denominator : Int) : ℝ) := by
  exact_mod_cast denominatorQ_pos

theorem scaledReal_eq (value : Int) :
    scaledReal value = (value : ℝ) / ((denominator : Int) : ℝ) := by
  unfold scaledReal
  push_cast
  ring

theorem toRat_contains_iff {interval : MPFIFixedCentered.Interval} {x : ℝ} :
    (toRat interval).Contains x ↔
      scaledReal interval.lower ≤ x ∧ x ≤ scaledReal interval.upper :=
  Iff.rfl

theorem pointRaw_contains (value : Int) :
    (toRat (Interval.pointRaw value)).Contains (scaledReal value) :=
  ⟨le_rfl, le_rfl⟩

/-- A `pointDyadic` embedding is exact: it denotes the dyadic value. -/
theorem pointDyadic_contains {mantissa : Int} {exponent : Nat}
    {result : MPFIFixedCentered.Interval}
    (hresult : Interval.pointDyadic mantissa exponent = some result) :
    (toRat result).Contains (dyadicReal mantissa exponent) := by
  unfold Interval.pointDyadic at hresult
  split at hresult
  · rename_i hexponent
    simp only [Option.some.injEq] at hresult
    subst hresult
    have hpow : (2 : ℝ) ^ (MPFIFixedCentered.precision - exponent) *
        2 ^ exponent = 2 ^ MPFIFixedCentered.precision := by
      rw [← pow_add]
      congr 1
      omega
    have hden : ((denominator : Int) : ℝ) =
        2 ^ MPFIFixedCentered.precision := by
      norm_num [denominator, MPFIFixedCentered.scale,
        MPFIFixedCentered.scaleNat]
    have hvalue : scaledReal (mantissa *
        (2 : Int) ^ (MPFIFixedCentered.precision - exponent)) =
        dyadicReal mantissa exponent := by
      rw [scaledReal_eq, hden]
      unfold dyadicReal
      rw [div_eq_div_iff (by positivity) (by positivity)]
      push_cast
      calc (mantissa : ℝ) * 2 ^ (MPFIFixedCentered.precision - exponent) *
            2 ^ exponent =
          (mantissa : ℝ) *
            (2 ^ (MPFIFixedCentered.precision - exponent) * 2 ^ exponent) := by
            ring
        _ = (mantissa : ℝ) * 2 ^ MPFIFixedCentered.precision := by
            rw [hpow]
    rw [← hvalue]
    exact pointRaw_contains _
  · exact absurd hresult (by simp)

/-- Cross-multiplied dyadic lower-bound comparison. -/
theorem dyadic_le_scaled {mantissa lower : Int} {exponent : Nat}
    (h : mantissa * MPFIFixedCentered.scale ≤ lower * (2 : Int) ^ exponent) :
    dyadicReal mantissa exponent ≤ scaledReal lower := by
  rw [scaledReal_eq]
  unfold dyadicReal
  rw [div_le_div_iff₀ (by positivity) denominatorR_pos]
  have hcast : (mantissa : ℝ) * ((denominator : Int) : ℝ) ≤
      (lower : ℝ) * 2 ^ exponent := by
    have hden : denominator = MPFIFixedCentered.scale := rfl
    rw [hden]
    exact_mod_cast h
  exact hcast

/-- Cross-multiplied dyadic upper-bound comparison. -/
theorem scaled_le_dyadic {mantissa upper : Int} {exponent : Nat}
    (h : upper * (2 : Int) ^ exponent ≤ mantissa * MPFIFixedCentered.scale) :
    scaledReal upper ≤ dyadicReal mantissa exponent := by
  rw [scaledReal_eq]
  unfold dyadicReal
  rw [div_le_div_iff₀ denominatorR_pos (by positivity)]
  have hcast : (upper : ℝ) * 2 ^ exponent ≤
      (mantissa : ℝ) * ((denominator : Int) : ℝ) := by
    have hden : denominator = MPFIFixedCentered.scale := rfl
    rw [hden]
    exact_mod_cast h
  exact hcast

/-! ## The dyadic expression language -/

inductive DExpr where
  | const (mantissa : Int) (exponent : Nat)
  | n
  | coordinate
  | add (left right : DExpr)
  | neg (term : DExpr)
  | mul (left right : DExpr)
  | inv (term : DExpr)
  deriving Repr

namespace DExpr

noncomputable def eval (n x : ℝ) : DExpr → ℝ
  | .const mantissa exponent => dyadicReal mantissa exponent
  | .n => n
  | .coordinate => x
  | .add left right => eval n x left + eval n x right
  | .neg term => -eval n x term
  | .mul left right => eval n x left * eval n x right
  | .inv term => (eval n x term)⁻¹

/-- Formal coordinate derivative, mirroring `ExactExpr.dCoord`. -/
def dCoord : DExpr → DExpr
  | .const _ _ => .const 0 0
  | .n => .const 0 0
  | .coordinate => .const 1 0
  | .add left right => .add (dCoord left) (dCoord right)
  | .neg term => .neg (dCoord term)
  | .mul left right =>
      .add (.mul (dCoord left) right) (.mul left (dCoord right))
  | .inv term =>
      .neg (.mul (dCoord term) (.mul (.inv term) (.inv term)))

/-- Every reciprocal subterm has a nonvanishing argument at the point. -/
def InvSafe (n x : ℝ) : DExpr → Prop
  | .const _ _ => True
  | .n => True
  | .coordinate => True
  | .add left right => InvSafe n x left ∧ InvSafe n x right
  | .neg term => InvSafe n x term
  | .mul left right => InvSafe n x left ∧ InvSafe n x right
  | .inv term => InvSafe n x term ∧ term.eval n x ≠ 0

/-- The formal derivative is the analytic derivative. -/
theorem hasDerivAt_eval_dCoord {n : ℝ} :
    ∀ (e : DExpr) {x : ℝ}, InvSafe n x e →
      HasDerivAt (fun y => e.eval n y) (e.dCoord.eval n x) x := by
  intro e
  induction e with
  | const mantissa exponent =>
      intro x _
      simpa [eval, dCoord, dyadicReal] using
        hasDerivAt_const x (dyadicReal mantissa exponent)
  | n =>
      intro x _
      simpa [eval, dCoord, dyadicReal] using hasDerivAt_const x n
  | coordinate =>
      intro x _
      simpa [eval, dCoord, dyadicReal] using hasDerivAt_id' (𝕜 := ℝ) x
  | add left right ihLeft ihRight =>
      intro x hs
      exact (ihLeft hs.1).add (ihRight hs.2)
  | neg term ih =>
      intro x hs
      exact (ih hs).neg
  | mul left right ihLeft ihRight =>
      intro x hs
      exact (ihLeft hs.1).mul (ihRight hs.2)
  | inv term ih =>
      intro x hs
      have hderiv := (ih hs.1).inv hs.2
      apply hderiv.congr_deriv
      show -(term.dCoord.eval n x) / term.eval n x ^ 2 =
        -(term.dCoord.eval n x * ((term.eval n x)⁻¹ * (term.eval n x)⁻¹))
      ring

/-! ## Zero and one folding -/

def isZero : DExpr → Bool
  | .const mantissa _ => mantissa == 0
  | _ => false

def isOne : DExpr → Bool
  | .const mantissa exponent => mantissa == 1 && exponent == 0
  | _ => false

theorem eval_of_isZero {e : DExpr} (h : isZero e = true) (n x : ℝ) :
    e.eval n x = 0 := by
  cases e <;> simp [isZero] at h
  rename_i mantissa exponent
  simp [eval, dyadicReal, h]

theorem eval_of_isOne {e : DExpr} (h : isOne e = true) (n x : ℝ) :
    e.eval n x = 1 := by
  cases e <;> simp [isOne] at h
  rename_i mantissa exponent
  simp [eval, dyadicReal, h.1, h.2]

def simpZero : DExpr → DExpr
  | .const mantissa exponent => .const mantissa exponent
  | .n => .n
  | .coordinate => .coordinate
  | .add left right =>
      let left' := simpZero left
      let right' := simpZero right
      if isZero left' then right'
      else if isZero right' then left'
      else .add left' right'
  | .neg term =>
      let term' := simpZero term
      if isZero term' then .const 0 0 else .neg term'
  | .mul left right =>
      let left' := simpZero left
      let right' := simpZero right
      if isZero left' then .const 0 0
      else if isZero right' then .const 0 0
      else if isOne left' then right'
      else if isOne right' then left'
      else .mul left' right'
  | .inv term => .inv (simpZero term)

theorem simpZero_eval (n x : ℝ) :
    ∀ e : DExpr, (simpZero e).eval n x = e.eval n x := by
  intro e
  induction e with
  | const mantissa exponent => rfl
  | n => rfl
  | coordinate => rfl
  | add left right ihLeft ihRight =>
      simp only [simpZero]
      split
      · rename_i hzero
        have hl : left.eval n x = 0 := by
          rw [← ihLeft]; exact eval_of_isZero hzero n x
        simp [eval, ihRight, hl]
      · split
        · rename_i hzero
          have hr : right.eval n x = 0 := by
            rw [← ihRight]; exact eval_of_isZero hzero n x
          simp [eval, ihLeft, hr]
        · simp [eval, ihLeft, ihRight]
  | neg term ih =>
      simp only [simpZero]
      split
      · rename_i hzero
        have ht : term.eval n x = 0 := by
          rw [← ih]; exact eval_of_isZero hzero n x
        simp [eval, dyadicReal, ht]
      · simp [eval, ih]
  | mul left right ihLeft ihRight =>
      simp only [simpZero]
      split
      · rename_i hzero
        have hl : left.eval n x = 0 := by
          rw [← ihLeft]; exact eval_of_isZero hzero n x
        simp [eval, dyadicReal, hl]
      · split
        · rename_i hzero
          have hr : right.eval n x = 0 := by
            rw [← ihRight]; exact eval_of_isZero hzero n x
          simp [eval, dyadicReal, hr]
        · split
          · rename_i hone
            have hl : left.eval n x = 1 := by
              rw [← ihLeft]; exact eval_of_isOne hone n x
            simp [eval, ihRight, hl]
          · split
            · rename_i hone
              have hr : right.eval n x = 1 := by
                rw [← ihRight]; exact eval_of_isOne hone n x
              simp [eval, ihLeft, hr]
            · simp [eval, ihLeft, ihRight]
  | inv term ih =>
      simp [simpZero, eval, ih]

/-! ## The fixed-point interval evaluator -/

def fixedEval (nRange coordRange : MPFIFixedCentered.Interval) :
    DExpr → Option MPFIFixedCentered.Interval
  | .const mantissa exponent => Interval.pointDyadic mantissa exponent
  | .n => some nRange
  | .coordinate => some coordRange
  | .add left right => do
      pure (Interval.add (← fixedEval nRange coordRange left)
        (← fixedEval nRange coordRange right))
  | .neg term => do
      pure (Interval.neg (← fixedEval nRange coordRange term))
  | .mul left right => do
      pure (Interval.mul (← fixedEval nRange coordRange left)
        (← fixedEval nRange coordRange right))
  | .inv term => do
      Interval.inv? (← fixedEval nRange coordRange term)

theorem fixedEval_sound {nRange coordRange : MPFIFixedCentered.Interval}
    {n x : ℝ}
    (hn : (toRat nRange).Contains n) (hx : (toRat coordRange).Contains x) :
    ∀ (e : DExpr) {result : MPFIFixedCentered.Interval},
      fixedEval nRange coordRange e = some result →
      (toRat result).Contains (e.eval n x) := by
  intro e
  induction e with
  | const mantissa exponent =>
      intro result hresult
      exact pointDyadic_contains hresult
  | n =>
      intro result hresult
      simp only [fixedEval, Option.some.injEq] at hresult
      subst hresult
      exact hn
  | coordinate =>
      intro result hresult
      simp only [fixedEval, Option.some.injEq] at hresult
      subst hresult
      exact hx
  | add left right ihLeft ihRight =>
      intro result hresult
      cases hleft : fixedEval nRange coordRange left with
      | none => simp [fixedEval, hleft] at hresult
      | some leftInterval =>
          cases hright : fixedEval nRange coordRange right with
          | none => simp [fixedEval, hleft, hright] at hresult
          | some rightInterval =>
              simp [fixedEval, hleft, hright] at hresult
              subst hresult
              exact fixed_add_sound (ihLeft hleft) (ihRight hright)
  | neg term ih =>
      intro result hresult
      cases hterm : fixedEval nRange coordRange term with
      | none => simp [fixedEval, hterm] at hresult
      | some interval =>
          simp [fixedEval, hterm] at hresult
          subst hresult
          exact fixed_neg_sound (ih hterm)
  | mul left right ihLeft ihRight =>
      intro result hresult
      cases hleft : fixedEval nRange coordRange left with
      | none => simp [fixedEval, hleft] at hresult
      | some leftInterval =>
          cases hright : fixedEval nRange coordRange right with
          | none => simp [fixedEval, hleft, hright] at hresult
          | some rightInterval =>
              simp [fixedEval, hleft, hright] at hresult
              subst hresult
              exact fixed_mul_sound (ihLeft hleft) (ihRight hright)
  | inv term ih =>
      intro result hresult
      cases hterm : fixedEval nRange coordRange term with
      | none => simp [fixedEval, hterm] at hresult
      | some interval =>
          simp [fixedEval, hterm] at hresult
          exact fixed_inv_sound hresult (ih hterm)

/-- A successful fixed reciprocal certifies a nonvanishing argument. -/
theorem ne_zero_of_fixedInv?_isSome
    {interval : MPFIFixedCentered.Interval} {x : ℝ}
    (hsome : (Interval.inv? interval).isSome = true)
    (hx : (toRat interval).Contains x) : x ≠ 0 := by
  unfold Interval.inv? at hsome
  split at hsome
  · rename_i hpositive
    have hlower : (0 : ℝ) < scaledReal interval.lower := by
      rw [scaledReal_eq]
      exact div_pos (by exact_mod_cast hpositive) denominatorR_pos
    intro hzero
    rw [hzero] at hx
    exact absurd hx.1 (not_le.mpr hlower)
  · split at hsome
    · rename_i hnegative
      have hupper : scaledReal interval.upper < 0 := by
        rw [scaledReal_eq]
        apply div_neg_of_neg_of_pos _ denominatorR_pos
        exact_mod_cast hnegative
      intro hzero
      rw [hzero] at hx
      exact absurd hx.2 (not_le.mpr hupper)
    · simp at hsome

/-- Differentiability of a dyadic expression across a cell, extracted from a
successful cell-wide fixed evaluation. -/
theorem invSafe_of_fixedEval_isSome
    {nRange coordRange : MPFIFixedCentered.Interval} {n x : ℝ}
    (hn : (toRat nRange).Contains n) (hx : (toRat coordRange).Contains x) :
    ∀ (e : DExpr),
      (fixedEval nRange coordRange e).isSome = true → InvSafe n x e := by
  intro e
  induction e with
  | const mantissa exponent => intro _; trivial
  | n => intro _; trivial
  | coordinate => intro _; trivial
  | add left right ihLeft ihRight =>
      intro hsome
      cases hleft : fixedEval nRange coordRange left with
      | none => simp [fixedEval, hleft] at hsome
      | some leftInterval =>
          cases hright : fixedEval nRange coordRange right with
          | none => simp [fixedEval, hleft, hright] at hsome
          | some rightInterval =>
              exact ⟨ihLeft (by rw [hleft]; rfl),
                ihRight (by rw [hright]; rfl)⟩
  | neg term ih =>
      intro hsome
      cases hterm : fixedEval nRange coordRange term with
      | none => simp [fixedEval, hterm] at hsome
      | some interval => exact ih (by rw [hterm]; rfl)
  | mul left right ihLeft ihRight =>
      intro hsome
      cases hleft : fixedEval nRange coordRange left with
      | none => simp [fixedEval, hleft] at hsome
      | some leftInterval =>
          cases hright : fixedEval nRange coordRange right with
          | none => simp [fixedEval, hleft, hright] at hsome
          | some rightInterval =>
              exact ⟨ihLeft (by rw [hleft]; rfl),
                ihRight (by rw [hright]; rfl)⟩
  | inv term ih =>
      intro hsome
      cases hterm : fixedEval nRange coordRange term with
      | none => simp [fixedEval, hterm] at hsome
      | some interval =>
          have hinner : (fixedEval nRange coordRange term).isSome = true := by
            rw [hterm]; rfl
          have hinv : (Interval.inv? interval).isSome = true := by
            simpa [fixedEval, hterm] using hsome
          exact ⟨ih hinner, ne_zero_of_fixedInv?_isSome hinv
            (fixedEval_sound hn hx term hterm)⟩

/-! ## The centered range in fixed arithmetic -/

/-- Exact fixed-point half. -/
abbrev halfPoint : MPFIFixedCentered.Interval :=
  Interval.pointRaw (MPFIFixedCentered.scale / 2)

theorem halfPoint_contains : (toRat halfPoint).Contains ((1 : ℝ) / 2) := by
  constructor <;>
    norm_num [toRat, halfPoint, denominator, MPFIFixedCentered.scale,
      MPFIFixedCentered.scaleNat, MPFIFixedCentered.precision]

/-- `v + v' δ + ½ v'' δ²` composed with outward fixed arithmetic. -/
def fixedCenteredRange
    (value first second delta deltaSq : MPFIFixedCentered.Interval) :
    MPFIFixedCentered.Interval :=
  Interval.add value <|
    Interval.add (Interval.mul first delta)
      (Interval.mul halfPoint (Interval.mul second deltaSq))

theorem fixedCenteredRange_contains
    {value first second delta deltaSq : MPFIFixedCentered.Interval}
    {v d1 d2 δ δsq : ℝ}
    (hv : (toRat value).Contains v) (hd1 : (toRat first).Contains d1)
    (hd2 : (toRat second).Contains d2) (hδ : (toRat delta).Contains δ)
    (hδsq : (toRat deltaSq).Contains δsq) :
    (toRat (fixedCenteredRange value first second delta deltaSq)).Contains
      (v + d1 * δ + (1 / 2 : ℝ) * (d2 * δsq)) := by
  have hcomposed := fixed_add_sound hv <|
    fixed_add_sound (fixed_mul_sound hd1 hδ)
      (fixed_mul_sound halfPoint_contains (fixed_mul_sound hd2 hδsq))
  rwa [show v + (d1 * δ + 1 / 2 * (d2 * δsq)) =
    v + d1 * δ + 1 / 2 * (d2 * δsq) from by ring] at hcomposed

/-! ## The per-observable Boolean certificate -/

/-- One Boolean per observable per cell.  Kernel reduction performs the five
fixed evaluations of the observable and its folded formal derivatives, the
dependency-aware delta composition, and the cross-multiplied dyadic budget
comparison.  Every interval endpoint inside is recomputed by the kernel. -/
def dCenteredFitsB (nRange cellRange : MPFIFixedCentered.Interval)
    (center : Int) (e : DExpr)
    (lowerMantissa : Int) (lowerExponent : Nat)
    (upperMantissa : Int) (upperExponent : Nat) : Bool :=
  match fixedEval nRange (Interval.pointRaw center) e,
      fixedEval nRange (Interval.pointRaw center) e.dCoord.simpZero,
      fixedEval nRange cellRange e,
      fixedEval nRange cellRange e.dCoord.simpZero,
      fixedEval nRange cellRange e.dCoord.simpZero.dCoord.simpZero with
  | some value, some first, some _, some _, some second =>
      let delta := Interval.sub cellRange (Interval.pointRaw center)
      let range := fixedCenteredRange value first second delta
        (Interval.sqr delta)
      decide (lowerMantissa * MPFIFixedCentered.scale ≤
          range.lower * (2 : Int) ^ lowerExponent ∧
        range.upper * (2 : Int) ^ upperExponent ≤
          upperMantissa * MPFIFixedCentered.scale)
  | _, _, _, _, _ => false

/-- A successful Boolean certificate certifies in particular the cell-wide
evaluation of the observable, hence its differentiability data. -/
theorem fixedEval_isSome_of_dCenteredFitsB
    {nRange cellRange : MPFIFixedCentered.Interval} {center : Int}
    {e : DExpr} {lowerMantissa upperMantissa : Int}
    {lowerExponent upperExponent : Nat}
    (hfits : dCenteredFitsB nRange cellRange center e
      lowerMantissa lowerExponent upperMantissa upperExponent = true) :
    (fixedEval nRange cellRange e).isSome = true := by
  unfold dCenteredFitsB at hfits
  cases hvalue : fixedEval nRange (Interval.pointRaw center) e with
  | none => rw [hvalue] at hfits; simp at hfits
  | some value =>
  cases hfirst : fixedEval nRange (Interval.pointRaw center)
      e.dCoord.simpZero with
  | none => rw [hvalue, hfirst] at hfits; simp at hfits
  | some first =>
  cases hbox : fixedEval nRange cellRange e with
  | none => rw [hvalue, hfirst, hbox] at hfits; simp at hfits
  | some box => rfl

/-- Integer points embed exactly at the fixed scale. -/
theorem pointRaw_intCast_contains (value : Int) :
    (toRat (Interval.pointRaw
      (value * MPFIFixedCentered.scale))).Contains ((value : ℝ)) := by
  have heq : scaledReal (value * MPFIFixedCentered.scale) = (value : ℝ) := by
    rw [scaledReal_eq]
    have hden : ((denominator : Int) : ℝ) =
        ((MPFIFixedCentered.scale : Int) : ℝ) := rfl
    rw [hden]
    push_cast
    field_simp
  rw [← heq]
  exact pointRaw_contains _

/-- Real points of a rational cell lie in any fixed hull whose scaled
endpoints bound the cell. -/
theorem cell_hull_contains {lower upper : Int} {a b : ℝ}
    (hlo : scaledReal lower ≤ a) (hhi : b ≤ scaledReal upper) :
    ∀ t ∈ Icc a b,
      (toRat (⟨lower, upper⟩ : MPFIFixedCentered.Interval)).Contains t := by
  intro t ht
  exact ⟨le_trans hlo ht.1, le_trans ht.2 hhi⟩

/-- **Soundness of the Boolean certificate.**  The observable is bounded by
the dyadic budgets at every real point of the cell.  The physical cell
`[a, b]` may be strictly inside the fixed hull `cellRange`; the center must
be the exact scaled value `center / 2^96` and lie inside the cell. -/
theorem le_of_dCenteredFitsB
    {nRange cellRange : MPFIFixedCentered.Interval} {center : Int}
    {e : DExpr} {lowerMantissa upperMantissa : Int}
    {lowerExponent upperExponent : Nat}
    (hfits : dCenteredFitsB nRange cellRange center e
      lowerMantissa lowerExponent upperMantissa upperExponent = true)
    {n : ℝ} (hn : (toRat nRange).Contains n)
    {a b : ℝ}
    (hcell : ∀ t ∈ Icc a b, (toRat cellRange).Contains t)
    (hac : a ≤ scaledReal center) (hcb : scaledReal center ≤ b) :
    ∀ t ∈ Icc a b,
      dyadicReal lowerMantissa lowerExponent ≤ e.eval n t ∧
        e.eval n t ≤ dyadicReal upperMantissa upperExponent := by
  unfold dCenteredFitsB at hfits
  cases hvalue : fixedEval nRange (Interval.pointRaw center) e with
  | none => rw [hvalue] at hfits; simp at hfits
  | some value =>
  cases hfirst : fixedEval nRange (Interval.pointRaw center)
      e.dCoord.simpZero with
  | none => rw [hvalue, hfirst] at hfits; simp at hfits
  | some first =>
  cases hbox : fixedEval nRange cellRange e with
  | none => rw [hvalue, hfirst, hbox] at hfits; simp at hfits
  | some box =>
  cases hboxFirst : fixedEval nRange cellRange e.dCoord.simpZero with
  | none => rw [hvalue, hfirst, hbox, hboxFirst] at hfits; simp at hfits
  | some boxFirst =>
  cases hsecond : fixedEval nRange cellRange
      e.dCoord.simpZero.dCoord.simpZero with
  | none =>
      rw [hvalue, hfirst, hbox, hboxFirst, hsecond] at hfits
      simp at hfits
  | some second =>
  rw [hvalue, hfirst, hbox, hboxFirst, hsecond] at hfits
  simp only [decide_eq_true_eq] at hfits
  obtain ⟨hlowerInt, hupperInt⟩ := hfits
  -- Center containment and derivative facts.
  have hcenter : (toRat (Interval.pointRaw center)).Contains
      (scaledReal center) := pointRaw_contains center
  have hf' : ∀ t ∈ Icc a b,
      HasDerivAt (fun y => e.eval n y)
        (e.dCoord.simpZero.eval n t) t := by
    intro t ht
    have hderiv := hasDerivAt_eval_dCoord e
      (invSafe_of_fixedEval_isSome hn (hcell t ht) e (by rw [hbox]; rfl))
    exact hderiv.congr_deriv (simpZero_eval n t e.dCoord).symm
  have hf'' : ∀ t ∈ Icc a b,
      HasDerivAt (fun y => e.dCoord.simpZero.eval n y)
        (e.dCoord.simpZero.dCoord.simpZero.eval n t) t := by
    intro t ht
    have hderiv := hasDerivAt_eval_dCoord e.dCoord.simpZero
      (invSafe_of_fixedEval_isSome hn (hcell t ht) e.dCoord.simpZero
        (by rw [hboxFirst]; rfl))
    exact hderiv.congr_deriv
      (simpZero_eval n t e.dCoord.simpZero.dCoord).symm
  intro t ht
  obtain ⟨u, hu, hexpansion⟩ := BryantVerification.exists_centered_expansion
    hac hcb hf' hf'' t ht
  -- Containment of every expansion ingredient.
  have hvC := fixedEval_sound hn hcenter e hvalue
  have hd1C := fixedEval_sound hn hcenter e.dCoord.simpZero hfirst
  have hd2C := fixedEval_sound hn (hcell u hu)
    e.dCoord.simpZero.dCoord.simpZero hsecond
  have hδC : (toRat (Interval.sub cellRange
      (Interval.pointRaw center))).Contains (t - scaledReal center) :=
    fixed_sub_sound (hcell t ht) hcenter
  have hδsqC : (toRat (Interval.sqr (Interval.sub cellRange
      (Interval.pointRaw center)))).Contains
      ((t - scaledReal center) * (t - scaledReal center)) := by
    have hsq := fixed_sqr_sound hδC
    rwa [pow_two] at hsq
  have hrange := fixedCenteredRange_contains hvC hd1C hd2C hδC hδsqC
  have hcontains : (toRat (fixedCenteredRange value first second
      (Interval.sub cellRange (Interval.pointRaw center))
      (Interval.sqr (Interval.sub cellRange
        (Interval.pointRaw center))))).Contains (e.eval n t) := by
    rw [hexpansion]
    exact hrange
  refine ⟨le_trans (dyadic_le_scaled hlowerInt) hcontains.1,
    le_trans hcontains.2 (scaled_le_dyadic hupperInt)⟩

end DExpr

end DyadicCentered

end BryantVerification.MPFIKernel
