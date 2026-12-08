import BryantSymmetry.RealGradientInterpolation

noncomputable section
open MeasureTheory LineDeriv
open scoped ENNReal LineDeriv
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 1200000
set_option backward.isDefEq.respectTransparency false
variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

def schwartzRe (f : SchwartzMap E ℂ) : SchwartzMap E ℝ :=
  SchwartzMap.postcompCLM (𝕜 := ℝ) Complex.reCLM f

def schwartzIm (f : SchwartzMap E ℂ) : SchwartzMap E ℝ :=
  SchwartzMap.postcompCLM (𝕜 := ℝ) Complex.imCLM f

theorem schwartz_postcomp_deriv {F G : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F]
    [NormedAddCommGroup G] [NormedSpace ℝ G] (L : F →L[ℝ] G) (m : E) (f : SchwartzMap E F) :
    ∂_{m} (SchwartzMap.postcompCLM L f) = SchwartzMap.postcompCLM L (∂_{m} f) := by
  ext x
  simp only [SchwartzMap.lineDerivOp_apply_eq_fderiv, SchwartzMap.postcompCLM_apply]
  have he : (SchwartzMap.postcompCLM L f : E → G) = fun y => L (f y) := rfl
  have hh := L.hasFDerivAt.comp x (f.hasFDerivAt x)
  change HasFDerivAt (fun y => L (f y)) _ x at hh
  rw [he, hh.fderiv]
  rfl

@[simp] theorem schwartzRe_deriv (m : E) (f : SchwartzMap E ℂ) :
    ∂_{m} (schwartzRe f) = schwartzRe (∂_{m} f) := schwartz_postcomp_deriv _ _ _

@[simp] theorem schwartzIm_deriv (m : E) (f : SchwartzMap E ℂ) :
    ∂_{m} (schwartzIm f) = schwartzIm (∂_{m} f) := schwartz_postcomp_deriv _ _ _

variable {X : Type*} [MeasurableSpace X] {μ : Measure X}

theorem lpNorm_mono_norm_real {F G : Type*} [NormedAddCommGroup F] [NormedAddCommGroup G]
    {p : ℝ≥0∞} {f : X → F} {g : X → G} (hf : AEStronglyMeasurable f μ) (hg : MemLp g p μ)
    (h : ∀ x, ‖f x‖ ≤ ‖g x‖) : lpNorm f p μ ≤ lpNorm g p μ := by
  have hh := ENNReal.toReal_mono hg.eLpNorm_ne_top (eLpNorm_mono h)
  simpa only [toReal_eLpNorm hf, toReal_eLpNorm hg.aestronglyMeasurable] using hh

theorem lpNorm_norm_real {F : Type*} [NormedAddCommGroup F] {p : ℝ≥0∞} {f : X → F}
    (hf : MemLp f p μ) : lpNorm (fun x => ‖f x‖) p μ = lpNorm f p μ := by
  exact le_antisymm
    (lpNorm_mono_norm_real hf.aestronglyMeasurable.norm hf (fun x => by simp))
    (lpNorm_mono_norm_real hf.aestronglyMeasurable hf.norm (fun x => by simp))

variable [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E]

theorem schwartzRe_lpNorm_le (f : SchwartzMap E ℂ) (p : ℝ≥0∞) :
    lpNorm (schwartzRe f) p volume ≤ lpNorm f p volume :=
  lpNorm_mono_norm_real ((schwartzRe f).memLp p volume).aestronglyMeasurable (f.memLp p volume)
    (fun x => Complex.abs_re_le_norm (f x))

theorem schwartzIm_lpNorm_le (f : SchwartzMap E ℂ) (p : ℝ≥0∞) :
    lpNorm (schwartzIm f) p volume ≤ lpNorm f p volume :=
  lpNorm_mono_norm_real ((schwartzIm f).memLp p volume).aestronglyMeasurable (f.memLp p volume)
    (fun x => Complex.abs_im_le_norm (f x))

theorem schwartz_lpNorm_le_re_add_im (f : SchwartzMap E ℂ) {p : ℝ≥0∞} (hp : 1 ≤ p) :
    lpNorm f p volume ≤ lpNorm (schwartzRe f) p volume + lpNorm (schwartzIm f) p volume := by
  have hr := ((schwartzRe f).memLp p volume).norm
  have hi := ((schwartzIm f).memLp p volume).norm
  have hh := lpNorm_mono_norm_real (f.memLp p volume).aestronglyMeasurable (hr.add hi)
    (fun x => by
      change ‖f x‖ ≤ ‖‖(f x).re‖ + ‖(f x).im‖‖
      rw [Real.norm_of_nonneg (add_nonneg (norm_nonneg _) (norm_nonneg _))]
      simpa only [Real.norm_eq_abs] using Complex.norm_le_abs_re_add_abs_im (f x))
  exact hh.trans ((lpNorm_add_le hr (g := fun x => ‖schwartzIm f x‖) hp).trans_eq
    (by rw [lpNorm_norm_real ((schwartzRe f).memLp p volume), lpNorm_norm_real ((schwartzIm f).memLp p volume)]))

theorem complex_schwartz_gradient_epsilon (f : SchwartzMap E ℂ) (m : E) {ε : ℝ} (hε : 0 < ε) :
    lpNorm (∂_{m} f : SchwartzMap E ℂ) 6 volume ≤
      ε * lpNorm (∂_{m} (∂_{m} f) : SchwartzMap E ℂ) 6 volume + (5 / ε) * lpNorm f 6 volume := by
  have hr := real_schwartz_gradient_epsilon (schwartzRe f) m (half_pos hε)
  have hi := real_schwartz_gradient_epsilon (schwartzIm f) m (half_pos hε)
  simp only [schwartzRe_deriv, schwartzIm_deriv] at hr hi
  have hdR := schwartzRe_lpNorm_le (∂_{m} (∂_{m} f)) 6
  have hdI := schwartzIm_lpNorm_le (∂_{m} (∂_{m} f)) 6
  have hfR := schwartzRe_lpNorm_le f 6
  have hfI := schwartzIm_lpNorm_le f 6
  have hc : 0 ≤ 5 / (4 * (ε / 2)) := by positivity
  have hsum := (schwartz_lpNorm_le_re_add_im (∂_{m} f) (by norm_num : (1:ℝ≥0∞) ≤ 6)).trans (add_le_add hr hi)
  have hR := add_le_add (mul_le_mul_of_nonneg_left hdR (half_pos hε).le) (mul_le_mul_of_nonneg_left hfR hc)
  have hI := add_le_add (mul_le_mul_of_nonneg_left hdI (half_pos hε).le) (mul_le_mul_of_nonneg_left hfI hc)
  have he : 5 / (4 * (ε / 2)) + 5 / (4 * (ε / 2)) = 5 / ε := by field_simp; ring
  have heF := congrArg (fun x : ℝ => x * lpNorm f 6 volume) he
  nlinarith only [hsum.trans (add_le_add hR hI), heF]

end BryantVerification.ParabolicLp
