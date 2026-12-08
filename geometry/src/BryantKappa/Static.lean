import BryantKappa.Nonflat
import DifferentialGeometry.Analysis.Integration.Measure.Riemannian.Euclidean
import DifferentialGeometry.Geometry.Measure.Area.ManifoldEuclidean
import Mathlib.MeasureTheory.Measure.Lebesgue.VolumeOfBalls

/-! Static, spatial noncollapse uses genuine metric balls and Riemannian volume. -/
noncomputable section
open Bundle Manifold Set MeasureTheory
open scoped Manifold ContDiff ENNReal InnerProductSpace

namespace BryantVerification.Kappa
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Integral.Measure

set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

def metricBall {E H M : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
    [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]
    (g : SmoothRiemannianMetric I M) (x : M) (rho : ℝ) : Set M :=
  {y | riemannianEDistOf g x y < ENNReal.ofReal rho}

def StaticNoncollapsed {E H M : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    [FiniteDimensional ℝ E] [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
    [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]
    [T2Space M] [SigmaCompactSpace M]
    (g : SmoothRiemannianMetric I M) (kappa : ℝ) : Prop :=
  ∀ x rho, 0 < rho →
    (∀ y ∈ metricBall g x rho, rho ^ 4 * normSq0S g y 4 (metricRm04At g y) ≤ 1) →
    ENNReal.ofReal kappa * ENNReal.ofReal rho ^ Module.finrank ℝ E ≤
      riemannianVolumeMeasure I M g (metricBall g x rho)

private local instance : MeasurableSpace (EuclideanModel 3) := borel (EuclideanModel 3)
private local instance : BorelSpace (EuclideanModel 3) := ⟨rfl⟩

theorem euclidean_positive_curvature_sample
    {n : ℝ} (c : RadialSteadyRadiusData n)
    (g : SmoothRiemannianMetric (UpstreamAdapter.model 3) (UpstreamAdapter.Model 3)) (B : ℝ → ℝ)
    (ha : ∀ r, 0 < c.a r) (hg : UpstreamAdapter.coordinateMetric g = CartesianChart.gCart c.A B)
    (hnorm : ∀ s, c.A s + s * B s = 1)
    (hn : 2 < n) (hbranch : deriv (deriv c.a) 0 < 0) :
    ∃ x : EuclideanModel 3, 0 < normSq0S (euclideanPullbackMetric g) x 4
      (metricRm04At (euclideanPullbackMetric g) x) := by
  obtain ⟨x, u, v, hpos⟩ := euclidean_positive_radial_section c g B ha hg hnorm hn hbranch
  refine ⟨x, lt_of_le_of_ne (normSq0S_nonneg ..) ?_⟩
  intro hz
  have ht := (normSq0S_eq_zero_iff (euclideanPullbackMetric g) x 4 _).mp hz.symm
  rw [metricRm04StandardAt_apply, ht] at hpos
  simp at hpos

theorem euclidean_ball_volume_lower (z : EuclideanModel 3) {r : ℝ} :
    ENNReal.ofReal r ^ 3 ≤ (volume : Measure (EuclideanModel 3)) (Metric.ball z r) := by
  have heq : (volume : Measure (EuclideanModel 3)) (Metric.ball z r) =
      ENNReal.ofReal r ^ 3 * ENNReal.ofReal (Real.pi * 4 / 3) := by
    norm_num [InnerProductSpace.volume_ball_of_dim_odd (k := 1) (by simp [EuclideanModel]) z]
  rw [heq]
  have hunit : (1 : ℝ≥0∞) ≤ ENNReal.ofReal (Real.pi * 4 / 3) := by
    rw [← ENNReal.ofReal_one]
    apply ENNReal.ofReal_le_ofReal
    nlinarith [Real.pi_gt_three]
  exact le_mul_of_one_le_right' hunit

end BryantVerification.Kappa
