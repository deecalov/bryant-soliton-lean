import Mathlib.MeasureTheory.Integral.Layercake
import Mathlib.Analysis.SpecialFunctions.ImproperIntegrals
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic

noncomputable section
open MeasureTheory Set Filter Real
open scoped ENNReal
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 1200000

theorem moment_layercake {X : Type*} [MeasurableSpace X] (mu : Measure X)
    (a : X → ℝ) (ha : AEMeasurable a mu) (h0 : ∀ x, 0 ≤ a x)
    {p : ℝ} (hp : 0 < p) :
    (∫⁻ x, ENNReal.ofReal (a x ^ p) ∂mu) =
      ∫⁻ t in Ioi (0 : ℝ), mu {x | t < a x} * ENNReal.ofReal (p * t ^ (p - 1)) := by
  have hi (r : ℝ) : IntervalIntegrable (fun t : ℝ => p * t ^ (p - 1)) volume 0 r :=
    (intervalIntegral.intervalIntegrable_rpow' (by linarith : -1 < p - 1)).const_mul p
  have he (r : ℝ) : (∫ t in 0..r, p * t ^ (p - 1)) = r ^ p := by
    rw [intervalIntegral.integral_const_mul,
      integral_rpow (Or.inl (by linarith : -1 < p - 1))]
    rw [show p - 1 + 1 = p by ring, Real.zero_rpow hp.ne', sub_zero]
    field_simp
  have hn : ∀ᵐ t ∂volume.restrict (Ioi (0 : ℝ)), 0 ≤ p * t ^ (p - 1) := by
    filter_upwards [ae_restrict_mem measurableSet_Ioi] with t ht
    exact mul_nonneg hp.le (rpow_nonneg ht.le _)
  simpa only [he] using lintegral_comp_eq_lintegral_meas_lt_mul mu
    (Eventually.of_forall h0) ha (fun t _ => hi t) hn

theorem lower_power_integral {r p : ℝ} (hr : 0 < r) (hp : 1 < p) :
    (∫⁻ t in Ioo (0 : ℝ) r, ENNReal.ofReal (t ^ (p - 2))) =
      ENNReal.ofReal (r ^ (p - 1) / (p - 1)) := by
  have hi : IntegrableOn (fun t : ℝ => t ^ (p - 2)) (Ioo 0 r) volume :=
    (intervalIntegral.integrableOn_Ioo_rpow_iff hr).mpr (by linarith)
  rw [← ofReal_integral_eq_lintegral_ofReal hi]
  · rw [← integral_Ioc_eq_integral_Ioo, ← intervalIntegral.integral_of_le hr.le,
      integral_rpow (Or.inl (by linarith : -1 < p - 2))]
    simp only [show p - 2 + 1 = p - 1 by ring,
      Real.zero_rpow (by linarith : p - 1 ≠ 0), sub_zero]
  · filter_upwards [ae_restrict_mem measurableSet_Ioo] with t ht
    exact rpow_nonneg ht.1.le _

theorem upper_power_integral {r p : ℝ} (hr : 0 < r) (hp : p < 2) :
    (∫⁻ t in Ioi r, ENNReal.ofReal (t ^ (p - 3))) =
      ENNReal.ofReal (r ^ (p - 2) / (2 - p)) := by
  rw [← ofReal_integral_eq_lintegral_ofReal
    (integrableOn_Ioi_rpow_of_lt (by linarith : p - 3 < -1) hr)]
  · rw [integral_Ioi_rpow_of_lt (by linarith : p - 3 < -1) hr]
    congr 1
    rw [show p - 3 + 1 = p - 2 by ring]
    rw [show 2 - p = -(p - 2) by ring, div_neg, neg_div]
  · filter_upwards [ae_restrict_mem measurableSet_Ioi] with t ht
    exact rpow_nonneg (hr.trans ht).le _

end BryantVerification.ParabolicLp
