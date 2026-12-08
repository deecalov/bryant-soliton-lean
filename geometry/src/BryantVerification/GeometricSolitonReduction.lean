import BryantVerification.GeometricSolitonCompetitor

/-!
# Reverse reduction in the squared-radius coordinate

The tensor equation supplies two equations for the original coefficients.
Differentiating the spherical equation, rather than assuming its derivative,
then gives the second-order Bryant equation after the change of coordinate.
-/

namespace BryantVerification

open Set Filter CartesianChart
open scoped Topology

/-- Polynomial elimination in the original squared-radius coordinate. -/
theorem familyResidual_of_squaredRadiusSoliton
    {n s a m dm H K q f1 f2 : ℝ}
    (hmetric : m ^ 2 = a * H)
    (hchain : m + 2 * s * dm = H + s * a * K)
    (hrad : 2 * f1 + 4 * s * f2 - (n - 1) * K = 0)
    (hsph : 2 * s * m * f1 - s * a * K - (n - 2) * (H - 1) = 0)
    (hsphd : 2 * (m + s * dm) * f1 + 2 * s * m * f2
      - (n - 1) * m * K - s * a * m * q = 0) :
    familyResidual n (s * a) H K q = 0 := by
  unfold familyResidual
  linear_combination (H + s * a * K) * hsph - 2 * s * m * hsphd
    + s * m ^ 2 * hrad - s * ((n - 1) * K + 2 * s * a * q) * hmetric
    + 2 * s * m * f1 * hchain

namespace GeometricSolitonCompetitor

variable {N : ℕ} (c : GeometricSolitonCompetitor N)

theorem connection : ClosedForm (gCart (N := N) c.A c.B) (ginvCart c.A c.B)
    (coeffP c.A c.A1) (coeffQ c.B c.A1) (coeffR c.A c.A1 c.B c.B1) :=
  christoffel_gCart c.coefficients.hAd c.coefficients.hBd c.coefficients.hAne
    c.coefficients.hnorm (coeffP_rel c.coefficients) coeffQ_rel (coeffR_rel c.coefficients)

