import BryantSymmetry.SolitonTensorHeatNaturality
import BryantSymmetry.EternalVectorPDE
import DifferentialGeometry.Analysis.Calculus.Multilinear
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
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace I₃ x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace I₃ x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))

omit [SigmaCompactSpace M] in
private theorem pullback_slot_rate (flow : EternalRicciFlow g f) (hs : gradientRicciSoliton g f 0)
    (V : SmoothVectorField M) (x : M) (t : ℝ) :
    mfderiv I₃ I₃ (flow.phi t) x (deriv (fun s => pullbackVector (flow.phi s) V x) t) =
      LeviCivita g V (flow.phi t x) (gradFun g f (flow.phi t x)) +
      ricciSharp g (flow.phi t x) (V (flow.phi t x)) := by
  let y := flow.phi t x
  have h := (CovariantDerivative.torsion_eq_zero_iff (cov := LeviCivita g)).mp
    (LeviCivita_torsion_eq_zero g)
    ((potentialGradientSection g f).contMDiff.mdifferentiable (by simp) y)
    (V.contMDiff.mdifferentiable (by simp) y)
  have hx : gradFun g f y = -(potentialGradientSection g f y) := by
    change _ = -gradFun g (paperPotential f) y
    rw [paperPotential_gradient,neg_neg]
  rw [soliton_pullbackVector_derivative_transport_all_time]
  change -VectorField.mlieBracket I₃ (potentialGradientSection g f) V y = _
  rw [← h, potentialGradient_cov_eq_ricciSharp g f hs]
  change _ = LeviCivita g V y (gradFun g f y) + _
  rw [hx,map_neg]
  abel

omit [SigmaCompactSpace M] in
private theorem scalar_along_generator (flow : EternalRicciFlow g f) (u : M → ℝ)
    (hu : ContMDiff I₃ 𝓘(ℝ) ∞ u) (x : M) (t : ℝ) :
    HasDerivAt (fun s => u (flow.phi s x))
      (mvfderiv (I := I₃) u (flow.phi t x) (gradFun g f (flow.phi t x))) t := by
  have h := (hu.mdifferentiableAt (by simp)).hasMFDerivAt.comp t (flow.phi_generator t x)
  have hd := (hasMFDerivAt_iff_hasFDerivAt.mp h).hasDerivAt
  apply hd.congr_deriv
  rw [mvfderiv_real_eq_mfderiv]
  change mfderiv I₃ 𝓘(ℝ) u _ ((1:ℝ) • _) = _
  rw [one_smul]
  rfl

omit [SigmaCompactSpace M] in
private theorem pullback_family_diff (flow : EternalRicciFlow g f) (A : T₂) (x : M) (t : ℝ) :
    DifferentiableAt ℝ (fun s => (tensor0SSpaceFiberContinuousLinearEquiv (I := I₃) 2 x)
      (pullbackTensor02FieldCross (flow.phi s) A x)) t := by
  apply ContinuousMultilinearMap.differentiableAt_of_basis_eval (coordinateFrameAtToBasis (I := I₃) x)
  intro m
  let b := coordinateFrameAtToBasis (I := I₃) x
  let γ := fun s : ℝ => flow.phi s x
  have hγ : ContMDiff 𝓘(ℝ) I₃ ∞ γ := flow.phi_smooth.comp (contMDiff_id.prodMk contMDiff_const)
  have hd := TensorMultilinear.contMDiffWithinAt_section_apply_base 2 γ (hγ t).contMDiffWithinAt
    (fun s => A (γ s)) (((A.contMDiff.comp hγ) t).contMDiffWithinAt (s := univ))
    (fun (i : Fin 2) s => mfderiv I₃ I₃ (flow.phi s) x (b (m i)))
    (fun i => ((differentialFamily_vector_smooth (fun s y => flow.phi s y)
      flow.phi_smooth x (b (m i))) t).contMDiffWithinAt)
  exact (contMDiffAt_iff_contDiffAt.mp (contMDiffWithinAt_univ.mp hd)).differentiableAt (by simp)

