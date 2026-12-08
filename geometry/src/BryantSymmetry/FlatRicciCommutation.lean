import BryantSymmetry.KillingBochner
import DifferentialGeometry.Geometry.Metric.RicciSoliton.WeightedRicci
import DifferentialGeometry.Geometry.Connection.MetricTrace.CovariantDerivative

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RicciIdentity
open DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.PDE.RicciFlow
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
private local instance : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩

/-- The permutation of four slots which moves the first slot to the last place. -/
def lastSlotFirst : Equiv.Perm (Fin 4) where
  toFun := ![1, 2, 3, 0]
  invFun := ![3, 0, 1, 2]
  left_inv := by decide
  right_inv := by decide

/-- The curvature tensor with a vector field inserted in the last slot. -/
def curvatureLastSlotField (g : SmoothRiemannianMetric (model 3) M)
    (W : SmoothVectorField M) :
    Tensor0SField (I := model 3) (M := M) (n := ∞) 3 :=
  partialEval0SField (Tensor0SField.domDomCongr ∞ lastSlotFirst (metricRm04 g)) W

theorem curvatureLastSlotField_apply (g : SmoothRiemannianMetric (model 3) M)
    (W : SmoothVectorField M) (x : M) (X Y Z : TangentSpace (model 3) x) :
    curvatureLastSlotField g W x (vec3 X Y Z) = metricRm04 g x (vec4 X Y Z (W x)) := by
  rw [curvatureLastSlotField, partialEval0SField_apply, tensor0S_curry_apply_cons,
    Tensor0SField.domDomCongr_apply, Tensor0SSpace.domDomCongr_apply]
  congr 1
  funext q
  fin_cases q <;> rfl

/-- The curvature of the metric dual of a vector is the curvature with that vector in the
last slot. -/
theorem metricRm13_flat_apply (g : SmoothRiemannianMetric (model 3) M)
    (W : SmoothVectorField M) (x : M) (X Y Z : TangentSpace (model 3) x) :
    metricRm13 g x (metricFlatTensor g W x) (vec3 X Y Z) =
      metricRm04 g x (vec4 X Y Z (W x)) := by
  rw [metricRm13_apply, metricRm13At_eq_riemannCurvatureAt,
    DifferentialGeometry.Geometry.Curvature.CovariantDerivative.riemannCurvatureAt_apply_const,
    connectionRiemannCurvatureField_tangentConst_eq_riemannOp
      (hcov := leviCivita_contMDiffCovariantDerivativeLocally g)]
  change g.inner x (W x) (riemannOp (LeviCivita g) x X Y Z) =
    metricRm04StandardAt g x X Y Z (W x)
  rw [rm04_eq_inner_riem]

/-- The Ricci identity for the metric dual of a smooth vector field. -/
theorem flat_second_nabla_comm (g : SmoothRiemannianMetric (model 3) M)
    (W : SmoothVectorField M) (x : M) (X Y Z : TangentSpace (model 3) x) :
    metricNabla0S g (metricNabla0S g (metricFlatTensor g W)) x (vec3 X Y Z) -
        metricNabla0S g (metricNabla0S g (metricFlatTensor g W)) x (vec3 Y X Z) =
      -metricRm04 g x (vec4 X Y Z (W x)) := by
  let A := metricFlatTensor g W
  let nA := metricNabla0S g A
  let nnA := metricNabla0S g nA
  have h1 : TotalNabla0SRealizes 1 (metricCov g) A nA := totalNabla0S_realizes _ _ _ _
  have h2 : TotalNabla0SRealizes 2 (metricCov g) nA nnA := totalNabla0S_realizes _ _ _ _
  have hr : Nabla20SRealizesAt 1 (metricCov g) A nA x (nnA x) :=
    ⟨fun y X slots => h1 X y slots, fun X slots => h2 X x slots⟩
  have hc := tensor0S_ricciIdentity_of_leviCivita g (metricRm13 g)
    A nA (A x) (nA x) (nnA x) (metricCurvatureSections g).rm13Realizes rfl rfl hr
  have hslot : oneFormAtSlot0S (A x) (fun _ : Fin 1 => Z) 0 = A x := by
    apply tensor0SSpace_ext 1
    intro slots
    have hv : slots = fun _ : Fin 1 => slots 0 := by funext i; fin_cases i; rfl
    rw [hv, oneFormAtSlot0S_apply]
    congr 1
    funext i; fin_cases i; rfl
  have hh := hc X Y (fun _ : Fin 1 => Z)
  rw [metricTraceInput_one_eq_vec3, metricTraceInput_one_eq_vec3] at hh
  simp only [curvatureAction0SAt, Fin.sum_univ_one, hslot] at hh
  rw [metricRm13_flat_apply g W x X Y Z] at hh
  exact hh

