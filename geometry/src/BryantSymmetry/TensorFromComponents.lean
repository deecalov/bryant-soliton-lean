import BryantSymmetry.TensorFamilySmooth
import DifferentialGeometry.Tensor.RSTensor.Coordinates.BundleBasis

/-! Two-tensors with prescribed components in the frame of a chart.

The limits of the components of the transported tensors are functions on windows of
space-time over charts of the limit manifold. To make one tensor field of them, a two-tensor
at a point is built from its components in the frame of a trivialization of the tangent
bundle, and the smoothness of the resulting section is reduced to that of the components.
Everything is for a manifold over an arbitrary finite-dimensional model.

* `pairForm φ ψ`: the bilinear form `(v, w) ↦ φ v * ψ w` on the model space;
* `componentForm b c`: the bilinear form with the components `c` in a basis `b` of the model
  space, and `componentFormL b`, the same as a continuous linear map of `c`;
* `chartTensorAt b α c x`: the two-tensor at `x` whose components in the frame
  `trivFromE α x (b i)` are `c`; `chartTensorAt_apply`, `chartTensorAt_frame`;
* `tensor_eq_sum_of_expansion`, `vector_eq_sum_frame`, `tensor_eq_sum_frame`: every
  two-tensor at a point of the domain of the trivialization is the sum of its components in
  the frame times the coordinates of the vectors;
* `tensor_ext_frame`: two-tensors with the same components in the frame coincide;
* **`chartTensor_contMDiffAt`**: for a smooth map `f` into the manifold and smooth
  functions `c`, the map `p ↦ (f p, chartTensorAt b α (c p) (f p))` into the bundle of
  two-tensors is smooth at the points sent into the domain of the trivialization. -/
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

section Model
variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  {ι : Type*} [Fintype ι]

/-- The bilinear form `(v, w) ↦ φ v * ψ w`. -/
def pairForm (φ ψ : E →L[ℝ] ℝ) : ContinuousMultilinearMap ℝ (fun _ : Fin 2 => E) ℝ :=
  (ContinuousMultilinearMap.mkPiAlgebra ℝ (Fin 2) ℝ).compContinuousLinearMap
    (fun k : Fin 2 => if k = 0 then φ else ψ)

omit [FiniteDimensional ℝ E] in
theorem pairForm_apply (φ ψ : E →L[ℝ] ℝ) (v : Fin 2 → E) :
    pairForm φ ψ v = φ (v 0) * ψ (v 1) := by
  unfold pairForm
  rw [ContinuousMultilinearMap.compContinuousLinearMap_apply,
    ContinuousMultilinearMap.mkPiAlgebra_apply, Fin.prod_univ_two]
  simp

/-- The bilinear form on the model space with the components `c` in the basis `b`. -/
def componentForm (b : Module.Basis ι ℝ E) (c : ι × ι → ℝ) :
    ContinuousMultilinearMap ℝ (fun _ : Fin 2 => E) ℝ :=
  ∑ ij : ι × ι, c ij • pairForm (LinearMap.toContinuousLinearMap (b.coord ij.1))
    (LinearMap.toContinuousLinearMap (b.coord ij.2))

theorem componentForm_apply (b : Module.Basis ι ℝ E) (c : ι × ι → ℝ) (v : Fin 2 → E) :
    componentForm b c v = ∑ ij : ι × ι, c ij * (b.repr (v 0) ij.1 * b.repr (v 1) ij.2) := by
  unfold componentForm
  rw [_root_.sum_apply]
  refine Finset.sum_congr rfl fun ij _ => ?_
  rw [_root_.smul_apply, pairForm_apply, smul_eq_mul]
  rfl

/-- The form with given components as a continuous linear map of the components. -/
def componentFormL (b : Module.Basis ι ℝ E) :
    (ι × ι → ℝ) →L[ℝ] ContinuousMultilinearMap ℝ (fun _ : Fin 2 => E) ℝ :=
  LinearMap.toContinuousLinearMap
    { toFun := componentForm b
      map_add' := fun c c' => by
        apply ContinuousMultilinearMap.ext
        intro v
        rw [_root_.add_apply]
        simp only [componentForm_apply, Pi.add_apply]
        rw [← Finset.sum_add_distrib]
        exact Finset.sum_congr rfl fun ij _ => by ring
      map_smul' := fun a c => by
        apply ContinuousMultilinearMap.ext
        intro v
        rw [_root_.smul_apply]
        simp only [componentForm_apply, Pi.smul_apply, smul_eq_mul, RingHom.id_apply]
        rw [Finset.mul_sum]
        exact Finset.sum_congr rfl fun ij _ => by ring }

theorem componentFormL_apply (b : Module.Basis ι ℝ E) (c : ι × ι → ℝ) :
    componentFormL b c = componentForm b c := rfl

end Model

section Manifold
variable {E H M : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]
  {ι : Type*} [Fintype ι]

private local instance compC1 : IsManifold I 1 M := IsManifold.of_le (n := ∞) (by decide)

