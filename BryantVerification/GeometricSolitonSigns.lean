import BryantVerification.GeometricSolitonRegular
import BryantVerification.GeometricFirstZero
import BryantVerification.BryantProfileStrict

/-! # Increasing spheres and strict radial concavity follow from the soliton equation -/

namespace BryantVerification

open Set Filter CartesianChart
open scoped Topology

namespace RegularGeometricSoliton

variable {N : ℕ} (c : RegularGeometricSoliton N)

include c in
theorem dimension_real : 2 < (N : ℝ) := by
  have h : (3 : ℝ) ≤ N := by exact_mod_cast c.dimension
  linarith

theorem areaSlope_continuous : Continuous (radialAreaSlope c.A c.A1) :=
  continuous_iff_continuousAt.mpr fun s => (c.areaSlope_hasDerivAt s).continuousAt

/-- At a hypothetical first zero, the spherical equation forces the wrong
crossing direction: `2 s M' = N-2 > 0`. -/
theorem area_increasing (s : ℝ) (hs : 0 < s) : 0 < radialAreaSlope c.A c.A1 s := by
  apply positive_on_ray_of_deriv_pos_at_zero c.areaSlope_continuous
    (by simp [radialAreaSlope, c.A_zero]) ?_ s hs.le
  intro t ht hz _
  refine ⟨2 * c.A1 t + t * c.A2 t, c.areaSlope_hasDerivAt t, ?_⟩
  have hH : radialProfile c.A c.A1 t = 0 := by simp [radialProfile, hz]
  have hsp := c.spherical_equation ht
  have hch := c.profile_chain_identity t
  rw [hz, hH] at hsp hch
  have hn := c.dimension_real
  nlinarith

theorem scalar_residual_in_squaredRadius {s : ℝ} (hs : 0 < s) :
    familyResidual (N : ℝ) (radialArea c.A s) (radialProfile c.A c.A1 s)
      (radialProfileSlope c.A c.A1 c.A2 s)
      (deriv (radialProfileSlope c.A c.A1 c.A2) s / radialAreaSlope c.A c.A1 s) = 0 := by
  apply familyResidual_of_squaredRadiusSoliton (c.profile_metric_identity s)
    (c.profile_chain_identity s) (c.radial_equation hs) (c.spherical_equation hs)
  convert c.spherical_equation_derivative hs using 1
  unfold radialArea
  field_simp [(c.area_increasing s hs).ne']

theorem profile_pos {s : ℝ} (hs : 0 < s) : 0 < radialProfile c.A c.A1 s :=
  div_pos (sq_pos_of_pos (c.area_increasing s hs)) (c.A_pos s)

theorem profile_lt_one_of_slope_neg_before {s : ℝ} (hs : 0 < s)
    (hK : ∀ t, 0 < t → t < s → radialProfileSlope c.A c.A1 c.A2 t < 0) :
    radialProfile c.A c.A1 s < 1 := by
  have hc : ContinuousOn (radialProfile c.A c.A1) (Icc 0 s) :=
    fun t _ => (c.profile_hasDerivAt t).continuousAt.continuousWithinAt
  obtain ⟨t, ht, heq⟩ := exists_hasDerivAt_eq_slope
    (radialProfile c.A c.A1)
    (fun t => radialAreaSlope c.A c.A1 t * radialProfileSlope c.A c.A1 c.A2 t)
    hs hc (fun t _ => c.profile_hasDerivAt t)
  have hneg := mul_neg_of_pos_of_neg (c.area_increasing t ht.1) (hK t ht.1 ht.2)
  rw [c.profile_zero, sub_zero] at heq
  have hquot : (radialProfile c.A c.A1 s - 1) / s < 0 := by linarith
  have hnum := (div_lt_iff₀ hs).mp hquot
  linarith

/-- The normalized negative tip slope cannot have a first zero. -/
theorem radial_concavity_strict (s : ℝ) (hs : 0 < s) :
    radialProfileSlope c.A c.A1 c.A2 s < 0 := by
  have h0 : 0 < -radialProfileSlope c.A c.A1 c.A2 0 := by
    rw [c.profileSlope_zero, c.scale]
    exact neg_pos.mpr (normalizedTipSlope_neg c.dimension_real)
  have hpos : 0 < -radialProfileSlope c.A c.A1 c.A2 s := by
    apply positive_on_ray_of_deriv_pos_at_zero c.profileSlope_continuous.neg h0 ?_ s hs.le
    intro t ht hzero hbefore
    have hz : radialProfileSlope c.A c.A1 c.A2 t = 0 := neg_eq_zero.mp hzero
    have hHlt := c.profile_lt_one_of_slope_neg_before ht (fun u hu hut => by
      exact neg_pos.mp (hbefore u hu.le hut))
    have hH := c.profile_pos ht
    have hM := c.area_increasing t ht
    have hX : 0 < radialArea c.A t := mul_pos ht (c.A_pos t)
    have hn := c.dimension_real
    have hR := c.scalar_residual_in_squaredRadius ht
    unfold familyResidual at hR
    rw [hz] at hR
    simp only [mul_zero, zero_mul, add_zero] at hR
    field_simp [hM.ne'] at hR
    have hright : radialAreaSlope c.A c.A1 t *
        (((N : ℝ) - 2) * radialProfile c.A c.A1 t * (radialProfile c.A c.A1 t - 1)) < 0 :=
      mul_neg_of_pos_of_neg hM
        (mul_neg_of_pos_of_neg (mul_pos (by linarith) hH) (by linarith))
    have hcoef : 0 < 2 * radialArea c.A t ^ 2 * radialProfile c.A c.A1 t := by positivity
    have hderiv : deriv (radialProfileSlope c.A c.A1 c.A2) t < 0 := by
      by_contra hbad
      have hnonneg := mul_nonneg hcoef.le (le_of_not_gt hbad)
      nlinarith [hright]
    exact ⟨-deriv (radialProfileSlope c.A c.A1 c.A2) t,
      (c.profileSlope_differentiableAt ht).hasDerivAt.neg, neg_pos.mpr hderiv⟩
  linarith

theorem radial_concavity (s : ℝ) (hs : 0 < s) :
    radialProfileSlope c.A c.A1 c.A2 s ≤ 0 := (c.radial_concavity_strict s hs).le

theorem profile_lt_one {s : ℝ} (hs : 0 < s) : radialProfile c.A c.A1 s < 1 :=
  c.profile_lt_one_of_slope_neg_before hs (fun t ht _ => c.radial_concavity_strict t ht)

end RegularGeometricSoliton
end BryantVerification