/-- The same identity as an equality of smooth tensor fields. -/
theorem flat_second_nabla_comm_field (g : SmoothRiemannianMetric (model 3) M)
    (W : SmoothVectorField M) :
    metricNabla0S g (metricNabla0S g (metricFlatTensor g W)) +
        (-1 : ℝ) • Tensor0SField.domDomCongr ∞ (Equiv.swap (0 : Fin 3) 1)
          (metricNabla0S g (metricNabla0S g (metricFlatTensor g W))) =
      (-1 : ℝ) • curvatureLastSlotField g W := by
  apply ContMDiffSection.ext
  intro x
  apply tensor0SSpace_ext 3
  intro slots
  have hslots : slots = vec3 (slots 0) (slots 1) (slots 2) := by
    funext q
    fin_cases q <;> rfl
  rw [hslots]
  change metricNabla0S g (metricNabla0S g (metricFlatTensor g W)) x
        (vec3 (slots 0) (slots 1) (slots 2)) +
      (-1 : ℝ) * (metricNabla0S g (metricNabla0S g (metricFlatTensor g W)) x).domDomCongr
        (Equiv.swap (0 : Fin 3) 1) (vec3 (slots 0) (slots 1) (slots 2)) =
    (-1 : ℝ) * curvatureLastSlotField g W x (vec3 (slots 0) (slots 1) (slots 2))
  rw [Tensor0SSpace.domDomCongr_apply, curvatureLastSlotField_apply]
  have hswap : (fun q : Fin 3 => vec3 (slots 0) (slots 1) (slots 2)
      ((Equiv.swap (0 : Fin 3) 1) q)) = vec3 (slots 1) (slots 0) (slots 2) := by
    funext q
    fin_cases q <;> rfl
  rw [hswap]
  have hc := flat_second_nabla_comm g W x (slots 0) (slots 1) (slots 2)
  linarith

