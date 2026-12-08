import BryantVerification.MPFIFixedCenteredCore

/-!
# Compact proof-carrying interval certificates

Direct reduction of a complete fixed-precision centered-AD2 replay creates a
single enormous kernel term.  This module provides a deliberately different
handoff: a generator supplies the endpoint of every SSA step and a small
local certificate that the endpoint encloses the exact operation.  The
generic theorems below compose those local facts without evaluating the
original nested fixed-point program.

The certificate relation is semantic, not a hash or a claim about an external
program.  A multiplication certificate, for example, checks all eight
integer corner inequalities.  Consequently a malformed endpoint cannot be
turned into an enclosure theorem.
-/

namespace BryantVerification.MPFIKernel.MPFICompactCertificate

open MPFIFixedCentered MPFIEvaluator
open MPFIFixedCentered.Interval

abbrev denominator : Int := MPFIFixedCentered.scale

/-- Exact rational interpretation of a fixed `2^-96` interval. -/
def toRat (value : MPFIFixedCentered.Interval) : RatInterval :=
  ⟨(value.lower : ℚ) / (denominator : ℚ),
    (value.upper : ℚ) / (denominator : ℚ)⟩

private def scaledReal (value : Int) : ℝ :=
  (((value : ℚ) / (denominator : ℚ) : ℚ) : ℝ)

@[simp] private theorem scaledReal_zero : scaledReal 0 = 0 := by
  simp [scaledReal]

private theorem scaledReal_add (a b : Int) :
    scaledReal (a + b) = scaledReal a + scaledReal b := by
  simp [scaledReal, add_div]

private theorem scaledReal_neg (a : Int) :
    scaledReal (-a) = -scaledReal a := by
  simp [scaledReal, neg_div]

private theorem denominator_pos : (0 : ℝ) < (denominator : Int) := by
  norm_num [denominator, MPFIFixedCentered.scale,
    MPFIFixedCentered.scaleNat, MPFIFixedCentered.precision]

private theorem scaled_le_scaled {a b : Int} (h : a ≤ b) :
    scaledReal a ≤ scaledReal b := by
  unfold scaledReal
  norm_num only [Rat.cast_div, Rat.cast_intCast]
  exact (div_le_div_iff_of_pos_right denominator_pos).2 (by exact_mod_cast h)

private theorem scaled_lt_scaled {a b : Int} (h : a < b) :
    scaledReal a < scaledReal b := by
  unfold scaledReal
  norm_num only [Rat.cast_div, Rat.cast_intCast]
  exact (div_lt_div_iff_of_pos_right denominator_pos).2 (by exact_mod_cast h)

private theorem scaled_mul_lower {out a b : Int}
    (h : out * denominator ≤ a * b) :
    scaledReal out ≤ scaledReal a * scaledReal b := by
  unfold scaledReal
  norm_num only [Rat.cast_div, Rat.cast_intCast]
  have hreal : (out : ℝ) * (denominator : Int) ≤ (a : ℝ) * b := by
    exact_mod_cast h
  calc
    (out : ℝ) / denominator =
        ((out : ℝ) * denominator) / (denominator * denominator) := by
          field_simp
    _ ≤ ((a : ℝ) * b) / (denominator * denominator) :=
      (div_le_div_iff_of_pos_right (mul_pos denominator_pos denominator_pos)).2 hreal
    _ = (a : ℝ) / denominator * ((b : ℝ) / denominator) := by
      field_simp

private theorem scaled_mul_upper {a b out : Int}
    (h : a * b ≤ out * denominator) :
    scaledReal a * scaledReal b ≤ scaledReal out := by
  unfold scaledReal
  norm_num only [Rat.cast_div, Rat.cast_intCast]
  have hreal : (a : ℝ) * b ≤ (out : ℝ) * (denominator : Int) := by
    exact_mod_cast h
  calc
    (a : ℝ) / denominator * ((b : ℝ) / denominator) =
        ((a : ℝ) * b) / (denominator * denominator) := by
          field_simp
    _ ≤ ((out : ℝ) * denominator) / (denominator * denominator) :=
      (div_le_div_iff_of_pos_right (mul_pos denominator_pos denominator_pos)).2 hreal
    _ = (out : ℝ) / denominator := by
      field_simp

private theorem denominator_ne_zero : denominator ≠ 0 := by
  norm_num [denominator, MPFIFixedCentered.scale,
    MPFIFixedCentered.scaleNat, MPFIFixedCentered.precision]

private theorem int_le_ceilDiv_mul_of_ne_zero (value divisor : Int)
    (hdivisor : divisor ≠ 0) :
    value ≤ MPFIFixedCentered.Interval.ceilDiv value divisor * divisor := by
  have h := Int.ediv_mul_le (-value) hdivisor
  have hneg := neg_le_neg h
  simpa [MPFIFixedCentered.Interval.ceilDiv] using hneg

private theorem int_le_ceilDiv_mul (value : Int) :
    value ≤ MPFIFixedCentered.Interval.ceilDiv value denominator * denominator :=
  int_le_ceilDiv_mul_of_ne_zero value denominator denominator_ne_zero

/-- Local enclosure witness for an addition SSA instruction. -/
structure AddCertificate (left right result : MPFIFixedCentered.Interval) : Prop where
  lower : result.lower ≤ left.lower + right.lower
  upper : left.upper + right.upper ≤ result.upper

theorem AddCertificate.sound {left right result : MPFIFixedCentered.Interval}
    (certificate : AddCertificate left right result) {x y : ℝ}
    (hx : (toRat left).Contains x) (hy : (toRat right).Contains y) :
    (toRat result).Contains (x + y) := by
  rcases hx with ⟨hxLower, hxUpper⟩
  rcases hy with ⟨hyLower, hyUpper⟩
  change scaledReal left.lower ≤ x at hxLower
  change x ≤ scaledReal left.upper at hxUpper
  change scaledReal right.lower ≤ y at hyLower
  change y ≤ scaledReal right.upper at hyUpper
  change scaledReal result.lower ≤ x + y ∧
    x + y ≤ scaledReal result.upper
  constructor
  · calc
      scaledReal result.lower ≤ scaledReal (left.lower + right.lower) :=
        scaled_le_scaled certificate.lower
      _ = scaledReal left.lower + scaledReal right.lower := scaledReal_add _ _
      _ ≤ x + y := add_le_add hxLower hyLower
  · calc
      x + y ≤ scaledReal left.upper + scaledReal right.upper :=
        add_le_add hxUpper hyUpper
      _ = scaledReal (left.upper + right.upper) := (scaledReal_add _ _).symm
      _ ≤ scaledReal result.upper := scaled_le_scaled certificate.upper

