import BryantVerification.CoordinateGeodesicLocal

/-! # Local smoothness of the actual inverse metric matrix -/

namespace BryantVerification

open scoped ContDiff

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  {n : Type*} [Fintype n] [DecidableEq n]
  {A : E → Matrix n n ℝ} {x : E}

theorem matrix_det_contDiffAt
    (hA : ∀ i j, ContDiffAt ℝ ∞ (fun y => A y i j) x) :
    ContDiffAt ℝ ∞ (fun y => (A y).det) x := by
  simp only [Matrix.det_apply']
  apply ContDiffAt.sum
  intro σ _
  exact contDiffAt_const.mul (contDiffAt_prod fun i _ => hA (σ i) i)

theorem matrix_adjugate_contDiffAt
    (hA : ∀ i j, ContDiffAt ℝ ∞ (fun y => A y i j) x) (i j : n) :
    ContDiffAt ℝ ∞ (fun y => (A y).adjugate i j) x := by
  simp only [Matrix.adjugate_apply]
  apply matrix_det_contDiffAt
  intro k l
  by_cases h : k = j
  · subst k
    simpa only [Matrix.updateRow_self] using
      (contDiffAt_const : ContDiffAt ℝ ∞ (fun _ : E => (Pi.single i 1 : n → ℝ) l) x)
  · simpa only [Matrix.updateRow_ne h] using hA k l

theorem matrix_inverse_contDiffAt
    (hA : ∀ i j, ContDiffAt ℝ ∞ (fun y => A y i j) x)
    (hdet : (A x).det ≠ 0) (i j : n) :
    ContDiffAt ℝ ∞ (fun y => (A y)⁻¹ i j) x := by
  simp only [Matrix.inv_def, Ring.inverse_eq_inv, Matrix.smul_apply, smul_eq_mul]
  exact ((matrix_det_contDiffAt hA).inv hdet).mul (matrix_adjugate_contDiffAt hA i j)

end BryantVerification
