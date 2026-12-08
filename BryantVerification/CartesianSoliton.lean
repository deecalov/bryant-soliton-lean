import BryantVerification.CartesianAxis
import BryantVerification.CartesianBridge

/-!
# The soliton equation in the global Cartesian chart implies the ODE

The capstone of the Cartesian route.  If `Ric + Hess f = 0` holds at one axis
point of the rotationally symmetric metric — with the closed form of the
connection and the profile substitution supplied as hypotheses — then the two
warped residuals vanish, and with the usual substitution `ξ = φ²`, `h = (φ')²`
the second-order Bryant equation `familyResidual (N) ξ h dh ddh = 0` follows.

Unlike the polar route (`Generated/WarpedCurvature`), this is a single
dimension-generic theorem: no generated files, no per-dimension case split,
and no coordinate singularity anywhere — the chart is regular at the tip.
-/

namespace BryantVerification
namespace CartesianChart

/-- The soliton equation at an axis point forces both warped residuals. -/
theorem axis_soliton_residuals
    {N : ℕ} {g ginv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    {P P1 Q Q1 R R1 Fp F1 F2 : ℝ → ℝ}
    (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s)
    (hFp : ∀ s, HasDerivAt Fp (F1 s) s) (hF1d : ∀ s, HasDerivAt F1 (F2 s) s)
    {z a : Fin N} (haz : a ≠ z) {t φv φ1v φ2v f1v f2v : ℝ}
    (ht : t ≠ 0) (hφ : φv ≠ 0)
    (hP : t ^ 2 * φv * P (t * t) = t * φ1v - φv)
    (hQ : t ^ 3 * Q (t * t) = t - φv * φ1v)
    (hR : t ^ 5 * φv * R (t * t) = -(2 * t ^ 2 * φ1v) + t * φv + φv ^ 2 * φ1v)
    (hP1 : 2 * t ^ 4 * φv ^ 2 * P1 (t * t)
      = t ^ 2 * φv * φ2v - t ^ 2 * φ1v ^ 2 - t * φv * φ1v + 2 * φv ^ 2)
    (hQ1 : 2 * t ^ 5 * Q1 (t * t)
      = -(t * (φv * φ2v + φ1v ^ 2 + 2)) + 3 * φv * φ1v)
    (hF1 : 2 * t * F1 (t * t) = f1v)
    (hF2 : 4 * t ^ 3 * F2 (t * t) = t * f2v - f1v)
    (hsol : ∀ σ ν : Fin N, ricci g ginv (axisPt z t) σ ν
      + hess g ginv (fun y => Fp (sq y)) (axisPt z t) σ ν = 0) :
    warpedRadialResidual (N : ℝ) φv φ2v f2v = 0
      ∧ warpedSphericalResidual (N : ℝ) φv φ1v φ2v f1v = 0 := by
  constructor
  · have hres := CartesianBridge.bridge_radial (N : ℝ) φv φ1v φ2v f1v f2v t
      (P (t * t)) (Q (t * t)) (R (t * t)) (P1 (t * t)) (F1 (t * t)) (F2 (t * t))
      ht hφ hP hQ hR hP1 hF1 hF2
    have hax := axis_radial hΓ hPd hQd hRd hFp hF1d z t
    rw [hsol z z] at hax
    rw [← hres]
    linear_combination φv * hax.symm
  · have hres := CartesianBridge.bridge_tangential (N : ℝ) φv φ1v φ2v f1v t
      (P (t * t)) (Q (t * t)) (R (t * t)) (Q1 (t * t)) (F1 (t * t))
      ht hφ hP hQ hR hQ1 hF1
    have hax := axis_tangential hΓ hPd hQd hRd hFp hF1d haz t
    rw [hsol a a] at hax
    rw [← hres]
    linear_combination t ^ 2 * hax.symm

/-- **The Cartesian soliton equation implies the second-order Bryant ODE**,
in one dimension-generic statement. -/
theorem familyResidual_of_cartesianSoliton
    {N : ℕ} {g ginv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    {P P1 Q Q1 R R1 Fp F1 F2 : ℝ → ℝ}
    (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s)
    (hFp : ∀ s, HasDerivAt Fp (F1 s) s) (hF1d : ∀ s, HasDerivAt F1 (F2 s) s)
    {z a : Fin N} (haz : a ≠ z) {t φv φ1v φ2v f1v f2v : ℝ}
    (ht : t ≠ 0) (hφ : φv ≠ 0)
    (hP : t ^ 2 * φv * P (t * t) = t * φ1v - φv)
    (hQ : t ^ 3 * Q (t * t) = t - φv * φ1v)
    (hR : t ^ 5 * φv * R (t * t) = -(2 * t ^ 2 * φ1v) + t * φv + φv ^ 2 * φ1v)
    (hP1 : 2 * t ^ 4 * φv ^ 2 * P1 (t * t)
      = t ^ 2 * φv * φ2v - t ^ 2 * φ1v ^ 2 - t * φv * φ1v + 2 * φv ^ 2)
    (hQ1 : 2 * t ^ 5 * Q1 (t * t)
      = -(t * (φv * φ2v + φ1v ^ 2 + 2)) + 3 * φv * φ1v)
    (hF1 : 2 * t * F1 (t * t) = f1v)
    (hF2 : 4 * t ^ 3 * F2 (t * t) = t * f2v - f1v)
    (hsol : ∀ σ ν : Fin N, ricci g ginv (axisPt z t) σ ν
      + hess g ginv (fun y => Fp (sq y)) (axisPt z t) σ ν = 0)
    {ξ h dh ddh du : ℝ}
    (hξ : ξ = φv ^ 2) (hh : h = φ1v ^ 2)
    (hddφ : φ2v = φv * dh) (hddf : f2v = 2 * φv * φ1v * du)
    (hsphDeriv : h * f1v + ξ * dh * f1v + 2 * ξ * h * du
      = 2 * φv * φ1v * (ξ * ddh + ((N : ℝ) - 1) * dh)) :
    familyResidual (N : ℝ) ξ h dh ddh = 0 := by
  obtain ⟨hrad, hsph⟩ := axis_soliton_residuals hΓ hPd hQd hRd hFp hF1d haz
    ht hφ hP hQ hR hP1 hQ1 hF1 hF2 hsol
  exact familyResidual_of_warpedSoliton hφ hξ hh hddφ hddf hrad hsph hsphDeriv

end CartesianChart
end BryantVerification
