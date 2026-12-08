import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Data.Real.Basic

/-! # The angular rank obstruction is geometric

`A` is the infinitesimal rotation action on the initial tangent vector,
`B` is the action on its normal image, and `L` is the normal differential.
The equivariance identity is `L ∘ A = B`.  If the two orbits have the same
dimension, no angular vector can disappear under the normal differential.
-/

namespace BryantVerification
namespace GlobalRadialChart

open LinearMap Module

variable {V E F : Type*} [AddCommGroup V] [Module ℝ V] [FiniteDimensional ℝ V]
  [AddCommGroup E] [Module ℝ E] [AddCommGroup F] [Module ℝ F]

theorem rotation_kernels_eq (A : V →ₗ[ℝ] E) (B : V →ₗ[ℝ] F) (L : E →ₗ[ℝ] F)
    (heq : L.comp A = B) (hrank : finrank ℝ A.range = finrank ℝ B.range) :
    A.ker = B.ker := by
  have hle : A.ker ≤ B.ker := by
    intro z hz
    change B z = 0
    rw [← heq, LinearMap.comp_apply]
    simp only [LinearMap.mem_ker.mp hz, map_zero]
  apply Submodule.eq_of_le_of_finrank_eq hle
  have ha := A.finrank_range_add_finrank_ker
  have hb := B.finrank_range_add_finrank_ker
  omega

/-- Gauss orthogonality puts a kernel vector in the angular orbit tangent
space.  Equal orbit ranks then show that the whole differential is injective.
No injectivity of the normal map itself is assumed. -/
theorem normal_differential_injective
    (A : V →ₗ[ℝ] E) (B : V →ₗ[ℝ] F) (L : E →ₗ[ℝ] F)
    (heq : L.comp A = B) (hrank : finrank ℝ A.range = finrank ℝ B.range)
    (hgauss : ∀ w, L w = 0 → w ∈ A.range) : Function.Injective L := by
  apply LinearMap.ker_eq_bot.mp
  apply LinearMap.ker_eq_bot'.mpr
  intro w hw
  have hzero : L w = 0 := hw
  obtain ⟨z, hz⟩ := hgauss w hzero
  have hzB : z ∈ B.ker := by
    change B z = 0
    rw [← heq, LinearMap.comp_apply, hz, hzero]
  have hzA : A z = 0 := by
    exact LinearMap.mem_ker.mp ((rotation_kernels_eq A B L heq hrank).symm ▸ hzB)
  exact hz.symm.trans hzA

end GlobalRadialChart
end BryantVerification
