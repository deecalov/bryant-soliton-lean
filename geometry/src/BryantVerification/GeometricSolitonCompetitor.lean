import BryantVerification.CartesianCoefficients
import BryantVerification.GeometricAreaCoordinate

/-!
# A geometric competitor in arclength gauge

The input consists of Cartesian metric/potential coefficients and the tensor
equation.  No scalar ODE, first-integral level, reconstructed radius, or
agreement with the certified solution is assumed.

The additional geometric assumptions of this first converse are explicit:
increasing and unbounded sphere area coordinate, radial concavity, one extra
derivative away from the tip, and the scale `3 A'(0) = normalizedTipSlope`.
-/

namespace BryantVerification

open Set Filter CartesianChart
open scoped Topology

def radialArea (A : ℝ → ℝ) (s : ℝ) : ℝ := s * A s

def radialAreaSlope (A A1 : ℝ → ℝ) (s : ℝ) : ℝ := A s + s * A1 s

/-- `(φ')²` expressed in `s = r²`, before changing coordinates. -/
noncomputable def radialProfile (A A1 : ℝ → ℝ) (s : ℝ) : ℝ :=
  (radialAreaSlope A A1 s) ^ 2 / A s

/-- `φ''/φ`, expressed in the original squared-radius coordinate.  This
extends regularly to the tip and equals `3 A'(0)` there when `A(0)=1`. -/
noncomputable def radialProfileSlope (A A1 A2 : ℝ → ℝ) (s : ℝ) : ℝ :=
  (2 * A s * (2 * A1 s + s * A2 s) - radialAreaSlope A A1 s * A1 s) / A s ^ 2

/-- A rotationally symmetric soliton in the explicit geometric class used
by the first R5 converse. -/
structure GeometricSolitonCompetitor (N : ℕ) where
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
  /-- Sufficient regularity for the second derivative of the area profile. -/
  regularity : ∀ s, 0 < s → DifferentiableAt ℝ A2 s
  /-- The spheres have strictly increasing radius. -/
  area_increasing : ∀ s, 0 < s → 0 < radialAreaSlope A A1 s
  /-- The warp factor is concave: `φ''/φ ≤ 0`. -/
  radial_concavity : ∀ s, 0 < s → radialProfileSlope A A1 A2 s ≤ 0
  /-- This is a separate assumption, not a synonym for completeness. -/
  area_unbounded : Tendsto (radialArea A) atTop atTop
  scale : 3 * A1 0 = normalizedTipSlope (N : ℝ)

namespace GeometricSolitonCompetitor

variable {N : ℕ} (c : GeometricSolitonCompetitor N)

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

theorem areaCoordinate : AreaCoordinate (radialArea c.A) (radialAreaSlope c.A c.A1) where
  zero := by simp [radialArea]
  derivative s _ := c.area_hasDerivAt s
  slope_pos s hs := by
    rcases eq_or_lt_of_le hs with rfl | hs
    · simp [radialAreaSlope, c.A_zero]
    · exact c.area_increasing s hs
  unbounded := c.area_unbounded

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

theorem profileSlope_differentiableAt {s : ℝ} (hs : 0 < s) :
    DifferentiableAt ℝ (radialProfileSlope c.A c.A1 c.A2) s := by
  have hA := (c.coefficients.hAd s).differentiableAt
  have hA1 := (c.coefficients.hA1d s).differentiableAt
  have hA2 := c.regularity s hs
  unfold radialProfileSlope radialAreaSlope
  apply DifferentiableAt.div ?_ (hA.pow 2) (pow_ne_zero 2 (c.coefficients.hAne s))
  fun_prop

theorem profile_zero : radialProfile c.A c.A1 0 = 1 := by
  simp [radialProfile, radialAreaSlope, c.A_zero]

theorem profileSlope_zero : radialProfileSlope c.A c.A1 c.A2 0 = 3 * c.A1 0 := by
  simp [radialProfileSlope, radialAreaSlope, c.A_zero]
  ring

end GeometricSolitonCompetitor
end BryantVerification