theorem fixed_add_sound {left right : MPFIFixedCentered.Interval} {x y : ℝ}
    (hx : (toRat left).Contains x) (hy : (toRat right).Contains y) :
    (toRat (MPFIFixedCentered.Interval.add left right)).Contains (x + y) := by
  apply AddCertificate.sound (left := left) (right := right)
  · exact ⟨le_rfl, le_rfl⟩
  · exact hx
  · exact hy

/-- Local enclosure witness for negation. -/
structure NegCertificate (input result : MPFIFixedCentered.Interval) : Prop where
  lower : result.lower ≤ -input.upper
  upper : -input.lower ≤ result.upper

theorem NegCertificate.sound {input result : MPFIFixedCentered.Interval}
    (certificate : NegCertificate input result) {x : ℝ}
    (hx : (toRat input).Contains x) : (toRat result).Contains (-x) := by
  rcases hx with ⟨hxLower, hxUpper⟩
  change scaledReal input.lower ≤ x at hxLower
  change x ≤ scaledReal input.upper at hxUpper
  change scaledReal result.lower ≤ -x ∧ -x ≤ scaledReal result.upper
  constructor
  · calc
      scaledReal result.lower ≤ scaledReal (-input.upper) :=
        scaled_le_scaled certificate.lower
      _ = -scaledReal input.upper := scaledReal_neg _
      _ ≤ -x := neg_le_neg hxUpper
  · calc
      -x ≤ -scaledReal input.lower := neg_le_neg hxLower
      _ = scaledReal (-input.lower) := (scaledReal_neg _).symm
      _ ≤ scaledReal result.upper := scaled_le_scaled certificate.upper

theorem fixed_neg_sound {input : MPFIFixedCentered.Interval} {x : ℝ}
    (hx : (toRat input).Contains x) :
    (toRat (MPFIFixedCentered.Interval.neg input)).Contains (-x) := by
  apply NegCertificate.sound (input := input)
  · exact ⟨le_rfl, le_rfl⟩
  · exact hx

theorem fixed_sub_sound {left right : MPFIFixedCentered.Interval} {x y : ℝ}
    (hx : (toRat left).Contains x) (hy : (toRat right).Contains y) :
    (toRat (MPFIFixedCentered.Interval.sub left right)).Contains (x - y) := by
  have h := fixed_add_sound hx (fixed_neg_sound hy)
  simpa [MPFIFixedCentered.Interval.sub, MPFIFixedCentered.Interval.add,
    MPFIFixedCentered.Interval.neg, sub_eq_add_neg] using h

/-- Eight corner inequalities are a complete local certificate for a
multiplication enclosure.  No division or `min`/`max` expression is replayed
inside the theorem that consumes this object. -/
structure MulCertificate (left right result : MPFIFixedCentered.Interval) : Prop where
  lower00 : result.lower * denominator ≤ left.lower * right.lower
  lower01 : result.lower * denominator ≤ left.lower * right.upper
  lower10 : result.lower * denominator ≤ left.upper * right.lower
  lower11 : result.lower * denominator ≤ left.upper * right.upper
  upper00 : left.lower * right.lower ≤ result.upper * denominator
  upper01 : left.lower * right.upper ≤ result.upper * denominator
  upper10 : left.upper * right.lower ≤ result.upper * denominator
  upper11 : left.upper * right.upper ≤ result.upper * denominator

theorem MulCertificate.sound {left right result : MPFIFixedCentered.Interval}
    (certificate : MulCertificate left right result) {x y : ℝ}
    (hx : (toRat left).Contains x) (hy : (toRat right).Contains y) :
    (toRat result).Contains (x * y) := by
  rcases ExactInterval.mul_contains hx hy with ⟨hlower, hupper⟩
  simp only [ExactInterval.mul, toRat,
    Rat.cast_min, Rat.cast_max, Rat.cast_mul] at hlower hupper
  constructor
  · exact (le_min
      (le_min (scaled_mul_lower certificate.lower00)
        (scaled_mul_lower certificate.lower01))
      (le_min (scaled_mul_lower certificate.lower10)
        (scaled_mul_lower certificate.lower11))).trans hlower
  · exact hupper.trans <| max_le
      (max_le (scaled_mul_upper certificate.upper00)
        (scaled_mul_upper certificate.upper01))
      (max_le (scaled_mul_upper certificate.upper10)
        (scaled_mul_upper certificate.upper11))

