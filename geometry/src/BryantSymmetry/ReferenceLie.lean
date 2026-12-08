import BryantSymmetry.GaussDecay
import BryantSymmetry.MetricLieTensor
import BryantSymmetry.LieDerivativeReference
import DifferentialGeometry.Geometry.Connection.MetricTrace.Connection
import DifferentialGeometry.Geometry.Metric.Convergence.CovariantDerivative.Norm.CovariantTwoTensor

/-!
# The Lie derivative through a reference connection as a tensor operator

Let `g` be a (reference) Riemannian metric with Levi-Civita connection `∇` and `W` a smooth vector
field.  For a `(0, 2)` tensor field `S` put

  `(refLie g W S)(a, b) = (∇_W S)(a, b) + S(∇_a W, b) + S(a, ∇_b W)`  (`refLie_apply`).

This is a smooth tensor field built from covariant derivatives, insertions of `W` and
permutations of the slots (`refLie`); it is linear in `S` (`refLie_sub`), and for the metric
tensor of any metric `γ` it is the Lie derivative `L_W γ` (`refLie_metricTensorField`, from the
reference formula of Part 72).

On a compact manifold the covariant derivatives of `refLie g W S` are bounded linearly by those
of `S` of one order more, with a constant which depends on `g` and `W` only
(`pnorm_refLie_le`):

  `|∇^m (refLie g W S)|(x) ≤ K Σ_{i ≤ m + 1} |∇^i S|(x)`.

The tools are the pointwise forms of the inequalities of the library for iterated covariant
derivatives (`pnorm`, `pnorm_covStep`, `pnorm_domDomCongr`, `pnorm_add_le`,
`pnorm_tensorInsertField_le`) and the Leibniz rule for the insertion of a vector field
(`covStep_tensorInsertField_apply`).  This is how the Lie derivative of the rescaled level
metrics along a Killing field of the limit metric is controlled in `C¹` in the proof of
Proposition 3.2 of [Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264).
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
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open BryantVerification.Killing BryantVerification.MetricLimit
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [CompleteSpace E]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M]
  [IsManifold I 1 M] [IsManifold I 2 M]

/-! ### Pointwise norms of the iterated covariant derivatives -/

/-- **The norm at a point of the covariant derivative of order `j`** of a tensor field. -/
def pnorm (g : SmoothRiemannianMetric I M) {r : ℕ}
    (S : Tensor0SField (I := I) (M := M) (n := ∞) r) (j : ℕ) (x : M) : ℝ :=
  Real.sqrt (normSq0S (I := I) g x (r + j) (iterCov (I := I) g r S j x))

omit [I.Boundaryless] [IsManifold I 2 M] in
theorem pnorm_nonneg (g : SmoothRiemannianMetric I M) {r : ℕ}
    (S : Tensor0SField (I := I) (M := M) (n := ∞) r) (j : ℕ) (x : M) : 0 ≤ pnorm g S j x :=
  Real.sqrt_nonneg _

omit [I.Boundaryless] [IsManifold I 2 M] in
/-- The covariant derivative shifts the order. -/
theorem pnorm_covStep (g : SmoothRiemannianMetric I M) {r : ℕ}
    (S : Tensor0SField (I := I) (M := M) (n := ∞) r) (j : ℕ) (x : M) :
    pnorm g (covStep (I := I) g r S) j x = pnorm g S (j + 1) x := by
  obtain ⟨basis, hinv⟩ := exists_identity_basis g x
  unfold pnorm
  rw [← normSq0S_iterCov_shift (I := I) g S j x basis hinv]

omit [I.Boundaryless] [IsManifold I 2 M] in
/-- Permutations of the slots keep the norms. -/
theorem pnorm_domDomCongr (g : SmoothRiemannianMetric I M) {s s' : ℕ} (e : Fin s ≃ Fin s')
    (S : Tensor0SField (I := I) (M := M) (n := ∞) s) (j : ℕ) (x : M) :
    pnorm g (Tensor0SField.domDomCongr (∞ : WithTop ℕ∞) e S) j x = pnorm g S j x := by
  obtain ⟨basis, hinv⟩ := exists_identity_basis g x
  unfold pnorm
  rw [normSq0S_iterCov_domDomCongr (I := I) g e S j x basis hinv]

