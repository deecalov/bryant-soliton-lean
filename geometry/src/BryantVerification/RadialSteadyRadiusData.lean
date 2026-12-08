import BryantVerification.RadialProfileSignBarrier
import BryantVerification.RadialNormalAngularProfile

/-! # Scalar consequences for an extracted smooth radius profile

This intermediate package records the two tensor components after extraction.
All tip regularity of the curvature profile and its signs are conclusions.
The ordinary geometric constructor is provided separately.
-/

namespace BryantVerification

open Set Filter
open scoped Topology ContDiff

structure RadialSteadyRadiusData (n : ℝ) where
  a : ℝ → ℝ
  smooth : ContDiff ℝ ∞ a
  tip : a 0 = 1
  tip_deriv : deriv a 0 = 0
  positive : ∀ s, 0 < squaredRadiusCoefficient a s
  F : ℝ → ℝ
  potential_smooth : ∀ s, 0 < s → ContDiffAt ℝ ∞ F s
  radial : ∀ s, 0 < s → 2 * deriv F s + 4 * s * deriv (deriv F) s -
    (n - 1) * radialProfileSlope (squaredRadiusCoefficient a)
      (deriv (squaredRadiusCoefficient a)) (deriv (deriv (squaredRadiusCoefficient a))) s = 0
  spherical : ∀ s, 0 < s → sphericalSteadyResidual n (squaredRadiusCoefficient a) (deriv F) s = 0

namespace RadialSteadyRadiusData

variable {n : ℝ} (c : RadialSteadyRadiusData n)

noncomputable def A : ℝ → ℝ := squaredRadiusCoefficient c.a
noncomputable def M : ℝ → ℝ := radiusAreaSlope c.a
noncomputable def K : ℝ → ℝ := regularizedRadialProfileSlope c.a
noncomputable def H (s : ℝ) : ℝ := c.M s ^ 2 / c.A s

theorem A_smooth {s : ℝ} (hs : 0 < s) : ContDiffAt ℝ ∞ c.A s :=
  squaredRadiusCoefficient_contDiffAt c.smooth hs

theorem M_germ {s : ℝ} (hs : 0 < s) :
    c.M =ᶠ[𝓝 s] radialAreaSlope c.A (deriv c.A) := radiusAreaSlope_germ c.smooth hs

theorem K_germ {s : ℝ} (hs : 0 < s) :
    c.K =ᶠ[𝓝 s] radialProfileSlope c.A (deriv c.A) (deriv (deriv c.A)) :=
  regularizedRadialProfileSlope_germ c.smooth c.tip_deriv c.positive hs

theorem H_germ {s : ℝ} (hs : 0 < s) : c.H =ᶠ[𝓝 s] radialProfile c.A (deriv c.A) := by
  filter_upwards [c.M_germ hs] with t ht
  simp only [H, radialProfile, ht]

