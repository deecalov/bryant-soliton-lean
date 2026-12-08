import BryantSymmetry.WeakTypeElementary

noncomputable section
open MeasureTheory Set Filter Real
open scoped ENNReal
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
variable {X : Type*} [MeasurableSpace X] {mu : Measure X}

/-- Splitting a genuine L2 source at amplitude t uses the proved weak
estimate only on its integrable high part and the L2 estimate on its low part. -/
theorem weak_strong_distribution (T : Lp ℂ 2 mu →L[ℂ] Lp ℂ 2 mu)
    {A B : ℝ} (hA : 0 ≤ A) (_hB : 0 ≤ B)
    (hs : ∀ f, ‖T f‖ ≤ B * ‖f‖)
    (hw : ∀ f : Lp ℂ 2 mu, Integrable (fun x => f x) mu → ∀ t : ℝ, 0 < t →
      mu {x | t < ‖T f x‖} ≤ ENNReal.ofReal (A * (∫ x, ‖f x‖ ∂mu) / t))
    (f : Lp ℂ 2 mu) {t : ℝ} (ht : 0 < t) :
    mu {x | t < ‖T f x‖} ≤
      ENNReal.ofReal ((2 * A) / t) * (∫⁻ x in {x | t < ‖f x‖}, ENNReal.ofReal ‖f x‖ ∂mu) +
      ENNReal.ofReal ((4 * B ^ 2) / t ^ 2) *
        (∫⁻ x in {x | ‖f x‖ ≤ t}, ENNReal.ofReal (‖f x‖ ^ 2) ∂mu) := by
  classical
  let S : Set X := {x | t < ‖f x‖}
  have hS : MeasurableSet S := measurableSet_lt measurable_const (Lp.stronglyMeasurable f).measurable.norm
  let high := S.indicator (fun x => f x)
  let low := Sᶜ.indicator (fun x => f x)
  have hh : MemLp high 2 mu := (Lp.memLp f).indicator hS
  have hl : MemLp low 2 mu := (Lp.memLp f).indicator hS.compl
  let H : Lp ℂ 2 mu := hh.toLp high
  let L : Lp ℂ 2 mu := hl.toLp low
  have hsq : Integrable (fun x => ‖f x‖ ^ 2) mu := by
    simpa only [ENNReal.toReal_ofNat, Real.rpow_two] using
      (Lp.memLp f).integrable_norm_rpow (by norm_num) (by norm_num)
  have hhigh : Integrable high mu := by
    apply (hsq.div_const t).mono' hh.aestronglyMeasurable
    apply Eventually.of_forall
    intro x
    by_cases hx : x ∈ S
    · rw [show high x = f x from indicator_of_mem hx _]
      change t < ‖f x‖ at hx
      apply (le_div_iff₀ ht).mpr
      nlinarith [norm_nonneg (f x)]
    · rw [show high x = 0 from indicator_of_notMem hx _]
      rw [norm_zero]
      exact div_nonneg (sq_nonneg _) ht.le
  have hHI : Integrable (fun x => H x) mu := hhigh.congr hh.coeFn_toLp.symm
  have hin : H + L = f := by
    apply Lp.ext
    filter_upwards [Lp.coeFn_add H L, hh.coeFn_toLp, hl.coeFn_toLp] with x hx hhx hlx
    rw [hx]
    change H x + L x = f x
    change H x = high x at hhx
    change L x = low x at hlx
    rw [hhx, hlx]
    by_cases hxS : x ∈ S <;> simp [high, low, hxS]
  have hmass : (∫ x, ‖H x‖ ∂mu) = ∫ x in S, ‖f x‖ ∂mu := by
    have he : (fun x => ‖H x‖) =ᵐ[mu] fun x => ‖high x‖ := by
      filter_upwards [hh.coeFn_toLp] with x hx using congrArg norm hx
    rw [integral_congr_ae he]
    simp only [high, norm_indicator_eq_indicator_norm, integral_indicator hS]
  have hlow : ‖L‖ ^ 2 = ∫ x in Sᶜ, ‖f x‖ ^ 2 ∂mu := by
    rw [complex_L2_norm_sq]
    calc
      _ = ∫ x, (Sᶜ.indicator (fun x => ‖f x‖ ^ 2)) x ∂mu := by
        apply integral_congr_ae
        filter_upwards [hl.coeFn_toLp] with x hx
        rw [hx]
        by_cases hxS : x ∈ Sᶜ <;> simp [low, hxS]
      _ = _ := integral_indicator hS.compl
  have hdist : mu {x | t < ‖T f x‖} ≤
      mu {x | t / 2 < ‖T H x‖} + mu {x | t / 2 < ‖T L x‖} := by
    rw [← hin, map_add]
    simpa using measure_sum_level_with_exception (T H) (T L) ∅ MeasurableSet.empty t
  have hweak := hw H hHI (t / 2) (by positivity)
  have hstrong := measure_norm_gt_le_L2 (T L) (t := t / 2) (by positivity)
  have hn : ‖T L‖ ^ 2 ≤ B ^ 2 * ‖L‖ ^ 2 := by
    calc
      _ ≤ (B * ‖L‖) ^ 2 := pow_le_pow_left₀ (norm_nonneg _) (hs L) 2
      _ = _ := mul_pow _ _ _
  have hsbound : mu {x | t / 2 < ‖T L x‖} ≤ ENNReal.ofReal (B ^ 2 * ‖L‖ ^ 2 / (t / 2) ^ 2) :=
    hstrong.trans (ENNReal.ofReal_le_ofReal (div_le_div_of_nonneg_right hn (sq_nonneg _)))
  apply (hdist.trans (add_le_add hweak hsbound)).trans_eq
  rw [hmass, hlow]
  have hfinHigh : IntegrableOn (fun x => ‖f x‖) S mu := by
    have h := hhigh.norm
    simpa only [high, norm_indicator_eq_indicator_norm, integrable_indicator_iff hS] using h
  have hfinLow : IntegrableOn (fun x => ‖f x‖ ^ 2) Sᶜ mu := hsq.integrableOn
  have heHigh := ofReal_integral_eq_lintegral_ofReal hfinHigh
    (Eventually.of_forall fun x => norm_nonneg (f x))
  have heLow := ofReal_integral_eq_lintegral_ofReal hfinLow
    (Eventually.of_forall fun x => sq_nonneg ‖f x‖)
  have hcompl : Sᶜ = {x | ‖f x‖ ≤ t} := by ext x; simp [S, not_lt]
  rw [← heHigh, ← hcompl, ← heLow,
    ← ENNReal.ofReal_mul (div_nonneg (by positivity) ht.le),
    ← ENNReal.ofReal_mul (div_nonneg (by positivity) (sq_nonneg _))]
  congr 2 <;> field_simp
  norm_num

end BryantVerification.ParabolicLp
