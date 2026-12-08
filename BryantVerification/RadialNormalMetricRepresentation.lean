import BryantVerification.RadialNormalPullbackMetric
import BryantVerification.RadialFramedIsometry
import BryantVerification.RadialTensorRepresentation

/-! # The Cartesian radial metric is constructed from ordinary rotational isometries -/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold CartesianChart
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} [Nonempty (Fin N)] {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Fin N → ℝ) M] [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin N → ℝ) M]

noncomputable def matrixAction (Q : Matrix (Fin N) (Fin N) ℝ) :
    (Fin N → ℝ) →L[ℝ] (Fin N → ℝ) := Q.mulVecLin.toContinuousLinearMap

omit [Nonempty (Fin N)] in
theorem matrixAction_apply (Q : Matrix (Fin N) (Fin N) ℝ) (x : Fin N → ℝ) :
    matrixAction Q x = orthoMap Q x := rfl

theorem framedNormalPullback_zero (p : M) (i j : Fin N) :
    normalPullbackMetric (framedNormalMap (N := N) p) 0 i j = if i = j then 1 else 0 := by
  unfold normalPullbackMetric
  rw [framedNormalMap_zero, framedNormalMap_differential, framedNormalMap_differential,
    map_zero, completeRiemannianExp_differential_zero, completeRiemannianExp_differential_zero]
  simpa [Pi.single_apply, eq_comm] using! normalFrameEquiv_inner p (Pi.single i 1) (Pi.single j 1)

theorem framedNormalPullback_gauss (p : M) (x w : Fin N → ℝ) :
    tensorEvaluation (normalPullbackMetric (framedNormalMap (N := N) p) x) x w = ∑ i, x i * w i := by
  rw [normalPullbackMetric_form]
  exact framedNormalMap_gauss p x w

theorem framedNormalPullback_rotational (p : M)
    (rotations : Matrix (Fin N) (Fin N) ℝ → M → M)
    (hsmooth : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
      ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ (rotations Q))
    (hmetric : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
      IsRiemannianMetricIsometry (N := N) (rotations Q))
    (hfix : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) → rotations Q p = p)
    (haction : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) → ∀ x,
      mfderiv 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) (rotations Q) p (normalFrameEquiv p x) =
        normalFrameEquiv p (orthoMap Q x)) :
    IsOrthogonallyInvariantTensor (normalPullbackMetric (framedNormalMap (N := N) p)) := by
  intro Q hQ x v w
  rw [normalPullbackMetric_form, normalPullbackMetric_form]
  exact framedNormalMap_metric_invariant (hsmooth Q hQ) (hmetric Q hQ) p (hfix Q hQ)
    (matrixAction Q) (haction Q hQ) x v w

theorem framedNormalPullback_cartesian (p : M)
    (hrot : IsOrthogonallyInvariantTensor (normalPullbackMetric (framedNormalMap (N := N) p)))
    (z a : Fin N) (haz : a ≠ z) (x : Fin N → ℝ) :
    normalPullbackMetric (framedNormalMap (N := N) p) x =
      gCart (radialAngularCoefficient (normalPullbackMetric (framedNormalMap p)) z a)
        (radialLongitudinalCoefficient (normalPullbackMetric (framedNormalMap p)) z a) x :=
  hrot.cartesian_form (framedNormalPullback_gauss p) (framedNormalPullback_zero p) z a haz x

theorem framedNormal_angular_coefficient_zero (p : M) (z a : Fin N) :
    radialAngularCoefficient (normalPullbackMetric (framedNormalMap (N := N) p)) z a 0 = 1 := by
  have haxis : axisPt z 0 = (0 : Fin N → ℝ) := by ext i; simp [axisPt]
  simp only [radialAngularCoefficient, Real.sqrt_zero, haxis, framedNormalPullback_zero, ite_true]

theorem framedNormal_angular_coefficient_nonneg (p : M) (z a : Fin N) (s : ℝ) :
    0 ≤ radialAngularCoefficient (normalPullbackMetric (framedNormalMap (N := N) p)) z a s := by
  change 0 ≤ inner ℝ
    (show TangentSpace 𝓘(ℝ, Fin N → ℝ) (framedNormalMap p (axisPt z (Real.sqrt s))) from
      normalDifferential (framedNormalMap p) (axisPt z (Real.sqrt s)) (Pi.single a 1))
    (show TangentSpace 𝓘(ℝ, Fin N → ℝ) (framedNormalMap p (axisPt z (Real.sqrt s))) from
      normalDifferential (framedNormalMap p) (axisPt z (Real.sqrt s)) (Pi.single a 1))
  exact real_inner_self_nonneg

theorem framedNormal_angular_coefficient_continuous (p : M) (z a : Fin N) :
    Continuous (radialAngularCoefficient (normalPullbackMetric (framedNormalMap (N := N) p)) z a) := by
  have hG := (normalPullbackMetric_contDiff (framedNormalMap_contMDiff (N := N) p) a a).continuous
  exact hG.comp (by unfold axisPt; fun_prop : Continuous (fun s : ℝ => axisPt z (Real.sqrt s)))

end BryantVerification.GlobalRadialChart
