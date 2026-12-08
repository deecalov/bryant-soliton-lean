import BryantSymmetry.GaussOperator
import BryantSymmetry.TensorDecay

/-!
# The Gauss operator preserves weighted decay

Let `Y` be a vector field with metric dual `η` (`η(v) = g(Y, v)`) and `H` a `(0, 2)` tensor
field.  The correction term of the Gauss operator of Part 82 is built from tensor products, the
metric trace and permutations of the slots:

* `S(Y, b_1, …, b_s) = tr_{12}(η ⊗ S)(b_1, …, b_s)` (`traceInsert`, `traceInsert_apply`);
* `H(a, b_i) S(b_1, …, Y, …, b_k)` is a permutation of the slots of
  `H ⊗ tr_{12}(η ⊗ S ∘ σ_i)` (`corrTerm`, `corrTerm_apply`);
* `𝒟S = ∇S - Σ_i corrTerm_i` (`gaussOp_eq_covStep_sub`).

Hence, with the decay calculus of `TensorDecay`: if `H` has weight `1`, `η` weight `0` and `S`
weight `w`, then `𝒟S` has weight `w + 1/2` (`decay_gaussOp`), and the iterates `𝒟^a T` have
weight `w + a/2` (`decay_gaussIter`); in particular `|𝒟^a T| ≤ K u^(-w - a/2)`
(`gaussIter_norm_le`).  This is the fourth step of the proof of Proposition 3.1 of
[Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264) in its abstract form: the bounds of
the ambient tensors whose pullbacks are the covariant derivatives on the levels.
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
open DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.Geometry.Tensor
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [CompleteSpace E]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M]
  [IsManifold I 1 M] [IsManifold I 2 M]

omit [FiniteDimensional ℝ E] [CompleteSpace E]
  [T2Space M] [IsManifold I 1 M] [IsManifold I 2 M] in
/-- The coordinates of a vector in an orthonormal basis are its inner products with the basis. -/
theorem orthonormal_repr (g : SmoothRiemannianMetric I M) {x : M} {Idx : Type*} [Fintype Idx]
    [DecidableEq Idx] (basis : Module.Basis Idx ℝ (TangentSpace I x))
    (hON : ∀ i j : Idx, g.inner x (basis i) (basis j) = if i = j then (1 : ℝ) else 0)
    (v : TangentSpace I x) (i : Idx) : basis.repr v i = g.inner x v (basis i) := by
  conv_rhs => rw [← basis.sum_repr v]
  rw [map_sum]
  simp only [sum_apply, map_smul, smul_apply, smul_eq_mul, hON]
  simp

/-- **Insertion of a vector field in the first slot through the metric trace**:
`tr_{12}(η ⊗ A)`. -/
def traceInsert (g : SmoothRiemannianMetric I M) {s : ℕ}
    (η : Tensor0SField (I := I) (M := M) (n := ∞) 1)
    (A : Tensor0SField (I := I) (M := M) (n := ∞) (s + 1)) :
    Tensor0SField (I := I) (M := M) (n := ∞) s :=
  metricTraceFirstTwoField (I := I) g
    (Tensor0SField.domDomCongr (∞ : WithTop ℕ∞)
      (finCongr (show 1 + (s + 1) = s + 2 by omega))
      (tensor0SFieldProduct (∞ : WithTop ℕ∞) η A))

omit [CompleteSpace E] [T2Space M]
  [IsManifold I 2 M] in
