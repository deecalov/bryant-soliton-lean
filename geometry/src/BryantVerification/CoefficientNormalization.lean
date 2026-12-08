import BryantVerification.CartesianCoefficients

namespace BryantVerification.CartesianChart

lemma coefficientData_norm_deriv {A A1 A2 B B1 B2 : ℝ → ℝ}
    (hD : CoefficientData A A1 A2 B B1 B2) (s : ℝ) :
    A1 s + (B s + s * B1 s) = 0 := by
  have h1 : HasDerivAt (fun x => A x + x * B x) (A1 s + (1 * B s + s * B1 s)) s :=
    (hD.hAd s).add ((hasDerivAt_id' (x := s)).mul (hD.hBd s))
  have h2 : HasDerivAt (fun x : ℝ => A x + x * B x) 0 s := by
    have hcst : (fun x : ℝ => A x + x * B x) = fun _ => (1 : ℝ) := funext hD.hnorm
    rw [hcst]
    exact hasDerivAt_const s 1
  have h3 := h1.unique h2
  linear_combination h3

end BryantVerification.CartesianChart
