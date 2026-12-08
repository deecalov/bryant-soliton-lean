import BryantVerification.GeometricSolitonReduction

/-!
# The scalar competitor is derived from the geometric one

Every input to `NormalizedBryantProfile.unique_on_Ici` is proved here.  In
particular, neither the scalar equation nor the unit first integral occurs
as a field of `GeometricSolitonCompetitor`.
-/

namespace BryantVerification

open Set Filter CartesianChart
open scoped Topology

namespace GeometricSolitonCompetitor

variable {N : ℕ} (c : GeometricSolitonCompetitor N)

noncomputable def scalarHeight (ξ : ℝ) : ℝ :=
  radialProfile c.A c.A1 (areaInverse (radialArea c.A) ξ)

noncomputable def scalarSlope (ξ : ℝ) : ℝ :=
  radialProfileSlope c.A c.A1 c.A2 (areaInverse (radialArea c.A) ξ)

noncomputable def scalarSecond (ξ : ℝ) : ℝ :=
  deriv (radialProfileSlope c.A c.A1 c.A2) (areaInverse (radialArea c.A) ξ) /
    radialAreaSlope c.A c.A1 (areaInverse (radialArea c.A) ξ)

theorem scalarHeight_area {s : ℝ} (hs : 0 ≤ s) :
    c.scalarHeight (radialArea c.A s) = radialProfile c.A c.A1 s := by
  simp only [scalarHeight, c.areaCoordinate.left_inv hs]

theorem scalarSlope_area {s : ℝ} (hs : 0 ≤ s) :
    c.scalarSlope (radialArea c.A s) = radialProfileSlope c.A c.A1 c.A2 s := by
  simp only [scalarSlope, c.areaCoordinate.left_inv hs]

theorem scalarHeight_zero : c.scalarHeight 0 = 1 := by
  simp only [scalarHeight, c.areaCoordinate.inverse_zero, c.profile_zero]

theorem scalarHeight_continuousOn : ContinuousOn c.scalarHeight (Ici 0) := by
  intro ξ hξ
  exact (c.profile_hasDerivAt _).continuousAt.comp_continuousWithinAt
    (c.areaCoordinate.inverse_continuousOn ξ hξ)

theorem scalarHeight_pos {ξ : ℝ} (hξ : 0 ≤ ξ) : 0 < c.scalarHeight ξ := by
  unfold scalarHeight radialProfile
  exact div_pos (sq_pos_of_pos (c.areaCoordinate.slope_pos _
    (c.areaCoordinate.inverse_nonneg hξ))) (c.A_pos _)

theorem scalarSlope_nonpos {ξ : ℝ} (hξ : 0 < ξ) : c.scalarSlope ξ ≤ 0 :=
  c.radial_concavity _ (c.areaCoordinate.inverse_pos hξ)

theorem scalarHeight_hasDerivAt {ξ : ℝ} (hξ : 0 < ξ) :
    HasDerivAt c.scalarHeight (c.scalarSlope ξ) ξ := by
  have hd := (c.profile_hasDerivAt (areaInverse (radialArea c.A) ξ)).comp ξ
    (c.areaCoordinate.inverse_hasDerivAt hξ)
  apply hd.congr_deriv
  dsimp only [scalarSlope]
  field_simp [(c.areaCoordinate.slope_pos _ (c.areaCoordinate.inverse_nonneg hξ.le)).ne']

theorem scalarSlope_hasDerivAt {ξ : ℝ} (hξ : 0 < ξ) :
    HasDerivAt c.scalarSlope (c.scalarSecond ξ) ξ := by
  have hd := (c.profileSlope_differentiableAt (c.areaCoordinate.inverse_pos hξ)).hasDerivAt.comp ξ
    (c.areaCoordinate.inverse_hasDerivAt hξ)
  simpa only [scalarSlope, scalarSecond, div_eq_mul_inv] using! hd

theorem scalar_residual {ξ : ℝ} (hξ : 0 < ξ) :
    familyResidual (N : ℝ) ξ (c.scalarHeight ξ) (c.scalarSlope ξ) (c.scalarSecond ξ) = 0 := by
  have h := c.scalar_residual_in_squaredRadius (c.areaCoordinate.inverse_pos hξ)
  rwa [c.areaCoordinate.right_inv hξ.le] at h

end GeometricSolitonCompetitor
end BryantVerification
