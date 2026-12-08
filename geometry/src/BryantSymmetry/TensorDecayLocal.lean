import BryantSymmetry.GaussDecay

/-!
# Locality of weighted decay and decay from a derivative identity

The weighted decay `Decay g u Ω w S` of Part 83 (`|∇^j S| ≤ K_j u^(-w - j/2)` on `Ω`) is a
statement about the germs of `S` at the points of `Ω` when `Ω` is open:

* the covariant derivative and its iterates are local (`covStep_congr_of_eventuallyEq`,
  `iterCov_congr_of_eventuallyEq`), so two fields which agree on an open `Ω` decay together
  (`Decay.congr`);
* a field decays with weight `w` as soon as it is bounded by `K u^(-w)` and its covariant
  derivative decays with weight `w + 1/2` (`decay_of_covStep`).

The class is not closed under division, and the quotients which occur on the soliton
(`1/|∇F|²`, `1/u`) are handled through a derivative identity.  If a function `φ` satisfies on the
open set `Ω`

  `dφ = c φ² θ`,  `|φ| ≤ K u^(-w)`,  `θ` of weight `w_θ` with `w + w_θ ≥ 1/2`,

then `φ` decays with weight `w` (`decay_of_riccati`).  For `φ = 1/N` this is `dφ = -φ² dN`.  The
proof is an induction on the order with the truncated classes `DecayUpTo`.

The module also records the norms of functions, of one-forms and of the metric as tensor fields
(`sqrt_normSq0S_fromScalarField`, `normSq0S_one_of_dual`, `sqrt_normSq0S_metricTensorField_le`),
the differential of a function as a covariant derivative (`covStep_fromScalarField_apply`) and
the decay of the metric tensor, which is parallel (`covStep_metricTensorField`, `decay_metric`).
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

/-! ### Locality of the covariant derivatives -/

omit [IsManifold I 2 M] in
/-- **The covariant derivative is local**: it depends on the germ of the field. -/
theorem covStep_congr_of_eventuallyEq (g : SmoothRiemannianMetric I M) {r : ℕ}
    {A B : Tensor0SField (I := I) (M := M) (n := ∞) r} {x : M}
    (h : ∀ᶠ y in 𝓝 x, A y = B y) :
    covStep (I := I) g r A x = covStep (I := I) g r B x := by
  refine tensor0SSpace_ext (I := I) (r + 1) x (fun m => ?_)
  obtain ⟨X, hX⟩ := ContMDiffSection.exists_eq_at
    (I := I) (F := E) (V := TangentSpace I) (n := (⊤ : ℕ∞)) x (m 0)
  let V : Fin r → ContMDiffSection I E ∞ (TangentSpace I : M → Type _) :=
    fun q => (ContMDiffSection.exists_eq_at (I := I) (F := E)
      (V := TangentSpace I) (n := (⊤ : ℕ∞)) x (m q.succ)).choose
  have hV (q : Fin r) : V q x = m q.succ :=
    (ContMDiffSection.exists_eq_at (I := I) (F := E)
      (V := TangentSpace I) (n := (⊤ : ℕ∞)) x (m q.succ)).choose_spec
  have hm : m = Fin.cons (X x) (fun q : Fin r => V q x) := by
    funext q
    refine Fin.cases ?_ (fun l => ?_) q
    · rw [Fin.cons_zero, hX]
    · rw [Fin.cons_succ, hV]
  have hfun : (fun y : M => A y (fun q : Fin r => V q y)) =ᶠ[𝓝 x]
      (fun y : M => B y (fun q : Fin r => V q y)) := by
    filter_upwards [h] with y hy
    rw [hy]
  have hx : A x = B x := h.self_of_nhds
  rw [hm, covStep_eval_smooth_slots, covStep_eval_smooth_slots,
    DifferentialGeometry.Tensor.Coordinates.mvfderiv_congr_eventually (I := I) (X x) hfun, hx]

