import BryantSymmetry.GradientDriftCommutation
import BryantSymmetry.TensorDecayClass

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

/-- The covariant derivative commutes with a permutation of the slots. -/
theorem metricNabla0S_domDomCongr (g : SmoothRiemannianMetric (model 3) M) {s : ℕ}
    (e : Equiv.Perm (Fin s)) (A : Tensor0SField (I := model 3) (M := M) (n := ∞) s) :
    metricNabla0S g (Tensor0SField.domDomCongr ∞ e A) =
      Tensor0SField.domDomCongr ∞ (frontExtendEquiv e) (metricNabla0S g A) := by
  apply DFunLike.ext
  intro x
  exact totalNabla0SFun_domDomCongr (metricCov g) e A x

/-- The weighted rough Laplacian of a two-tensor in an orthonormal basis. -/
theorem weightedRoughLaplacian_two_apply (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2) (x : M)
    {Idx : Type*} [Fintype Idx] [DecidableEq Idx]
    (basis : Module.Basis Idx ℝ (TangentSpace (model 3) x))
    (horth : ∀ i j, g.inner x (basis i) (basis j) = if i = j then (1 : ℝ) else 0)
    (u v : TangentSpace (model 3) x) :
    weightedRoughLaplacian0S g f A x (vec2 u v) =
      (∑ i, metricNabla0S g (metricNabla0S g A) x (vec4 (basis i) (basis i) u v)) -
        metricNabla0S g A x (vec3 (gradFun g f x) u v) := by
  change metricTraceFirstTwo0STensor g (metricNabla0S g (metricNabla0S g A) x) (vec2 u v) -
    metricNabla0S g A x (Fin.cons (gradFun g f x) (vec2 u v)) = _
  rw [metricTrace_orthonormal g x basis horth]
  have hc1 (i : Idx) : (Fin.cons (basis i) (Fin.cons (basis i) (vec2 u v)) :
      Fin 4 → TangentSpace (model 3) x) = vec4 (basis i) (basis i) u v := by
    funext q
    fin_cases q <;> rfl
  have hc2 : (Fin.cons (gradFun g f x) (vec2 u v) : Fin 3 → TangentSpace (model 3) x) =
      vec3 (gradFun g f x) u v := by
    funext q
    fin_cases q <;> rfl
  simp_rw [hc1]
  rw [hc2]

