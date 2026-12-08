import BryantSymmetry.DriftBochner
import DifferentialGeometry.Geometry.Comparison.Variation.Covariant.ChainRule
import DifferentialGeometry.Geometry.Connection.TensorNabla.Regularity.Derivation
import DifferentialGeometry.Geometry.Connection.TensorNabla.Regularity.LocalFrame
import DifferentialGeometry.Geometry.Connection.ParallelTransport.Construction.Existence
import DifferentialGeometry.Geometry.Connection.ParallelTransport.Construction.Endpoint
import DifferentialGeometry.Geometry.Comparison.Variation.EndpointParallel

/-!
# Derivatives of tensors along curves

For a smooth covariant tensor field `α` of rank `s`, a curve `γ` and vector fields `V_a` along
`γ`,

  `d/dt α(V_1(t), …, V_s(t)) = (∇α)(γ'(t), V_1, …, V_s) + Σ_a α(…, D_t V_a, …)`

(`tensor_hasDerivAt_along`), with `∇α = metricNabla0S g α` and `D_t = covDerivAlong`.  In
particular, along parallel fields the derivative is `(∇α)(γ', V)`.  The proof expands the fields
in the coordinate frame of a chart at `γ(t₀)` (library `tangentConstInChart`), differentiates the
products of coefficients and the frame values of `α`, and recombines with the Leibniz formula of
the library for moving frames (`nabla0SFun_eval_coordFrame_moving`) and the derivative of the
frame fields along `γ` (`covDerivAlong_eq_leviCivita_of_eventuallyEq`).  This is the first step
of the interpolation inequalities (Taylor expansion along geodesics) needed for Proposition 3.1
and for step 5 of the proof of Proposition 3.2 of
[Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264).
-/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Interpolation
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.Geometry.Riemannian.CovariantDerivativeAlong
open DifferentialGeometry.Geometry.Riemannian.Variation DifferentialGeometry.TensorLieDeriv
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.PDE.RicciFlow
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

section Algebra
variable {W : Type*} [AddCommGroup W] [Module ℝ W] {s n : ℕ}

/-- Expansion of a multilinear form on sums. -/
theorem multilinear_expand (A : MultilinearMap ℝ (fun _ : Fin s => W) ℝ)
    (y : Fin s → Fin n → ℝ) (F : Fin s → Fin n → W) :
    A (fun a => ∑ i, y a i • F a i) =
      ∑ r : Fin s → Fin n, (∏ a, y a (r a)) * A (fun a => F a (r a)) := by
  rw [MultilinearMap.map_sum]
  refine Finset.sum_congr rfl fun r _ => ?_
  rw [MultilinearMap.map_smul_univ, smul_eq_mul]

