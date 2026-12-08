import DifferentialGeometry.Geometry.Metric.Convergence.DerivativeNorm.Product
import DifferentialGeometry.Geometry.Connection.MetricTrace.Iterated
import DifferentialGeometry.Tensor.Metric.ScaleNorm

/-!
# Weighted decay of tensor fields in all orders

Let `u` be a positive function on a Riemannian manifold `(M, g)` and `Ω ⊆ M`.  A smooth `(0, r)`
tensor field `S` **decays with weight `w`** on `Ω` (`Decay g u Ω w S`) if for every order `j`
there is `K` with

  `|∇^j S|(x) ≤ K u(x)^(-w - j/2)`  for `x ∈ Ω`,

in the library form of the iterated covariant derivative (`iterCov`) and of the norm (`normSq0S`).
This is the scaling of the derivatives of the curvature of the soliton with `u` the shifted
potential (`|∇^j Rm| ≤ K u^(-1-j/2)`).  The class is closed under

* the covariant derivative, which raises the weight by `1/2` (`Decay.covStep`);
* tensor products, where the weights add (`Decay.product`, from the Leibniz inequality of the
  library `iterCov_product_sqrtNormSq_le`), and products with functions (`Decay.smulFun`);
* the metric trace in the first two slots (`Decay.metricTrace`, library
  `iterCov_metricTrace_normSq_le`) and permutations of the slots (`Decay.domDomCongr`);
* sums, differences and constant multiples (`Decay.add`, `Decay.sub`, `Decay.smul`,
  `Decay.sum`);

and it is monotone in the weight where `u ≥ 1` (`Decay.mono`).  This is the calculus for the
bounds of the iterated Gauss operator of Part 82 in the fourth step of the proof of
Proposition 3.1 of [Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264).
-/

set_option autoImplicit false
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators

namespace BryantVerification.TensorPullback
open DifferentialGeometry DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.CheegerGromovCompactness DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Tensor
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.Tensor.RSTensor

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [CompleteSpace E]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M]
  [IsManifold I 1 M] [IsManifold I 2 M]

/-- **Weighted decay in all orders**: `|∇^j S| ≤ K_j u^(-w - j/2)` on `Ω`. -/
def Decay (g : SmoothRiemannianMetric I M) (u : M → ℝ) (Ω : Set M) (w : ℝ) {r : ℕ}
    (S : Tensor0SField (I := I) (M := M) (n := ∞) r) : Prop :=
  ∀ j : ℕ, ∃ K : ℝ, ∀ x ∈ Ω,
    Real.sqrt (normSq0S (I := I) g x (r + j) (iterCov (I := I) g r S j x)) ≤
      K * u x ^ (-(w + (j : ℝ) / 2))

omit [CompleteSpace E] [T2Space M] [IsManifold I 1 M] [IsManifold I 2 M] in
/-- An orthonormal basis in the form used by the norm identities of the library. -/
theorem exists_identity_basis (g : SmoothRiemannianMetric I M) (x : M) :
    ∃ basis : Module.Basis (Fin (Module.finrank ℝ (TangentSpace I x))) ℝ (TangentSpace I x),
      MetricInverseInBasis (I := I) g x basis
        (identityInvMetric (Idx := Fin (Module.finrank ℝ (TangentSpace I x)))) := by
  obtain ⟨basis, hON⟩ := exists_orthonormal_basis (I := I) g x
  exact ⟨basis, metricInverseInBasis_identity_of_orthonormal (I := I) g basis hON⟩

variable {g : SmoothRiemannianMetric I M} {u : M → ℝ} {Ω : Set M}

omit [IsManifold I 2 M] in
/-- The bound of order zero. -/
theorem Decay.zero_order {w : ℝ} {r : ℕ} {S : Tensor0SField (I := I) (M := M) (n := ∞) r}
    (h : Decay g u Ω w S) :
    ∃ K : ℝ, ∀ x ∈ Ω, Real.sqrt (normSq0S (I := I) g x r (S x)) ≤ K * u x ^ (-w) := by
  obtain ⟨K, hK⟩ := h 0
  refine ⟨K, fun x hx => ?_⟩
  have h0 := hK x hx
  have he : -(w + ((0 : ℕ) : ℝ) / 2) = -w := by simp
  rw [he] at h0
  exact h0