omit [I.Boundaryless] [IsManifold I 2 M] in
theorem pnorm_add_le (g : SmoothRiemannianMetric I M) {r : ℕ}
    (A B : Tensor0SField (I := I) (M := M) (n := ∞) r) (j : ℕ) (x : M) :
    pnorm g (A + B) j x ≤ pnorm g A j x + pnorm g B j x := by
  obtain ⟨basis, hinv⟩ := exists_identity_basis g x
  unfold pnorm
  rw [iterCov_add]
  exact sqrt_normSq0S_add_le (I := I) g _ _ basis hinv

omit [I.Boundaryless] [IsManifold I 2 M] in
theorem pnorm_smul (g : SmoothRiemannianMetric I M) {r : ℕ} (c : ℝ)
    (A : Tensor0SField (I := I) (M := M) (n := ∞) r) (j : ℕ) (x : M) :
    pnorm g (c • A) j x = |c| * pnorm g A j x := by
  unfold pnorm
  rw [iterCov_smul]
  change Real.sqrt (normSq0S (I := I) g x (r + j) (c • iterCov (I := I) g r A j x)) = _
  rw [sqrt_normSq0S_smul]

omit [I.Boundaryless] [IsManifold I 2 M] in
theorem pnorm_sub_le (g : SmoothRiemannianMetric I M) {r : ℕ}
    (A B : Tensor0SField (I := I) (M := M) (n := ∞) r) (j : ℕ) (x : M) :
    pnorm g (A - B) j x ≤ pnorm g A j x + pnorm g B j x := by
  have h := pnorm_add_le g A ((-1 : ℝ) • B) j x
  rw [pnorm_smul, abs_neg, abs_one, one_mul, neg_one_smul, ← sub_eq_add_neg] at h
  exact h

omit [I.Boundaryless] [IsManifold I 2 M] in
/-- The norms of the covariant derivatives of a `(0, 2)` tensor field of the library. -/
theorem tensor02CovDerivNormWith_eq_pnorm (g : SmoothRiemannianMetric I M)
    (S : Tensor0SField (I := I) (M := M) (n := ∞) 2) (j : ℕ) (x : M) :
    tensor02CovDerivNormWith (I := I) j S g g x = pnorm g S j x := by
  obtain ⟨basis, hinv⟩ := exists_identity_basis g x
  exact tensor02CovDerivNormWith_eq_iterCov S g j basis hinv

omit [I.Boundaryless] in
/-- **The Leibniz inequality for the insertion through the metric trace**, at a point. -/
theorem pnorm_traceInsert_le (g : SmoothRiemannianMetric I M) {s : ℕ}
    (η : Tensor0SField (I := I) (M := M) (n := ∞) 1)
    (A : Tensor0SField (I := I) (M := M) (n := ∞) (s + 1)) (m : ℕ) (x : M) :
    pnorm g (traceInsert g η A) m x ≤
      Real.sqrt ((Module.finrank ℝ E : ℝ) ^ ((s + m) + 2)) *
        ∑ c ∈ Finset.range (m + 1), (m.choose c : ℝ) * pnorm g η c x * pnorm g A (m - c) x := by
  obtain ⟨basis, hinv⟩ := exists_identity_basis g x
  unfold pnorm traceInsert
  have h1 := Real.sqrt_le_sqrt (iterCov_metricTrace_normSq_le (I := I) g
    (Tensor0SField.domDomCongr (∞ : WithTop ℕ∞)
      (finCongr (show 1 + (s + 1) = s + 2 by omega))
      (tensor0SFieldProduct (∞ : WithTop ℕ∞) η A)) m x)
  rw [Real.sqrt_mul (by positivity)] at h1
  refine h1.trans (mul_le_mul_of_nonneg_left ?_ (Real.sqrt_nonneg _))
  rw [normSq0S_iterCov_domDomCongr (I := I) g _ _ m x basis hinv]
  exact iterCov_product_sqrtNormSq_le (I := I) g x basis hinv m η A

