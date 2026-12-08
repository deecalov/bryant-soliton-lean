import BryantKappa.EuclideanDistance
import BryantKappa.PartialVolume

/-! A fixed compact region has a uniform lower volume coefficient. -/
noncomputable section
open Bundle Manifold Set MeasureTheory
open scoped Manifold ContDiff ENNReal InnerProductSpace

namespace BryantVerification.Kappa
open DifferentialGeometry DifferentialGeometry.Integral.Measure
open BryantVerification.UpstreamAdapter CartesianChart

set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

private local instance : MeasurableSpace (EuclideanModel 3) := borel (EuclideanModel 3)
private local instance : BorelSpace (EuclideanModel 3) := ⟨rfl⟩

theorem compact_volume_lower {n : ℝ} (c : RadialSteadyRadiusData n)
    (g : SmoothRiemannianMetric (model 3) (Model 3)) (B : ℝ → ℝ)
    (ha : ∀ r, 0 < c.a r) (hg : coordinateMetric g = gCart c.A B)
    (hnorm : ∀ s, c.A s + s * B s = 1)
    (hn : 2 < n) (hbranch : deriv (deriv c.a) 0 < 0)
    {R : ℝ} (hR : 0 < R) :
    ∃ kappa : ℝ, 0 < kappa ∧ ∀ x : EuclideanModel 3, ‖x‖ ≤ 1 → ∀ rho : ℝ,
      0 < rho → rho ≤ R → ENNReal.ofReal kappa * ENNReal.ofReal rho ^ 3 ≤
        riemannianVolumeMeasure (euclideanModel 3) (EuclideanModel 3) (euclideanPullbackMetric g)
          (metricBall (euclideanPullbackMetric g) x rho) := by
  obtain ⟨m, hm, hmin⟩ := euclideanPullbackMetric_uniform_lower_on_ball c g B ha hg hnorm hn hbranch
    (L := 1 + R) (by linarith)
  let C := Real.sqrt ((1 / m) ^ 3)
  have hC : 0 < C := Real.sqrt_pos.mpr (by positivity)
  refine ⟨1 / C, by positivity, ?_⟩
  intro x hx rho hrho hrR
  let A := Metric.ball x rho
  have hcomp : ∀ y ∈ A, ∀ v : TangentSpace (euclideanModel 3) y,
      (euclideanMetric (E := EuclideanModel 3)).inner y v v ≤
        (1 / m) * (euclideanPullbackMetric g).inner y v v := by
    intro y hy v
    have hnormy : ‖y‖ ≤ 1 + R := by
      have hdist : ‖y - x‖ < rho := by simpa [A, dist_eq_norm] using hy
      have ht := norm_add_le (y - x) x
      rw [sub_add_cancel] at ht
      linarith
    have h := hmin y hnormy v
    have h' : @norm (EuclideanModel 3) _ v ^ 2 ≤
        (euclideanPullbackMetric g).inner y v v / m :=
      (le_div_iff₀ hm).mpr (by nlinarith only [h])
    change @inner ℝ (EuclideanModel 3) _ v v ≤ _
    simpa only [real_inner_self_eq_norm_sq, div_eq_mul_inv, one_mul, mul_one, mul_comm] using h'
  have hv := volumeMeasure_restrict_le (euclideanPullbackMetric g)
    (euclideanMetric (E := EuclideanModel 3)) (by positivity : (0 : ℝ) < 1 / m)
    Metric.isOpen_ball.measurableSet hcomp
  have hv' : (volume : Measure (EuclideanModel 3)) A ≤ ENNReal.ofReal C *
      riemannianVolumeMeasure (euclideanModel 3) (EuclideanModel 3) (euclideanPullbackMetric g) A := by
    have hh := hv univ
    simp only [Measure.restrict_apply_univ, Measure.smul_apply, smul_eq_mul] at hh
    have hdim : Module.finrank ℝ (EuclideanModel 3) = 3 := by simp [EuclideanModel]
    rw [hdim, riemannianVolumeMeasure_euclideanMetric] at hh
    exact hh
  have hsub := euclidean_ball_subset_metricBall c g B ha hg hnorm hn hbranch x hrho
  have hscaled := mul_le_mul_right (hv'.trans (mul_le_mul_right (measure_mono hsub) _))
    (ENNReal.ofReal (1 / C))
  have hcancel : ENNReal.ofReal (1 / C) * ENNReal.ofReal C = 1 := by
    rw [← ENNReal.ofReal_mul (by positivity), one_div_mul_cancel hC.ne', ENNReal.ofReal_one]
  rw [← mul_assoc, hcancel, one_mul] at hscaled
  exact (mul_le_mul_right (euclidean_ball_volume_lower x) _).trans hscaled

end BryantVerification.Kappa
