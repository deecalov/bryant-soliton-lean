import BryantSymmetry.WeakStrongMoment
import BryantSymmetry.WeakStrongDistribution

noncomputable section
open MeasureTheory Set Filter Real
open scoped ENNReal
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 1600000
variable {X : Type*} [MeasurableSpace X] {mu : Measure X}

theorem eLpNorm_real_moment (f : X → ℂ) {p : ℝ} (hp : 0 < p) :
    eLpNorm f (ENNReal.ofReal p) mu =
      (∫⁻ x, ENNReal.ofReal (‖f x‖ ^ p) ∂mu) ^ (1 / p) := by
  rw [eLpNorm_eq_lintegral_rpow_enorm_toReal (by positivity) ENNReal.ofReal_ne_top,
    ENNReal.toReal_ofReal hp.le]
  congr 1
  apply lintegral_congr
  intro x
  rw [← ofReal_norm]
  exact ENNReal.ofReal_rpow_of_nonneg (norm_nonneg (f x)) hp.le

/-- Marcinkiewicz interpolation for an actual L2 operator. Its weak endpoint
is needed only on the full integrable L2 domain. -/
theorem marcinkiewicz_interpolation [SFinite mu]
    (T : Lp ℂ 2 mu →L[ℂ] Lp ℂ 2 mu)
    {A B : ℝ} (hA : 0 ≤ A) (hB : 0 ≤ B)
    (hs : ∀ f, ‖T f‖ ≤ B * ‖f‖)
    (hw : ∀ f : Lp ℂ 2 mu, Integrable (fun x => f x) mu → ∀ t : ℝ, 0 < t →
      mu {x | t < ‖T f x‖} ≤ ENNReal.ofReal (A * (∫ x, ‖f x‖ ∂mu) / t))
    {p : ℝ} (hp1 : 1 < p) (hp2 : p < 2) (f : Lp ℂ 2 mu) :
    eLpNorm (fun x => T f x) (ENNReal.ofReal p) mu ≤
      ENNReal.ofReal ((p * (2 * A / (p - 1) + 4 * B ^ 2 / (2 - p))) ^ (1 / p)) *
        eLpNorm (fun x => f x) (ENNReal.ofReal p) mu := by
  have hp : 0 < p := by linarith
  rw [eLpNorm_real_moment _ hp, eLpNorm_real_moment _ hp]
  have hh := weak_strong_moment_bound mu (fun x => ‖f x‖) (fun x => ‖T f x‖)
    (Lp.stronglyMeasurable f).measurable.norm (Lp.stronglyMeasurable (T f)).measurable.norm
    (fun _ => norm_nonneg _) (fun _ => norm_nonneg _) hp1 hp2 (by positivity) (by positivity)
    (fun t ht => weak_strong_distribution T hA hB hs hw f ht)
  calc
    _ ≤ (ENNReal.ofReal (p * (2 * A / (p - 1) + 4 * B ^ 2 / (2 - p))) *
        (∫⁻ x, ENNReal.ofReal (‖f x‖ ^ p) ∂mu)) ^ (1 / p) :=
      ENNReal.rpow_le_rpow hh (by positivity)
    _ = _ := by
      rw [ENNReal.mul_rpow_of_nonneg _ _ (by positivity),
        ENNReal.ofReal_rpow_of_nonneg (by positivity) (by positivity)]

end BryantVerification.ParabolicLp
