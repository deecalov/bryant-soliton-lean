import BryantSymmetry.MarcinkiewiczInterpolation

noncomputable section
open MeasureTheory Set Filter Real
open scoped ENNReal
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
variable {X : Type*} [MeasurableSpace X] {mu : Measure X}

theorem L2_pairing_holder_six (f g : Lp ℂ 2 mu) :
    ‖inner ℂ f g‖ₑ ≤ eLpNorm (fun x => f x) 6 mu *
      eLpNorm (fun x => g x) ((6 : ℝ≥0∞) / 5) mu := by
  let : ENNReal.HolderTriple 6 ((6 : ℝ≥0∞) / 5) 1 := ⟨by
    rw [ENNReal.inv_div (.inl (by norm_num)) (.inl (by norm_num))]
    rw [inv_one, ← one_div (6 : ℝ≥0∞), ENNReal.div_add_div_same]
    norm_num only [Nat.reduceAdd]
    exact ENNReal.div_self (by norm_num) (by norm_num)⟩
  rw [L2.inner_def]
  apply (enorm_integral_le_lintegral_enorm _).trans
  have h := eLpNorm_le_eLpNorm_mul_eLpNorm_of_nnnorm (p := 6)
    (q := (6 : ℝ≥0∞) / 5) (r := 1) (Lp.aestronglyMeasurable f)
    (Lp.aestronglyMeasurable g) (inner ℂ) 1 (Eventually.of_forall fun x => by
      simpa only [one_mul] using nnnorm_inner_le_nnnorm (𝕜 := ℂ) (f x) (g x))
  simpa only [eLpNorm_one_eq_lintegral_enorm, ENNReal.coe_one, one_mul] using h

def sixMomentTrunc (g : Lp ℂ 2 mu) (R : ℝ) : ℝ≥0∞ :=
  ∫⁻ x in {x | ‖g x‖ ≤ R}, ENNReal.ofReal (‖g x‖ ^ 6) ∂mu

