import BryantSymmetry.TensorKernelBlowdown
import BryantSymmetry.SolitonVectorEvolution
import DifferentialGeometry.Geometry.Metric.Convergence.Naturality.CrossTensorPullback
import DifferentialGeometry.Geometry.Metric.TensorInner.FiberMetric.Tensor0SMetricPullback
import DifferentialGeometry.Geometry.Metric.TensorInner.Tensor0S.Scaling
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.EternalFlow
open BryantVerification.VectorTransport
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1800000
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
local notation "I₃" => model 3
local notation "T₂" => Tensor0SField (I := I₃) (M := M) (n := ∞) 2
variable {g : SmoothRiemannianMetric I₃ M} {f : C^∞⟮I₃,M;ℝ⟯}

/-- Use the same inverse parabolic scale for a covariant tensor and the metric. -/
def parabolicSolitonTensor (flow : EternalRicciFlow g f) (L : ℝ) (H : T₂) (t : ℝ) : T₂ :=
  L⁻¹ • pullbackTensor02FieldCross (flow.phi (L*t)) H

omit [SigmaCompactSpace M] in
theorem pullbackTensor_pair (φ : M ≃ₘ⟮I₃,I₃⟯ M) (H : T₂) (x : M) (v w : TangentSpace I₃ x) :
    pullbackTensor02FieldCross φ H x (vec2 v w) =
      H (φ x) (vec2 (mfderiv I₃ I₃ φ x v) (mfderiv I₃ I₃ φ x w)) := by
  rw [pullbackTensor02FieldCross_apply]
  congr 1
  funext i; fin_cases i <;> rfl

omit [SigmaCompactSpace M] in
theorem parabolicSolitonTensor_norm (flow : EternalRicciFlow g f) {L : ℝ} (hl : 0<L)
    (H : T₂) (t : ℝ) (x : M) :
    metricTensorNorm (normalizedSolitonMetric flow L hl t) (parabolicSolitonTensor flow L H t) x =
      metricTensorNorm g H (flow.phi (L*t) x) := by
  let φ := flow.phi (L*t)
  let G := Diffeomorph.pullbackMetricCross g φ
  let e := φ.mfderivToContinuousLinearEquiv (by decide : (∞ : ℕ∞ω) ≠ 0) x
  have he (v : TangentSpace I₃ x) : e v = mfderiv I₃ I₃ φ x v :=
    congrArg (fun L : TangentSpace I₃ x →L[ℝ] TangentSpace I₃ (φ x) => L v)
      (φ.mfderivToContinuousLinearEquiv_coe (by decide))
  have hh := _root_.Tensor0SBundle.inner0S_tensor0SPullbackCLE G g x (φ x) 2 e.toLinearEquiv
    (fun v w => by change g.inner _ (e v) (e w) = _; rw [he,he]; rfl) (H (φ x)) (H (φ x))
  have hp : tensor0SPullbackCLE (I := I₃) 2 e.toLinearEquiv (H (φ x)) =
      pullbackTensor02FieldCross φ H x := by
    apply ContinuousMultilinearMap.ext
    intro v
    rw [tensor0SPullbackCLE_apply,pullbackTensor02FieldCross_apply]
    exact congrArg (fun vs => H (φ x) vs) (funext fun j => he (v j))
  rw [hp] at hh
  change normSq0S G x 2 _ = normSq0S g (φ x) 2 _ at hh
  unfold parabolicSolitonTensor normalizedSolitonMetric metricTensorNorm
  rw [flow.metric_pullback, ← Diffeomorph.pullbackMetricCross_eq_pullbackMetric]
  change Real.sqrt (normSq0S (scaleMetric L⁻¹ _ G) x 2 (L⁻¹ • pullbackTensor02FieldCross φ H x)) = _
  rw [normSq0S_scale,DifferentialGeometry.Tensor0SBundle.normSq0S_smul G L⁻¹ (pullbackTensor02FieldCross φ H x),hh, inv_inv, ← mul_assoc, ← mul_pow, mul_inv_cancel₀ hl.ne']
  simp only [one_pow,one_mul]
  rfl

omit [SigmaCompactSpace M] in
theorem parabolicSolitonTensor_ricci_difference (flow : EternalRicciFlow g f) {L : ℝ} (hl : 0<L)
    (H : T₂) (a t : ℝ) :
    parabolicSolitonTensor flow L H t - a • metricRicci (normalizedSolitonMetric flow L hl t) =
      parabolicSolitonTensor flow L (H - (L*a) • metricRicci g) t := by
  apply DFunLike.ext
  intro x
  apply ContinuousMultilinearMap.ext
  intro v
  have hv : v=vec2 (v 0) (v 1) := by funext j; fin_cases j <;> rfl
  rw [hv]
  let φ := flow.phi (L*t)
  change L⁻¹ * (pullbackTensor02FieldCross φ H x _) - a * (metricRicci (normalizedSolitonMetric flow L hl t) x _) =
    L⁻¹ * (pullbackTensor02FieldCross φ (H - (L*a) • metricRicci g) x _)
  rw [pullbackTensor_pair,pullbackTensor_pair,metricRicci_apply,metricRicciAt_apply_eq_ricciTensor]
  unfold normalizedSolitonMetric
  rw [ricciTensor_scaleMetric,flow.metric_pullback,← Diffeomorph.pullbackMetricCross_eq_pullbackMetric,
    ricciTensor_pullbackMetricCross]
  change _ = L⁻¹ * (H (φ x) _ - (L*a)*metricRicci g (φ x) _)
  rw [metricRicci_apply,metricRicciAt_apply_eq_ricciTensor]
  dsimp only [φ]
  field_simp

end BryantVerification.Killing
