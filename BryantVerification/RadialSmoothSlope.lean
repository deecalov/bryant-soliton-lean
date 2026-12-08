import BryantVerification.RadialPathIntegral
import Mathlib.Analysis.Calculus.DSlope
import Mathlib.Analysis.Calculus.ContDiff.Deriv

/-! # Smooth divided differences from the bounded path integral -/

namespace BryantVerification

open Set Filter MeasureTheory
open scoped Topology ContDiff

set_option backward.isDefEq.respectTransparency false

noncomputable def radialAverage (f : ℝ → ℝ) (r : ℝ) : ℝ :=
  ∫ t in (0 : ℝ)..1, f (t * r)

theorem radialAverage_contDiff_nat (n : ℕ) {f : ℝ → ℝ} (hf : ContDiff ℝ n f) :
    ContDiff ℝ n (radialAverage f) := by
  let path : C(FlowPathDomain, ℝ) := ⟨fun t => (t : ℝ), continuous_subtype_val⟩
  have hp : ContDiff ℝ n (fun r : ℝ => r • path) := contDiff_id.smul contDiff_const
  have h := (ContinuousMap.evalCLM ℝ (⟨1, by norm_num⟩ : FlowPathDomain)).contDiff.comp
    (flowPathIntegral.contDiff.comp ((pathComposition_contDiff_nat n hf).comp hp))
  convert h using 1
  funext r
  symm
  change flowPathIntegral (pathComposition f hf.continuous (r • path))
    (⟨1, by norm_num⟩ : FlowPathDomain) = radialAverage f r
  rw [flowPathIntegral_apply]
  unfold radialAverage
  apply intervalIntegral.integral_congr
  intro t ht
  have ht' : t ∈ Icc (-1 : ℝ) 1 := by
    rw [uIcc_of_le (by norm_num)] at ht
    exact ⟨by linarith [ht.1], ht.2⟩
  simp only [flowPathExtend, projIcc_of_mem (by norm_num) ht', pathComposition_apply,
    ContinuousMap.smul_apply, path, ContinuousMap.coe_mk, smul_eq_mul]
  rw [mul_comm]

theorem radialAverage_contDiff {f : ℝ → ℝ} (hf : ContDiff ℝ ∞ f) :
    ContDiff ℝ ∞ (radialAverage f) := by
  rw [contDiff_infty]
  intro n
  exact radialAverage_contDiff_nat n (hf.of_le (by exact_mod_cast le_top))

theorem dslope_eq_radialAverage_deriv {f : ℝ → ℝ} (hf : ContDiff ℝ 1 f) (r : ℝ) :
    dslope f 0 r = radialAverage (deriv f) r := by
  by_cases hr : r = 0
  · subst r
    simp [dslope_same, radialAverage]
  · have hc : Continuous (deriv f) := hf.continuous_deriv_one
    have hd : ∀ t : ℝ, HasDerivAt (fun u => f (u * r)) (r * deriv f (t * r)) t := by
      intro t
      refine ((hf.differentiable (by simp) (t * r)).hasDerivAt.comp t
        ((hasDerivAt_id t).mul_const r)).congr_deriv ?_
      simp only [one_mul]
      ring
    have hi := intervalIntegral.integral_eq_sub_of_hasDerivAt (fun t _ => hd t)
      ((hc.comp (continuous_id.mul_const r)).const_mul r |>.intervalIntegrable 0 1)
    rw [intervalIntegral.integral_const_mul] at hi
    simp only [one_mul, zero_mul] at hi
    have hs := sub_smul_dslope f 0 r
    simp only [sub_zero, smul_eq_mul] at hs
    exact mul_left_cancel₀ hr (hs.trans hi.symm)

theorem contDiff_dslope_zero {f : ℝ → ℝ} (hf : ContDiff ℝ ∞ f) :
    ContDiff ℝ ∞ (dslope f 0) := by
  have h := radialAverage_contDiff (contDiff_infty_iff_deriv.mp hf).2
  rwa [funext (dslope_eq_radialAverage_deriv (hf.of_le (by simp)))]

theorem contDiff_dslope_zero_nat (n : ℕ) {f : ℝ → ℝ}
    (hf : ContDiff ℝ (n + 1 : ℕ) f) : ContDiff ℝ n (dslope f 0) := by
  have hderiv : ContDiff ℝ n (deriv f) := by
    apply ContDiff.deriv'
    simpa only [Nat.cast_add, Nat.cast_one] using hf
  have h := radialAverage_contDiff_nat n hderiv
  have h1 : ContDiff ℝ 1 f := hf.of_le (by norm_cast; omega)
  rwa [funext (dslope_eq_radialAverage_deriv h1)]

end BryantVerification
