import BryantSymmetry.ParabolicGoodSource

noncomputable section
open MeasureTheory Set Filter Real BoxIntegral
open scoped ENNReal
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false

def stoppingGoodComplex {I : Box (Fin 4)} (pi : Prepartition I)
    (f : (Fin 4 → ℝ) → ℝ) (lam : ℝ) (x : Fin 4 → ℝ) : ℂ :=
  stoppingGoodSource pi f lam x

theorem stoppingGoodComplex_memLp {I : Box (Fin 4)} (pi : Prepartition I) (hpi : pi.IsPartition)
    (f : (Fin 4 → ℝ) → ℝ) (hf : Continuous f) {lam : ℝ} (hlam : 0<lam)
    (hcell : ∀ J ∈ pi, ParabolicStoppingCell f lam J) :
    MemLp (stoppingGoodComplex pi f lam) 2 volume := by
  have hc : HasCompactSupport (stoppingGoodComplex pi f lam) :=
    (stoppingGoodSource_hasCompactSupport pi f lam).comp_left (map_zero Complex.ofRealCLM)
  apply hc.memLp_of_bound (stoppingGoodSource_integrable pi f hf lam).ofReal.aestronglyMeasurable (32*lam)
  apply Eventually.of_forall
  intro x
  simpa only [stoppingGoodComplex,Complex.norm_real] using stoppingGoodSource_bound pi hpi f hlam hcell x

theorem stoppingGoodComplex_L2_bound {I : Box (Fin 4)} (pi : Prepartition I) (hpi : pi.IsPartition)
    (f : (Fin 4 → ℝ) → ℝ) (hf : Continuous f) {lam : ℝ} (hlam : 0<lam)
    (hcell : ∀ J ∈ pi, ParabolicStoppingCell f lam J) :
    ‖(stoppingGoodComplex_memLp pi hpi f hf hlam hcell).toLp (stoppingGoodComplex pi f lam)‖^2≤
      (32*lam)*boxAbsMass f I := by
  let g := stoppingGoodComplex pi f lam
  have hg := stoppingGoodComplex_memLp pi hpi f hf hlam hcell
  have hgi : Integrable g volume := (stoppingGoodSource_integrable pi f hf lam).ofReal
  have hsq : Integrable (fun x => ‖g x‖^2) volume := by
    have hh := hg.integrable_norm_rpow (by norm_num : (2 : ℝ≥0∞) ≠ 0)
      (by norm_num : (2 : ℝ≥0∞) ≠ ⊤)
    simpa only [ENNReal.toReal_ofNat,Real.rpow_two] using hh
  have he : ‖hg.toLp g‖^2=∫ x : Fin 4 → ℝ, ‖g x‖^2 := by
    rw [complex_L2_norm_sq]
    apply integral_congr_ae
    filter_upwards [hg.coeFn_toLp] with x hx
    rw [hx]
  rw [he]
  calc
    _ ≤ ∫ x : Fin 4 → ℝ, (32*lam)*‖g x‖ := by
      apply integral_mono hsq (hgi.norm.const_mul (32*lam))
      intro x
      have hb : ‖g x‖≤32*lam := by
        simpa only [g,stoppingGoodComplex,Complex.norm_real] using stoppingGoodSource_bound pi hpi f hlam hcell x
      nlinarith [norm_nonneg (g x)]
    _ = (32*lam)*(∫ x : Fin 4 → ℝ, ‖g x‖) := integral_const_mul _ _
    _ ≤ _ := mul_le_mul_of_nonneg_left
      (by simpa only [g,stoppingGoodComplex,Complex.norm_real] using stoppingGoodSource_L1_bound pi hpi f hf lam)
      (by positivity)

end BryantVerification.ParabolicLp
