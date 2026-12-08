import BryantSymmetry.SolitonTensorPullback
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

open DifferentialGeometry.CheegerGromovCompactness

/-- The covariant two-tensor Lichnerowicz operator, in the project's Rm convention. -/
def tensorLichnerowiczAt (q : SmoothRiemannianMetric I₃ M) (A : T₂) (x : M)
    (v w : TangentSpace I₃ x) : ℝ :=
  roughLap0SField q A x (vec2 v w) - 2*curvatureActionField q A x (vec2 v w) -
    A x (vec2 (ricciSharp q x v) w) - A x (vec2 v (ricciSharp q x w))

omit [SigmaCompactSpace M] in
theorem tensorLichnerowiczAt_pullback (g : SmoothRiemannianMetric I₃ M)
    (φ : M ≃ₘ⟮I₃,I₃⟯ M) (A : T₂) (x : M) (v w : TangentSpace I₃ x) :
    tensorLichnerowiczAt (Diffeomorph.pullbackMetricCross g φ) (pullbackTensor02FieldCross φ A) x v w =
      tensorLichnerowiczAt g A (φ x) (mfderiv I₃ I₃ φ x v) (mfderiv I₃ I₃ φ x w) := by
  classical
  let G := Diffeomorph.pullbackMetricCross g φ
  let P := pullbackTensor02FieldCross φ A
  let e := φ.mfderivToContinuousLinearEquiv (by decide : (∞ : ℕ∞ω) ≠ 0) x
  let D := mfderiv I₃ I₃ φ x
  have he (z : TangentSpace I₃ x) : e z = D z :=
    congrArg (fun L : TangentSpace I₃ x →L[ℝ] TangentSpace I₃ (φ x) => L z)
      (φ.mfderivToContinuousLinearEquiv_coe (by decide))
  obtain ⟨b,hb⟩ := exists_orthonormal_basis G x
  let B := b.map e.toLinearEquiv
  have hB (i j) : g.inner (φ x) (B i) (B j) = if i=j then 1 else 0 := by
    change g.inner (φ x) (e (b i)) (e (b j)) = _
    rw [he,he]
    exact hb i j
  have hstep (i) : B i = D (b i) := he _
  have hjet := covDerivOfField_pullbackCross g φ P A (pullbackTensor02FieldCross_apply φ A) 2 x
  have hlap : roughLap0SField G P x (vec2 v w) = roughLap0SField g A (φ x) (vec2 (D v) (D w)) := by
    change metricTraceFirstTwo0STensor G (covDerivOfField G P 2 x) _ =
      metricTraceFirstTwo0STensor g (covDerivOfField g A 2 (φ x)) _
    rw [metricTrace_orthonormal G x b hb,metricTrace_orthonormal g (φ x) B hB]
    apply Finset.sum_congr rfl
    intro i _
    rw [hjet]
    apply congrArg (fun vs => covDerivOfField g A 2 (φ x) vs)
    funext j
    fin_cases j <;> first | exact (hstep i).symm | rfl
  have hcurv : curvatureActionField G P x (vec2 v w) =
      curvatureActionField g A (φ x) (vec2 (D v) (D w)) := by
    rw [curvatureActionField_apply G P x b hb,curvatureActionField_apply g A (φ x) B hB]
    apply Finset.sum_congr rfl
    intro i _
    apply Finset.sum_congr rfl
    intro j _
    rw [show G=Diffeomorph.pullbackMetricCross g φ from rfl,metricRm04At_cross,
      show P=pullbackTensor02FieldCross φ A from rfl,pullbackTensor_pair,hstep,hstep]
    congr 1
  unfold tensorLichnerowiczAt
  rw [hlap,hcurv,pullbackTensor_pair,pullbackTensor_pair,
    ricciSharp_pullbackMetricCross,ricciSharp_pullbackMetricCross]

omit [T2Space M] [SigmaCompactSpace M] in
private theorem trace_scaled {k : ℕ} (c : ℝ) (hc : 0<c) (g : SmoothRiemannianMetric I₃ M)
    {x : M} (A : Tensor0SSpace (k+2) I₃ x) :
    metricTraceFirstTwo0STensor (scaleMetric c hc g) A = c⁻¹ • metricTraceFirstTwo0STensor g A := by
  apply ContinuousMultilinearMap.ext
  intro v
  change metricTraceFirstTwo0STensor (scaleMetric c hc g) A v = c⁻¹ * metricTraceFirstTwo0STensor g A v
  simp only [metricTraceFirstTwo0STensor_apply,metricTraceFirstTwo0SAt]
  rw [metricTracePair0SAt_scaleMetric]