/-- The radial tensor component gives `f'' = (N-1) φ''/φ`. -/
theorem radial_equation {s : ℝ} (hs : 0 < s) :
    2 * c.F1 s + 4 * s * c.F2 s -
      ((N : ℝ) - 1) * radialProfileSlope c.A c.A1 c.A2 s = 0 := by
  let z : Fin N := ⟨0, by have := c.dimension; omega⟩
  have hx := axis_radial c.connection (coeffP_hasDeriv c.coefficients)
    (coeffQ_hasDeriv c.coefficients) (coeffR_hasDeriv c.coefficients)
    c.potential c.potential_derivative z (Real.sqrt s)
  rw [c.soliton, Real.mul_self_sqrt hs.le] at hx
  have hn := c.coefficients.hnorm s
  have hn1 := c.norm_derivative s
  have hb : c.B s = (1 - c.A s) / s := (eq_div_iff hs.ne').mpr (by linarith)
  have hb1 : c.B1 s = -(c.A1 s + c.B s) / s :=
    (eq_div_iff hs.ne').mpr (by linarith)
  convert hx.symm using 1
  unfold radialProfileSlope radialAreaSlope coeffP coeffQ coeffR coeffP1
  rw [hb1, hb]
  field_simp [c.coefficients.hAne s, hs.ne']
  ring

/-- The spherical tensor component, without a supplied scalar profile. -/
theorem spherical_equation {s : ℝ} (hs : 0 < s) :
    2 * s * radialAreaSlope c.A c.A1 s * c.F1 s -
      radialArea c.A s * radialProfileSlope c.A c.A1 c.A2 s -
      ((N : ℝ) - 2) * (radialProfile c.A c.A1 s - 1) = 0 := by
  let z : Fin N := ⟨0, by have := c.dimension; omega⟩
  let a : Fin N := ⟨1, by have := c.dimension; omega⟩
  have haz : a ≠ z := by intro h; have := congrArg Fin.val h; norm_num [a, z] at this
  have hx := axis_tangential c.connection (coeffP_hasDeriv c.coefficients)
    (coeffQ_hasDeriv c.coefficients) (coeffR_hasDeriv c.coefficients)
    c.potential c.potential_derivative haz (Real.sqrt s)
  rw [c.soliton, Real.mul_self_sqrt hs.le] at hx
  have hn := c.coefficients.hnorm s
  have hn1 := c.norm_derivative s
  have hb : c.B s = (1 - c.A s) / s := (eq_div_iff hs.ne').mpr (by linarith)
  have hb1 : c.B1 s = -(c.A1 s + c.B s) / s :=
    (eq_div_iff hs.ne').mpr (by linarith)
  have hx' := congrArg (fun v : ℝ => s * v) hx.symm
  simp only [mul_zero] at hx'
  convert hx' using 1
  unfold radialArea radialProfile radialProfileSlope radialAreaSlope
    coeffP coeffQ coeffR coeffQ1
  rw [hb1, hb]
  field_simp [c.coefficients.hAne s, hs.ne']
  ring

theorem profile_metric_identity (s : ℝ) :
    radialAreaSlope c.A c.A1 s ^ 2 = c.A s * radialProfile c.A c.A1 s := by
  unfold radialProfile
  field_simp [c.coefficients.hAne s]

theorem profile_chain_identity (s : ℝ) :
    radialAreaSlope c.A c.A1 s + 2 * s * (2 * c.A1 s + s * c.A2 s) =
      radialProfile c.A c.A1 s + radialArea c.A s * radialProfileSlope c.A c.A1 c.A2 s := by
  unfold radialArea radialProfile radialProfileSlope radialAreaSlope
  field_simp [c.coefficients.hAne s]
  ring

/-- The derivative of the spherical equation is proved from its vanishing
on an open interval.  It is not part of the competitor's input data. -/
theorem spherical_equation_derivative {s : ℝ} (hs : 0 < s) :
    2 * (radialAreaSlope c.A c.A1 s + s * (2 * c.A1 s + s * c.A2 s)) * c.F1 s +
      2 * s * radialAreaSlope c.A c.A1 s * c.F2 s -
      ((N : ℝ) - 1) * radialAreaSlope c.A c.A1 s * radialProfileSlope c.A c.A1 c.A2 s -
      radialArea c.A s * deriv (radialProfileSlope c.A c.A1 c.A2) s = 0 := by
  let S : ℝ → ℝ := fun t =>
    2 * t * radialAreaSlope c.A c.A1 t * c.F1 t -
      radialArea c.A t * radialProfileSlope c.A c.A1 c.A2 t -
      ((N : ℝ) - 2) * (radialProfile c.A c.A1 t - 1)
  have hS := ((((hasDerivAt_id' (x := s)).const_mul 2).mul (c.areaSlope_hasDerivAt s)).mul
    (c.potential_derivative s)).sub ((c.area_hasDerivAt s).mul
      (c.profileSlope_differentiableAt hs).hasDerivAt)
  have hD := hS.sub (((c.profile_hasDerivAt s).sub_const 1).const_mul ((N : ℝ) - 2))
  have hzero : HasDerivAt S 0 s := by
    apply (hasDerivAt_const s (0 : ℝ)).congr_of_eventuallyEq
    filter_upwards [Ioi_mem_nhds hs] with t ht
    exact c.spherical_equation ht
  have heq := hD.unique hzero
  dsimp only [Pi.mul_apply] at heq
  linear_combination heq

theorem scalar_residual_in_squaredRadius {s : ℝ} (hs : 0 < s) :
    familyResidual (N : ℝ) (radialArea c.A s) (radialProfile c.A c.A1 s)
      (radialProfileSlope c.A c.A1 c.A2 s)
      (deriv (radialProfileSlope c.A c.A1 c.A2) s / radialAreaSlope c.A c.A1 s) = 0 := by
  apply familyResidual_of_squaredRadiusSoliton (c.profile_metric_identity s)
    (c.profile_chain_identity s) (c.radial_equation hs) (c.spherical_equation hs)
  convert c.spherical_equation_derivative hs using 1
  unfold radialArea
  field_simp [(c.area_increasing s hs).ne']

end GeometricSolitonCompetitor
end BryantVerification