/-- A binomial sum of products of bounded nonnegative terms. -/
theorem choose_sum_le {m : ℕ} {a b : ℕ → ℝ} {A B : ℝ} (ha0 : ∀ c, 0 ≤ a c) (hb0 : ∀ c, 0 ≤ b c)
    (ha : ∀ c, c ≤ m → a c ≤ A) (hb : ∀ c, c ≤ m → b c ≤ B) :
    ∑ c ∈ Finset.range (m + 1), (m.choose c : ℝ) * a c * b (m - c) ≤ 2 ^ m * A * B := by
  have hA : 0 ≤ A := (ha0 0).trans (ha 0 (Nat.zero_le m))
  have hterm : ∀ c ∈ Finset.range (m + 1),
      (m.choose c : ℝ) * a c * b (m - c) ≤ (m.choose c : ℝ) * (A * B) := by
    intro c hc
    have hcm : c ≤ m := Nat.lt_succ_iff.mp (Finset.mem_range.mp hc)
    rw [mul_assoc]
    exact mul_le_mul_of_nonneg_left
      (mul_le_mul (ha c hcm) (hb (m - c) (Nat.sub_le m c)) (hb0 _) hA) (Nat.cast_nonneg _)
  refine (Finset.sum_le_sum hterm).trans_eq ?_
  rw [← Finset.sum_mul, ← Nat.cast_sum, Nat.sum_range_choose]
  push_cast
  ring

/-! ### Insertion of a vector field -/

omit [CompleteSpace E] [I.Boundaryless] [T2Space M] [IsManifold I 2 M] in
/-- The insertion of a vector field is the trace insertion of its metric dual. -/
theorem tensorInsertField_eq_traceInsert (g : SmoothRiemannianMetric I M) {s : ℕ}
    (A : Tensor0SField (I := I) (M := M) (n := ∞) (s + 1))
    (W : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯) :
    tensorInsertField A W = traceInsert g (metricFlatTensor g W) A := by
  refine DFunLike.ext _ _ (fun x => ?_)
  refine tensor0SSpace_ext (I := I) s x (fun v => ?_)
  rw [tensorInsertField_apply, traceInsert_apply g (metricFlatTensor g W) A W (fun y w => by
    rw [metricFlatTensor_apply]
    rfl) x v]

omit [I.Boundaryless] in
/-- **The Leibniz inequality for the insertion of a vector field**, at a point. -/
theorem pnorm_tensorInsertField_le (g : SmoothRiemannianMetric I M) {s : ℕ}
    (A : Tensor0SField (I := I) (M := M) (n := ∞) (s + 1))
    (W : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯) (m : ℕ) (x : M) :
    pnorm g (tensorInsertField A W) m x ≤
      Real.sqrt ((Module.finrank ℝ E : ℝ) ^ ((s + m) + 2)) *
        ∑ c ∈ Finset.range (m + 1),
          (m.choose c : ℝ) * pnorm g (metricFlatTensor g W) c x * pnorm g A (m - c) x := by
  rw [tensorInsertField_eq_traceInsert g A W]
  exact pnorm_traceInsert_le g (metricFlatTensor g W) A m x

