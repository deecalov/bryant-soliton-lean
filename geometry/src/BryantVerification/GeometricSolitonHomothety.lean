import BryantVerification.GeometricSolitonNormalize
import BryantVerification.CartesianDilationDistance

/-! # Geometric uniqueness up to positive homothety

Both the coordinate dilation and its effect on lengths are explicit.  The
potential is composed with the same map and retains its additive constant.
-/

namespace BryantVerification

open CartesianChart
open scoped ENNReal

/-- A genuine homothety of the coordinate metrics and their path distances. -/
def CartesianSolitonHomothetic (N : ℕ) (A B Fp C D Gp : ℝ → ℝ) : Prop :=
  ∃ a : ℝ, 0 < a ∧ Function.Bijective (fun x : Fin N → ℝ => a • x) ∧
    (∀ x v w : Fin N → ℝ,
      gCLM A B (a • x) (a • v) (a • w) = a ^ 2 * gCLM C D x v w) ∧
    (∀ x y : Fin N → ℝ,
      cartPathInf A B (a • x) (a • y) = ENNReal.ofReal a * cartPathInf C D x y) ∧
    ∃ k : ℝ, ∀ x : Fin N → ℝ, Fp (sq (a • x)) = Gp (sq x) + k


end BryantVerification