theorem traceInsert_apply (g : SmoothRiemannianMetric I M) {s : ℕ}
    (η : Tensor0SField (I := I) (M := M) (n := ∞) 1)
    (A : Tensor0SField (I := I) (M := M) (n := ∞) (s + 1))
    (Y : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯)
    (hη : ∀ (x : M) (v : TangentSpace I x), η x ![v] = g.inner x (Y x) v)
    (x : M) (tail : Fin s → TangentSpace I x) :
    traceInsert g η A x tail = A x (Fin.cons (Y x) tail) := by
  classical
  obtain ⟨basis, hON⟩ := exists_orthonormal_basis (I := I) g x
  have hinv := metricInverseInBasis_identity_of_orthonormal (I := I) g basis hON
  rw [traceInsert, metricTraceFirstTwoField_apply, metricTraceFirstTwo0STensor_apply,
    metricTraceFirstTwo0SAt_eq_sum_basis (I := I) g basis _ hinv]
  unfold metricTrace0S2InBasis
  -- the diagonal of the double sum
  have hterm : ∀ i j : Fin (Module.finrank ℝ (TangentSpace I x)),
      (Tensor0SField.domDomCongr (∞ : WithTop ℕ∞)
          (finCongr (show 1 + (s + 1) = s + 2 by omega))
          (tensor0SFieldProduct (∞ : WithTop ℕ∞) η A) x)
        (metricTraceInput (I := I) (basis i) (basis j) tail) =
      g.inner x (Y x) (basis i) * A x (Fin.cons (basis j) tail) := by
    intro i j
    change (tensor0SFieldProduct (∞ : WithTop ℕ∞) η A x)
      (fun l => metricTraceInput (I := I) (basis i) (basis j) tail
        (finCongr (show 1 + (s + 1) = s + 2 by omega) l)) = _
    rw [tensor0SField_product_apply, ← hη x (basis i)]
    congr 1
    · apply congrArg (fun sl => η x sl)
      funext l
      fin_cases l
      rfl
    · apply congrArg (fun sl => A x sl)
      funext l
      have hl : finCongr (show 1 + (s + 1) = s + 2 by omega) (Fin.natAdd 1 l) = l.succ := by
        apply Fin.ext
        simp
      change metricTraceInput (I := I) (basis i) (basis j) tail
        (finCongr (show 1 + (s + 1) = s + 2 by omega) (Fin.natAdd 1 l)) = _
      rw [hl]
      rfl
  simp only [hterm]
  have hdiag : ∀ i : Fin (Module.finrank ℝ (TangentSpace I x)),
      ∑ j, identityInvMetric (Idx := Fin (Module.finrank ℝ (TangentSpace I x))) i j *
          (g.inner x (Y x) (basis i) * A x (Fin.cons (basis j) tail)) =
        g.inner x (Y x) (basis i) * A x (Fin.cons (basis i) tail) := by
    intro i
    rw [Finset.sum_eq_single i]
    · rw [identityInvMetric_apply_self, one_mul]
    · intro j _ hji
      rw [show identityInvMetric (Idx := Fin (Module.finrank ℝ (TangentSpace I x))) i j = 0 from
        diagonalInvMetric_eq_zero_of_ne (Ne.symm hji), zero_mul]
    · intro hi
      exact absurd (Finset.mem_univ i) hi
  rw [Finset.sum_congr rfl (fun i _ => hdiag i)]
  -- linearity in the first slot
  have hY : Y x = ∑ i, g.inner x (Y x) (basis i) • basis i := by
    conv_lhs => rw [← basis.sum_repr (Y x)]
    exact Finset.sum_congr rfl fun i _ => by rw [orthonormal_repr g basis hON (Y x) i]
  conv_rhs => rw [hY]
  have hlin : ∀ (t : Finset (Fin (Module.finrank ℝ (TangentSpace I x))))
      (c : Fin (Module.finrank ℝ (TangentSpace I x)) → ℝ),
      A x (Fin.cons (∑ i ∈ t, c i • basis i) tail) =
        ∑ i ∈ t, c i * A x (Fin.cons (basis i) tail) := by
    intro t c
    induction t using Finset.induction_on with
    | empty =>
      rw [Finset.sum_empty, Finset.sum_empty]
      exact (A x).map_coord_zero (0 : Fin (s + 1)) (Fin.cons_zero _ _)
    | insert a t ha ih =>
      rw [Finset.sum_insert ha, Finset.sum_insert ha, ← ih]
      rw [(A x).cons_add, (A x).cons_smul, smul_eq_mul]
  exact (hlin Finset.univ _).symm

/-- The insertion keeps weighted decay; the weights add. -/
theorem Decay.traceInsert {g : SmoothRiemannianMetric I M} {u : M → ℝ} {Ω : Set M}
    {w₁ w₂ : ℝ} {s : ℕ} {η : Tensor0SField (I := I) (M := M) (n := ∞) 1}
    {A : Tensor0SField (I := I) (M := M) (n := ∞) (s + 1)}
    (hu : ∀ x ∈ Ω, 0 < u x) (hη : Decay g u Ω w₁ η) (hA : Decay g u Ω w₂ A) :
    Decay g u Ω (w₁ + w₂) (traceInsert g η A) :=
  ((Decay.product hu hη hA).domDomCongr _).metricTrace

