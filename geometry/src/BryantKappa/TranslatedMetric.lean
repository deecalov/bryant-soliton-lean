import BryantKappa.QuadraticBounds
import DifferentialGeometry.Geometry.Metric.RadialTranslation

/-! Radial translation gives uniformly comparable local coordinates. -/
noncomputable section
open Bundle Manifold Set NormedSpace
open scoped Manifold ContDiff InnerProductSpace

namespace BryantVerification.Kappa

open DifferentialGeometry DifferentialGeometry.Geometry.Riemannian
open BryantVerification.UpstreamAdapter CartesianChart

set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {N : ℕ} {n : ℝ} (c : RadialSteadyRadiusData n)
  (g : SmoothRiemannianMetric (model N) (Model N)) (B : ℝ → ℝ)
  (ha : ∀ r, 0 < c.a r) (hg : coordinateMetric g = gCart c.A B)
  (hnorm : ∀ s, c.A s + s * B s = 1)

include ha hg hnorm

theorem translated_metric_form (s : ℝ) {x : EuclideanModel N}
    (hx : max 0 (-s) < ‖x‖) (v w : EuclideanModel N) :
    (euclideanPullbackMetric g).inner (radialTranslation s x)
      (mfderiv (euclideanModel N) (euclideanModel N) (radialTranslation s) x v)
      (mfderiv (euclideanModel N) (euclideanModel N) (radialTranslation s) x w) =
      radialBilinearField (fun _ => warping c (‖x‖ + s)) x v w := by
  have hx' : radialTranslation s x ≠ 0 := norm_pos_iff.mp (by
    rw [norm_radialTranslation s hx]
    linarith [(le_max_right 0 (-s)).trans_lt hx])
  have hform := euclideanPullbackMetric_radial_form c g B ha hg hnorm hx'
  have heval := congrArg (fun A : EuclideanModel N →L[ℝ] EuclideanModel N →L[ℝ] ℝ =>
    A (mfderiv (euclideanModel N) (euclideanModel N) (radialTranslation s) x v)
      (mfderiv (euclideanModel N) (euclideanModel N) (radialTranslation s) x w)) hform
  change (euclideanPullbackMetric g).inner (radialTranslation s x) _ _ = _ at heval
  rw [heval]
  have hconst : radialBilinearField (warping c) (radialTranslation s x) =
      radialBilinearField (fun _ => warping c (‖x‖ + s)) (radialTranslation s x) := by
    simp only [radialBilinearField, norm_radialTranslation s hx]
  rw [hconst]
  rw [mfderiv_eq_fderiv]
  exact radialBilinearField_radialTranslation s _ hx v w

theorem translated_metric_comparison (hn : 2 < n) (hbranch : deriv (deriv c.a) 0 < 0)
    {s : ℝ} (hs : 0 ≤ s) {z : EuclideanModel N} (hz : z ≠ 0)
    (hcenter : warping c (‖z‖ + s) = ‖z‖)
    {x : EuclideanModel N} (hx : x ∈ Metric.ball z (‖z‖ / 4)) (v : EuclideanModel N) :
    ‖v‖ ^ 2 ≤ 4 * (euclideanPullbackMetric g).inner (radialTranslation s x)
        (mfderiv (euclideanModel N) (euclideanModel N) (radialTranslation s) x v)
        (mfderiv (euclideanModel N) (euclideanModel N) (radialTranslation s) x v) ∧
      (euclideanPullbackMetric g).inner (radialTranslation s x)
        (mfderiv (euclideanModel N) (euclideanModel N) (radialTranslation s) x v)
        (mfderiv (euclideanModel N) (euclideanModel N) (radialTranslation s) x v) ≤ 4 * ‖v‖ ^ 2 := by
  have hzpos : 0 < ‖z‖ := norm_pos_iff.mpr hz
  have hdist : |‖x‖ - ‖z‖| < ‖z‖ / 4 :=
    (abs_norm_sub_norm_le x z).trans_lt (by simpa [dist_eq_norm] using hx)
  have hxpos : 0 < ‖x‖ := by linarith [(abs_lt.mp hdist).1]
  have hsource : max 0 (-s) < ‖x‖ := by rwa [max_eq_left (by linarith)]
  rw [translated_metric_form c g B ha hg hnorm s hsource]
  have hp := warping_difference_bound c ha hn hbranch
    (add_nonneg (norm_nonneg z) hs) (add_nonneg (norm_nonneg x) hs)
  rw [hcenter] at hp
  have hp' : |warping c (‖x‖ + s) - ‖z‖| < ‖z‖ / 4 := by
    apply hp.trans_lt
    simpa only [add_sub_add_right_eq_sub] using hdist
  have hratio : 1 / 2 ≤ warping c (‖x‖ + s) / ‖x‖ ∧
      warping c (‖x‖ + s) / ‖x‖ ≤ 2 := by
    constructor
    · apply (le_div_iff₀ hxpos).mpr
      linarith [(abs_lt.mp hdist).2, (abs_lt.mp hp').1]
    · apply (div_le_iff₀ hxpos).mpr
      linarith [(abs_lt.mp hdist).1, (abs_lt.mp hp').2]
  have hsq : 1 / 4 ≤ (warping c (‖x‖ + s) / ‖x‖) ^ 2 ∧
      (warping c (‖x‖ + s) / ‖x‖) ^ 2 ≤ 4 := by
    constructor <;> nlinarith [hratio.1, hratio.2]
  have hl := radialBilinearField_lower_bound (fun _ => warping c (‖x‖ + s))
    (norm_pos_iff.mp hxpos) v
  have hu := radialBilinearField_upper_bound (fun _ => warping c (‖x‖ + s))
    (norm_pos_iff.mp hxpos) v
  have hmin : (1 / 4 : ℝ) ≤ min ((warping c (‖x‖ + s) / ‖x‖) ^ 2) 1 :=
    le_min hsq.1 (by norm_num)
  have hmax : max ((warping c (‖x‖ + s) / ‖x‖) ^ 2) 1 ≤ (4 : ℝ) :=
    max_le hsq.2 (by norm_num)
  constructor
  · have hh := mul_le_mul_of_nonneg_right hmin (sq_nonneg ‖v‖)
    nlinarith
  · exact hu.trans (mul_le_mul_of_nonneg_right hmax (sq_nonneg ‖v‖))

end BryantVerification.Kappa
