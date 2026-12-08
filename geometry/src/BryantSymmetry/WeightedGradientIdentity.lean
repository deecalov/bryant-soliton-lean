import BryantSymmetry.SchwartzRealImag

noncomputable section
open MeasureTheory LineDeriv
open scoped ENNReal LineDeriv
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

theorem schwartzProduct_deriv (m : E) (f g : SchwartzMap E ℝ) :
    ∂_{m} (schwartzProduct f g) = schwartzProduct (∂_{m} f) g + schwartzProduct f (∂_{m} g) := by
  ext x
  simp only [SchwartzMap.lineDerivOp_apply_eq_fderiv, add_apply, schwartzProduct_apply]
  have he : (schwartzProduct f g : E → ℝ) = f * g := rfl
  rw [he, fderiv_mul f.differentiableAt g.differentiableAt]
  simp only [add_apply, smul_apply, smul_eq_mul]
  ring

def weightedGradientError (η f : SchwartzMap E ℝ) (m : E) : SchwartzMap E ℝ :=
  schwartzProduct (schwartzPositivePower (schwartzProduct η (∂_{m} f)) 4)
    (schwartzProduct (∂_{m} η) f)

def weightedGradientMain (η f : SchwartzMap E ℝ) (m : E) : SchwartzMap E ℝ :=
  schwartzProduct (schwartzPositivePower (schwartzProduct η (∂_{m} f)) 3)
    (schwartzProduct (schwartzProduct η f) (schwartzProduct η (∂_{m} (∂_{m} f))))

variable [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E]

theorem schwartz_sixth_moment (f : SchwartzMap E ℝ) : lpNorm f 6 volume ^ 6 = ∫ x, f x ^ 6 := by
  rw [lpNorm_sixth_moment (f.memLp 6 volume).aestronglyMeasurable]
  apply integral_congr_ae
  filter_upwards [] with x
  rw [Real.norm_eq_abs, pow_abs, abs_of_nonneg (by positivity : 0 ≤ f x ^ 6)]

/-- Exact weighted integration by parts. All error and principal terms
are genuine integrable Schwartz products. -/
theorem weighted_gradient_identity (η f : SchwartzMap E ℝ) (m : E) :
    lpNorm (schwartzProduct η (∂_{m} f)) 6 volume ^ 6 =
      -6 * (∫ x, weightedGradientError η f m x) -
       5 * (∫ x, weightedGradientMain η f m x) := by
  let w := schwartzProduct (schwartzPositivePower η 5) (schwartzPositivePower (∂_{m} f) 4)
  have hh := SchwartzMap.integral_mul_lineDerivOp_right_eq_neg_left w f m (μ := volume)
  have hl : (fun x => w x * (∂_{m} f) x) =
      (fun x => schwartzProduct η (∂_{m} f) x ^ 6) := by
    funext x
    simp only [w, schwartzProduct_apply, schwartzPositivePower_apply]
    ring
  have hr : (fun x => (∂_{m} w) x * f x) =
      (fun x => 6 * weightedGradientError η f m x + 5 * weightedGradientMain η f m x) := by
    funext x
    simp only [w, schwartzProduct_deriv, add_apply, schwartzProduct_apply,
      schwartzPositivePower_deriv, schwartzPositivePower_apply, weightedGradientError,
      weightedGradientMain]
    norm_num
    ring
  rw [hl, hr] at hh
  rw [integral_add ((weightedGradientError η f m).integrable.const_mul 6)
    ((weightedGradientMain η f m).integrable.const_mul 5), integral_const_mul, integral_const_mul] at hh
  rw [schwartz_sixth_moment]
  nlinarith only [hh]

end BryantVerification.ParabolicLp
