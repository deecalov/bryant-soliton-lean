import DifferentialGeometry.Geometry.Metric.Convergence.Naturality.CrossTensorPullback
import Mathlib.Geometry.Manifold.ContMDiffMFDeriv

/-!
# Tensor fields along a smooth map and their pullback

Let `S` be a smooth `(0, k)` tensor field on a manifold `M`, `φ : P → M` a map and `w_1, …, w_k`
vector fields along `φ` (`w_j(p) ∈ T_{φ(p)} M`), smooth as maps into the tangent bundle.  Then
`p ↦ S_{φ(p)}(w_1(p), …, w_k(p))` is smooth (`tensor_eval_along_contMDiffAt`): in a local frame
`e_i` of `M` the fields are `w_j = Σ c_j^i e_i ∘ φ` with smooth coefficients, and the value is
`Σ_σ Π_j c_j^{σ_j} · S(e_{σ_1}, …, e_{σ_k}) ∘ φ`.

Consequences:

* a family of tensors whose values on smooth vector fields are smooth functions is a smooth tensor
  field (`tensorFieldOfEval`);
* the pullback `φ^* S` of a `(0, k)` tensor field along an arbitrary smooth map `φ : N → M`
  (`pullbackTensorField`, `(φ^* S)_y(v) = S_{φ(y)}(dφ v_1, …, dφ v_k)`); the library has the
  pullback along diffeomorphisms in arity two;
* for a smooth map `Θ : ℝ × N → M` and vector fields `V_j` on `N`,
  `(s, y) ↦ S_{Θ(s, y)}(dΘ(0, V_1), …, dΘ(0, V_k))` is smooth on `ℝ × N`
  (`tensor_eval_family_contMDiffAt`): the joint smoothness of the pullbacks `Θ(s, ·)^* S`.
-/

set_option autoImplicit false
noncomputable section

open DifferentialGeometry.Tensor.Coordinates
open Bundle Manifold Set Filter
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.CheegerGromovCompactness DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open scoped Manifold ContDiff Topology BigOperators

namespace BryantVerification.TensorPullback

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M]

section AlongMap