/-- The two-tensor at `x` with the components `c` in the frame of the trivialization of the
tangent bundle at `α` (the coordinate frame of the chart at `α`). -/
def chartTensorAt (b : Module.Basis ι ℝ E) (α : M) (c : ι × ι → ℝ) (x : M) :
    Tensor0SSpace 2 I x :=
  Tensor0SSpace.constInChart (𝕜 := ℝ) (I := I) 2 α (componentForm b c) x

/-- The value of the tensor with given components on two vectors. -/
theorem chartTensorAt_apply (b : Module.Basis ι ℝ E) (α : M) (c : ι × ι → ℝ) {x : M}
    (hx : x ∈ (trivializationAt E (TangentSpace I) α).baseSet) (v w : TangentSpace I x) :
    chartTensorAt b α c x (vec2 v w) =
      ∑ ij : ι × ι, c ij * (b.repr (trivToE I α x v) ij.1 * b.repr (trivToE I α x w) ij.2) := by
  unfold chartTensorAt
  rw [Tensor0SSpace.constInChart_apply (𝕜 := ℝ) (I := I) 2 hx, componentForm_apply]
  rfl

/-- The components of the tensor with given components. -/
theorem chartTensorAt_frame (b : Module.Basis ι ℝ E) (α : M) (c : ι × ι → ℝ) {x : M}
    (hx : x ∈ (trivializationAt E (TangentSpace I) α).baseSet) (i j : ι) :
    chartTensorAt b α c x (vec2 (trivFromE I α x (b i)) (trivFromE I α x (b j))) = c (i, j) := by
  classical
  rw [chartTensorAt_apply b α c hx, trivToE_trivFromE I α hx, trivToE_trivFromE I α hx]
  simp only [Module.Basis.repr_self, Finsupp.single_apply]
  rw [Finset.sum_eq_single (i, j)]
  · simp
  · intro ij _ hne
    by_cases h1 : i = ij.1
    · have h2 : ¬ j = ij.2 := fun h2 => hne (Prod.ext h1.symm h2.symm)
      simp [h2]
    · simp [h1]
  · intro hn
    exact absurd (Finset.mem_univ _) hn