/-- The executable fixed multiplication always supplies a multiplication
certificate.  This theorem is proved once from Euclidean-division bounds;
generated SSA steps therefore need only an opaque local equality
`Interval.mul left right = result`. -/
theorem MulCertificate.fixed (left right : MPFIFixedCentered.Interval) :
    MulCertificate left right (MPFIFixedCentered.Interval.mul left right) := by
  let p00 := left.lower * right.lower
  let p01 := left.lower * right.upper
  let p10 := left.upper * right.lower
  let p11 := left.upper * right.upper
  let lowerProduct := min (min p00 p01) (min p10 p11)
  let upperProduct := max (max p00 p01) (max p10 p11)
  have hlower : lowerProduct / denominator * denominator ≤ lowerProduct :=
    Int.ediv_mul_le lowerProduct denominator_ne_zero
  have hupper : upperProduct ≤
      MPFIFixedCentered.Interval.ceilDiv upperProduct denominator * denominator :=
    int_le_ceilDiv_mul upperProduct
  constructor
  · change lowerProduct / denominator * denominator ≤ p00
    exact hlower.trans (le_trans (min_le_left _ _) (min_le_left _ _))
  · change lowerProduct / denominator * denominator ≤ p01
    exact hlower.trans (le_trans (min_le_left _ _) (min_le_right _ _))
  · change lowerProduct / denominator * denominator ≤ p10
    exact hlower.trans (le_trans (min_le_right _ _) (min_le_left _ _))
  · change lowerProduct / denominator * denominator ≤ p11
    exact hlower.trans (le_trans (min_le_right _ _) (min_le_right _ _))
  · change p00 ≤
      MPFIFixedCentered.Interval.ceilDiv upperProduct denominator * denominator
    exact (le_trans (le_trans (le_max_left _ _) (le_max_left _ _)) hupper)
  · change p01 ≤
      MPFIFixedCentered.Interval.ceilDiv upperProduct denominator * denominator
    exact (le_trans (le_trans (le_max_right _ _) (le_max_left _ _)) hupper)
  · change p10 ≤
      MPFIFixedCentered.Interval.ceilDiv upperProduct denominator * denominator
    exact (le_trans (le_trans (le_max_left _ _) (le_max_right _ _)) hupper)
  · change p11 ≤
      MPFIFixedCentered.Interval.ceilDiv upperProduct denominator * denominator
    exact (le_trans (le_trans (le_max_right _ _) (le_max_right _ _)) hupper)

theorem fixed_mul_sound {left right : MPFIFixedCentered.Interval} {x y : ℝ}
    (hx : (toRat left).Contains x) (hy : (toRat right).Contains y) :
    (toRat (MPFIFixedCentered.Interval.mul left right)).Contains (x * y) :=
  (MulCertificate.fixed left right).sound hx hy

/-- A dependency-aware square needs a special lower certificate.  The first
branch is used when the input crosses zero; the other two retain a positive
lower endpoint for a sign-definite interval. -/
structure SquareCertificate (input result : MPFIFixedCentered.Interval) : Prop where
  lower : result.lower ≤ 0 ∨
    (0 ≤ input.lower ∧ result.lower * denominator ≤ input.lower * input.lower) ∨
    (input.upper ≤ 0 ∧ result.lower * denominator ≤ input.upper * input.upper)
  upper00 : input.lower * input.lower ≤ result.upper * denominator
  upper01 : input.lower * input.upper ≤ result.upper * denominator
  upper10 : input.upper * input.lower ≤ result.upper * denominator
  upper11 : input.upper * input.upper ≤ result.upper * denominator

theorem SquareCertificate.sound {input result : MPFIFixedCentered.Interval}
    (certificate : SquareCertificate input result) {x : ℝ}
    (hx : (toRat input).Contains x) : (toRat result).Contains (x ^ 2) := by
  rcases hx with ⟨hxLower, hxUpper⟩
  have hx' : (toRat input).Contains x := ⟨hxLower, hxUpper⟩
  have hmul := ExactInterval.mul_contains hx' hx'
  rcases hmul with ⟨_hlower, hupper⟩
  simp only [ExactInterval.mul, toRat, Rat.cast_max, Rat.cast_mul] at hupper
  change x * x ≤
    max (max (scaledReal input.lower * scaledReal input.lower)
      (scaledReal input.lower * scaledReal input.upper))
      (max (scaledReal input.upper * scaledReal input.lower)
        (scaledReal input.upper * scaledReal input.upper)) at hupper
  change scaledReal input.lower ≤ x at hxLower
  change x ≤ scaledReal input.upper at hxUpper
  change scaledReal result.lower ≤ x ^ 2 ∧
    x ^ 2 ≤ scaledReal result.upper
  constructor
  · rcases certificate.lower with hzero | hpositive | hnegative
    · exact (scaled_le_scaled hzero).trans (by simpa using sq_nonneg x)
    · rcases hpositive with ⟨hinput, hlower⟩
      have hinputReal : (0 : ℝ) ≤ scaledReal input.lower := by
        simpa using (scaled_le_scaled hinput)
      have hbase := scaled_mul_lower hlower
      have hsquare : scaledReal input.lower * scaledReal input.lower ≤ x * x := by
        have hsum : 0 ≤ x + scaledReal input.lower :=
          add_nonneg (hinputReal.trans hxLower) hinputReal
        have hproduct := mul_nonneg (sub_nonneg.mpr hxLower) hsum
        nlinarith
      rw [pow_two]
      exact hbase.trans hsquare
    · rcases hnegative with ⟨hinput, hlower⟩
      have hinputReal : scaledReal input.upper ≤ (0 : ℝ) := by
        simpa using (scaled_le_scaled hinput)
      have hbase := scaled_mul_lower hlower
      have hsquare : scaledReal input.upper * scaledReal input.upper ≤ x * x := by
        have hsum : x + scaledReal input.upper ≤ 0 :=
          add_nonpos (hxUpper.trans hinputReal) hinputReal
        have hproduct := mul_nonneg_of_nonpos_of_nonpos
          (sub_nonpos.mpr hxUpper) hsum
        nlinarith
      rw [pow_two]
      exact hbase.trans hsquare
  · rw [pow_two]
    exact hupper.trans <| max_le
      (max_le (scaled_mul_upper certificate.upper00)
        (scaled_mul_upper certificate.upper01))
      (max_le (scaled_mul_upper certificate.upper10)
        (scaled_mul_upper certificate.upper11))

