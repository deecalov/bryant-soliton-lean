import BryantSymmetry.WeightedGradientEstimate

noncomputable section
open MeasureTheory LineDeriv Set
open scoped ENNReal LineDeriv
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E]

theorem real_cutoff_mul_norm (c f : SchwartzMap E ℝ) (Ω : Set E) (hΩ : MeasurableSet Ω)
    {K : ℝ} (hK : 0 ≤ K) (hs : tsupport c ⊆ Ω) (hb : ∀ x, ‖c x‖ ≤ K) :
    lpNorm (schwartzProduct c f) 6 volume ≤ K * lpNorm (Ω.indicator f) 6 volume := by
  classical
  have hpoint (x : E) : ‖schwartzProduct c f x‖ ≤ ‖K • Ω.indicator (f : E → ℝ) x‖ := by
    rw [schwartzProduct_apply, norm_mul, norm_smul, Real.norm_of_nonneg hK]
    by_cases hx : x ∈ Ω
    · rw [indicator_of_mem hx]
      exact mul_le_mul_of_nonneg_right (hb x) (norm_nonneg _)
    · have hc0 : c x = 0 := by
        by_contra h; exact hx (hs (subset_tsupport _ (Function.mem_support.2 h)))
      simp only [hc0, norm_zero, zero_mul]
      positivity
  have hmem := ((f.memLp 6 volume).indicator hΩ).const_smul K
  have hh := lpNorm_mono_norm_real ((schwartzProduct c f).memLp 6 volume).aestronglyMeasurable hmem hpoint
  rw [lpNorm_const_smul] at hh
  simpa only [coe_nnnorm, Real.norm_eq_abs, abs_of_nonneg hK] using hh

theorem weighted_gradient_outer_square (η f : SchwartzMap E ℝ) (m : E)
    (Ω : Set E) (hΩ : MeasurableSet Ω) (hs : tsupport η ⊆ Ω)
    {d : ℝ} (hd : 0 ≤ d) (hη : ∀ x, ‖η x‖ ≤ 1) (hηd : ∀ x, ‖(∂_{m} η) x‖ ≤ d) :
    lpNorm (schwartzProduct η (∂_{m} f)) 6 volume ^ 2 ≤
      6 * d * lpNorm (Ω.indicator f) 6 volume * lpNorm (schwartzProduct η (∂_{m} f)) 6 volume +
      5 * lpNorm (Ω.indicator f) 6 volume * lpNorm (Ω.indicator (∂_{m} (∂_{m} f) : SchwartzMap E ℝ)) 6 volume := by
  have hb := real_cutoff_mul_norm η f Ω hΩ (by norm_num : (0:ℝ) ≤ 1) hs hη
  have hc := real_cutoff_mul_norm η (∂_{m} (∂_{m} f)) Ω hΩ (by norm_num : (0:ℝ) ≤ 1) hs hη
  have ha := real_cutoff_mul_norm (∂_{m} η) f Ω hΩ hd
    ((SchwartzMap.tsupport_lineDerivOp_subset _ _).trans hs) hηd
  simp only [one_mul] at hb hc
  have hG : 0 ≤ lpNorm (schwartzProduct η (∂_{m} f)) 6 volume := lpNorm_nonneg
  have hfirst := mul_le_mul_of_nonneg_left ha
    (mul_nonneg (by norm_num : (0:ℝ) ≤ 6) hG)
  have hmain := mul_le_mul_of_nonneg_left
    (mul_le_mul hb hc lpNorm_nonneg lpNorm_nonneg) (by norm_num : (0:ℝ) ≤ 5)
  have hh := weighted_gradient_square η f m
  nlinarith only [hh, hfirst, hmain]

/-- Local gradient interpolation uses only function and Hessian norms on
the outer region. There is no outer gradient term to assume or absorb. -/
theorem real_local_gradient_epsilon (η f : SchwartzMap E ℝ) (m : E) (U Ω : Set E)
    (hU : MeasurableSet U) (hΩ : MeasurableSet Ω) (hs : tsupport η ⊆ Ω)
    (hηU : ∀ x ∈ U, η x = 1) {d ε : ℝ} (hd : 0 ≤ d) (hε : 0 < ε)
    (hη : ∀ x, ‖η x‖ ≤ 1) (hηd : ∀ x, ‖(∂_{m} η) x‖ ≤ d) :
    lpNorm (U.indicator (∂_{m} f : SchwartzMap E ℝ)) 6 volume ≤
      ε * lpNorm (Ω.indicator (∂_{m} (∂_{m} f) : SchwartzMap E ℝ)) 6 volume +
        (5 / (4 * ε) + 6 * d) * lpNorm (Ω.indicator f) 6 volume := by
  classical
  have hsq := weighted_gradient_outer_square η f m Ω hΩ hs hd hη hηd
  have hbound := gradient_quadratic_epsilon lpNorm_nonneg lpNorm_nonneg lpNorm_nonneg hd hε hsq
  have hinner := lpNorm_mono_norm_real
    (((∂_{m} f : SchwartzMap E ℝ).memLp 6 volume).indicator hU).aestronglyMeasurable
    ((schwartzProduct η (∂_{m} f)).memLp 6 volume) (fun x => by
      by_cases hx : x ∈ U
      · simp only [indicator_of_mem hx, schwartzProduct_apply, hηU x hx, one_mul, le_refl]
      · simp only [indicator_of_notMem hx, norm_zero]; exact norm_nonneg _)
  exact hinner.trans hbound

end BryantVerification.ParabolicLp
