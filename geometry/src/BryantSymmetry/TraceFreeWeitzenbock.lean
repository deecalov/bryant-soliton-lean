import BryantSymmetry.ConformalKillingAdjoint
import DifferentialGeometry.Geometry.Connection.ChartBridge.Metric.OrthonormalComponents
import DifferentialGeometry.Geometry.Connection.TensorNabla.Naturality.SlotPermutation
import DifferentialGeometry.Geometry.Connection.MetricTrace.CovariantDerivative
import DifferentialGeometry.Geometry.Connection.LeviCivita.Curvature.Identities
import DifferentialGeometry.Geometry.Curvature.Components.Lowering
import DifferentialGeometry.Geometry.Curvature.Riemann.Contractions
import DifferentialGeometry.Geometry.Curvature.DimensionTwo.RicciScalar
import DifferentialGeometry.Geometry.Operator.Laplacian.TensorInner

/-!
# The Weitzenböck identity for trace-free symmetric two-tensors on a surface

For a trace-free symmetric covariant two-tensor field `T` on a closed Riemannian surface,

  `2 ∫ |div T|² = ∫ |∇T|² + ∫ R |T|²`  (`R = 2K` the scalar curvature),

hence `∫ |div T|² ≥ ∫ K |T|²` (`integral_tensorDiv_sq_ge`), the coercivity of the adjoint of the
conformal Killing operator when the Gauss curvature is positive.

