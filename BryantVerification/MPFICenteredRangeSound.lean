import BryantVerification.MPFICompactCertificateCore

/-! Real enclosures for the outward-rounded centered Taylor combination used by p96. -/

namespace BryantVerification.MPFIKernel.MPFICompactCertificate
open MPFIFixedCentered MPFIEvaluator

theorem fixed_half_sound {i : Interval} {x : ℝ} (hx : (toRat i).Contains x) :
    (toRat (Interval.half i)).Contains (x / 2) := by
  have hd : 0 < (denominator : ℝ) := by norm_num [denominator, scale, scaleNat, precision]
  have hl : (i.lower / 2 : Int) * 2 ≤ i.lower := Int.ediv_mul_le _ (by decide)
  have hu : i.upper ≤ -( -i.upper / 2 : Int) * 2 := by
    simpa using neg_le_neg (Int.ediv_mul_le (-i.upper) (by decide : (2 : Int) ≠ 0))
  have hl' : ((i.lower / 2 : Int) : ℝ) * 2 ≤ i.lower := by exact_mod_cast hl
  have hu' : (i.upper : ℝ) ≤ ((-(-i.upper / 2) : Int) : ℝ) * 2 := by exact_mod_cast hu
  simp only [RatInterval.Contains, toRat, Interval.half, Interval.floorDiv,
    Interval.ceilDiv, Rat.cast_div, Rat.cast_intCast] at hx ⊢
  constructor
  · apply (div_le_iff₀ hd).mpr
    linarith [(div_le_iff₀ hd).mp hx.1]
  · apply (le_div_iff₀ hd).mpr
    linarith [(le_div_iff₀ hd).mp hx.2]

/-- Enclosure of the Taylor value from the midpoint jet, the three Hessian entries
at the remainder point and the two displacements. The quadratic intervals are the
dependency-aware squares and product computed by the replay. -/
theorem centeredRange_contains {full mid : AD2} {dn dc : Interval}
    {v vn vc vnn vnc vcc n c : ℝ}
    (hv : (toRat mid.v).Contains v) (hn : (toRat mid.n).Contains vn)
    (hc : (toRat mid.x).Contains vc) (hnn : (toRat full.nn).Contains vnn)
    (hnc : (toRat full.nx).Contains vnc) (hcc : (toRat full.xx).Contains vcc)
    (hdn : (toRat dn).Contains n) (hdc : (toRat dc).Contains c) :
    (toRat (centeredRange full mid dn dc (Interval.sqr dn) (Interval.sqr dc) (Interval.mul dn dc))).Contains
      ((v + (vn * n + vc * c)) +
        (vnn * n ^ 2 / 2 + (vnc * (n * c) + vcc * c ^ 2 / 2))) :=
  fixed_add_sound
    (fixed_add_sound hv (fixed_add_sound (fixed_mul_sound hn hdn) (fixed_mul_sound hc hdc)))
    (fixed_add_sound (fixed_half_sound (fixed_mul_sound hnn (fixed_sqr_sound hdn)))
      (fixed_add_sound (fixed_mul_sound hnc (fixed_mul_sound hdn hdc))
        (fixed_half_sound (fixed_mul_sound hcc (fixed_sqr_sound hdc)))))

open MPFIRowFormat

private theorem fixed_dyadic_ratio (m : Int) {k : Nat} (hk : k ≤ precision) :
    (m : ℚ) / 2 ^ k = ((m * 2 ^ (precision - k) : Int) : ℚ) / 2 ^ precision := by
  have hp : (2 : ℚ) ^ precision = 2 ^ (precision - k) * 2 ^ k := by
    rw [← pow_add, Nat.sub_add_cancel hk]
  rw [hp]
  push_cast
  field_simp

