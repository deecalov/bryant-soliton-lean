import BryantVerification.CartesianCurvatureCoefficients
import BryantVerification.GeometricSolitonCompetitor

namespace BryantVerification

open CartesianChart

theorem curvature_coefficients_of_radial_profile
    {A A1 A2 B B1 B2 : ℝ → ℝ} (hD : CoefficientData A A1 A2 B B1 B2)
    {s : ℝ} (hs : 0 < s) :
    curvatureC (coeffP A A1) (coeffQ B A1) s = (1 - radialProfile A A1 s) / s ∧
    curvatureC (coeffP A A1) (coeffQ B A1) s -
      s * curvatureE (coeffP A A1) (coeffP1 A A1 A2) (coeffR A A1 B B1) s =
        -radialProfileSlope A A1 A2 s := by
  have hn := hD.hnorm s
  have hn1 := coefficientData_norm_deriv hD s
  have hb : B s = (1 - A s) / s := (eq_div_iff hs.ne').mpr (by linarith)
  have hb1 : B1 s = -(A1 s + B s) / s := (eq_div_iff hs.ne').mpr (by linarith)
  constructor
  · unfold curvatureC coeffP coeffQ radialProfile radialAreaSlope
    rw [hb]
    field_simp [hD.hAne s, hs.ne']
    ring
  · unfold curvatureC curvatureE coeffP coeffP1 coeffQ coeffR
      radialProfileSlope radialAreaSlope
    rw [hb1, hb]
    field_simp [hD.hAne s, hs.ne']
    ring

end BryantVerification
