import BryantSymmetry.MetricLieTensor
import DifferentialGeometry.Geometry.Operator.Divergence
import DifferentialGeometry.Geometry.Connection.DivergenceCovariantTrace
import DifferentialGeometry.Geometry.Connection.MetricTrace.CovariantTwoTensor
import DifferentialGeometry.Geometry.Connection.RicciIdentity.OneForm.Realization
import DifferentialGeometry.Geometry.Curvature.Bochner.Tensor.Weitzenbock

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff BigOperators

namespace BryantVerification.Angular
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.Tensor.RicciIdentity
open DifferentialGeometry.Integral.DivergenceTheorem
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.DeTurck
open BryantVerification.Killing

set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {E H M : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [NeZero (Module.finrank ℝ E)]
  [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M]
  [I.Boundaryless]

abbrev SmoothTangent := Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯

def covVectorSection (g : SmoothRiemannianMetric I M) (W Y : SmoothTangent (I := I) (M := M)) :
    SmoothTangent (I := I) (M := M) :=
  ⟨fun x => LeviCivita g W x (Y x), by
    have hcov : CovariantDerivative.ContMDiffCovariantDerivative (LeviCivita g) ∞ := by
      simpa [LeviCivita] using leviCivitaConnectionOfMetric_contMDiffCovariantDerivative g
    intro x
    exact (hcov.contMDiffAt (m := ⊤) (W.contMDiff x) (by simp)).clm_bundle_apply
      (Y.contMDiff x)⟩

def divScalar (g : SmoothRiemannianMetric I M) (W : SmoothTangent (I := I) (M := M)) :
    C^∞⟮I, M; ℝ⟯ :=
  ⟨divergence (LeviCivita g) W, by
    simpa only [← LeviCivita_eq_leviCivitaConnectionOfMetric] using
      leviCivita_divergence_contMDiff g W⟩

def kornFlux (g : SmoothRiemannianMetric I M) (W : SmoothTangent (I := I) (M := M)) :
    SmoothTangent (I := I) (M := M) := covVectorSection g W W - divScalar g W • W

omit [FiniteDimensional ℝ E] [NeZero (Module.finrank ℝ E)] [T2Space M] [I.Boundaryless] in
theorem ortho_basis_repr (g : SmoothRiemannianMetric I M) (x : M)
    {Idx : Type*} [Fintype Idx] [DecidableEq Idx]
    (B : Module.Basis Idx ℝ (TangentSpace I x))
    (hB : ∀ i j, g.inner x (B i) (B j) = if i=j then 1 else 0)
    (v : TangentSpace I x) (i : Idx) : B.repr v i = g.inner x v (B i) := by
  conv_rhs => rw [← B.sum_repr v]
  rw [map_sum, sum_apply]
  simp only [map_smul, smul_apply, smul_eq_mul, hB, mul_ite, mul_one, mul_zero]
  simp

omit [NeZero (Module.finrank ℝ E)] in
/-- The actual divergence is the orthonormal trace of the lowered derivative. -/
theorem divergence_ortho_trace (g : SmoothRiemannianMetric I M)
    (W : SmoothTangent (I := I) (M := M)) (x : M)
    {Idx : Type*} [Fintype Idx] [DecidableEq Idx]
    (B : Module.Basis Idx ℝ (TangentSpace I x))
    (hB : ∀ i j, g.inner x (B i) (B j) = if i=j then 1 else 0) :
    divergence (LeviCivita g) W x =
      ∑ i, metricNabla0S g (metricFlatTensor g W) x (vec2 (B i) (B i)) := by
  rw [divergence, LinearMap.trace_eq_matrix_trace ℝ B]
  simp only [Matrix.trace, Matrix.diag_apply, LinearMap.toMatrix_apply]
  change ∑ i, B.repr (LeviCivita g W x (B i)) i = _
  apply Finset.sum_congr rfl
  intro i _
  rw [ortho_basis_repr g x B hB, metricNabla_flat_apply]

theorem divergence_eq_flat_trace (g : SmoothRiemannianMetric I M)
    (W : SmoothTangent (I := I) (M := M)) (x : M) :
    divergence (LeviCivita g) W x =
      metricTracePair0SAt g (metricNabla0S g (metricFlatTensor g W) x) := by
  let B := smoothOrthoFrameBasis g x
  have hB : ∀ i j, g.inner x (B i) (B j) = if i=j then 1 else 0 := by
    intro i j
    simp only [B, smoothOrthoFrameBasis_apply]
    exact smoothOrthoFrame_orthonormal_at_center g x i j
  rw [divergence_ortho_trace g W x B hB,
    metricTracePair0SAt_eq_sum_basis g B identityInvMetric
      (metricInverseInBasis_identity_of_orthonormal g B hB)]
  simp only [identityInvMetric, diagonalInvMetric,
    ite_mul, one_mul, zero_mul]
  simp

/-- Differentiate divergence using metric compatibility, not derivatives of
an arbitrarily chosen pointwise frame. -/
theorem derivative_divergence_ortho_trace (g : SmoothRiemannianMetric I M)
    (W : SmoothTangent (I := I) (M := M)) (x : M)
    {Idx : Type*} [Fintype Idx] [DecidableEq Idx]
    (B : Module.Basis Idx ℝ (TangentSpace I x))
    (hB : ∀ i j, g.inner x (B i) (B j) = if i=j then 1 else 0)
    (Y : TangentSpace I x) :
    mvfderiv (I := I) (divScalar g W) x Y =
      ∑ i, metricNabla0S g (metricNabla0S g (metricFlatTensor g W)) x
        (vec3 Y (B i) (B i)) := by
  let A := metricNabla0S g (metricFlatTensor g W)
  have ht : (divScalar g W : M → ℝ) = fun y => metricTracePair0SAt g (A y) :=
    funext (divergence_eq_flat_trace g W)
  have hh := differential_metricTrace_eq_trace_totalNabla_inBasis (LeviCivita g) g
    (LeviCivita_isMetricCompatible g) A B identityInvMetric
      (metricInverseInBasis_identity_of_orthonormal g B hB) Y
  change mvfderiv (I := I) (divScalar g W) x Y = _
  rw [ht]
  change mvfderiv (I := I) (fun y => metricTracePair0SAt g (A y)) x Y = _ at hh
  simp only [identityInvMetric, diagonalInvMetric, ite_mul, one_mul, zero_mul] at hh
  simp only [Finset.sum_ite_eq, Finset.mem_univ, if_true] at hh
  exact hh

omit [NeZero (Module.finrank ℝ E)] in
/-- The second lowered derivative, evaluated in independently varying slots. -/
theorem second_flat_derivative (g : SmoothRiemannianMetric I M)
    (W U V Y : SmoothTangent (I := I) (M := M)) (x : M) :
    metricNabla0S g (metricNabla0S g (metricFlatTensor g W)) x
      (vec3 (V x) (U x) (Y x)) =
    g.inner x (LeviCivita g (covVectorSection g W U) x (V x) -
      LeviCivita g W x (LeviCivita g U x (V x))) (Y x) := by
  have hc := nabla0SFun_eval_smooth_slots (LeviCivita g) V
    ![U,Y] (metricNabla0S g (metricFlatTensor g W)) x
  have hm := (LeviCivita_isMetricCompatible g)
    (covVectorSection g W U).mdifferentiableAt Y.mdifferentiableAt
    (Set.mem_univ x) (V x)
  change mvfderiv (I := I) (fun y => g.inner y (covVectorSection g W U y) (Y y)) x (V x) = _ at hm
  simp only [Fin.sum_univ_two, metricNabla_flat_eval g W] at hc
  simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Function.update_self,
    Function.update_of_ne (by decide : (0 : Fin 2) ≠ 1),
    Function.update_of_ne (by decide : (1 : Fin 2) ≠ 0)] at hc
  have hvec : vec3 (V x) (U x) (Y x) =
      Fin.cons (V x) (Fin.cons (U x) (fun _ : Fin 1 => Y x)) := by
    funext i; fin_cases i <;> rfl
  rw [hvec]
  change totalNabla0SFun 2 (LeviCivita g) (metricNabla0S g (metricFlatTensor g W)) x
    (Fin.cons (V x) (Fin.cons (U x) (fun _ : Fin 1 => Y x))) = _
  rw [totalNabla0SFun_apply_section]
  have hslots : (fun i : Fin 2 => (![U,Y] i) x) =
      Fin.cons (U x) (fun _ : Fin 1 => Y x) := by funext i; fin_cases i <;> rfl
  rw [← hslots, hc]
  change mvfderiv (I := I) (fun y => g.inner y (covVectorSection g W U y) (Y y)) x (V x) - _ = _
  rw [hm]
  simp only [covVectorSection, ContMDiffSection.coeFn_mk, map_sub, sub_apply]
  ring

