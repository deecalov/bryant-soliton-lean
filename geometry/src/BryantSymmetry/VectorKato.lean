import BryantSymmetry.VectorBochner

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold Topology ContDiff BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 600000
namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

theorem regularized_kato_algebra {u N D G B : ℝ} (hu : 0 < u)
    (hNu : N ≤ u) (hD : 0 ≤ D) (hG : G ≤ 4 * N * D) :
    (1 / 2 : ℝ) * u ^ (-1 / 2 : ℝ) * (2 * B + 2 * D) +
        (1 / 2 : ℝ) * (-1 / 2 : ℝ) * u ^ (-3 / 2 : ℝ) * G ≥
      u ^ (-1 / 2 : ℝ) * B := by
  have hp : u ^ (-1 / 2 : ℝ) = u ^ (-3 / 2 : ℝ) * u := by
    convert Real.rpow_add_one hu.ne' (-3 / 2 : ℝ) using 1
    norm_num
  have hg := mul_nonneg (Real.rpow_nonneg hu.le (-3 / 2 : ℝ)) (sub_nonneg.mpr hG)
  have hd := mul_nonneg (mul_nonneg (Real.rpow_nonneg hu.le (-3 / 2 : ℝ))
    (sub_nonneg.mpr hNu)) hD
  rw [hp]
  nlinarith only [hg, hd]

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  (g : SmoothRiemannianMetric (model 3) M)

def regularizedNormSquare (U : SmoothVectorField M) (δ : ℝ) : C^∞⟮model 3, M; ℝ⟯ :=
  vectorNormSquared g U + ContMDiffMap.const δ

omit [T2Space M] in
theorem regularizedNormSquare_pos (U : SmoothVectorField M) {δ : ℝ} (hδ : 0 < δ) (x : M) :
    0 < regularizedNormSquare g U δ x := by
  have hN := metric_inner_self_nonneg g x (U x)
  change 0 < g.inner x (U x) (U x) + δ
  linarith

def regularizedVectorNorm (U : SmoothVectorField M) (δ : ℝ) (hδ : 0 < δ) :
    C^∞⟮model 3, M; ℝ⟯ :=
  positivePower (regularizedNormSquare g U δ) (1 / 2) (regularizedNormSquare_pos g U hδ)

omit [T2Space M] in
theorem regularizedNormSquare_gradient (U : SmoothVectorField M) (δ : ℝ) (x : M) :
    gradFun g (regularizedNormSquare g U δ) x = gradFun g (vectorNormSquared g U) x := by
  change gradientFun g (fun y : M => vectorNormSquared g U y + δ) x = _
  rw [gradientFun_add g ((vectorNormSquared g U).contMDiff.mdifferentiable (by simp) x)
    mdifferentiableAt_const, gradientFun_const, add_zero]
  rfl

/-- Kato's inequality for the actual vector drift, with a smooth positive regularization. -/
theorem regularized_vector_kato (f : C^∞⟮model 3, M; ℝ⟯)
    (U : SmoothVectorField M) (δ : ℝ) (hδ : 0 < δ) (x : M) :
    (regularizedNormSquare g U δ x) ^ (-1 / 2 : ℝ) *
        g.inner x (vectorDrift g f U x) (U x) ≤
      weightedLaplacian g f (regularizedVectorNorm g U δ hδ) x := by
  have hp := weightedLaplacian_rpow g f (regularizedNormSquare g U δ) (1 / 2)
    (regularizedNormSquare_pos g U hδ) x
  change weightedLaplacian g f (regularizedVectorNorm g U δ hδ) x = _ at hp
  have hLu : weightedLaplacian g f (regularizedNormSquare g U δ) x =
      2 * g.inner x (vectorDrift g f U x) (U x) + 2 * frobeniusSqGradVector g U x := by
    rw [regularizedNormSquare, weightedLaplacian_add, weightedLaplacian_const, add_zero,
      vector_norm_weighted_laplacian]
  rw [hLu, regularizedNormSquare_gradient] at hp
  norm_num only at hp
  rw [hp]
  have hNu : vectorNormSquared g U x ≤ regularizedNormSquare g U δ x := by
    change g.inner x (U x) (U x) ≤ g.inner x (U x) (U x) + δ
    linarith
  have hD : 0 ≤ frobeniusSqGradVector g U x :=
    Finset.sum_nonneg (fun i _ => metric_inner_self_nonneg g x _)
  have hk := regularized_kato_algebra (B := g.inner x (vectorDrift g f U x) (U x))
    (regularizedNormSquare_pos g U hδ x) hNu hD (vector_norm_gradient_bound g U x)
  norm_num only at hk
  simpa only [neg_div] using hk

theorem regularized_vector_kato_source (f : C^∞⟮model 3, M; ℝ⟯)
    (U : SmoothVectorField M) (δ : ℝ) (hδ : 0 < δ) (x : M) :
    -Real.sqrt (g.inner x (vectorDrift g f U x) (vectorDrift g f U x)) ≤
      weightedLaplacian g f (regularizedVectorNorm g U δ hδ) x := by
  have hu := regularizedNormSquare_pos g U hδ x
  have hc := DifferentialGeometry.Analysis.Laplacian.abs_metric_inner_le_sqrt_metric_quadratic
    g x (vectorDrift g f U x) (U x)
  have hn : g.inner x (U x) (U x) ≤ regularizedNormSquare g U δ x := by
    change g.inner x (U x) (U x) ≤ g.inner x (U x) (U x) + δ
    linarith
  have hi : (regularizedNormSquare g U δ x) ^ (-1 / 2 : ℝ) =
      (Real.sqrt (regularizedNormSquare g U δ x))⁻¹ := by
    rw [show (-1 / 2 : ℝ) = -(1 / 2 : ℝ) by ring, Real.rpow_neg hu.le,
      ← Real.sqrt_eq_rpow]
  have hscale : (regularizedNormSquare g U δ x) ^ (-1 / 2 : ℝ) *
      Real.sqrt (g.inner x (U x) (U x)) ≤ 1 := by
    rw [hi, ← div_eq_inv_mul]
    exact (div_le_one (Real.sqrt_pos.mpr hu)).mpr (Real.sqrt_le_sqrt hn)
  have hab : -(Real.sqrt (g.inner x (vectorDrift g f U x) (vectorDrift g f U x)) *
      Real.sqrt (g.inner x (U x) (U x))) ≤ g.inner x (vectorDrift g f U x) (U x) :=
    (neg_le_of_abs_le hc)
  have hm := mul_le_mul_of_nonneg_left hab (Real.rpow_nonneg hu.le (-1 / 2 : ℝ))
  have hs := mul_le_mul_of_nonneg_left hscale
    (Real.sqrt_nonneg (g.inner x (vectorDrift g f U x) (vectorDrift g f U x)))
  have hb := regularized_vector_kato g f U δ hδ x
  nlinarith only [hm, hs, hb]

end BryantVerification.Killing
