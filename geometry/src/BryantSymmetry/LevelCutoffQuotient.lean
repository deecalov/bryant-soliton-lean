import Mathlib.Analysis.SpecialFunctions.SmoothTransition
import Mathlib.Geometry.Manifold.Algebra.LieGroup
import Mathlib.Geometry.Manifold.Algebra.Structures
import Mathlib.Geometry.Manifold.ContMDiff.NormedSpace

/-!
A globally smooth quotient on a band of levels.

If `N ≥ 0` is smooth and positive on `{a ≤ F ≤ b}`, then for every smooth `q` there is a
globally smooth `Θ` with `Θ N = q` on the smaller band `{a' ≤ F ≤ b'}`, `a < a' ≤ b' < b`.
It is `η(F) q / (N + 1 - η(F))` for a smooth bump `η` which is `1` on `[a', b']` and `0`
outside `(a, b)`.
-/

noncomputable section
open Manifold Set Filter
open scoped Manifold Topology ContDiff

namespace BryantVerification.LevelGeometry

/-- A smooth bump on the line: `1` on `[a', b']`, `0` outside `(a, b)`. -/
def bandBump (a a' b' b : ℝ) (t : ℝ) : ℝ :=
  Real.smoothTransition ((t - a) / (a' - a)) * Real.smoothTransition ((b - t) / (b - b'))

theorem bandBump_contDiff (a a' b' b : ℝ) : ContDiff ℝ ∞ (bandBump a a' b' b) := by
  unfold bandBump
  exact (Real.smoothTransition.contDiff.comp
      ((contDiff_id.sub contDiff_const).div_const _)).mul
    (Real.smoothTransition.contDiff.comp ((contDiff_const.sub contDiff_id).div_const _))

theorem bandBump_nonneg (a a' b' b t : ℝ) : 0 ≤ bandBump a a' b' b t :=
  mul_nonneg (Real.smoothTransition.nonneg _) (Real.smoothTransition.nonneg _)

theorem bandBump_le_one (a a' b' b t : ℝ) : bandBump a a' b' b t ≤ 1 := by
  unfold bandBump
  calc _ ≤ 1 * 1 := mul_le_mul (Real.smoothTransition.le_one _) (Real.smoothTransition.le_one _)
        (Real.smoothTransition.nonneg _) zero_le_one
    _ = 1 := one_mul 1

theorem bandBump_eq_one {a a' b' b t : ℝ} (haa : a < a') (hbb : b' < b) (h1 : a' ≤ t)
    (h2 : t ≤ b') : bandBump a a' b' b t = 1 := by
  unfold bandBump
  rw [Real.smoothTransition.one_of_one_le, Real.smoothTransition.one_of_one_le, one_mul]
  · rw [le_div_iff₀ (sub_pos.mpr hbb)]
    linarith
  · rw [le_div_iff₀ (sub_pos.mpr haa)]
    linarith

theorem bandBump_pos_imp {a a' b' b t : ℝ} (haa : a < a') (hbb : b' < b)
    (h : bandBump a a' b' b t ≠ 0) : a < t ∧ t < b := by
  unfold bandBump at h
  have h1 := left_ne_zero_of_mul h
  have h2 := right_ne_zero_of_mul h
  constructor
  · by_contra hle
    apply h1
    apply Real.smoothTransition.zero_of_nonpos
    exact div_nonpos_of_nonpos_of_nonneg (by linarith) (sub_pos.mpr haa).le
  · by_contra hle
    apply h2
    apply Real.smoothTransition.zero_of_nonpos
    exact div_nonpos_of_nonpos_of_nonneg (by linarith) (sub_pos.mpr hbb).le

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M]

/-- A globally smooth function `Θ` with `Θ N = q` on the band `{a' ≤ F ≤ b'}`. -/
theorem exists_smooth_quotient_on_band
    {F N q : M → ℝ} (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F) (hN : ContMDiff I 𝓘(ℝ, ℝ) ∞ N)
    (hq : ContMDiff I 𝓘(ℝ, ℝ) ∞ q) {a a' b' b : ℝ} (haa : a < a') (hbb : b' < b)
    (hN0 : ∀ x, 0 ≤ N x) (hNpos : ∀ x, a ≤ F x → F x ≤ b → 0 < N x) :
    ∃ Θ : M → ℝ, ContMDiff I 𝓘(ℝ, ℝ) ∞ Θ ∧ ∀ x, a' ≤ F x → F x ≤ b' → Θ x * N x = q x := by
  let η : M → ℝ := fun x => bandBump a a' b' b (F x)
  have hη : ContMDiff I 𝓘(ℝ, ℝ) ∞ η := (bandBump_contDiff a a' b' b).comp_contMDiff hF
  let D : M → ℝ := fun x => N x + (1 - η x)
  have hD : ContMDiff I 𝓘(ℝ, ℝ) ∞ D := hN.add (contMDiff_const.sub hη)
  have hDpos : ∀ x, 0 < D x := by
    intro x
    by_cases hz : η x = 0
    · have : D x = N x + 1 := by change N x + (1 - η x) = _; rw [hz, sub_zero]
      rw [this]
      linarith [hN0 x]
    · obtain ⟨h1, h2⟩ := bandBump_pos_imp haa hbb hz
      have hNx := hNpos x h1.le h2.le
      have hle : η x ≤ 1 := bandBump_le_one a a' b' b (F x)
      change 0 < N x + (1 - η x)
      linarith
  refine ⟨fun x => η x * q x / D x, (hη.mul hq).div₀ hD (fun x => (hDpos x).ne'), ?_⟩
  intro x h1 h2
  have hone : η x = 1 := bandBump_eq_one haa hbb h1 h2
  have hDN : D x = N x := by change N x + (1 - η x) = _; rw [hone, sub_self, add_zero]
  have hNx : N x ≠ 0 := by
    rw [← hDN]
    exact (hDpos x).ne'
  have hval : η x * q x / D x * N x = q x := by
    rw [hone, one_mul, hDN, div_mul_cancel₀ _ hNx]
  exact hval

end BryantVerification.LevelGeometry
