import BryantVerification.GeometricSolitonRegular
import BryantVerification.RadialSquaredRadiusCurvature

/-! # The positive-radius coefficient jets determine their own profile calculus -/

namespace BryantVerification

open Set Filter
open scoped Topology ContDiff

theorem radialAreaSlope_hasDerivAt_of_contDiffAt {A : ℝ → ℝ} {s : ℝ}
    (hA : ContDiffAt ℝ ∞ A s) :
    HasDerivAt (radialAreaSlope A (deriv A)) (2 * deriv A s + s * deriv (deriv A) s) s := by
  have hd := (hA.differentiableAt (by simp)).hasDerivAt
  have hd1 := ((hA.derivWithin (m := ∞) (by simp)).differentiableAt (by simp)).hasDerivAt
  refine (hd.add ((hasDerivAt_id' (x := s)).mul hd1)).congr_deriv ?_
  simp only [one_mul]
  ring

theorem radialProfile_hasDerivAt_of_contDiffAt {A : ℝ → ℝ} {s : ℝ}
    (hA : ContDiffAt ℝ ∞ A s) (hne : A s ≠ 0) :
    HasDerivAt (radialProfile A (deriv A))
      (radialAreaSlope A (deriv A) s * radialProfileSlope A (deriv A) (deriv (deriv A)) s) s := by
  have hd := ((radialAreaSlope_hasDerivAt_of_contDiffAt hA).pow 2).div
    (hA.differentiableAt (by simp)).hasDerivAt hne
  apply hd.congr_deriv
  simp only [Pi.pow_apply, radialProfileSlope, radialAreaSlope]
  ring

theorem radialProfileSlope_contDiffAt {A : ℝ → ℝ} {s : ℝ}
    (hA : ContDiffAt ℝ ∞ A s) (hne : A s ≠ 0) :
    ContDiffAt ℝ ∞ (radialProfileSlope A (deriv A) (deriv (deriv A))) s := by
  have hA1 := hA.derivWithin (m := ∞) (by simp)
  have hA2 := hA1.derivWithin (m := ∞) (by simp)
  unfold radialProfileSlope radialAreaSlope
  exact (((contDiffAt_const.mul hA).mul ((contDiffAt_const.mul hA1).add
    (contDiffAt_id.mul hA2))).sub ((hA.add (contDiffAt_id.mul hA1)).mul hA1)).div
      (hA.pow 2) (pow_ne_zero 2 hne)

theorem radial_profile_chain_identity {A : ℝ → ℝ} {s : ℝ} (hne : A s ≠ 0) :
    radialAreaSlope A (deriv A) s + 2 * s * (2 * deriv A s + s * deriv (deriv A) s) =
      radialProfile A (deriv A) s + s * A s * radialProfileSlope A (deriv A) (deriv (deriv A)) s := by
  unfold radialProfile radialProfileSlope radialAreaSlope
  field_simp [hne]
  ring

theorem radiusAreaSlope_germ {a : ℝ → ℝ} (ha : ContDiff ℝ ∞ a) {s : ℝ} (hs : 0 < s) :
    radiusAreaSlope a =ᶠ[𝓝 s] radialAreaSlope (squaredRadiusCoefficient a)
      (deriv (squaredRadiusCoefficient a)) := by
  filter_upwards [Ioi_mem_nhds hs] with t ht
  exact (squaredRadiusCoefficient_areaSlope ha ht.le).symm

theorem regularizedRadialProfileSlope_germ {a : ℝ → ℝ} (ha : ContDiff ℝ ∞ a)
    (ha1 : deriv a 0 = 0) (hpos : ∀ t, 0 < squaredRadiusCoefficient a t) {s : ℝ} (hs : 0 < s) :
    regularizedRadialProfileSlope a =ᶠ[𝓝 s] radialProfileSlope (squaredRadiusCoefficient a)
      (deriv (squaredRadiusCoefficient a)) (deriv (deriv (squaredRadiusCoefficient a))) := by
  filter_upwards [Ioi_mem_nhds hs] with t ht
  exact regularizedRadialProfileSlope_eq ha ha1 ht (hpos t).ne'

end BryantVerification