/-- Moving the slot `i` to the front. -/
theorem cycle_slots {k' : ℕ} (i : Fin (k' + 1)) {V : Type*} (y : V) (b' : Fin k' → V) :
    (fun j => (Fin.cons y b' : Fin (k' + 1) → V) (Fin.cycleRange i j)) =
      Fin.insertNth i y b' := by
  funext j
  refine Fin.succAboveCases i ?_ (fun l => ?_) j
  · rw [Fin.cycleRange_self, Fin.insertNth_apply_same]
    rfl
  · rw [Fin.cycleRange_succAbove, Fin.insertNth_apply_succAbove]
    rfl

/-- The permutation of the slots of a correction term: the slots `(a, b_i, b')` of
`H ⊗ S(…, Y, …)` go to `(a, b_1, …, b_k)`. -/
def corrPerm {k' : ℕ} (i : Fin (k' + 1)) : Fin (2 + k') ≃ Fin (k' + 1 + 1) :=
  (finCongr (show 2 + k' = k' + 1 + 1 by omega)).trans
    (Equiv.Perm.decomposeFin.symm ((0 : Fin (k' + 1 + 1)), (Fin.cycleRange i).symm))

theorem corrPerm_zero {k' : ℕ} (i : Fin (k' + 1)) :
    corrPerm i (Fin.castAdd k' (0 : Fin 2)) = 0 := by
  have h0 : finCongr (show 2 + k' = k' + 1 + 1 by omega) (Fin.castAdd k' (0 : Fin 2)) = 0 := by
    apply Fin.ext
    simp
  rw [corrPerm, Equiv.trans_apply, h0, Equiv.Perm.decomposeFin_symm_apply_zero]

theorem corrPerm_one {k' : ℕ} (i : Fin (k' + 1)) :
    corrPerm i (Fin.castAdd k' (1 : Fin 2)) = i.succ := by
  have h1 : finCongr (show 2 + k' = k' + 1 + 1 by omega) (Fin.castAdd k' (1 : Fin 2)) =
      (0 : Fin (k' + 1)).succ := by
    apply Fin.ext
    simp
  rw [corrPerm, Equiv.trans_apply, h1, Equiv.Perm.decomposeFin_symm_apply_succ,
    Equiv.swap_self, Equiv.refl_apply, Fin.cycleRange_symm_zero]

theorem corrPerm_natAdd {k' : ℕ} (i : Fin (k' + 1)) (j : Fin k') :
    corrPerm i (Fin.natAdd 2 j) = (i.succAbove j).succ := by
  have h2 : finCongr (show 2 + k' = k' + 1 + 1 by omega) (Fin.natAdd 2 j) = (j.succ).succ := by
    apply Fin.ext
    simp
  rw [corrPerm, Equiv.trans_apply, h2, Equiv.Perm.decomposeFin_symm_apply_succ,
    Equiv.swap_self, Equiv.refl_apply, Fin.cycleRange_symm_succ]

/-- **A correction term of the Gauss operator** from products, the trace and permutations. -/
def corrTerm (g : SmoothRiemannianMetric I M)
    (Hf : Tensor0SField (I := I) (M := M) (n := ∞) 2)
    (η : Tensor0SField (I := I) (M := M) (n := ∞) 1) {k' : ℕ}
    (S : Tensor0SField (I := I) (M := M) (n := ∞) (k' + 1)) (i : Fin (k' + 1)) :
    Tensor0SField (I := I) (M := M) (n := ∞) (k' + 1 + 1) :=
  Tensor0SField.domDomCongr (∞ : WithTop ℕ∞) (corrPerm i)
    (tensor0SFieldProduct (∞ : WithTop ℕ∞) Hf
      (traceInsert g η (Tensor0SField.domDomCongr (∞ : WithTop ℕ∞) (Fin.cycleRange i) S)))

omit [CompleteSpace E] [T2Space M]
  [IsManifold I 2 M] in
theorem corrTerm_apply (g : SmoothRiemannianMetric I M)
    (Hf : Tensor0SField (I := I) (M := M) (n := ∞) 2)
    (η : Tensor0SField (I := I) (M := M) (n := ∞) 1)
    (Y : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯)
    (hη : ∀ (x : M) (v : TangentSpace I x), η x ![v] = g.inner x (Y x) v) {k' : ℕ}
    (S : Tensor0SField (I := I) (M := M) (n := ∞) (k' + 1)) (i : Fin (k' + 1)) (x : M)
    (m : Fin (k' + 1 + 1) → TangentSpace I x) :
    corrTerm g Hf η S i x m =
      Hf x ![m 0, m i.succ] * S x (Function.update (Fin.tail m) i (Y x)) := by
  change (tensor0SFieldProduct (∞ : WithTop ℕ∞) Hf
    (traceInsert g η (Tensor0SField.domDomCongr (∞ : WithTop ℕ∞) (Fin.cycleRange i) S)) x)
    (fun l => m (corrPerm i l)) = _
  rw [tensor0SField_product_apply, traceInsert_apply g η _ Y hη]
  congr 1
  · apply congrArg (fun sl => Hf x sl)
    funext l
    fin_cases l
    · exact congrArg m (corrPerm_zero i)
    · exact congrArg m (corrPerm_one i)
  · change S x (fun j => (Fin.cons (Y x) ((fun l => m (corrPerm i l)) ∘ Fin.natAdd 2) :
      Fin (k' + 1) → TangentSpace I x) (Fin.cycleRange i j)) = _
    rw [cycle_slots]
    apply congrArg (fun sl => S x sl)
    have h2 : ((fun l => m (corrPerm i l)) ∘ Fin.natAdd 2) = Fin.removeNth i (Fin.tail m) := by
      funext j
      change m (corrPerm i (Fin.natAdd 2 j)) = Fin.tail m (i.succAbove j)
      rw [corrPerm_natAdd]
      rfl
    rw [h2, Fin.insertNth_removeNth]

omit [CompleteSpace E] [IsManifold I ∞ M]
  [T2Space M] [IsManifold I 2 M] in
/-- Evaluation of a finite sum of tensor fields. -/
theorem field_sum_apply {r : ℕ} {ι : Type*} (t : Finset ι)
    (A : ι → Tensor0SField (I := I) (M := M) (n := ∞) r) (x : M)
    (v : Fin r → TangentSpace I x) :
    (∑ i ∈ t, A i) x v = ∑ i ∈ t, A i x v := by
  classical
  induction t using Finset.induction_on with
  | empty =>
    rw [Finset.sum_empty, Finset.sum_empty]
    rfl
  | insert a t ha ih =>
    rw [Finset.sum_insert ha, Finset.sum_insert ha, ← ih]
    rfl

omit [IsManifold I 2 M] in
/-- **The Gauss operator through the covariant derivative and the correction terms.** -/
theorem gaussOp_eq_covStep_sub (g : SmoothRiemannianMetric I M)
    (Hf : Tensor0SField (I := I) (M := M) (n := ∞) 2)
    (Y : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯)
    (η : Tensor0SField (I := I) (M := M) (n := ∞) 1)
    (hη : ∀ (x : M) (v : TangentSpace I x), η x ![v] = g.inner x (Y x) v) {k' : ℕ}
    (S : Tensor0SField (I := I) (M := M) (n := ∞) (k' + 1)) :
    gaussOp g Hf Y S =
      covStep (I := I) g (k' + 1) S - ∑ i : Fin (k' + 1), corrTerm g Hf η S i := by
  refine DFunLike.ext _ _ fun x => ?_
  refine ContinuousMultilinearMap.ext fun m => ?_
  obtain ⟨a, b, rfl⟩ : ∃ (a : TangentSpace I x) (b : Fin (k' + 1) → TangentSpace I x),
      m = Fin.cons a b := ⟨m 0, Fin.tail m, (Fin.cons_self_tail m).symm⟩
  rw [gaussOp_apply]
  change _ = (covStep (I := I) g (k' + 1) S x) (Fin.cons a b) -
    (∑ i : Fin (k' + 1), corrTerm g Hf η S i) x (Fin.cons a b)
  rw [field_sum_apply]
  congr 1
  exact Finset.sum_congr rfl fun i _ => (corrTerm_apply g Hf η Y hη S i x (Fin.cons a b)).symm

/-- **The Gauss operator raises the weight by `1/2`**, when `H` has weight `1` and the dual
form of `Y` has weight `0`. -/
theorem decay_gaussOp {g : SmoothRiemannianMetric I M} {u : M → ℝ} {Ω : Set M} {w : ℝ}
    (hu : ∀ x ∈ Ω, 1 ≤ u x)
    {Hf : Tensor0SField (I := I) (M := M) (n := ∞) 2}
    {η : Tensor0SField (I := I) (M := M) (n := ∞) 1}
    {Y : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯}
    (hη : ∀ (x : M) (v : TangentSpace I x), η x ![v] = g.inner x (Y x) v)
    (hH : Decay g u Ω 1 Hf) (hηd : Decay g u Ω 0 η) {k : ℕ}
    {S : Tensor0SField (I := I) (M := M) (n := ∞) k} (hS : Decay g u Ω w S) :
    Decay g u Ω (w + 1 / 2) (gaussOp g Hf Y S) := by
  cases k with
  | zero =>
    have he : gaussOp g Hf Y S = covStep (I := I) g 0 S := by
      refine DFunLike.ext _ _ fun x => ?_
      refine ContinuousMultilinearMap.ext fun m => ?_
      obtain ⟨a, b, rfl⟩ : ∃ (a : TangentSpace I x) (b : Fin 0 → TangentSpace I x),
          m = Fin.cons a b := ⟨m 0, Fin.tail m, (Fin.cons_self_tail m).symm⟩
      rw [gaussOp_apply, Finset.univ_eq_empty, Finset.sum_empty, sub_zero]
      rfl
    rw [he]
    exact hS.covStep
  | succ k' =>
    have hpos : ∀ x ∈ Ω, 0 < u x := fun x hx => lt_of_lt_of_le one_pos (hu x hx)
    rw [gaussOp_eq_covStep_sub g Hf Y η hη S]
    refine hS.covStep.sub (Decay.sum _ _ fun i _ => ?_)
    have h1 := (Decay.product hpos hH
      (Decay.traceInsert hpos hηd (hS.domDomCongr (Fin.cycleRange i)))).domDomCongr (corrPerm i)
    exact Decay.mono hu (by linarith) h1

/-- **The iterated Gauss operator**: `𝒟^a T` has weight `w + a/2`. -/
theorem decay_gaussIter {g : SmoothRiemannianMetric I M} {u : M → ℝ} {Ω : Set M} {w : ℝ}
    (hu : ∀ x ∈ Ω, 1 ≤ u x)
    {Hf : Tensor0SField (I := I) (M := M) (n := ∞) 2}
    {η : Tensor0SField (I := I) (M := M) (n := ∞) 1}
    {Y : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯}
    (hη : ∀ (x : M) (v : TangentSpace I x), η x ![v] = g.inner x (Y x) v)
    (hH : Decay g u Ω 1 Hf) (hηd : Decay g u Ω 0 η)
    {T : Tensor0SField (I := I) (M := M) (n := ∞) 2} (hT : Decay g u Ω w T) (a : ℕ) :
    Decay g u Ω (w + (a : ℝ) / 2) (gaussIter g Hf Y T a) := by
  induction a with
  | zero =>
    have he : w + ((0 : ℕ) : ℝ) / 2 = w := by simp
    rw [he, gaussIter_zero]
    exact hT
  | succ a ih =>
    rw [gaussIter_succ]
    have h := decay_gaussOp hu hη hH hηd ih
    have he : w + (a : ℝ) / 2 + 1 / 2 = w + ((a + 1 : ℕ) : ℝ) / 2 := by
      push_cast
      ring
    rw [he] at h
    exact h

/-- **The bounds of the iterated Gauss operator**: `|𝒟^a T| ≤ K u^(-w - a/2)` on `Ω`. -/
theorem gaussIter_norm_le {g : SmoothRiemannianMetric I M} {u : M → ℝ} {Ω : Set M} {w : ℝ}
    (hu : ∀ x ∈ Ω, 1 ≤ u x)
    {Hf : Tensor0SField (I := I) (M := M) (n := ∞) 2}
    {η : Tensor0SField (I := I) (M := M) (n := ∞) 1}
    {Y : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯}
    (hη : ∀ (x : M) (v : TangentSpace I x), η x ![v] = g.inner x (Y x) v)
    (hH : Decay g u Ω 1 Hf) (hηd : Decay g u Ω 0 η)
    {T : Tensor0SField (I := I) (M := M) (n := ∞) 2} (hT : Decay g u Ω w T) (a : ℕ) :
    ∃ K : ℝ, ∀ x ∈ Ω,
      Real.sqrt (normSq0S (I := I) g x (a + 2) (gaussIter g Hf Y T a x)) ≤
        K * u x ^ (-(w + (a : ℝ) / 2)) :=
  (decay_gaussIter hu hη hH hηd hT a).zero_order

end BryantVerification.TensorPullback