omit [IsManifold I 2 M] in
/-- **The iterated covariant derivatives are local.** -/
theorem iterCov_congr_of_eventuallyEq (g : SmoothRiemannianMetric I M) {r : ℕ}
    {A B : Tensor0SField (I := I) (M := M) (n := ∞) r} {x : M}
    (h : ∀ᶠ y in 𝓝 x, A y = B y) (a : ℕ) :
    ∀ᶠ y in 𝓝 x, iterCov (I := I) g r A a y = iterCov (I := I) g r B a y := by
  induction a with
  | zero => exact h
  | succ a ih =>
    filter_upwards [ih.eventually_nhds] with y hy
    rw [iterCov_succ, iterCov_succ]
    exact covStep_congr_of_eventuallyEq g hy

/-! ### Decay up to a finite order -/

/-- **Weighted decay up to the order `n`**: `|∇^j S| ≤ K_j u^(-w - j/2)` on `Ω` for `j ≤ n`. -/
def DecayUpTo (g : SmoothRiemannianMetric I M) (u : M → ℝ) (Ω : Set M) (w : ℝ) (n : ℕ) {r : ℕ}
    (S : Tensor0SField (I := I) (M := M) (n := ∞) r) : Prop :=
  ∀ j : ℕ, ∃ K : ℝ, j ≤ n → ∀ x ∈ Ω,
    Real.sqrt (normSq0S (I := I) g x (r + j) (iterCov (I := I) g r S j x)) ≤
      K * u x ^ (-(w + (j : ℝ) / 2))

variable {g : SmoothRiemannianMetric I M} {u : M → ℝ} {Ω : Set M}

omit [IsManifold I 2 M] in
/-- Decay in all orders is decay up to every order. -/
theorem decay_iff_upTo {w : ℝ} {r : ℕ} {S : Tensor0SField (I := I) (M := M) (n := ∞) r} :
    Decay g u Ω w S ↔ ∀ n : ℕ, DecayUpTo g u Ω w n S := by
  constructor
  · intro h n j
    obtain ⟨K, hK⟩ := h j
    exact ⟨K, fun _ => hK⟩
  · intro h j
    obtain ⟨K, hK⟩ := h j j
    exact ⟨K, hK le_rfl⟩

omit [IsManifold I 2 M] in
/-- Decay up to an order gives decay up to the smaller orders. -/
theorem DecayUpTo.of_le {w : ℝ} {n m : ℕ} {r : ℕ}
    {S : Tensor0SField (I := I) (M := M) (n := ∞) r} (h : DecayUpTo g u Ω w n S) (hmn : m ≤ n) :
    DecayUpTo g u Ω w m S := by
  intro j
  obtain ⟨K, hK⟩ := h j
  exact ⟨K, fun hj => hK (hj.trans hmn)⟩