/-- The operator `T` commutes with the transposition of a two-tensor. -/
theorem tensorDriftAt_swap (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2) (x : M)
    (u v : TangentSpace (model 3) x) :
    tensorDriftAt g f (Tensor0SField.domDomCongr ∞ (Equiv.swap (0 : Fin 2) 1) A) x
        (vec2 u v) = tensorDriftAt g f A x (vec2 v u) := by
  classical
  let B := smoothOrthoFrameBasis g x
  have hB : ∀ i j, g.inner x (B i) (B j) = if i = j then (1 : ℝ) else 0 := by
    intro i j
    simp only [B, smoothOrthoFrameBasis_apply]
    exact smoothOrthoFrame_orthonormal_at_center g x i j
  let e := Equiv.swap (0 : Fin 2) 1
  let SA := Tensor0SField.domDomCongr ∞ e A
  have hn1 : metricNabla0S g SA =
      Tensor0SField.domDomCongr ∞ (frontExtendEquiv e) (metricNabla0S g A) :=
    metricNabla0S_domDomCongr g e A
  have hn2 : metricNabla0S g (metricNabla0S g SA) =
      Tensor0SField.domDomCongr ∞ (frontExtendEquiv (frontExtendEquiv e))
        (metricNabla0S g (metricNabla0S g A)) := by
    rw [hn1, metricNabla0S_domDomCongr]
  have hRm04 : rm04RealizesConnection g (leviCivitaConnectionOfMetric g) (metricRm04 g) :=
    (metricCurvatureSections g).rm04Realizes
  have hPair : ∀ X Y Z W : TangentSpace (model 3) x,
      metricRm04At g x (vec4 X Y Z W) = metricRm04At g x (vec4 Z W X Y) :=
    rm04PairSymmAt_of_leviCivita_realizes g (metricRm04 g) hRm04 (x := x)
  have hv0 (a b : TangentSpace (model 3) x) : vec2 a b 0 = a := rfl
  have hv1 (a b : TangentSpace (model 3) x) : vec2 a b 1 = b := rfl
  have e2 (a b : TangentSpace (model 3) x) : (fun q : Fin 2 => vec2 a b (e q)) = vec2 b a := by
    funext q
    fin_cases q <;> rfl
  have e3 : (fun q : Fin 3 => vec3 (gradFun g f x) u v (frontExtendEquiv e q)) =
      vec3 (gradFun g f x) v u := by
    funext q
    fin_cases q <;> rfl
  have e4 (i : Fin (Module.finrank ℝ (Model 3))) :
      (fun q : Fin 4 => vec4 (B i) (B i) u v (frontExtendEquiv (frontExtendEquiv e) q)) =
        vec4 (B i) (B i) v u := by
    funext q
    fin_cases q <;> rfl
  have hlap : weightedRoughLaplacian0S g f SA x (vec2 u v) =
      weightedRoughLaplacian0S g f A x (vec2 v u) := by
    rw [weightedRoughLaplacian_two_apply g f SA x B hB u v,
      weightedRoughLaplacian_two_apply g f A x B hB v u, hn2, hn1]
    simp only [Tensor0SField.domDomCongr_apply, Tensor0SSpace.domDomCongr_apply, e3, e4]
  have hcurv : curvatureActionField g SA x (vec2 u v) =
      curvatureActionField g A x (vec2 v u) := by
    rw [curvatureActionField_apply g SA x B hB, curvatureActionField_apply g A x B hB]
    simp only [hv0, hv1]
    rw [Finset.sum_comm]
    apply Finset.sum_congr rfl
    intro j _
    apply Finset.sum_congr rfl
    intro i _
    rw [hPair u (B j) v (B i)]
    congr 1
    change (A x).domDomCongr e (vec2 (B j) (B i)) = _
    rw [Tensor0SSpace.domDomCongr_apply, e2]
  change weightedRoughLaplacian0S g f SA x (vec2 u v) -
      2 * curvatureActionField g SA x (vec2 u v) =
    weightedRoughLaplacian0S g f A x (vec2 v u) - 2 * curvatureActionField g A x (vec2 v u)
  rw [hlap, hcurv]

