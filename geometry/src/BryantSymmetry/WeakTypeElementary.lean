import BryantSymmetry.L2Dominated
import Mathlib.MeasureTheory.Integral.Bochner.Set

noncomputable section
open MeasureTheory Set Filter Real
open scoped ENNReal
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
variable {X : Type*} [MeasurableSpace X] {mu : Measure X}

theorem measure_norm_gt_le_L1 (f : X → ℂ) (hf : Integrable f mu) {t : ℝ} (ht : 0<t) :
    mu {x | t<‖f x‖}≤ENNReal.ofReal ((∫ x, ‖f x‖ ∂mu)/t) := by
  calc
    _ ≤ ENNReal.ofReal (∫ x, ‖f x‖/t ∂mu) :=
      (hf.norm.div_const t).measure_le_integral
        (Eventually.of_forall fun x => div_nonneg (norm_nonneg _) ht.le)
        (fun x hx => by
          change t<‖f x‖ at hx
          exact (le_div_iff₀ ht).mpr (by linarith))
    _ = _ := by rw [integral_div]

theorem measure_norm_gt_le_L2 (f : Lp ℂ 2 mu) {t : ℝ} (ht : 0<t) :
    mu {x | t<‖f x‖}≤ENNReal.ofReal (‖f‖^2/t^2) := by
  have hsq : Integrable (fun x => ‖f x‖^2) mu := by
    have hh := (Lp.memLp f).integrable_norm_rpow (by norm_num : (2 : ℝ≥0∞) ≠ 0)
      (by norm_num : (2 : ℝ≥0∞) ≠ ⊤)
    simpa only [ENNReal.toReal_ofNat,Real.rpow_two] using hh
  calc
    _ ≤ ENNReal.ofReal (∫ x, ‖f x‖^2/t^2 ∂mu) :=
      (hsq.div_const (t^2)).measure_le_integral
        (Eventually.of_forall fun x => div_nonneg (sq_nonneg _) (sq_nonneg _))
        (fun x hx => by
          change t<‖f x‖ at hx
          exact (le_div_iff₀ (sq_pos_of_pos ht)).mpr (by nlinarith [norm_nonneg (f x)]))
    _ = _ := by rw [integral_div,← complex_L2_norm_sq f]

theorem measure_sum_level_with_exception (g b : Lp ℂ 2 mu) (E : Set X) (hE : MeasurableSet E) (t : ℝ) :
    mu {x | t<‖(g+b) x‖}≤mu E+mu {x | t/2<‖g x‖}+
      (mu.restrict Eᶜ) {x | t/2<‖b x‖} := by
  have hs : ∀ᵐ x ∂mu, x ∈ {x | t<‖(g+b) x‖} →
      x ∈ (E ∪ {x | t/2<‖g x‖} ∪ ({x | t/2<‖b x‖} ∩ Eᶜ)) := by
    filter_upwards [Lp.coeFn_add g b] with x hx
    intro hlevel
    change t<‖(g+b) x‖ at hlevel
    by_cases hxE : x ∈ E
    · exact Or.inl (Or.inl hxE)
    · by_cases hg : t/2<‖g x‖
      · exact Or.inl (Or.inr hg)
      · have hnorm := norm_add_le (g x) (b x)
        change (g+b) x=g x+b x at hx
        rw [hx] at hlevel
        have hb : t/2<‖b x‖ := by linarith
        exact Or.inr ⟨hb,hxE⟩
  calc
    _ ≤ mu (E ∪ {x | t/2<‖g x‖} ∪ ({x | t/2<‖b x‖} ∩ Eᶜ)) := measure_mono_ae hs
    _ ≤ mu E+mu {x | t/2<‖g x‖}+mu ({x | t/2<‖b x‖} ∩ Eᶜ) :=
      (measure_union_le _ _).trans (add_le_add (measure_union_le _ _) le_rfl)
    _ = _ := by rw [Measure.restrict_apply' hE.compl]

end BryantVerification.ParabolicLp