omit [T2Space M] [SigmaCompactSpace M] in
private theorem trace_scaled_field {k : ℕ} (c : ℝ) (hc : 0<c) (g : SmoothRiemannianMetric I₃ M)
    (A : Tensor0SField (I := I₃) (M := M) (n := ∞) (k+2)) :
    metricTraceFirstTwoField (scaleMetric c hc g) A = c⁻¹ • metricTraceFirstTwoField g A := by
  exact DFunLike.ext _ _ fun x => trace_scaled c hc g (A x)

omit [SigmaCompactSpace M] in
private theorem scale_nabla {k : ℕ} (c : ℝ) (hc : 0<c) (g : SmoothRiemannianMetric I₃ M)
    (A : Tensor0SField (I := I₃) (M := M) (n := ∞) k) :
    metricNabla0S (scaleMetric c hc g) A = metricNabla0S g A := by
  apply DFunLike.ext
  intro x
  simp only [metricNabla0S_apply,metricCov,lcConn_scaleMetric]

omit [SigmaCompactSpace M] in
theorem tensorLichnerowiczAt_scale (c : ℝ) (hc : 0<c) (g : SmoothRiemannianMetric I₃ M)
    (A : T₂) (x : M) (v w : TangentSpace I₃ x) :
    tensorLichnerowiczAt (scaleMetric c hc g) (c • A) x v w = tensorLichnerowiczAt g A x v w := by
  let G := scaleMetric c hc g
  have hc2 : c*c⁻¹=1 := mul_inv_cancel₀ hc.ne'
  have hrough : roughLap0SField G (c • A) = roughLap0SField g A := by
    unfold roughLap0SField covDiv0SField
    simp only [G,scale_nabla,metricNabla0S_smul,trace_scaled_field,metricTraceFirstTwoField_smul,
      smul_smul,hc2,one_smul]
  let U (e : Equiv.Perm (Fin 6)) (g' : SmoothRiemannianMetric I₃ M) (A' : T₂) :=
    Tensor0SField.domDomCongr ∞ e (tensor0SFieldProduct ∞ (metricRm04 g') A')
  have hU (e : Equiv.Perm (Fin 6)) : U e G (c • A) = (c*c) • U e g A := by
    apply DFunLike.ext
    intro y
    apply ContinuousMultilinearMap.ext
    intro z
    let vs := fun i => z (e i)
    change tensor0SFieldProduct ∞ (metricRm04 G) (c • A) y vs =
      (c*c) * tensor0SFieldProduct ∞ (metricRm04 g) A y vs
    rw [tensor0SField_product_apply,tensor0SField_product_apply,metricRm_scale c hc g]
    change (c * metricRm04 g y _) * (c * A y _) = _
    ring
  have hcurv : curvatureActionField G (c • A) = curvatureActionField g A := by
    unfold curvatureActionField
    rw [show ∀ e, Tensor0SField.domDomCongr ∞ e (tensor0SFieldProduct ∞ (metricRm04 G) (c • A)) = _ from hU]
    simp only [G,trace_scaled_field,metricTraceFirstTwoField_smul,smul_smul]
    rw [show c*c*c⁻¹*c⁻¹=1 by field_simp,one_smul]
  have hl (b : ℝ) (u z : TangentSpace I₃ x) :
      A x (vec2 (b • u) z) = b * A x (vec2 u z) := by
    have h (s : TangentSpace I₃ x) : Function.update (vec2 u z) 0 s = vec2 s z := by funext i; fin_cases i <;> simp [vec2]
    rw [← h, (A x).map_update_smul, h]
    rfl
  have hr (b : ℝ) (u z : TangentSpace I₃ x) :
      A x (vec2 u (b • z)) = b * A x (vec2 u z) := by
    have h (s : TangentSpace I₃ x) : Function.update (vec2 u z) 1 s = vec2 u s := by funext i; fin_cases i <;> simp [vec2]
    rw [← h, (A x).map_update_smul, h]
    rfl
  unfold tensorLichnerowiczAt
  rw [hrough,hcurv,DifferentialGeometry.Geometry.Curvature.ricciSharp_scaleMetric]
  change _ - c * A x (vec2 (c⁻¹ • ricciSharp g x v) w) -
    c * A x (vec2 v (c⁻¹ • ricciSharp g x w)) = _
  rw [hl,hr]
  field_simp

end BryantVerification.Killing
