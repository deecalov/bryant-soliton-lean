import BryantVerification.RadialNormalAngularProfile
import BryantVerification.GeometricSolitonRegular

/-! # A single tangential tensor equation gives the cleared spherical residual -/

namespace BryantVerification

open CartesianChart

theorem sphericalSteadyResidual_of_axis_soliton
    {N : ℕ} {A A1 A2 B B1 B2 Fp F1 F2 : ℝ → ℝ}
    (hD : CoefficientData A A1 A2 B B1 B2)
    (hFp : ∀ s, HasDerivAt Fp (F1 s) s) (hF1 : ∀ s, HasDerivAt F1 (F2 s) s)
    {s : ℝ} (hs : 0 < s) (z a : Fin N) (haz : a ≠ z)
    (hsol : ricci (gCart A B) (ginvCart A B) (axisPt z (Real.sqrt s)) a a +
      hess (gCart A B) (ginvCart A B) (fun x => Fp (CartesianChart.sq x))
        (axisPt z (Real.sqrt s)) a a = 0) :
    sphericalSteadyResidual (N : ℝ) A F1 s = 0 := by
  have hΓ := christoffel_gCart (N := N) hD.hAd hD.hBd hD.hAne hD.hnorm
    (coeffP_rel hD) coeffQ_rel (coeffR_rel hD)
  have hx := axis_tangential hΓ (coeffP_hasDeriv hD) (coeffQ_hasDeriv hD)
    (coeffR_hasDeriv hD) hFp hF1 haz (Real.sqrt s)
  rw [hsol, Real.mul_self_sqrt hs.le] at hx
  have hd := (hD.hAd s).add ((hasDerivAt_id' (x := s)).mul (hD.hBd s))
  have hz : HasDerivAt (fun t => A t + t * B t) 0 s := by
    rw [show (fun t => A t + t * B t) = (fun _ => (1 : ℝ)) from funext hD.hnorm]
    exact hasDerivAt_const s 1
  have hn1 : A1 s + (B s + s * B1 s) = 0 := by
    simpa only [one_mul] using hd.unique hz
  have hb : B s = (1 - A s) / s := (eq_div_iff hs.ne').mpr (by linarith [hD.hnorm s])
  have hb1 : B1 s = -(A1 s + B s) / s := (eq_div_iff hs.ne').mpr (by linarith)
  have hA1 : deriv A = A1 := funext fun t => (hD.hAd t).deriv
  have hA2 : deriv (deriv A) = A2 := by rw [hA1]; exact funext fun t => (hD.hA1d t).deriv
  have hx' := congrArg (fun v : ℝ => s * A s * v) hx.symm
  simp only [mul_zero] at hx'
  convert hx' using 1
  unfold sphericalSteadyResidual radialAreaSlope coeffP coeffQ coeffR coeffQ1
  rw [hA2, hA1, hb1, hb]
  field_simp [hD.hAne s, hs.ne']
  ring

end BryantVerification