private theorem cross_product_le_max_squares {lower upper : Int}
    (hordered : lower ≤ upper) :
    lower * upper ≤ max (lower * lower) (upper * upper) := by
  by_cases hlower : 0 ≤ lower
  · have hupper : 0 ≤ upper := hlower.trans hordered
    exact (mul_le_mul_of_nonneg_right hordered hupper).trans (le_max_right _ _)
  · have hlower' : lower ≤ 0 := le_of_not_ge hlower
    by_cases hupper : upper ≤ 0
    · exact (mul_le_mul_of_nonpos_left hordered hlower').trans (le_max_left _ _)
    · have hupper' : 0 ≤ upper := le_of_not_ge hupper
      exact (mul_nonpos_of_nonpos_of_nonneg hlower' hupper').trans <|
        (mul_self_nonneg lower).trans (le_max_left _ _)

/-- The dependency-aware executable square supplies its own local semantic
certificate whenever the input interval is ordered. -/
theorem SquareCertificate.fixed (input : MPFIFixedCentered.Interval)
    (hordered : input.lower ≤ input.upper) :
    SquareCertificate input (MPFIFixedCentered.Interval.sqr input) := by
  let lowerSquare := input.lower * input.lower
  let upperSquare := input.upper * input.upper
  let upperProduct := max lowerSquare upperSquare
  have hupper : upperProduct ≤
      MPFIFixedCentered.Interval.ceilDiv upperProduct denominator * denominator :=
    int_le_ceilDiv_mul upperProduct
  have hcross : input.lower * input.upper ≤ upperProduct := by
    exact cross_product_le_max_squares hordered
  constructor
  · by_cases hzero : input.lower ≤ 0 ∧ 0 ≤ input.upper
    · exact Or.inl (by
        simp [MPFIFixedCentered.Interval.sqr, hzero.1, hzero.2])
    · have hsign : 0 ≤ input.lower ∨ input.upper ≤ 0 := by omega
      rcases hsign with hpositive | hnegative
      · have hupperNonnegative : 0 ≤ input.upper := hpositive.trans hordered
        have hnotLower : ¬ input.lower ≤ 0 := by
          intro hlower
          exact hzero ⟨hlower, hupperNonnegative⟩
        apply Or.inr; apply Or.inl
        refine ⟨hpositive, ?_⟩
        have hfloor : min lowerSquare upperSquare / denominator * denominator ≤
            min lowerSquare upperSquare :=
          Int.ediv_mul_le _ denominator_ne_zero
        simpa [MPFIFixedCentered.Interval.sqr, hnotLower,
          lowerSquare, upperSquare] using hfloor.trans (min_le_left _ _)
      · have hlowerNonpositive : input.lower ≤ 0 := hordered.trans hnegative
        have hnotUpper : ¬ 0 ≤ input.upper := by
          intro hupperNonnegative
          exact hzero ⟨hlowerNonpositive, hupperNonnegative⟩
        apply Or.inr; apply Or.inr
        refine ⟨hnegative, ?_⟩
        have hfloor : min lowerSquare upperSquare / denominator * denominator ≤
            min lowerSquare upperSquare :=
          Int.ediv_mul_le _ denominator_ne_zero
        simpa [MPFIFixedCentered.Interval.sqr, hnotUpper,
          lowerSquare, upperSquare] using hfloor.trans (min_le_right _ _)
  · change lowerSquare ≤
      MPFIFixedCentered.Interval.ceilDiv upperProduct denominator * denominator
    exact (le_max_left _ _).trans hupper
  · change input.lower * input.upper ≤
      MPFIFixedCentered.Interval.ceilDiv upperProduct denominator * denominator
    exact hcross.trans hupper
  · change input.upper * input.lower ≤
      MPFIFixedCentered.Interval.ceilDiv upperProduct denominator * denominator
    rw [mul_comm]
    exact hcross.trans hupper
  · change upperSquare ≤
      MPFIFixedCentered.Interval.ceilDiv upperProduct denominator * denominator
    exact (le_max_right _ _).trans hupper

theorem fixed_sqr_sound {input : MPFIFixedCentered.Interval} {x : ℝ}
    (hx : (toRat input).Contains x) :
    (toRat (MPFIFixedCentered.Interval.sqr input)).Contains (x ^ 2) := by
  have hordered : input.lower ≤ input.upper := by
    rcases hx with ⟨hlower, hupper⟩
    change scaledReal input.lower ≤ x at hlower
    change x ≤ scaledReal input.upper at hupper
    by_contra hnot
    have hcast := scaled_lt_scaled (lt_of_not_ge hnot)
    linarith
  exact (SquareCertificate.fixed input hordered).sound hx

/-- Reciprocal certificates store only the sign branch and the two rational
endpoint comparisons.  This avoids reducing Euclidean integer division in a
large surrounding term. -/
structure InvCertificate (input result : MPFIFixedCentered.Interval) : Prop where
  sign : input.upper < 0 ∨ 0 < input.lower
  lower : (result.lower : ℚ) / denominator ≤
    ((input.upper : ℚ) / denominator)⁻¹
  upper : ((input.lower : ℚ) / denominator)⁻¹ ≤
    (result.upper : ℚ) / denominator

theorem InvCertificate.sound {input result : MPFIFixedCentered.Interval}
    (certificate : InvCertificate input result) {x : ℝ}
    (hx : (toRat input).Contains x) : (toRat result).Contains x⁻¹ := by
  let exactResult : RatInterval :=
    ⟨1 / (toRat input).upper, 1 / (toRat input).lower⟩
  have heval : ExactInterval.inv? (toRat input) = some exactResult := by
    rcases certificate.sign with hnegative | hpositive
    · have hnegativeRat : (toRat input).upper < 0 := by
        change (input.upper : ℚ) / denominator < 0
        exact div_neg_of_neg_of_pos (by exact_mod_cast hnegative) (by
          norm_num [denominator, MPFIFixedCentered.scale,
            MPFIFixedCentered.scaleNat, MPFIFixedCentered.precision])
      simp [ExactInterval.inv?, exactResult, hnegativeRat]
    · have hpositiveRat : 0 < (toRat input).lower := by
        change 0 < (input.lower : ℚ) / denominator
        exact div_pos (by exact_mod_cast hpositive) (by
          norm_num [denominator, MPFIFixedCentered.scale,
            MPFIFixedCentered.scaleNat, MPFIFixedCentered.precision])
      simp [ExactInterval.inv?, exactResult, hpositiveRat]
  rcases ExactInterval.inv_contains heval hx with ⟨hlower, hupper⟩
  have hcertificateLower :
      ((((result.lower : ℚ) / denominator : ℚ) : ℝ)) ≤
        (((((input.upper : ℚ) / denominator)⁻¹ : ℚ) : ℝ)) := by
    exact_mod_cast certificate.lower
  have hcertificateUpper :
      (((((input.lower : ℚ) / denominator)⁻¹ : ℚ) : ℝ)) ≤
        ((((result.upper : ℚ) / denominator : ℚ) : ℝ)) := by
    exact_mod_cast certificate.upper
  constructor
  · have h := hlower
    simp only [exactResult, toRat, one_div] at h
    exact hcertificateLower.trans h
  · have h := hupper
    simp only [exactResult, toRat, one_div] at h
    exact h.trans hcertificateUpper

/-- A successful executable reciprocal supplies the two exact rational
endpoint comparisons required by `InvCertificate`. -/
theorem InvCertificate.fixed_of_eval {input result : MPFIFixedCentered.Interval}
    (evaluated : MPFIFixedCentered.Interval.inv? input = some result)
    (hordered : input.lower ≤ input.upper) :
    InvCertificate input result := by
  have hscaleRat : (0 : ℚ) < (denominator : ℚ) := by
    norm_num [denominator, MPFIFixedCentered.scale,
      MPFIFixedCentered.scaleNat, MPFIFixedCentered.precision]
  unfold MPFIFixedCentered.Interval.inv? at evaluated
  split at evaluated
  · rename_i hpositive
    simp only [Option.some.injEq] at evaluated
    subst result
    have hlowerPositive : (0 : Int) < input.lower := hpositive
    have hupperPositive : (0 : Int) < input.upper :=
      lt_of_lt_of_le hlowerPositive hordered
    have hlowerRat : (0 : ℚ) < (input.lower : ℚ) := by exact_mod_cast hlowerPositive
    have hupperRat : (0 : ℚ) < (input.upper : ℚ) := by exact_mod_cast hupperPositive
    refine ⟨Or.inr hpositive, ?_, ?_⟩
    · rw [inv_div]
      apply (div_le_div_iff₀ hscaleRat hupperRat).2
      have hfloor := Int.ediv_mul_le MPFIFixedCentered.scaleSquared
        (Int.ne_of_gt hupperPositive)
      exact_mod_cast hfloor
    · rw [inv_div]
      apply (div_le_div_iff₀ hlowerRat hscaleRat).2
      have hceil := int_le_ceilDiv_mul_of_ne_zero
        MPFIFixedCentered.scaleSquared input.lower (Int.ne_of_gt hlowerPositive)
      exact_mod_cast hceil
  · split at evaluated
    · rename_i hnotPositive hnegative
      simp only [Option.some.injEq] at evaluated
      subst result
      have hupperNegative : input.upper < 0 := hnegative
      have hlowerNegative : input.lower < 0 := lt_of_le_of_lt hordered hupperNegative
      have hnegUpperRat : (0 : ℚ) < (-input.upper : Int) := by
        exact_mod_cast (neg_pos.mpr hupperNegative)
      have hnegLowerRat : (0 : ℚ) < (-input.lower : Int) := by
        exact_mod_cast (neg_pos.mpr hlowerNegative)
      refine ⟨Or.inl hnegative, ?_, ?_⟩
      · rw [inv_div]
        have hcore :
            ((MPFIFixedCentered.Interval.floorDiv
                (-MPFIFixedCentered.scaleSquared) (-input.upper) : Int) : ℚ) /
                denominator ≤
              (-(denominator : ℚ)) / (-input.upper : Int) := by
          apply (div_le_div_iff₀ hscaleRat hnegUpperRat).2
          have hfloor := Int.ediv_mul_le (-MPFIFixedCentered.scaleSquared)
            (Int.ne_of_gt (neg_pos.mpr hupperNegative))
          exact_mod_cast hfloor
        simpa only [Int.cast_neg, neg_div_neg_eq] using hcore
      · rw [inv_div]
        have hcore :
            (-(denominator : ℚ)) / (-input.lower : Int) ≤
              ((MPFIFixedCentered.Interval.ceilDiv
                (-MPFIFixedCentered.scaleSquared) (-input.lower) : Int) : ℚ) /
                denominator := by
          apply (div_le_div_iff₀ hnegLowerRat hscaleRat).2
          have hceil := int_le_ceilDiv_mul_of_ne_zero
            (-MPFIFixedCentered.scaleSquared) (-input.lower)
            (Int.ne_of_gt (neg_pos.mpr hlowerNegative))
          exact_mod_cast hceil
        simpa only [Int.cast_neg, neg_div_neg_eq] using hcore
    · simp_all

theorem fixed_inv_sound {input result : MPFIFixedCentered.Interval} {x : ℝ}
    (evaluated : MPFIFixedCentered.Interval.inv? input = some result)
    (hx : (toRat input).Contains x) : (toRat result).Contains x⁻¹ := by
  have hordered : input.lower ≤ input.upper := by
    rcases hx with ⟨hlower, hupper⟩
    change scaledReal input.lower ≤ x at hlower
    change x ≤ scaledReal input.upper at hupper
    by_contra hnot
    have hcast := scaled_lt_scaled (lt_of_not_ge hnot)
    linarith
  exact (InvCertificate.fixed_of_eval evaluated hordered).sound hx

/-- A semantic value paired with a fixed interval.  Generated SSA terms
compose these objects; opaque step declarations preserve sharing. -/
structure CertifiedValue {α : Type} (value : α → ℝ) where
  interval : MPFIFixedCentered.Interval
  encloses : ∀ input, (toRat interval).Contains (value input)

namespace CertifiedValue

/-- An SSA addition with a locally opaque fixed-arithmetic equality. -/
def addFixedStep {α : Type} {left right : α → ℝ}
    (a : CertifiedValue left) (b : CertifiedValue right)
    (result : MPFIFixedCentered.Interval)
    (_evaluated : MPFIFixedCentered.Interval.add a.interval b.interval = result) :
    CertifiedValue (fun input => left input + right input) := by
  subst result
  exact ⟨_, fun input => fixed_add_sound (a.encloses input) (b.encloses input)⟩

/-- An SSA negation with a locally opaque fixed-arithmetic equality. -/
def negFixedStep {α : Type} {value : α → ℝ} (a : CertifiedValue value)
    (result : MPFIFixedCentered.Interval)
    (_evaluated : MPFIFixedCentered.Interval.neg a.interval = result) :
    CertifiedValue (fun input => -value input) := by
  subst result
  exact ⟨_, fun input => fixed_neg_sound (a.encloses input)⟩

/-- An SSA multiplication with a locally opaque fixed-arithmetic equality.
The equality is normally `by rfl` in a small generated declaration. -/
def mulFixedStep {α : Type} {left right : α → ℝ}
    (a : CertifiedValue left) (b : CertifiedValue right)
    (result : MPFIFixedCentered.Interval)
    (_evaluated : MPFIFixedCentered.Interval.mul a.interval b.interval = result) :
    CertifiedValue (fun input => left input * right input) := by
  subst result
  exact ⟨_, fun input => fixed_mul_sound (a.encloses input) (b.encloses input)⟩

/-- Dependency-aware fixed square with a local opaque result equality. -/
def sqrFixedStep {α : Type} {value : α → ℝ} (a : CertifiedValue value)
    (result : MPFIFixedCentered.Interval)
    (_evaluated : MPFIFixedCentered.Interval.sqr a.interval = result) :
    CertifiedValue (fun input => (value input) ^ 2) := by
  subst result
  exact ⟨_, fun input => fixed_sqr_sound (a.encloses input)⟩

/-- Fixed reciprocal with the successful local evaluator equality retained. -/
def invFixedStep {α : Type} {value : α → ℝ} (a : CertifiedValue value)
    (result : MPFIFixedCentered.Interval)
    (evaluated : MPFIFixedCentered.Interval.inv? a.interval = some result) :
    CertifiedValue (fun input => (value input)⁻¹) :=
  ⟨result, fun input => fixed_inv_sound evaluated (a.encloses input)⟩

def add {α : Type} {left right : α → ℝ}
    (a : CertifiedValue left) (b : CertifiedValue right)
    (result : MPFIFixedCentered.Interval)
    (certificate : AddCertificate a.interval b.interval result) :
    CertifiedValue (fun input => left input + right input) :=
  ⟨result, fun input => certificate.sound (a.encloses input) (b.encloses input)⟩

def neg {α : Type} {value : α → ℝ} (a : CertifiedValue value)
    (result : MPFIFixedCentered.Interval)
    (certificate : NegCertificate a.interval result) :
    CertifiedValue (fun input => -value input) :=
  ⟨result, fun input => certificate.sound (a.encloses input)⟩

def mul {α : Type} {left right : α → ℝ}
    (a : CertifiedValue left) (b : CertifiedValue right)
    (result : MPFIFixedCentered.Interval)
    (certificate : MulCertificate a.interval b.interval result) :
    CertifiedValue (fun input => left input * right input) :=
  ⟨result, fun input => certificate.sound (a.encloses input) (b.encloses input)⟩

def sqr {α : Type} {value : α → ℝ} (a : CertifiedValue value)
    (result : MPFIFixedCentered.Interval)
    (certificate : SquareCertificate a.interval result) :
    CertifiedValue (fun input => (value input) ^ 2) :=
  ⟨result, fun input => certificate.sound (a.encloses input)⟩

def inv {α : Type} {value : α → ℝ} (a : CertifiedValue value)
    (result : MPFIFixedCentered.Interval)
    (certificate : InvCertificate a.interval result) :
    CertifiedValue (fun input => (value input)⁻¹) :=
  ⟨result, fun input => certificate.sound (a.encloses input)⟩

end CertifiedValue

/-! ## AD2-level sharing

The primitive interval relation can be lifted once to the six-component AD2
product rule.  A generated trace may therefore expose one opaque equality per
AD2 instruction instead of one proof object per endpoint multiplication. -/

/-- Pure algebraic second jet.  This records the six exact quantities whose
interval counterparts are propagated by `MPFIFixedCentered.AD2`. -/
structure ExactAD2 (α : Type) where
  v : α → ℝ
  n : α → ℝ
  x : α → ℝ
  nn : α → ℝ
  nx : α → ℝ
  xx : α → ℝ

namespace ExactAD2

def add {α : Type} (a b : ExactAD2 α) : ExactAD2 α where
  v input := a.v input + b.v input
  n input := a.n input + b.n input
  x input := a.x input + b.x input
  nn input := a.nn input + b.nn input
  nx input := a.nx input + b.nx input
  xx input := a.xx input + b.xx input

def neg {α : Type} (a : ExactAD2 α) : ExactAD2 α where
  v input := -a.v input
  n input := -a.n input
  x input := -a.x input
  nn input := -a.nn input
  nx input := -a.nx input
  xx input := -a.xx input

noncomputable def inv {α : Type} (a : ExactAD2 α) : ExactAD2 α where
  v input := (a.v input)⁻¹
  n input := -(a.n input * ((a.v input)⁻¹) ^ 2)
  x input := -(a.x input * ((a.v input)⁻¹) ^ 2)
  nn input := ((a.n input) ^ 2 * (((a.v input)⁻¹) ^ 2 * (a.v input)⁻¹)) * 2 -
    a.nn input * ((a.v input)⁻¹) ^ 2
  nx input := ((a.n input * a.x input) *
      (((a.v input)⁻¹) ^ 2 * (a.v input)⁻¹)) * 2 -
    a.nx input * ((a.v input)⁻¹) ^ 2
  xx input := ((a.x input) ^ 2 * (((a.v input)⁻¹) ^ 2 * (a.v input)⁻¹)) * 2 -
    a.xx input * ((a.v input)⁻¹) ^ 2

def mul {α : Type} (a b : ExactAD2 α) : ExactAD2 α where
  v input := a.v input * b.v input
  n input := a.n input * b.v input + a.v input * b.n input
  x input := a.x input * b.v input + a.v input * b.x input
  nn input := (a.nn input * b.v input + (a.n input * b.n input) * 2) +
    a.v input * b.nn input
  nx input := ((a.nx input * b.v input + a.n input * b.x input) +
    a.x input * b.n input) + a.v input * b.nx input
  xx input := (a.xx input * b.v input + (a.x input * b.x input) * 2) +
    a.v input * b.xx input

noncomputable def div {α : Type} (a b : ExactAD2 α) : ExactAD2 α :=
  ExactAD2.mul a (inv b)

end ExactAD2

/-- Six simultaneous semantic enclosure facts for a fixed AD2 value. -/
structure CertifiedAD2 {α : Type} (jet : ExactAD2 α) where
  intervals : MPFIFixedCentered.AD2
  v : ∀ input, (toRat intervals.v).Contains (jet.v input)
  n : ∀ input, (toRat intervals.n).Contains (jet.n input)
  x : ∀ input, (toRat intervals.x).Contains (jet.x input)
  nn : ∀ input, (toRat intervals.nn).Contains (jet.nn input)
  nx : ∀ input, (toRat intervals.nx).Contains (jet.nx input)
  xx : ∀ input, (toRat intervals.xx).Contains (jet.xx input)

namespace CertifiedAD2

private theorem two_contains :
    (toRat (MPFIFixedCentered.Interval.pointRaw (2 * MPFIFixedCentered.scale))).Contains
      (2 : ℝ) := by
  norm_num [RatInterval.Contains, toRat, MPFIFixedCentered.Interval.pointRaw,
    denominator, MPFIFixedCentered.scale, MPFIFixedCentered.scaleNat,
    MPFIFixedCentered.precision]

noncomputable def addFixed {α : Type} {aJet bJet : ExactAD2 α}
    (a : CertifiedAD2 aJet) (b : CertifiedAD2 bJet) :
    CertifiedAD2 (ExactAD2.add aJet bJet) where
  intervals := MPFIFixedCentered.AD2.add a.intervals b.intervals
  v input := fixed_add_sound (a.v input) (b.v input)
  n input := fixed_add_sound (a.n input) (b.n input)
  x input := fixed_add_sound (a.x input) (b.x input)
  nn input := fixed_add_sound (a.nn input) (b.nn input)
  nx input := fixed_add_sound (a.nx input) (b.nx input)
  xx input := fixed_add_sound (a.xx input) (b.xx input)

noncomputable def negFixed {α : Type} {aJet : ExactAD2 α}
    (a : CertifiedAD2 aJet) : CertifiedAD2 (ExactAD2.neg aJet) where
  intervals := MPFIFixedCentered.AD2.neg a.intervals
  v input := fixed_neg_sound (a.v input)
  n input := fixed_neg_sound (a.n input)
  x input := fixed_neg_sound (a.x input)
  nn input := fixed_neg_sound (a.nn input)
  nx input := fixed_neg_sound (a.nx input)
  xx input := fixed_neg_sound (a.xx input)

noncomputable def addFixedStep {α : Type} {aJet bJet : ExactAD2 α}
    (a : CertifiedAD2 aJet) (b : CertifiedAD2 bJet)
    (result : MPFIFixedCentered.AD2)
    (_evaluated : MPFIFixedCentered.AD2.add a.intervals b.intervals = result) :
    CertifiedAD2 (ExactAD2.add aJet bJet) := by
  subst result
  exact addFixed a b

noncomputable def negFixedStep {α : Type} {aJet : ExactAD2 α}
    (a : CertifiedAD2 aJet) (result : MPFIFixedCentered.AD2)
    (_evaluated : MPFIFixedCentered.AD2.neg a.intervals = result) :
    CertifiedAD2 (ExactAD2.neg aJet) := by
  subst result
  exact negFixed a

private noncomputable def checkedInverse {α : Type} {aJet : ExactAD2 α}
    (a : CertifiedAD2 aJet) (result : MPFIFixedCentered.AD2)
    (evaluated : MPFIFixedCentered.AD2.inv? a.intervals = some result) :
    { c : CertifiedAD2 (ExactAD2.inv aJet) // c.intervals = result } := by
  unfold MPFIFixedCentered.AD2.inv? at evaluated
  cases hinverse : MPFIFixedCentered.Interval.inv? a.intervals.v with
  | none => simp [hinverse] at evaluated
  | some inverse =>
      simp [hinverse] at evaluated
      subst result
      let inverse2 := MPFIFixedCentered.Interval.sqr inverse
      let inverse3 := MPFIFixedCentered.Interval.mul inverse2 inverse
      refine ⟨⟨{
        v := inverse
        n := MPFIFixedCentered.Interval.neg <|
          MPFIFixedCentered.Interval.mul a.intervals.n inverse2
        x := MPFIFixedCentered.Interval.neg <|
          MPFIFixedCentered.Interval.mul a.intervals.x inverse2
        nn := MPFIFixedCentered.Interval.sub
          (MPFIFixedCentered.Interval.mul
            (MPFIFixedCentered.Interval.mul
              (MPFIFixedCentered.Interval.sqr a.intervals.n) inverse3)
            (MPFIFixedCentered.Interval.pointRaw (2 * MPFIFixedCentered.scale)))
          (MPFIFixedCentered.Interval.mul a.intervals.nn inverse2)
        nx := MPFIFixedCentered.Interval.sub
          (MPFIFixedCentered.Interval.mul
            (MPFIFixedCentered.Interval.mul
              (MPFIFixedCentered.Interval.mul a.intervals.n a.intervals.x) inverse3)
            (MPFIFixedCentered.Interval.pointRaw (2 * MPFIFixedCentered.scale)))
          (MPFIFixedCentered.Interval.mul a.intervals.nx inverse2)
        xx := MPFIFixedCentered.Interval.sub
          (MPFIFixedCentered.Interval.mul
            (MPFIFixedCentered.Interval.mul
              (MPFIFixedCentered.Interval.sqr a.intervals.x) inverse3)
            (MPFIFixedCentered.Interval.pointRaw (2 * MPFIFixedCentered.scale)))
          (MPFIFixedCentered.Interval.mul a.intervals.xx inverse2)
      }, ?_, ?_, ?_, ?_, ?_, ?_⟩, rfl⟩
      · intro input
        exact fixed_inv_sound hinverse (a.v input)
      · intro input
        exact fixed_neg_sound <| fixed_mul_sound (a.n input) <|
          fixed_sqr_sound (fixed_inv_sound hinverse (a.v input))
      · intro input
        exact fixed_neg_sound <| fixed_mul_sound (a.x input) <|
          fixed_sqr_sound (fixed_inv_sound hinverse (a.v input))
      · intro input
        exact fixed_sub_sound
          (fixed_mul_sound
            (fixed_mul_sound
              (fixed_sqr_sound (a.n input))
              (fixed_mul_sound
                (fixed_sqr_sound (fixed_inv_sound hinverse (a.v input)))
                (fixed_inv_sound hinverse (a.v input))))
            two_contains)
          (fixed_mul_sound (a.nn input)
            (fixed_sqr_sound (fixed_inv_sound hinverse (a.v input))))
      · intro input
        exact fixed_sub_sound
          (fixed_mul_sound
            (fixed_mul_sound
              (fixed_mul_sound (a.n input) (a.x input))
              (fixed_mul_sound
                (fixed_sqr_sound (fixed_inv_sound hinverse (a.v input)))
                (fixed_inv_sound hinverse (a.v input))))
            two_contains)
          (fixed_mul_sound (a.nx input)
            (fixed_sqr_sound (fixed_inv_sound hinverse (a.v input))))
      · intro input
        exact fixed_sub_sound
          (fixed_mul_sound
            (fixed_mul_sound
              (fixed_sqr_sound (a.x input))
              (fixed_mul_sound
                (fixed_sqr_sound (fixed_inv_sound hinverse (a.v input)))
                (fixed_inv_sound hinverse (a.v input))))
            two_contains)
          (fixed_mul_sound (a.xx input)
            (fixed_sqr_sound (fixed_inv_sound hinverse (a.v input))))

/-- Generic soundness of the fixed six-component reciprocal rule. -/
noncomputable def invFixed {α : Type} {aJet : ExactAD2 α}
    (a : CertifiedAD2 aJet) (result : MPFIFixedCentered.AD2)
    (evaluated : MPFIFixedCentered.AD2.inv? a.intervals = some result) :
    CertifiedAD2 (ExactAD2.inv aJet) :=
  (checkedInverse a result evaluated).val

theorem invFixed_intervals {α : Type} {aJet : ExactAD2 α}
    (a : CertifiedAD2 aJet) (result : MPFIFixedCentered.AD2)
    (evaluated : MPFIFixedCentered.AD2.inv? a.intervals = some result) :
    (a.invFixed result evaluated).intervals = result :=
  (checkedInverse a result evaluated).property

noncomputable def invFixedStep {α : Type} {aJet : ExactAD2 α}
    (a : CertifiedAD2 aJet) (result : MPFIFixedCentered.AD2)
    (evaluated : MPFIFixedCentered.AD2.inv? a.intervals = some result) :
    CertifiedAD2 (ExactAD2.inv aJet) :=
  invFixed a result evaluated

/-- Generic soundness of the complete six-component AD2 product rule. -/
noncomputable def mulFixed {α : Type} {aJet bJet : ExactAD2 α}
    (a : CertifiedAD2 aJet) (b : CertifiedAD2 bJet) :
    CertifiedAD2 (ExactAD2.mul aJet bJet) where
  intervals := MPFIFixedCentered.AD2.mul a.intervals b.intervals
  v input := fixed_mul_sound (a.v input) (b.v input)
  n input := fixed_add_sound
    (fixed_mul_sound (a.n input) (b.v input))
    (fixed_mul_sound (a.v input) (b.n input))
  x input := fixed_add_sound
    (fixed_mul_sound (a.x input) (b.v input))
    (fixed_mul_sound (a.v input) (b.x input))
  nn input := fixed_add_sound
    (fixed_add_sound
      (fixed_mul_sound (a.nn input) (b.v input))
      (fixed_mul_sound
        (fixed_mul_sound (a.n input) (b.n input)) two_contains))
    (fixed_mul_sound (a.v input) (b.nn input))
  nx input := fixed_add_sound
    (fixed_add_sound
      (fixed_add_sound
        (fixed_mul_sound (a.nx input) (b.v input))
        (fixed_mul_sound (a.n input) (b.x input)))
      (fixed_mul_sound (a.x input) (b.n input)))
    (fixed_mul_sound (a.v input) (b.nx input))
  xx input := fixed_add_sound
    (fixed_add_sound
      (fixed_mul_sound (a.xx input) (b.v input))
      (fixed_mul_sound
        (fixed_mul_sound (a.x input) (b.x input)) two_contains))
    (fixed_mul_sound (a.v input) (b.xx input))

/-- AD2-level SSA sharing boundary.  The generated proof is one local
equality, normally closed by `rfl`; all 34 interval corner obligations of the
product rule are discharged by `mulFixed`. -/
noncomputable def mulFixedStep {α : Type} {aJet bJet : ExactAD2 α}
    (a : CertifiedAD2 aJet) (b : CertifiedAD2 bJet)
    (result : MPFIFixedCentered.AD2)
    (_evaluated : MPFIFixedCentered.AD2.mul a.intervals b.intervals = result) :
    CertifiedAD2 (ExactAD2.mul aJet bJet) := by
  subst result
  exact mulFixed a b

noncomputable def divFixedStep {α : Type} {aJet bJet : ExactAD2 α}
    (a : CertifiedAD2 aJet) (b : CertifiedAD2 bJet)
    (result : MPFIFixedCentered.AD2)
    (evaluated : MPFIFixedCentered.AD2.div? a.intervals b.intervals = some result) :
    CertifiedAD2 (ExactAD2.div aJet bJet) := by
  unfold MPFIFixedCentered.AD2.div? at evaluated
  cases hinverse : MPFIFixedCentered.AD2.inv? b.intervals with
  | none => simp [hinverse] at evaluated
  | some inverse =>
      simp [hinverse] at evaluated
      subst result
      exact mulFixed a (invFixedStep b inverse hinverse)

end CertifiedAD2

end BryantVerification.MPFIKernel.MPFICompactCertificate
