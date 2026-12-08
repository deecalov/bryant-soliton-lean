import BryantSymmetry.PowerBarrier
import DifferentialGeometry.Geometry.Metric.Evaluation
import DifferentialGeometry.Geometry.Metric.PointwiseInner.Bounds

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
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  (g : SmoothRiemannianMetric (model 3) M)

def vectorNormSquared (U : SmoothVectorField M) : C^∞⟮model 3, M; ℝ⟯ :=
  ⟨fun x => g.inner x (U x) (U x), Metric.contMDiff_metric_inner g U U⟩

/-- Bochner's norm identity for every smooth vector field, without a gradient restriction. -/
theorem vector_norm_laplacian (U : SmoothVectorField M) (x : M) :
    ΔG g (vectorNormSquared g U) x =
      2 * g.inner x (rawBundleConnLap g (LeviCivita g) U x) (U x) +
        2 * frobeniusSqGradVector g U x := by
  classical
  let _ : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩
  let V : ∀ b : M, TangentSpace (model 3) b := U
  let hgVV : ContMDiff (model 3) 𝓘(ℝ, ℝ) ∞
    (fun b : M => g.inner b (V b) (V b)) := Metric.contMDiff_metric_inner g U U
  have hV_smooth : ContMDiff (model 3) ((model 3).prod 𝓘(ℝ, Model 3)) ∞ (T% V) :=
    U.contMDiff
  change ΔG g ⟨_, hgVV⟩ x =
    2 * g.inner x (connLaplacianVector g V x) (V x) +
      2 * frobeniusSqGradVector g V x
  have h_trace := sum_abstractHessian_smoothOrthoFrame_eq_laplacian (I := model 3) g hgVV x
  rw [← h_trace]
  rw [show ∑ i : Fin (Module.finrank ℝ (Model 3)),
        abstractHessian (I := model 3) g
          (fun b : M => g.inner b (V b) (V b)) x
          (smoothOrthoFrame (I := model 3) g x i x)
          (smoothOrthoFrame (I := model 3) g x i x) =
      ∑ i : Fin (Module.finrank ℝ (Model 3)),
        (2 * (g.inner x ((LeviCivita (I := model 3) g).toFun
                (covApply (LeviCivita (I := model 3) g)
                  (smoothOrthoFrame (I := model 3) g x i) V) x
                  (smoothOrthoFrame (I := model 3) g x i x)) (V x) -
              g.inner x ((LeviCivita (I := model 3) g).toFun V x
                ((LeviCivita (I := model 3) g).toFun
                  (smoothOrthoFrame (I := model 3) g x i) x
                  (smoothOrthoFrame (I := model 3) g x i x))) (V x)) +
          2 * g.inner x
            ((LeviCivita (I := model 3) g).toFun V x
              (smoothOrthoFrame (I := model 3) g x i x))
            ((LeviCivita (I := model 3) g).toFun V x
              (smoothOrthoFrame (I := model 3) g x i x))) from by
    refine Finset.sum_congr rfl (fun i _ => ?_)
    exact abstractHessian_innerSelf_apply (I := model 3) g hV_smooth
      (smoothOrthoFrame_smooth (I := model 3) g x i) hgVV x]
  rw [Finset.sum_add_distrib]
  rw [← Finset.mul_sum, ← Finset.mul_sum]
  have h_frob : ∑ i : Fin (Module.finrank ℝ (Model 3)),
        g.inner x
            ((LeviCivita (I := model 3) g).toFun V x
              (smoothOrthoFrame (I := model 3) g x i x))
            ((LeviCivita (I := model 3) g).toFun V x
              (smoothOrthoFrame (I := model 3) g x i x)) =
      frobeniusSqGradVector (I := model 3) g V x := rfl
  rw [h_frob]
  have h_LCV : ∑ i : Fin (Module.finrank ℝ (Model 3)),
        (g.inner x ((LeviCivita (I := model 3) g).toFun
              (covApply (LeviCivita (I := model 3) g)
                (smoothOrthoFrame (I := model 3) g x i) V) x
                (smoothOrthoFrame (I := model 3) g x i x)) (V x) -
            g.inner x ((LeviCivita (I := model 3) g).toFun V x
              ((LeviCivita (I := model 3) g).toFun
                (smoothOrthoFrame (I := model 3) g x i) x
                (smoothOrthoFrame (I := model 3) g x i x))) (V x)) =
      g.inner x (connLaplacianVector (I := model 3) g V x) (V x) := by
    rw [show g.inner x (connLaplacianVector (I := model 3) g V x) (V x) =
      g.inner x (∑ i : Fin (Module.finrank ℝ (Model 3)),
        ((LeviCivita (I := model 3) g).toFun
            (covApply (LeviCivita (I := model 3) g)
              (smoothOrthoFrame (I := model 3) g x i) V) x
              (smoothOrthoFrame (I := model 3) g x i x) -
          (LeviCivita (I := model 3) g).toFun V x
            ((LeviCivita (I := model 3) g).toFun
              (smoothOrthoFrame (I := model 3) g x i) x
              (smoothOrthoFrame (I := model 3) g x i x)))) (V x) from rfl]
    rw [map_sum]
    rw [sum_apply]
    refine Finset.sum_congr rfl ?_
    intro i _
    rw [map_sub]
    rw [sub_apply]
  rw [h_LCV]

