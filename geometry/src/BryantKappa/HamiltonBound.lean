import BryantEternalFlow
import DifferentialGeometry.Geometry.Metric.RicciSoliton.Identities
import DifferentialGeometry.Geometry.Flow.RicciFlow.Perelman.KappaSolutions.NonnegativeCurvatureScalarNorm

/-! Hamilton's identity supplies a global upper bound, without a supplied bound. -/
noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff

namespace BryantVerification.Kappa

open DifferentialGeometry
open DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions

set_option backward.isDefEq.respectTransparency false

attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M]
  [IsManifold I ∞ M] [T2Space M] [ConnectedSpace M]

theorem steady_scalar_upper_bound
    (g : SmoothRiemannianMetric I M) (f : C^∞⟮I, M; ℝ⟯)
    (hs : gradientRicciSoliton (I := I) g f 0) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ x : M, metricScalarAt (I := I) g x ≤ C := by
  obtain ⟨C, hC⟩ := gradientRicciSoliton_hamilton_constant hs
  refine ⟨max C 0, le_max_right _ _, fun x => ?_⟩
  have hn : 0 ≤ g.inner x (gradFun (I := I) g f x) (gradFun (I := I) g f x) :=
    metric_inner_self_nonneg g _ _
  have heq := hC x
  simp only [zero_mul, sub_zero] at heq
  exact (by linarith : metricScalarAt (I := I) g x ≤ C).trans (le_max_left _ _)

theorem steady_curvature_bound_of_nonnegative_operator
    (g : SmoothRiemannianMetric I M) (f : C^∞⟮I, M; ℝ⟯)
    (hs : gradientRicciSoliton (I := I) g f 0)
    (hop : ∀ x, metricAlgebraicCurvatureTensorAt (I := I) g x ∈
      algebraicCurvatureOperatorNonnegativeCone (I := I) (M := M)) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ x : M,
      Tensor0SBundle.normSq0S (I := I) g x 4 (metricRm04At (I := I) g x) ≤ C := by
  obtain ⟨C, hC, hbound⟩ := steady_scalar_upper_bound g f hs
  refine ⟨((Module.finrank ℝ E : ℝ) ^ 2 * C) ^ 2, sq_nonneg _, fun x => ?_⟩
  have hnorm := sqrt_metricRm_normSq_le_finrank_sq_mul_scalar g x (hop x)
  have hupper := mul_le_mul_of_nonneg_left (hbound x) (sq_nonneg (Module.finrank ℝ E : ℝ))
  have htotal := hnorm.trans hupper
  exact (Real.sqrt_le_left (mul_nonneg (sq_nonneg _) hC)).mp htotal

end BryantVerification.Kappa
