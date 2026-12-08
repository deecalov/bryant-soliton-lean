import BryantVerification.CartesianGlobal

/-! # Concrete orthogonal coordinate reflections fixing a radial axis -/

namespace BryantVerification.GlobalRadialChart

open CartesianChart

variable {N : ℕ}

def coordinateReflection (k : Fin N) : Matrix (Fin N) (Fin N) ℝ :=
  fun i j => if i = j then (if i = k then -1 else 1) else 0

theorem coordinateReflection_orthogonal (k : Fin N) (i j : Fin N) :
    ∑ c, coordinateReflection k c i * coordinateReflection k c j = if i = j then 1 else 0 := by
  by_cases hij : i = j
  · subst j
    by_cases hik : i = k <;> simp [coordinateReflection, mul_ite, hik]
  · simp [coordinateReflection, mul_ite, hij, Ne.symm hij]

theorem orthoMap_coordinateReflection (k : Fin N) (x : Fin N → ℝ) (i : Fin N) :
    orthoMap (coordinateReflection k) x i = if i = k then -x i else x i := by
  by_cases hik : i = k <;> simp [orthoMap, coordinateReflection, hik]

theorem coordinateReflection_basis (k i : Fin N) :
    orthoMap (coordinateReflection k) (Pi.single i 1) =
      if i = k then -Pi.single i 1 else Pi.single i 1 := by
  ext j
  rw [orthoMap_coordinateReflection]
  by_cases hik : i = k
  · subst i
    by_cases hjk : j = k <;> simp [hjk]
  · by_cases hjk : j = k
    · subst j
      simp [hik, Ne.symm hik]
    · simp [Pi.single_apply, hik, hjk]

theorem coordinateReflection_axis (k z : Fin N) (hkz : k ≠ z) (r : ℝ) :
    orthoMap (coordinateReflection k) (axisPt z r) = axisPt z r := by
  ext i
  rw [orthoMap_coordinateReflection]
  by_cases hik : i = k
  · subst i
    simp [axisPt, hkz]
  · simp only [hik, ite_false]

end BryantVerification.GlobalRadialChart
