import BryantVerification.RadialRotationAlgebra
import Mathlib.Analysis.Normed.Algebra.MatrixExponential
import Mathlib.Analysis.SpecialFunctions.Exponential

/-! # Actual orthogonal rotation parameters and their infinitesimal action -/

namespace BryantVerification.GlobalRadialChart

open Matrix CartesianChart
open scoped Topology ContDiff Matrix.Norms.Operator

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ}

noncomputable def skewMatrixLinear : Matrix (Fin N) (Fin N) ℝ →ₗ[ℝ] Matrix (Fin N) (Fin N) ℝ where
  toFun K := K - K.transpose
  map_add' K L := by ext i j; simp; ring
  map_smul' a K := by ext i j; simp; ring

noncomputable def rotationExponential (K : Matrix (Fin N) (Fin N) ℝ) : Matrix (Fin N) (Fin N) ℝ :=
  NormedSpace.exp (K - K.transpose)

theorem rotationExponential_orthogonal (K : Matrix (Fin N) (Fin N) ℝ) :
    ∀ i j, ∑ c, rotationExponential K c i * rotationExponential K c j = if i = j then 1 else 0 := by
  let S := K - K.transpose
  have hS : S.transpose = -S := by ext i j; simp [S]
  have hQ : (rotationExponential K).transpose * rotationExponential K = 1 := by
    change (NormedSpace.exp S).transpose * NormedSpace.exp S = 1
    rw [← Matrix.exp_transpose, hS,
      ← Matrix.exp_add_of_commute (-S) S (Commute.refl S).neg_left,
      neg_add_cancel, NormedSpace.exp_zero]
  intro i j
  exact congrArg (fun B : Matrix (Fin N) (Fin N) ℝ => B i j) hQ

theorem rotationExponential_zero : rotationExponential (0 : Matrix (Fin N) (Fin N) ℝ) = 1 := by
  simp only [rotationExponential, transpose_zero, sub_zero, NormedSpace.exp_zero]

theorem rotationExponential_hasFDerivAt :
    HasFDerivAt (rotationExponential (N := N))
      (skewMatrixLinear (N := N)).toContinuousLinearMap 0 := by
  let S := (skewMatrixLinear (N := N)).toContinuousLinearMap
  have he : HasFDerivAt NormedSpace.exp
      (1 : Matrix (Fin N) (Fin N) ℝ →L[ℝ] Matrix (Fin N) (Fin N) ℝ) (S 0) := by
    simpa only [map_zero] using
      (hasFDerivAt_exp_zero (𝕂 := ℝ) (𝔸 := Matrix (Fin N) (Fin N) ℝ))
  have h := he.comp 0 S.hasFDerivAt
  simpa only [ContinuousLinearMap.one_def, ContinuousLinearMap.id_comp] using! h

theorem rotationExponential_vector_zero (x : Fin N → ℝ) :
    orthoMap (rotationExponential (0 : Matrix (Fin N) (Fin N) ℝ)) x = x := by
  rw [rotationExponential_zero]
  change (1 : Matrix (Fin N) (Fin N) ℝ) *ᵥ x = x
  exact Matrix.one_mulVec x

theorem rotationExponential_vector_hasFDerivAt (x : Fin N → ℝ) :
    HasFDerivAt (fun K : Matrix (Fin N) (Fin N) ℝ => orthoMap (rotationExponential K) x)
      (rotationTangent x).toContinuousLinearMap 0 := by
  let L : Matrix (Fin N) (Fin N) ℝ →L[ℝ] (Fin N → ℝ) :=
    ((Matrix.mulVecBilin ℝ ℝ).flip x).toContinuousLinearMap
  have h := L.hasFDerivAt.comp 0 rotationExponential_hasFDerivAt
  convert! h using 1

end BryantVerification.GlobalRadialChart
