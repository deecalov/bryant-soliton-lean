import BryantSymmetry.LocalVectorDrift
import DifferentialGeometry.Analysis.Integration.WeightedLaplacian

/-! Weighted integration by parts with a compactly supported test function.
The potential being differentiated is allowed to be noncompact. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Integral.Measure DifferentialGeometry.Integral.DivergenceTheorem
open BryantVerification.UpstreamAdapter
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]

/-- Weighted Green identity; only the undifferentiated test needs compact support. -/
theorem weighted_green_zero_of_compact_test
    (g : SmoothRiemannianMetric (model 3) M) (f u v : C^∞⟮model 3, M; ℝ⟯)
    (hu : HasCompactSupport (u : M → ℝ)) :
    ∫ x, (u x * weightedLaplacian g f v x +
      g.inner x (gradFun g u x) (gradFun g v x)) * Real.exp (-f x)
      ∂(riemannianVolumeMeasure (I := model 3) (M := M) g) = 0 := by
  let e : M → ℝ := fun x => Real.exp (-f x)
  have he : ContMDiff (model 3) 𝓘(ℝ, ℝ) ∞ e :=
    Real.contDiff_exp.contMDiff.comp f.contMDiff.neg
  let V := gradG g v
  let q : M → ℝ := fun x => e x * u x
  have hq : ContMDiff (model 3) 𝓘(ℝ, ℝ) ∞ q := he.mul u.contMDiff
  let X := smoothSmul (I := model 3) q hq V
  have hX : HasCompactSupport X := by
    change HasCompactSupport (q • (V : ∀ x, TangentSpace (model 3) x))
    exact (hu.mul_left (f := e)).smul_right
  have hact (x : M) : tangentSectionAction V e x =
      -Real.exp (-f x) * tangentSectionAction V f x := by
    have h := congrArg (fun L : TangentSpace (model 3) x →ₗ[ℝ] ℝ => L (V x))
      (mfderiv_exp_neg_toLinearMap (I := model 3)
        (f.contMDiff.mdifferentiableAt (by simp) :
          MDifferentiableAt (model 3) 𝓘(ℝ, ℝ) (f : M → ℝ) x))
    exact h
  have hdiv (x : M) : divergenceG g X x =
      (u x * weightedLaplacian g f v x +
        g.inner x (gradFun g u x) (gradFun g v x)) * Real.exp (-f x) := by
    rw [show X = smoothSmul (I := model 3) q hq V by rfl,
      divergence_g_smoothSmul (I := model 3) g q hq V x]
    change e x * u x * divergenceG g V x +
      tangentSectionAction V (e * (u : M → ℝ)) x = _
    rw [tangentSectionAction_mul V he u.contMDiff x, hact x,
      tangentSectionAction_eq_inner_grad_g g f V x,
      tangentSectionAction_eq_inner_grad_g g u V x]
    simp only [V, grad_g_apply, weightedLaplacian_apply]
    dsimp only [e]
    rw [← Δ_g_def g v x,
      g.symm x (gradFun g v x) (gradFun g f x),
      g.symm x (gradFun g v x) (gradFun g u x)]
    ring
  calc
    _ = ∫ x, divergenceG g X x ∂(riemannianVolumeMeasure (I := model 3) (M := M) g) :=
      integral_congr_ae (Eventually.of_forall fun x => (hdiv x).symm)
    _ = 0 := integral_divergence_eq_zero_of_hasCompactSupport g X hX

end BryantVerification.VectorTransport
