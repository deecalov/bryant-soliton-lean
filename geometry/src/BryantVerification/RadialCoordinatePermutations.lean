import BryantVerification.RadialCoordinateReflections

/-! # Concrete orthogonal coordinate permutations and angular transpositions -/

namespace BryantVerification.GlobalRadialChart

open CartesianChart

variable {N : ℕ}

def coordinatePermutation (σ : Equiv.Perm (Fin N)) : Matrix (Fin N) (Fin N) ℝ :=
  fun i j => if j = σ i then 1 else 0

theorem coordinatePermutation_orthogonal (σ : Equiv.Perm (Fin N)) (i j : Fin N) :
    ∑ c, coordinatePermutation σ c i * coordinatePermutation σ c j = if i = j then 1 else 0 := by
  rw [Finset.sum_eq_single (σ.symm i)]
  · simp [coordinatePermutation, eq_comm]
  · intro c _ hci
    have hi : i ≠ σ c := by
      intro he
      apply hci
      simpa only [σ.symm_apply_apply] using (congrArg σ.symm he).symm
    simp [coordinatePermutation, hi]
  · simp

theorem orthoMap_coordinatePermutation (σ : Equiv.Perm (Fin N)) (x : Fin N → ℝ) (i : Fin N) :
    orthoMap (coordinatePermutation σ) x i = x (σ i) := by
  simp [orthoMap, coordinatePermutation]

theorem coordinatePermutation_basis (σ : Equiv.Perm (Fin N)) (i : Fin N) :
    orthoMap (coordinatePermutation σ) (Pi.single i 1) = Pi.single (σ.symm i) 1 := by
  ext j
  rw [orthoMap_coordinatePermutation]
  simp only [Pi.single_apply, ← σ.eq_symm_apply]

theorem coordinateSwap_axis (i j z : Fin N) (hiz : i ≠ z) (hjz : j ≠ z) (r : ℝ) :
    orthoMap (coordinatePermutation (Equiv.swap i j)) (axisPt z r) = axisPt z r := by
  ext k
  rw [orthoMap_coordinatePermutation]
  have hz : Equiv.swap i j z = z := Equiv.swap_apply_of_ne_of_ne (Ne.symm hiz) (Ne.symm hjz)
  have hzs : (Equiv.swap i j).symm z = z := by
    apply (Equiv.swap i j).injective
    simpa only [Equiv.apply_symm_apply] using hz.symm
  simp only [axisPt, ← (Equiv.swap i j).eq_symm_apply, hzs]

end BryantVerification.GlobalRadialChart
