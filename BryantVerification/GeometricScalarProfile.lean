import BryantVerification.GeometricProfileTip
import BryantVerification.BryantProfileUniqueness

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

theorem scalarFirstIntegral_tendsto_tip :
    Tendsto (fun ξ => bryantFirstIntegral (N : ℝ) ξ (c.scalarHeight ξ) (c.scalarSlope ξ))
      (𝓝[>] (0 : ℝ)) (𝓝 1) := by
  have h := c.firstIntegral_tendsto_tip.comp c.areaCoordinate.inverse_tendsto_tip
  apply h.congr'
  filter_upwards [self_mem_nhdsWithin] with ξ hξ
  simp only [Function.comp_apply, c.areaCoordinate.right_inv (le_of_lt hξ), scalarHeight, scalarSlope]

/-- The physical first-integral level follows from the equation and the
normalized geometric tip; it is not an extra scalar assumption. -/
theorem scalarFirstIntegral_one {ξ : ℝ} (hξ : 0 < ξ) :
    bryantFirstIntegral (N : ℝ) ξ (c.scalarHeight ξ) (c.scalarSlope ξ) = 1 := by
  have hn : (3 : ℝ) ≤ N := by exact_mod_cast c.dimension
  have hn2 : (N : ℝ) ≠ 2 := by linarith
  let F : ℝ → ℝ := fun η => bryantFirstIntegral (N : ℝ) η (c.scalarHeight η) (c.scalarSlope η)
  have hd : ∀ η ∈ Ioi (0 : ℝ), HasDerivAt F 0 η := fun η hη =>
    bryantFirstIntegral_hasDerivAt_zero hn2 (ne_of_gt hη) (c.scalarHeight_pos hη.le).ne'
      (c.scalarHeight_hasDerivAt hη) (c.scalarSlope_hasDerivAt hη) (c.scalar_residual hη)
  have hconst : ∀ η ∈ Ioi (0 : ℝ), F η = F ξ := by
    intro η hη
    exact isOpen_Ioi.is_const_of_deriv_eq_zero isPreconnected_Ioi
      (fun t ht => (hd t ht).differentiableAt.differentiableWithinAt)
      (fun t ht => (hd t ht).deriv) hη hξ
  have hlim : Tendsto F (𝓝[>] (0 : ℝ)) (𝓝 (F ξ)) := by
    apply tendsto_const_nhds.congr'
    filter_upwards [self_mem_nhdsWithin] with η hη
    exact (hconst η hη).symm
  exact tendsto_nhds_unique hlim c.scalarFirstIntegral_tendsto_tip

/-- The entire scalar competitor agrees with any certified profile of the
same dimension and scale. -/
theorem scalar_unique {h p : ℝ → ℝ} (hp : NormalizedBryantProfile (N : ℝ) h p) :
    (∀ ξ, 0 ≤ ξ → c.scalarHeight ξ = h ξ) ∧
      (∀ ξ, 0 < ξ → c.scalarSlope ξ = p ξ) := by
  apply hp.unique_on_Ici c.scalarHeight_continuousOn
    (fun ξ hξ => c.scalarHeight_hasDerivAt hξ)
    (fun ξ hξ => ⟨c.scalarSecond ξ, c.scalarSlope_hasDerivAt hξ, c.scalar_residual hξ⟩)
    (fun ξ hξ => ⟨c.scalarHeight_pos hξ.le, c.scalarSlope_nonpos hξ, c.scalarFirstIntegral_one hξ⟩)
    c.scalarHeight_zero

end GeometricSolitonCompetitor
end BryantVerification
