import BryantKappa.Static
import BryantKappa.PartialBall

/-! Quantitative lower volume supplied by a uniformly controlled coordinate ball. -/
noncomputable section
open Bundle Manifold Set MeasureTheory TopologicalSpace
open scoped Manifold ContDiff ENNReal InnerProductSpace

namespace BryantVerification.Kappa
open DifferentialGeometry DifferentialGeometry.Integral.Measure

set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

private local instance : MeasurableSpace (EuclideanModel 3) := borel (EuclideanModel 3)
private local instance : BorelSpace (EuclideanModel 3) := ⟨rfl⟩

theorem partial_coordinate_ball_volume
    (Phi : PartialDiffeomorph (euclideanModel 3) (euclideanModel 3)
      (EuclideanModel 3) (EuclideanModel 3) ∞)
    (g : SmoothRiemannianMetric (euclideanModel 3) (EuclideanModel 3))
    {z : EuclideanModel 3} {R alpha rho : ℝ}
    (halpha : 0 < alpha) (hrho : 0 < rho)
    (hsmall : alpha * rho ≤ R) (hlength : 2 * (alpha * rho) ≤ rho)
    (hU : Metric.ball z R ⊆ Phi.source)
    (hcomp : ∀ x ∈ Metric.ball z R, ∀ v : EuclideanModel 3,
      ‖v‖ ^ 2 ≤ 4 * g.inner (Phi x)
        (mfderiv (euclideanModel 3) (euclideanModel 3) Phi x v)
        (mfderiv (euclideanModel 3) (euclideanModel 3) Phi x v) ∧
      g.inner (Phi x) (mfderiv (euclideanModel 3) (euclideanModel 3) Phi x v)
        (mfderiv (euclideanModel 3) (euclideanModel 3) Phi x v) ≤ 4 * ‖v‖ ^ 2) :
    ENNReal.ofReal (alpha ^ 3 / 8) * ENNReal.ofReal rho ^ 3 ≤
      riemannianVolumeMeasure (euclideanModel 3) (EuclideanModel 3) g
        (metricBall g (Phi z) rho) := by
  let A := Metric.ball z (alpha * rho)
  let U : Opens (EuclideanModel 3) := ⟨Metric.ball z R, Metric.isOpen_ball⟩
  have hAU : A ⊆ (U : Set (EuclideanModel 3)) := Metric.ball_subset_ball hsmall
  have himage : Phi '' A ⊆ metricBall g (Phi z) rho := by
    rintro _ ⟨y, hy, rfl⟩
    have hd := partial_ball_distance_bound Phi g hU (fun x hx v => (hcomp x hx v).2) (hAU hy)
    apply hd.trans_lt
    apply (ENNReal.ofReal_lt_ofReal_iff hrho).mpr
    have hy' : ‖y - z‖ < alpha * rho := by simpa [A, dist_eq_norm] using hy
    linarith
  have hv := partial_diffeomorph_volume_lower Phi g U hU (by norm_num : (0 : ℝ) < 4)
    (fun x hx v => by simpa only [real_inner_self_eq_norm_sq] using (hcomp x hx v).1)
    Metric.isOpen_ball.measurableSet hAU
  rw [riemannianVolumeMeasure_euclideanMetric] at hv
  have hv' : (volume : Measure (EuclideanModel 3)) A ≤
      8 * riemannianVolumeMeasure (euclideanModel 3) (EuclideanModel 3) g
        (metricBall g (Phi z) rho) := by
    have hdim : Module.finrank ℝ (EuclideanModel 3) = 3 := by simp [EuclideanModel]
    norm_num [hdim] at hv
    exact hv.trans (mul_le_mul_right (measure_mono himage) 8)
  have heq : ENNReal.ofReal (alpha ^ 3 / 8) * ENNReal.ofReal rho ^ 3 =
      ENNReal.ofReal (1 / 8) * ENNReal.ofReal (alpha * rho) ^ 3 := by
    rw [← ENNReal.ofReal_pow hrho.le, ← ENNReal.ofReal_mul (by positivity),
      ← ENNReal.ofReal_pow (mul_pos halpha hrho).le,
      ← ENNReal.ofReal_mul (by norm_num : (0 : ℝ) ≤ 1 / 8)]
    congr 1
    ring
  rw [heq]
  calc
    _ ≤ ENNReal.ofReal (1 / 8) * (volume : Measure (EuclideanModel 3)) A :=
      mul_le_mul_right (euclidean_ball_volume_lower z) _
    _ ≤ ENNReal.ofReal (1 / 8) * (8 *
        riemannianVolumeMeasure (euclideanModel 3) (EuclideanModel 3) g
          (metricBall g (Phi z) rho)) := mul_le_mul_right hv' _
    _ = _ := by
      have hc : ENNReal.ofReal (1 / 8) * (8 : ℝ≥0∞) = 1 := by
        rw [show (8 : ℝ≥0∞) = ENNReal.ofReal (8 : ℝ) by norm_num,
          ← ENNReal.ofReal_mul (by norm_num : (0 : ℝ) ≤ 1 / 8)]
        norm_num
      rw [← mul_assoc, hc, one_mul]

end BryantVerification.Kappa
