import BryantSymmetry.PullbackCovariantDerivative

/-!
# The Gauss operator: the covariant derivatives of pulled-back tensors in all orders

Let `H` be a smooth `(0, 2)` tensor field and `Y` a smooth vector field on a Riemannian manifold
`(M, g)`.  The **Gauss operator** takes a `(0, k)` tensor field `S` to the `(0, k + 1)` tensor
field

  `𝒟S(a, b_1, …, b_k) = (∇S)(a, b_1, …, b_k) - Σ_i H(a, b_i) S(b_1, …, Y, …, b_k)`

(`gaussOp`, `gaussOp_apply`): the covariant derivative of `S` with respect to the connection
`∇ + H ⊗ Y`.  If `ι : N → M` is a smooth map whose second fundamental form is
`B(u, v) = -H(dι u, dι v) Y`, then (`metricNabla0S_pullback_eq_gaussOp`)

  `∇^N (ι^* S) = ι^* (𝒟S)`

as tensor fields on `N` (from `metricNabla0S_pullback`), and for a `(0, 2)` tensor field `T` and every order `a`
(`covDerivOfField_pullback`)

  `(∇^N)^a (ι^* T) = ι^* (𝒟^a T)`.

For an isometric immersion into a level of a function `F` the hypothesis holds when
`H(a, b) Y = (D²F(a, b) / |∇F|²) ∇F` on the image (`secondFundamentalForm_level_eq`).  This is
the Gauss formula in all orders for the tensors on the levels of the soliton: the third step of
the proof of Proposition 3.1 of [Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264).
-/

set_option autoImplicit false
noncomputable section
open Bundle Manifold Set Filter Function
open scoped Manifold ContDiff Topology BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.TensorPullback
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.TensorLieDeriv DifferentialGeometry.PDE.DeTurck
open DifferentialGeometry.PDE.RicciFlow.Pullback DifferentialGeometry.PDE.RicciFlow
open BryantVerification.LevelGeometry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

section Vectors

variable {V : Type*} [Zero V]

theorem vec2_update_one (a b : V) : Function.update (![a, 0] : Fin 2 → V) 1 b = ![a, b] := by
  funext j
  fin_cases j <;> simp

theorem vec2_update_zero (a b : V) : Function.update (![0, b] : Fin 2 → V) 0 a = ![a, b] := by
  funext j
  fin_cases j <;> simp

end Vectors

section Model

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]

omit [FiniteDimensional ℝ E] in
/-- The identity in all slots but one. -/
theorem update_id_apply {k : ℕ} (L : E →L[ℝ] E) (i : Fin k) (b : Fin k → E) :
    (fun j => (Function.update (fun _ : Fin k => ContinuousLinearMap.id ℝ E) i L j) (b j)) =
      Function.update b i (L (b i)) := by
  funext j
  by_cases hj : j = i
  · subst hj
    simp
  · simp [Function.update_of_ne hj]

omit [FiniteDimensional ℝ E] in
/-- One term of the correction: `b ↦ h(a, b_i) s(b_1, …, y, …, b_k)`. -/
theorem corr_term_apply {k : ℕ} (h : ContinuousMultilinearMap ℝ (fun _ : Fin 2 => E) ℝ) (y : E)
    (s : ContinuousMultilinearMap ℝ (fun _ : Fin k => E) ℝ) (a : E) (i : Fin k)
    (b : Fin k → E) :
    (s.compContinuousLinearMap
      (Function.update (fun _ : Fin k => ContinuousLinearMap.id ℝ E) i
        ((h.toContinuousLinearMap ![a, 0] 1).smulRight y))) b =
      h ![a, b i] * s (Function.update b i y) := by
  rw [ContinuousMultilinearMap.compContinuousLinearMap_apply, update_id_apply,
    ContinuousLinearMap.smulRight_apply, s.map_update_smul, smul_eq_mul]
  change h (Function.update ![a, 0] 1 (b i)) * _ = _
  rw [vec2_update_one]

