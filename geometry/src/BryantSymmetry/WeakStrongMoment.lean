import BryantSymmetry.MarcinkiewiczTails

noncomputable section
open MeasureTheory Set Filter Real
open scoped ENNReal
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 1600000
variable {X : Type*} [MeasurableSpace X] (mu : Measure X) [SFinite mu]

theorem measurable_high_tail (a : X → ℝ) (ha : Measurable a) :
    Measurable (fun t : ℝ => ∫⁻ x in {x | t < a x}, ENNReal.ofReal (a x) ∂mu) := by
  classical
  have h : Measurable (fun z : ℝ × X =>
      if z.1 < a z.2 then ENNReal.ofReal (a z.2) else 0) :=
    Measurable.ite (measurableSet_lt measurable_fst (ha.comp measurable_snd))
      (ha.comp measurable_snd).ennreal_ofReal measurable_const
  have he (t : ℝ) : (∫⁻ x in {x | t < a x}, ENNReal.ofReal (a x) ∂mu) =
      ∫⁻ x, (if t < a x then ENNReal.ofReal (a x) else 0) ∂mu :=
    (lintegral_indicator (measurableSet_lt measurable_const ha) _).symm
  simp_rw [he]
  exact h.lintegral_prod_right

theorem measurable_low_tail (a : X → ℝ) (ha : Measurable a) :
    Measurable (fun t : ℝ => ∫⁻ x in {x | a x ≤ t}, ENNReal.ofReal (a x ^ 2) ∂mu) := by
  classical
  have h : Measurable (fun z : ℝ × X =>
      if a z.2 ≤ z.1 then ENNReal.ofReal (a z.2 ^ 2) else 0) :=
    Measurable.ite (measurableSet_le (ha.comp measurable_snd) measurable_fst)
      ((ha.comp measurable_snd).pow_const 2).ennreal_ofReal measurable_const
  have he (t : ℝ) : (∫⁻ x in {x | a x ≤ t}, ENNReal.ofReal (a x ^ 2) ∂mu) =
      ∫⁻ x, (if a x ≤ t then ENNReal.ofReal (a x ^ 2) else 0) ∂mu :=
    (lintegral_indicator (measurableSet_le ha measurable_const) _).symm
  simp_rw [he]
  exact h.lintegral_prod_right

theorem power_weight_div {t c p r : ℝ} (ht : 0 < t) (hc : 0 ≤ c) (hp : 0 ≤ p) (k : ℕ) :
    ENNReal.ofReal (c / t ^ k) * ENNReal.ofReal (p * t ^ r) =
      ENNReal.ofReal (c * p) * ENNReal.ofReal (t ^ (r - k)) := by
  rw [← ENNReal.ofReal_mul (div_nonneg hc (pow_nonneg ht.le _)),
    ← ENNReal.ofReal_mul (mul_nonneg hc hp)]
  congr 1
  rw [Real.rpow_sub ht, Real.rpow_natCast]
  ring