variable {F' : Type*} [NormedAddCommGroup F'] [NormedSpace ℝ F']
  {G' : Type*} [TopologicalSpace G'] {J' : ModelWithCorners ℝ F' G'}
  {P : Type*} [TopologicalSpace P] [ChartedSpace G' P]

/-- **A smooth tensor field evaluated on smooth vector fields along a map is smooth.** -/
theorem tensor_eval_along_contMDiffAt {k : ℕ}
    (S : Tensor0SField (I := I) (M := M) (n := ∞) k) (φ : P → M)
    (w : Fin k → (p : P) → TangentSpace I (φ p)) (p₀ : P)
    (hφ : ContMDiffAt J' I ∞ φ p₀)
    (hw : ∀ j : Fin k, ContMDiffAt J' I.tangent ∞
      (fun p : P => (⟨φ p, w j p⟩ : TangentBundle I M)) p₀) :
    ContMDiffAt J' 𝓘(ℝ, ℝ) ∞ (fun p : P => S (φ p) (fun j => w j p)) p₀ := by
  classical
  let eTan := trivializationAt E (TangentSpace I : M → Type _) (φ p₀)
  have hx₀ : φ p₀ ∈ eTan.baseSet := mem_baseSet_trivializationAt E (TangentSpace I) (φ p₀)
  have hframe := eTan.isLocalFrameOn_localFrame_baseSet I (∞ : WithTop ℕ∞) (chartModelBasis E)
  obtain ⟨V, hV⟩ := hframe.exists_contMDiffSection_eqOn_nhd eTan.open_baseSet hx₀
  -- the coefficients of the fields in the frame
  let c : Fin k → Fin (Module.finrank ℝ E) → P → ℝ := fun j i p =>
    (chartModelBasis E).repr ((eTan ⟨φ p, w j p⟩).2) i
  have hc : ∀ j i, ContMDiffAt J' 𝓘(ℝ, ℝ) ∞ (c j i) p₀ := by
    intro j i
    have h2 := (contMDiffAt_totalSpace.mp (hw j)).2
    have hL : ContMDiff 𝓘(ℝ, E) 𝓘(ℝ, ℝ) ∞ (fun e : E => (chartModelBasis E).repr e i) :=
      (LinearMap.toContinuousLinearMap ((chartModelBasis E).coord i)).contMDiff
    exact hL.contMDiffAt.comp p₀ h2
  have hnear : ∀ᶠ p in 𝓝 p₀, φ p ∈ eTan.baseSet ∧
      ∀ i, V i (φ p) = eTan.symmL ℝ (φ p) (chartModelBasis E i) := by
    have h1 := hφ.continuousAt.preimage_mem_nhds (eTan.open_baseSet.mem_nhds hx₀)
    have h2 := hφ.continuousAt.eventually hV
    filter_upwards [h1, h2] with p hp hVp
    refine ⟨hp, fun i => ?_⟩
    rw [hVp i, Bundle.Trivialization.localFrame_apply_of_mem_baseSet (hx := hp)]
    exact (eTan.symmL_apply hp _).symm
  have hexp : ∀ᶠ p in 𝓝 p₀, S (φ p) (fun j => w j p) =
      ∑ σ : Fin k → Fin (Module.finrank ℝ E),
        (∏ j, c j (σ j) p) * S (φ p) (fun j => V (σ j) (φ p)) := by
    filter_upwards [hnear] with p hp
    obtain ⟨hpb, hVp⟩ := hp
    have hwj : ∀ j, w j p = ∑ i, c j i p • (V i (φ p) : TangentSpace I (φ p)) := by
      intro j
      have h1 : w j p = eTan.symmL ℝ (φ p) ((eTan ⟨φ p, w j p⟩).2) := by
        have h := eTan.symmL_continuousLinearMapAt (R := ℝ) hpb (w j p)
        rw [eTan.continuousLinearMapAt_apply ℝ] at h
        rw [eTan.linearMapAt_apply (R := ℝ) (w j p), if_pos hpb] at h
        exact h.symm
      conv_lhs => rw [h1, ← (chartModelBasis E).sum_repr ((eTan ⟨φ p, w j p⟩).2)]
      rw [map_sum]
      refine Finset.sum_congr rfl fun i _ => ?_
      rw [map_smul, hVp i]
    have h2 : (fun j => w j p) = fun j => ∑ i, c j i p • (V i (φ p) : TangentSpace I (φ p)) :=
      funext hwj
    rw [h2, Tensor0SSpace.map_sum]
    refine Finset.sum_congr rfl fun σ _ => ?_
    rw [Tensor0SSpace.map_smul_univ]
    rfl
  refine ContMDiffAt.congr_of_eventuallyEq ?_ hexp
  refine contMDiffAt_finsetSum fun σ _ => ?_
  refine ContMDiffAt.mul ?_ ?_
  · exact contMDiffAt_finsetProd fun j _ => hc j (σ j)
  · exact (tensor0SField_eval_smooth_slots_contMDiffAt S (fun j => V (σ j)) (φ p₀)).comp p₀ hφ

end AlongMap

/-- **A family of tensors whose values on smooth vector fields are smooth is a smooth tensor
field.** -/
def tensorFieldOfEval {k : ℕ} (A : (x : M) → Tensor0SSpace k I x)
    (hA : ∀ V : Fin k → ContMDiffSection I E ∞ (TangentSpace I : M → Type _), ∀ x₀ : M,
      ContMDiffAt I 𝓘(ℝ, ℝ) ∞ (fun x : M => A x (fun j => V j x)) x₀) :
    Tensor0SField (I := I) (M := M) (n := ∞) k := by
  classical
  unfold Tensor0SField
  let := tensor0SBundleTopology (I := I) (M := M) k
  refine ⟨A, ?_⟩
  intro x0
  rw [contMDiffAt_section]
  let coords : M → Tensor0SModel k ℝ E := fun x =>
    ((trivializationAt (Tensor0SModel k ℝ E) (fun x : M => Tensor0SSpace k I x) x0) ⟨x, A x⟩).2
  let eTan := trivializationAt E (TangentSpace I : M → Type _) x0
  have hx0 : x0 ∈ eTan.baseSet := mem_baseSet_trivializationAt E (TangentSpace I) x0
  have hframe := eTan.isLocalFrameOn_localFrame_baseSet I (∞ : WithTop ℕ∞) (chartModelBasis E)
  obtain ⟨V, hV⟩ := hframe.exists_contMDiffSection_eqOn_nhd eTan.open_baseSet hx0
  have hcoords : ∀ sigma : Fin k → Fin (Module.finrank ℝ E),
      ContMDiffAt I 𝓘(ℝ, ℝ) ∞ (fun x => eval0SCLE (E := E) k (coords x) sigma) x0 := by
    intro sigma
    refine (hA (fun j => V (sigma j)) x0).congr_of_eventuallyEq ?_
    filter_upwards [eTan.open_baseSet.mem_nhds hx0, hV] with x hx hVx
    rw [eval0SCLE_apply]
    dsimp only [coords]
    rw [Tensor0SSpace.trivializationAt_apply]
    apply congrArg (fun slots => A x slots)
    funext j
    change eTan.symmL ℝ x (chartModelBasis E (sigma j)) = V (sigma j) x
    rw [hVx (sigma j), Bundle.Trivialization.localFrame_apply_of_mem_baseSet (hx := hx)]
    exact eTan.symmL_apply hx _
  have hPi : ContMDiffAt I 𝓘(ℝ, (Fin k → Fin (Module.finrank ℝ E)) → ℝ) ∞
      (fun x => eval0SCLE (E := E) k (coords x)) x0 :=
    contMDiffAt_pi_space.mpr hcoords
  have hresult := (eval0SCLE (E := E) k).symm.toContinuousLinearMap.contMDiffAt.comp x0 hPi
  simpa only [Function.comp_def, ContinuousLinearEquiv.coe_coe,
    ContinuousLinearEquiv.symm_apply_apply] using hresult

theorem tensorFieldOfEval_apply {k : ℕ} (A : (x : M) → Tensor0SSpace k I x)
    (hA : ∀ V : Fin k → ContMDiffSection I E ∞ (TangentSpace I : M → Type _), ∀ x₀ : M,
      ContMDiffAt I 𝓘(ℝ, ℝ) ∞ (fun x : M => A x (fun j => V j x)) x₀) (x : M) :
    tensorFieldOfEval A hA x = A x := rfl

section Pullback

variable {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F]
  [FiniteDimensional ℝ F]
  {G : Type*} [TopologicalSpace G] {J : ModelWithCorners ℝ F G}
  {N : Type*} [TopologicalSpace N] [ChartedSpace G N] [IsManifold J ∞ N] [T2Space N]

/-- The pullback of a tensor at `φ(y)` by the differential of `φ` at `y`. -/
def pullbackValue {k : ℕ} (φ : N → M) (y : N) (A : Tensor0SSpace k I (φ y)) :
    Tensor0SSpace k J y :=
  Tensor0SSpace.ofModel (I := J) (x := y)
    ((Tensor0SSpace.toModel A).compContinuousLinearMap
      (fun _ : Fin k => tangentLinearMapToModel (mfderiv J I φ y)))

omit [FiniteDimensional ℝ E] [T2Space M] [FiniteDimensional ℝ F] [T2Space N] in
theorem pullbackValue_apply {k : ℕ} (φ : N → M) (y : N) (A : Tensor0SSpace k I (φ y))
    (v : Fin k → TangentSpace J y) :
    pullbackValue φ y A v = A (fun j => mfderiv J I φ y (v j)) := by
  change Tensor0SSpace.eval (pullbackValue φ y A) v = _
  rw [pullbackValue, Tensor0SSpace.eval_ofModel,
    ContinuousMultilinearMap.compContinuousLinearMap_apply]
  simp only [tangentLinearMapToModel_apply,
    ContinuousLinearEquiv.symm_apply_apply, Tensor0SSpace.toModel_apply_tangent,
    Tensor0SSpace.eval_eq]

/-- **The pullback of a `(0, k)` tensor field along a smooth map.** -/
def pullbackTensorField {k : ℕ} (φ : N → M) (hφ : ContMDiff J I ∞ φ)
    (S : Tensor0SField (I := I) (M := M) (n := ∞) k) :
    Tensor0SField (I := J) (M := N) (n := ∞) k :=
  tensorFieldOfEval (fun y => pullbackValue φ y (S (φ y))) (by
    intro V y₀
    have h := tensor_eval_along_contMDiffAt S φ
      (fun j y => mfderiv J I φ y (V j y)) y₀ (hφ y₀)
      (fun j => ((hφ.contMDiff_tangentMap le_rfl).comp (V j).contMDiff) y₀)
    refine h.congr_of_eventuallyEq (Eventually.of_forall fun y => ?_)
    exact pullbackValue_apply φ y (S (φ y)) (fun j => V j y))

theorem pullbackTensorField_apply {k : ℕ} (φ : N → M) (hφ : ContMDiff J I ∞ φ)
    (S : Tensor0SField (I := I) (M := M) (n := ∞) k) (y : N) (v : Fin k → TangentSpace J y) :
    pullbackTensorField φ hφ S y v = S (φ y) (fun j => mfderiv J I φ y (v j)) :=
  pullbackValue_apply φ y (S (φ y)) v

omit [FiniteDimensional ℝ F] [T2Space N] in
/-- **The pullbacks along a smooth family of maps are jointly smooth**: for a smooth
`Θ : ℝ × N → M`, the values of `Θ(s, ·)^* S` on smooth vector fields of `N` are smooth in
`(s, y)`. -/
theorem tensor_eval_family_contMDiffAt {k : ℕ}
    (S : Tensor0SField (I := I) (M := M) (n := ∞) k)
    (Θ : ℝ × N → M) (hΘ : ContMDiff (𝓘(ℝ, ℝ).prod J) I ∞ Θ)
    (V : Fin k → ContMDiffSection J F ∞ (TangentSpace J : N → Type _)) (q₀ : ℝ × N) :
    ContMDiffAt (𝓘(ℝ, ℝ).prod J) 𝓘(ℝ, ℝ) ∞
      (fun q : ℝ × N => S (Θ q)
        (fun j => mfderiv (𝓘(ℝ, ℝ).prod J) I Θ q ((0 : ℝ), V j q.2))) q₀ := by
  refine tensor_eval_along_contMDiffAt S Θ
    (fun j q => mfderiv (𝓘(ℝ, ℝ).prod J) I Θ q ((0 : ℝ), V j q.2)) q₀ (hΘ q₀) (fun j => ?_)
  have h1 : ContMDiff (𝓘(ℝ, ℝ).prod J) (𝓘(ℝ, ℝ).tangent) ∞
      (fun q : ℝ × N => (⟨q.1, 0⟩ : TangentBundle 𝓘(ℝ, ℝ) ℝ)) :=
    (Bundle.contMDiff_zeroSection ℝ (TangentSpace 𝓘(ℝ, ℝ) : ℝ → Type _)).comp contMDiff_fst
  have h2 : ContMDiff (𝓘(ℝ, ℝ).prod J) J.tangent ∞
      (fun q : ℝ × N => (⟨q.2, V j q.2⟩ : TangentBundle J N)) :=
    (V j).contMDiff.comp contMDiff_snd
  exact ((hΘ.contMDiff_tangentMap le_rfl).comp
    ((contMDiff_equivTangentBundleProd_symm).comp (h1.prodMk h2))) q₀

end Pullback

end BryantVerification.TensorPullback
