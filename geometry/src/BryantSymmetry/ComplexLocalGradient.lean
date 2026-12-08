import BryantSymmetry.LocalGradientInterpolation

noncomputable section
open MeasureTheory LineDeriv Set
open scoped ENNReal LineDeriv
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E]

theorem schwartzRe_lpNormOn_le (f : SchwartzMap E ℂ) (S : Set E) (hS : MeasurableSet S) :
    lpNorm (S.indicator (schwartzRe f)) 6 volume ≤ lpNorm (S.indicator f) 6 volume := by
  classical
  apply lpNorm_mono_norm_real (f := S.indicator (schwartzRe f : E → ℝ))
    (g := S.indicator (f : E → ℂ)) (p := 6) (μ := volume)
    (((schwartzRe f).memLp 6 volume).indicator hS).aestronglyMeasurable
    ((f.memLp 6 volume).indicator hS)
  intro x
  by_cases hx : x ∈ S
  · simp only [indicator_of_mem hx]
    exact Complex.abs_re_le_norm (f x)
  · simp only [indicator_of_notMem hx, norm_zero, le_refl]

theorem schwartzIm_lpNormOn_le (f : SchwartzMap E ℂ) (S : Set E) (hS : MeasurableSet S) :
    lpNorm (S.indicator (schwartzIm f)) 6 volume ≤ lpNorm (S.indicator f) 6 volume := by
  classical
  apply lpNorm_mono_norm_real (f := S.indicator (schwartzIm f : E → ℝ))
    (g := S.indicator (f : E → ℂ)) (p := 6) (μ := volume)
    (((schwartzIm f).memLp 6 volume).indicator hS).aestronglyMeasurable
    ((f.memLp 6 volume).indicator hS)
  intro x
  by_cases hx : x ∈ S
  · simp only [indicator_of_mem hx]
    exact Complex.abs_im_le_norm (f x)
  · simp only [indicator_of_notMem hx, norm_zero, le_refl]

theorem schwartz_lpNormOn_le_re_add_im (f : SchwartzMap E ℂ) (S : Set E) (hS : MeasurableSet S) :
    lpNorm (S.indicator f) 6 volume ≤
      lpNorm (S.indicator (schwartzRe f)) 6 volume + lpNorm (S.indicator (schwartzIm f)) 6 volume := by
  classical
  let r := S.indicator (schwartzRe f : E → ℝ)
  let i := S.indicator (schwartzIm f : E → ℝ)
  have hr : MemLp r 6 volume := ((schwartzRe f).memLp 6 volume).indicator hS
  have hi : MemLp i 6 volume := ((schwartzIm f).memLp 6 volume).indicator hS
  have hh := lpNorm_mono_norm_real ((f.memLp 6 volume).indicator hS).aestronglyMeasurable
    (hr.norm.add hi.norm) (fun x => by
      by_cases hx : x ∈ S
      · simp only [r, i, Pi.add_apply, indicator_of_mem hx]
        change ‖f x‖ ≤ ‖‖(f x).re‖ + ‖(f x).im‖‖
        rw [Real.norm_of_nonneg (add_nonneg (norm_nonneg _) (norm_nonneg _))]
        simpa only [Real.norm_eq_abs] using Complex.norm_le_abs_re_add_abs_im (f x)
      · simp only [r, i, Pi.add_apply, indicator_of_notMem hx, norm_zero, add_zero, le_refl])
  exact hh.trans ((lpNorm_add_le hr.norm (g := fun x => ‖i x‖) (by norm_num)).trans_eq
    (by rw [lpNorm_norm_real hr, lpNorm_norm_real hi]))