Proof: integrate by parts twice (`integral_inner_covDiv0SField` of Part 101), commute the covariant
derivative with the metric trace (the library's `nablaRealizes_metricTraceFirstTwo`) and with slot
permutations (`totalNabla0SFun_domDomCongr`), apply the Ricci identity
(`tensor0S_ricciIdentity_of_leviCivita`) with the curvature of a surface
(`metricRm04StdAt_eq_scalar_div_two_of_finrank_eq_two`), and use the algebra of trace-free symmetric
tensors in dimension two in an orthonormal basis:
`Σ ∇_a T_{bc} ∇_b T_{ac} = |∇T|² - |div T|²`.
-/

noncomputable section
open Bundle Manifold Set MeasureTheory Filter
open scoped Manifold ContDiff BigOperators
namespace BryantVerification.ConformalFields
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.Tensor.RicciIdentity
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.DeTurck
open DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.Integral.DivergenceTheorem DifferentialGeometry.Integral.Measure
open DifferentialGeometry.Analysis.Elliptic
open BryantVerification.Killing BryantVerification.Angular

set_option maxHeartbeats 4000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

/-- Sums over the maps `Fin (n + 1) → Idx`. -/
theorem sum_fun_fin_succ {n : ℕ} {Idx : Type*} [Fintype Idx] (F : (Fin (n + 1) → Idx) → ℝ) :
    ∑ m, F m = ∑ a : Idx, ∑ t : Fin n → Idx, F (Fin.cons a t) := by
  rw [← (Fin.consEquiv (fun _ : Fin (n + 1) => Idx)).sum_comp, Fintype.sum_prod_type]
  rfl

/-- The algebra of a symmetric trace-free derivative in dimension two:
`Σ S_{abc} S_{bac} + |div|² = |S|²`. -/
theorem cross_add_div_sq (S : Fin 2 → Fin 2 → Fin 2 → ℝ)
    (hsym : ∀ a, S a 0 1 = S a 1 0) (htr : ∀ a, S a 0 0 + S a 1 1 = 0) :
    (∑ a, ∑ b, ∑ c, S a b c * S b a c) + ∑ c, (∑ i, S i i c) ^ 2 =
      ∑ a, ∑ b, ∑ c, S a b c ^ 2 := by
  have h0 : S 0 1 1 = -S 0 0 0 := by linarith [htr 0]
  have h1 : S 1 1 1 = -S 1 0 0 := by linarith [htr 1]
  have h2 : S 0 1 0 = S 0 0 1 := (hsym 0).symm
  have h3 : S 1 1 0 = S 1 0 1 := (hsym 1).symm
  simp only [Fin.sum_univ_two]
  rw [h0, h1, h2, h3]
  ring

variable {E H M : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [FiniteDimensional ℝ E] [NeZero (Module.finrank ℝ E)]
  [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M] [I.Boundaryless]

omit [NeZero (Module.finrank ℝ E)] [T2Space M] [I.Boundaryless] in
/-- The fibre inner product of two covariant three-tensors in an orthonormal basis. -/
theorem inner0S_three_ortho (g : SmoothRiemannianMetric I M) (x : M)
    {Idx : Type*} [Fintype Idx] [DecidableEq Idx]
    (B : Module.Basis Idx ℝ (TangentSpace I x))
    (hB : ∀ i j, g.inner x (B i) (B j) = if i = j then 1 else 0)
    (A C : Tensor0SSpace 3 I x) :
    inner0S g x 3 A C =
      ∑ a, ∑ b, ∑ c, A (vec3 (B a) (B b) (B c)) * C (vec3 (B a) (B b) (B c)) := by
  rw [inner0S_orthoBasis_eq_compContract g B hB A C, sum_fun_fin_succ]
  apply Finset.sum_congr rfl
  intro a _
  rw [sum_fun_fin_succ]
  apply Finset.sum_congr rfl
  intro b _
  rw [sum_fun_fin_succ]
  apply Finset.sum_congr rfl
  intro c _
  rw [Fintype.sum_unique]
  have hv : (fun i => B ((Fin.cons a (Fin.cons b (Fin.cons c default)) :
      Fin 3 → Idx) i)) = vec3 (B a) (B b) (B c) := by
    funext q
    fin_cases q <;> rfl
  simp only [tensor0SComponent_apply, hv]

omit [NeZero (Module.finrank ℝ E)] [T2Space M] [I.Boundaryless] in
/-- The fibre inner product of two covectors in an orthonormal basis. -/
theorem inner0S_one_ortho (g : SmoothRiemannianMetric I M) (x : M)
    {Idx : Type*} [Fintype Idx] [DecidableEq Idx]
    (B : Module.Basis Idx ℝ (TangentSpace I x))
    (hB : ∀ i j, g.inner x (B i) (B j) = if i = j then 1 else 0)
    (A C : Tensor0SSpace 1 I x) :
    inner0S g x 1 A C = ∑ c, A (fun _ => B c) * C (fun _ => B c) := by
  rw [inner0S_orthoBasis_eq_compContract g B hB A C, sum_fun_fin_succ]
  apply Finset.sum_congr rfl
  intro c _
  rw [Fintype.sum_unique]
  have hv : (fun i => B ((Fin.cons c default : Fin 1 → Idx) i)) = fun _ => B c := by
    funext q
    fin_cases q
    rfl
  simp only [tensor0SComponent_apply, hv]

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] in
/-- The covariant derivative commutes with slot permutations. -/
theorem metricNabla0S_domDomCongr' (g : SmoothRiemannianMetric I M) {s : ℕ}
    (e : Equiv.Perm (Fin s)) (A : Tensor0SField (I := I) (M := M) (n := ∞) s) :
    metricNabla0S g (Tensor0SField.domDomCongr ∞ e A) =
      Tensor0SField.domDomCongr ∞ (frontExtendEquiv e) (metricNabla0S g A) := by
  apply DFunLike.ext
  intro x
  exact totalNabla0SFun_domDomCongr (metricCov g) e A x

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] in
/-- The covariant derivative commutes with the metric trace of the first two slots. -/
theorem metricNabla0S_metricTraceFirstTwoField {s : ℕ} (g : SmoothRiemannianMetric I M)
    (A : Tensor0SField (I := I) (M := M) (n := ∞) (s + 2)) :
    metricNabla0S g (metricTraceFirstTwoField g A) =
      metricTraceFirstTwoField g
        (Tensor0SField.domDomCongr ∞ (traceNablaShuffle s) (metricNabla0S g A)) := by
  have hmc : IsMetricCompatible (I := I) (metricCov g) g := by
    simpa [metricCov] using leviCivitaConnectionOfMetric_isMetricCompatible (I := I) g
  have hA : TotalNabla0SRealizes (s + 2) (metricCov g) A (metricNabla0S g A) :=
    totalNabla0S_realizes _ _ _ _
  have hTrace := nablaRealizes_metricTraceFirstTwo (metricCov g) g hmc A (metricNabla0S g A) hA
  exact totalNabla0SRealizes_unique (totalNabla0S_realizes _ _ _ _) hTrace

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] in
theorem metricNabla0S_zero (g : SmoothRiemannianMetric I M) {s : ℕ} :
    metricNabla0S g (0 : Tensor0SField (I := I) (M := M) (n := ∞) s) = 0 := by
  have h := metricNabla0S_sub g (0 : Tensor0SField (I := I) (M := M) (n := ∞) s) 0
  rw [sub_self, sub_self] at h
  exact h

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] in
/-- The components of the divergence of a two-tensor in an orthonormal basis. -/
theorem covDiv_apply_ortho (g : SmoothRiemannianMetric I M)
    (T : Tensor0SField (I := I) (M := M) (n := ∞) 2) (x : M)
    {Idx : Type*} [Fintype Idx] [DecidableEq Idx]
    (B : Module.Basis Idx ℝ (TangentSpace I x))
    (hB : ∀ i j, g.inner x (B i) (B j) = if i = j then 1 else 0) (v : TangentSpace I x) :
    covDiv0SField g T x (fun _ => v) = ∑ i, metricNabla0S g T x (vec3 (B i) (B i) v) := by
  change metricTraceFirstTwoField g (metricNabla0S g T) x (fun _ => v) = _
  rw [metricTraceFirstTwoField_apply, metricTrace_orthonormal g x B hB]
  apply Finset.sum_congr rfl
  intro i _
  congr 1
  funext q
  fin_cases q <;> rfl

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] in
/-- The covariant derivative of the divergence: `∇_k (div T)_j = Σ_i ∇²T(k, e_i, e_i, j)`. -/
theorem nabla_covDiv_apply_ortho (g : SmoothRiemannianMetric I M)
    (T : Tensor0SField (I := I) (M := M) (n := ∞) 2) (x : M)
    {Idx : Type*} [Fintype Idx] [DecidableEq Idx]
    (B : Module.Basis Idx ℝ (TangentSpace I x))
    (hB : ∀ i j, g.inner x (B i) (B j) = if i = j then 1 else 0) (k j : TangentSpace I x) :
    metricNabla0S g (covDiv0SField g T) x (vec2 k j) =
      ∑ i, metricNabla0S g (metricNabla0S g T) x (vec4 k (B i) (B i) j) := by
  change metricNabla0S g (metricTraceFirstTwoField g (metricNabla0S g T)) x (vec2 k j) = _
  rw [metricNabla0S_metricTraceFirstTwoField, metricTraceFirstTwoField_apply,
    metricTrace_orthonormal g x B hB]
  apply Finset.sum_congr rfl
  intro i _
  change metricNabla0S g (metricNabla0S g T) x
    (fun q => (Fin.cons (B i) (Fin.cons (B i) (vec2 k j)) : Fin 4 → TangentSpace I x)
      (traceNablaShuffle 1 q)) = _
  congr 1
  funext q
  fin_cases q <;> simp [traceNablaShuffle, vec4, Equiv.swap_apply_def] <;> rfl

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] in
/-- Symmetry of `T` passes to `∇T`. -/
theorem nabla_symm_of_symm (g : SmoothRiemannianMetric I M)
    {T : Tensor0SField (I := I) (M := M) (n := ∞) 2}
    (hT : ∀ (x : M) (v w : TangentSpace I x), T x (vec2 v w) = T x (vec2 w v))
    (x : M) (a b c : TangentSpace I x) :
    metricNabla0S g T x (vec3 a b c) = metricNabla0S g T x (vec3 a c b) := by
  have hTe : Tensor0SField.domDomCongr ∞ (Equiv.swap 0 1) T = T := by
    apply DFunLike.ext
    intro y
    apply tensor0SSpace_ext 2
    intro v
    change T y (fun i => v ((Equiv.swap 0 1) i)) = T y v
    have hv : v = vec2 (v 0) (v 1) := by funext q; fin_cases q <;> rfl
    have hsw : (fun i => v ((Equiv.swap 0 1) i)) = vec2 (v 1) (v 0) := by
      funext q; fin_cases q <;> rfl
    rw [hsw, hT y (v 1) (v 0), ← hv]
  have h := congrArg (fun A : Tensor0SField (I := I) (M := M) (n := ∞) 3 => A x (vec3 a b c))
    (metricNabla0S_domDomCongr' g (Equiv.swap 0 1) T)
  simp only [hTe] at h
  rw [h]
  change metricNabla0S g T x (fun q => vec3 a b c (frontExtendEquiv (Equiv.swap 0 1) q)) = _
  congr 1
  funext q
  fin_cases q <;> simp [frontExtendEquiv, vec3, Equiv.swap_apply_def]

omit [T2Space M] [I.Boundaryless] in
/-- The metric trace of a trace-free symmetric tensor vanishes as a field. -/
theorem traceField_eq_zero (hdim : Module.finrank ℝ E = 2) (g : SmoothRiemannianMetric I M)
    {T : Tensor0SField (I := I) (M := M) (n := ∞) 2} (hT : IsTraceFreeSymm g T) :
    metricTraceFirstTwoField g T = 0 := by
  apply DFunLike.ext
  intro x
  apply tensor0SSpace_ext 0
  intro v
  set B := orthoBasis2 hdim g x with hBdef
  have hB : ∀ i j, g.inner x (B i) (B j) = if i = j then 1 else 0 :=
    orthoBasis2_orthonormal hdim g x
  have h := hT.2 x
  rw [inner0S_two_ortho g x B hB] at h
  simp only [metricTensorField_apply] at h
  have h' : T x (vec2 (B 0) (B 0)) + T x (vec2 (B 1) (B 1)) = 0 := by
    simpa [Fin.sum_univ_two, hB, vec2] using h
  rw [metricTraceFirstTwoField_apply, metricTrace_orthonormal g x B hB]
  have hv (i : Fin 2) : (Fin.cons (B i) (Fin.cons (B i) v) : Fin 2 → TangentSpace I x) =
      vec2 (B i) (B i) := by
    funext q
    fin_cases q <;> rfl
  simp only [Fin.sum_univ_two, hv]
  rw [h']
  rfl

omit [I.Boundaryless] in
/-- The trace-free condition passes to `∇T`: `Σ_b ∇T(a, e_b, e_b) = 0`. -/
theorem nabla_trace_zero (hdim : Module.finrank ℝ E = 2) (g : SmoothRiemannianMetric I M)
    {T : Tensor0SField (I := I) (M := M) (n := ∞) 2} (hT : IsTraceFreeSymm g T) (x : M)
    {Idx : Type*} [Fintype Idx] [DecidableEq Idx]
    (B : Module.Basis Idx ℝ (TangentSpace I x))
    (hB : ∀ i j, g.inner x (B i) (B j) = if i = j then 1 else 0) (a : TangentSpace I x) :
    ∑ b, metricNabla0S g T x (vec3 a (B b) (B b)) = 0 := by
  have h := congrArg (fun A : Tensor0SField (I := I) (M := M) (n := ∞) 1 => A x (fun _ => a))
    (metricNabla0S_metricTraceFirstTwoField (s := 0) g T)
  simp only [traceField_eq_zero hdim g hT, metricNabla0S_zero] at h
  rw [metricTraceFirstTwoField_apply, metricTrace_orthonormal g x B hB] at h
  have hval (b : Idx) : (Tensor0SField.domDomCongr ∞ (traceNablaShuffle 0) (metricNabla0S g T)) x
      (Fin.cons (B b) (Fin.cons (B b) (fun _ => a))) = metricNabla0S g T x (vec3 a (B b) (B b)) := by
    change metricNabla0S g T x (fun q => (Fin.cons (B b) (Fin.cons (B b) (fun _ => a)) :
      Fin 3 → TangentSpace I x) (traceNablaShuffle 0 q)) = _
    congr 1
    funext q
    fin_cases q
    all_goals simp [traceNablaShuffle, vec3, Equiv.swap_apply_def]
    all_goals rfl
  simp only [hval] at h
  have h0 : (0 : Tensor0SField (I := I) (M := M) (n := ∞) 1) x (fun _ => a) = 0 := rfl
  rw [h0] at h
  exact h.symm

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] in
/-- The divergence of the slot-swapped derivative:
`(div V)(k, j) = Σ_i ∇²T(e_i, k, e_i, j)` for `V(a, b, c) = ∇T(b, a, c)`. -/
theorem covDiv_swap_apply_ortho (g : SmoothRiemannianMetric I M)
    (T : Tensor0SField (I := I) (M := M) (n := ∞) 2) (x : M)
    {Idx : Type*} [Fintype Idx] [DecidableEq Idx]
    (B : Module.Basis Idx ℝ (TangentSpace I x))
    (hB : ∀ i j, g.inner x (B i) (B j) = if i = j then 1 else 0) (k j : TangentSpace I x) :
    covDiv0SField g (Tensor0SField.domDomCongr ∞ (Equiv.swap 0 1) (metricNabla0S g T)) x
        (vec2 k j) =
      ∑ i, metricNabla0S g (metricNabla0S g T) x (vec4 (B i) k (B i) j) := by
  change metricTraceFirstTwoField g (metricNabla0S g
    (Tensor0SField.domDomCongr ∞ (Equiv.swap 0 1) (metricNabla0S g T))) x (vec2 k j) = _
  rw [metricNabla0S_domDomCongr', metricTraceFirstTwoField_apply, metricTrace_orthonormal g x B hB]
  apply Finset.sum_congr rfl
  intro i _
  change metricNabla0S g (metricNabla0S g T) x
    (fun q => (Fin.cons (B i) (Fin.cons (B i) (vec2 k j)) : Fin 4 → TangentSpace I x)
      (frontExtendEquiv (Equiv.swap 0 1) q)) = _
  congr 1
  funext q
  fin_cases q <;> simp [frontExtendEquiv, vec4, Equiv.swap_apply_def] <;> rfl

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] in
/-- The Ricci identity for a covariant two-tensor: the commutator of the first two derivatives in
the second covariant derivative. -/
theorem nabla2_comm_two_tensor (g : SmoothRiemannianMetric I M)
    (A1 : Tensor0SField (I := I) (M := M) (n := ∞) 2) (x : M)
    {Idx : Type*} [Fintype Idx] [DecidableEq Idx]
    (basis : Module.Basis Idx ℝ (TangentSpace I x))
    (horth : ∀ i j, g.inner x (basis i) (basis j) = if i = j then (1 : ℝ) else 0)
    (D X Y Z : TangentSpace I x) :
    metricNabla0S g (metricNabla0S g A1) x (vec4 D X Y Z) -
        metricNabla0S g (metricNabla0S g A1) x (vec4 X D Y Z) =
      -((∑ k, A1 x (vec2 (basis k) Z) * metricRm04 g x (vec4 D X Y (basis k))) +
        ∑ k, A1 x (vec2 Y (basis k)) * metricRm04 g x (vec4 D X Z (basis k))) := by
  let A2 := metricNabla0S g A1
  let A3 := metricNabla0S g A2
  have hinv := metricInverseInBasis_identity_of_orthonormal g basis horth
  have h1 : TotalNabla0SRealizes 2 (metricCov g) A1 A2 := totalNabla0S_realizes _ _ _ _
  have h2 : TotalNabla0SRealizes 3 (metricCov g) A2 A3 := totalNabla0S_realizes _ _ _ _
  have hr : Nabla20SRealizesAt 2 (metricCov g) A1 A2 x (A3 x) :=
    ⟨fun y X slots => h1 X y slots, fun X slots => h2 X x slots⟩
  have hc := tensor0S_ricciIdentity_of_leviCivita g (metricRm13 g)
    A1 A2 (A1 x) (A2 x) (A3 x) (metricCurvatureSections g).rm13Realizes rfl rfl hr
  have hLower : Rm04LowersRm13At g x (metricRm13 g x) (metricRm04 g x) :=
    rm04LowersRm13At_of_realizes g (metricCov g) (metricRm13 g) (metricRm04 g)
      (metricCurvatureSections g).rm13Realizes (metricCurvatureSections g).rm04Realizes x
  have hform (β : Tensor0SSpace 1 I x) (P Q R : TangentSpace I x) :
      metricRm13 g x β (vec3 P Q R) =
        ∑ k, β (fun _ : Fin 1 => basis k) * metricRm04 g x (vec4 P Q R (basis k)) := by
    rw [rm13_oneForm_apply_eq_sum_inv_flat g basis identityInvMetric hinv
      (metricRm13 g x) β P Q R]
    apply Finset.sum_congr rfl
    intro p _
    rw [hLower P Q R (basis p)]
    congr 1
    rw [Finset.sum_eq_single p]
    · simp [identityInvMetric, diagonalInvMetric]
    · intro q _ hqp
      simp [identityInvMetric, diagonalInvMetric, Ne.symm hqp]
    · simp
  have hh := hc D X (vec2 Y Z)
  have hleft : metricTraceInput D X (vec2 Y Z) = vec4 D X Y Z := by
    funext q
    fin_cases q <;> rfl
  have hright : metricTraceInput X D (vec2 Y Z) = vec4 X D Y Z := by
    funext q
    fin_cases q <;> rfl
  rw [hleft, hright] at hh
  unfold curvatureAction0SAt at hh
  rw [Fin.sum_univ_two, hform, hform] at hh
  have hu0 (k : Idx) : oneFormAtSlot0S (A1 x) (vec2 Y Z) 0 (fun _ : Fin 1 => basis k) =
      A1 x (vec2 (basis k) Z) := by
    rw [oneFormAtSlot0S_apply]
    congr 1
    funext q
    fin_cases q <;> rfl
  have hu1 (k : Idx) : oneFormAtSlot0S (A1 x) (vec2 Y Z) 1 (fun _ : Fin 1 => basis k) =
      A1 x (vec2 Y (basis k)) := by
    rw [oneFormAtSlot0S_apply]
    congr 1
    funext q
    fin_cases q <;> rfl
  simp only [hu0, hu1] at hh
  exact hh

omit [NeZero (Module.finrank ℝ E)] in
/-- The curvature tensor of a surface. -/
theorem rm04_two (hdim : Module.finrank ℝ E = 2) (g : SmoothRiemannianMetric I M) (x : M)
    (a b c d : TangentSpace I x) :
    metricRm04 g x (vec4 a b c d) = metricScalarAt g x / 2 *
      (g.inner x a d * g.inner x b c - g.inner x a c * g.inner x b d) := by
  rw [metricRm04_apply, ← metricRm04StandardAt_apply,
    metricRm04StdAt_eq_scalar_div_two_of_finrank_eq_two g hdim]

/-- Pointwise: `⟨∇ div T, T⟩ = ⟨div V, T⟩ - R |T|²` for `V(a, b, c) = ∇T(b, a, c)`. -/
theorem inner_nablaDiv_eq (hdim : Module.finrank ℝ E = 2) (g : SmoothRiemannianMetric I M)
    {T : Tensor0SField (I := I) (M := M) (n := ∞) 2} (hT : IsTraceFreeSymm g T) (x : M) :
    inner0S g x 2 (metricNabla0S g (covDiv0SField g T) x) (T x) =
      inner0S g x 2 (covDiv0SField g
          (Tensor0SField.domDomCongr ∞ (Equiv.swap 0 1) (metricNabla0S g T)) x) (T x) -
        metricScalarAt g x * normSq0S g x 2 (T x) := by
  set B := orthoBasis2 hdim g x with hBdef
  have hB : ∀ i j, g.inner x (B i) (B j) = if i = j then 1 else 0 :=
    orthoBasis2_orthonormal hdim g x
  rw [inner0S_two_ortho g x B hB, inner0S_two_ortho g x B hB, norm_sq_two_ortho g x B hB]
  simp only [nabla_covDiv_apply_ortho g T x B hB, covDiv_swap_apply_ortho g T x B hB]
  have hR (k i j : Fin 2) := nabla2_comm_two_tensor g T x B hB (B k) (B i) (B i) (B j)
  simp only [rm04_two hdim g x, hB] at hR
  have hsym : T x (vec2 (B 1) (B 0)) = T x (vec2 (B 0) (B 1)) := hT.1 x _ _
  have htr : T x (vec2 (B 0) (B 0)) + T x (vec2 (B 1) (B 1)) = 0 := by
    have h := hT.2 x
    rw [inner0S_two_ortho g x B hB] at h
    simp only [metricTensorField_apply] at h
    simpa [Fin.sum_univ_two, hB, vec2] using h
  have h11 : T x (vec2 (B 1) (B 1)) = -T x (vec2 (B 0) (B 0)) := by linarith
  have h000 := hR 0 0 0
  have h001 := hR 0 0 1
  have h010 := hR 0 1 0
  have h011 := hR 0 1 1
  have h100 := hR 1 0 0
  have h101 := hR 1 0 1
  have h110 := hR 1 1 0
  have h111 := hR 1 1 1
  simp only [Fin.sum_univ_two, Fin.isValue] at h000 h001 h010 h011 h100 h101 h110 h111 ⊢
  norm_num at h000 h001 h010 h011 h100 h101 h110 h111 ⊢
  simp only [hsym, h11] at h000 h001 h010 h011 h100 h101 h110 h111 ⊢
  linear_combination T x (vec2 (B 0) (B 0)) * h010 + T x (vec2 (B 0) (B 1)) * h011 +
    T x (vec2 (B 0) (B 1)) * h100 - T x (vec2 (B 0) (B 0)) * h101

omit [I.Boundaryless] in
/-- Pointwise: `⟨∇T, V⟩ = |∇T|² - |div T|²` for `V(a, b, c) = ∇T(b, a, c)`. -/
theorem inner_nabla_swap_eq (hdim : Module.finrank ℝ E = 2) (g : SmoothRiemannianMetric I M)
    {T : Tensor0SField (I := I) (M := M) (n := ∞) 2} (hT : IsTraceFreeSymm g T) (x : M) :
    inner0S g x 3 (metricNabla0S g T x)
        ((Tensor0SField.domDomCongr ∞ (Equiv.swap 0 1) (metricNabla0S g T)) x) =
      normSq0S g x 3 (metricNabla0S g T x) -
        inner0S g x 1 (covDiv0SField g T x) (covDiv0SField g T x) := by
  set B := orthoBasis2 hdim g x with hBdef
  have hB : ∀ i j, g.inner x (B i) (B j) = if i = j then 1 else 0 :=
    orthoBasis2_orthonormal hdim g x
  rw [normSq0S, inner0S_three_ortho g x B hB, inner0S_three_ortho g x B hB,
    inner0S_one_ortho g x B hB]
  simp only [covDiv_apply_ortho g T x B hB]
  have hswap (a b c : Fin 2) :
      (Tensor0SField.domDomCongr ∞ (Equiv.swap 0 1) (metricNabla0S g T)) x
        (vec3 (B a) (B b) (B c)) = metricNabla0S g T x (vec3 (B b) (B a) (B c)) := by
    change metricNabla0S g T x (fun q => vec3 (B a) (B b) (B c) (Equiv.swap 0 1 q)) = _
    congr 1
    funext q
    fin_cases q <;> rfl
  simp only [hswap]
  have key := cross_add_div_sq (fun a b c => metricNabla0S g T x (vec3 (B a) (B b) (B c)))
    (fun a => nabla_symm_of_symm g hT.1 x _ _ _)
    (fun a => by
      have h := nabla_trace_zero hdim g hT x B hB (B a)
      simpa [Fin.sum_univ_two] using h)
  simp only [pow_two] at key
  linarith

private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩

/-- **The Weitzenböck identity** for a trace-free symmetric two-tensor on a closed surface:
`2 ∫ |div T|² = ∫ |∇T|² + ∫ R |T|²`. -/
theorem integral_tensor_weitzenbock [CompactSpace M] (hdim : Module.finrank ℝ E = 2)
    (g : SmoothRiemannianMetric I M) {T : Tensor0SField (I := I) (M := M) (n := ∞) 2}
    (hT : IsTraceFreeSymm g T) :
    2 * ∫ x, inner0S g x 1 (covDiv0SField g T x) (covDiv0SField g T x)
        ∂(riemannianVolumeMeasure (I := I) (M := M) g) =
      ∫ x, normSq0S g x 3 (metricNabla0S g T x) ∂(riemannianVolumeMeasure (I := I) (M := M) g) +
        ∫ x, metricScalarAt g x * normSq0S g x 2 (T x)
          ∂(riemannianVolumeMeasure (I := I) (M := M) g) := by
  set V := Tensor0SField.domDomCongr ∞ (Equiv.swap 0 1) (metricNabla0S g T) with hVdef
  have h1 := integral_inner_covDiv0SField g 1 (covDiv0SField g T) T
  have h2 := integral_inner_covDiv0SField g 2 T V
  have hint {F : M → ℝ} (hF : Continuous F) :
      Integrable F (riemannianVolumeMeasure (I := I) (M := M) g) :=
    hF.integrable_of_hasCompactSupport_riemannianVolumeMeasure g
      (HasCompactSupport.of_compactSpace _)
  have hc1 : Continuous fun x => inner0S g x 2 (covDiv0SField g V x) (T x) :=
    (inner0S_contMDiff g _ _).continuous
  have hc2 : Continuous fun x => metricScalarAt g x * normSq0S g x 2 (T x) :=
    (metricScalar_smooth g).continuous.mul (normSq0S_cont g T)
  have hc3 : Continuous fun x => normSq0S g x 3 (metricNabla0S g T x) := normSq0S_cont g _
  have hc4 : Continuous fun x => inner0S g x 1 (covDiv0SField g T x) (covDiv0SField g T x) :=
    (inner0S_contMDiff g _ _).continuous
  rw [integral_congr_ae (Eventually.of_forall (inner_nablaDiv_eq hdim g hT)),
    integral_sub (hint hc1) (hint hc2)] at h1
  rw [integral_congr_ae (Eventually.of_forall (inner_nabla_swap_eq hdim g hT)),
    integral_sub (hint hc3) (hint hc4)] at h2
  linarith

/-- **Coercivity of the divergence on trace-free symmetric tensors**: if the Gauss curvature is
at least `κ`, then `κ ∫ |T|² ≤ ∫ |div T|²`. -/
theorem integral_tensorDiv_sq_ge [CompactSpace M] (hdim : Module.finrank ℝ E = 2)
    (g : SmoothRiemannianMetric I M) {T : Tensor0SField (I := I) (M := M) (n := ∞) 2}
    (hT : IsTraceFreeSymm g T) {κ : ℝ} (hK : ∀ x, κ ≤ metricScalarAt g x / 2) :
    κ * ∫ x, normSq0S g x 2 (T x) ∂(riemannianVolumeMeasure (I := I) (M := M) g) ≤
      ∫ x, g.inner x (tensorDivField g T x) (tensorDivField g T x)
        ∂(riemannianVolumeMeasure (I := I) (M := M) g) := by
  have hW := integral_tensor_weitzenbock hdim g hT
  have hdiv (x : M) : g.inner x (tensorDivField g T x) (tensorDivField g T x) =
      inner0S g x 1 (covDiv0SField g T x) (covDiv0SField g T x) :=
    sharpCovector_norm g _ x
  rw [integral_congr_ae (Eventually.of_forall hdiv)]
  have hint {F : M → ℝ} (hF : Continuous F) :
      Integrable F (riemannianVolumeMeasure (I := I) (M := M) g) :=
    hF.integrable_of_hasCompactSupport_riemannianVolumeMeasure g
      (HasCompactSupport.of_compactSpace _)
  have hS : 0 ≤ ∫ x, normSq0S g x 3 (metricNabla0S g T x)
      ∂(riemannianVolumeMeasure (I := I) (M := M) g) :=
    integral_nonneg fun x => normSq0S_nonneg g x 3 _
  have hmono : ∫ x, 2 * κ * normSq0S g x 2 (T x) ∂(riemannianVolumeMeasure (I := I) (M := M) g) ≤
      ∫ x, metricScalarAt g x * normSq0S g x 2 (T x)
        ∂(riemannianVolumeMeasure (I := I) (M := M) g) :=
    integral_mono (hint (continuous_const.mul (normSq0S_cont g T)))
      (hint ((metricScalar_smooth g).continuous.mul (normSq0S_cont g T)))
      (fun x => mul_le_mul_of_nonneg_right (by linarith [hK x]) (normSq0S_nonneg g x 2 _))
  rw [integral_const_mul] at hmono
  linarith

end BryantVerification.ConformalFields
