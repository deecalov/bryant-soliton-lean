import BryantVerification.RadialCoordinatePermutations
import BryantVerification.CoordinateGeodesicEnergy

/-! # Axis tensor coefficients are forced by orthogonal isotropy and Gauss -/

namespace BryantVerification.GlobalRadialChart

open CartesianChart

variable {N : ℕ}

def IsOrthogonallyInvariantTensor
    (G : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ) : Prop :=
  ∀ Q : Matrix (Fin N) (Fin N) ℝ,
    (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) → ∀ x v w,
      tensorEvaluation (G (orthoMap Q x)) (orthoMap Q v) (orthoMap Q w) =
        tensorEvaluation (G x) v w

theorem IsOrthogonallyInvariantTensor.axis_offdiag
    {G : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ} (hG : IsOrthogonallyInvariantTensor G)
    (z : Fin N) (r : ℝ) {i j : Fin N} (hij : i ≠ j) : G (axisPt z r) i j = 0 := by
  by_cases hiz : i ≠ z
  · have h := hG (coordinateReflection i) (coordinateReflection_orthogonal i)
      (axisPt z r) (Pi.single i 1) (Pi.single j 1)
    rw [coordinateReflection_axis i z hiz, coordinateReflection_basis, coordinateReflection_basis] at h
    have he : -G (axisPt z r) i j = G (axisPt z r) i j := by
      simpa [tensorEvaluation, Pi.single_apply, Ne.symm hij] using h
    linarith
  · have hiz' : i = z := not_ne_iff.mp hiz
    have hjz : j ≠ z := by simpa only [← hiz'] using Ne.symm hij
    have h := hG (coordinateReflection j) (coordinateReflection_orthogonal j)
      (axisPt z r) (Pi.single i 1) (Pi.single j 1)
    rw [coordinateReflection_axis j z hjz, coordinateReflection_basis, coordinateReflection_basis] at h
    have he : -G (axisPt z r) i j = G (axisPt z r) i j := by
      simpa [tensorEvaluation, Pi.single_apply, hij] using h
    linarith

theorem IsOrthogonallyInvariantTensor.axis_angular_diagonal
    {G : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ} (hG : IsOrthogonallyInvariantTensor G)
    (z : Fin N) (r : ℝ) {i j : Fin N} (hiz : i ≠ z) (hjz : j ≠ z) :
    G (axisPt z r) i i = G (axisPt z r) j j := by
  have h := hG (coordinatePermutation (Equiv.swap i j))
    (coordinatePermutation_orthogonal (Equiv.swap i j)) (axisPt z r) (Pi.single i 1) (Pi.single i 1)
  rw [coordinateSwap_axis i j z hiz hjz, coordinatePermutation_basis] at h
  simpa [Equiv.symm_swap, tensorEvaluation, Pi.single_apply] using h.symm

theorem axis_radial_diagonal_of_gauss
    {G : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    (hgauss : ∀ x w, tensorEvaluation (G x) x w = ∑ i, x i * w i)
    (z : Fin N) {r : ℝ} (hr : r ≠ 0) : G (axisPt z r) z z = 1 := by
  have h := hgauss (axisPt z r) (Pi.single z 1)
  apply mul_right_cancel₀ hr
  simpa [tensorEvaluation, axisPt, Pi.single_apply] using h

theorem IsOrthogonallyInvariantTensor.axis_form
    {G : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ} (hG : IsOrthogonallyInvariantTensor G)
    (hgauss : ∀ x w, tensorEvaluation (G x) x w = ∑ i, x i * w i)
    (z a : Fin N) (haz : a ≠ z) {r : ℝ} (hr : r ≠ 0) (i j : Fin N) :
    G (axisPt z r) i j = if i = j then (if i = z then 1 else G (axisPt z r) a a) else 0 := by
  by_cases hij : i = j
  · subst j
    by_cases hiz : i = z
    · subst i
      simp only [ite_true]
      exact axis_radial_diagonal_of_gauss hgauss z hr
    · simp only [ite_true, hiz, ite_false]
      exact hG.axis_angular_diagonal z r hiz haz
  · simp only [hij, ite_false]
    exact hG.axis_offdiag z r hij

theorem IsOrthogonallyInvariantTensor.axis_angular_even
    {G : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ} (hG : IsOrthogonallyInvariantTensor G)
    (z a : Fin N) (haz : a ≠ z) (r : ℝ) : G (axisPt z (-r)) a a = G (axisPt z r) a a := by
  have hp : orthoMap (coordinateReflection z) (axisPt z r) = axisPt z (-r) := by
    ext i
    rw [orthoMap_coordinateReflection]
    by_cases hiz : i = z <;> simp [axisPt, hiz]
  have h := hG (coordinateReflection z) (coordinateReflection_orthogonal z)
    (axisPt z r) (Pi.single a 1) (Pi.single a 1)
  rw [hp, coordinateReflection_basis] at h
  simpa [haz, tensorEvaluation, Pi.single_apply] using h

end BryantVerification.GlobalRadialChart
