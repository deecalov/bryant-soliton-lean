import BryantEternalFlow
import Mathlib.Analysis.SpecialFunctions.Sqrt

/-! The warping radius and its derivatives are derived from the extracted profile. -/
noncomputable section
open Set Filter
open scoped Topology ContDiff

namespace BryantVerification.Kappa

set_option backward.isDefEq.respectTransparency false

attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {n : ℝ} (c : RadialSteadyRadiusData n)

def warping (r : ℝ) : ℝ := r * Real.sqrt (c.a r)

theorem warping_smooth (ha : ∀ r, 0 < c.a r) : ContDiff ℝ ∞ (warping c) :=
  contDiff_id.mul (c.smooth.sqrt (fun r => (ha r).ne'))

theorem warping_zero : warping c 0 = 0 := by simp [warping]

theorem warping_positive (ha : ∀ r, 0 < c.a r) {r : ℝ} (hr : 0 < r) :
    0 < warping c r := mul_pos hr (Real.sqrt_pos.mpr (ha r))

theorem warping_hasDerivAt (ha : ∀ r, 0 < c.a r) (r : ℝ) :
    HasDerivAt (warping c)
      (Real.sqrt (c.a r) + r * (deriv c.a r / (2 * Real.sqrt (c.a r)))) r := by
  have hd := (c.smooth.differentiable (by simp) r).hasDerivAt
  have hsqrt := hd.sqrt (ha r).ne'
  simpa only [one_mul, id_eq, warping] using! (hasDerivAt_id' (x := r)).mul hsqrt

theorem warping_deriv (ha : ∀ r, 0 < c.a r) {r : ℝ} (hr : 0 ≤ r) :
    deriv (warping c) r = c.M (r ^ 2) / Real.sqrt (c.a r) := by
  rw [(warping_hasDerivAt c ha r).deriv]
  simp only [RadialSteadyRadiusData.M, radiusAreaSlope, Real.sqrt_sq hr]
  have hq := Real.sq_sqrt (ha r).le
  have hne := (Real.sqrt_pos.mpr (ha r)).ne'
  field_simp
  nlinarith

theorem warping_deriv_sq (ha : ∀ r, 0 < c.a r) {r : ℝ} (hr : 0 ≤ r) :
    deriv (warping c) r ^ 2 = c.H (r ^ 2) := by
  rw [warping_deriv c ha hr]
  simp only [div_pow, Real.sq_sqrt (ha r).le, RadialSteadyRadiusData.H,
    RadialSteadyRadiusData.A, squaredRadiusCoefficient, Real.sqrt_sq hr]

theorem warping_deriv_zero (ha : ∀ r, 0 < c.a r) : deriv (warping c) 0 = 1 := by
  rw [warping_deriv c ha le_rfl]
  simp [c.M_zero, c.tip]

theorem warping_deriv_hasDerivAt (ha : ∀ r, 0 < c.a r) {r : ℝ} (hr : 0 < r) :
    HasDerivAt (deriv (warping c)) (warping c r * c.K (r ^ 2)) r := by
  have hb := (c.smooth.differentiable (by simp) r).hasDerivAt
  have hb' := ((contDiff_infty_iff_deriv.mp c.smooth).2.differentiable (by simp) r).hasDerivAt
  have hsqrt := hb.sqrt (ha r).ne'
  have hden := (hasDerivAt_const r (2 : ℝ)).mul hsqrt
  have hq := hb'.div hden (mul_ne_zero (by norm_num) (Real.sqrt_pos.mpr (ha r)).ne')
  have hd := hsqrt.add ((hasDerivAt_id r).mul hq)
  have heq : deriv (warping c) = fun s =>
      Real.sqrt (c.a s) + s * (deriv c.a s / (2 * Real.sqrt (c.a s))) :=
    funext fun s => (warping_hasDerivAt c ha s).deriv
  rw [heq]
  convert! hd using 1
  simp only [RadialSteadyRadiusData.K, regularizedRadialProfileSlope,
    squaredRadiusCoefficient, Real.sqrt_sq hr.le, dslope_of_ne _ hr.ne',
    slope_def_field, c.tip_deriv, sub_zero, warping]
  dsimp only [Pi.add_apply, Pi.mul_apply, Pi.div_apply, id_eq]
  have hq2 := Real.sq_sqrt (ha r).le
  have hne := (Real.sqrt_pos.mpr (ha r)).ne'
  generalize Real.sqrt (c.a r) = q at *
  rw [← hq2]
  field_simp [hne]
  ring

theorem warping_concave_slope
    (ha : ∀ r, 0 < c.a r) (hn : 2 < n) (hbranch : deriv (deriv c.a) 0 < 0)
    {r : ℝ} (hr : 0 < r) :
    deriv (deriv (warping c)) r < 0 ∧
      0 < deriv (warping c) r ∧ deriv (warping c) r < 1 := by
  have hsign := c.curvature_signs hn hbranch
  have hM := c.M_positive hn (r ^ 2) (sq_nonneg r)
  have hdpos : 0 < deriv (warping c) r := by
    rw [warping_deriv c ha hr.le]
    exact div_pos hM (Real.sqrt_pos.mpr (ha r))
  have hsq : deriv (warping c) r ^ 2 < 1 := by
    rw [warping_deriv_sq c ha hr.le]
    exact hsign.2 _ (sq_pos_of_pos hr)
  refine ⟨?_, hdpos, by nlinarith⟩
  rw [(warping_deriv_hasDerivAt c ha hr).deriv]
  exact mul_neg_of_pos_of_neg (warping_positive c ha hr) (hsign.1 _ (sq_nonneg r))

end BryantVerification.Kappa