omit [I.Boundaryless] [IsManifold I 2 M] in
/-- **The Leibniz rule for the insertion of a vector field**:
`∇_a (S(W, ·))(v) = (∇_a S)(W, v) + S(∇_a W, v)`. -/
theorem covStep_tensorInsertField_apply (g : SmoothRiemannianMetric I M) {s : ℕ}
    (A : Tensor0SField (I := I) (M := M) (n := ∞) (s + 1))
    (W : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯) (x : M) (a : TangentSpace I x)
    (v : Fin s → TangentSpace I x) :
    covStep (I := I) g s (tensorInsertField A W) x (Fin.cons a v) =
      covStep (I := I) g (s + 1) A x (Fin.cons a (Fin.cons (W x) v)) +
        A x (Fin.cons ((leviCivitaConnectionOfMetric (I := I) g (fun y : M => W y) x) a) v) := by
  obtain ⟨X, hX⟩ := ContMDiffSection.exists_eq_at
    (I := I) (F := E) (V := TangentSpace I) (n := (⊤ : ℕ∞)) x a
  let V : Fin s → ContMDiffSection I E ∞ (TangentSpace I : M → Type _) :=
    fun q => (ContMDiffSection.exists_eq_at (I := I) (F := E)
      (V := TangentSpace I) (n := (⊤ : ℕ∞)) x (v q)).choose
  have hV (q : Fin s) : V q x = v q :=
    (ContMDiffSection.exists_eq_at (I := I) (F := E)
      (V := TangentSpace I) (n := (⊤ : ℕ∞)) x (v q)).choose_spec
  have hv : v = fun q => V q x := funext fun q => (hV q).symm
  let V' : Fin (s + 1) → ContMDiffSection I E ∞ (TangentSpace I : M → Type _) := Fin.cons W V
  have hV' : ∀ y : M, (fun q : Fin (s + 1) => V' q y) = Fin.cons (W y) (fun q => V q y) := by
    intro y
    funext q
    refine Fin.cases ?_ (fun l => ?_) q <;> rfl
  have h1 := covStep_eval_smooth_slots g s (tensorInsertField A W) X V x
  have h2 := covStep_eval_smooth_slots g (s + 1) A X V' x
  have e0 : (Fin.cons (X x) (fun q : Fin (s + 1) => V' q x) : Fin (s + 1 + 1) → TangentSpace I x) =
      Fin.cons (X x) (Fin.cons (W x) (fun q => V q x)) := by rw [hV' x]
  have hfun : (fun y : M => (tensorInsertField A W) y (fun q : Fin s => V q y)) =
      fun y : M => A y (fun q : Fin (s + 1) => V' q y) := by
    funext y
    rw [tensorInsertField_apply, hV' y]
  have hsum : ∑ q : Fin (s + 1), A x (Function.update (fun b : Fin (s + 1) => V' b x) q
        ((leviCivitaConnectionOfMetric (I := I) g (fun y : M => V' q y) x) (X x))) =
      A x (Fin.cons ((leviCivitaConnectionOfMetric (I := I) g (fun y : M => W y) x) (X x))
          (fun q => V q x)) +
        ∑ q : Fin s, (tensorInsertField A W) x (Function.update (fun b : Fin s => V b x) q
          ((leviCivitaConnectionOfMetric (I := I) g (fun y : M => V q y) x) (X x))) := by
    rw [Fin.sum_univ_succ]
    congr 1
    · rw [hV' x, Fin.update_cons_zero]
      rfl
    · refine Finset.sum_congr rfl fun q _ => ?_
      rw [tensorInsertField_apply, hV' x, ← Fin.cons_update]
      rfl
  rw [hv, ← hX, h1, ← e0, h2, hfun, hsum]
  ring

omit [I.Boundaryless] [IsManifold I 2 M] in
/-- **The Leibniz rule for the multiplication by a function**:
`∇_a (h T)(v) = dh(a) T(v) + h (∇_a T)(v)`. -/
theorem covStep_smulByFun_apply (g : SmoothRiemannianMetric I M) {s : ℕ} {h : M → ℝ}
    (hh : ContMDiff I 𝓘(ℝ, ℝ) ∞ h)
    (T : Tensor0SField (I := I) (M := M) (n := ∞) s) (x : M) (a : TangentSpace I x)
    (v : Fin s → TangentSpace I x) :
    covStep (I := I) g s (tensor0SFieldSmulByFun (𝕜 := ℝ) (E := E) (H := H) (I := I) (M := M)
        (∞ : WithTop ℕ∞) h hh T) x (Fin.cons a v) =
      mvfderiv (I := I) h x a * T x v + h x * covStep (I := I) g s T x (Fin.cons a v) := by
  obtain ⟨X, hX⟩ := ContMDiffSection.exists_eq_at
    (I := I) (F := E) (V := TangentSpace I) (n := (⊤ : ℕ∞)) x a
  let V : Fin s → ContMDiffSection I E ∞ (TangentSpace I : M → Type _) :=
    fun q => (ContMDiffSection.exists_eq_at (I := I) (F := E)
      (V := TangentSpace I) (n := (⊤ : ℕ∞)) x (v q)).choose
  have hV (q : Fin s) : V q x = v q :=
    (ContMDiffSection.exists_eq_at (I := I) (F := E)
      (V := TangentSpace I) (n := (⊤ : ℕ∞)) x (v q)).choose_spec
  have hv : v = fun q => V q x := funext fun q => (hV q).symm
  have h1 := covStep_eval_smooth_slots g s (tensor0SFieldSmulByFun (𝕜 := ℝ) (E := E) (H := H)
    (I := I) (M := M) (∞ : WithTop ℕ∞) h hh T) X V x
  have h2 := covStep_eval_smooth_slots g s T X V x
  have hfun : (fun y : M => (tensor0SFieldSmulByFun (𝕜 := ℝ) (E := E) (H := H) (I := I) (M := M)
      (∞ : WithTop ℕ∞) h hh T) y (fun q : Fin s => V q y)) =
      fun y : M => h y * T y (fun q : Fin s => V q y) := by
    funext y
    rw [tensor0SField_smulByFun_apply, Tensor0SSpace.smul_apply, smul_eq_mul]
  have hd : MDifferentiableAt I 𝓘(ℝ, ℝ) (fun y : M => T y (fun q : Fin s => V q y)) x :=
    (tensor0SField_eval_smooth_slots_contMDiffAt T V x).mdifferentiableAt (by simp)
  have hmul := mvfderiv_mul_at (I := I) (X x) ((hh x).mdifferentiableAt (by simp)) hd
  have hsum : ∑ q : Fin s, (tensor0SFieldSmulByFun (𝕜 := ℝ) (E := E) (H := H) (I := I) (M := M)
        (∞ : WithTop ℕ∞) h hh T) x (Function.update (fun b : Fin s => V b x) q
        ((leviCivitaConnectionOfMetric (I := I) g (fun y : M => V q y) x) (X x))) =
      h x * ∑ q : Fin s, T x (Function.update (fun b : Fin s => V b x) q
        ((leviCivitaConnectionOfMetric (I := I) g (fun y : M => V q y) x) (X x))) := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun q _ => ?_
    rw [tensor0SField_smulByFun_apply, Tensor0SSpace.smul_apply, smul_eq_mul]
  rw [hv, ← hX, h1, hfun, hmul, hsum, h2]
  ring

omit [I.Boundaryless] [IsManifold I 2 M] in
/-- **The derivative of a one-form evaluated on a vector field**:
`d(σ(W))(a) = (∇_a σ)(W) + σ(∇_a W)`. -/
theorem mvfderiv_eval_section (g : SmoothRiemannianMetric I M)
    (σ : Tensor0SField (I := I) (M := M) (n := ∞) 1)
    (W : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯) (x : M) (a : TangentSpace I x) :
    mvfderiv (I := I) (fun y : M => σ y (fun _ : Fin 1 => W y)) x a =
      covStep (I := I) g 1 σ x (Fin.cons a (fun _ : Fin 1 => W x)) +
        σ x (fun _ : Fin 1 =>
          (leviCivitaConnectionOfMetric (I := I) g (fun y : M => W y) x) a) := by
  obtain ⟨X, hX⟩ := ContMDiffSection.exists_eq_at
    (I := I) (F := E) (V := TangentSpace I) (n := (⊤ : ℕ∞)) x a
  have h1 := covStep_eval_smooth_slots g 1 σ X (fun _ : Fin 1 => W) x
  have hupd : ∀ (c w : TangentSpace I x),
      Function.update (fun _ : Fin 1 => c) 0 w = fun _ : Fin 1 => w := by
    intro c w
    funext i
    rw [Subsingleton.elim i 0, Function.update_self]
  rw [Fin.sum_univ_one, hupd, hX] at h1
  rw [h1]
  ring

omit [CompleteSpace E] [I.Boundaryless] [T2Space M] [IsManifold I 2 M] in
/-- The evaluation of a one-form on a vector field is a smooth function. -/
theorem eval_section_contMDiff (σ : Tensor0SField (I := I) (M := M) (n := ∞) 1)
    (W : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯) :
    ContMDiff I 𝓘(ℝ, ℝ) ∞ (fun y : M => σ y (fun _ : Fin 1 => W y)) :=
  fun x => tensor0SField_eval_smooth_slots_contMDiffAt σ (fun _ : Fin 1 => W) x

/-! ### The Lie derivative through a reference connection -/

/-- The tensor `(a, b) ↦ S(∇_a W, b)`. -/
def refLieHalf (g : SmoothRiemannianMetric I M)
    (W : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯)
    (S : Tensor0SField (I := I) (M := M) (n := ∞) 2) :
    Tensor0SField (I := I) (M := M) (n := ∞) 2 :=
  covStep (I := I) g 1 (tensorInsertField S W) -
    tensorInsertField (Tensor0SField.domDomCongr (∞ : WithTop ℕ∞) (Equiv.swap (0 : Fin 3) 1)
      (covStep (I := I) g 2 S)) W

omit [I.Boundaryless] [IsManifold I 2 M] in
theorem refLieHalf_apply (g : SmoothRiemannianMetric I M)
    (W : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯)
    (S : Tensor0SField (I := I) (M := M) (n := ∞) 2) (x : M) (a b : TangentSpace I x) :
    refLieHalf g W S x ![a, b] =
      S x ![(leviCivitaConnectionOfMetric (I := I) g (fun y : M => W y) x) a, b] := by
  have h1 := covStep_tensorInsertField_apply g S W x a ![b]
  have h2 : tensorInsertField (Tensor0SField.domDomCongr (∞ : WithTop ℕ∞)
      (Equiv.swap (0 : Fin 3) 1) (covStep (I := I) g 2 S)) W x ![a, b] =
      covStep (I := I) g 2 S x (Fin.cons a (Fin.cons (W x) ![b])) := by
    rw [tensorInsertField_apply, Tensor0SField.domDomCongr_apply, Tensor0SSpace.domDomCongr_apply]
    apply congrArg (fun sl => covStep (I := I) g 2 S x sl)
    funext i
    fin_cases i <;> rfl
  change covStep (I := I) g 1 (tensorInsertField S W) x (Fin.cons a ![b]) -
    tensorInsertField (Tensor0SField.domDomCongr (∞ : WithTop ℕ∞) (Equiv.swap (0 : Fin 3) 1)
      (covStep (I := I) g 2 S)) W x ![a, b] = _
  rw [h1, h2, add_sub_cancel_left]
  rfl

/-- **The Lie derivative through the reference connection** as a tensor operator:
`(∇_W S)(a, b) + S(∇_a W, b) + S(a, ∇_b W)`. -/
def refLie (g : SmoothRiemannianMetric I M)
    (W : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯)
    (S : Tensor0SField (I := I) (M := M) (n := ∞) 2) :
    Tensor0SField (I := I) (M := M) (n := ∞) 2 :=
  tensorInsertField (covStep (I := I) g 2 S) W + refLieHalf g W S +
    Tensor0SField.domDomCongr (∞ : WithTop ℕ∞) (Equiv.swap (0 : Fin 2) 1)
      (refLieHalf g W (Tensor0SField.domDomCongr (∞ : WithTop ℕ∞) (Equiv.swap (0 : Fin 2) 1) S))

omit [I.Boundaryless] [IsManifold I 2 M] in
theorem refLie_apply (g : SmoothRiemannianMetric I M)
    (W : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯)
    (S : Tensor0SField (I := I) (M := M) (n := ∞) 2) (x : M) (a b : TangentSpace I x) :
    refLie g W S x ![a, b] =
      covStep (I := I) g 2 S x (Fin.cons (W x) ![a, b]) +
        S x ![(leviCivitaConnectionOfMetric (I := I) g (fun y : M => W y) x) a, b] +
        S x ![a, (leviCivitaConnectionOfMetric (I := I) g (fun y : M => W y) x) b] := by
  have h3 : Tensor0SField.domDomCongr (∞ : WithTop ℕ∞) (Equiv.swap (0 : Fin 2) 1)
      (refLieHalf g W (Tensor0SField.domDomCongr (∞ : WithTop ℕ∞) (Equiv.swap (0 : Fin 2) 1) S))
        x ![a, b] =
      S x ![a, (leviCivitaConnectionOfMetric (I := I) g (fun y : M => W y) x) b] := by
    rw [Tensor0SField.domDomCongr_apply, Tensor0SSpace.domDomCongr_apply]
    have hsw : (fun i : Fin 2 => (![a, b] : Fin 2 → TangentSpace I x)
        ((Equiv.swap (0 : Fin 2) 1) i)) = ![b, a] := by
      funext i
      fin_cases i <;> rfl
    rw [hsw, refLieHalf_apply, Tensor0SField.domDomCongr_apply, Tensor0SSpace.domDomCongr_apply]
    apply congrArg (fun sl => S x sl)
    funext i
    fin_cases i <;> rfl
  change tensorInsertField (covStep (I := I) g 2 S) W x ![a, b] + refLieHalf g W S x ![a, b] +
    Tensor0SField.domDomCongr (∞ : WithTop ℕ∞) (Equiv.swap (0 : Fin 2) 1)
      (refLieHalf g W (Tensor0SField.domDomCongr (∞ : WithTop ℕ∞) (Equiv.swap (0 : Fin 2) 1) S))
        x ![a, b] = _
  rw [h3, refLieHalf_apply, tensorInsertField_apply]

omit [IsManifold I 2 M] in
/-- **For a metric tensor the operator is the Lie derivative**: `refLie g W γ = L_W γ`. -/
theorem refLie_metricTensorField [BoundarylessManifold I M] (g γ : SmoothRiemannianMetric I M)
    (W : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯) :
    refLie g W (metricTensorField (I := I) γ) = metricLieTensor γ W := by
  refine DFunLike.ext _ _ (fun x => ?_)
  refine tensor0SSpace_ext (I := I) 2 x (fun v => ?_)
  have hv : v = ![v 0, v 1] := by
    funext i
    fin_cases i <;> rfl
  have hv2 : (![v 0, v 1] : Fin 2 → TangentSpace I x) = vec2 (v 0) (v 1) := by
    funext i
    fin_cases i <;> rfl
  have hL := metricLieTensor_apply γ W x (v 0) (v 1)
  rw [← hv2] at hL
  have hc : covStep (I := I) g 2 (metricTensorField (I := I) γ) x =
      metricNabla0S g (metricTensorField (I := I) γ) x := rfl
  rw [hv, hL, refLie_apply, lie_eq_ref_cov γ g W x (v 0) (v 1), metricTensorField_apply,
    metricTensorField_apply, hc]
  simp only [Matrix.cons_val_zero, Matrix.cons_val_one]
  rfl

omit [I.Boundaryless] [IsManifold I 2 M] in
/-- The operator is additive. -/
theorem refLie_sub (g : SmoothRiemannianMetric I M)
    (W : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯)
    (S₁ S₂ : Tensor0SField (I := I) (M := M) (n := ∞) 2) :
    refLie g W (S₁ - S₂) = refLie g W S₁ - refLie g W S₂ := by
  refine DFunLike.ext _ _ (fun x => ?_)
  refine tensor0SSpace_ext (I := I) 2 x (fun v => ?_)
  have hv : v = ![v 0, v 1] := by
    funext i
    fin_cases i <;> rfl
  rw [hv]
  change refLie g W (S₁ - S₂) x ![v 0, v 1] =
    refLie g W S₁ x ![v 0, v 1] - refLie g W S₂ x ![v 0, v 1]
  rw [refLie_apply, refLie_apply, refLie_apply, covStep_sub]
  change (covStep (I := I) g 2 S₁ x (Fin.cons (W x) ![v 0, v 1]) -
      covStep (I := I) g 2 S₂ x (Fin.cons (W x) ![v 0, v 1])) +
    (S₁ x _ - S₂ x _) + (S₁ x _ - S₂ x _) = _
  ring

/-! ### The linear estimate on a compact manifold -/

omit [I.Boundaryless] [IsManifold I 2 M] in
/-- On a compact manifold the covariant derivatives of a smooth tensor field are bounded. -/
theorem exists_pnorm_bound [CompactSpace M] (g : SmoothRiemannianMetric I M) {r : ℕ}
    (T : Tensor0SField (I := I) (M := M) (n := ∞) r) (j : ℕ) :
    ∃ K : ℝ, ∀ x : M, pnorm g T j x ≤ K := by
  have hcont : Continuous (fun x : M => pnorm g T j x) :=
    Real.continuous_sqrt.comp (normSq0S_smooth (I := I) g (iterCov (I := I) g r T j)).continuous
  obtain ⟨K, hK⟩ := (isCompact_univ (X := M)).exists_bound_of_continuousOn hcont.continuousOn
  refine ⟨K, fun x => ?_⟩
  have h := hK x (mem_univ x)
  rw [Real.norm_eq_abs] at h
  exact (le_abs_self _).trans h

omit [I.Boundaryless] in
/-- **The linear estimate for the Lie operator**: on a compact manifold
`|∇^m (refLie g W S)| ≤ K Σ_{i ≤ m + 1} |∇^i S|` pointwise, with `K` independent of `S`. -/
theorem pnorm_refLie_le [CompactSpace M] (g : SmoothRiemannianMetric I M)
    (W : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯) (m : ℕ) :
    ∃ K : ℝ, 0 ≤ K ∧ ∀ (S : Tensor0SField (I := I) (M := M) (n := ∞) 2) (x : M),
      pnorm g (refLie g W S) m x ≤ K * ∑ i ∈ Finset.range (m + 2), pnorm g S i x := by
  choose Kη hKη using fun c : ℕ => exists_pnorm_bound g (metricFlatTensor g W) c
  set Kmax : ℝ := ∑ c ∈ Finset.range (m + 2), |Kη c| with hKmax
  have hKmax0 : 0 ≤ Kmax := Finset.sum_nonneg fun c _ => abs_nonneg _
  have hη : ∀ (c : ℕ), c ≤ m + 1 → ∀ x : M, pnorm g (metricFlatTensor g W) c x ≤ Kmax := by
    intro c hc x
    refine ((hKη c x).trans (le_abs_self _)).trans ?_
    exact Finset.single_le_sum (f := fun c => |Kη c|) (fun i _ => abs_nonneg _)
      (Finset.mem_range.mpr (by omega))
  set c1 : ℝ := Real.sqrt ((Module.finrank ℝ E : ℝ) ^ ((1 + (m + 1)) + 2)) with hc1
  set c2 : ℝ := Real.sqrt ((Module.finrank ℝ E : ℝ) ^ ((2 + m) + 2)) with hc2
  have hc10 : 0 ≤ c1 := Real.sqrt_nonneg _
  have hc20 : 0 ≤ c2 := Real.sqrt_nonneg _
  -- the bound of one half, for every tensor
  have hhalf : ∀ (S : Tensor0SField (I := I) (M := M) (n := ∞) 2) (x : M),
      pnorm g (refLieHalf g W S) m x ≤
        (c1 * 2 ^ (m + 1) + c2 * 2 ^ m) * Kmax * ∑ i ∈ Finset.range (m + 2), pnorm g S i x := by
    intro S x
    have hS : ∀ i, i ≤ m + 1 → pnorm g S i x ≤ ∑ i ∈ Finset.range (m + 2), pnorm g S i x :=
      fun i hi => Finset.single_le_sum (f := fun i => pnorm g S i x)
        (fun i _ => pnorm_nonneg g S i x) (Finset.mem_range.mpr (by omega))
    have ha := pnorm_tensorInsertField_le g S W (m + 1) x
    have hb := pnorm_tensorInsertField_le g (Tensor0SField.domDomCongr (∞ : WithTop ℕ∞)
      (Equiv.swap (0 : Fin 3) 1) (covStep (I := I) g 2 S)) W m x
    have ha' := ha.trans (mul_le_mul_of_nonneg_left
      (choose_sum_le (fun c => pnorm_nonneg g _ c x) (fun c => pnorm_nonneg g S c x)
        (fun c hc => hη c hc x) (fun c hc => hS c hc)) (Real.sqrt_nonneg _))
    have hb' := hb.trans (mul_le_mul_of_nonneg_left
      (choose_sum_le (fun c => pnorm_nonneg g _ c x) (fun c => pnorm_nonneg g _ c x)
        (fun c hc => hη c (by omega) x) (fun c hc => by
          rw [pnorm_domDomCongr, pnorm_covStep]
          exact hS (c + 1) (by omega))) (Real.sqrt_nonneg _))
    refine (pnorm_sub_le g _ _ m x).trans ?_
    rw [pnorm_covStep]
    refine (add_le_add ha' hb').trans_eq ?_
    ring
  refine ⟨c2 * 2 ^ m * Kmax + 2 * ((c1 * 2 ^ (m + 1) + c2 * 2 ^ m) * Kmax), by positivity,
    fun S x => ?_⟩
  have hS : ∀ i, i ≤ m + 1 → pnorm g S i x ≤ ∑ i ∈ Finset.range (m + 2), pnorm g S i x :=
    fun i hi => Finset.single_le_sum (f := fun i => pnorm g S i x)
      (fun i _ => pnorm_nonneg g S i x) (Finset.mem_range.mpr (by omega))
  have h1 := (pnorm_tensorInsertField_le g (covStep (I := I) g 2 S) W m x).trans
    (mul_le_mul_of_nonneg_left
      (choose_sum_le (fun c => pnorm_nonneg g _ c x) (fun c => pnorm_nonneg g _ c x)
        (fun c hc => hη c (by omega) x) (fun c hc => by
          rw [pnorm_covStep]
          exact hS (c + 1) (by omega))) (Real.sqrt_nonneg _))
  have h2 := hhalf S x
  have h3 := hhalf (Tensor0SField.domDomCongr (∞ : WithTop ℕ∞) (Equiv.swap (0 : Fin 2) 1) S) x
  have hsw : ∑ i ∈ Finset.range (m + 2), pnorm g
      (Tensor0SField.domDomCongr (∞ : WithTop ℕ∞) (Equiv.swap (0 : Fin 2) 1) S) i x =
      ∑ i ∈ Finset.range (m + 2), pnorm g S i x :=
    Finset.sum_congr rfl fun i _ => pnorm_domDomCongr g _ S i x
  rw [hsw] at h3
  refine (pnorm_add_le g _ _ m x).trans ?_
  refine (add_le_add (pnorm_add_le g _ _ m x) (le_of_eq (pnorm_domDomCongr g _ _ m x))).trans ?_
  refine (add_le_add (add_le_add h1 h2) h3).trans_eq ?_
  ring

end BryantVerification.TensorPullback
