import BryantSymmetry.HeatParabolicFreezing

noncomputable section
open MeasureTheory LineDeriv
open scoped ENNReal LineDeriv
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 1200000
set_option backward.isDefEq.respectTransparency false
variable {E 𝕜 : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [RCLike 𝕜]

def schwartzProduct (f g : SchwartzMap E 𝕜) : SchwartzMap E 𝕜 :=
  SchwartzMap.pairing (ContinuousLinearMap.mul 𝕜 𝕜) f g

@[simp] theorem schwartzProduct_apply (f g : SchwartzMap E 𝕜) (x : E) :
    schwartzProduct f g x = f x * g x := rfl

def schwartzPositivePower (f : SchwartzMap E 𝕜) : ℕ → SchwartzMap E 𝕜 :=
  Nat.rec f (fun _ g => schwartzProduct f g)

@[simp] theorem schwartzPositivePower_apply (f : SchwartzMap E 𝕜) (n : ℕ) (x : E) :
    schwartzPositivePower f n x = f x ^ (n + 1) := by
  induction n with
  | zero => simp [schwartzPositivePower]
  | succ n ih =>
    change schwartzProduct f (schwartzPositivePower f n) x = _
    rw [schwartzProduct_apply, ih, pow_succ]
    ring

theorem schwartzPositivePower_deriv (f : SchwartzMap E 𝕜) (n : ℕ) (m x : E) :
    (∂_{m} (schwartzPositivePower f n)) x =
      (n + 1 : 𝕜) * f x ^ n * (∂_{m} f) x := by
  simp only [SchwartzMap.lineDerivOp_apply_eq_fderiv]
  have he : (schwartzPositivePower f n : E → 𝕜) = fun y => f y ^ (n + 1) := by
    funext y; exact schwartzPositivePower_apply f n y
  rw [he, fderiv_fun_pow (n + 1) f.differentiableAt]
  simp only [Nat.add_sub_cancel, nsmul_eq_mul, Nat.cast_add, Nat.cast_one,
    smul_apply, smul_eq_mul, mul_assoc]

variable [FiniteDimensional ℝ E] [MeasurableSpace E] [BorelSpace E]

/-- Exact sixth-power integration by parts for a genuine real Schwartz function. -/
theorem schwartz_sixth_gradient_identity (f : SchwartzMap E ℝ) (m : E) :
    (∫ x, ((∂_{m} f) x) ^ 6) =
      -5 * ∫ x, f x * ((∂_{m} f) x) ^ 4 * (∂_{m} (∂_{m} f)) x := by
  have hh := SchwartzMap.integral_mul_lineDerivOp_right_eq_neg_left
    (schwartzPositivePower (∂_{m} f) 4) f m (μ := volume)
  have hl : (fun x => schwartzPositivePower (∂_{m} f) 4 x * (∂_{m} f) x) =
      (fun x => ((∂_{m} f) x) ^ 6) := by
    funext x; simp only [schwartzPositivePower_apply]; ring
  have hr : (fun x => (∂_{m} (schwartzPositivePower (∂_{m} f) 4)) x * f x) =
      (fun x => 5 * (f x * ((∂_{m} f) x) ^ 4 * (∂_{m} (∂_{m} f)) x)) := by
    funext x; rw [schwartzPositivePower_deriv]; norm_num; ring
  rw [hl, hr, integral_const_mul] at hh
  simpa only [neg_mul] using hh

end BryantVerification.ParabolicLp