/-- The correction as a linear map in the first argument. -/
def corrCurried {k : ℕ} (h : ContinuousMultilinearMap ℝ (fun _ : Fin 2 => E) ℝ) (y : E)
    (s : ContinuousMultilinearMap ℝ (fun _ : Fin k => E) ℝ) :
    E →ₗ[ℝ] ContinuousMultilinearMap ℝ (fun _ : Fin k => E) ℝ where
  toFun a := ∑ i : Fin k, s.compContinuousLinearMap
    (Function.update (fun _ : Fin k => ContinuousLinearMap.id ℝ E) i
      ((h.toContinuousLinearMap ![a, 0] 1).smulRight y))
  map_add' a a' := by
    ext b
    simp only [sum_apply, add_apply, corr_term_apply]
    rw [← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun i _ => ?_
    have hadd : h ![a + a', b i] = h ![a, b i] + h ![a', b i] := by
      have := h.map_update_add ![0, b i] 0 a a'
      simpa only [vec2_update_zero] using this
    rw [hadd]
    ring
  map_smul' c a := by
    ext b
    simp only [sum_apply, smul_apply, corr_term_apply, RingHom.id_apply, smul_eq_mul]
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    have hsmul : h ![c • a, b i] = c * h ![a, b i] := by
      have := h.map_update_smul ![0, b i] 0 c a
      simpa only [vec2_update_zero, smul_eq_mul] using this
    rw [hsmul]
    ring

/-- **The correction form** `(a, b) ↦ Σ_i h(a, b_i) s(b_1, …, y, …, b_k)`. -/
def corrModel {k : ℕ} (h : ContinuousMultilinearMap ℝ (fun _ : Fin 2 => E) ℝ) (y : E)
    (s : ContinuousMultilinearMap ℝ (fun _ : Fin k => E) ℝ) :
    ContinuousMultilinearMap ℝ (fun _ : Fin (k + 1) => E) ℝ :=
  ContinuousLinearMap.uncurryLeft (Ei := fun _ : Fin (k + 1) => E)
    (LinearMap.toContinuousLinearMap (corrCurried h y s))

theorem corrModel_apply {k : ℕ} (h : ContinuousMultilinearMap ℝ (fun _ : Fin 2 => E) ℝ) (y : E)
    (s : ContinuousMultilinearMap ℝ (fun _ : Fin k => E) ℝ) (m : Fin (k + 1) → E) :
    corrModel h y s m =
      ∑ i : Fin k, h ![m 0, m i.succ] * s (Function.update (Fin.tail m) i y) := by
  rw [corrModel, ContinuousLinearMap.uncurryLeft_apply]
  change (corrCurried h y s (m 0)) (Fin.tail m) = _
  change (∑ i : Fin k, s.compContinuousLinearMap
    (Function.update (fun _ : Fin k => ContinuousLinearMap.id ℝ E) i
      ((h.toContinuousLinearMap ![m 0, 0] 1).smulRight y))) (Fin.tail m) = _
  rw [sum_apply]
  exact Finset.sum_congr rfl fun i _ => corr_term_apply h y s (m 0) i (Fin.tail m)

end Model

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [CompleteSpace E] [NeZero (Module.finrank ℝ E)]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M]

/-- The correction tensor at a point. -/
def gaussCorrValue {k : ℕ} (Hf : Tensor0SField (I := I) (M := M) (n := ∞) 2)
    (Y : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯)
    (S : Tensor0SField (I := I) (M := M) (n := ∞) k) (x : M) : Tensor0SSpace (k + 1) I x :=
  Tensor0SSpace.ofModel (I := I) (x := x)
    (corrModel (Tensor0SSpace.toModel (Hf x))
      (tangentSpaceModelContinuousLinearEquiv (I := I) x (Y x)) (Tensor0SSpace.toModel (S x)))