theorem M_continuous : Continuous c.M := radiusAreaSlope_continuous c.smooth
theorem K_continuous : Continuous c.K := regularizedRadialProfileSlope_continuous c.smooth c.positive
theorem H_continuous : Continuous c.H :=
  (c.M_continuous.pow 2).div (c.smooth.continuous.comp Real.continuous_sqrt)
    (fun s => (c.positive s).ne')

theorem M_zero : c.M 0 = 1 := by simp [M, radiusAreaSlope, c.tip]
theorem H_zero : c.H 0 = 1 := by simp [H, c.M_zero, A, squaredRadiusCoefficient, c.tip]
theorem K_zero : c.K 0 = 3 / 2 * deriv (deriv c.a) 0 :=
  regularizedRadialProfileSlope_zero c.tip c.tip_deriv

theorem M_hasDerivAt {s : ℝ} (hs : 0 < s) :
    HasDerivAt c.M (2 * deriv c.A s + s * deriv (deriv c.A) s) s :=
  (radialAreaSlope_hasDerivAt_of_contDiffAt (c.A_smooth hs)).congr_of_eventuallyEq (c.M_germ hs)

theorem K_smooth {s : ℝ} (hs : 0 < s) : ContDiffAt ℝ ∞ c.K s :=
  (radialProfileSlope_contDiffAt (c.A_smooth hs) (c.positive s).ne').congr_of_eventuallyEq (c.K_germ hs)

theorem H_hasDerivAt {s : ℝ} (hs : 0 < s) : HasDerivAt c.H (c.M s * c.K s) s := by
  have hd := (radialProfile_hasDerivAt_of_contDiffAt (c.A_smooth hs) (c.positive s).ne').congr_of_eventuallyEq
    (c.H_germ hs)
  simpa only [← (c.M_germ hs).eq_of_nhds, ← (c.K_germ hs).eq_of_nhds] using hd

theorem area_hasDerivAt {s : ℝ} (hs : 0 < s) :
    HasDerivAt (fun t => t * c.A t) (c.M s) s := by
  have hd := (hasDerivAt_id' (x := s)).mul ((c.A_smooth hs).differentiableAt (by simp)).hasDerivAt
  rw [(c.M_germ hs).eq_of_nhds]
  simpa only [one_mul, radialAreaSlope, add_comm] using! hd

theorem M_positive (hn : 2 < n) (s : ℝ) (hs : 0 ≤ s) : 0 < c.M s := by
  apply positive_on_ray_of_deriv_pos_at_zero c.M_continuous (by rw [c.M_zero]; norm_num) ?_ s hs
  intro t ht hz _
  refine ⟨2 * deriv c.A t + t * deriv (deriv c.A) t, c.M_hasDerivAt ht, ?_⟩
  have he := c.spherical t ht
  change sphericalSteadyResidual n c.A (deriv c.F) t = 0 at he
  unfold sphericalSteadyResidual at he
  rw [← (c.M_germ ht).eq_of_nhds, hz] at he
  have hf : c.A t * (2 * t * (2 * deriv c.A t + t * deriv (deriv c.A) t) - (n - 2)) = 0 := by
    nlinarith [he]
  have hc := (mul_eq_zero.mp hf).resolve_left (c.positive t).ne'
  nlinarith

theorem profile_chain {s : ℝ} (hs : 0 < s) :
    c.M s + 2 * s * (2 * deriv c.A s + s * deriv (deriv c.A) s) = c.H s + s * c.A s * c.K s := by
  rw [(c.M_germ hs).eq_of_nhds, (c.H_germ hs).eq_of_nhds, (c.K_germ hs).eq_of_nhds]
  exact radial_profile_chain_identity (c.positive s).ne'

theorem spherical_equation {s : ℝ} (hs : 0 < s) :
    2 * s * c.M s * deriv c.F s - s * c.A s * c.K s - (n - 2) * (c.H s - 1) = 0 := by
  have he : c.A s * (2 * s * c.M s * deriv c.F s - s * c.A s * c.K s - (n - 2) * (c.H s - 1)) =
      sphericalSteadyResidual n c.A (deriv c.F) s := by
    rw [(c.M_germ hs).eq_of_nhds, (c.H_germ hs).eq_of_nhds, (c.K_germ hs).eq_of_nhds]
    unfold sphericalSteadyResidual radialProfileSlope radialProfile
    have hne : c.A s ≠ 0 := (c.positive s).ne'
    field_simp [hne]
  have hc : sphericalSteadyResidual n c.A (deriv c.F) s = 0 := c.spherical s hs
  rw [hc] at he
  exact (mul_eq_zero.mp he).resolve_left (c.positive s).ne'

theorem spherical_equation_derivative {s : ℝ} (hs : 0 < s) :
    2 * (c.M s + s * (2 * deriv c.A s + s * deriv (deriv c.A) s)) * deriv c.F s +
      2 * s * c.M s * deriv (deriv c.F) s - (n - 1) * c.M s * c.K s - s * c.A s * deriv c.K s = 0 := by
  let S := fun t => 2 * t * c.M t * deriv c.F t - t * c.A t * c.K t - (n - 2) * (c.H t - 1)
  have hF := ((c.potential_smooth s hs).derivWithin (m := ∞) (by simp)).differentiableAt (by simp)
  have hD := (((((hasDerivAt_id' (x := s)).const_mul 2).mul (c.M_hasDerivAt hs)).mul
    hF.hasDerivAt).sub ((c.area_hasDerivAt hs).mul
      ((c.K_smooth hs).differentiableAt (by simp)).hasDerivAt)).sub
        (((c.H_hasDerivAt hs).sub_const 1).const_mul (n - 2))
  have hzero : HasDerivAt S 0 s := by
    apply (hasDerivAt_const s (0 : ℝ)).congr_of_eventuallyEq
    filter_upwards [Ioi_mem_nhds hs] with t ht
    exact c.spherical_equation ht
  have heq := hD.unique hzero
  dsimp only [Pi.mul_apply] at heq
  linear_combination heq

theorem scalar_residual (hn : 2 < n) {s : ℝ} (hs : 0 < s) :
    familyResidual n (s * c.A s) (c.H s) (c.K s) (deriv c.K s / c.M s) = 0 := by
  have hmetric : c.M s ^ 2 = c.A s * c.H s := by
    unfold H
    have hne : c.A s ≠ 0 := (c.positive s).ne'
    field_simp [hne]
  have hrad := c.radial s hs
  change 2 * deriv c.F s + 4 * s * deriv (deriv c.F) s -
    (n - 1) * radialProfileSlope c.A (deriv c.A) (deriv (deriv c.A)) s = 0 at hrad
  rw [← (c.K_germ hs).eq_of_nhds] at hrad
  apply familyResidual_of_squaredRadiusSoliton hmetric (c.profile_chain hs) hrad (c.spherical_equation hs)
  convert c.spherical_equation_derivative hs using 1
  field_simp [(c.M_positive hn s hs.le).ne']

theorem curvature_signs (hn : 2 < n) (hbranch : deriv (deriv c.a) 0 < 0) :
    (∀ s, 0 ≤ s → c.K s < 0) ∧ (∀ s, 0 < s → c.H s < 1) := by
  have hK0 : c.K 0 < 0 := by rw [c.K_zero]; linarith
  apply profile_slope_negative_of_scalar_equation hn c.positive (c.M_positive hn)
    c.H_continuous c.H_zero ?_ (fun _ hs => c.H_hasDerivAt hs) c.K_continuous hK0
    (fun _ hs => (c.K_smooth hs).differentiableAt (by simp)) (fun _ hs => c.scalar_residual hn hs)
  intro s hs
  exact div_pos (sq_pos_of_pos (c.M_positive hn s hs.le)) (c.positive s)

end RadialSteadyRadiusData
end BryantVerification
