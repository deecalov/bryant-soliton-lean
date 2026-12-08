import BryantVerification.CoordinateDilation
import BryantVerification.CartesianCoefficients

/-! # Rescaling the radial Cartesian coefficients -/

namespace BryantVerification
namespace CartesianChart

variable {N : ℕ}

theorem sq_smul (a : ℝ) (x : Fin N → ℝ) : sq (a • x) = a ^ 2 * sq x := by
  simp only [sq, Pi.smul_apply, smul_eq_mul]
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro i _
  ring

theorem CoefficientData.rescale {A A1 A2 B B1 B2 : ℝ → ℝ}
    (h : CoefficientData A A1 A2 B B1 B2) (k : ℝ) :
    CoefficientData
      (fun s => A (k * s)) (fun s => k * A1 (k * s)) (fun s => k ^ 2 * A2 (k * s))
      (fun s => k * B (k * s)) (fun s => k ^ 2 * B1 (k * s))
      (fun s => k ^ 3 * B2 (k * s)) where
  hAd s := by
    have hd := (h.hAd (k * s)).comp s ((hasDerivAt_id' (x := s)).const_mul k)
    apply hd.congr_deriv
    ring
  hA1d s := by
    have hd := ((h.hA1d (k * s)).comp s
      ((hasDerivAt_id' (x := s)).const_mul k)).const_mul k
    apply hd.congr_deriv
    ring
  hBd s := by
    have hd := ((h.hBd (k * s)).comp s
      ((hasDerivAt_id' (x := s)).const_mul k)).const_mul k
    apply hd.congr_deriv
    ring
  hB1d s := by
    have hd := ((h.hB1d (k * s)).comp s
      ((hasDerivAt_id' (x := s)).const_mul k)).const_mul (k ^ 2)
    apply hd.congr_deriv
    ring
  hA2c := continuous_const.mul (h.hA2c.comp (continuous_const.mul continuous_id))
  hAne s := h.hAne (k * s)
  hnorm s := by
    calc
      A (k * s) + s * (k * B (k * s)) = A (k * s) + (k * s) * B (k * s) := by ring
      _ = 1 := h.hnorm (k * s)

theorem gCart_rescale (A B : ℝ → ℝ) (a : ℝ) :
    gCart (N := N) (fun s => A (a ^ 2 * s)) (fun s => a ^ 2 * B (a ^ 2 * s)) =
      fun x => gCart A B (a • x) := by
  funext x i j
  simp only [gCart, Matrix.of_apply, sq_smul, Pi.smul_apply, smul_eq_mul]
  ring

theorem ginvCart_rescale (A B : ℝ → ℝ) (a : ℝ) :
    ginvCart (N := N) (fun s => A (a ^ 2 * s)) (fun s => a ^ 2 * B (a ^ 2 * s)) =
      fun x => ginvCart A B (a • x) := by
  funext x i j
  simp only [ginvCart, Matrix.of_apply, sq_smul, Pi.smul_apply, smul_eq_mul]
  ring

theorem soliton_cartesian_rescale {A B Fp : ℝ → ℝ}
    (h : ∀ (x : Fin N → ℝ) i j,
      ricci (gCart A B) (ginvCart A B) x i j +
        hess (gCart A B) (ginvCart A B) (fun y => Fp (sq y)) x i j = 0)
    (a : ℝ) (x : Fin N → ℝ) (i j : Fin N) :
    ricci (gCart (fun s => A (a ^ 2 * s)) (fun s => a ^ 2 * B (a ^ 2 * s)))
        (ginvCart (fun s => A (a ^ 2 * s)) (fun s => a ^ 2 * B (a ^ 2 * s))) x i j +
      hess (gCart (fun s => A (a ^ 2 * s)) (fun s => a ^ 2 * B (a ^ 2 * s)))
        (ginvCart (fun s => A (a ^ 2 * s)) (fun s => a ^ 2 * B (a ^ 2 * s)))
        (fun y => Fp (a ^ 2 * sq y)) x i j = 0 := by
  simp only [gCart_rescale, ginvCart_rescale]
  simpa only [sq_smul] using soliton_dilation (gCart A B) (ginvCart A B)
    (fun y => Fp (sq y)) h a x i j

end CartesianChart
end BryantVerification