omit [CompleteSpace E] [NeZero (Module.finrank ℝ E)] [I.Boundaryless] [T2Space M] in
theorem gaussCorrValue_apply {k : ℕ} (Hf : Tensor0SField (I := I) (M := M) (n := ∞) 2)
    (Y : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯)
    (S : Tensor0SField (I := I) (M := M) (n := ∞) k) (x : M)
    (m : Fin (k + 1) → TangentSpace I x) :
    gaussCorrValue Hf Y S x m =
      ∑ i : Fin k, Hf x ![m 0, m i.succ] * S x (Function.update (Fin.tail m) i (Y x)) := by
  change Tensor0SSpace.eval (gaussCorrValue Hf Y S x) m = _
  rw [gaussCorrValue, Tensor0SSpace.eval_ofModel, corrModel_apply]
  refine Finset.sum_congr rfl fun i _ => ?_
  have h1 : Tensor0SSpace.toModel (Hf x)
      ![tangentSpaceModelContinuousLinearEquiv (I := I) x (m 0),
        tangentSpaceModelContinuousLinearEquiv (I := I) x (m i.succ)] =
      Hf x ![m 0, m i.succ] := by
    rw [← Tensor0SSpace.eval_eq, ← Tensor0SSpace.toModel_apply_tangent]
    apply congrArg (fun sl => Tensor0SSpace.toModel (Hf x) sl)
    funext j
    fin_cases j <;> rfl
  have h2 : Tensor0SSpace.toModel (S x)
      (Function.update (Fin.tail fun j => tangentSpaceModelContinuousLinearEquiv (I := I) x (m j)) i
        (tangentSpaceModelContinuousLinearEquiv (I := I) x (Y x))) =
      S x (Function.update (Fin.tail m) i (Y x)) := by
    rw [← Tensor0SSpace.eval_eq (S x), ← Tensor0SSpace.toModel_apply_tangent]
    apply congrArg (fun sl => Tensor0SSpace.toModel (S x) sl)
    funext j
    by_cases hj : j = i
    · subst hj
      simp only [Function.update_self]
    · simp only [Function.update_of_ne hj]
      rfl
  rw [h1, h2]

/-- **The Gauss operator** `𝒟S = ∇S - Σ_i H(·, b_i) S(…, Y, …)`. -/
def gaussOp (g : SmoothRiemannianMetric I M)
    (Hf : Tensor0SField (I := I) (M := M) (n := ∞) 2)
    (Y : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯) {k : ℕ}
    (S : Tensor0SField (I := I) (M := M) (n := ∞) k) :
    Tensor0SField (I := I) (M := M) (n := ∞) (k + 1) :=
  tensorFieldOfEval (fun x => metricNabla0S g S x - gaussCorrValue Hf Y S x) (by
    intro V x₀
    have h1 := tensor0SField_eval_smooth_slots_contMDiffAt (metricNabla0S g S) V x₀
    have h2 : ContMDiffAt I 𝓘(ℝ, ℝ) ∞ (fun x : M => ∑ i : Fin k,
        Hf x ![V 0 x, V i.succ x] *
          S x (Function.update (fun j : Fin k => V j.succ x) i (Y x))) x₀ := by
      refine contMDiffAt_finsetSum fun i _ => ?_
      have hH := tensor0SField_eval_smooth_slots_contMDiffAt Hf ![V 0, V i.succ] x₀
      have hS := tensor0SField_eval_smooth_slots_contMDiffAt S
        (Function.update (fun j : Fin k => V j.succ) i Y) x₀
      refine (hH.mul hS).congr_of_eventuallyEq (Eventually.of_forall fun x => ?_)
      have e1 : (![V 0 x, V i.succ x] : Fin 2 → TangentSpace I x) =
          fun a => (![V 0, V i.succ] a) x := by
        funext a
        fin_cases a <;> rfl
      have e2 : Function.update (fun j : Fin k => V j.succ x) i (Y x) =
          fun a => (Function.update (fun j : Fin k => V j.succ) i Y a) x := by
        funext a
        by_cases ha : a = i
        · subst ha
          simp only [Function.update_self]
        · simp only [Function.update_of_ne ha]
      change Hf x ![V 0 x, V i.succ x] *
          S x (Function.update (fun j : Fin k => V j.succ x) i (Y x)) = _
      rw [e1, e2]
      rfl
    refine (h1.sub h2).congr_of_eventuallyEq (Eventually.of_forall fun x => ?_)
    change (metricNabla0S g S x - gaussCorrValue Hf Y S x) (fun j => V j x) = _
    rw [Tensor0SSpace.sub_apply, gaussCorrValue_apply]
    rfl)

omit [CompleteSpace E] [NeZero (Module.finrank ℝ E)] [I.Boundaryless] in
theorem gaussOp_apply (g : SmoothRiemannianMetric I M)
    (Hf : Tensor0SField (I := I) (M := M) (n := ∞) 2)
    (Y : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯) {k : ℕ}
    (S : Tensor0SField (I := I) (M := M) (n := ∞) k) (x : M)
    (a : TangentSpace I x) (b : Fin k → TangentSpace I x) :
    gaussOp g Hf Y S x (Fin.cons a b) =
      metricNabla0S g S x (Fin.cons a b) -
        ∑ i : Fin k, Hf x ![a, b i] * S x (Function.update b i (Y x)) := by
  change (metricNabla0S g S x - gaussCorrValue Hf Y S x) (Fin.cons a b) = _
  rw [Tensor0SSpace.sub_apply, gaussCorrValue_apply]
  rfl