theorem vector_norm_weighted_laplacian (f : C^∞⟮model 3, M; ℝ⟯)
    (U : SmoothVectorField M) (x : M) :
    weightedLaplacian g f (vectorNormSquared g U) x =
      2 * g.inner x (vectorDrift g f U x) (U x) +
        2 * frobeniusSqGradVector g U x := by
  have hfirst : g.inner x (gradFun g f x) (gradFun g (vectorNormSquared g U) x) =
      2 * g.inner x ((LeviCivita g) U x (gradFun g f x)) (U x) := by
    rw [g.symm x, inner_gradFun]
    exact mvfderiv_inner_self g U.contMDiff x (gradFun g f x)
  rw [weightedLaplacian_apply, vector_norm_laplacian, hfirst]
  simp only [vectorDrift, paperPotential_gradient, map_neg, map_add, add_apply, neg_apply]
  ring

theorem vector_norm_weighted_lower_bound (f : C^∞⟮model 3, M; ℝ⟯)
    (U : SmoothVectorField M) (x : M) :
    2 * g.inner x (vectorDrift g f U x) (U x) ≤
      weightedLaplacian g f (vectorNormSquared g U) x := by
  rw [vector_norm_weighted_laplacian]
  have hfrob : 0 ≤ frobeniusSqGradVector g U x :=
    Finset.sum_nonneg (fun i _ => metric_inner_self_nonneg g x _)
  linarith

theorem vector_norm_gradient_bound (U : SmoothVectorField M) (x : M) :
    g.inner x (gradFun g (vectorNormSquared g U) x) (gradFun g (vectorNormSquared g U) x) ≤
      4 * vectorNormSquared g U x * frobeniusSqGradVector g U x := by
  classical
  let _ : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩
  let B := fun i : Fin (Module.finrank ℝ (Model 3)) => smoothOrthoFrame g x i x
  have hB (i j) : g.inner x (B i) (B j) = if i = j then (1 : ℝ) else 0 :=
    smoothOrthoFrame_orthonormal_at_center g x i j
  rw [g_inner_eq_orthonormal_parseval_sum g x _ _ B hB]
  unfold frobeniusSqGradVector
  rw [Finset.mul_sum]
  apply Finset.sum_le_sum
  intro i hi
  have hd : g.inner x (gradFun g (vectorNormSquared g U) x) (B i) =
      2 * g.inner x ((LeviCivita g) U x (B i)) (U x) := by
    rw [inner_gradFun]
    exact mvfderiv_inner_self g U.contMDiff x (B i)
  rw [g.symm x (B i), hd]
  have hcs := DifferentialGeometry.Analysis.Laplacian.metric_inner_cauchy_schwarz_sq g x
    ((LeviCivita g) U x (B i)) (U x)
  change (2 * _) * (2 * _) ≤ 4 * g.inner x (U x) (U x) *
    g.inner x ((LeviCivita g) U x (B i)) ((LeviCivita g) U x (B i))
  nlinarith only [hcs]

end BryantVerification.Killing

