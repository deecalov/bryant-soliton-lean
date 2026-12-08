import BryantSymmetry.SolitonTensorBaseTime
import BryantSymmetry.SolitonAxisDefect
import BryantSymmetry.TensorFamilySmooth
import DifferentialGeometry.Geometry.Metric.Convergence.Naturality.CrossTensorCovariantDerivative
import DifferentialGeometry.Geometry.Metric.Convergence.CovariantDerivative.Scaling

/-! The static equation of the kernel tensors along the axis, in the parabolic normalization.

A tensor `H` in the kernel of the drift operator satisfies `Δ H - ∇_{∇f} H - 2 Rm(H) = 0`.
For the parabolic family `P t = L⁻¹ Φ_{L t}^* H` with the metrics `G t = L⁻¹ Φ_{L t}^* g` and
the normalized axis `Z t = √L Φ_{L t}^* (-∇f)` of the accepted vector branch this reads

`∇_{Z} P = -(√L)⁻¹ (Δ_L P + P(Ric ·, ·) + P(·, Ric ·))`,

where `Δ_L P = ∂_t P` is the Lichnerowicz Laplacian: the covariant derivative of `P` along the
axis is the time derivative and a curvature term, with the factor `(√L)⁻¹`, which tends to
zero along the sequence.

* `metricNabla0S_eq_covDeriv_one`: the covariant derivative `metricNabla0S` is the first
  covariant derivative `covDerivOfField` of the library;
* `metricNabla0S_scaleMetric_apply`, `metricNabla0S_pullback_apply`: invariance under scaling
  of the metric and naturality under diffeomorphisms;
* **`parabolicSolitonTensor_axis_nabla`**: the identity above. -/
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.EternalFlow
open BryantVerification.VectorTransport BryantVerification.TensorChart
open DifferentialGeometry.CheegerGromovCompactness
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

omit [SigmaCompactSpace M] in
/-- The covariant derivative of a two-tensor field is its first covariant derivative in the
sense of the library. -/
theorem metricNabla0S_eq_covDeriv_one (q : SmoothRiemannianMetric I₃ M) (A : T₂) (x : M)
    (vs : Fin 3 → TangentSpace I₃ x) :
    metricNabla0S q A x vs = covDerivOfField q A 1 x vs := by
  rw [covDerivOfField_succ, metricCovDerivStep_apply]
  rfl

omit [SigmaCompactSpace M] in
/-- The covariant derivative does not change under a scaling of the metric. -/
theorem metricNabla0S_scaleMetric_apply (q : SmoothRiemannianMetric I₃ M) (c : ℝ) (hc : 0 < c)
    (A : T₂) (x : M) (vs : Fin 3 → TangentSpace I₃ x) :
    metricNabla0S (scaleMetric c hc q) A x vs = metricNabla0S q A x vs := by
  rw [metricNabla0S_eq_covDeriv_one, metricNabla0S_eq_covDeriv_one, covDerivOfField_succ,
    covDerivOfField_succ, metricCovDerivStep_scaleMetric]
  rfl

omit [SigmaCompactSpace M] in
/-- Naturality of the covariant derivative under a diffeomorphism. -/
theorem metricNabla0S_pullback_apply (q : SmoothRiemannianMetric I₃ M) (φ : M ≃ₘ⟮I₃,I₃⟯ M)
    (A : T₂) (x : M) (vs : Fin 3 → TangentSpace I₃ x) :
    metricNabla0S (Diffeomorph.pullbackMetricCross q φ) (pullbackTensor02FieldCross φ A) x vs =
      metricNabla0S q A (φ x) (fun i => mfderiv I₃ I₃ φ x (vs i)) := by
  rw [metricNabla0S_eq_covDeriv_one, metricNabla0S_eq_covDeriv_one]
  exact covDerivOfField_pullbackCross q φ (pullbackTensor02FieldCross φ A) A
    (pullbackTensor02FieldCross_apply φ A) 1 x vs