/-- The iterated Gauss operator on a `(0, 2)` tensor field: `𝒟^0 T = T`,
`𝒟^(a+1) T = 𝒟 (𝒟^a T)`. -/
def gaussIter (g : SmoothRiemannianMetric I M)
    (Hf : Tensor0SField (I := I) (M := M) (n := ∞) 2)
    (Y : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯)
    (T : Tensor0SField (I := I) (M := M) (n := ∞) 2) :
    (a : ℕ) → Tensor0SField (I := I) (M := M) (n := ∞) (a + 2) :=
  Nat.rec (motive := fun a : ℕ => Tensor0SField (I := I) (M := M) (n := ∞) (a + 2)) T
    (fun _ A => gaussOp g Hf Y A)

omit [CompleteSpace E] [NeZero (Module.finrank ℝ E)] [I.Boundaryless] in
theorem gaussIter_zero (g : SmoothRiemannianMetric I M)
    (Hf : Tensor0SField (I := I) (M := M) (n := ∞) 2)
    (Y : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯)
    (T : Tensor0SField (I := I) (M := M) (n := ∞) 2) :
    gaussIter g Hf Y T 0 = T := rfl

omit [CompleteSpace E] [NeZero (Module.finrank ℝ E)] [I.Boundaryless] in
theorem gaussIter_succ (g : SmoothRiemannianMetric I M)
    (Hf : Tensor0SField (I := I) (M := M) (n := ∞) 2)
    (Y : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯)
    (T : Tensor0SField (I := I) (M := M) (n := ∞) 2) (a : ℕ) :
    gaussIter g Hf Y T (a + 1) = gaussOp g Hf Y (gaussIter g Hf Y T a) := rfl

section Pullback

variable {EN HN N : Type*}
  [NormedAddCommGroup EN] [NormedSpace ℝ EN] [FiniteDimensional ℝ EN] [CompleteSpace EN]
  [NeZero (Module.finrank ℝ EN)]
  [TopologicalSpace HN] {IN : ModelWithCorners ℝ EN HN} [IN.Boundaryless]
  [TopologicalSpace N] [ChartedSpace HN N] [IsManifold IN ∞ N] [T2Space N]

omit [CompleteSpace E] [NeZero (Module.finrank ℝ E)] [CompleteSpace EN]
  [NeZero (Module.finrank ℝ EN)] in
/-- **The covariant derivative of a pulled-back tensor field is the pullback of the Gauss
operator**, when the second fundamental form of the map is `B(u, v) = -H(dι u, dι v) Y`. -/
theorem metricNabla0S_pullback_eq_gaussOp
    (gN : SmoothRiemannianMetric IN N) (gM : SmoothRiemannianMetric I M)
    {ι : N → M} (hι : ContMDiff IN I ∞ ι)
    (Hf : Tensor0SField (I := I) (M := M) (n := ∞) 2)
    (Y : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯)
    (hB : ∀ (y : N) (u v : TangentSpace IN y),
      secondFundamentalFormAmbientAt gN gM ι y u v =
        -(Hf (ι y) ![mfderiv IN I ι y u, mfderiv IN I ι y v]) • Y (ι y))
    {k : ℕ} (S : Tensor0SField (I := I) (M := M) (n := ∞) k) :
    metricNabla0S gN (pullbackTensorField ι hι S) =
      pullbackTensorField ι hι (gaussOp gM Hf Y S) := by
  refine DFunLike.ext _ _ fun y => ?_
  refine ContinuousMultilinearMap.ext fun m => ?_
  obtain ⟨u, v, rfl⟩ : ∃ (u : TangentSpace IN y) (v : Fin k → TangentSpace IN y),
      m = Fin.cons u v := ⟨m 0, Fin.tail m, (Fin.cons_self_tail m).symm⟩
  have hsl : (fun j => mfderiv IN I ι y ((Fin.cons u v : Fin (k + 1) → TangentSpace IN y) j)) =
      Fin.cons (mfderiv IN I ι y u) (fun a => mfderiv IN I ι y (v a)) := by
    funext j
    refine Fin.cases ?_ (fun i => ?_) j <;> rfl
  have hR := pullbackTensorField_apply ι hι (gaussOp gM Hf Y S) y (Fin.cons u v)
  rw [hsl, gaussOp_apply] at hR
  refine (metricNabla0S_pullback gN gM hι S y u v).trans (Eq.trans ?_ hR.symm)
  rw [sub_eq_add_neg, ← Finset.sum_neg_distrib]
  refine congrArg _ (Finset.sum_congr rfl fun a _ => ?_)
  rw [hB, Tensor0SSpace.map_update_smul, smul_eq_mul]
  ring

