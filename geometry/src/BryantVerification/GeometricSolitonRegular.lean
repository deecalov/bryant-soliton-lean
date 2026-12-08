import BryantVerification.GeometricSolitonReduction

/-! # Regular geometric solitons, without the four extra R5 assumptions

Only the original Cartesian coefficient jets, the soliton tensor equation,
the regular tip, dimension and scale are supplied.  The extra regularity is
bootstrapped from the spherical component of the tensor equation.
-/

namespace BryantVerification

open Set Filter CartesianChart
open scoped Topology

structure RegularGeometricSoliton (N : ℕ) where
  A : ℝ → ℝ
  A1 : ℝ → ℝ
  A2 : ℝ → ℝ
  B : ℝ → ℝ
  B1 : ℝ → ℝ
  B2 : ℝ → ℝ
  Fp : ℝ → ℝ
  F1 : ℝ → ℝ
  F2 : ℝ → ℝ
  dimension : 3 ≤ N
  coefficients : CoefficientData A A1 A2 B B1 B2
  A_zero : A 0 = 1
  A_pos : ∀ s, 0 < A s
  potential : ∀ s, HasDerivAt Fp (F1 s) s
  potential_derivative : ∀ s, HasDerivAt F1 (F2 s) s
  soliton : ∀ (x : Fin N → ℝ) (i j : Fin N),
    ricci (gCart A B) (ginvCart A B) x i j +
      hess (gCart A B) (ginvCart A B) (fun y => Fp (sq y)) x i j = 0
  scale : 3 * A1 0 = normalizedTipSlope (N : ℝ)

namespace RegularGeometricSoliton

variable {N : ℕ} (c : RegularGeometricSoliton N)