omit [SigmaCompactSpace M] in
/-- **The static equation along the axis in the parabolic normalization**: the covariant
derivative of the parabolic tensor along the normalized axis is `-(√L)⁻¹` times the
Lichnerowicz Laplacian plus the two Ricci terms. -/
theorem parabolicSolitonTensor_axis_nabla (flow : EternalRicciFlow g f) (H : T₂)
    (hH : tensorDriftField g f H = 0) {L : ℝ} (hl : 0 < L) (t : ℝ) (x : M)
    (v w : TangentSpace I₃ x) :
    metricNabla0S (normalizedSolitonMetric flow L hl t) (parabolicSolitonTensor flow L H t) x
        (Fin.cons (normalizedSolitonAxis flow L t x) (vec2 v w)) =
      -(Real.sqrt L)⁻¹ *
        (tensorLichnerowiczAt (normalizedSolitonMetric flow L hl t)
            (parabolicSolitonTensor flow L H t) x v w +
          parabolicSolitonTensor flow L H t x
            (vec2 (ricciSharp (normalizedSolitonMetric flow L hl t) x v) w) +
          parabolicSolitonTensor flow L H t x
            (vec2 v (ricciSharp (normalizedSolitonMetric flow L hl t) x w))) := by
  classical
  obtain ⟨φ, hφ⟩ : ∃ φ : M ≃ₘ⟮I₃,I₃⟯ M, φ = flow.phi (L*t) := ⟨_, rfl⟩
  have hLi : 0 < L⁻¹ := inv_pos.mpr hl
  have hmetric : normalizedSolitonMetric flow L hl t =
      scaleMetric L⁻¹ hLi (Diffeomorph.pullbackMetricCross g φ) := by
    unfold normalizedSolitonMetric
    rw [flow.metric_pullback, ← Diffeomorph.pullbackMetricCross_eq_pullbackMetric, hφ]
  have htensor : parabolicSolitonTensor flow L H t = L⁻¹ • pullbackTensor02FieldCross φ H := by
    unfold parabolicSolitonTensor
    rw [hφ]
  have haxis : normalizedSolitonAxis flow L t x =
      Real.sqrt L • pullbackVector φ (potentialGradientSection g f) x := by
    rw [hφ]
    rfl
  have hgrad : potentialGradientSection g f (φ x) = -(gradG g f (φ x)) := by
    change gradFun g (paperPotential f) (φ x) = -gradFun g f (φ x)
    exact paperPotential_gradient (φ x)
  have hk := congrArg (fun T : T₂ => T (φ x)
    (vec2 (mfderiv I₃ I₃ φ x v) (mfderiv I₃ I₃ φ x w))) hH
  change roughLap0SField g H (φ x) (vec2 (mfderiv I₃ I₃ φ x v) (mfderiv I₃ I₃ φ x w)) -
      metricNabla0S g H (φ x) (Fin.cons (gradG g f (φ x))
        (vec2 (mfderiv I₃ I₃ φ x v) (mfderiv I₃ I₃ φ x w))) -
      2*curvatureActionField g H (φ x)
        (vec2 (mfderiv I₃ I₃ φ x v) (mfderiv I₃ I₃ φ x w)) = 0 at hk
  -- the left-hand side
  have hslots : (fun i => mfderiv I₃ I₃ φ x
      ((Fin.cons (Real.sqrt L • pullbackVector φ (potentialGradientSection g f) x)
        (vec2 v w) : Fin 3 → TangentSpace I₃ x) i)) =
      Fin.cons (-(Real.sqrt L) • gradG g f (φ x))
        (vec2 (mfderiv I₃ I₃ φ x v) (mfderiv I₃ I₃ φ x w)) := by
    funext i
    fin_cases i
    · change mfderiv I₃ I₃ φ x (Real.sqrt L • pullbackVector φ (potentialGradientSection g f) x) =
        -(Real.sqrt L) • gradG g f (φ x)
      rw [map_smul, pullbackVector_transport, hgrad, smul_neg, neg_smul]
    · rfl
    · rfl
  have hlin := Tensor0SSpace.map_update_smul (metricNabla0S g H (φ x))
    (Fin.cons (gradG g f (φ x)) (vec2 (mfderiv I₃ I₃ φ x v) (mfderiv I₃ I₃ φ x w))) 0
    (-(Real.sqrt L)) (gradG g f (φ x))
  rw [Fin.update_cons_zero, Fin.update_cons_zero] at hlin
  have hleft : metricNabla0S (normalizedSolitonMetric flow L hl t)
      (parabolicSolitonTensor flow L H t) x
        (Fin.cons (normalizedSolitonAxis flow L t x) (vec2 v w)) =
      L⁻¹ * (-(Real.sqrt L) * metricNabla0S g H (φ x) (Fin.cons (gradG g f (φ x))
        (vec2 (mfderiv I₃ I₃ φ x v) (mfderiv I₃ I₃ φ x w)))) := by
    rw [hmetric, htensor, haxis, metricNabla0S_scaleMetric_apply, metricNabla0S_smul]
    change L⁻¹ * metricNabla0S (Diffeomorph.pullbackMetricCross g φ)
      (pullbackTensor02FieldCross φ H) x _ = _
    rw [metricNabla0S_pullback_apply, hslots, hlin]
    rfl
  -- the right-hand side
  have hlich : tensorLichnerowiczAt (normalizedSolitonMetric flow L hl t)
      (parabolicSolitonTensor flow L H t) x v w =
      tensorLichnerowiczAt g H (φ x) (mfderiv I₃ I₃ φ x v) (mfderiv I₃ I₃ φ x w) := by
    rw [hmetric, htensor, tensorLichnerowiczAt_scale, tensorLichnerowiczAt_pullback]
  have hric : ∀ u : TangentSpace I₃ x, mfderiv I₃ I₃ φ x
      (ricciSharp (normalizedSolitonMetric flow L hl t) x u) =
      L • ricciSharp g (φ x) (mfderiv I₃ I₃ φ x u) := by
    intro u
    rw [hmetric, DifferentialGeometry.Geometry.Curvature.ricciSharp_scaleMetric, inv_inv]
    change mfderiv I₃ I₃ φ x (L • ricciSharp (Diffeomorph.pullbackMetricCross g φ) x u) = _
    rw [map_smul, ricciSharp_pullbackMetricCross]
  have hP1 : parabolicSolitonTensor flow L H t x
      (vec2 (ricciSharp (normalizedSolitonMetric flow L hl t) x v) w) =
      H (φ x) (vec2 (ricciSharp g (φ x) (mfderiv I₃ I₃ φ x v)) (mfderiv I₃ I₃ φ x w)) := by
    rw [htensor]
    change L⁻¹ * pullbackTensor02FieldCross φ H x _ = _
    rw [pullbackTensor_pair, hric]
    have h1 := tensor_vec2_sum_left (I := I₃) ({0} : Finset (Fin 1)) (H (φ x)) (fun _ => L)
      (fun _ => ricciSharp g (φ x) (mfderiv I₃ I₃ φ x v)) (mfderiv I₃ I₃ φ x w)
    simp only [Finset.sum_singleton] at h1
    rw [h1]
    field_simp
  have hP2 : parabolicSolitonTensor flow L H t x
      (vec2 v (ricciSharp (normalizedSolitonMetric flow L hl t) x w)) =
      H (φ x) (vec2 (mfderiv I₃ I₃ φ x v) (ricciSharp g (φ x) (mfderiv I₃ I₃ φ x w))) := by
    rw [htensor]
    change L⁻¹ * pullbackTensor02FieldCross φ H x _ = _
    rw [pullbackTensor_pair, hric]
    have h1 := tensor_vec2_sum_right (I := I₃) ({0} : Finset (Fin 1)) (H (φ x)) (fun _ => L)
      (mfderiv I₃ I₃ φ x v) (fun _ => ricciSharp g (φ x) (mfderiv I₃ I₃ φ x w))
    simp only [Finset.sum_singleton] at h1
    rw [h1]
    field_simp
  rw [hleft, hlich, hP1, hP2]
  unfold tensorLichnerowiczAt
  have hsq : Real.sqrt L * Real.sqrt L = L := Real.mul_self_sqrt hl.le
  have hsqrt : Real.sqrt L ≠ 0 := (Real.sqrt_pos.mpr hl).ne'
  have hinv : L⁻¹ * Real.sqrt L = (Real.sqrt L)⁻¹ := by
    calc L⁻¹ * Real.sqrt L = (Real.sqrt L * Real.sqrt L)⁻¹ * Real.sqrt L := by rw [hsq]
      _ = (Real.sqrt L)⁻¹ := by rw [mul_inv, mul_assoc, inv_mul_cancel₀ hsqrt, mul_one]
  have hk' : metricNabla0S g H (φ x) (Fin.cons (gradG g f (φ x))
      (vec2 (mfderiv I₃ I₃ φ x v) (mfderiv I₃ I₃ φ x w))) =
      roughLap0SField g H (φ x) (vec2 (mfderiv I₃ I₃ φ x v) (mfderiv I₃ I₃ φ x w)) -
        2*curvatureActionField g H (φ x)
          (vec2 (mfderiv I₃ I₃ φ x v) (mfderiv I₃ I₃ φ x w)) := by linarith
  rw [hk']
  linear_combination (-(roughLap0SField g H (φ x)
      (vec2 (mfderiv I₃ I₃ φ x v) (mfderiv I₃ I₃ φ x w)) -
    2*curvatureActionField g H (φ x)
      (vec2 (mfderiv I₃ I₃ φ x v) (mfderiv I₃ I₃ φ x w)))) * hinv

end BryantVerification.Killing