/-- The recombination of the derivative of a frame expansion. -/
theorem frame_algebra (A N : MultilinearMap ℝ (fun _ : Fin s => W) ℝ)
    (e w : Fin n → W) (c c' : Fin s → Fin n → ℝ) (dφ : (Fin s → Fin n) → ℝ)
    (hdφ : ∀ r, N (fun a => e (r a)) =
      dφ r - ∑ a, A (Function.update (fun b => e (r b)) a (w (r a)))) :
    ∑ r : Fin s → Fin n, ((∑ a, (∏ j ∈ Finset.univ.erase a, c j (r j)) • c' a (r a)) *
        A (fun a => e (r a)) + (∏ a, c a (r a)) * dφ r) =
      N (fun a => ∑ i, c a i • e i) +
        ∑ a, A (Function.update (fun b => ∑ i, c b i • e i) a
          (∑ i, (c' a i • e i + c a i • w i))) := by
  classical
  -- the split of the updated slot
  have hsplit : ∀ a, A (Function.update (fun b => ∑ i, c b i • e i) a
      (∑ i, (c' a i • e i + c a i • w i))) =
      A (fun b => ∑ i, (Function.update c a (c' a)) b i • e i) +
        A (fun b => ∑ i, c b i • (Function.update (fun _ : Fin s => e) a w) b i) := by
    intro a
    have h1 : (∑ i, (c' a i • e i + c a i • w i)) =
        (∑ i, c' a i • e i) + ∑ i, c a i • w i := Finset.sum_add_distrib
    rw [h1, MultilinearMap.map_update_add]
    congr 1
    · congr 1
      funext b
      by_cases hb : b = a
      · subst hb
        simp
      · simp [Function.update_of_ne hb]
    · congr 1
      funext b
      by_cases hb : b = a
      · subst hb
        simp
      · simp [Function.update_of_ne hb]
  simp_rw [hsplit, multilinear_expand]
  rw [Finset.sum_add_distrib]
  simp only [Finset.sum_add_distrib, hdφ, mul_sub, Finset.mul_sum]
  -- the coefficients of the updated products
  have hprod : ∀ (a : Fin s) (r : Fin s → Fin n),
      ∏ b, Function.update c a (c' a) b (r b) =
        (∏ j ∈ Finset.univ.erase a, c j (r j)) * c' a (r a) := by
    intro a r
    rw [← Finset.mul_prod_erase Finset.univ _ (Finset.mem_univ a)]
    simp only [Function.update_self]
    rw [mul_comm]
    congr 1
    refine Finset.prod_congr rfl fun j hj => ?_
    rw [Function.update_of_ne (Finset.ne_of_mem_erase hj)]
  have hupd : ∀ (a : Fin s) (r : Fin s → Fin n),
      A (fun b => Function.update (fun _ : Fin s => e) a w b (r b)) =
        A (Function.update (fun b => e (r b)) a (w (r a))) := by
    intro a r
    congr 1
    funext b
    by_cases hb : b = a
    · subst hb
      simp
    · simp [Function.update_of_ne hb]
  simp only [hprod, hupd, Finset.sum_mul, smul_eq_mul, Finset.sum_sub_distrib]
  have h1 : (∑ r : Fin s → Fin n, ∑ a, (∏ j ∈ Finset.univ.erase a, c j (r j)) * c' a (r a) *
      A (fun b => e (r b))) = ∑ a, ∑ r : Fin s → Fin n,
        (∏ j ∈ Finset.univ.erase a, c j (r j)) * c' a (r a) * A (fun b => e (r b)) :=
    Finset.sum_comm
  have h2 : (∑ r : Fin s → Fin n, ∑ a, (∏ b, c b (r b)) *
      A (Function.update (fun b => e (r b)) a (w (r a)))) = ∑ a, ∑ r : Fin s → Fin n,
        (∏ b, c b (r b)) * A (Function.update (fun b => e (r b)) a (w (r a))) :=
    Finset.sum_comm
  linarith [h1, h2]

end Algebra

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M]

omit [I.Boundaryless] [T2Space M] in
/-- A vector field along a curve near `t₀` in the coordinate frame of the chart at `γ(t₀)`. -/
theorem along_frame_expand (γ : ℝ → M) (t₀ : ℝ) (hγ : ContinuousAt γ t₀)
    (V : ∀ t, TangentSpace I (γ t)) :
    ∀ᶠ t in 𝓝 t₀, V t = ∑ i, (Module.finBasis ℝ E).coord i (chartRepAt (I := I) γ V t₀ t) •
      tangentConstInChart (𝕜 := ℝ) (I := I) (γ t₀) ((Module.finBasis ℝ E) i) (γ t) := by
  set e := trivializationAt E (TangentSpace I) (γ t₀) with he
  have hmem : ∀ᶠ t in 𝓝 t₀, γ t ∈ e.baseSet :=
    hγ.preimage_mem_nhds (e.open_baseSet.mem_nhds (FiberBundle.mem_baseSet_trivializationAt' _))
  filter_upwards [hmem] with t ht
  have h1 : V t = e.symmL ℝ (γ t) (e.continuousLinearMapAt ℝ (γ t) (V t)) :=
    (e.symmL_continuousLinearMapAt ht (V t)).symm
  conv_lhs => rw [h1, ← (Module.finBasis ℝ E).sum_repr (e.continuousLinearMapAt ℝ (γ t) (V t))]
  rw [map_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [map_smul]
  rfl

omit [FiniteDimensional ℝ E] [I.Boundaryless] [T2Space M] in
/-- The chart representative of a frame field along the curve is eventually constant. -/
theorem chartRep_frame_eventually (γ : ℝ → M) (t₀ : ℝ) (hγ : ContinuousAt γ t₀) (v : E) :
    chartRepAt (I := I) γ
        (fun t => tangentConstInChart (𝕜 := ℝ) (I := I) (γ t₀) v (γ t)) t₀ =ᶠ[𝓝 t₀]
      fun _ => v := by
  set e := trivializationAt E (TangentSpace I) (γ t₀) with he
  have hmem : ∀ᶠ t in 𝓝 t₀, γ t ∈ e.baseSet :=
    hγ.preimage_mem_nhds (e.open_baseSet.mem_nhds (FiberBundle.mem_baseSet_trivializationAt' _))
  filter_upwards [hmem] with t ht
  exact e.continuousLinearMapAt_symmL ht v

/-- The covariant derivative along the curve in the coordinate frame. -/
theorem covDerivAlong_frame (g : SmoothRiemannianMetric I M) (γ : ℝ → M) (t₀ : ℝ)
    (hγ : ContMDiffAt 𝓘(ℝ, ℝ) I 1 γ t₀) (V : ∀ t, TangentSpace I (γ t))
    (hV : DifferentiableAt ℝ (chartRepAt (I := I) γ V t₀) t₀) :
    covDerivAlong (I := I) g γ V t₀ =
      ∑ i, (deriv (fun t => (Module.finBasis ℝ E).coord i (chartRepAt (I := I) γ V t₀ t)) t₀ •
          tangentConstInChart (𝕜 := ℝ) (I := I) (γ t₀) ((Module.finBasis ℝ E) i) (γ t₀) +
        (Module.finBasis ℝ E).coord i (chartRepAt (I := I) γ V t₀ t₀) •
          (LeviCivita (I := I) g).toFun
            (tangentConstInChart (𝕜 := ℝ) (I := I) (γ t₀) ((Module.finBasis ℝ E) i))
            (γ t₀) (mfderiv 𝓘(ℝ, ℝ) I γ t₀ (1 : ℝ))) := by
  set b := Module.finBasis ℝ E
  have hc : ∀ i, DifferentiableAt ℝ (fun t => b.coord i (chartRepAt (I := I) γ V t₀ t)) t₀ :=
    fun i => (LinearMap.toContinuousLinearMap (b.coord i)).differentiableAt.comp t₀ hV
  have hE : ∀ i, DifferentiableAt ℝ (chartRepAt (I := I) γ
      (fun t => tangentConstInChart (𝕜 := ℝ) (I := I) (γ t₀) (b i) (γ t)) t₀) t₀ := by
    intro i
    exact ((chartRep_frame_eventually γ t₀ hγ.continuousAt (b i)).differentiableAt_iff).mpr
      (differentiableAt_const _)
  rw [covDerivAlong_congr_of_eventuallyEq g γ (along_frame_expand γ t₀ hγ.continuousAt V)]
  rw [covDerivAlong_sum g γ Finset.univ _ t₀ (fun i _ => by
    rw [chartRepAt_smulFun]
    exact (hc i).smul (hE i))]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [covDerivAlong_smulFun g γ _ _ t₀ (hc i) (hE i)]
  congr 2
  exact covDerivAlong_eq_leviCivita_of_eventuallyEq g γ t₀ hγ
    (mdifferentiableAt_tangentConstInChart_of_mem (b i)
      (FiberBundle.mem_baseSet_trivializationAt' (γ t₀))) EventuallyEq.rfl

omit [FiniteDimensional ℝ E] [I.Boundaryless] [T2Space M] in
/-- The frame fields of a chart are smooth sections at the center. -/
theorem contMDiffAt_frame (x₀ : M) (v : E) :
    ContMDiffAt I (I.prod 𝓘(ℝ, E)) ∞ (fun p : M =>
      (⟨p, tangentConstInChart (𝕜 := ℝ) (I := I) x₀ v p⟩ :
        TotalSpace E (TangentSpace I : M → Type _))) x₀ := by
  set e := trivializationAt E (TangentSpace I) x₀ with he
  have hx : x₀ ∈ e.baseSet := FiberBundle.mem_baseSet_trivializationAt' x₀
  refine (e.contMDiffAt_section_iff hx).mpr ?_
  have hconst : (fun p : M => (e ⟨p, tangentConstInChart (𝕜 := ℝ) (I := I) x₀ v p⟩).2) =ᶠ[𝓝 x₀]
      fun _ => v := by
    filter_upwards [e.open_baseSet.mem_nhds hx] with p hp
    change (e ⟨p, e.symmL ℝ p v⟩).2 = v
    rw [Trivialization.symmL_apply, e.apply_mk_symm hp]
    exact hp
  exact contMDiffAt_const.congr_of_eventuallyEq hconst

/-- **The derivative of a tensor along a curve**:
`d/dt α(V(t)) = (∇α)(γ'(t), V(t)) + Σ_a α(…, D_t V_a(t), …)`. -/
theorem tensor_hasDerivAt_along (g : SmoothRiemannianMetric I M) {s : ℕ}
    (α : Tensor0SField (I := I) (M := M) (n := ∞) s) (γ : ℝ → M) (t₀ : ℝ)
    (hγ : ContMDiffAt 𝓘(ℝ, ℝ) I 1 γ t₀) (V : Fin s → ∀ t, TangentSpace I (γ t))
    (hV : ∀ a, DifferentiableAt ℝ (chartRepAt (I := I) γ (V a) t₀) t₀) :
    HasDerivAt (fun t => α (γ t) (fun a => V a t))
      (metricNabla0S g α (γ t₀) (Fin.cons (mfderiv 𝓘(ℝ, ℝ) I γ t₀ (1 : ℝ)) (fun a => V a t₀)) +
        ∑ a, α (γ t₀) (Function.update (fun b => V b t₀) a (covDerivAlong (I := I) g γ (V a) t₀)))
      t₀ := by
  classical
  set x₀ := γ t₀ with hx₀
  set b := Module.finBasis ℝ E with hb
  let Efr : Fin (Module.finrank ℝ E) → (p : M) → TangentSpace I p :=
    fun i => tangentConstInChart (𝕜 := ℝ) (I := I) x₀ (b i)
  let c : Fin s → Fin (Module.finrank ℝ E) → ℝ → ℝ :=
    fun a i t => b.coord i (chartRepAt (I := I) γ (V a) t₀ t)
  let c' : Fin s → Fin (Module.finrank ℝ E) → ℝ :=
    fun a i => b.coord i (deriv (chartRepAt (I := I) γ (V a) t₀) t₀)
  let φ : (Fin s → Fin (Module.finrank ℝ E)) → M → ℝ := fun r p => α p (fun a => Efr (r a) p)
  set v₀ := mfderiv 𝓘(ℝ, ℝ) I γ t₀ (1 : ℝ) with hv₀
  -- the derivatives of the coefficients
  have hc : ∀ a i, HasDerivAt (c a i) (c' a i) t₀ := fun a i =>
    (LinearMap.toContinuousLinearMap (b.coord i)).hasFDerivAt.comp_hasDerivAt t₀
      (hV a).hasDerivAt
  -- the derivatives of the frame values of `α` along the curve
  have hφsmooth : ∀ r, ContMDiffAt I 𝓘(ℝ, ℝ) ∞ (φ r) x₀ := fun r =>
    tensor0S_eval_tangentConstInChart_contMDiffAt (𝕜 := ℝ) α x₀ r
  have hγd : MDifferentiableAt 𝓘(ℝ, ℝ) I γ t₀ := hγ.mdifferentiableAt (by simp)
  have hφ : ∀ r, HasDerivAt (fun t => φ r (γ t)) (mvfderiv (I := I) (φ r) x₀ v₀) t₀ := by
    intro r
    have hd : MDifferentiableAt I 𝓘(ℝ, ℝ) (φ r) x₀ := (hφsmooth r).mdifferentiableAt (by simp)
    have hm := hd.hasMFDerivAt.comp t₀ hγd.hasMFDerivAt
    have hf := hasMFDerivAt_iff_hasFDerivAt.mp hm
    exact hf.hasDerivAt
  -- the expansion of the function near `t₀`
  have hexpV : ∀ᶠ t in 𝓝 t₀, ∀ a, V a t = ∑ i, c a i t • Efr i (γ t) :=
    Filter.eventually_all.mpr fun a => along_frame_expand γ t₀ hγ.continuousAt (V a)
  have hexp : (fun t => α (γ t) (fun a => V a t)) =ᶠ[𝓝 t₀]
      fun t => ∑ r : Fin s → Fin (Module.finrank ℝ E), (∏ a, c a (r a) t) * φ r (γ t) := by
    filter_upwards [hexpV] with t ht
    have h1 : (fun a => V a t) = fun a => ∑ i, c a i t • Efr i (γ t) := funext ht
    rw [h1]
    exact multilinear_expand (α (γ t)).toMultilinearMap (fun a i => c a i t)
      (fun _ i => Efr i (γ t))
  -- the derivative of the expansion
  have hD := HasDerivAt.fun_sum (u := Finset.univ)
    (A := fun r t => (∏ a, c a (r a) t) * φ r (γ t))
    (fun r _ => (HasDerivAt.fun_finsetProd (u := Finset.univ) (fun a _ => hc a (r a))).mul (hφ r))
  refine (hD.congr_of_eventuallyEq hexp).congr_deriv ?_
  -- the Leibniz formula in the frame
  obtain ⟨X, hX⟩ := ContMDiffSection.exists_eq_at (I := I) (F := E)
    (V := (TangentSpace I : M → Type _)) (n := (⊤ : ℕ∞)) x₀ v₀
  have hreal : TotalNabla0SRealizes s (metricCov g) α (metricNabla0S g α) :=
    totalNabla0S_realizes _ _ _ _
  have hcons := hreal X x₀ (fun a => V a t₀)
  rw [hX] at hcons
  have hcov : ∀ i, (LeviCivita (I := I) g).toFun (Efr i) x₀ v₀ = metricCov g (Efr i) x₀ (X x₀) := by
    intro i
    rw [hX]
    rfl
  have hframe : ∀ r : Fin s → Fin (Module.finrank ℝ E),
      nabla0SFun s (metricCov g) X α x₀ (fun a => Efr (r a) x₀) =
        mvfderiv (I := I) (φ r) x₀ v₀ -
          ∑ a, α x₀ (Function.update (fun b' => Efr (r b') x₀) a
            ((LeviCivita (I := I) g).toFun (Efr (r a)) x₀ v₀)) := by
    intro r
    have h := nabla0SFun_eval_coordFrame_moving (𝕜 := ℝ) (metricCov g) X (fun a => Efr (r a)) α x₀
      ((hφsmooth r).mdifferentiableAt (by simp))
      (fun a => mdifferentiableAt_tangentConstInChart_of_mem (b (r a))
        (FiberBundle.mem_baseSet_trivializationAt' x₀))
      (fun a => tangentFieldModelInChart_differentiableWithinAt_center_of_contMDiffAt
        (Efr (r a)) x₀ (contMDiffAt_frame x₀ (b (r a))))
      (fun a i => tangentFieldModelInChart_coord_mdiffAt_center_of_contMDiffAt
        (Efr (r a)) x₀ (contMDiffAt_frame x₀ (b (r a))) i)
    rw [h, hX]
    simp_rw [hcov]
    rw [hX]
  -- the values at `t₀`
  have hV0 : ∀ a, V a t₀ = ∑ i, c a i t₀ • Efr i x₀ := (hexpV.self_of_nhds)
  have hcd : ∀ a, covDerivAlong (I := I) g γ (V a) t₀ =
      ∑ i, (c' a i • Efr i x₀ + c a i t₀ • (LeviCivita (I := I) g).toFun (Efr i) x₀ v₀) := by
    intro a
    rw [covDerivAlong_frame g γ t₀ hγ (V a) (hV a)]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [(hc a i).deriv]
  have hfun : (fun b' => V b' t₀) = fun b' => ∑ i, c b' i t₀ • Efr i x₀ := funext hV0
  rw [hcons, hfun]
  simp_rw [hcd]
  exact frame_algebra (α x₀).toMultilinearMap
    (nabla0SFun s (metricCov g) X α x₀).toMultilinearMap (fun i => Efr i x₀)
    (fun i => (LeviCivita (I := I) g).toFun (Efr i) x₀ v₀) (fun a i => c a i t₀) c'
    (fun r => mvfderiv (I := I) (φ r) x₀ v₀) hframe

/-- The velocity field of a curve. -/
def velocity (γ : ℝ → M) : ∀ t, TangentSpace I (γ t) := fun t => mfderiv 𝓘(ℝ, ℝ) I γ t (1 : ℝ)

omit [FiniteDimensional ℝ E] [I.Boundaryless] [T2Space M] in
theorem velocity_total_contMDiff {γ : ℝ → M} (hγ : ContMDiff 𝓘(ℝ, ℝ) I ∞ γ) :
    ContMDiff 𝓘(ℝ, ℝ) I.tangent ∞ (fun t =>
      (⟨γ t, velocity γ t⟩ : TangentBundle I M)) := by
  have hconst : ContMDiff 𝓘(ℝ, ℝ) (𝓘(ℝ, ℝ)).tangent ∞
      (fun t : ℝ => (⟨t, (1 : ℝ)⟩ : TangentBundle 𝓘(ℝ, ℝ) ℝ)) :=
    contMDiff_vectorSpace_iff_contDiff.mpr contDiff_const
  exact (hγ.contMDiff_tangentMap (m := ∞) (by simp)).comp hconst

omit [FiniteDimensional ℝ E] [I.Boundaryless] [T2Space M] in
theorem velocity_chartRep_differentiable {γ : ℝ → M} (hγ : ContMDiff 𝓘(ℝ, ℝ) I ∞ γ) (t : ℝ) :
    DifferentiableAt ℝ (chartRepAt (I := I) γ (velocity γ) t) t :=
  chartRepAt_differentiableAt_of_total_contMDiffAt
    (((velocity_total_contMDiff hγ).contMDiffAt (x := t)).of_le (by decide))

/-- **Along parallel fields, the derivative of a tensor is its covariant derivative in the
direction of the curve.** -/
theorem tensor_hasDerivAt_parallel (g : SmoothRiemannianMetric I M) {s : ℕ}
    (α : Tensor0SField (I := I) (M := M) (n := ∞) s) (γ : ℝ → M) (t₀ : ℝ)
    (hγ : ContMDiffAt 𝓘(ℝ, ℝ) I 1 γ t₀) (P : Fin s → ∀ t, TangentSpace I (γ t))
    (hPd : ∀ a, DifferentiableAt ℝ (chartRepAt (I := I) γ (P a) t₀) t₀)
    (hPpar : ∀ a, covDerivAlong (I := I) g γ (P a) t₀ = 0) :
    HasDerivAt (fun t => α (γ t) (fun a => P a t))
      (metricNabla0S g α (γ t₀) (Fin.cons (velocity γ t₀) (fun a => P a t₀))) t₀ := by
  have h := tensor_hasDerivAt_along g α γ t₀ hγ P hPd
  have hz : ∑ a, α (γ t₀) (Function.update (fun b => P b t₀) a
      (covDerivAlong (I := I) g γ (P a) t₀)) = 0 := by
    refine Finset.sum_eq_zero fun a _ => ?_
    rw [hPpar a]
    exact (α (γ t₀)).map_update_zero _ a
  rw [hz, add_zero] at h
  exact h

/-- **The second derivative along a geodesic and parallel fields.** -/
theorem tensor_hasDerivAt_parallel_second (g : SmoothRiemannianMetric I M) {s : ℕ}
    (α : Tensor0SField (I := I) (M := M) (n := ∞) s) (γ : ℝ → M) (t₀ : ℝ)
    (hγ : ContMDiff 𝓘(ℝ, ℝ) I ∞ γ) (hgeo : covDerivAlong (I := I) g γ (velocity γ) t₀ = 0)
    (P : Fin s → ∀ t, TangentSpace I (γ t))
    (hPd : ∀ a, DifferentiableAt ℝ (chartRepAt (I := I) γ (P a) t₀) t₀)
    (hPpar : ∀ a, covDerivAlong (I := I) g γ (P a) t₀ = 0) :
    HasDerivAt (fun t => metricNabla0S g α (γ t) (Fin.cons (velocity γ t) (fun a => P a t)))
      (metricNabla0S g (metricNabla0S g α) (γ t₀)
        (Fin.cons (velocity γ t₀) (Fin.cons (velocity γ t₀) (fun a => P a t₀)))) t₀ := by
  let W : Fin (s + 1) → ∀ t, TangentSpace I (γ t) := Fin.cons (velocity γ) P
  have hW : ∀ t, (fun a => W a t) = Fin.cons (velocity γ t) (fun a => P a t) := by
    intro t
    funext a
    refine Fin.cases ?_ (fun i => ?_) a <;> rfl
  have hWd : ∀ a, DifferentiableAt ℝ (chartRepAt (I := I) γ (W a) t₀) t₀ := by
    intro a
    refine Fin.cases ?_ (fun i => ?_) a
    · exact velocity_chartRep_differentiable hγ t₀
    · exact hPd i
  have hWpar : ∀ a, covDerivAlong (I := I) g γ (W a) t₀ = 0 := by
    intro a
    refine Fin.cases ?_ (fun i => ?_) a
    · exact hgeo
    · exact hPpar i
  have h := tensor_hasDerivAt_parallel g (metricNabla0S g α) γ t₀
    ((hγ.contMDiffAt).of_le (by decide)) W hWd hWpar
  simp only [hW] at h
  exact h

/-- The real Landau inequality: `|f'(0)| ≤ 2A/L + B L` from `|f| ≤ A` and `|f''| ≤ B` on
`[0, L]`. -/
theorem landau_real {f f₁ f₂ : ℝ → ℝ} {L A B : ℝ} (hL : 0 < L)
    (hf : ∀ t ∈ Icc 0 L, HasDerivAt f (f₁ t) t) (hf₁ : ∀ t ∈ Icc 0 L, HasDerivAt f₁ (f₂ t) t)
    (hA : ∀ t ∈ Icc 0 L, |f t| ≤ A) (hB : ∀ t ∈ Icc 0 L, |f₂ t| ≤ B) :
    |f₁ 0| ≤ 2 * A / L + B * L := by
  have h0 : (0 : ℝ) ∈ Icc 0 L := ⟨le_rfl, hL.le⟩
  have hLm : L ∈ Icc 0 L := ⟨hL.le, le_rfl⟩
  have hB0 : 0 ≤ B := (abs_nonneg _).trans (hB 0 h0)
  -- the first derivative stays within `B L` of its initial value
  have h1 : ∀ t ∈ Icc 0 L, ‖f₁ t - f₁ 0‖ ≤ B * (t - 0) :=
    norm_image_sub_le_of_norm_deriv_le_segment' (fun t ht => (hf₁ t ht).hasDerivWithinAt)
      (fun t ht => hB t (Ico_subset_Icc_self ht))
  -- the remainder of the first order expansion
  have h2 : ‖(f L - L * f₁ 0) - (f 0 - 0 * f₁ 0)‖ ≤ (B * L) * (L - 0) := by
    refine norm_image_sub_le_of_norm_deriv_le_segment' (f := fun t => f t - t * f₁ 0)
      (f' := fun t => f₁ t - f₁ 0) (fun t ht => ?_) (fun t ht => ?_) L hLm
    · have h3 := (hf t ht).sub ((hasDerivAt_id t).mul_const (f₁ 0))
      have h4 : HasDerivAt (fun t => f t - t * f₁ 0) (f₁ t - f₁ 0) t := by
        convert h3 using 1 <;> first | (funext x; simp) | ring | rfl
      exact h4.hasDerivWithinAt
    · have ht' := Ico_subset_Icc_self ht
      have := h1 t ht'
      calc ‖f₁ t - f₁ 0‖ ≤ B * (t - 0) := this
        _ ≤ B * L := by
          apply mul_le_mul_of_nonneg_left _ hB0
          linarith [ht'.2]
  rw [Real.norm_eq_abs] at h2
  have hAL := hA L hLm
  have hA0 := hA 0 h0
  have hkey : L * |f₁ 0| ≤ 2 * A + B * L * L := by
    have habs : |L * f₁ 0| ≤ |f L| + |f 0| + |(f L - L * f₁ 0) - (f 0 - 0 * f₁ 0)| := by
      rw [abs_le]
      constructor <;> linarith [le_abs_self (f L), neg_abs_le (f L), le_abs_self (f 0),
        neg_abs_le (f 0), le_abs_self ((f L - L * f₁ 0) - (f 0 - 0 * f₁ 0)),
        neg_abs_le ((f L - L * f₁ 0) - (f 0 - 0 * f₁ 0))]
    rw [abs_mul, abs_of_pos hL] at habs
    linarith
  rw [div_add' _ _ _ hL.ne', le_div_iff₀ hL]
  nlinarith [hkey]

/-- **The Landau inequality along a geodesic**: for parallel fields `P_a` along a geodesic `γ`
on `[0, L]`, `|∇α(γ'(0), P(0))| ≤ 2A/L + B L` when `|α(P(t))| ≤ A` and
`|∇²α(γ', γ', P(t))| ≤ B` on `[0, L]`. -/
theorem landau_along_geodesic (g : SmoothRiemannianMetric I M) {s : ℕ}
    (α : Tensor0SField (I := I) (M := M) (n := ∞) s) (γ : ℝ → M)
    (hγ : ContMDiff 𝓘(ℝ, ℝ) I ∞ γ) {L A B : ℝ} (hL : 0 < L)
    (hgeo : ∀ t ∈ Icc 0 L, covDerivAlong (I := I) g γ (velocity γ) t = 0)
    (P : Fin s → ∀ t, TangentSpace I (γ t))
    (hPd : ∀ a, ∀ t ∈ Icc 0 L, DifferentiableAt ℝ (chartRepAt (I := I) γ (P a) t) t)
    (hPpar : ∀ a, ∀ t ∈ Icc 0 L, covDerivAlong (I := I) g γ (P a) t = 0)
    (hA : ∀ t ∈ Icc 0 L, |α (γ t) (fun a => P a t)| ≤ A)
    (hB : ∀ t ∈ Icc 0 L, |metricNabla0S g (metricNabla0S g α) (γ t)
      (Fin.cons (velocity γ t) (Fin.cons (velocity γ t) (fun a => P a t)))| ≤ B) :
    |metricNabla0S g α (γ 0) (Fin.cons (velocity γ 0) (fun a => P a 0))| ≤ 2 * A / L + B * L :=
  landau_real (f := fun t => α (γ t) (fun a => P a t))
    (f₁ := fun t => metricNabla0S g α (γ t) (Fin.cons (velocity γ t) (fun a => P a t)))
    (f₂ := fun t => metricNabla0S g (metricNabla0S g α) (γ t)
      (Fin.cons (velocity γ t) (Fin.cons (velocity γ t) (fun a => P a t)))) hL
    (fun t ht => tensor_hasDerivAt_parallel g α γ t ((hγ.contMDiffAt).of_le (by decide)) P
      (fun a => hPd a t ht) (fun a => hPpar a t ht))
    (fun t ht => tensor_hasDerivAt_parallel_second g α γ t hγ (hgeo t ht) P
      (fun a => hPd a t ht) (fun a => hPpar a t ht)) hA hB

omit [T2Space M] in
/-- Parallel fields keep their inner products on `[0, L]`. -/
theorem parallel_inner_const (g : SmoothRiemannianMetric I M) (γ : ℝ → M)
    (hγ : ContMDiff 𝓘(ℝ, ℝ) I ∞ γ) {L : ℝ} (V W : ∀ t, TangentSpace I (γ t))
    (hVd : ∀ t ∈ Icc 0 L, DifferentiableAt ℝ (chartRepAt (I := I) γ V t) t)
    (hWd : ∀ t ∈ Icc 0 L, DifferentiableAt ℝ (chartRepAt (I := I) γ W t) t)
    (hV : ∀ t ∈ Icc 0 L, covDerivAlong (I := I) g γ V t = 0)
    (hW : ∀ t ∈ Icc 0 L, covDerivAlong (I := I) g γ W t = 0) :
    ∀ t ∈ Icc 0 L, g.inner (γ t) (V t) (W t) = g.inner (γ 0) (V 0) (W 0) := by
  intro t ht
  have h := norm_image_sub_le_of_norm_deriv_le_segment' (C := 0)
    (f := fun t => g.inner (γ t) (V t) (W t)) (f' := fun _ => 0) (fun u hu => ?_)
    (fun u _ => by simp) t ht
  · rw [zero_mul, norm_le_zero_iff, sub_eq_zero] at h
    exact h
  · have hd := inner_deriv_at (I := I) (n := ∞) (by simp) g γ V W u hγ.contMDiffAt (hVd u hu)
      (hWd u hu)
    rw [hV u hu, hW u hu] at hd
    simp only [map_zero, zero_apply, add_zero] at hd
    exact hd.hasDerivWithinAt

/-- **The Landau inequality along a geodesic with operator bounds**: if along a geodesic
`γ` on `[0, L]` the tensor and its second derivative satisfy `|α(v)| ≤ K₀ Π |v_a|` and
`|∇²α(u, u', v)| ≤ K₂ |u| |u'| Π |v_a|`, then
`|∇α(γ'(0), v)| ≤ (2 K₀ / L + K₂ |γ'(0)|² L) Π |v_a|` for all `v` at `γ(0)`. -/
theorem landau_geodesic_bound (g : SmoothRiemannianMetric I M) {s : ℕ}
    (α : Tensor0SField (I := I) (M := M) (n := ∞) s) (γ : ℝ → M)
    (hγ : ContMDiff 𝓘(ℝ, ℝ) I ∞ γ) {L K₀ K₂ : ℝ} (hL : 0 < L)
    (hgeo : ∀ t ∈ Icc 0 L, covDerivAlong (I := I) g γ (velocity γ) t = 0)
    (hK₀ : ∀ t ∈ Icc 0 L, ∀ v : Fin s → TangentSpace I (γ t),
      |α (γ t) v| ≤ K₀ * ∏ a, Real.sqrt (g.inner (γ t) (v a) (v a)))
    (hK₂ : ∀ t ∈ Icc 0 L, ∀ (u u' : TangentSpace I (γ t)) (v : Fin s → TangentSpace I (γ t)),
      |metricNabla0S g (metricNabla0S g α) (γ t) (Fin.cons u (Fin.cons u' v))| ≤
        K₂ * (Real.sqrt (g.inner (γ t) u u) * Real.sqrt (g.inner (γ t) u' u') *
          ∏ a, Real.sqrt (g.inner (γ t) (v a) (v a))))
    (v₀ : Fin s → TangentSpace I (γ 0)) :
    |metricNabla0S g α (γ 0) (Fin.cons (velocity γ 0) v₀)| ≤
      (2 * K₀ / L + K₂ * g.inner (γ 0) (velocity γ 0) (velocity γ 0) * L) *
        ∏ a, Real.sqrt (g.inner (γ 0) (v₀ a) (v₀ a)) := by
  have hγ2 : ContMDiff 𝓘(ℝ, ℝ) I (2 : ℕ∞) γ := hγ.of_le (by decide)
  let P : Fin s → ∀ t, TangentSpace I (γ t) := fun a =>
    parallelTransportSectionOnIcc (I := I) g γ hγ2 hL (v₀ a)
  have hPd : ∀ a, ∀ t ∈ Icc 0 L, DifferentiableAt ℝ (chartRepAt (I := I) γ (P a) t) t :=
    fun a t ht => parallelTransportSectionOnIcc_differentiableAt g γ hγ2 hL (v₀ a) ht
  have hPpar : ∀ a, ∀ t ∈ Icc 0 L, covDerivAlong (I := I) g γ (P a) t = 0 :=
    fun a t ht => parallelTransportSectionOnIcc_covDerivAlong g γ hγ2 hL (v₀ a) ht
  have hP0 : ∀ a, P a 0 = v₀ a := fun a => parallelTransportSectionOnIcc_initial g γ hγ2 hL (v₀ a)
  have hvd : ∀ t ∈ Icc 0 L, DifferentiableAt ℝ (chartRepAt (I := I) γ (velocity γ) t) t :=
    fun t _ => velocity_chartRep_differentiable hγ t
  -- the norms are constant
  have hPn : ∀ a, ∀ t ∈ Icc 0 L, g.inner (γ t) (P a t) (P a t) = g.inner (γ 0) (v₀ a) (v₀ a) := by
    intro a t ht
    rw [parallel_inner_const g γ hγ (P a) (P a) (hPd a) (hPd a) (hPpar a) (hPpar a) t ht, hP0]
  have hvn : ∀ t ∈ Icc 0 L, g.inner (γ t) (velocity γ t) (velocity γ t) =
      g.inner (γ 0) (velocity γ 0) (velocity γ 0) :=
    parallel_inner_const g γ hγ _ _ hvd hvd hgeo hgeo
  have hv0 : 0 ≤ g.inner (γ 0) (velocity γ 0) (velocity γ 0) :=
    by
      rcases eq_or_ne (velocity (I := I) γ 0) 0 with h0 | h0
      · rw [h0]; simp
      · exact (g.pos _ _ h0).le
  set Pr0 := ∏ a, Real.sqrt (g.inner (γ 0) (v₀ a) (v₀ a)) with hPr0
  have h := landau_along_geodesic g α γ hγ hL hgeo P hPd hPpar
    (A := K₀ * Pr0) (B := K₂ * g.inner (γ 0) (velocity γ 0) (velocity γ 0) * Pr0)
    (fun t ht => by
      have h1 := hK₀ t ht (fun a => P a t)
      simp only [hPn _ t ht] at h1
      exact h1)
    (fun t ht => by
      have h1 := hK₂ t ht (velocity γ t) (velocity γ t) (fun a => P a t)
      simp only [hPn _ t ht, hvn t ht] at h1
      rw [← Real.sqrt_mul hv0, Real.sqrt_mul_self hv0] at h1
      calc _ ≤ _ := h1
        _ = K₂ * g.inner (γ 0) (velocity γ 0) (velocity γ 0) * Pr0 := by ring)
  have hfun : (fun a => P a 0) = v₀ := funext hP0
  rw [hfun] at h
  calc _ ≤ 2 * (K₀ * Pr0) / L + K₂ * g.inner (γ 0) (velocity γ 0) (velocity γ 0) * Pr0 * L := h
    _ = _ := by ring

end BryantVerification.Interpolation
