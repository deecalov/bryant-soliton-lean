import BryantSymmetry.TensorCrossNaturality
import DifferentialGeometry.Bundle.PartialMfderiv.Parameter
import DifferentialGeometry.Bundle.Frame

/-! Joint smoothness of pulled back tensor fields: three general statements.

The components of the transported soliton tensors are functions of the form
`(t, y) ↦ H (Ψ_t x) (dΨ_t ∂_a, dΨ_t ∂_b)` for a fixed smooth tensor field `H`, a jointly
smooth family of maps `Ψ_t` and the coordinate vectors `∂_a` of a chart, `x` the point with
the coordinates `y`. Their smoothness in `(t, y)` follows from:

* `tangentFamily_contMDiffAt`: for a jointly smooth family `Φ : ℝ → N → M`, a smooth function
  `τ` on a manifold `P` and a smooth map `p ↦ (b p, ξ p)` into the tangent bundle of `N`, the
  map `p ↦ (Φ (τ p) (b p), d(Φ (τ p)) (ξ p))` into the tangent bundle of `M` is smooth
  (`ContMDiffAt.mfderiv` and `ContMDiffAt.clm_apply_of_inCoordinates`);
* `tangentFixed_contMDiffAt`: the same for one smooth map;
* `tensor_vec2_sum_left`, `tensor_vec2_sum_right`: bilinearity of the values of a two-tensor;
* **`tensor_eval_contMDiffAt`**: a smooth two-tensor field evaluated on two smooth maps into
  the tangent bundle over the same base map is a smooth function;
* `frameField_contMDiffAt`: the coordinate vector fields of a chart are smooth on the chart
  domain as maps into the tangent bundle. -/
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
namespace BryantVerification.TensorChart
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Metric DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.Tensor.Coordinates
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1200000
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

section Tangent
variable {E F EP H G HP M N P : Type*}
  [NormedAddCommGroup E] [NormedSpace ℝ E] [NormedAddCommGroup F] [NormedSpace ℝ F]
  [NormedAddCommGroup EP] [NormedSpace ℝ EP]
  [TopologicalSpace H] [TopologicalSpace G] [TopologicalSpace HP]
  {I : ModelWithCorners ℝ E H} {J : ModelWithCorners ℝ F G} {IP : ModelWithCorners ℝ EP HP}
  [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]
  [TopologicalSpace N] [ChartedSpace G N] [IsManifold J ∞ N]
  [TopologicalSpace P] [ChartedSpace HP P] [IsManifold IP 1 P]

private local instance tangentC1 : IsManifold I 1 M := IsManifold.of_le (n := ∞) (by decide)
private local instance tangentC1' : IsManifold J 1 N := IsManifold.of_le (n := ∞) (by decide)

/-- **The differentials of a jointly smooth family of maps applied to a smooth map into the
tangent bundle.** -/
theorem tangentFamily_contMDiffAt {Φ : ℝ → N → M} {τ : P → ℝ} {b : P → N}
    {ξ : (p : P) → TangentSpace J (b p)} {p₀ : P}
    (hΦ : ContMDiffAt (𝓘(ℝ, ℝ).prod J) I ∞ (Function.uncurry Φ) (τ p₀, b p₀))
    (hτ : ContMDiffAt IP 𝓘(ℝ, ℝ) ∞ τ p₀)
    (hξ : ContMDiffAt IP J.tangent ∞ (fun p => (⟨b p, ξ p⟩ : TangentBundle J N)) p₀) :
    ContMDiffAt IP I.tangent ∞
      (fun p => (⟨Φ (τ p) (b p), mfderiv J I (Φ (τ p)) (b p) (ξ p)⟩ : TangentBundle I M))
      p₀ := by
  have hb : ContMDiffAt IP J ∞ b p₀ := (contMDiffAt_totalSpace.mp hξ).1
  have hf : ContMDiffAt (IP.prod J) I ∞ (Function.uncurry (fun (p : P) (y : N) => Φ (τ p) y))
      (p₀, b p₀) :=
    hΦ.comp (p₀, b p₀) ((hτ.comp (p₀, b p₀) contMDiffAt_fst).prodMk contMDiffAt_snd)
  have hd := ContMDiffAt.mfderiv (fun (p : P) (y : N) => Φ (τ p) y) b hf hb
    (m := ∞) (n := ∞) (by simp)
  exact ContMDiffAt.clm_apply_of_inCoordinates
    (F₁ := F) (E₁ := TangentSpace J (M := N)) (F₂ := E) (E₂ := TangentSpace I (M := M))
    (b₁ := b) (b₂ := fun p : P => Φ (τ p) (b p))
    (ϕ := fun p : P => mfderiv J I (Φ (τ p)) (b p)) (v := ξ) hd hξ
    (hf.comp p₀ (contMDiffAt_id.prodMk hb))