omit [SigmaCompactSpace M] in
/-- Actual time derivative on fixed tangent slots, without restricting the
origin of the soliton clock. -/
theorem solitonTensor_pullback_heat (flow : EternalRicciFlow g f) (hs : gradientRicciSoliton g f 0)
    (A : T₂) (hA : tensorDriftField g f A = 0) (t : ℝ) (x : M) (v w : TangentSpace I₃ x) :
    HasDerivAt (fun s => pullbackTensor02FieldCross (flow.phi s) A x (vec2 v w))
      (tensorLichnerowiczAt (flow.solution.base.metric t) (pullbackTensor02FieldCross (flow.phi t) A)
        x v w) t := by
  classical
  let y := flow.phi t x
  let D := mfderiv I₃ I₃ (flow.phi t) x
  let z := vec2 v w
  let V (i : Fin 2) : SmoothVectorField M :=
    (ContMDiffSection.exists_eq_at (I := I₃) (F := Model 3) (V := TangentSpace I₃)
      (n := (⊤:ℕ∞)) y (D (z i))).choose
  have hV (i) : V i y = D (z i) := (ContMDiffSection.exists_eq_at
    (I := I₃) (F := Model 3) (V := TangentSpace I₃) (n := (⊤:ℕ∞)) y (D (z i))).choose_spec
  let u (i : Fin 2) (s : ℝ) := pullbackVector (flow.phi s) (V i) x
  have hu (i) : u i t = z i := by
    apply ((flow.phi t).mfderivToContinuousLinearEquiv (by decide : (∞:ℕ∞ω)≠0) x).injective
    change D (u i t) = D (z i)
    exact (pullbackVector_transport _ _ _).trans (hV i)
  let F (s : ℝ) := (tensor0SSpaceFiberContinuousLinearEquiv (I := I₃) 2 x)
    (pullbackTensor02FieldCross (flow.phi s) A x)
  have hd := pullback_family_diff flow A x t
  change DifferentiableAt ℝ F t at hd
  let G := fun q : M => A q (fun i => V i q)
  have hg : ContMDiff I₃ 𝓘(ℝ) ∞ G := TensorMultilinear.contMDiff_tensor0SField_apply A V
  have h := hd.hasDerivAt.continuousMultilinearMap_apply (fun i =>
    ((soliton_pullbackVector_contDiff_time flow (V i) x).differentiable (by simp) t).hasDerivAt)
  change HasDerivAt (fun s => F s (fun i => u i s))
    (deriv F t (fun i => u i t) + ∑ i, F t (Function.update (fun j => u j t) i (deriv (u i) t))) t at h
  have hval (s : ℝ) : F s (fun i => u i s) = G (flow.phi s x) := by
    change pullbackTensor02FieldCross (flow.phi s) A x _ = _
    rw [pullbackTensor02FieldCross_apply]
    simp only [u,pullbackVector_transport,G]
  simp_rw [hval] at h
  have hsum := h.unique (scalar_along_generator flow G hg x t)
  simp only [hu] at hsum
  let c (i : Fin 2) := LeviCivita g (V i) y (gradFun g f y)
  let b (i : Fin 2) := ricciSharp g y (V i y)
  let slots := fun i => V i y
  have hslot (i : Fin 2) : F t (Function.update z i (deriv (u i) t)) =
      A y (Function.update slots i (c i)) + A y (Function.update slots i (b i)) := by
    change pullbackTensor02FieldCross (flow.phi t) A x _ = _
    rw [pullbackTensor02FieldCross_apply,← (A y).map_update_add]
    apply congrArg (fun vs => A y vs)
    funext j
    by_cases hj : j=i
    · subst j
      simp only [Function.update_self]
      exact pullback_slot_rate flow hs (V i) x t
    · simp only [Function.update_of_ne hj,slots,hV]
      rfl
  have hn := nabla0SFun_eval_smooth_slots (metricCov g) (gradG g f) V A y
  have hk := congrArg (fun T : T₂ => T y slots) hA
  change roughLap0SField g A y slots - metricNabla0S g A y (Fin.cons (gradG g f y) slots)
      - 2*curvatureActionField g A y slots = 0 at hk
  rw [metricNabla0S_apply, totalNabla0SFun_apply_section 2 (metricCov g) (gradG g f)] at hk
  change roughLap0SField g A y slots - nabla0SFun 2 (metricCov g) (gradG g f) A y (fun i => V i y) - 2*curvatureActionField g A y slots = 0 at hk
  rw [hn] at hk
  change roughLap0SField g A y slots - (mvfderiv (I := I₃) G y (gradFun g f y) -
    ∑ i, A y (Function.update slots i (c i))) - 2*curvatureActionField g A y slots = 0 at hk
  simp_rw [hslot] at hsum
  rw [Finset.sum_add_distrib] at hsum
  have hout := hd.hasDerivAt.continuousMultilinearMap_apply (fun i => hasDerivAt_const t (z i))
  have hzero : (∑ i, F t (Function.update z i 0)) = 0 :=
    Finset.sum_eq_zero fun i _ => (F t).map_coord_zero i (Function.update_self i 0 z)
  rw [hzero,add_zero] at hout
  apply hout.congr_deriv
  rw [flow.metric_pullback,← Diffeomorph.pullbackMetricCross_eq_pullbackMetric,tensorLichnerowiczAt_pullback]
  have hslots : slots = vec2 (D v) (D w) := by funext i; fin_cases i <;> exact hV _
  have hleft : Function.update slots 0 (b 0) = vec2 (ricciSharp g y (D v)) (D w) := by
    rw [hslots]; unfold b; rw [hV]; funext i; fin_cases i <;> rfl
  have hright : Function.update slots 1 (b 1) = vec2 (D v) (ricciSharp g y (D w)) := by
    rw [hslots]; unfold b; rw [hV]; funext i; fin_cases i <;> rfl
  have hder : deriv F t z = roughLap0SField g A y slots - 2*curvatureActionField g A y slots -
      ∑ i, A y (Function.update slots i (b i)) := by linarith only [hsum,hk]
  rw [Fin.sum_univ_two,hleft,hright,hslots] at hder
  change deriv F t z = roughLap0SField g A y (vec2 (D v) (D w)) -
    2*curvatureActionField g A y (vec2 (D v) (D w)) -
    A y (vec2 (ricciSharp g y (D v)) (D w)) - A y (vec2 (D v) (ricciSharp g y (D w)))
  linarith only [hder]

omit [SigmaCompactSpace M] in
theorem parabolicSolitonTensor_heat (flow : EternalRicciFlow g f) (hs : gradientRicciSoliton g f 0)
    (A : T₂) (hA : tensorDriftField g f A = 0) {L : ℝ} (hl : 0 < L)
    (t : ℝ) (x : M) (v w : TangentSpace I₃ x) :
    HasDerivAt (fun s => parabolicSolitonTensor flow L A s x (vec2 v w))
      (tensorLichnerowiczAt (normalizedSolitonMetric flow L hl t)
        (parabolicSolitonTensor flow L A t) x v w) t := by
  have hd := ((solitonTensor_pullback_heat flow hs A hA (L*t) x v w).comp t
    ((hasDerivAt_id t).const_mul L)).const_mul L⁻¹
  apply hd.congr_deriv
  unfold normalizedSolitonMetric parabolicSolitonTensor
  rw [tensorLichnerowiczAt_scale]
  field_simp

end BryantVerification.Killing
