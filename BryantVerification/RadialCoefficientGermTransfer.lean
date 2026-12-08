import BryantVerification.RadialSphericalLocalEquation

/-! # Scalar coefficient germs preserve actual Cartesian curvature tensors -/

namespace BryantVerification

open Set Filter CartesianChart
open scoped Topology

variable {N : ℕ} {A B C D : ℝ → ℝ} {x : Fin N → ℝ}

theorem gCart_coefficient_germ (hCA : C =ᶠ[𝓝 (CartesianChart.sq x)] A)
    (hDB : D =ᶠ[𝓝 (CartesianChart.sq x)] B) : gCart C D =ᶠ[𝓝 x] gCart A B := by
  have hsqt := (hasFDerivAt_sq' x).continuousAt.tendsto
  filter_upwards [hCA.comp_tendsto hsqt, hDB.comp_tendsto hsqt] with y hyC hyD
  dsimp only [Function.comp_def] at hyC hyD
  ext i j
  simp only [gCart, Matrix.of_apply, hyC, hyD]

theorem ginvCart_coefficient_germ (hCA : C =ᶠ[𝓝 (CartesianChart.sq x)] A)
    (hDB : D =ᶠ[𝓝 (CartesianChart.sq x)] B)
    (hpos : ∀ s, 0 < C s) (hnorm : ∀ s, C s + s * D s = 1) :
    ginvCart C D =ᶠ[𝓝 x] fun y => (gCart A B y)⁻¹ := by
  filter_upwards [gCart_coefficient_germ hCA hDB] with y hy
  rw [← gCart_inverse_eq y (hpos _).ne' (hnorm _), hy]

end BryantVerification