/-- The integrated Marcinkiewicz estimate. Both truncation tails are
evaluated by Tonelli; no smoothness of the truncated source is used. -/
theorem weak_strong_moment_bound (a b : X → ℝ) (ha : Measurable a) (hb : Measurable b)
    (ha0 : ∀ x, 0 ≤ a x) (hb0 : ∀ x, 0 ≤ b x)
    {p C1 C2 : ℝ} (hp1 : 1 < p) (hp2 : p < 2) (hC1 : 0 ≤ C1) (hC2 : 0 ≤ C2)
    (hd : ∀ t : ℝ, 0 < t → mu {x | t < b x} ≤
      ENNReal.ofReal (C1 / t) * (∫⁻ x in {x | t < a x}, ENNReal.ofReal (a x) ∂mu) +
      ENNReal.ofReal (C2 / t ^ 2) * (∫⁻ x in {x | a x ≤ t}, ENNReal.ofReal (a x ^ 2) ∂mu)) :
    (∫⁻ x, ENNReal.ofReal (b x ^ p) ∂mu) ≤
      ENNReal.ofReal (p * (C1 / (p - 1) + C2 / (2 - p))) *
        ∫⁻ x, ENNReal.ofReal (a x ^ p) ∂mu := by
  have hp : 0 < p := by linarith
  rw [moment_layercake mu b hb.aemeasurable hb0 hp]
  let H (t : ℝ) := ENNReal.ofReal (t ^ (p - 2)) *
    (∫⁻ x in {x | t < a x}, ENNReal.ofReal (a x) ∂mu)
  let L (t : ℝ) := ENNReal.ofReal (t ^ (p - 3)) *
    (∫⁻ x in {x | a x ≤ t}, ENNReal.ofReal (a x ^ 2) ∂mu)
  have hH : Measurable H :=
    (measurable_id.pow_const _).ennreal_ofReal.mul (measurable_high_tail mu a ha)
  calc
    _ ≤ ∫⁻ t in Ioi (0 : ℝ), ENNReal.ofReal (C1 * p) * H t +
        ENNReal.ofReal (C2 * p) * L t := by
      apply setLIntegral_mono' measurableSet_Ioi
      intro t ht
      have h : mu {x | t < b x} * ENNReal.ofReal (p * t ^ (p - 1)) ≤
          (ENNReal.ofReal (C1 / t) * (∫⁻ x in {x | t < a x}, ENNReal.ofReal (a x) ∂mu) +
          ENNReal.ofReal (C2 / t ^ 2) * (∫⁻ x in {x | a x ≤ t}, ENNReal.ofReal (a x ^ 2) ∂mu)) *
            ENNReal.ofReal (p * t ^ (p - 1)) := by
        gcongr
        exact hd t ht
      apply h.trans_eq
      rw [add_mul]
      have h1 := power_weight_div ht hC1 hp.le (r := p - 1) 1
      have h2 := power_weight_div ht hC2 hp.le (r := p - 1) 2
      simp only [pow_one, Nat.cast_one, Nat.cast_ofNat] at h1 h2
      rw [show p - 1 - 1 = p - 2 by ring] at h1
      rw [show p - 1 - 2 = p - 3 by ring] at h2
      dsimp only [H, L]
      calc
        _ = (ENNReal.ofReal (C1 / t) * ENNReal.ofReal (p * t ^ (p - 1))) *
            (∫⁻ x in {x | t < a x}, ENNReal.ofReal (a x) ∂mu) +
          (ENNReal.ofReal (C2 / t ^ 2) * ENNReal.ofReal (p * t ^ (p - 1))) *
            (∫⁻ x in {x | a x ≤ t}, ENNReal.ofReal (a x ^ 2) ∂mu) := by ring
        _ = _ := by rw [h1, h2]; ring
    _ = ENNReal.ofReal (C1 * p) * (∫⁻ t in Ioi (0 : ℝ), H t) +
        ENNReal.ofReal (C2 * p) * (∫⁻ t in Ioi (0 : ℝ), L t) := by
      rw [lintegral_add_left (f := fun t => ENNReal.ofReal (C1 * p) * H t)
          (measurable_const.mul hH),
        lintegral_const_mul' _ _ ENNReal.ofReal_ne_top,
        lintegral_const_mul' _ _ ENNReal.ofReal_ne_top]
    _ = _ := by
      rw [show (∫⁻ t in Ioi (0 : ℝ), H t) = _ from marcinkiewicz_high_tail mu a ha ha0 hp1,
        show (∫⁻ t in Ioi (0 : ℝ), L t) = _ from marcinkiewicz_low_tail mu a ha ha0 hp hp2]
      rw [← mul_assoc, ← mul_assoc, ← add_mul,
        ← ENNReal.ofReal_mul (mul_nonneg hC1 hp.le),
        ← ENNReal.ofReal_mul (mul_nonneg hC2 hp.le),
        ← ENNReal.ofReal_add (by positivity) (by positivity)]
      congr 2
      ring

end BryantVerification.ParabolicLp
