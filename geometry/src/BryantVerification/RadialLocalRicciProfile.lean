import BryantVerification.RadialCoefficientGermTransfer
import BryantVerification.RadialProfileCurvature
import BryantVerification.CartesianSectional

/-! # Local Ricci formulas from the actual positive-radius coefficient germs -/

namespace BryantVerification

open Set Filter CartesianChart
open scoped Topology ContDiff

theorem ricci_axis_radial_profile {N : ℕ} {A A1 A2 B B1 B2 : ℝ → ℝ}
    (hD : CoefficientData A A1 A2 B B1 B2) {s : ℝ} (hs : 0 < s) (z : Fin N) :
    ricci (gCart A B) (ginvCart A B) (axisPt z (Real.sqrt s)) z z =
      -((N : ℝ) - 1) * radialProfileSlope A A1 A2 s := by
  have hΓ := christoffel_gCart (N := N) hD.hAd hD.hBd hD.hAne hD.hnorm
    (coeffP_rel hD) coeffQ_rel (coeffR_rel hD)
  rw [ricci_axis_zz hΓ (coeffP_hasDeriv hD) (coeffQ_hasDeriv hD) (coeffR_hasDeriv hD),
    Real.mul_self_sqrt hs.le]
  have hn1 := coefficientData_norm_deriv hD s
  have hb : B s = (1 - A s) / s := (eq_div_iff hs.ne').mpr (by linarith [hD.hnorm s])
  have hb1 : B1 s = -(A1 s + B s) / s := (eq_div_iff hs.ne').mpr (by linarith)
  unfold radialProfileSlope radialAreaSlope coeffP coeffQ coeffR coeffP1
  rw [hb1, hb]
  field_simp [hD.hAne s, hs.ne']
  ring

theorem ricci_local_axis_radial_profile {N : ℕ} {A B : ℝ → ℝ}
    (hB : ContDiffOn ℝ ∞ B (Ioi 0)) (hpos : ∀ s, 0 < A s)
    (hnorm : ∀ s, A s + s * B s = 1) {s : ℝ} (hs : 0 < s) (z : Fin N) :
    ricci (gCart A B) (fun y => (gCart A B y)⁻¹) (axisPt z (Real.sqrt s)) z z =
      -((N : ℝ) - 1) * radialProfileSlope A (deriv A) (deriv (deriv A)) s := by
  obtain ⟨C, D, hC, hD, hCpos, hCDnorm, hCA, hDB⟩ :=
    exists_positive_gauge_coefficient_germ isOpen_Ioi hB (fun t _ => hpos t) hnorm hs
  let x := axisPt z (Real.sqrt s)
  have hsq : CartesianChart.sq x = s := by simp only [x, sq_axisPt, Real.mul_self_sqrt hs.le]
  have hCAx : C =ᶠ[𝓝 (CartesianChart.sq x)] A := by simpa only [hsq] using hCA
  have hDBx : D =ᶠ[𝓝 (CartesianChart.sq x)] B := by simpa only [hsq] using hDB
  rw [← ricci_eq_of_metric_germ (gCart_coefficient_germ hCAx hDBx)
    (ginvCart_coefficient_germ hCAx hDBx hCpos hCDnorm)]
  have heq := ricci_axis_radial_profile
    (coefficientData_of_smooth_positive_gauge hC hD hCpos hCDnorm) hs z
  simpa only [radialProfileSlope, radialAreaSlope, hCA.eq_of_nhds, hCA.deriv_eq,
    hCA.deriv.deriv_eq] using heq

theorem ricci_positive_of_local_profile {N : ℕ} {A B : ℝ → ℝ}
    (hB : ContDiffOn ℝ ∞ B (Ioi 0)) (hpos : ∀ s, 0 < A s)
    (hnorm : ∀ s, A s + s * B s = 1) (hN : 2 ≤ N) {x : Fin N → ℝ} (hx : x ≠ 0)
    (hH : radialProfile A (deriv A) (CartesianChart.sq x) < 1)
    (hK : radialProfileSlope A (deriv A) (deriv (deriv A)) (CartesianChart.sq x) < 0)
    (v : Fin N → ℝ) (hv : v ≠ 0) :
    0 < ricciQuadratic (gCart A B) (fun y => (gCart A B y)⁻¹) x v := by
  have hs := sq_pos_of_ne_zero hx
  obtain ⟨C, D, hC, hD, hCpos, hCDnorm, hCA, hDB⟩ :=
    exists_positive_gauge_coefficient_germ isOpen_Ioi hB (fun t _ => hpos t) hnorm hs
  let cD := coefficientData_of_smooth_positive_gauge hC hD hCpos hCDnorm
  have hprofiles : radialProfile C (deriv C) (CartesianChart.sq x) =
      radialProfile A (deriv A) (CartesianChart.sq x) := by
    simp only [radialProfile, radialAreaSlope, hCA.eq_of_nhds, hCA.deriv_eq]
  have hslopes : radialProfileSlope C (deriv C) (deriv (deriv C)) (CartesianChart.sq x) =
      radialProfileSlope A (deriv A) (deriv (deriv A)) (CartesianChart.sq x) := by
    simp only [radialProfileSlope, radialAreaSlope, hCA.eq_of_nhds, hCA.deriv_eq, hCA.deriv.deriv_eq]
  obtain ⟨hcurv, hrad⟩ := curvature_coefficients_of_radial_profile cD hs
  have hcpos : 0 < curvatureC (coeffP C (deriv C)) (coeffQ D (deriv C)) (CartesianChart.sq x) := by
    rw [hcurv, hprofiles]
    exact div_pos (sub_pos.mpr hH) hs
  have hrpos : 0 < curvatureC (coeffP C (deriv C)) (coeffQ D (deriv C)) (CartesianChart.sq x) -
      CartesianChart.sq x * curvatureE (coeffP C (deriv C)) (coeffP1 C (deriv C) (deriv (deriv C)))
        (coeffR C (deriv C) D (deriv D)) (CartesianChart.sq x) := by
    rw [hrad, hslopes]
    exact neg_pos.mpr hK
  have hR := ricciQuadratic_pos_of_coefficients
    (christoffel_gCart cD.hAd cD.hBd cD.hAne cD.hnorm (coeffP_rel cD) coeffQ_rel (coeffR_rel cD))
    (coeffP_hasDeriv cD) (coeffQ_hasDeriv cD) (coeffR_hasDeriv cD) hN x v hv (hCpos _)
    (hCDnorm _) (curvature_metric_compatibility cD _) hcpos hrpos
  have hRij := ricci_eq_of_metric_germ (gCart_coefficient_germ hCA hDB)
    (ginvCart_coefficient_germ hCA hDB hCpos hCDnorm)
  simpa only [ricciQuadratic, metricPair, cartDot, hRij] using hR

end BryantVerification