omit [FiniteDimensional ℝ E] in
/-- **The value of a two-tensor on two linear combinations of a family of vectors.** -/
theorem tensor_eq_sum_of_expansion {x : M} (T : Tensor0SSpace 2 I x)
    (F : ι → TangentSpace I x) (a a' : ι → ℝ) (v w : TangentSpace I x)
    (hv : v = ∑ i, a i • F i) (hw : w = ∑ j, a' j • F j) :
    T (vec2 v w) = ∑ ij : ι × ι, T (vec2 (F ij.1) (F ij.2)) * (a ij.1 * a' ij.2) := by
  calc T (vec2 v w) = T (vec2 (∑ i, a i • F i) (∑ j, a' j • F j)) := by rw [← hv, ← hw]
    _ = ∑ i, ∑ j, T (vec2 (F i) (F j)) * (a i * a' j) := by
        rw [tensor_vec2_sum_left]
        refine Finset.sum_congr rfl fun i _ => ?_
        rw [tensor_vec2_sum_right, Finset.mul_sum]
        exact Finset.sum_congr rfl fun j _ => by ring
    _ = _ := by rw [Fintype.sum_prod_type]

omit [FiniteDimensional ℝ E] in
/-- The expansion of a vector in the frame of a trivialization of the tangent bundle. -/
theorem vector_eq_sum_frame (b : Module.Basis ι ℝ E) (α : M) {x : M}
    (hx : x ∈ (trivializationAt E (TangentSpace I) α).baseSet) (u : TangentSpace I x) :
    u = ∑ i, b.repr (trivToE I α x u) i • trivFromE I α x (b i) := by
  have h1 : trivFromE I α x (trivToE I α x u) = u := trivFromE_trivToE I α hx u
  have h2 : (∑ i, b.repr (trivToE I α x u) i • b i) = trivToE I α x u :=
    b.sum_repr (trivToE I α x u)
  calc u = trivFromE I α x (trivToE I α x u) := h1.symm
    _ = trivFromE I α x (∑ i, b.repr (trivToE I α x u) i • b i) := by rw [h2]
    _ = ∑ i, b.repr (trivToE I α x u) i • trivFromE I α x (b i) := by
      rw [map_sum]
      exact Finset.sum_congr rfl fun i _ => map_smul _ _ _

omit [FiniteDimensional ℝ E] in
/-- **A two-tensor is the sum of its components in the frame times the coordinates of the
vectors.** -/
theorem tensor_eq_sum_frame (b : Module.Basis ι ℝ E) (α : M) {x : M}
    (hx : x ∈ (trivializationAt E (TangentSpace I) α).baseSet) (T : Tensor0SSpace 2 I x)
    (v w : TangentSpace I x) :
    T (vec2 v w) = ∑ ij : ι × ι,
      T (vec2 (trivFromE I α x (b ij.1)) (trivFromE I α x (b ij.2))) *
        (b.repr (trivToE I α x v) ij.1 * b.repr (trivToE I α x w) ij.2) :=
  tensor_eq_sum_of_expansion T (fun i => trivFromE I α x (b i)) _ _ v w
    (vector_eq_sum_frame b α hx v) (vector_eq_sum_frame b α hx w)

omit [FiniteDimensional ℝ E] in
/-- **Two-tensors with the same components in the frame coincide.** -/
theorem tensor_ext_frame (b : Module.Basis ι ℝ E) (α : M) {x : M}
    (hx : x ∈ (trivializationAt E (TangentSpace I) α).baseSet) (T T' : Tensor0SSpace 2 I x)
    (hT : ∀ i j, T (vec2 (trivFromE I α x (b i)) (trivFromE I α x (b j))) =
      T' (vec2 (trivFromE I α x (b i)) (trivFromE I α x (b j)))) : T = T' := by
  apply ContinuousMultilinearMap.ext
  intro u
  have hu : u = vec2 (u 0) (u 1) := by
    funext a
    fin_cases a <;> rfl
  rw [hu, tensor_eq_sum_frame b α hx T, tensor_eq_sum_frame b α hx T']
  exact Finset.sum_congr rfl fun ij _ => by rw [hT]

/-- A two-tensor at a point of the domain of the trivialization is the tensor with its own
components. -/
theorem tensor_eq_chartTensorAt (b : Module.Basis ι ℝ E) (α : M) {x : M}
    (hx : x ∈ (trivializationAt E (TangentSpace I) α).baseSet) (T : Tensor0SSpace 2 I x) :
    T = chartTensorAt b α
      (fun ij => T (vec2 (trivFromE I α x (b ij.1)) (trivFromE I α x (b ij.2)))) x :=
  tensor_ext_frame b α hx _ _ fun i j => (chartTensorAt_frame b α
    (fun ij => T (vec2 (trivFromE I α x (b ij.1)) (trivFromE I α x (b ij.2)))) hx i j).symm

variable {EP HP P : Type*} [NormedAddCommGroup EP] [NormedSpace ℝ EP] [TopologicalSpace HP]
  {IP : ModelWithCorners ℝ EP HP} [TopologicalSpace P] [ChartedSpace HP P]

/-- **The tensors with smooth components over a smooth map form a smooth map into the
bundle of two-tensors.** -/
theorem chartTensor_contMDiffAt (b : Module.Basis ι ℝ E) (α : M) {f : P → M}
    {c : P → ι × ι → ℝ} {p₀ : P} (hf : ContMDiffAt IP I ∞ f p₀)
    (hc : ∀ ij, ContMDiffAt IP 𝓘(ℝ, ℝ) ∞ (fun p => c p ij) p₀)
    (hx : f p₀ ∈ (trivializationAt E (TangentSpace I) α).baseSet) :
    ContMDiffAt IP (I.prod 𝓘(ℝ, Tensor0SModel 2 ℝ E)) ∞
      (fun p => TotalSpace.mk' (Tensor0SModel 2 ℝ E) (E := fun x : M => Tensor0SSpace 2 I x)
        (f p) (chartTensorAt b α (c p) (f p))) p₀ := by
  let eT := trivializationAt (Tensor0SModel 2 ℝ E) (fun x : M => Tensor0SSpace 2 I x) α
  have hxT : f p₀ ∈ eT.baseSet := hx
  have hsrc : (TotalSpace.mk' (Tensor0SModel 2 ℝ E) (E := fun x : M => Tensor0SSpace 2 I x)
      (f p₀) (chartTensorAt b α (c p₀) (f p₀))) ∈ eT.source := eT.mem_source.mpr hxT
  refine (eT.contMDiffAt_iff (f := fun p => TotalSpace.mk' (Tensor0SModel 2 ℝ E)
    (E := fun x : M => Tensor0SSpace 2 I x) (f p) (chartTensorAt b α (c p) (f p)))
    (x₀ := p₀) hsrc).mpr ⟨hf, ?_⟩
  have hsm : ContMDiffAt IP 𝓘(ℝ, Tensor0SModel 2 ℝ E) ∞ (fun p => componentForm b (c p)) p₀ := by
    have h1 : ContMDiffAt IP 𝓘(ℝ, ι × ι → ℝ) ∞ c p₀ := contMDiffAt_pi_space.mpr hc
    exact (componentFormL b).contMDiff.contMDiffAt.comp p₀ h1
  refine hsm.congr_of_eventuallyEq ?_
  filter_upwards [hf.continuousAt.preimage_mem_nhds (eT.open_baseSet.mem_nhds hxT)] with p hp
  have hp' : f p ∈ eT.baseSet := hp
  have h1 : (eT ⟨f p, eT.symmL ℝ (f p) (componentForm b (c p))⟩).2 =
      eT.continuousLinearMapAt ℝ (f p) (eT.symmL ℝ (f p) (componentForm b (c p))) := by
    rw [Bundle.Trivialization.continuousLinearMapAt_apply,
      eT.coe_linearMapAt_of_mem (R := ℝ) hp']
  exact h1.trans (eT.continuousLinearMapAt_symmL (R := ℝ) hp' _)

end Manifold

end BryantVerification.TensorChart
