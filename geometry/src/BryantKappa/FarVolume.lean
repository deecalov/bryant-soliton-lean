import BryantKappa.PatchVolume
import BryantKappa.OrbitRadius
import BryantKappa.TranslatedMetric

/-! A uniform volume estimate outside the compact cap. -/
noncomputable section
open Bundle Manifold Set MeasureTheory
open scoped Manifold ContDiff ENNReal InnerProductSpace

namespace BryantVerification.Kappa
open DifferentialGeometry DifferentialGeometry.Geometry.Riemannian
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Integral.Measure BryantVerification.UpstreamAdapter CartesianChart

set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

private local instance : MeasurableSpace (EuclideanModel 3) := borel (EuclideanModel 3)
private local instance : BorelSpace (EuclideanModel 3) := ⟨rfl⟩

theorem far_volume_lower {n : ℝ} (c : RadialSteadyRadiusData n)
    (g : SmoothRiemannianMetric (model 3) (Model 3)) (B : ℝ → ℝ)
    (ha : ∀ r, 0 < c.a r) (hg : coordinateMetric g = gCart c.A B)
    (hnorm : ∀ s, c.A s + s * B s = 1)
    (hn : 2 < n) (hbranch : deriv (deriv c.a) 0 < 0)
    {x : EuclideanModel 3} (hx : 1 ≤ ‖x‖) {rho : ℝ} (hrho : 0 < rho)
    (hcontrol : rho ^ 4 * normSq0S (euclideanPullbackMetric g) x 4
      (metricRm04At (euclideanPullbackMetric g) x) ≤ 1) :
    ENNReal.ofReal ((orbitGap c / 100) ^ 3 / 8) * ENNReal.ofReal rho ^ 3 ≤
      riemannianVolumeMeasure (euclideanModel 3) (EuclideanModel 3) (euclideanPullbackMetric g)
        (metricBall (euclideanPullbackMetric g) x rho) := by
  have hxpos : 0 < ‖x‖ := by linarith
  have hp := warping_positive c ha hxpos
  have hle := warping_le_radius c ha hn hbranch hxpos.le
  let s := ‖x‖ - warping c ‖x‖
  have hs : 0 ≤ s := sub_nonneg.mpr hle
  have hsource : max 0 (-(-s)) < ‖x‖ := by
    rw [neg_neg, max_eq_right hs]
    dsimp [s]
    linarith
  let z : EuclideanModel 3 := radialTranslation (-s) x
  have hznorm : ‖z‖ = warping c ‖x‖ := by
    rw [show z = radialTranslation (-s) x from rfl, norm_radialTranslation (-s) hsource]
    dsimp [s]
    ring
  have hzpos : 0 < ‖z‖ := by rwa [hznorm]
  have hcenter : warping c (‖z‖ + s) = ‖z‖ := by
    rw [hznorm]
    have heq : warping c ‖x‖ + s = ‖x‖ := by dsimp [s]; ring
    rw [heq]
  have himage : radialTranslation s z = x := by
    simpa only [neg_neg] using radialTranslation_neg_cancel (-s) hsource
  have hgap := orbitGap_bounds c ha hn hbranch
  have hrad := controlled_orbit_radius c g B ha hg hnorm hn hbranch hx hcontrol
  have hU : Metric.ball z (‖z‖ / 4) ⊆ (radialTranslationDiffeomorph s).source := by
    intro y hy
    change max 0 (-s) < ‖y‖
    rw [max_eq_left (by linarith : -s ≤ 0)]
    have hd := (abs_norm_sub_norm_le y z).trans_lt (by simpa [dist_eq_norm] using hy)
    linarith [(abs_lt.mp hd).1]
  have hvol := partial_coordinate_ball_volume (radialTranslationDiffeomorph s)
    (euclideanPullbackMetric g) (z := z) (R := ‖z‖ / 4) (alpha := orbitGap c / 100)
    (rho := rho) (div_pos hgap.1 (by norm_num)) hrho
    (by rw [hznorm]; linarith)
    (by nlinarith [mul_le_mul_of_nonneg_right hgap.2 hrho.le]) hU
    (fun y hy v => translated_metric_comparison c g B ha hg hnorm hn hbranch hs
      (norm_pos_iff.mp hzpos) hcenter hy v)
  change ENNReal.ofReal ((orbitGap c / 100) ^ 3 / 8) * ENNReal.ofReal rho ^ 3 ≤
    riemannianVolumeMeasure (euclideanModel 3) (EuclideanModel 3) (euclideanPullbackMetric g)
      (metricBall (euclideanPullbackMetric g) (radialTranslation s z) rho) at hvol
  rwa [himage] at hvol

end BryantVerification.Kappa