theorem area_hasDerivAt (s : ℝ) :
    HasDerivAt (radialArea c.A) (radialAreaSlope c.A c.A1 s) s := by
  simpa only [radialArea, radialAreaSlope, one_mul] using!
    (hasDerivAt_id' (x := s)).mul (c.coefficients.hAd s)

theorem areaSlope_hasDerivAt (s : ℝ) :
    HasDerivAt (radialAreaSlope c.A c.A1) (2 * c.A1 s + s * c.A2 s) s := by
  refine ((c.coefficients.hAd s).add
    ((hasDerivAt_id' (x := s)).mul (c.coefficients.hA1d s))).congr_deriv ?_
  simp only [one_mul]
  ring

theorem norm_derivative (s : ℝ) : c.A1 s + (c.B s + s * c.B1 s) = 0 := by
  have hd := (c.coefficients.hAd s).add
    ((hasDerivAt_id' (x := s)).mul (c.coefficients.hBd s))
  have hz : HasDerivAt (fun t => c.A t + t * c.B t) 0 s := by
    have heq : (fun t => c.A t + t * c.B t) = fun _ => (1 : ℝ) :=
      funext c.coefficients.hnorm
    rw [heq]
    exact hasDerivAt_const s 1
  simpa only [one_mul] using hd.unique hz

theorem profile_hasDerivAt (s : ℝ) :
    HasDerivAt (radialProfile c.A c.A1)
      (radialAreaSlope c.A c.A1 s * radialProfileSlope c.A c.A1 c.A2 s) s := by
  have hd := ((c.areaSlope_hasDerivAt s).pow 2).div (c.coefficients.hAd s)
    (c.coefficients.hAne s)
  apply hd.congr_deriv
  simp only [Pi.pow_apply, radialProfileSlope, radialAreaSlope]
  ring

theorem profileSlope_continuous : Continuous (radialProfileSlope c.A c.A1 c.A2) := by
  have hA : Continuous c.A := continuous_iff_continuousAt.mpr fun s =>
    (c.coefficients.hAd s).continuousAt
  have hA1 : Continuous c.A1 := continuous_iff_continuousAt.mpr fun s =>
    (c.coefficients.hA1d s).continuousAt
  have hA2 := c.coefficients.hA2c
  unfold radialProfileSlope radialAreaSlope
  apply Continuous.div ?_ (hA.pow 2) (fun s => pow_ne_zero 2 (c.coefficients.hAne s))
  fun_prop

theorem profile_zero : radialProfile c.A c.A1 0 = 1 := by
  simp [radialProfile, radialAreaSlope, c.A_zero]

theorem profileSlope_zero : radialProfileSlope c.A c.A1 c.A2 0 = 3 * c.A1 0 := by
  simp [radialProfileSlope, radialAreaSlope, c.A_zero]
  ring

theorem connection : ClosedForm (gCart (N := N) c.A c.B) (ginvCart c.A c.B)
    (coeffP c.A c.A1) (coeffQ c.B c.A1) (coeffR c.A c.A1 c.B c.B1) :=
  christoffel_gCart c.coefficients.hAd c.coefficients.hBd c.coefficients.hAne
    c.coefficients.hnorm (coeffP_rel c.coefficients) coeffQ_rel (coeffR_rel c.coefficients)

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

/-- Curvature regularity follows from the tensor equation and the original jets. -/
theorem profileSlope_differentiableAt {s : ℝ} (hs : 0 < s) :
    DifferentiableAt ℝ (radialProfileSlope c.A c.A1 c.A2) s := by
  let T : ℝ → ℝ := fun t =>
    (2 * t * radialAreaSlope c.A c.A1 t * c.F1 t -
      ((N : ℝ) - 2) * (radialProfile c.A c.A1 t - 1)) / radialArea c.A t
  have hM := (c.areaSlope_hasDerivAt s).differentiableAt
  have hH := (c.profile_hasDerivAt s).differentiableAt
  have hF := (c.potential_derivative s).differentiableAt
  have hX := (c.area_hasDerivAt s).differentiableAt
  have hX0 : radialArea c.A s ≠ 0 := (mul_pos hs (c.A_pos s)).ne'
  have hT : DifferentiableAt ℝ T s := by
    dsimp only [T]
    apply DifferentiableAt.div ?_ hX hX0
    fun_prop
  apply hT.congr_of_eventuallyEq
  filter_upwards [Ioi_mem_nhds hs] with t ht
  change 0 < t at ht
  dsimp only [T]
  apply (eq_div_iff (mul_pos ht (c.A_pos t)).ne').mpr
  have heq := c.spherical_equation ht
  unfold radialArea at heq
  linear_combination -1 * heq

/-- The third coefficient derivative is a consequence, rather than input data. -/
theorem regularity {s : ℝ} (hs : 0 < s) : DifferentiableAt ℝ c.A2 s := by
  let T : ℝ → ℝ := fun t =>
    (c.A t ^ 2 * radialProfileSlope c.A c.A1 c.A2 t - 4 * c.A t * c.A1 t +
      radialAreaSlope c.A c.A1 t * c.A1 t) / (2 * t * c.A t)
  have hA := (c.coefficients.hAd s).differentiableAt
  have hA1 := (c.coefficients.hA1d s).differentiableAt
  have hM := (c.areaSlope_hasDerivAt s).differentiableAt
  have hK := c.profileSlope_differentiableAt hs
  have hden : DifferentiableAt ℝ (fun t => 2 * t * c.A t) s := by fun_prop
  have hT : DifferentiableAt ℝ T s := by
    dsimp only [T]
    apply DifferentiableAt.div ?_ hden
      (mul_ne_zero (mul_ne_zero two_ne_zero hs.ne') (c.A_pos s).ne')
    fun_prop
  apply hT.congr_of_eventuallyEq
  filter_upwards [Ioi_mem_nhds hs] with t ht
  change 0 < t at ht
  dsimp only [T]
  unfold radialProfileSlope radialAreaSlope
  field_simp [ht.ne', (c.A_pos t).ne']
  ring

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

end RegularGeometricSoliton
end BryantVerification
