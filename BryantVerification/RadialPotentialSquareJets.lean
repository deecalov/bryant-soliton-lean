import BryantVerification.RadialNormalPotentialProfile

/-! # Second potential derivative under the actual change s = r² -/

namespace BryantVerification

open Filter
open scoped Topology ContDiff

theorem hasDerivAt_real_square (r : ℝ) : HasDerivAt (fun t : ℝ => t * t) (2 * r) r := by
  convert! (hasDerivAt_id' (x := r)).mul (hasDerivAt_id' (x := r)) using 1
  ring

theorem second_deriv_comp_square {F : ℝ → ℝ} {r : ℝ}
    (hF : ContDiffAt ℝ ∞ F (r * r)) :
    deriv (deriv (fun t : ℝ => F (t * t))) r = 2 * deriv F (r * r) +
      4 * (r * r) * deriv (deriv F) (r * r) := by
  have hF1 := hF.derivWithin (m := ∞) (by simp)
  have hnear : ∀ᶠ t in 𝓝 r, DifferentiableAt ℝ F (t * t) := by
    have h := (hF.of_le (show (1 : ℕ∞ω) ≤ ∞ by simp)).eventually (by simp)
    exact ((hasDerivAt_real_square r).continuousAt.tendsto.eventually h).mono
      fun _ ht => ht.differentiableAt one_ne_zero
  have heq : deriv (fun t : ℝ => F (t * t)) =ᶠ[𝓝 r]
      fun t => 2 * t * deriv F (t * t) := by
    filter_upwards [hnear] with t ht
    have hd := ht.hasDerivAt.comp (h := fun u : ℝ => u * u) t (hasDerivAt_real_square t)
    simpa only [mul_comm, Function.comp_def] using! hd.deriv
  have hd := (((hasDerivAt_id' (x := r)).const_mul 2).mul
    ((hF1.differentiableAt (by simp)).hasDerivAt.comp (h := fun u : ℝ => u * u) r (hasDerivAt_real_square r)))
  rw [heq.deriv_eq]
  convert! hd.deriv using 1
  dsimp only [Function.comp_def, Pi.mul_apply]
  ring

theorem deriv_zero_of_smooth_even {V : ℝ → ℝ} (hV : ContDiff ℝ ∞ V)
    (heven : ∀ r, V (-r) = V r) : deriv V 0 = 0 := by
  have hd := (hV.differentiable (by simp) 0).hasDerivAt
  have hd0 : HasDerivAt V (deriv V 0) (-(0 : ℝ)) := by simpa only [neg_zero] using hd
  have hneg := hd0.comp 0 (hasDerivAt_neg (0 : ℝ))
  change HasDerivAt (fun r => V (-r)) (deriv V 0 * (-1)) 0 at hneg
  rw [show (fun r => V (-r)) = V from funext heven] at hneg
  have h := hd.unique hneg
  linarith

end BryantVerification
