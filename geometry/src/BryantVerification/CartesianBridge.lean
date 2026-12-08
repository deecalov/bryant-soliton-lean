import BryantVerification.SolitonReduction

/-!
# The bridge from the Cartesian coefficients to the profile

`P, Q, R, P₁, Q₁, F₁, F₂` are the coefficients of the connection and of the
potential in the Cartesian chart; `φ, f` are the warped profile and potential.
The relations between them are stated cleared of denominators, so nothing here
divides.

The point of these two lemmas is that the axis components of `Ric + Hess f` in
the Cartesian chart are, on the nose, the two residuals already proved in
`SolitonReduction` -- so the Cartesian route lands on the same ODE.
-/

namespace BryantVerification
namespace CartesianBridge

/-- The radial axis component, times `φ`, is the radial residual. -/
theorem bridge_radial (n φ φ1 φ2 f1 f2 t P Q R P1 F1 F2 : ℝ)
    (ht : t ≠ 0) (hφ : φ ≠ 0)
    (hP : t ^ 2 * φ * P = t * φ1 - φ)
    (hQ : t ^ 3 * Q = t - φ * φ1)
    (hR : t ^ 5 * φ * R = -(2 * t ^ 2 * φ1) + t * φ + φ ^ 2 * φ1)
    (hP1 : 2 * t ^ 4 * φ ^ 2 * P1
      = t ^ 2 * φ * φ2 - t ^ 2 * φ1 ^ 2 - t * φ * φ1 + 2 * φ ^ 2)
    (hF1 : 2 * t * F1 = f1)
    (hF2 : 4 * t ^ 3 * F2 = t * f2 - f1) :
    φ * (2 * F1 + 4 * F2 * t ^ 2 - 2 * F1 * t ^ 2 * (2 * P + Q + R * t ^ 2)
        + (n - 1) * (t ^ 2 * (P ^ 2 + P * Q + P * R * t ^ 2 + R) - P + Q - 2 * P1 * t ^ 2))
      = warpedRadialResidual n φ φ2 f2 := by
  have hPv : P = (t * φ1 - φ) / (t ^ 2 * φ) := by
    field_simp
    linear_combination hP
  have hQv : Q = (t - φ * φ1) / t ^ 3 := by
    field_simp
    linear_combination hQ
  have hRv : R = (-(2 * t ^ 2 * φ1) + t * φ + φ ^ 2 * φ1) / (t ^ 5 * φ) := by
    field_simp
    linear_combination hR
  have hP1v : P1 = (t ^ 2 * φ * φ2 - t ^ 2 * φ1 ^ 2 - t * φ * φ1 + 2 * φ ^ 2)
      / (2 * t ^ 4 * φ ^ 2) := by
    field_simp
    linear_combination hP1
  have hF1v : F1 = f1 / (2 * t) := by
    field_simp
    linear_combination hF1
  have hF2v : F2 = (t * f2 - f1) / (4 * t ^ 3) := by
    field_simp
    linear_combination hF2
  rw [hPv, hQv, hRv, hP1v, hF1v, hF2v]
  unfold warpedRadialResidual
  field_simp
  ring

/-- The tangential axis component, times `t²`, is the spherical residual. -/
theorem bridge_tangential (n φ φ1 φ2 f1 t P Q R Q1 F1 : ℝ)
    (ht : t ≠ 0) (hφ : φ ≠ 0)
    (hP : t ^ 2 * φ * P = t * φ1 - φ)
    (hQ : t ^ 3 * Q = t - φ * φ1)
    (hR : t ^ 5 * φ * R = -(2 * t ^ 2 * φ1) + t * φ + φ ^ 2 * φ1)
    (hQ1 : 2 * t ^ 5 * Q1 = -(t * (φ * φ2 + φ1 ^ 2 + 2)) + 3 * φ * φ1)
    (hF1 : 2 * t * F1 = f1) :
    t ^ 2 * (2 * F1 - 2 * F1 * Q * t ^ 2
        + t ^ 2 * (Q ^ 2 + Q * R * t ^ 2 + 2 * Q1 - R)
        + (n - 1) * (P * Q * t ^ 2 - P + Q))
      = warpedSphericalResidual n φ φ1 φ2 f1 := by
  have hPv : P = (t * φ1 - φ) / (t ^ 2 * φ) := by
    field_simp
    linear_combination hP
  have hQv : Q = (t - φ * φ1) / t ^ 3 := by
    field_simp
    linear_combination hQ
  have hRv : R = (-(2 * t ^ 2 * φ1) + t * φ + φ ^ 2 * φ1) / (t ^ 5 * φ) := by
    field_simp
    linear_combination hR
  have hQ1v : Q1 = (-(t * (φ * φ2 + φ1 ^ 2 + 2)) + 3 * φ * φ1) / (2 * t ^ 5) := by
    field_simp
    linear_combination hQ1
  have hF1v : F1 = f1 / (2 * t) := by
    field_simp
    linear_combination hF1
  rw [hPv, hQv, hRv, hQ1v, hF1v]
  unfold warpedSphericalResidual
  field_simp
  ring

end CartesianBridge
end BryantVerification
