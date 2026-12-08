import BryantVerification.CoordinateGeodesicJacobian

/-! # Locality of the coordinate Levi-Civita connection -/

namespace BryantVerification

open Set Filter
open scoped Topology ContDiff

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ}

theorem pdiffAt_of_differentiableAt {F : (Fin N → ℝ) → ℝ} {x : Fin N → ℝ}
    (hF : DifferentiableAt ℝ F x) (m : Fin N) : PDiffAt m F x := by
  exact (hF.hasFDerivAt.comp_hasDerivAt_of_eq (x m) (hasDerivAt_update x m) (by simp)).differentiableAt

theorem pderiv_eq_of_eventuallyEq {F H : (Fin N → ℝ) → ℝ} {x : Fin N → ℝ}
    (h : F =ᶠ[𝓝 x] H) (m : Fin N) : pderiv m F x = pderiv m H x := by
  apply Filter.EventuallyEq.deriv_eq
  have ht : Tendsto (fun t => Function.update x m t) (𝓝 (x m)) (𝓝 x) := by
    simpa only [Function.update_eq_self] using (hasDerivAt_update x m).continuousAt.tendsto
  exact h.comp_tendsto ht

theorem christoffel_eq_of_metric_germ
    {g h gi hi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ} {x : Fin N → ℝ}
    (hmetric : g =ᶠ[𝓝 x] h) (hinverse : gi x = hi x) (ρ i j : Fin N) :
    christoffel g gi x ρ i j = christoffel h hi x ρ i j := by
  have hp : ∀ a b m, pderiv m (fun y => g y a b) x = pderiv m (fun y => h y a b) x := by
    intro a b m
    apply pderiv_eq_of_eventuallyEq _ m
    exact hmetric.mono (fun _ he => congrArg (fun A : Matrix (Fin N) (Fin N) ℝ => A a b) he)
  simp only [christoffel, hinverse, hp]

end BryantVerification