/-- The derivative of the Ricci identity: the commutator of the last two derivatives in the
third covariant derivative of the metric dual of a vector field. -/
theorem flat_third_nabla_comm (g : SmoothRiemannianMetric (model 3) M)
    (W : SmoothVectorField M) (x : M) (D X Y Z : TangentSpace (model 3) x) :
    metricNabla0S g (metricNabla0S g (metricNabla0S g (metricFlatTensor g W))) x
          (vec4 D X Y Z) -
        metricNabla0S g (metricNabla0S g (metricNabla0S g (metricFlatTensor g W))) x
          (vec4 D Y X Z) =
      -(metricNabla0S g (metricRm04 g) x (vec5 D X Y Z (W x)) +
        metricRm04 g x (vec4 X Y Z (LeviCivita g W x D))) := by
  let cov := metricCov g
  let A2 := metricNabla0S g (metricNabla0S g (metricFlatTensor g W))
  let A3 := metricNabla0S g A2
  let swapped := Tensor0SField.domDomCongr ∞ (Equiv.swap (0 : Fin 3) 1) A2
  let Rm04 := metricRm04 g
  let nablaRm04 := metricNabla0S g Rm04
  let rotatedRm := Tensor0SField.domDomCongr ∞ lastSlotFirst Rm04
  let nablaRotatedRm := Tensor0SField.domDomCongr ∞ (frontExtendEquiv lastSlotFirst) nablaRm04
  obtain ⟨Dsec, hDsec⟩ := ContMDiffSection.exists_eq_at
    (I := model 3) (F := Model 3) (V := TangentSpace (model 3)) (n := (⊤ : ℕ∞)) x D
  have hA2 : TotalNabla0SRealizes 3 cov A2 A3 := totalNabla0S_realizes _ _ _ _
  have hNablaRm : TotalNabla0SRealizes 4 cov Rm04 nablaRm04 := totalNabla0S_realizes _ _ _ _
  have hNablaRotated : TotalNabla0SRealizes 4 cov rotatedRm nablaRotatedRm :=
    totalNabla0SRealizes_domDomCongr cov lastSlotFirst Rm04 nablaRm04 hNablaRm
  have hfield : A2 + (-1 : ℝ) • swapped = (-1 : ℝ) • curvatureLastSlotField g W :=
    flat_second_nabla_comm_field g W
  have hder := congrArg (fun A => nabla0SFun 3 cov Dsec A x) hfield
  rw [nabla0SFun_add, nabla0SFun_smul, nabla0SFun_smul] at hder
  have hderEval := congrArg (fun A => A (vec3 X Y Z)) hder
  have hleft : nabla0SFun 3 cov Dsec A2 x (vec3 X Y Z) = A3 x (vec4 D X Y Z) := by
    have hreal := hA2 Dsec x (vec3 X Y Z)
    rw [hDsec] at hreal
    have hcons : Fin.cons D (vec3 X Y Z) = vec4 D X Y Z := by
      funext q
      fin_cases q <;> rfl
    rw [hcons] at hreal
    exact hreal.symm
  have hswap : nabla0SFun 3 cov Dsec swapped x (vec3 X Y Z) = A3 x (vec4 D Y X Z) := by
    have hperm := nabla0SFun_domDomCongr cov Dsec (Equiv.swap (0 : Fin 3) 1) A2 x
      (vec3 X Y Z)
    have hreal := hA2 Dsec x (vec3 Y X Z)
    rw [hDsec] at hreal
    have hswapSlots : (vec3 X Y Z) ∘ (Equiv.swap (0 : Fin 3) 1) = vec3 Y X Z := by
      funext q
      fin_cases q <;> rfl
    have hcons : Fin.cons D (vec3 Y X Z) = vec4 D Y X Z := by
      funext q
      fin_cases q <;> rfl
    rw [hcons] at hreal
    rw [hperm, hswapSlots]
    exact hreal.symm
  have hrightTensor := nabla_partialEval0S cov rotatedRm nablaRotatedRm hNablaRotated
    Dsec W x
  have hright := congrArg (fun A => A (vec3 X Y Z)) hrightTensor
  have hright' : nabla0SFun 3 cov Dsec (curvatureLastSlotField g W) x (vec3 X Y Z) =
      nablaRm04 x (vec5 D X Y Z (W x)) + Rm04 x (vec4 X Y Z (LeviCivita g W x D)) := by
    rw [hDsec] at hright
    rw [Tensor0SSpace.add_apply, freezeFirstTwoArgs0S_apply,
      tensor0S_curry_apply_cons] at hright
    dsimp only [nablaRotatedRm, rotatedRm] at hright
    rw [Tensor0SField.domDomCongr_apply, Tensor0SSpace.domDomCongr_apply,
      Tensor0SField.domDomCongr_apply, Tensor0SSpace.domDomCongr_apply] at hright
    have hfirstSlots : (fun q : Fin 5 => metricTraceInput D (W x) (vec3 X Y Z)
        (frontExtendEquiv lastSlotFirst q)) = vec5 D X Y Z (W x) := by
      funext q
      fin_cases q <;> rfl
    have hsecondSlots : (fun q : Fin 4 =>
        (Fin.cons ((cov (fun y : M => W y) x) D) (vec3 X Y Z) :
          Fin 4 → TangentSpace (model 3) x) (lastSlotFirst q)) =
        vec4 X Y Z ((cov (fun y : M => W y) x) D) := by
      funext q
      fin_cases q <;> rfl
    rw [hfirstSlots, hsecondSlots] at hright
    exact hright
  rw [Tensor0SSpace.add_apply, Tensor0SSpace.smul_apply, Tensor0SSpace.smul_apply] at hderEval
  rw [hleft, hswap, hright'] at hderEval
  simp only [smul_eq_mul, neg_one_mul] at hderEval
  change A3 x (vec4 D X Y Z) - A3 x (vec4 D Y X Z) =
    -(nablaRm04 x (vec5 D X Y Z (W x)) + Rm04 x (vec4 X Y Z (LeviCivita g W x D)))
  linarith

end BryantVerification.Killing