/-- A genuine L2 test for sixth-power duality, with its exact conjugate
norm and pairing. The cutoff needs no compact support or smoothness. -/
theorem exists_six_dual_test (g : Lp ℂ 2 mu) {R : ℝ} (_hR : 0 ≤ R) :
    sixMomentTrunc g R ≠ ⊤ ∧ ∃ H : Lp ℂ 2 mu,
      ‖inner ℂ g H‖ₑ = sixMomentTrunc g R ∧
      eLpNorm (fun x => H x) ((6 : ℝ≥0∞) / 5) mu =
        sixMomentTrunc g R ^ (5 / 6 : ℝ) := by
  classical
  let S : Set X := {x | ‖g x‖ ≤ R}
  have hS : MeasurableSet S := measurableSet_le (Lp.stronglyMeasurable g).measurable.norm measurable_const
  let h : X → ℂ := S.indicator (fun x => (‖g x‖ ^ 4 : ℂ) * g x)
  have hnorm (x : X) : ‖h x‖ = S.indicator (fun x => ‖g x‖ ^ 5) x := by
    by_cases hx : x ∈ S
    · simp only [h, indicator_of_mem hx, norm_mul, norm_pow, Complex.norm_real,
        norm_norm]
      ring
    · simp [h, hx]
  have hm : AEStronglyMeasurable h mu := by
    apply AEStronglyMeasurable.indicator _ hS
    exact ((Complex.continuous_ofReal.comp_aestronglyMeasurable
      (Lp.aestronglyMeasurable g).norm).pow 4).mul (Lp.aestronglyMeasurable g)
  have hh : MemLp h 2 mu := by
    apply (Lp.memLp g).of_le_mul hm
    apply Eventually.of_forall
    intro x
    rw [hnorm]
    by_cases hx : x ∈ S
    · rw [indicator_of_mem hx]
      change ‖g x‖ ≤ R at hx
      calc
        _ = ‖g x‖ ^ 4 * ‖g x‖ := by ring
        _ ≤ R ^ 4 * ‖g x‖ := mul_le_mul_of_nonneg_right
          (pow_le_pow_left₀ (norm_nonneg _) hx 4) (norm_nonneg _)
    · simp only [indicator_of_notMem hx]
      positivity
  let H : Lp ℂ 2 mu := hh.toLp h
  let m : X → ℝ := S.indicator (fun x => ‖g x‖ ^ 6)
  have hm0 (x : X) : 0 ≤ m x := indicator_nonneg (fun _ _ => by positivity) _
  have hsq : Integrable (fun x => ‖g x‖ ^ 2) mu := by
    simpa only [ENNReal.toReal_ofNat, Real.rpow_two] using
      (Lp.memLp g).integrable_norm_rpow (by norm_num) (by norm_num)
  have hmi : Integrable m mu := by
    apply (hsq.const_mul (R ^ 4)).mono'
      (((Lp.aestronglyMeasurable g).norm.pow 6).indicator hS)
    apply Eventually.of_forall
    intro x
    change ‖m x‖ ≤ R ^ 4 * ‖g x‖ ^ 2
    rw [Real.norm_eq_abs, abs_of_nonneg (hm0 x)]
    by_cases hx : x ∈ S
    · rw [show m x = ‖g x‖ ^ 6 from indicator_of_mem hx _]
      calc
        _ = ‖g x‖ ^ 4 * ‖g x‖ ^ 2 := by ring
        _ ≤ R ^ 4 * ‖g x‖ ^ 2 := mul_le_mul_of_nonneg_right
          (pow_le_pow_left₀ (norm_nonneg _) hx 4) (sq_nonneg _)
    · rw [show m x = 0 from indicator_of_notMem hx _]
      positivity
  have hE : sixMomentTrunc g R = ENNReal.ofReal (∫ x, m x ∂mu) := by
    rw [ofReal_integral_eq_lintegral_ofReal hmi (Eventually.of_forall hm0)]
    unfold sixMomentTrunc
    rw [← lintegral_indicator hS]
    apply lintegral_congr
    intro x
    by_cases hx : x ∈ S <;> simp [m, S, hx]
  refine ⟨hE ▸ ENNReal.ofReal_ne_top, H, ?_, ?_⟩
  · have hi : inner ℂ g H = (∫ x, m x ∂mu : ℝ) := by
      rw [L2.inner_def, ← integral_complex_ofReal]
      apply integral_congr_ae
      filter_upwards [hh.coeFn_toLp] with x hx
      change H x = h x at hx
      rw [hx]
      by_cases hxS : x ∈ S
      · rw [show h x = (‖g x‖ ^ 4 : ℂ) * g x from indicator_of_mem hxS _,
          show m x = ‖g x‖ ^ 6 from indicator_of_mem hxS _]
        simp only [RCLike.inner_apply]
        rw [mul_assoc, Complex.mul_conj, Complex.normSq_eq_norm_sq]
        push_cast
        ring
      · simp [h, m, hxS]
    rw [hi, hE, ← ofReal_norm, Complex.norm_real, Real.norm_eq_abs,
      abs_of_nonneg (integral_nonneg hm0)]
  · have he : ENNReal.ofReal (6 / 5 : ℝ) = (6 : ℝ≥0∞) / 5 := by
      rw [ENNReal.ofReal_div_of_pos (by norm_num)]
      norm_num
    rw [← he, eLpNorm_real_moment _ (by norm_num : (0 : ℝ) < 6 / 5)]
    norm_num only [one_div_div, div_one]
    congr 1
    calc
      _ = ∫⁻ x, ENNReal.ofReal (‖h x‖ ^ (6 / 5 : ℝ)) ∂mu := by
        apply lintegral_congr_ae
        filter_upwards [hh.coeFn_toLp] with x hx
        rw [hx]
      _ = sixMomentTrunc g R := by
        unfold sixMomentTrunc
        rw [← lintegral_indicator hS]
        apply lintegral_congr
        intro x
        rw [hnorm]
        by_cases hx : x ∈ S
        · rw [indicator_of_mem hx, indicator_of_mem hx,
            ← Real.rpow_natCast (‖g x‖) 5,
            ← Real.rpow_mul (norm_nonneg _)]
          norm_num
        · simp only [indicator_of_notMem hx, Real.zero_rpow (by norm_num : (6 / 5 : ℝ) ≠ 0),
            ENNReal.ofReal_zero]

end BryantVerification.ParabolicLp
