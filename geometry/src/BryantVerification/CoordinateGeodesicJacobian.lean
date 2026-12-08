import BryantVerification.CoordinateGeodesicLocal
import BryantVerification.CovarianceChristoffel

/-! # Jacobian jets and mixed-partial symmetry derived from a smooth map -/

namespace BryantVerification

open Set Filter
open scoped Topology ContDiff

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ}

noncomputable def coordinateJacobian (ψ : (Fin N → ℝ) → (Fin N → ℝ))
    (x : Fin N → ℝ) : Matrix (Fin N) (Fin N) ℝ :=
  fun i j => fderiv ℝ ψ x (Pi.single j 1) i

theorem coordinate_slice_hasDerivAt {ψ : (Fin N → ℝ) → (Fin N → ℝ)} {x : Fin N → ℝ}
    (hψ : DifferentiableAt ℝ ψ x) (m : Fin N) :
    HasDerivAt (fun t => ψ (Function.update x m t))
      (fun i => coordinateJacobian ψ x i m) (x m) := by
  have h := hψ.hasFDerivAt.comp_hasDerivAt_of_eq (x m) (hasDerivAt_update x m)
    (by simp)
  exact h

theorem coordinateJacobian_contDiffAt {ψ : (Fin N → ℝ) → (Fin N → ℝ)} {x : Fin N → ℝ}
    (hψ : ContDiffAt ℝ ∞ ψ x) (i j : Fin N) :
    ContDiffAt ℝ ∞ (fun y => coordinateJacobian ψ y i j) x := by
  have hD := hψ.fderiv_right (m := ∞) (by simp)
  exact (contDiff_apply ℝ ℝ i).contDiffAt.comp x (hD.clm_apply contDiffAt_const)

theorem pderiv_coordinateJacobian {ψ : (Fin N → ℝ) → (Fin N → ℝ)} {x : Fin N → ℝ}
    (hψ : ContDiffAt ℝ ∞ ψ x) (a c b : Fin N) :
    pderiv a (fun y => coordinateJacobian ψ y c b) x =
      fderiv ℝ (fderiv ℝ ψ) x (Pi.single a 1) (Pi.single b 1) c := by
  have hD := ((hψ.fderiv_right (m := ∞) (by simp)).differentiableAt (by simp)).hasFDerivAt
  have hd := hD.comp_hasDerivAt_of_eq (x a) (hasDerivAt_update x a) (by simp)
  have h := hd.clm_apply (hasDerivAt_const (x a) (Pi.single b (1 : ℝ)))
  have hc := (hasDerivAt_pi.mp h) c
  simpa only [pderiv, coordinateJacobian, ContinuousLinearMap.comp_apply,
    map_zero, Pi.zero_apply, add_zero, Pi.add_apply, Function.comp_def] using hc.deriv

theorem coordinateJacobian_mixed_symmetric
    {ψ : (Fin N → ℝ) → (Fin N → ℝ)} {x : Fin N → ℝ}
    (hψ : ContDiffAt ℝ ∞ ψ x) (c a b : Fin N) :
    pderiv a (fun y => coordinateJacobian ψ y c b) x =
      pderiv b (fun y => coordinateJacobian ψ y c a) x := by
  rw [pderiv_coordinateJacobian hψ, pderiv_coordinateJacobian hψ]
  have htwo : (2 : ℕ∞ω) ≤ ∞ :=
    WithTop.coe_le_coe.mpr (le_top : (2 : ℕ∞) ≤ ⊤)
  exact congrFun (hψ.isSymmSndFDerivAt (by simpa [minSmoothness] using htwo)
    (Pi.single a 1) (Pi.single b 1)) c

end BryantVerification