omit [IsManifold I 2 M] in
/-- **The class is monotone in the weight** where `u ≥ 1`. -/
theorem Decay.mono {w w' : ℝ} {r : ℕ} {S : Tensor0SField (I := I) (M := M) (n := ∞) r}
    (hu : ∀ x ∈ Ω, 1 ≤ u x) (hw : w' ≤ w) (h : Decay g u Ω w S) : Decay g u Ω w' S := by
  intro j
  obtain ⟨K, hK⟩ := h j
  refine ⟨|K|, fun x hx => ?_⟩
  have hux := hu x hx
  have hpos : 0 < u x := lt_of_lt_of_le one_pos hux
  have h1 : K * u x ^ (-(w + (j : ℝ) / 2)) ≤ |K| * u x ^ (-(w + (j : ℝ) / 2)) :=
    mul_le_mul_of_nonneg_right (le_abs_self K) (Real.rpow_nonneg hpos.le _)
  have h2 : u x ^ (-(w + (j : ℝ) / 2)) ≤ u x ^ (-(w' + (j : ℝ) / 2)) :=
    Real.rpow_le_rpow_of_exponent_le hux (by linarith)
  exact (hK x hx).trans (h1.trans (mul_le_mul_of_nonneg_left h2 (abs_nonneg K)))

omit [IsManifold I 2 M] in
/-- **The covariant derivative raises the weight by `1/2`.** -/
theorem Decay.covStep {w : ℝ} {r : ℕ} {S : Tensor0SField (I := I) (M := M) (n := ∞) r}
    (h : Decay g u Ω w S) : Decay g u Ω (w + 1 / 2) (covStep (I := I) g r S) := by
  intro j
  obtain ⟨K, hK⟩ := h (j + 1)
  refine ⟨K, fun x hx => ?_⟩
  obtain ⟨basis, hinv⟩ := exists_identity_basis g x
  rw [← normSq0S_iterCov_shift (I := I) g S j x basis hinv]
  have h0 := hK x hx
  have he : -(w + ((j + 1 : ℕ) : ℝ) / 2) = -(w + 1 / 2 + (j : ℝ) / 2) := by
    push_cast
    ring
  rw [he] at h0
  exact h0

/-- **The weights add under tensor products.** -/
theorem Decay.product {w₁ w₂ : ℝ} {s q : ℕ}
    {A : Tensor0SField (I := I) (M := M) (n := ∞) s}
    {B : Tensor0SField (I := I) (M := M) (n := ∞) q}
    (hu : ∀ x ∈ Ω, 0 < u x) (hA : Decay g u Ω w₁ A) (hB : Decay g u Ω w₂ B) :
    Decay g u Ω (w₁ + w₂) (tensor0SFieldProduct (∞ : WithTop ℕ∞) A B) := by
  intro m
  choose Ka hKa using hA
  choose Kb hKb using hB
  refine ⟨∑ c ∈ Finset.range (m + 1), (m.choose c : ℝ) * |Ka c| * |Kb (m - c)|,
    fun x hx => ?_⟩
  obtain ⟨basis, hinv⟩ := exists_identity_basis g x
  refine (iterCov_product_sqrtNormSq_le (I := I) g x basis hinv m A B).trans ?_
  rw [Finset.sum_mul]
  refine Finset.sum_le_sum fun c hc => ?_
  have hcm : c ≤ m := Nat.lt_succ_iff.mp (Finset.mem_range.mp hc)
  have hux := hu x hx
  have ha := (hKa c x hx).trans
    (mul_le_mul_of_nonneg_right (le_abs_self (Ka c)) (Real.rpow_nonneg hux.le _))
  have hb := (hKb (m - c) x hx).trans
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

/-- **The metric trace in the first two slots keeps the weight.** -/
theorem Decay.metricTrace {w : ℝ} {r : ℕ}
    {A : Tensor0SField (I := I) (M := M) (n := ∞) (r + 2)} (h : Decay g u Ω w A) :
    Decay g u Ω w (metricTraceFirstTwoField (I := I) g A) := by
  intro k
  obtain ⟨K, hK⟩ := h k
  refine ⟨Real.sqrt ((Module.finrank ℝ E : ℝ) ^ ((r + k) + 2)) * K, fun x hx => ?_⟩
  have h1 := Real.sqrt_le_sqrt (iterCov_metricTrace_normSq_le (I := I) g A k x)
  rw [Real.sqrt_mul (by positivity)] at h1
  refine h1.trans ?_
  rw [mul_assoc]
  exact mul_le_mul_of_nonneg_left (hK x hx) (Real.sqrt_nonneg _)

omit [IsManifold I 2 M] in
/-- **Permutations of the slots keep the weight.** -/
theorem Decay.domDomCongr {w : ℝ} {s s' : ℕ} (e : Fin s ≃ Fin s')
    {S : Tensor0SField (I := I) (M := M) (n := ∞) s} (h : Decay g u Ω w S) :
    Decay g u Ω w (Tensor0SField.domDomCongr (∞ : WithTop ℕ∞) e S) := by
  intro j
  obtain ⟨K, hK⟩ := h j
  refine ⟨K, fun x hx => ?_⟩
  obtain ⟨basis, hinv⟩ := exists_identity_basis g x
  rw [normSq0S_iterCov_domDomCongr (I := I) g e S j x basis hinv]
  exact hK x hx

omit [IsManifold I 2 M] in
/-- Sums keep the weight. -/
theorem Decay.add {w : ℝ} {r : ℕ} {A B : Tensor0SField (I := I) (M := M) (n := ∞) r}
    (hA : Decay g u Ω w A) (hB : Decay g u Ω w B) : Decay g u Ω w (A + B) := by
  intro j
  obtain ⟨Ka, hKa⟩ := hA j
  obtain ⟨Kb, hKb⟩ := hB j
  refine ⟨Ka + Kb, fun x hx => ?_⟩
  obtain ⟨basis, hinv⟩ := exists_identity_basis g x
  rw [iterCov_add]
  refine (sqrt_normSq0S_add_le (I := I) g _ _ basis hinv).trans ?_
  rw [add_mul]
  exact add_le_add (hKa x hx) (hKb x hx)

omit [IsManifold I 2 M] in
/-- Constant multiples keep the weight. -/
theorem Decay.smul {w : ℝ} {r : ℕ} {A : Tensor0SField (I := I) (M := M) (n := ∞) r} (c : ℝ)
    (hA : Decay g u Ω w A) : Decay g u Ω w (c • A) := by
  intro j
  obtain ⟨K, hK⟩ := hA j
  refine ⟨|c| * K, fun x hx => ?_⟩
  rw [iterCov_smul]
  change Real.sqrt (normSq0S (I := I) g x (r + j) (c • iterCov (I := I) g r A j x)) ≤ _
  rw [sqrt_normSq0S_smul, mul_assoc]
  exact mul_le_mul_of_nonneg_left (hK x hx) (abs_nonneg c)

omit [IsManifold I 2 M] in
/-- Differences keep the weight. -/
theorem Decay.sub {w : ℝ} {r : ℕ} {A B : Tensor0SField (I := I) (M := M) (n := ∞) r}
    (hA : Decay g u Ω w A) (hB : Decay g u Ω w B) : Decay g u Ω w (A - B) := by
  have h := hA.add (hB.smul (-1))
  have he : A + (-1 : ℝ) • B = A - B := by
    rw [neg_one_smul, sub_eq_add_neg]
  rw [he] at h
  exact h

omit [IsManifold I 2 M] in
/-- Finite sums keep the weight. -/
theorem Decay.sum {w : ℝ} {r : ℕ} {ι : Type*} (t : Finset ι)
    (A : ι → Tensor0SField (I := I) (M := M) (n := ∞) r)
    (hA : ∀ i ∈ t, Decay g u Ω w (A i)) : Decay g u Ω w (∑ i ∈ t, A i) := by
  classical
  induction t using Finset.induction_on with
  | empty =>
    intro j
    refine ⟨0, fun x _ => ?_⟩
    have h0 := Decay.smul (g := g) (u := u) (Ω := (∅ : Set M)) (w := w) (0 : ℝ)
      (A := (0 : Tensor0SField (I := I) (M := M) (n := ∞) r)) (fun j => ⟨0, fun _ hx => hx.elim⟩)
    have hz : iterCov (I := I) g r (∑ i ∈ (∅ : Finset ι), A i) j =
        (0 : ℝ) • iterCov (I := I) g r (0 : Tensor0SField (I := I) (M := M) (n := ∞) r) j := by
      rw [Finset.sum_empty, ← iterCov_smul, zero_smul]
    rw [hz]
    change Real.sqrt (normSq0S (I := I) g x (r + j)
      ((0 : ℝ) • iterCov (I := I) g r (0 : Tensor0SField (I := I) (M := M) (n := ∞) r) j x)) ≤ _
    rw [sqrt_normSq0S_smul]
    simp
  | insert a t ha ih =>
    rw [Finset.sum_insert ha]
    exact (hA a (Finset.mem_insert_self a t)).add
      (ih fun i hi => hA i (Finset.mem_insert_of_mem hi))

/-- **Products with functions**: the weights add. -/
theorem Decay.smulFun {w₁ w₂ : ℝ} {q : ℕ} {φ : M → ℝ} (hφ : ContMDiff I 𝓘(ℝ, ℝ) ∞ φ)
    {B : Tensor0SField (I := I) (M := M) (n := ∞) q}
    (hu : ∀ x ∈ Ω, 0 < u x)
    (hA : Decay g u Ω w₁ (Tensor0SField.fromScalarField (𝕜 := ℝ) (E := E) (H := H) (I := I)
      (M := M) (∞ : WithTop ℕ∞) φ hφ))
    (hB : Decay g u Ω w₂ B) :
    Decay g u Ω (w₁ + w₂) (tensor0SFieldSmulByFun (𝕜 := ℝ) (E := E) (H := H) (I := I) (M := M)
      (∞ : WithTop ℕ∞) φ hφ B) := by
  have h := (Decay.product hu hA hB).domDomCongr (finCongr (Nat.zero_add q))
  rw [← smulByFun_eq_product (I := I) φ hφ B] at h
  exact h

end BryantVerification.TensorPullback