/-- A successful fixed decoding agrees with the exact rational semantics of a supported row word. -/
theorem binary64Fixed_toRat {bits : Nat} {raw : Int} (hs : SupportedBinary64 bits)
    (h : binary64Fixed? bits = some raw) :
    binary64Rat bits = (raw : ℚ) / 2 ^ precision := by
  let e := (bits / 2 ^ 52) % 2 ^ 11
  let frac := bits % 2 ^ 52
  let m : Int := if bits / 2 ^ 63 = 0 then (2 ^ 52 + frac : Nat) else -((2 ^ 52 + frac : Nat) : Int)
  have he : e ≤ 1075 := hs.2
  have hexp : e < 2047 := by omega
  change (if e = 0 then (if frac = 0 then some 0 else none)
    else if decide (e < 2 ^ 11 - 1) && decide (1075 ≤ e + precision)
      then some (m * 2 ^ (e + precision - 1075)) else none) = some raw at h
  change (if 1075 < e then (⟨0, 0⟩ : ScaledDyadic)
    else ⟨if bits / 2 ^ 63 = 0 then ((if e = 0 then frac else 2 ^ 52 + frac : Nat) : Int)
          else -((if e = 0 then frac else 2 ^ 52 + frac : Nat) : Int),
        if e = 0 then 1074 else 1075 - e⟩).toRat = _
  rw [ite_eq_right (not_lt.mpr he)]
  by_cases hz : e = 0
  · rw [ite_eq_left hz] at h
    by_cases hf : frac = 0
    · have hraw : raw = 0 := by simpa [hf] using h.symm
      simp [hz, hf, hraw, ScaledDyadic.toRat]
    · simp [hf] at h
  · by_cases hk : 1075 ≤ e + precision
    · have hraw : raw = m * 2 ^ (e + precision - 1075) := by
        simpa [hz, hexp, hk] using h.symm
      simp only [ite_eq_right hz, ScaledDyadic.toRat]
      change (m : ℚ) / 2 ^ (1075 - e) = _
      rw [hraw, ← show precision - (1075 - e) = e + precision - 1075 by omega]
      exact fixed_dyadic_ratio m (by omega)
    · simp [hz, hk] at h

/-- A successful endpoint comparison carries a real enclosure into the stored binary64 bounds. -/
theorem intervalFitsBitsB_contains {i : Interval} {lo hi : Nat} {x : ℝ}
    (hlo : SupportedBinary64 lo) (hhi : SupportedBinary64 hi)
    (hfit : intervalFitsBitsB i lo hi = true) (hx : (toRat i).Contains x) :
    (⟨binary64Rat lo, binary64Rat hi⟩ : RatInterval).Contains x := by
  cases hL : binary64Fixed? lo with
  | none => simp [intervalFitsBitsB, hL] at hfit
  | some l =>
    cases hH : binary64Fixed? hi with
    | none => simp [intervalFitsBitsB, hL, hH] at hfit
    | some u =>
      simp only [intervalFitsBitsB, hL, hH, Bool.and_eq_true, decide_eq_true_eq] at hfit
      have hd : (0 : ℝ) < (2 : ℝ) ^ precision := by positivity
      have hl' : (l : ℝ) ≤ i.lower := by exact_mod_cast hfit.1
      have hu' : (i.upper : ℝ) ≤ u := by exact_mod_cast hfit.2
      have hrat : (denominator : ℝ) = (2 : ℝ)^precision := by norm_num [denominator, scale, scaleNat, precision]
      simp only [RatInterval.Contains, toRat, Rat.cast_div, Rat.cast_intCast, hrat] at hx
      simp only [RatInterval.Contains, binary64Fixed_toRat hlo hL, binary64Fixed_toRat hhi hH,
        Rat.cast_div, Rat.cast_intCast, Rat.cast_pow, Rat.cast_ofNat]
      exact ⟨((div_le_div_iff_of_pos_right hd).mpr hl').trans hx.1,
        hx.2.trans ((div_le_div_iff_of_pos_right hd).mpr hu')⟩
end BryantVerification.MPFIKernel.MPFICompactCertificate
