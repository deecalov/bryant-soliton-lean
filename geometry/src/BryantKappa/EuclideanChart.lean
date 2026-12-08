import BryantEternalFlow
import BryantVerification.CartesianSectional
import DifferentialGeometry.Geometry.Metric.RadialCurvature

/-! The original normal metric in a genuine Euclidean model space. -/
noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff InnerProductSpace

namespace BryantVerification.Kappa

open DifferentialGeometry
open BryantVerification.UpstreamAdapter
open CartesianChart

set_option backward.isDefEq.respectTransparency false

attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

abbrev EuclideanModel (N : ℕ) := EuclideanSpace ℝ (Fin N)
abbrev euclideanModel (N : ℕ) := 𝓘(ℝ, EuclideanModel N)

def euclideanToModel (N : ℕ) : EuclideanModel N ≃L[ℝ] Model N :=
  (WithLp.linearEquiv 2 ℝ (Fin N → ℝ)).toContinuousLinearEquiv

def euclideanDiffeomorph (N : ℕ) :
    EuclideanModel N ≃ₘ⟮euclideanModel N, model N⟯ Model N :=
  (euclideanToModel N).toDiffeomorph

variable {N : ℕ}

theorem euclideanDiffeomorph_mfderiv (x v : EuclideanModel N) :
    mfderiv (euclideanModel N) (model N) (euclideanDiffeomorph N) x v =
      euclideanToModel N v := by
  change mfderiv (euclideanModel N) (model N) (euclideanToModel N) x v = _
  rw [mfderiv_eq_fderiv, (euclideanToModel N).hasFDerivAt.fderiv]
  rfl

theorem euclidean_inner (u v : EuclideanModel N) :
    ⟪u, v⟫_ℝ = cartDot (euclideanToModel N u) (euclideanToModel N v) := by
  simp [PiLp.inner_apply, cartDot, euclideanToModel, mul_comm]

theorem euclidean_sq (x : EuclideanModel N) :
    ‖x‖ ^ 2 = CartesianChart.sq (euclideanToModel N x) := by
  rw [← real_inner_self_eq_norm_sq, euclidean_inner, cartDot_self]

theorem coordinateMetric_form
    (g : SmoothRiemannianMetric (model N) (Model N)) (x u v : Model N) :
    g.inner x u v = tensorEvaluation (coordinateMetric g x) u v := by
  have hsum (w : Model N) : w = ∑ i, w i • Pi.single i 1 := by
    ext i
    simp [Pi.single_apply]
  conv_lhs => rw [hsum u, hsum v]
  simp only [map_sum, map_smul, sum_apply, smul_apply, smul_eq_mul,
    Finset.mul_sum, coordinateMetric, tensorEvaluation]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro i _
  apply Finset.sum_congr rfl
  intro j _
  ring

def euclideanPullbackMetric (g : SmoothRiemannianMetric (model N) (Model N)) :
    SmoothRiemannianMetric (euclideanModel N) (EuclideanModel N) :=
  DifferentialGeometry.Diffeomorph.pullbackMetricCross g (euclideanDiffeomorph N)

theorem euclideanPullbackMetric_inner
    (g : SmoothRiemannianMetric (model N) (Model N))
    (x u v : EuclideanModel N) :
    (euclideanPullbackMetric g).inner x u v =
      tensorEvaluation (coordinateMetric g (euclideanToModel N x))
        (euclideanToModel N u) (euclideanToModel N v) := by
  rw [euclideanPullbackMetric, DifferentialGeometry.Diffeomorph.pullbackMetricCross_inner,
    euclideanDiffeomorph_mfderiv, euclideanDiffeomorph_mfderiv]
  exact coordinateMetric_form g _ _ _

theorem euclideanPullbackMetric_cartesian
    (g : SmoothRiemannianMetric (model N) (Model N)) (A B : ℝ → ℝ)
    (hg : coordinateMetric g = gCart A B) (x u v : EuclideanModel N) :
    (euclideanPullbackMetric g).inner x u v =
      A (‖x‖ ^ 2) * ⟪u, v⟫_ℝ + B (‖x‖ ^ 2) * ⟪x, u⟫_ℝ * ⟪x, v⟫_ℝ := by
  rw [euclideanPullbackMetric_inner, hg, euclidean_inner, euclidean_inner,
    euclidean_inner, euclidean_sq]
  have h := metricPair_gCart A B (euclideanToModel N x)
    (euclideanToModel N u) (euclideanToModel N v)
  convert h using 1
  simp only [tensorEvaluation, metricPair, cartDot, Finset.sum_mul]
  apply Finset.sum_congr rfl
  intro i _
  apply Finset.sum_congr rfl
  intro j _
  ring

end BryantVerification.Kappa
