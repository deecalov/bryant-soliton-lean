import BryantSymmetry.SchwartzPowers

noncomputable section
open MeasureTheory
open scoped ENNReal
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 1200000
set_option backward.isDefEq.respectTransparency false
variable {X : Type*} [MeasurableSpace X] {μ : Measure X}

theorem lpNorm_holder_real {p q r : ℝ≥0∞} [p.HolderTriple q r] {f g : X → ℝ}
    (hf : MemLp f p μ) (hg : MemLp g q μ) :
    lpNorm (f * g) r μ ≤ lpNorm f p μ * lpNorm g q μ := by
  have hh := eLpNorm_smul_le_mul_eLpNorm (p := p) (q := q) (r := r)
    hg.aestronglyMeasurable hf.aestronglyMeasurable
  have hm := hg.smul hf (r := r)
  have ht := ENNReal.toReal_mono (ENNReal.mul_ne_top hf.eLpNorm_ne_top hg.eLpNorm_ne_top) hh
  rw [ENNReal.toReal_mul, toReal_eLpNorm hf.aestronglyMeasurable,
    toReal_eLpNorm hg.aestronglyMeasurable, toReal_eLpNorm hm.aestronglyMeasurable] at ht
  exact ht

theorem lpNorm_norm_natPow {f : X → ℝ} (n : ℕ) (hn : 0 < n) (p : ℝ≥0∞)
    (hf : AEStronglyMeasurable f μ) :
    lpNorm (fun x => ‖f x‖ ^ n) p μ = lpNorm f (p * n) μ ^ n := by
  have he := eLpNorm_norm_rpow (p := p) (μ := μ) f (show 0 < (n : ℝ) by exact_mod_cast hn)
  simp only [Real.rpow_natCast, ENNReal.ofReal_natCast] at he
  calc
    lpNorm (fun x => ‖f x‖ ^ n) p μ = (eLpNorm (fun x => ‖f x‖ ^ n) p μ).toReal :=
      (toReal_eLpNorm (hf.norm.pow n)).symm
    _ = lpNorm f (p * n) μ ^ n := by
      rw [he, ← ENNReal.toReal_rpow, Real.rpow_natCast, toReal_eLpNorm hf]

theorem lpNorm_sixth_moment {f : X → ℝ} (hf : AEStronglyMeasurable f μ) :
    lpNorm f 6 μ ^ 6 = ∫ x, ‖f x‖ ^ 6 ∂μ := by
  rw [lpNorm_eq_integral_norm_rpow_toReal (by norm_num : (6 : ℝ≥0∞) ≠ 0)
    (by norm_num) hf]
  norm_num only [ENNReal.toReal_ofNat, Real.rpow_natCast]
  rw [← Real.rpow_natCast, ← Real.rpow_mul (integral_nonneg (fun x => by positivity))]
  norm_num

theorem lpNorm_pow_four_six_fourths {f : X → ℝ} (hf : AEStronglyMeasurable f μ) :
    lpNorm (fun x => f x ^ 4) ((6 : ℝ≥0∞) / 4) μ = lpNorm f 6 μ ^ 4 := by
  have h := lpNorm_norm_natPow 4 (by norm_num) ((6 : ℝ≥0∞) / 4) hf
  norm_num only [Nat.cast_ofNat] at h
  rw [ENNReal.div_mul_cancel (by norm_num : (4 : ℝ≥0∞) ≠ 0) (by norm_num)] at h
  have he : (fun x => ‖f x‖ ^ 4) = (fun x => f x ^ 4) := by
    funext x
    rw [Real.norm_eq_abs]
    calc
      |f x| ^ 4 = (|f x| ^ 2) ^ 2 := by ring
      _ = (f x ^ 2) ^ 2 := by rw [sq_abs]
      _ = f x ^ 4 := by ring
  rwa [he] at h

end BryantVerification.ParabolicLp
