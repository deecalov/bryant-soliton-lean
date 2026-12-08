import BryantSymmetry.SpacetimeMorrey

noncomputable section
set_option autoImplicit false
open MeasureTheory Set
open scoped ENNReal ContDiff
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 1000000
set_option backward.isDefEq.respectTransparency false
local notation "ST" => WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))

theorem schwartz_postcomp_gradient_norm_le (L : ℂ →L[ℝ] ℝ) (hL : ‖L‖ ≤ 1)
    (f : SchwartzMap ST ℂ) (z : ST) :
    ‖fderiv ℝ (SchwartzMap.postcompCLM (𝕜 := ℝ) L f) z‖ ≤ ‖fderiv ℝ f z‖ := by
  have hd := (L.hasFDerivAt.comp z (f.hasFDerivAt z)).fderiv
  change fderiv ℝ (SchwartzMap.postcompCLM (𝕜 := ℝ) L f) z = _ at hd
  rw [hd]
  exact (L.opNorm_comp_le _).trans (by nlinarith [norm_nonneg (fderiv ℝ f z)])

theorem complex_spacetime_morrey_uniform {z₀ : ST} {R : ℝ} (hR : 0 < R) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ (f : SchwartzMap ST ℂ),
      ∀ {x y : ST}, x ∈ Metric.ball z₀ (R/2) → y ∈ Metric.ball z₀ (R/2) →
      ‖f x-f y‖ ≤ C*(dist x y)^(1/3 : ℝ)*
        lpNorm (fun z => ‖fderiv ℝ f z‖) 6 (volume.restrict (Metric.ball z₀ R)) := by
  obtain ⟨C,hC,h⟩ := spacetime_morrey_uniform (z₀ := z₀) hR
  refine ⟨2*C,by positivity,?_⟩
  intro f x y hx hy
  let μ := volume.restrict (Metric.ball z₀ R)
  have hr := h ((schwartzRe f).smooth (⊤ : ℕ∞)) hx hy
  have hi := h ((schwartzIm f).smooth (⊤ : ℕ∞)) hx hy
  have hd := spacetime_gradient_memLp f 6 (Metric.ball z₀ R)
  have hreal : lpNorm (fun z => ‖fderiv ℝ (schwartzRe f) z‖) 6 μ ≤
      lpNorm (fun z => ‖fderiv ℝ f z‖) 6 μ :=
    lpNorm_mono_norm_real (spacetime_gradient_memLp (schwartzRe f) 6 _).aestronglyMeasurable hd
      (fun z => by simpa only [norm_norm,schwartzRe,schwartzIm] using
        schwartz_postcomp_gradient_norm_le Complex.reCLM (by simp) f z)
  have himag : lpNorm (fun z => ‖fderiv ℝ (schwartzIm f) z‖) 6 μ ≤
      lpNorm (fun z => ‖fderiv ℝ f z‖) 6 μ :=
    lpNorm_mono_norm_real (spacetime_gradient_memLp (schwartzIm f) 6 _).aestronglyMeasurable hd
      (fun z => by simpa only [norm_norm,schwartzRe,schwartzIm] using
        schwartz_postcomp_gradient_norm_le Complex.imCLM (by simp) f z)
  rw [toReal_eLpNorm (spacetime_gradient_memLp (schwartzRe f) 6 _).aestronglyMeasurable] at hr
  rw [toReal_eLpNorm (spacetime_gradient_memLp (schwartzIm f) 6 _).aestronglyMeasurable] at hi
  have hn := Complex.norm_le_abs_re_add_abs_im (f x-f y)
  change ‖f x-f y‖ ≤ _ at hn
  have hnr : |(f x-f y).re| = ‖schwartzRe f x-schwartzRe f y‖ := rfl
  have hni : |(f x-f y).im| = ‖schwartzIm f x-schwartzIm f y‖ := rfl
  rw [hnr,hni] at hn
  have hc : 0 ≤ C*(dist x y)^(1/3 : ℝ) := mul_nonneg hC (Real.rpow_nonneg (dist_nonneg) _)
  have hR := hr.trans (mul_le_mul_of_nonneg_left hreal hc)
  have hI := hi.trans (mul_le_mul_of_nonneg_left himag hc)
  nlinarith only [hn,hR,hI]

end BryantVerification.ParabolicLp