theorem complex_local_gradient_epsilon (η : SchwartzMap E ℝ) (f : SchwartzMap E ℂ) (m : E)
    (U Ω : Set E) (hU : MeasurableSet U) (hΩ : MeasurableSet Ω) (hs : tsupport η ⊆ Ω)
    (hηU : ∀ x ∈ U, η x = 1) {d ε : ℝ} (hd : 0 ≤ d) (hε : 0 < ε)
    (hη : ∀ x, ‖η x‖ ≤ 1) (hηd : ∀ x, ‖(∂_{m} η) x‖ ≤ d) :
    lpNorm (U.indicator (∂_{m} f : SchwartzMap E ℂ)) 6 volume ≤
      ε * lpNorm (Ω.indicator (∂_{m} (∂_{m} f) : SchwartzMap E ℂ)) 6 volume +
        (5 / ε + 12 * d) * lpNorm (Ω.indicator f) 6 volume := by
  have hr := real_local_gradient_epsilon η (schwartzRe f) m U Ω hU hΩ hs hηU hd (half_pos hε) hη hηd
  have hi := real_local_gradient_epsilon η (schwartzIm f) m U Ω hU hΩ hs hηU hd (half_pos hε) hη hηd
  simp only [schwartzRe_deriv, schwartzIm_deriv] at hr hi
  have hdR := schwartzRe_lpNormOn_le (∂_{m} (∂_{m} f)) Ω hΩ
  have hdI := schwartzIm_lpNormOn_le (∂_{m} (∂_{m} f)) Ω hΩ
  have hfR := schwartzRe_lpNormOn_le f Ω hΩ
  have hfI := schwartzIm_lpNormOn_le f Ω hΩ
  have hc : 0 ≤ 5 / (4 * (ε / 2)) + 6 * d := by positivity
  have hsum := (schwartz_lpNormOn_le_re_add_im (∂_{m} f) U hU).trans (add_le_add hr hi)
  have hR := add_le_add (mul_le_mul_of_nonneg_left hdR (half_pos hε).le) (mul_le_mul_of_nonneg_left hfR hc)
  have hI := add_le_add (mul_le_mul_of_nonneg_left hdI (half_pos hε).le) (mul_le_mul_of_nonneg_left hfI hc)
  have he : 2 * (5 / (4 * (ε / 2)) + 6 * d) = 5 / ε + 12 * d := by field_simp; ring
  have heF := congrArg (fun x : ℝ => x * lpNorm (Ω.indicator f) 6 volume) he
  nlinarith only [hsum.trans (add_le_add hR hI), heF]

local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)

theorem heatFirstSixNormOn_interpolate (b : OrthonormalBasis (Fin 3) ℝ E3)
    (η : SchwartzMap ST3 ℝ) (f : SchwartzMap ST3 ℂ) (U Ω : Set ST3)
    (hU : MeasurableSet U) (hΩ : MeasurableSet Ω) (hs : tsupport η ⊆ Ω)
    (hηU : ∀ x ∈ U, η x = 1) {d ε : ℝ} (hd : 0 ≤ d) (hε : 0 < ε)
    (hη : ∀ x, ‖η x‖ ≤ 1) (hηd : ∀ i x, ‖(∂_{heatSpaceDirection (b i)} η) x‖ ≤ d) :
    heatFirstSixNormOn b f U ≤ ε * heatSecondSixNormOn b f Ω +
      3 * (5 / ε + 12 * d) * lpNorm (Ω.indicator f) 6 volume := by
  have hi (i : Fin 3) := complex_local_gradient_epsilon η f (heatSpaceDirection (b i)) U Ω
    hU hΩ hs hηU hd hε hη (hηd i)
  have hsum := Finset.sum_le_sum (fun i (hi' : i ∈ (Finset.univ : Finset (Fin 3))) => hi i)
  have hdiag : (∑ i, lpNorm (Ω.indicator (spaceSecondSchwartz (b i) (b i) f)) 6 volume) ≤
      heatSecondSixNormOn b f Ω := by
    apply Finset.sum_le_sum
    intro i hi'
    exact Finset.single_le_sum
      (f := fun j : Fin 3 => lpNorm (Ω.indicator (spaceSecondSchwartz (b i) (b j) f)) 6 volume)
      (fun j hj => lpNorm_nonneg) (Finset.mem_univ i)
  have hdε := mul_le_mul_of_nonneg_left hdiag hε.le
  simp only [Finset.sum_add_distrib, ← Finset.mul_sum, Finset.sum_const, Finset.card_univ,
    Fintype.card_fin, nsmul_eq_mul] at hsum
  norm_num only [Nat.cast_ofNat] at hsum
  simp only [spaceSecondSchwartz] at hdε
  unfold heatFirstSixNormOn
  nlinarith only [hsum, hdε]

end BryantVerification.ParabolicLp