omit [IsManifold I 2 M] in
/-- The truncated class is monotone in the weight where `u ≥ 1`. -/
theorem DecayUpTo.mono {w w' : ℝ} {n r : ℕ} {S : Tensor0SField (I := I) (M := M) (n := ∞) r}
    (hu : ∀ x ∈ Ω, 1 ≤ u x) (hw : w' ≤ w) (h : DecayUpTo g u Ω w n S) :
    DecayUpTo g u Ω w' n S := by
  intro j
  obtain ⟨K, hK⟩ := h j
  refine ⟨|K|, fun hj x hx => ?_⟩
  have hux := hu x hx
  have hpos : 0 < u x := lt_of_lt_of_le one_pos hux
  have h1 : K * u x ^ (-(w + (j : ℝ) / 2)) ≤ |K| * u x ^ (-(w + (j : ℝ) / 2)) :=
    mul_le_mul_of_nonneg_right (le_abs_self K) (Real.rpow_nonneg hpos.le _)
  have h2 : u x ^ (-(w + (j : ℝ) / 2)) ≤ u x ^ (-(w' + (j : ℝ) / 2)) :=
    Real.rpow_le_rpow_of_exponent_le hux (by linarith)
  exact (hK hj x hx).trans (h1.trans (mul_le_mul_of_nonneg_left h2 (abs_nonneg K)))

omit [IsManifold I 2 M] in
/-- Constant multiples keep the truncated decay. -/
theorem DecayUpTo.smul {w : ℝ} {n r : ℕ} {A : Tensor0SField (I := I) (M := M) (n := ∞) r}
    (c : ℝ) (hA : DecayUpTo g u Ω w n A) : DecayUpTo g u Ω w n (c • A) := by
  intro j
  obtain ⟨K, hK⟩ := hA j
  refine ⟨|c| * K, fun hj x hx => ?_⟩
  rw [iterCov_smul]
  change Real.sqrt (normSq0S (I := I) g x (r + j) (c • iterCov (I := I) g r A j x)) ≤ _
  rw [sqrt_normSq0S_smul, mul_assoc]
  exact mul_le_mul_of_nonneg_left (hK hj x hx) (abs_nonneg c)

omit [IsManifold I 2 M] in
/-- **The truncated decay is local**: fields which agree on the open set `Ω` decay together. -/
theorem DecayUpTo.congr {w : ℝ} {n r : ℕ} {A B : Tensor0SField (I := I) (M := M) (n := ∞) r}
    (hΩ : IsOpen Ω) (hAB : ∀ x ∈ Ω, A x = B x) (h : DecayUpTo g u Ω w n A) :
    DecayUpTo g u Ω w n B := by
  intro j
  obtain ⟨K, hK⟩ := h j
  refine ⟨K, fun hj x hx => ?_⟩
  have hev : ∀ᶠ y in 𝓝 x, A y = B y := by
    filter_upwards [hΩ.mem_nhds hx] with y hy using hAB y hy
  rw [← (iterCov_congr_of_eventuallyEq g hev j).self_of_nhds]
  exact hK hj x hx

/-- **Products with functions, up to a finite order**: the weights add. -/
theorem DecayUpTo.smulFun {w₁ w₂ : ℝ} {n q : ℕ} {φ : M → ℝ} (hφ : ContMDiff I 𝓘(ℝ, ℝ) ∞ φ)
    {B : Tensor0SField (I := I) (M := M) (n := ∞) q}
    (hu : ∀ x ∈ Ω, 0 < u x)
    (hA : DecayUpTo g u Ω w₁ n (Tensor0SField.fromScalarField (𝕜 := ℝ) (E := E) (H := H)
      (I := I) (M := M) (∞ : WithTop ℕ∞) φ hφ))
    (hB : DecayUpTo g u Ω w₂ n B) :
    DecayUpTo g u Ω (w₁ + w₂) n (tensor0SFieldSmulByFun (𝕜 := ℝ) (E := E) (H := H) (I := I)
      (M := M) (∞ : WithTop ℕ∞) φ hφ B) := by
  intro m
  choose Ka hKa using hA
  choose Kb hKb using hB
  refine ⟨∑ c ∈ Finset.range (m + 1), (m.choose c : ℝ) * |Ka c| * |Kb (m - c)|,
    fun hm x hx => ?_⟩
  obtain ⟨basis, hinv⟩ := exists_identity_basis g x
  refine (iterCov_smulF_le (I := I) g x basis hinv m φ hφ B).trans ?_
  rw [Finset.sum_mul]
  refine Finset.sum_le_sum fun c hc => ?_
  have hcm : c ≤ m := Nat.lt_succ_iff.mp (Finset.mem_range.mp hc)
  have hux := hu x hx
  have ha := (hKa c (hcm.trans hm) x hx).trans
    (mul_le_mul_of_nonneg_right (le_abs_self (Ka c)) (Real.rpow_nonneg hux.le _))
  have hb := (hKb (m - c) ((Nat.sub_le m c).trans hm) x hx).trans
    (mul_le_mul_of_nonneg_right (le_abs_self (Kb (m - c))) (Real.rpow_nonneg hux.le _))
  have hpow : u x ^ (-(w₁ + (c : ℝ) / 2)) * u x ^ (-(w₂ + ((m - c : ℕ) : ℝ) / 2)) =
      u x ^ (-(w₁ + w₂ + (m : ℝ) / 2)) := by
    rw [← Real.rpow_add hux]
    congr 1
    rw [Nat.cast_sub hcm]
    ring
  have hnn : 0 ≤ |Ka c| * u x ^ (-(w₁ + (c : ℝ) / 2)) :=
    mul_nonneg (abs_nonneg _) (Real.rpow_nonneg hux.le _)
  have hmul := mul_le_mul (mul_le_mul_of_nonneg_left ha (Nat.cast_nonneg (m.choose c))) hb
    (Real.sqrt_nonneg _) (mul_nonneg (Nat.cast_nonneg (m.choose c)) hnn)
  refine hmul.trans_eq ?_
  rw [← hpow]
  ring

omit [IsManifold I 2 M] in
/-- **One more order from the covariant derivative**: a bound of order zero and the decay of the
covariant derivative up to the order `n` give the decay up to the order `n + 1`. -/
theorem DecayUpTo.succ_of_covStep {w : ℝ} {n r : ℕ}
    {S : Tensor0SField (I := I) (M := M) (n := ∞) r}
    (h0 : ∃ K : ℝ, ∀ x ∈ Ω, Real.sqrt (normSq0S (I := I) g x r (S x)) ≤ K * u x ^ (-w))
    (h : DecayUpTo g u Ω (w + 1 / 2) n (covStep (I := I) g r S)) :
    DecayUpTo g u Ω w (n + 1) S := by
  intro j
  by_cases hj0 : j = 0
  · subst hj0
    obtain ⟨K, hK⟩ := h0
    refine ⟨K, fun _ x hx => ?_⟩
    have he : -(w + ((0 : ℕ) : ℝ) / 2) = -w := by simp
    rw [he]
    exact hK x hx
  · obtain ⟨i, rfl⟩ : ∃ i : ℕ, j = i + 1 := ⟨j - 1, by omega⟩
    obtain ⟨K, hK⟩ := h i
    refine ⟨K, fun hj x hx => ?_⟩
    obtain ⟨basis, hinv⟩ := exists_identity_basis g x
    rw [normSq0S_iterCov_shift (I := I) g S i x basis hinv]
    have h1 := hK (Nat.le_of_succ_le_succ hj) x hx
    have he : -(w + ((i + 1 : ℕ) : ℝ) / 2) = -(w + 1 / 2 + (i : ℝ) / 2) := by
      push_cast
      ring
    rw [he]
    exact h1

/-! ### Consequences for the decay in all orders -/

omit [IsManifold I 2 M] in
/-- **Weighted decay is local**: fields which agree on the open set `Ω` decay together. -/
theorem Decay.congr {w : ℝ} {r : ℕ} {A B : Tensor0SField (I := I) (M := M) (n := ∞) r}
    (hΩ : IsOpen Ω) (hAB : ∀ x ∈ Ω, A x = B x) (h : Decay g u Ω w A) : Decay g u Ω w B :=
  decay_iff_upTo.mpr fun n => (decay_iff_upTo.mp h n).congr hΩ hAB

omit [IsManifold I 2 M] in
/-- **Decay from the covariant derivative**: a field bounded by `K u^(-w)` whose covariant
derivative has weight `w + 1/2` has weight `w`. -/
theorem decay_of_covStep {w : ℝ} {r : ℕ} {S : Tensor0SField (I := I) (M := M) (n := ∞) r}
    (h0 : ∃ K : ℝ, ∀ x ∈ Ω, Real.sqrt (normSq0S (I := I) g x r (S x)) ≤ K * u x ^ (-w))
    (h : Decay g u Ω (w + 1 / 2) (covStep (I := I) g r S)) : Decay g u Ω w S :=
  decay_iff_upTo.mpr fun n =>
    (DecayUpTo.succ_of_covStep h0 (decay_iff_upTo.mp h n)).of_le (Nat.le_succ n)

omit [IsManifold I 2 M] in
/-- The zero field decays with every weight. -/
theorem decay_zero (g : SmoothRiemannianMetric I M) (u : M → ℝ) (Ω : Set M) (w : ℝ) (r : ℕ) :
    Decay g u Ω w (0 : Tensor0SField (I := I) (M := M) (n := ∞) r) := by
  intro j
  refine ⟨0, fun x _ => ?_⟩
  have hz : iterCov (I := I) g r (0 : Tensor0SField (I := I) (M := M) (n := ∞) r) j =
      (0 : ℝ) • iterCov (I := I) g r (0 : Tensor0SField (I := I) (M := M) (n := ∞) r) j := by
    rw [← iterCov_smul, zero_smul]
  rw [hz]
  change Real.sqrt (normSq0S (I := I) g x (r + j)
    ((0 : ℝ) • iterCov (I := I) g r (0 : Tensor0SField (I := I) (M := M) (n := ∞) r) j x)) ≤ _
  rw [sqrt_normSq0S_smul]
  simp

/-! ### Norms of functions, one-forms and the metric -/

omit [CompleteSpace E] [T2Space M] [IsManifold I 2 M] in
/-- The norm of a function as a tensor field of arity zero. -/
theorem sqrt_normSq0S_fromScalarField (g : SmoothRiemannianMetric I M) {φ : M → ℝ}
    (hφ : ContMDiff I 𝓘(ℝ, ℝ) ∞ φ) (x : M) :
    Real.sqrt (normSq0S (I := I) g x 0
      (Tensor0SField.fromScalarField (𝕜 := ℝ) (E := E) (H := H) (I := I) (M := M)
        (∞ : WithTop ℕ∞) φ hφ x)) = |φ x| := by
  classical
  obtain ⟨basis, hinv⟩ := exists_identity_basis g x
  rw [normSq0S_identity_eq_sum_sq (I := I) g x 0 basis hinv, Fintype.sum_unique,
    component0S_apply, Tensor0SField.fromScalarField_apply, Real.sqrt_sq_eq_abs]

omit [CompleteSpace E] [T2Space M] [IsManifold I 2 M] in
/-- **The norm of a one-form is the norm of its dual vector.** -/
theorem normSq0S_one_of_dual (g : SmoothRiemannianMetric I M) {x : M} (A : Tensor0SSpace 1 I x)
    (Z : TangentSpace I x) (hA : ∀ v : TangentSpace I x, A ![v] = g.inner x Z v) :
    normSq0S (I := I) g x 1 A = g.inner x Z Z := by
  classical
  obtain ⟨basis, hON⟩ := exists_orthonormal_basis (I := I) g x
  have hinv := metricInverseInBasis_identity_of_orthonormal (I := I) g basis hON
  rw [normSq0S_identity_eq_sum_sq (I := I) g x 1 basis hinv]
  have hcomp : ∀ slots : Fin 1 → Fin (Module.finrank ℝ (TangentSpace I x)),
      component0S (I := I) basis A slots = g.inner x Z (basis (slots 0)) := by
    intro slots
    rw [component0S_apply, ← hA]
    apply congrArg (fun sl => A sl)
    funext a
    fin_cases a
    rfl
  simp only [hcomp]
  rw [Fintype.sum_equiv (Equiv.funUnique (Fin 1) (Fin (Module.finrank ℝ (TangentSpace I x))))
    (fun slots => g.inner x Z (basis (slots 0)) ^ 2) (fun i => g.inner x Z (basis i) ^ 2)
    (fun slots => rfl)]
  have hZ : Z = ∑ i, g.inner x Z (basis i) • basis i := by
    conv_lhs => rw [← basis.sum_repr Z]
    exact Finset.sum_congr rfl fun i _ => by rw [orthonormal_repr g basis hON Z i]
  have h1 : g.inner x Z Z = g.inner x Z (∑ i, g.inner x Z (basis i) • basis i) :=
    congrArg (fun v => g.inner x Z v) hZ
  refine Eq.symm (h1.trans ?_)
  rw [map_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [map_smul, smul_eq_mul, sq]

omit [CompleteSpace E] [T2Space M] [IsManifold I 2 M] in
/-- The norm of the metric tensor is at most the dimension. -/
theorem sqrt_normSq0S_metricTensorField_le (g : SmoothRiemannianMetric I M) (x : M) :
    Real.sqrt (normSq0S (I := I) g x 2 (metricTensorField (I := I) g x)) ≤
      (Module.finrank ℝ E : ℝ) := by
  classical
  obtain ⟨basis, hON⟩ := exists_orthonormal_basis (I := I) g x
  have hinv := metricInverseInBasis_identity_of_orthonormal (I := I) g basis hON
  rw [normSq0S_identity_eq_sum_sq (I := I) g x 2 basis hinv]
  have hle : ∑ slots : Fin 2 → Fin (Module.finrank ℝ (TangentSpace I x)),
      component0S (I := I) basis (metricTensorField (I := I) g x) slots ^ 2 ≤
      ∑ _slots : Fin 2 → Fin (Module.finrank ℝ (TangentSpace I x)), (1 : ℝ) := by
    refine Finset.sum_le_sum fun slots _ => ?_
    rw [component0S_apply, metricTensorField_apply, hON]
    split_ifs <;> norm_num
  have hcard : (∑ _slots : Fin 2 → Fin (Module.finrank ℝ (TangentSpace I x)), (1 : ℝ)) =
      (Module.finrank ℝ E : ℝ) ^ 2 := by
    rw [Finset.sum_const, Finset.card_univ, Fintype.card_fun, Fintype.card_fin, Fintype.card_fin,
      nsmul_eq_mul, mul_one]
    push_cast
    rfl
  calc Real.sqrt (∑ slots : Fin 2 → Fin (Module.finrank ℝ (TangentSpace I x)),
        component0S (I := I) basis (metricTensorField (I := I) g x) slots ^ 2)
      ≤ Real.sqrt ((Module.finrank ℝ E : ℝ) ^ 2) := Real.sqrt_le_sqrt (hle.trans_eq hcard)
    _ = (Module.finrank ℝ E : ℝ) := Real.sqrt_sq (Nat.cast_nonneg _)

/-! ### The differential of a function and the metric tensor -/

omit [IsManifold I 2 M] in
/-- **The covariant derivative of a function is its differential.** -/
theorem covStep_fromScalarField_apply (g : SmoothRiemannianMetric I M) {φ : M → ℝ}
    (hφ : ContMDiff I 𝓘(ℝ, ℝ) ∞ φ) (x : M) (v : TangentSpace I x) :
    covStep (I := I) g 0 (Tensor0SField.fromScalarField (𝕜 := ℝ) (E := E) (H := H) (I := I)
      (M := M) (∞ : WithTop ℕ∞) φ hφ) x ![v] = mvfderiv (I := I) φ x v := by
  obtain ⟨X, hX⟩ := ContMDiffSection.exists_eq_at
    (I := I) (F := E) (V := TangentSpace I) (n := (⊤ : ℕ∞)) x v
  let V : Fin 0 → ContMDiffSection I E ∞ (TangentSpace I : M → Type _) := fun q => q.elim0
  have hm : (![v] : Fin (0 + 1) → TangentSpace I x) =
      Fin.cons (X x) (fun q : Fin 0 => V q x) := by
    funext q
    fin_cases q
    exact hX.symm
  have hfun : (fun y : M => (Tensor0SField.fromScalarField (𝕜 := ℝ) (E := E) (H := H) (I := I)
      (M := M) (∞ : WithTop ℕ∞) φ hφ) y (fun q : Fin 0 => V q y)) = φ := by
    funext y
    rw [Tensor0SField.fromScalarField_apply]
  rw [hm, covStep_eval_smooth_slots, hfun, Finset.univ_eq_empty, Finset.sum_empty, sub_zero, hX]

/-- **The metric tensor is parallel.** -/
theorem covStep_metricTensorField (g : SmoothRiemannianMetric I M) :
    covStep (I := I) g 2 (metricTensorField (I := I) g) = 0 :=
  DifferentialGeometry.CheegerGromovCompactness.totalNabla0SRealizes_unique (iterCov_realizes (I := I) g (metricTensorField (I := I) g) 0)
    (zero_realizes_metric (I := I) (leviCivitaConnectionOfMetric (I := I) g) g
      (leviCivitaConnectionOfMetric_isMetricCompatible (I := I) g))

/-- **The metric tensor has weight zero.** -/
theorem decay_metric (g : SmoothRiemannianMetric I M) (u : M → ℝ) (Ω : Set M) :
    Decay g u Ω 0 (metricTensorField (I := I) g) := by
  refine decay_of_covStep ⟨(Module.finrank ℝ E : ℝ), fun x _ => ?_⟩ ?_
  · rw [neg_zero, Real.rpow_zero, mul_one]
    exact sqrt_normSq0S_metricTensorField_le g x
  · rw [covStep_metricTensorField]
    exact decay_zero g u Ω _ _

/-! ### The derivative of a reciprocal -/

omit [FiniteDimensional ℝ E] [CompleteSpace E] [IsManifold I ∞ M] [T2Space M] [IsManifold I 1 M] [IsManifold I 2 M] in
/-- **The derivative of a reciprocal**: if `t N = 1` near `x`, then `dt = -t² dN` at `x`. -/
theorem mvfderiv_of_mul_eq_one {t N : M → ℝ} {x : M}
    (ht : MDifferentiableAt I 𝓘(ℝ, ℝ) t x) (hN : MDifferentiableAt I 𝓘(ℝ, ℝ) N x)
    (h : (fun y : M => t y * N y) =ᶠ[𝓝 x] fun _ => (1 : ℝ)) (v : TangentSpace I x) :
    mvfderiv (I := I) t x v = -(t x * t x) * mvfderiv (I := I) N x v := by
  have hprod := DifferentialGeometry.Geometry.Operator.mvfderiv_mul (I := I) v ht hN
  have h0 : mvfderiv (I := I) (fun y : M => t y * N y) x v = 0 := by
    rw [DifferentialGeometry.Tensor.Coordinates.mvfderiv_congr_eventually (I := I) v h]
    simp [mvfderiv]
  rw [h0] at hprod
  have hx1 : t x * N x = 1 := h.self_of_nhds
  have h2 : mvfderiv (I := I) t x v * N x = -(t x * mvfderiv (I := I) N x v) := by linarith
  calc mvfderiv (I := I) t x v = mvfderiv (I := I) t x v * (t x * N x) := by rw [hx1, mul_one]
    _ = (mvfderiv (I := I) t x v * N x) * t x := by ring
    _ = -(t x * t x) * mvfderiv (I := I) N x v := by rw [h2]; ring

/-! ### Decay from a derivative identity -/

omit [CompleteSpace E] [IsManifold I ∞ M] [T2Space M] [IsManifold I 2 M] in
/-- The square of a function as a product with itself. -/
theorem smulByFun_fromScalarField {φ ψ : M → ℝ} (hφ : ContMDiff I 𝓘(ℝ, ℝ) ∞ φ)
    (hψ : ContMDiff I 𝓘(ℝ, ℝ) ∞ ψ) :
    tensor0SFieldSmulByFun (𝕜 := ℝ) (E := E) (H := H) (I := I) (M := M) (∞ : WithTop ℕ∞) φ hφ
        (Tensor0SField.fromScalarField (𝕜 := ℝ) (E := E) (H := H) (I := I) (M := M)
          (∞ : WithTop ℕ∞) ψ hψ) =
      Tensor0SField.fromScalarField (𝕜 := ℝ) (E := E) (H := H) (I := I) (M := M)
        (∞ : WithTop ℕ∞) (fun y => φ y * ψ y) (hφ.mul hψ) := by
  refine DFunLike.ext _ _ (fun x => ?_)
  refine tensor0SSpace_ext (I := I) 0 x (fun v => ?_)
  rw [tensor0SField_smulByFun_apply, Tensor0SSpace.smul_apply, smul_eq_mul,
    Tensor0SField.fromScalarField_apply, Tensor0SField.fromScalarField_apply]

/-- **Decay from a derivative identity of Riccati type.**  If on the open set `Ω`

  `dφ = c φ² θ`,  `|φ| ≤ K u^(-w)`,  `θ` of weight `w_θ` with `w + w_θ ≥ 1/2`,

then `φ` decays with weight `w`.  For `φ = 1/N` the identity is `dφ = -φ² dN`. -/
theorem decay_of_riccati (hΩ : IsOpen Ω) (hu : ∀ x ∈ Ω, 1 ≤ u x) {w wθ : ℝ}
    (hw : 1 / 2 ≤ w + wθ) {φ : M → ℝ} (hφ : ContMDiff I 𝓘(ℝ, ℝ) ∞ φ) (c : ℝ)
    {θ : Tensor0SField (I := I) (M := M) (n := ∞) 1}
    (h0 : ∃ K : ℝ, ∀ x ∈ Ω, |φ x| ≤ K * u x ^ (-w))
    (hθ : Decay g u Ω wθ θ)
    (hd : ∀ x ∈ Ω, covStep (I := I) g 0 (Tensor0SField.fromScalarField (𝕜 := ℝ) (E := E)
        (H := H) (I := I) (M := M) (∞ : WithTop ℕ∞) φ hφ) x =
      (c • tensor0SFieldSmulByFun (𝕜 := ℝ) (E := E) (H := H) (I := I) (M := M)
        (∞ : WithTop ℕ∞) (fun y => φ y * φ y) (hφ.mul hφ) θ) x) :
    Decay g u Ω w (Tensor0SField.fromScalarField (𝕜 := ℝ) (E := E) (H := H) (I := I) (M := M)
      (∞ : WithTop ℕ∞) φ hφ) := by
  have hupos : ∀ x ∈ Ω, 0 < u x := fun x hx => lt_of_lt_of_le one_pos (hu x hx)
  have h0' : ∃ K : ℝ, ∀ x ∈ Ω, Real.sqrt (normSq0S (I := I) g x 0
      (Tensor0SField.fromScalarField (𝕜 := ℝ) (E := E) (H := H) (I := I) (M := M)
        (∞ : WithTop ℕ∞) φ hφ x)) ≤ K * u x ^ (-w) := by
    obtain ⟨K, hK⟩ := h0
    exact ⟨K, fun x hx => by rw [sqrt_normSq0S_fromScalarField]; exact hK x hx⟩
  rw [decay_iff_upTo]
  intro n
  induction n with
  | zero =>
    intro j
    obtain ⟨K, hK⟩ := h0'
    refine ⟨K, fun hj x hx => ?_⟩
    obtain rfl : j = 0 := Nat.le_zero.mp hj
    have he : -(w + ((0 : ℕ) : ℝ) / 2) = -w := by simp
    rw [he]
    exact hK x hx
  | succ n ih =>
    have h2 : DecayUpTo g u Ω (w + w) n (Tensor0SField.fromScalarField (𝕜 := ℝ) (E := E)
        (H := H) (I := I) (M := M) (∞ : WithTop ℕ∞) (fun y => φ y * φ y) (hφ.mul hφ)) := by
      rw [← smulByFun_fromScalarField hφ hφ]
      exact DecayUpTo.smulFun hφ hupos ih ih
    have h3 := DecayUpTo.smulFun (hφ.mul hφ) hupos h2 (decay_iff_upTo.mp hθ n)
    have h4 := (h3.mono hu (show w + 1 / 2 ≤ w + w + wθ by linarith)).smul c
    exact DecayUpTo.succ_of_covStep h0' (h4.congr hΩ fun x hx => (hd x hx).symm)

end BryantVerification.TensorPullback
