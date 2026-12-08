import BryantVerification.RadialCoefficientGermTransfer

/-! # The radial tensor component is extracted with only positive-radius jets -/

namespace BryantVerification

open Set Filter CartesianChart
open scoped Topology ContDiff

theorem radialEquation_of_axis_soliton
    {N : ℕ} {A A1 A2 B B1 B2 Fp F1 F2 : ℝ → ℝ}
    (hD : CoefficientData A A1 A2 B B1 B2)
    (hFp : ∀ s, HasDerivAt Fp (F1 s) s) (hF1 : ∀ s, HasDerivAt F1 (F2 s) s)
    {s : ℝ} (hs : 0 < s) (z : Fin N)
    (hsol : ricci (gCart A B) (ginvCart A B) (axisPt z (Real.sqrt s)) z z +
      hess (gCart A B) (ginvCart A B) (fun x => Fp (CartesianChart.sq x))
        (axisPt z (Real.sqrt s)) z z = 0) :
    2 * F1 s + 4 * s * F2 s - ((N : ℝ) - 1) * radialProfileSlope A A1 A2 s = 0 := by
  have hΓ := christoffel_gCart (N := N) hD.hAd hD.hBd hD.hAne hD.hnorm
    (coeffP_rel hD) coeffQ_rel (coeffR_rel hD)
  have hx := axis_radial hΓ (coeffP_hasDeriv hD) (coeffQ_hasDeriv hD)
    (coeffR_hasDeriv hD) hFp hF1 z (Real.sqrt s)
  rw [hsol, Real.mul_self_sqrt hs.le] at hx
  have hd := (hD.hAd s).add ((hasDerivAt_id' (x := s)).mul (hD.hBd s))
  have hz : HasDerivAt (fun t => A t + t * B t) 0 s := by
    rw [show (fun t => A t + t * B t) = (fun _ => (1 : ℝ)) from funext hD.hnorm]
    exact hasDerivAt_const s 1
  have hn1 : A1 s + (B s + s * B1 s) = 0 := by simpa only [one_mul] using hd.unique hz
  have hb : B s = (1 - A s) / s := (eq_div_iff hs.ne').mpr (by linarith [hD.hnorm s])
  have hb1 : B1 s = -(A1 s + B s) / s := (eq_div_iff hs.ne').mpr (by linarith)
  convert hx.symm using 1
  unfold radialProfileSlope radialAreaSlope coeffP coeffQ coeffR coeffP1
  rw [hb1, hb]
  field_simp [hD.hAne s, hs.ne']
  ring

theorem radialEquation_of_local_axis_soliton
    {N : ℕ} {A B Fp : ℝ → ℝ} {U : Set ℝ}
    (hU : IsOpen U) (hB : ContDiffOn ℝ ∞ B U) (hFp : ContDiffOn ℝ ∞ Fp U)
    (hpos : ∀ s ∈ U, 0 < A s) (hnorm : ∀ s, A s + s * B s = 1)
    {s : ℝ} (hs : 0 < s) (hsU : s ∈ U) (z : Fin N)
    (hsol : ricci (gCart A B) (fun y => (gCart A B y)⁻¹) (axisPt z (Real.sqrt s)) z z +
      hess (gCart A B) (fun y => (gCart A B y)⁻¹) (fun x => Fp (CartesianChart.sq x))
        (axisPt z (Real.sqrt s)) z z = 0) :
    2 * deriv Fp s + 4 * s * deriv (deriv Fp) s - ((N : ℝ) - 1) *
      radialProfileSlope A (deriv A) (deriv (deriv A)) s = 0 := by
  obtain ⟨C, D, hC, hD, hCpos, hCDnorm, hCA, hDB⟩ :=
    exists_positive_gauge_coefficient_germ hU hB hpos hnorm hsU
  obtain ⟨V, hV, hVF⟩ := exists_smooth_global_extension_germ hU hFp hsU
  let x := axisPt z (Real.sqrt s)
  have hsq : CartesianChart.sq x = s := by simp only [x, sq_axisPt, Real.mul_self_sqrt hs.le]
  have hCAx : C =ᶠ[𝓝 (CartesianChart.sq x)] A := by simpa only [hsq] using hCA
  have hDBx : D =ᶠ[𝓝 (CartesianChart.sq x)] B := by simpa only [hsq] using hDB
  have hmetric := gCart_coefficient_germ hCAx hDBx
  have hinverse := ginvCart_coefficient_germ hCAx hDBx hCpos hCDnorm
  have hpotential : (fun y : Fin N → ℝ => V (CartesianChart.sq y)) =ᶠ[𝓝 x]
      fun y => Fp (CartesianChart.sq y) := by
    apply hVF.comp_tendsto
    simpa only [hsq] using (hasFDerivAt_sq' x).continuousAt.tendsto
  have hsol' : ricci (gCart C D) (ginvCart C D) x z z +
      hess (gCart C D) (ginvCart C D) (fun y => V (CartesianChart.sq y)) x z z = 0 := by
    rw [ricci_eq_of_metric_germ hmetric hinverse,
      hess_eq_of_metric_potential_germ (hi := fun y => (gCart A B y)⁻¹)
        hmetric hinverse.eq_of_nhds hpotential]
    exact hsol
  have hV1 : ContDiff ℝ ∞ (deriv V) := (contDiff_infty_iff_deriv.mp hV).2
  have heq := radialEquation_of_axis_soliton
    (coefficientData_of_smooth_positive_gauge hC hD hCpos hCDnorm)
    (fun t => (hV.differentiable (by simp) t).hasDerivAt)
    (fun t => (hV1.differentiable (by simp) t).hasDerivAt) hs z hsol'
  simpa only [radialProfileSlope, radialAreaSlope, hCA.eq_of_nhds,
    hCA.deriv_eq, hCA.deriv.deriv_eq, hVF.deriv_eq, hVF.deriv.deriv_eq] using heq

end BryantVerification
