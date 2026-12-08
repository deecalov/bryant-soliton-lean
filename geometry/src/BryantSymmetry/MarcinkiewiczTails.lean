import BryantSymmetry.LayercakeMoments

noncomputable section
open MeasureTheory Set Filter Real
open scoped ENNReal
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 1600000
variable {X : Type*} [MeasurableSpace X] (mu : Measure X) [SFinite mu]

theorem marcinkiewicz_high_tail (a : X → ℝ) (ha : Measurable a) (h0 : ∀ x, 0 ≤ a x)
    {p : ℝ} (hp : 1 < p) :
    (∫⁻ t in Ioi (0 : ℝ), ENNReal.ofReal (t ^ (p - 2)) *
      ∫⁻ x in {x | t < a x}, ENNReal.ofReal (a x) ∂mu) =
      ENNReal.ofReal (1 / (p - 1)) * ∫⁻ x, ENNReal.ofReal (a x ^ p) ∂mu := by
  classical
  let H (t : ℝ) (x : X) := ENNReal.ofReal (t ^ (p - 2)) *
    ({x | t < a x}.indicator (fun x => ENNReal.ofReal (a x))) x
  have hH : Measurable (Function.uncurry H) := by
    dsimp only [H, indicator_apply]
    exact (measurable_fst.pow_const _).ennreal_ofReal.mul
      (Measurable.ite (measurableSet_lt measurable_fst (ha.comp measurable_snd))
        (ha.comp measurable_snd).ennreal_ofReal measurable_const)
  calc
    _ = ∫⁻ t in Ioi (0 : ℝ), ∫⁻ x, H t x ∂mu := by
      apply lintegral_congr
      intro t
      rw [lintegral_const_mul' _ _ ENNReal.ofReal_ne_top,
        lintegral_indicator (measurableSet_lt measurable_const ha)]
    _ = ∫⁻ x, (∫⁻ t in Ioi (0 : ℝ), H t x) ∂mu :=
      lintegral_lintegral_swap hH.aemeasurable
    _ = ∫⁻ x, ENNReal.ofReal (1 / (p - 1)) * ENNReal.ofReal (a x ^ p) ∂mu := by
      apply lintegral_congr
      intro x
      by_cases hx : a x = 0
      · simp [H, indicator_apply, hx, Real.zero_rpow (by linarith : p ≠ 0)]
      have hxpos : 0 < a x := lt_of_le_of_ne (h0 x) (Ne.symm hx)
      have he : (fun t => H t x) =
          (Iio (a x)).indicator (fun t : ℝ => ENNReal.ofReal (t ^ (p - 2)) * ENNReal.ofReal (a x)) := by
        funext t
        by_cases ht : t < a x <;> simp [H, ht]
      rw [he, lintegral_indicator measurableSet_Iio, Measure.restrict_restrict measurableSet_Iio]
      rw [show Iio (a x) ∩ Ioi (0 : ℝ) = Ioo 0 (a x) by ext t; simp [and_comm]]
      rw [lintegral_mul_const' _ _ ENNReal.ofReal_ne_top, lower_power_integral hxpos hp]
      rw [← ENNReal.ofReal_mul (by positivity : 0 ≤ a x ^ (p - 1) / (p - 1)),
        ← ENNReal.ofReal_mul (by positivity : 0 ≤ 1 / (p - 1))]
      congr 1
      have hprod : a x ^ (p - 1) * a x = a x ^ p := by
        calc
          _ = a x ^ (p - 1) * a x ^ (1 : ℝ) := by rw [Real.rpow_one]
          _ = _ := by rw [← Real.rpow_add hxpos, show p - 1 + 1 = p by ring]
      rw [div_mul_eq_mul_div, hprod]
      ring
    _ = _ := lintegral_const_mul' _ _ ENNReal.ofReal_ne_top

theorem marcinkiewicz_low_tail (a : X → ℝ) (ha : Measurable a) (h0 : ∀ x, 0 ≤ a x)
    {p : ℝ} (hp0 : 0 < p) (hp : p < 2) :
    (∫⁻ t in Ioi (0 : ℝ), ENNReal.ofReal (t ^ (p - 3)) *
      ∫⁻ x in {x | a x ≤ t}, ENNReal.ofReal (a x ^ 2) ∂mu) =
      ENNReal.ofReal (1 / (2 - p)) * ∫⁻ x, ENNReal.ofReal (a x ^ p) ∂mu := by
  classical
  let H (t : ℝ) (x : X) := ENNReal.ofReal (t ^ (p - 3)) *
    ({x | a x ≤ t}.indicator (fun x => ENNReal.ofReal (a x ^ 2))) x
  have hH : Measurable (Function.uncurry H) := by
    dsimp only [H, indicator_apply]
    exact (measurable_fst.pow_const _).ennreal_ofReal.mul
      (Measurable.ite (measurableSet_le (ha.comp measurable_snd) measurable_fst)
        ((ha.comp measurable_snd).pow_const 2).ennreal_ofReal measurable_const)
  calc
    _ = ∫⁻ t in Ioi (0 : ℝ), ∫⁻ x, H t x ∂mu := by
      apply lintegral_congr
      intro t
      rw [lintegral_const_mul' _ _ ENNReal.ofReal_ne_top,
        lintegral_indicator (measurableSet_le ha measurable_const)]
    _ = ∫⁻ x, (∫⁻ t in Ioi (0 : ℝ), H t x) ∂mu :=
      lintegral_lintegral_swap hH.aemeasurable
    _ = ∫⁻ x, ENNReal.ofReal (1 / (2 - p)) * ENNReal.ofReal (a x ^ p) ∂mu := by
      apply lintegral_congr
      intro x
      by_cases hx : a x = 0
      · simp [H, indicator_apply, hx, Real.zero_rpow hp0.ne']
      have hxpos : 0 < a x := lt_of_le_of_ne (h0 x) (Ne.symm hx)
      have he : (fun t => H t x) =
          (Ici (a x)).indicator (fun t : ℝ => ENNReal.ofReal (t ^ (p - 3)) * ENNReal.ofReal (a x ^ 2)) := by
        funext t
        by_cases ht : a x ≤ t <;> simp [H, ht]
      rw [he, lintegral_indicator measurableSet_Ici, Measure.restrict_restrict measurableSet_Ici]
      rw [show Ici (a x) ∩ Ioi (0 : ℝ) = Ici (a x) from
        inter_eq_left.mpr (fun _ ht => hxpos.trans_le ht)]
      rw [← restrict_Ioi_eq_restrict_Ici,
        lintegral_mul_const' _ _ ENNReal.ofReal_ne_top, upper_power_integral hxpos hp]
      rw [← ENNReal.ofReal_mul (by positivity : 0 ≤ a x ^ (p - 2) / (2 - p)),
        ← ENNReal.ofReal_mul (by positivity : 0 ≤ 1 / (2 - p))]
      congr 1
      have hprod : a x ^ (p - 2) * a x ^ 2 = a x ^ p := by
        calc
          _ = a x ^ (p - 2) * a x ^ (2 : ℝ) := by rw [Real.rpow_two]
          _ = _ := by rw [← Real.rpow_add hxpos, show p - 2 + 2 = p by ring]
      rw [div_mul_eq_mul_div, hprod]
      ring
    _ = _ := lintegral_const_mul' _ _ ENNReal.ofReal_ne_top

end BryantVerification.ParabolicLp
