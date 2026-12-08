import BryantVerification.RadialCoefficientLocalization
import BryantVerification.RadialSmoothLocalization
import BryantVerification.RadialSphericalTensorEquation
import BryantVerification.CoordinateGeodesicCurvatureGerms

/-! # Local extraction of the spherical equation, without tip coefficient jets -/

namespace BryantVerification

open Set Filter CartesianChart
open scoped Topology ContDiff

set_option backward.isDefEq.respectTransparency false

theorem gCart_inverse_eq {N : ℕ} {A B : ℝ → ℝ} (x : Fin N → ℝ)
    (hA : A (CartesianChart.sq x) ≠ 0)
    (hnorm : A (CartesianChart.sq x) + CartesianChart.sq x * B (CartesianChart.sq x) = 1) :
    (gCart A B x)⁻¹ = ginvCart A B x := by
  apply Matrix.inv_eq_left_inv
  ext i j
  simpa only [Matrix.mul_apply, Matrix.one_apply, gCart_symm] using
    ginvCart_mul_gCart A B x hA hnorm i j

theorem sphericalSteadyResidual_of_local_axis_soliton
    {N : ℕ} {A B Fp : ℝ → ℝ} {U : Set ℝ}
    (hU : IsOpen U) (hB : ContDiffOn ℝ ∞ B U) (hFp : ContDiffOn ℝ ∞ Fp U)
    (hpos : ∀ s ∈ U, 0 < A s) (hnorm : ∀ s, A s + s * B s = 1)
    {s : ℝ} (hs : 0 < s) (hsU : s ∈ U) (z a : Fin N) (haz : a ≠ z)
    (hsol : ricci (gCart A B) (fun y => (gCart A B y)⁻¹) (axisPt z (Real.sqrt s)) a a +
      hess (gCart A B) (fun y => (gCart A B y)⁻¹) (fun x => Fp (CartesianChart.sq x))
        (axisPt z (Real.sqrt s)) a a = 0) :
    sphericalSteadyResidual (N : ℝ) A (deriv Fp) s = 0 := by
  obtain ⟨C, D, hC, hD, hCpos, hCDnorm, hCA, hDB⟩ :=
    exists_positive_gauge_coefficient_germ hU hB hpos hnorm hsU
  obtain ⟨V, hV, hVF⟩ := exists_smooth_global_extension_germ hU hFp hsU
  let x := axisPt z (Real.sqrt s)
  have hsq : CartesianChart.sq x = s := by
    simp only [x, sq_axisPt, Real.mul_self_sqrt hs.le]
  have hsqt : Tendsto (fun y : Fin N → ℝ => CartesianChart.sq y) (𝓝 x) (𝓝 s) := by
    simpa only [hsq] using (hasFDerivAt_sq' x).continuousAt.tendsto
  have hmetric : gCart C D =ᶠ[𝓝 x] gCart A B := by
    filter_upwards [hCA.comp_tendsto hsqt, hDB.comp_tendsto hsqt] with y hyC hyD
    dsimp only [Function.comp_def] at hyC hyD
    ext i j
    simp only [gCart, Matrix.of_apply, hyC, hyD]
  have hinverse : ginvCart C D =ᶠ[𝓝 x] fun y => (gCart A B y)⁻¹ := by
    filter_upwards [hmetric] with y hy
    rw [← gCart_inverse_eq y (hCpos _).ne' (hCDnorm _), hy]
  have hpotential : (fun y : Fin N → ℝ => V (CartesianChart.sq y)) =ᶠ[𝓝 x]
      fun y => Fp (CartesianChart.sq y) := hVF.comp_tendsto hsqt
  have hsol' : ricci (gCart C D) (ginvCart C D) x a a +
      hess (gCart C D) (ginvCart C D) (fun y => V (CartesianChart.sq y)) x a a = 0 := by
    rw [ricci_eq_of_metric_germ hmetric hinverse,
      hess_eq_of_metric_potential_germ (hi := fun y => (gCart A B y)⁻¹)
        hmetric hinverse.eq_of_nhds hpotential]
    exact hsol
  have hV1 : ContDiff ℝ ∞ (deriv V) := (contDiff_infty_iff_deriv.mp hV).2
  have heq := sphericalSteadyResidual_of_axis_soliton
    (coefficientData_of_smooth_positive_gauge hC hD hCpos hCDnorm)
    (fun t => (hV.differentiable (by simp) t).hasDerivAt)
    (fun t => (hV1.differentiable (by simp) t).hasDerivAt) hs z a haz hsol'
  simpa only [sphericalSteadyResidual, radialAreaSlope, hCA.eq_of_nhds,
    hCA.deriv_eq, hCA.deriv.deriv_eq, hVF.deriv_eq] using heq

end BryantVerification