omit [CompleteSpace E] [NeZero (Module.finrank ℝ E)] [NeZero (Module.finrank ℝ EN)] in
/-- **The covariant derivatives of all orders of a pulled-back `(0, 2)` tensor field** are the
pullbacks of the iterated Gauss operator. -/
theorem covDerivOfField_pullback
    (gN : SmoothRiemannianMetric IN N) (gM : SmoothRiemannianMetric I M)
    {ι : N → M} (hι : ContMDiff IN I ∞ ι)
    (Hf : Tensor0SField (I := I) (M := M) (n := ∞) 2)
    (Y : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯)
    (hB : ∀ (y : N) (u v : TangentSpace IN y),
      secondFundamentalFormAmbientAt gN gM ι y u v =
        -(Hf (ι y) ![mfderiv IN I ι y u, mfderiv IN I ι y v]) • Y (ι y))
    (T : Tensor0SField (I := I) (M := M) (n := ∞) 2) (a : ℕ) :
    covDerivOfField (I := IN) gN (pullbackTensorField ι hι T) a =
      pullbackTensorField ι hι (gaussIter gM Hf Y T a) := by
  induction a with
  | zero => rfl
  | succ a ih =>
    rw [covDerivOfField_succ, ih]
    have hstep : ∀ A : Tensor0SField (I := IN) (M := N) (n := ∞) (a + 2),
        metricCovDerivStep (I := IN) gN a A = metricNabla0S gN A :=
      fun A => DFunLike.ext _ _ fun x => rfl
    rw [hstep, metricNabla0S_pullback_eq_gaussOp gN gM hι Hf Y hB]
    rfl

omit [CompleteSpace E] [CompleteSpace EN] in
/-- **The second fundamental form of an isometric immersion into a level** in the form of the
hypothesis of the Gauss operator: if `H(a, b) Y = (D²F(a, b) / |∇F|²) ∇F` on the image, then
`B(u, v) = -H(dι u, dι v) Y`. -/
theorem secondFundamentalForm_level_eq
    (gN : SmoothRiemannianMetric IN N) (gM : SmoothRiemannianMetric I M)
    {ι : N → M} (hι : ContMDiff IN I ∞ ι)
    (hmetric : ∀ y : N, ∀ u v : TangentSpace IN y,
      gM.inner (ι y) (mfderiv IN I ι y u) (mfderiv IN I ι y v) = gN.inner y u v)
    {F : M → ℝ} (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F)
    {c : ℝ} (hlevel : ∀ z : N, F (ι z) = c)
    (hgrad : ∀ y : N, gradFun gM F (ι y) ≠ 0)
    (hker : ∀ (y : N) (z : TangentSpace I (ι y)), mfderiv I 𝓘(ℝ, ℝ) F (ι y) z = 0 →
      ∃ w : TangentSpace IN y, mfderiv IN I ι y w = z)
    (Hf : Tensor0SField (I := I) (M := M) (n := ∞) 2)
    (Y : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯)
    (hHY : ∀ (y : N) (a b : TangentSpace I (ι y)),
      (Hf (ι y) ![a, b]) • Y (ι y) =
        (hessFun gM F (ι y) a b / gM.inner (ι y) (gradFun gM F (ι y)) (gradFun gM F (ι y))) •
          gradFun gM F (ι y))
    (y : N) (u v : TangentSpace IN y) :
    secondFundamentalFormAmbientAt gN gM ι y u v =
      -(Hf (ι y) ![mfderiv IN I ι y u, mfderiv IN I ι y v]) • Y (ι y) := by
  rw [level_secondFundamentalForm_formula gN gM hι hmetric hF hlevel y (hgrad y) (hker y) u v,
    neg_smul, hHY, neg_div, neg_smul]

end Pullback

end BryantVerification.TensorPullback
