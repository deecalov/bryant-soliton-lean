import BryantVerification.RadialMatrixInverseRegularity
import BryantVerification.CoordinateGeodesicGerms

/-! # An everywhere invertible representative of a locally invertible matrix germ

Only the representative outside the neighborhood is changed. This permits use
of the algebraic curvature identities without imposing a global chart domain.
-/

namespace BryantVerification

open Filter
open scoped Topology ContDiff

variable {N : ℕ} {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

noncomputable def invertibleMatrixRepresentative
    (A : E → Matrix (Fin N) (Fin N) ℝ) (y : E) : Matrix (Fin N) (Fin N) ℝ := by
  classical
  exact if IsUnit (A y) then A y else 1

omit [NormedAddCommGroup E] [NormedSpace ℝ E] in
theorem invertibleMatrixRepresentative_isUnit
    (A : E → Matrix (Fin N) (Fin N) ℝ) (y : E) :
    IsUnit (invertibleMatrixRepresentative A y) := by
  classical
  unfold invertibleMatrixRepresentative
  split_ifs with h
  · exact h
  · exact isUnit_one

theorem matrix_isUnit_eventually
    {A : E → Matrix (Fin N) (Fin N) ℝ} {x : E}
    (hA : ∀ i j, ContDiffAt ℝ ∞ (fun y => A y i j) x) (hx : IsUnit (A x)) :
    ∀ᶠ y in 𝓝 x, IsUnit (A y) := by
  have hdet := ((Matrix.isUnit_iff_isUnit_det _).mp hx).ne_zero
  filter_upwards [(matrix_det_contDiffAt hA).continuousAt.eventually_ne hdet] with y hy
  exact (Matrix.isUnit_iff_isUnit_det _).mpr (isUnit_iff_ne_zero.mpr hy)

theorem invertibleMatrixRepresentative_germ
    {A : E → Matrix (Fin N) (Fin N) ℝ} {x : E}
    (hA : ∀ i j, ContDiffAt ℝ ∞ (fun y => A y i j) x) (hx : IsUnit (A x)) :
    invertibleMatrixRepresentative A =ᶠ[𝓝 x] A := by
  classical
  filter_upwards [matrix_isUnit_eventually hA hx] with y hy
  simp only [invertibleMatrixRepresentative, ite_eq_left hy]

theorem invertibleMatrixRepresentative_contDiffAt
    {A : E → Matrix (Fin N) (Fin N) ℝ} {x : E}
    (hA : ∀ i j, ContDiffAt ℝ ∞ (fun y => A y i j) x) (hx : IsUnit (A x)) (i j : Fin N) :
    ContDiffAt ℝ ∞ (fun y => invertibleMatrixRepresentative A y i j) x := by
  apply (hA i j).congr_of_eventuallyEq
  exact (invertibleMatrixRepresentative_germ hA hx).mono fun _ h =>
    congrArg (fun B : Matrix (Fin N) (Fin N) ℝ => B i j) h

end BryantVerification