omit [NeZero (Module.finrank ℝ E)] in
/-- The actual covector Ricci commutator, with the curvature sign fixed by
the library's Levi-Civita realization. -/
theorem flat_second_commutator (g : SmoothRiemannianMetric I M)
    (W : SmoothTangent (I := I) (M := M)) (x : M) (X Y Z : TangentSpace I x) :
    metricNabla0S g (metricNabla0S g (metricFlatTensor g W)) x (vec3 X Y Z) -
      metricNabla0S g (metricNabla0S g (metricFlatTensor g W)) x (vec3 Y X Z) =
        g.inner x (riemannOp (LeviCivita g) x X Y (W x)) Z := by
  let A := metricFlatTensor g W
  let nA := metricNabla0S g A
  let nnA := metricNabla0S g nA
  have h1 : TotalNabla0SRealizes 1 (metricCov g) A nA := totalNabla0S_realizes _ _ _ _
  have h2 : TotalNabla0SRealizes 2 (metricCov g) nA nnA := totalNabla0S_realizes _ _ _ _
  have hr : Nabla20SRealizesAt 1 (metricCov g) A nA x (nnA x) :=
    ⟨fun y U slots => h1 U y slots, fun U slots => h2 U x slots⟩
  have hc := tensor0S_ricciIdentity_of_leviCivita g (metricRm13 g)
    A nA (A x) (nA x) (nnA x) (metricCurvatureSections g).rm13Realizes rfl rfl hr
  have hslot : oneFormAtSlot0S (A x) (fun _ : Fin 1 => Z) 0 = A x := by
    apply tensor0SSpace_ext 1
    intro slots
    have hv : slots = fun _ : Fin 1 => slots 0 := by funext i; fin_cases i; rfl
    rw [hv,oneFormAtSlot0S_apply]
    congr 1
    funext i; fin_cases i; rfl
  have hh := hc X Y (fun _ : Fin 1 => Z)
  rw [metricTraceInput_one_eq_vec3, metricTraceInput_one_eq_vec3] at hh
  simp only [curvatureAction0SAt, Fin.sum_univ_one, hslot] at hh
  have hcurv : metricRm13 g x (A x) (vec3 X Y Z) =
      -g.inner x (riemannOp (LeviCivita g) x X Y (W x)) Z := by
    rw [metricRm13_apply, metricRm13At_eq_riemannCurvatureAt,
      DifferentialGeometry.Geometry.Curvature.CovariantDerivative.riemannCurvatureAt_apply_const,
      connectionRiemannCurvatureField_tangentConst_eq_riemannOp
        (hcov := leviCivita_contMDiffCovariantDerivativeLocally g)]
    change g.inner x (W x) (riemannOp (LeviCivita g) x X Y Z) = _
    have hout := rm04OutputSkewAt_of_leviCivita_realizes g (metricRm04 g)
      (metricCurvatureSections g).rm04Realizes (x := x) X Y Z (W x)
    change metricRm04StandardAt g x X Y Z (W x) = -metricRm04StandardAt g x X Y (W x) Z at hout
    rw [rm04_eq_inner_riem, rm04_eq_inner_riem, g.symm x Z] at hout
    exact hout
  rw [hcurv] at hh
  change nnA x (vec3 X Y Z) - nnA x (vec3 Y X Z) = _
  linarith

end BryantVerification.Angular
