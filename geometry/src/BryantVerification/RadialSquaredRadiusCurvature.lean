import BryantVerification.RadialSquaredRadiusRegularity
import BryantVerification.GeometricSolitonRegular
import Mathlib.Analysis.Calculus.DSlope

/-! # Curvature-profile regularity at the tip from ordinary smooth radius jets

The quotient a'(r)/r is filled in by dslope a' 0. This derives the
continuous tip curvature profile without assuming smooth s = r² jets.
-/

namespace BryantVerification

open Set Filter
open scoped Topology ContDiff

noncomputable def radiusAreaSlope (a : ℝ → ℝ) (s : ℝ) : ℝ :=
  a (Real.sqrt s) + (Real.sqrt s / 2) * deriv a (Real.sqrt s)

noncomputable def regularizedRadialProfileSlope (a : ℝ → ℝ) (s : ℝ) : ℝ :=
  (squaredRadiusCoefficient a s *
      (dslope (deriv a) 0 (Real.sqrt s) + deriv (deriv a) (Real.sqrt s) / 2) -
      deriv a (Real.sqrt s) ^ 2 / 4) / squaredRadiusCoefficient a s ^ 2

theorem squaredRadiusCoefficient_second_deriv {a : ℝ → ℝ} (ha : ContDiff ℝ ∞ a)
    {s : ℝ} (hs : 0 < s) :
    deriv (deriv (squaredRadiusCoefficient a)) s =
      (deriv (deriv a) (Real.sqrt s) * Real.sqrt s - deriv a (Real.sqrt s)) /
        (4 * Real.sqrt s ^ 3) := by
  have hroot := Real.hasDerivAt_sqrt hs.ne'
  have hA1 := (contDiff_infty_iff_deriv.mp ha).2
  have hd := ((hA1.differentiable (by simp) (Real.sqrt s)).hasDerivAt.comp s hroot).div
    ((hasDerivAt_const s (2 : ℝ)).mul hroot)
    (mul_ne_zero (by norm_num) (Real.sqrt_pos.mpr hs).ne')
  have heq : deriv (squaredRadiusCoefficient a) =ᶠ[𝓝 s]
      fun t => deriv a (Real.sqrt t) / (2 * Real.sqrt t) := by
    filter_upwards [Ioi_mem_nhds hs] with t ht
    rw [squaredRadiusCoefficient_deriv ha ht]
    ring
  rw [heq.deriv_eq]
  convert! hd.deriv using 1
  dsimp only [Pi.mul_apply, Pi.div_apply, Function.comp_def]
  field_simp [(Real.sqrt_pos.mpr hs).ne']
  ring

theorem regularizedRadialProfileSlope_eq {a : ℝ → ℝ} (ha : ContDiff ℝ ∞ a)
    (ha1 : deriv a 0 = 0) {s : ℝ} (hs : 0 < s) (hA : squaredRadiusCoefficient a s ≠ 0) :
    regularizedRadialProfileSlope a s =
      radialProfileSlope (squaredRadiusCoefficient a) (deriv (squaredRadiusCoefficient a))
        (deriv (deriv (squaredRadiusCoefficient a))) s := by
  have hr : Real.sqrt s ≠ 0 := (Real.sqrt_pos.mpr hs).ne'
  have hsq : s = Real.sqrt s ^ 2 := (Real.sq_sqrt hs.le).symm
  unfold regularizedRadialProfileSlope radialProfileSlope radialAreaSlope
  rw [squaredRadiusCoefficient_second_deriv ha hs, squaredRadiusCoefficient_deriv ha hs,
    dslope_of_ne _ hr, slope_def_field, ha1, sub_zero, sub_zero]
  change _ = _
  dsimp only [squaredRadiusCoefficient] at hA ⊢
  generalize Real.sqrt s = r at *
  rw [hsq]
  field_simp [hr, hA]
  ring

theorem radiusAreaSlope_continuous {a : ℝ → ℝ} (ha : ContDiff ℝ ∞ a) :
    Continuous (radiusAreaSlope a) := by
  have hA1 := (contDiff_infty_iff_deriv.mp ha).2.continuous
  exact (ha.continuous.comp Real.continuous_sqrt).add
    ((Real.continuous_sqrt.div_const 2).mul (hA1.comp Real.continuous_sqrt))

theorem regularizedRadialProfileSlope_continuous {a : ℝ → ℝ} (ha : ContDiff ℝ ∞ a)
    (hpos : ∀ s, 0 < squaredRadiusCoefficient a s) : Continuous (regularizedRadialProfileSlope a) := by
  have hA := ha.continuous.comp Real.continuous_sqrt
  have hA1 := (contDiff_infty_iff_deriv.mp ha).2
  have hA2 := (contDiff_infty_iff_deriv.mp hA1).2.continuous
  have hds : Continuous (dslope (deriv a) 0) := by
    apply continuous_iff_continuousAt.mpr
    intro r
    by_cases hr : r = 0
    · subst r
      exact continuousAt_dslope_same.mpr (hA1.differentiable (by simp) 0)
    · exact (continuousAt_dslope_of_ne hr).mpr hA1.continuous.continuousAt
  exact ((hA.mul ((hds.comp Real.continuous_sqrt).add ((hA2.comp Real.continuous_sqrt).div_const 2))).sub
    (((hA1.continuous.comp Real.continuous_sqrt).pow 2).div_const 4)).div
      (hA.pow 2) (fun s => pow_ne_zero 2 (hpos s).ne')

theorem regularizedRadialProfileSlope_zero {a : ℝ → ℝ} (ha0 : a 0 = 1) (ha1 : deriv a 0 = 0) :
    regularizedRadialProfileSlope a 0 = 3 / 2 * deriv (deriv a) 0 := by
  simp only [regularizedRadialProfileSlope, squaredRadiusCoefficient,
    Real.sqrt_zero, ha0, ha1, dslope_same]
  ring

end BryantVerification
