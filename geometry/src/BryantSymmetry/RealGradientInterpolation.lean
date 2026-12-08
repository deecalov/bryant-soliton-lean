import BryantSymmetry.LsixProducts

noncomputable section
open MeasureTheory LineDeriv
open scoped ENNReal LineDeriv
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E]

private theorem six_six_three : (6 : ℝ≥0∞).HolderTriple 6 3 := by
  constructor
  apply (ENNReal.toReal_eq_toReal_iff' (by finiteness) (by finiteness)).mp
  rw [ENNReal.toReal_add (by finiteness) (by finiteness)]
  norm_num

private theorem six_fourths_three_one : ((6 : ℝ≥0∞) / 4).HolderTriple 3 1 := by
  have hn : (6 : ℝ≥0∞) / 4 ≠ 0 := ENNReal.div_ne_zero.mpr ⟨by norm_num, by norm_num⟩
  constructor
  apply (ENNReal.toReal_eq_toReal_iff' (by finiteness) (by finiteness)).mp
  rw [ENNReal.toReal_add (by finiteness) (by finiteness)]
  norm_num

/-- L6 interpolation from an actual integration-by-parts identity and
two applications of Holder, with no analytic estimate as a premise. -/
theorem real_schwartz_gradient_square (f : SchwartzMap E ℝ) (m : E) :
    lpNorm (∂_{m} f : SchwartzMap E ℝ) 6 volume ^ 2 ≤
      5 * lpNorm f 6 volume * lpNorm (∂_{m} (∂_{m} f) : SchwartzMap E ℝ) 6 volume := by
  let := six_six_three
  let := six_fourths_three_one
  let g : SchwartzMap E ℝ := ∂_{m} f
  let h : SchwartzMap E ℝ := ∂_{m} g
  let w := schwartzPositivePower g 3
  let fh := schwartzProduct f h
  have hfh : MemLp (fh : E → ℝ) 3 volume := (h.memLp 6 volume).mul (f.memLp 6 volume)
  have hprod := lpNorm_holder_real (w.memLp ((6 : ℝ≥0∞) / 4) volume) hfh (r := 1)
  have hprod2 := lpNorm_holder_real (f.memLp 6 volume) (h.memLp 6 volume) (r := 3)
  have hw : lpNorm w ((6 : ℝ≥0∞) / 4) volume = lpNorm g 6 volume ^ 4 := by
    have he : (w : E → ℝ) = (fun x => g x ^ 4) := by
      funext x; exact schwartzPositivePower_apply g 3 x
    rw [he]
    exact lpNorm_pow_four_six_fourths (g.memLp 6 volume).aestronglyMeasurable
  have hm : lpNorm g 6 volume ^ 6 = ∫ x, g x ^ 6 := by
    rw [lpNorm_sixth_moment (g.memLp 6 volume).aestronglyMeasurable]
    apply integral_congr_ae
    filter_upwards [] with x
    rw [Real.norm_eq_abs, pow_abs, abs_of_nonneg (by positivity : 0 ≤ g x ^ 6)]
  have hid : lpNorm g 6 volume ^ 6 = -5 * ∫ x, f x * g x ^ 4 * h x := by
    rw [hm]; exact schwartz_sixth_gradient_identity f m
  have hmoment : lpNorm g 6 volume ^ 6 ≤
      5 * (lpNorm g 6 volume ^ 4 * (lpNorm f 6 volume * lpNorm h 6 volume)) := by
    calc
      lpNorm g 6 volume ^ 6 = |-5 * ∫ x, f x * g x ^ 4 * h x| := by
        rw [← hid, abs_of_nonneg (by positivity)]
      _ = 5 * |∫ x, f x * g x ^ 4 * h x| := by rw [abs_mul]; norm_num
      _ ≤ 5 * ∫ x, |f x * g x ^ 4 * h x| :=
        mul_le_mul_of_nonneg_left abs_integral_le_integral_abs (by norm_num)
      _ = 5 * lpNorm ((w : E → ℝ) * (fh : E → ℝ)) 1 volume := by
        rw [lpNorm_one_eq_integral_norm
          ((w.memLp ((6 : ℝ≥0∞) / 4) volume).aestronglyMeasurable.mul hfh.aestronglyMeasurable)]
        congr 1
        apply integral_congr_ae
        filter_upwards [] with x
        simp only [Pi.mul_apply, Real.norm_eq_abs, w, fh, schwartzPositivePower_apply,
          schwartzProduct_apply]
        congr 1; ring
      _ ≤ _ := by
        rw [hw] at hprod
        have hh := hprod.trans (mul_le_mul_of_nonneg_left hprod2 (by positivity))
        exact mul_le_mul_of_nonneg_left hh (by norm_num)
  by_cases hg : lpNorm g 6 volume = 0
  · change lpNorm g 6 volume ^ 2 ≤ 5 * lpNorm f 6 volume * lpNorm h 6 volume
    have hpos : 0 ≤ 5 * lpNorm f 6 volume * lpNorm h 6 volume :=
      mul_nonneg (mul_nonneg (by norm_num) lpNorm_nonneg) lpNorm_nonneg
    simpa only [hg, ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true, zero_pow] using hpos
  · have hp : 0 < lpNorm g 6 volume ^ 4 := pow_pos (lt_of_le_of_ne lpNorm_nonneg (Ne.symm hg)) _
    apply (mul_le_mul_iff_right₀ hp).mp
    nlinarith only [hmoment]

theorem real_schwartz_gradient_epsilon (f : SchwartzMap E ℝ) (m : E)
    {ε : ℝ} (hε : 0 < ε) :
    lpNorm (∂_{m} f : SchwartzMap E ℝ) 6 volume ≤
      ε * lpNorm (∂_{m} (∂_{m} f) : SchwartzMap E ℝ) 6 volume +
        (5 / (4 * ε)) * lpNorm f 6 volume := by
  have h := real_schwartz_gradient_square f m
  have ht : 0 < 4 * ε := by positivity
  have he : (5 / (4 * ε)) * (4 * ε) = 5 := div_mul_cancel₀ _ ht.ne'
  have hh := sq_nonneg (ε * lpNorm (∂_{m} (∂_{m} f) : SchwartzMap E ℝ) 6 volume -
    (5 / (4 * ε)) * lpNorm f 6 volume)
  have hF : 0 ≤ lpNorm f 6 volume := lpNorm_nonneg
  have hD : 0 ≤ lpNorm (∂_{m} (∂_{m} f) : SchwartzMap E ℝ) 6 volume := lpNorm_nonneg
  have hG : 0 ≤ lpNorm (∂_{m} f : SchwartzMap E ℝ) 6 volume := lpNorm_nonneg
  have hc : 0 ≤ 5 / (4 * ε) := by positivity
  have hcross : 4 * (ε * lpNorm (∂_{m} (∂_{m} f) : SchwartzMap E ℝ) 6 volume) *
      ((5 / (4 * ε)) * lpNorm f 6 volume) =
      5 * lpNorm f 6 volume * lpNorm (∂_{m} (∂_{m} f) : SchwartzMap E ℝ) 6 volume := by
    calc
      _ = ((5 / (4 * ε)) * (4 * ε)) *
          (lpNorm f 6 volume * lpNorm (∂_{m} (∂_{m} f) : SchwartzMap E ℝ) 6 volume) := by ring
      _ = _ := by rw [he]; ring
  have hR : 0 ≤ ε * lpNorm (∂_{m} (∂_{m} f) : SchwartzMap E ℝ) 6 volume +
      (5 / (4 * ε)) * lpNorm f 6 volume := by positivity
  nlinarith only [h, hh, hcross, hR, hG]

end BryantVerification.ParabolicLp