theorem tensorDriftField_add (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (A B : Tensor0SField (I := model 3) (M := M) (n := ∞) 2) :
    tensorDriftField g f (A + B) = tensorDriftField g f A + tensorDriftField g f B := by
  apply DFunLike.ext
  intro x
  apply sub_eq_zero.mp
  apply tensor02_eq_zero_of_basis (smoothOrthoFrameBasis g x)
  intro a b
  rw [Tensor0SSpace.sub_apply, sub_eq_zero]
  change tensorDriftAt g f (A + B) x _ =
    tensorDriftAt g f A x _ + tensorDriftAt g f B x _
  rw [tensorDriftAt_components, tensorDriftAt_components, tensorDriftAt_components]
  exact tensorDriftComponents_add g f A B x a b

/-- The metric dual of the vector drift is the weighted rough Laplacian of the dual. -/
theorem metricFlatTensor_vectorDriftField (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (W : SmoothVectorField M) :
    metricFlatTensor g (vectorDriftField g f W) =
      weightedRoughLaplacianField g f (metricFlatTensor g W) := by
  apply DFunLike.ext
  intro x
  apply tensor0SSpace_ext 1
  intro slots
  have hv : slots = fun _ : Fin 1 => slots 0 := by
    funext i
    fin_cases i
    rfl
  rw [hv, weightedRoughLap_flat_apply, metricFlatTensor_apply, vectorDriftField_apply]

/-- Brendle's intertwining identity on a steady gradient soliton: the operator `T` applied
to the Lie derivative of the metric along a smooth vector field is the Lie derivative of the
metric along the vector drift of the field. -/
theorem steady_tensorDrift_lie {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} (hs : gradientRicciSoliton g f 0) (W : SmoothVectorField M) :
    tensorDriftField g f (metricLieTensor g W) =
      metricLieTensor g (vectorDriftField g f W) := by
  let e := Equiv.swap (0 : Fin 2) 1
  let A := metricNabla0S g (metricFlatTensor g W)
  have hA : tensorDriftField g f A =
      metricNabla0S g (metricFlatTensor g (vectorDriftField g f W)) := by
    rw [metricFlatTensor_vectorDriftField]
    exact steady_tensorDrift_nabla_flat hs W
  have hS : tensorDriftField g f (Tensor0SField.domDomCongr ∞ e A) =
      Tensor0SField.domDomCongr ∞ e (tensorDriftField g f A) := by
    apply DFunLike.ext
    intro x
    apply tensor0SSpace_ext 2
    intro slots
    have hv : slots = vec2 (slots 0) (slots 1) := by
      funext i
      fin_cases i <;> rfl
    rw [hv]
    change tensorDriftAt g f (Tensor0SField.domDomCongr ∞ e A) x (vec2 (slots 0) (slots 1)) =
      (tensorDriftAt g f A x).domDomCongr e (vec2 (slots 0) (slots 1))
    rw [tensorDriftAt_swap, Tensor0SSpace.domDomCongr_apply]
    congr 1
    funext q
    fin_cases q <;> rfl
  change tensorDriftField g f (A + Tensor0SField.domDomCongr ∞ e A) =
    metricNabla0S g (metricFlatTensor g (vectorDriftField g f W)) +
      Tensor0SField.domDomCongr ∞ e
        (metricNabla0S g (metricFlatTensor g (vectorDriftField g f W)))
  rw [tensorDriftField_add, hS, hA]

/-- The Lie derivative tensor is symmetric. -/
theorem metricLieTensor_symm (g : SmoothRiemannianMetric (model 3) M)
    (W : SmoothVectorField M) (x : M) (v w : TangentSpace (model 3) x) :
    metricLieTensor g W x (vec2 v w) = metricLieTensor g W x (vec2 w v) := by
  rw [metricLieTensor_apply, metricLieTensor_apply, cartan_formula_for_lie_deriv_metric,
    cartan_formula_for_lie_deriv_metric]
  have h1 := g.symm x v (LeviCivita g W x w)
  have h2 := g.symm x w (LeviCivita g W x v)
  linarith

theorem metricLieTensor_eq_zero_of_field_eq_zero (g : SmoothRiemannianMetric (model 3) M)
    (V : SmoothVectorField M) (hV : V = 0) : metricLieTensor g V = 0 := by
  apply DFunLike.ext
  intro x
  apply tensor0SSpace_ext 2
  intro slots
  have hv : slots = vec2 (slots 0) (slots 1) := by
    funext i
    fin_cases i <;> rfl
  rw [hv, metricLieTensor_apply, hV]
  have hz : killingDeformation g (0 : SmoothVectorField M) = 0 := map_zero _
  exact congrArg (fun B => B x (slots 0) (slots 1)) hz

/-- A field with zero vector drift has a Lie derivative tensor in the kernel of `T`. -/
theorem steady_tensorDrift_lie_eq_zero {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} (hs : gradientRicciSoliton g f 0) (W : SmoothVectorField M)
    (hP : ∀ x, vectorDrift g f W x = 0) :
    tensorDriftField g f (metricLieTensor g W) = 0 := by
  rw [steady_tensorDrift_lie hs W]
  apply metricLieTensor_eq_zero_of_field_eq_zero
  ext x
  rw [vectorDriftField_apply, hP x]
  rfl

/-- Consumer form: the Lie derivative tensor of a field with zero drift is a symmetric
element of the kernel of `T`. -/
theorem steady_lie_tensor_mem_symmetric_kernel {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} (hs : gradientRicciSoliton g f 0) (W : SmoothVectorField M)
    (hP : ∀ x, vectorDrift g f W x = 0) :
    metricLieTensor g W ∈ tensorDriftKernel g f ⊓ symmetricTensorSubmodule := by
  refine ⟨?_, fun x v w => metricLieTensor_symm g W x v w⟩
  exact (tensorDriftField_eq_zero_iff g f _).mp (steady_tensorDrift_lie_eq_zero hs W hP)

end BryantVerification.Killing
