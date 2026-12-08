import BryantVerification.RadialAngularNoncollapse
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Analysis.Calculus.ContDiff.Deriv

/-! # Squared-radius coefficient regularity needed by the no-collapse barrier

No differentiability of `a(sqrt s)` at zero is assumed. The combination
`A+s A'` is nevertheless continuous at the tip, directly from smoothness in
the ordinary radius.
-/

namespace BryantVerification

open Set
open scoped Topology ContDiff

noncomputable def squaredRadiusCoefficient (a : ℝ → ℝ) (s : ℝ) : ℝ := a (Real.sqrt s)

theorem squaredRadiusCoefficient_contDiffAt {a : ℝ → ℝ} (ha : ContDiff ℝ ∞ a)
    {s : ℝ} (hs : 0 < s) : ContDiffAt ℝ ∞ (squaredRadiusCoefficient a) s :=
  ha.contDiffAt.comp s (Real.contDiffAt_sqrt hs.ne')

theorem squaredRadiusCoefficient_deriv {a : ℝ → ℝ} (ha : ContDiff ℝ ∞ a)
    {s : ℝ} (hs : 0 < s) :
    deriv (squaredRadiusCoefficient a) s = deriv a (Real.sqrt s) * (1 / (2 * Real.sqrt s)) :=
  ((ha.differentiable (by simp) (Real.sqrt s)).hasDerivAt.comp s (Real.hasDerivAt_sqrt hs.ne')).deriv

theorem squaredRadiusCoefficient_areaSlope {a : ℝ → ℝ} (ha : ContDiff ℝ ∞ a)
    {s : ℝ} (hs : 0 ≤ s) :
    radialAreaSlope (squaredRadiusCoefficient a) (deriv (squaredRadiusCoefficient a)) s =
      a (Real.sqrt s) + (Real.sqrt s / 2) * deriv a (Real.sqrt s) := by
  rcases eq_or_lt_of_le hs with rfl | hs
  · simp [radialAreaSlope, squaredRadiusCoefficient]
  · rw [radialAreaSlope, squaredRadiusCoefficient_deriv ha hs]
    have hsq : s = Real.sqrt s * Real.sqrt s := (Real.mul_self_sqrt hs.le).symm
    have hsqrt : Real.sqrt s ≠ 0 := (Real.sqrt_pos.mpr hs).ne'
    have hterm : s * (deriv a (Real.sqrt s) * (1 / (2 * Real.sqrt s))) =
        Real.sqrt s / 2 * deriv a (Real.sqrt s) := by
      calc
        _ = (Real.sqrt s * Real.sqrt s) * (deriv a (Real.sqrt s) * (1 / (2 * Real.sqrt s))) :=
          congrArg (fun r => r * (deriv a (Real.sqrt s) * (1 / (2 * Real.sqrt s)))) hsq
        _ = _ := by field_simp [hsqrt]
    exact congrArg (a (Real.sqrt s) + ·) hterm

theorem squaredRadiusCoefficient_areaSlope_continuousOn {a : ℝ → ℝ} (ha : ContDiff ℝ ∞ a) :
    ContinuousOn (radialAreaSlope (squaredRadiusCoefficient a)
      (deriv (squaredRadiusCoefficient a))) (Ici 0) := by
  have had : Continuous (deriv a) := (contDiff_infty_iff_deriv.mp ha).2.continuous
  have hc : Continuous (fun s : ℝ => a (Real.sqrt s) + (Real.sqrt s / 2) * deriv a (Real.sqrt s)) :=
    (ha.continuous.comp Real.continuous_sqrt).add
      ((Real.continuous_sqrt.div_const 2).mul (had.comp Real.continuous_sqrt))
  exact hc.continuousOn.congr fun s hs => squaredRadiusCoefficient_areaSlope ha hs

theorem squaredRadiusCoefficient_no_finite_angular_collapse
    {a F1 : ℝ → ℝ} {n T : ℝ} (ha : ContDiff ℝ ∞ a)
    (hzero : 0 < a 0) (hT : 0 < T) (hn : 2 < n)
    (hsol : ∀ s ∈ Ioo 0 T, 0 < squaredRadiusCoefficient a s →
      2 * s * squaredRadiusCoefficient a s *
          radialAreaSlope (squaredRadiusCoefficient a) (deriv (squaredRadiusCoefficient a)) s * F1 s -
        s * (2 * squaredRadiusCoefficient a s *
          (2 * deriv (squaredRadiusCoefficient a) s + s * deriv (deriv (squaredRadiusCoefficient a)) s) -
          radialAreaSlope (squaredRadiusCoefficient a) (deriv (squaredRadiusCoefficient a)) s *
            deriv (squaredRadiusCoefficient a) s) -
        (n - 2) * ((radialAreaSlope (squaredRadiusCoefficient a) (deriv (squaredRadiusCoefficient a)) s) ^ 2 -
          squaredRadiusCoefficient a s) = 0) :
    ∀ s ∈ Icc 0 T, 0 < squaredRadiusCoefficient a s := by
  have hc : Continuous (squaredRadiusCoefficient a) := ha.continuous.comp Real.continuous_sqrt
  apply spherical_soliton_no_finite_angular_collapse_of_tip_limit
    (A := squaredRadiusCoefficient a) (A1 := deriv (squaredRadiusCoefficient a))
    (A2 := deriv (deriv (squaredRadiusCoefficient a))) hT hn hc.continuousOn
    (by simpa only [squaredRadiusCoefficient, Real.sqrt_zero] using hzero)
    ?_ ?_ ?_ hsol
  · intro s hs
    exact (squaredRadiusCoefficient_contDiffAt ha hs.1).differentiableAt (by simp) |>.hasDerivAt
  · intro s hs
    have h := (squaredRadiusCoefficient_contDiffAt ha hs.1).derivWithin (m := ∞) (by simp)
    exact h.differentiableAt (by simp) |>.hasDerivAt
  · exact (squaredRadiusCoefficient_areaSlope_continuousOn ha) 0 (by simp)

end BryantVerification