/-- A fixed smooth map applied to a smooth map into the tangent bundle. -/
theorem tangentFixed_contMDiffAt {D : N → M} (hD : ContMDiff J I ∞ D) {b : P → N}
    {ξ : (p : P) → TangentSpace J (b p)} {p₀ : P}
    (hξ : ContMDiffAt IP J.tangent ∞ (fun p => (⟨b p, ξ p⟩ : TangentBundle J N)) p₀) :
    ContMDiffAt IP I.tangent ∞
      (fun p => (⟨D (b p), mfderiv J I D (b p) (ξ p)⟩ : TangentBundle I M)) p₀ :=
  tangentFamily_contMDiffAt (Φ := fun _ => D) (τ := fun _ => (0 : ℝ)) (b := b) (ξ := ξ)
    ((hD.contMDiffAt).comp ((0 : ℝ), b p₀) contMDiffAt_snd) contMDiffAt_const hξ

end Tangent

section Eval
variable {E EP H HP M P : Type*}
  [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [NormedAddCommGroup EP] [NormedSpace ℝ EP]
  [TopologicalSpace H] [TopologicalSpace HP]
  {I : ModelWithCorners ℝ E H} {IP : ModelWithCorners ℝ EP HP}
  [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M]
  [TopologicalSpace P] [ChartedSpace HP P]

omit [FiniteDimensional ℝ E] [T2Space M] in
/-- The values of a two-tensor are linear in the first vector. -/
theorem tensor_vec2_sum_left {ι : Type*} (s : Finset ι) {y : M} (T : Tensor0SSpace 2 I y)
    (c : ι → ℝ) (v : ι → TangentSpace I y) (w : TangentSpace I y) :
    T (vec2 (∑ i ∈ s, c i • v i) w) = ∑ i ∈ s, c i * T (vec2 (v i) w) := by
  have hu : ∀ u : TangentSpace I y, Function.update (vec2 (0 : TangentSpace I y) w) 0 u =
      vec2 u w := by
    intro u
    funext a
    fin_cases a <;> rfl
  let L : TangentSpace I y →ₗ[ℝ] ℝ :=
    { toFun := fun u => T (Function.update (vec2 (0 : TangentSpace I y) w) 0 u)
      map_add' := fun u u' => Tensor0SSpace.map_update_add T _ 0 _ _
      map_smul' := fun a u => Tensor0SSpace.map_update_smul T _ 0 a _ }
  have hL : ∀ u : TangentSpace I y, T (vec2 u w) = L u := fun u => by
    rw [← hu u]
    rfl
  rw [hL, map_sum]
  exact Finset.sum_congr rfl fun i _ => by rw [map_smul, smul_eq_mul, hL]

omit [FiniteDimensional ℝ E] [T2Space M] in
/-- The values of a two-tensor are linear in the second vector. -/
theorem tensor_vec2_sum_right {ι : Type*} (s : Finset ι) {y : M} (T : Tensor0SSpace 2 I y)
    (c : ι → ℝ) (v : TangentSpace I y) (w : ι → TangentSpace I y) :
    T (vec2 v (∑ i ∈ s, c i • w i)) = ∑ i ∈ s, c i * T (vec2 v (w i)) := by
  have hu : ∀ u : TangentSpace I y, Function.update (vec2 v (0 : TangentSpace I y)) 1 u =
      vec2 v u := by
    intro u
    funext a
    fin_cases a <;> rfl
  let L : TangentSpace I y →ₗ[ℝ] ℝ :=
    { toFun := fun u => T (Function.update (vec2 v (0 : TangentSpace I y)) 1 u)
      map_add' := fun u u' => Tensor0SSpace.map_update_add T _ 1 _ _
      map_smul' := fun a u => Tensor0SSpace.map_update_smul T _ 1 a _ }
  have hL : ∀ u : TangentSpace I y, T (vec2 v u) = L u := fun u => by
    rw [← hu u]
    rfl
  rw [hL, map_sum]
  exact Finset.sum_congr rfl fun i _ => by rw [map_smul, smul_eq_mul, hL]

private local instance evalC1 : IsManifold I 1 M := IsManifold.of_le (n := ∞) (by decide)
private local instance evalC2 : IsManifold I 2 M := IsManifold.of_le (n := ∞) (by decide)

/-- **A smooth two-tensor field evaluated on two smooth maps into the tangent bundle over
the same base map.** -/
theorem tensor_eval_contMDiffAt (A : Tensor0SField (I := I) (M := M) (n := ∞) 2) {b : P → M}
    {X Y : (p : P) → TangentSpace I (b p)} {p₀ : P}
    (hX : ContMDiffAt IP I.tangent ∞ (fun p => (⟨b p, X p⟩ : TangentBundle I M)) p₀)
    (hY : ContMDiffAt IP I.tangent ∞ (fun p => (⟨b p, Y p⟩ : TangentBundle I M)) p₀) :
    ContMDiffAt IP 𝓘(ℝ, ℝ) ∞ (fun p => A (b p) (vec2 (X p) (Y p))) p₀ := by
  classical
  let e := trivializationAt E (TangentSpace I : M → Type _) (b p₀)
  have hy₀ : b p₀ ∈ e.baseSet := mem_baseSet_trivializationAt E (TangentSpace I) (b p₀)
  have hframe := e.isLocalFrameOn_localFrame_baseSet I (∞ : WithTop ℕ∞) (chartModelBasis E)
  obtain ⟨V, hV⟩ := hframe.exists_contMDiffSection_eqOn_nhd e.open_baseSet hy₀
  obtain ⟨hb, hXc⟩ := contMDiffAt_totalSpace.mp hX
  obtain ⟨-, hYc⟩ := contMDiffAt_totalSpace.mp hY
  have hcoef : ∀ (c : Fin (Module.finrank ℝ E)) (Z : (p : P) → TangentSpace I (b p)),
      ContMDiffAt IP 𝓘(ℝ, E) ∞ (fun p => (e ⟨b p, Z p⟩).2) p₀ →
      ContMDiffAt IP 𝓘(ℝ, ℝ) ∞ (fun p => (chartModelBasis E).repr (e ⟨b p, Z p⟩).2 c) p₀ :=
    fun c Z hZ =>
      (((chartModelBasis E).coord c).toContinuousLinearMap.contMDiff.contMDiffAt).comp p₀ hZ
  have hh : ∀ c d : Fin (Module.finrank ℝ E),
      ContMDiffAt IP 𝓘(ℝ, ℝ) ∞ (fun p => A (b p) (vec2 (V c (b p)) (V d (b p)))) p₀ := by
    intro c d
    have h1 := tensor0SField_eval_smooth_slots_contMDiffAt A ![V c, V d] (b p₀)
    refine (h1.comp p₀ hb).congr_of_eventuallyEq (Eventually.of_forall fun p => ?_)
    simp only [Function.comp_apply]
    congr 1
    funext a
    fin_cases a <;> rfl
  have hsum : ContMDiffAt IP 𝓘(ℝ, ℝ) ∞ (fun p => ∑ c, ∑ d,
      (chartModelBasis E).repr (e ⟨b p, X p⟩).2 c *
        ((chartModelBasis E).repr (e ⟨b p, Y p⟩).2 d *
          A (b p) (vec2 (V c (b p)) (V d (b p))))) p₀ :=
    contMDiffAt_finsetSum fun c _ => contMDiffAt_finsetSum fun d _ =>
      (hcoef c X hXc).mul ((hcoef d Y hYc).mul (hh c d))
  refine hsum.congr_of_eventuallyEq ?_
  have hnear : ∀ᶠ p in 𝓝 p₀, b p ∈ e.baseSet ∧
      ∀ c, V c (b p) = e.localFrame (chartModelBasis E) c (b p) :=
    (hb.continuousAt.eventually (e.open_baseSet.mem_nhds hy₀)).and
      (hb.continuousAt.eventually hV)
  filter_upwards [hnear] with p hp
  have hVp : ∀ c, V c (b p) = e.symmL ℝ (b p) (chartModelBasis E c) := by
    intro c
    rw [hp.2 c, Bundle.Trivialization.localFrame_apply_of_mem_baseSet (hx := hp.1)]
    exact (e.symmL_apply hp.1 _).symm
  have hexp : ∀ Z : TangentSpace I (b p),
      Z = ∑ c, (chartModelBasis E).repr (e ⟨b p, Z⟩).2 c • V c (b p) := by
    intro Z
    have h1 : Z = e.symmL ℝ (b p) (e ⟨b p, Z⟩).2 := by
      rw [e.symmL_apply hp.1]
      exact (e.symm_apply_apply_mk hp.1 Z).symm
    conv_lhs => rw [h1, ← (chartModelBasis E).sum_repr (e ⟨b p, Z⟩).2]
    rw [map_sum]
    exact Finset.sum_congr rfl fun c _ => by rw [map_smul, hVp c]
  conv_lhs => rw [hexp (X p), hexp (Y p)]
  rw [tensor_vec2_sum_left]
  refine Finset.sum_congr rfl fun c _ => ?_
  rw [tensor_vec2_sum_right, Finset.mul_sum]

end Eval

section Frame
variable {E H M : Type*}
  [NormedAddCommGroup E] [NormedSpace ℝ E]
  [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]

private local instance frameC1 : IsManifold I 1 M := IsManifold.of_le (n := ∞) (by decide)

/-- **The coordinate vector fields of a chart are smooth on the chart domain.** -/
theorem frameField_contMDiffAt (α : M) (v : E) {x₀ : M}
    (hx₀ : x₀ ∈ (trivializationAt E (TangentSpace I : M → Type _) α).baseSet) :
    ContMDiffAt I I.tangent ∞
      (fun x => (⟨x, trivFromE I α x v⟩ : TangentBundle I M)) x₀ := by
  rw [contMDiffAt_section]
  let e := trivializationAt E (TangentSpace I : M → Type _) α
  let e' := trivializationAt E (TangentSpace I : M → Type _) x₀
  have hmem : x₀ ∈ e.baseSet ∩ e'.baseSet :=
    ⟨hx₀, mem_baseSet_trivializationAt E (TangentSpace I) x₀⟩
  have hopen : IsOpen (e.baseSet ∩ e'.baseSet) := e.open_baseSet.inter e'.open_baseSet
  have hc : ContMDiffAt I 𝓘(ℝ, E →L[ℝ] E) ∞ (fun x : M => (e.coordChangeL ℝ e' x : E →L[ℝ] E))
      x₀ :=
    (contMDiffOn_coordChangeL (IB := I) (n := ∞) e e').contMDiffAt (hopen.mem_nhds hmem)
  have h := hc.clm_apply (contMDiffAt_const (c := v))
  refine h.congr_of_eventuallyEq ?_
  filter_upwards [hopen.mem_nhds hmem] with x hx
  have h1 : (e.coordChangeL ℝ e' x : E →L[ℝ] E) v = (e' ⟨x, e.symm x v⟩).2 :=
    e.coordChangeL_apply e' hx v
  rw [h1]
  exact congrArg (fun z : TangentSpace I x => (e' ⟨x, z⟩).2) (e.symmL_apply hx.1 v)

end Frame

end BryantVerification.TensorChart
