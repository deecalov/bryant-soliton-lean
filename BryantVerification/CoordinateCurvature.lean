import BryantVerification.Geometry

/-!
# Riemannian curvature in coordinates

A self-contained development of the Levi-Civita connection, the Riemann tensor
and the Ricci tensor for a metric given as a matrix-valued function on
`Fin N → ℝ`.  No manifolds, bundles or charts are involved: everything is
multivariable calculus on a coordinate patch, which is all the rest of this
development needs.

## Why this exists

`SolitonReduction.lean` reduces the rotationally symmetric steady soliton system
to `familyResidual = 0`, but it has to *take* the two components of
`Ric + Hess f = 0` as definitions, because this Mathlib has no curvature tensor.
This module removes that: the components are computed here, from the metric.

## Definitions are characterised, not posited

The point of the module is that nothing is transcribed:

* `christoffel_symm` and `christoffel_unique` show the connection is *the*
  Levi-Civita connection — the unique torsion-free metric-compatible one
  (Koszul).  Only the metric is input.
* `riemann_eq_commutator` shows the curvature tensor is the commutator of
  covariant derivatives.  On coordinate fields the Lie bracket vanishes, so the
  defining identity `R(X,Y)Z = ∇_X∇_Y Z - ∇_Y∇_X Z - ∇_{[X,Y]}Z` reduces to a
  plain commutator, and `riemann` is forced rather than chosen.
* The remaining convention — which trace is called Ricci, and with what sign —
  is pinned by computation in `CoordinateCurvatureNormalization.lean`, where the
  round `m`-sphere is shown to satisfy `Ric = (m-1) g` for several `m`.

The inverse metric is supplied as a separate function together with the
hypothesis that it inverts the metric.  This avoids the `Matrix.inv` API
entirely and makes the statements slightly more general.
-/

namespace BryantVerification

open Finset

variable {N : ℕ}

/-! ## Core definitions -/

/-- Partial derivative of `f` along the `i`-th coordinate. -/
noncomputable def pderiv (i : Fin N) (f : (Fin N → ℝ) → ℝ) (x : Fin N → ℝ) : ℝ :=
  deriv (fun t => f (Function.update x i t)) (x i)

/-- Christoffel symbols of the second kind, built from the metric `g` and a
pointwise inverse `ginv`.  Supplying the inverse separately avoids the
`Matrix.inv` API entirely; the hypothesis relating them appears where needed. -/
noncomputable def christoffel (g ginv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ)
    (x : Fin N → ℝ) (k i j : Fin N) : ℝ :=
  (∑ l, ginv x k l *
    (pderiv i (fun y => g y j l) x + pderiv j (fun y => g y i l) x
      - pderiv l (fun y => g y i j) x)) / 2

/-- Riemann curvature tensor `R^ρ_{σμν}`. -/
noncomputable def riemann (g ginv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ)
    (x : Fin N → ℝ) (ρ σ μ ν : Fin N) : ℝ :=
  pderiv μ (fun y => christoffel g ginv y ρ ν σ) x
    - pderiv ν (fun y => christoffel g ginv y ρ μ σ) x
    + ∑ l, (christoffel g ginv x ρ μ l * christoffel g ginv x l ν σ
          - christoffel g ginv x ρ ν l * christoffel g ginv x l μ σ)

/-- Ricci tensor, the contraction `Ric_{σν} = R^μ_{σμν}`. -/
noncomputable def ricci (g ginv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ)
    (x : Fin N → ℝ) (σ ν : Fin N) : ℝ :=
  ∑ μ, riemann g ginv x μ σ μ ν

/-- Connection Hessian of a scalar: `∂_i ∂_j F - Γ^k_ij ∂_k F`. -/
noncomputable def hess (g ginv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ)
    (F : (Fin N → ℝ) → ℝ) (x : Fin N → ℝ) (i j : Fin N) : ℝ :=
  pderiv i (fun y => pderiv j F y) x - ∑ k, christoffel g ginv x k i j * pderiv k F x

/-! ## Characterisation: this really is the Levi-Civita connection -/

/-- The connection is symmetric in its lower indices, i.e. torsion-free. -/
theorem christoffel_symm (g ginv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ)
    (hg : ∀ y i j, g y i j = g y j i) (x : Fin N → ℝ) (k i j : Fin N) :
    christoffel g ginv x k i j = christoffel g ginv x k j i := by
  have hfun : (fun y => g y i j) = (fun y => g y j i) := funext fun y => hg y i j
  unfold christoffel
  rw [hfun]
  congr 1
  refine Finset.sum_congr rfl fun l _ => ?_
  ring

/-- **Koszul uniqueness.**  Any connection that is symmetric in its lower indices
and compatible with the metric coincides with `christoffel`.

This is the lemma that upgrades `christoffel` from "a formula we wrote down" to
"*the* Levi-Civita connection": it is pinned by two properties that are
themselves stated directly, not transcribed. -/
theorem christoffel_unique
    (g ginv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ) (x : Fin N → ℝ)
    (hg : ∀ y i j, g y i j = g y j i)
    (hinv : ∀ m l, ∑ k, ginv x m k * g x l k = if m = l then 1 else 0)
    (G : Fin N → Fin N → Fin N → ℝ)
    (hsymm : ∀ k i j, G k i j = G k j i)
    (hcompat : ∀ k i j, pderiv k (fun y => g y i j) x
      = ∑ l, (G l k i * g x l j + G l k j * g x i l)) :
    ∀ k i j, G k i j = christoffel g ginv x k i j := by
  -- `A k i j` is the connection with its upper index lowered by the metric.
  set A : Fin N → Fin N → Fin N → ℝ := fun k i j => ∑ l, G l i j * g x l k with hA
  -- Metric compatibility, rewritten in terms of `A`.
  have hlower : ∀ k i j, pderiv k (fun y => g y i j) x = A j k i + A i k j := by
    intro k i j
    rw [hcompat k i j, hA]
    simp only []
    rw [← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun l _ => ?_
    rw [hg x i l]
  -- `A` inherits symmetry in the last two slots.
  have hAsymm : ∀ k i j, A k i j = A k j i := by
    intro k i j
    rw [hA]
    exact Finset.sum_congr rfl fun l _ => by rw [hsymm l i j]
  -- The three cyclic permutations collapse to `2 * A`.
  have hkey : ∀ k i j,
      pderiv i (fun y => g y j k) x + pderiv j (fun y => g y i k) x
        - pderiv k (fun y => g y i j) x = 2 * A k i j := by
    intro k i j
    rw [hlower i j k, hlower j i k, hlower k i j,
      hAsymm k i j, hAsymm j i k, hAsymm i j k]
    ring
  intro k i j
  rw [christoffel]
  have : (∑ l, ginv x k l *
      (pderiv i (fun y => g y j l) x + pderiv j (fun y => g y i l) x
        - pderiv l (fun y => g y i j) x)) = 2 * G k i j := by
    have hstep : ∀ l : Fin N, ginv x k l *
        (pderiv i (fun y => g y j l) x + pderiv j (fun y => g y i l) x
          - pderiv l (fun y => g y i j) x) = ginv x k l * (2 * A l i j) := by
      intro l; rw [hkey l i j]
    rw [Finset.sum_congr rfl fun l _ => hstep l]
    rw [hA]
    simp only []
    -- swap the order of summation and use `ginv * g = 1`
    have : ∀ l : Fin N, ginv x k l * (2 * ∑ m, G m i j * g x m l)
        = 2 * ∑ m, G m i j * (ginv x k l * g x m l) := by
      intro l
      simp only [Finset.mul_sum]
      exact Finset.sum_congr rfl fun m _ => by ring
    rw [Finset.sum_congr rfl fun l _ => this l, ← Finset.mul_sum,
      Finset.sum_comm]
    congr 1
    have : ∀ m : Fin N, (∑ l, G m i j * (ginv x k l * g x m l))
        = G m i j * (if k = m then 1 else 0) := by
      intro m; rw [← Finset.mul_sum, hinv k m]
    rw [Finset.sum_congr rfl fun m _ => this m]
    simp
  rw [this]
  ring

/-! ## The Riemann tensor is the commutator of covariant derivatives

This is the lemma that removes the last transcription.  Up to here `riemann`
was a formula written down from the literature; the theorem below shows it is
forced by the covariant derivative, which is itself forced by `christoffel_unique`.

On coordinate vector fields the Lie bracket vanishes, so the defining identity
`R(X,Y)Z = ∇_X ∇_Y Z - ∇_Y ∇_X Z - ∇_{[X,Y]} Z` reduces to a plain commutator.
-/

/-- Differentiability of `F` along the `i`-th coordinate line through `x`. -/
def PDiffAt {N : ℕ} (i : Fin N) (F : (Fin N → ℝ) → ℝ) (x : Fin N → ℝ) : Prop :=
  DifferentiableAt ℝ (fun t => F (Function.update x i t)) (x i)

@[simp] lemma update_self_eq {N : ℕ} (x : Fin N → ℝ) (i : Fin N) :
    Function.update x i (x i) = x := Function.update_eq_self i x

lemma pderiv_add {N : ℕ} {i : Fin N} {A B : (Fin N → ℝ) → ℝ} {x : Fin N → ℝ}
    (hA : PDiffAt i A x) (hB : PDiffAt i B x) :
    pderiv i (fun y => A y + B y) x = pderiv i A x + pderiv i B x := by
  have h : HasDerivAt (fun t => A (Function.update x i t) + B (Function.update x i t))
      (pderiv i A x + pderiv i B x) (x i) := hA.hasDerivAt.add hB.hasDerivAt
  exact h.deriv

lemma pderiv_mul {N : ℕ} {i : Fin N} {A B : (Fin N → ℝ) → ℝ} {x : Fin N → ℝ}
    (hA : PDiffAt i A x) (hB : PDiffAt i B x) :
    pderiv i (fun y => A y * B y) x = pderiv i A x * B x + A x * pderiv i B x := by
  have h := hA.hasDerivAt.fun_mul hB.hasDerivAt
  have hd := h.deriv
  unfold pderiv
  simpa using hd

lemma pderiv_finsum {N : ℕ} {i : Fin N} {F : Fin N → (Fin N → ℝ) → ℝ} {x : Fin N → ℝ}
    (h : ∀ l, PDiffAt i (F l) x) :
    pderiv i (fun y => ∑ l, F l y) x = ∑ l, pderiv i (F l) x := by
  have hd : HasDerivAt (fun t => ∑ l, F l (Function.update x i t))
      (∑ l, pderiv i (F l) x) (x i) :=
    HasDerivAt.fun_sum (fun l _ => (h l).hasDerivAt)
  exact hd.deriv

/-- Product of coordinate-differentiable functions.  Stated explicitly because
`PDiffAt` unfolds to `DifferentiableAt`, so dot notation would resolve to the
pointwise function-algebra lemma instead. -/
lemma PDiffAt.mul {N : ℕ} {i : Fin N} {A B : (Fin N → ℝ) → ℝ} {x : Fin N → ℝ}
    (hA : PDiffAt i A x) (hB : PDiffAt i B x) : PDiffAt i (fun y => A y * B y) x :=
  (hA.hasDerivAt.fun_mul hB.hasDerivAt).differentiableAt

/-- A finite sum of products of coordinate-differentiable functions is
coordinate-differentiable. -/
lemma PDiffAt.finsum_mul {N : ℕ} {i : Fin N} {A B : Fin N → (Fin N → ℝ) → ℝ}
    {x : Fin N → ℝ} (hA : ∀ l, PDiffAt i (A l) x) (hB : ∀ l, PDiffAt i (B l) x) :
    PDiffAt i (fun y => ∑ l, A l y * B l y) x := by
  have hd : HasDerivAt (fun t => ∑ l, A l (Function.update x i t) * B l (Function.update x i t))
      (∑ l, (pderiv i (A l) x * B l (Function.update x i (x i))
        + A l (Function.update x i (x i)) * pderiv i (B l) x)) (x i) :=
    HasDerivAt.fun_sum (fun l _ => (hA l).hasDerivAt.fun_mul (hB l).hasDerivAt)
  exact hd.differentiableAt

/-- Covariant derivative of a vector field along the `i`-th coordinate. -/
noncomputable def covD {N : ℕ} (g ginv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ)
    (i : Fin N) (V : (Fin N → ℝ) → Fin N → ℝ) : (Fin N → ℝ) → Fin N → ℝ :=
  fun x k => pderiv i (fun y => V y k) x + ∑ l, christoffel g ginv x k i l * V x l

section Commutator

variable {N : ℕ} {g ginv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
  {V : (Fin N → ℝ) → Fin N → ℝ} {x : Fin N → ℝ}

/-- Expansion of the iterated covariant derivative. -/
lemma covD_covD_expand
    (hV1 : ∀ (k i : Fin N) (y : Fin N → ℝ), PDiffAt i (fun z => V z k) y)
    (hV2 : ∀ (k i j : Fin N) (y : Fin N → ℝ),
      PDiffAt i (fun z => pderiv j (fun w => V w k) z) y)
    (hG1 : ∀ (k i j m : Fin N) (y : Fin N → ℝ),
      PDiffAt m (fun z => christoffel g ginv z k i j) y)
    (μ ν ρ : Fin N) :
    covD g ginv μ (covD g ginv ν V) x ρ
      = pderiv μ (fun y => pderiv ν (fun z => V z ρ) y) x
        + (∑ m, pderiv μ (fun y => christoffel g ginv y ρ ν m) x * V x m
            + ∑ m, christoffel g ginv x ρ ν m * pderiv μ (fun y => V y m) x)
        + (∑ l, christoffel g ginv x ρ μ l * pderiv ν (fun y => V y l) x
            + ∑ l, christoffel g ginv x ρ μ l * ∑ m, christoffel g ginv x l ν m * V x m) := by
  show pderiv μ (fun y => covD g ginv ν V y ρ) x
      + ∑ l, christoffel g ginv x ρ μ l * covD g ginv ν V x l = _
  have hsplit : pderiv μ (fun y => covD g ginv ν V y ρ) x
      = pderiv μ (fun y => pderiv ν (fun z => V z ρ) y) x
        + pderiv μ (fun y => ∑ m, christoffel g ginv y ρ ν m * V y m) x := by
    exact pderiv_add (hV2 ρ μ ν x)
      (PDiffAt.finsum_mul (fun m => hG1 ρ ν m μ x) (fun m => hV1 m μ x))
  rw [hsplit, pderiv_finsum (fun m => PDiffAt.mul (hG1 ρ ν m μ x) (hV1 m μ x))]
  rw [Finset.sum_congr rfl fun m _ => pderiv_mul (hG1 ρ ν m μ x) (hV1 m μ x)]
  rw [Finset.sum_add_distrib]
  unfold covD
  rw [Finset.sum_congr rfl fun l _ =>
    mul_add (christoffel g ginv x ρ μ l) (pderiv ν (fun y => V y l) x)
      (∑ m, christoffel g ginv x l ν m * V x m)]
  rw [Finset.sum_add_distrib]

/-- **The Riemann tensor is the commutator.**  With this, `riemann` is no longer
a formula taken on faith: it is determined by the connection, which is itself
determined by `christoffel_unique`. -/
theorem riemann_eq_commutator
    (hV1 : ∀ (k i : Fin N) (y : Fin N → ℝ), PDiffAt i (fun z => V z k) y)
    (hV2 : ∀ (k i j : Fin N) (y : Fin N → ℝ),
      PDiffAt i (fun z => pderiv j (fun w => V w k) z) y)
    (hG1 : ∀ (k i j m : Fin N) (y : Fin N → ℝ),
      PDiffAt m (fun z => christoffel g ginv z k i j) y)
    (hmix : ∀ (k : Fin N) (i j : Fin N),
      pderiv i (fun z => pderiv j (fun w => V w k) z) x
        = pderiv j (fun z => pderiv i (fun w => V w k) z) x)
    (μ ν ρ : Fin N) :
    covD g ginv μ (covD g ginv ν V) x ρ - covD g ginv ν (covD g ginv μ V) x ρ
      = ∑ σ, riemann g ginv x ρ σ μ ν * V x σ := by
  rw [covD_covD_expand hV1 hV2 hG1 μ ν ρ, covD_covD_expand hV1 hV2 hG1 ν μ ρ,
    hmix ρ ν μ]
  have expand : ∑ σ, riemann g ginv x ρ σ μ ν * V x σ
      = (∑ m, pderiv μ (fun y => christoffel g ginv y ρ ν m) x * V x m
          - ∑ m, pderiv ν (fun y => christoffel g ginv y ρ μ m) x * V x m)
        + (∑ l, christoffel g ginv x ρ μ l * ∑ m, christoffel g ginv x l ν m * V x m
            - ∑ l, christoffel g ginv x ρ ν l * ∑ m, christoffel g ginv x l μ m * V x m) := by
    have hswap : ∀ a b : Fin N,
        ∑ l, christoffel g ginv x ρ a l * ∑ m, christoffel g ginv x l b m * V x m
          = ∑ σ, (∑ l, christoffel g ginv x ρ a l * christoffel g ginv x l b σ) * V x σ := by
      intro a b
      have h1 : ∀ l : Fin N,
          christoffel g ginv x ρ a l * ∑ m, christoffel g ginv x l b m * V x m
            = ∑ m, christoffel g ginv x ρ a l * christoffel g ginv x l b m * V x m := by
        intro l
        rw [Finset.mul_sum]
        exact Finset.sum_congr rfl fun m _ => by ring
      rw [Finset.sum_congr rfl fun l _ => h1 l, Finset.sum_comm]
      refine Finset.sum_congr rfl fun σ _ => ?_
      rw [Finset.sum_mul]
    rw [hswap μ ν, hswap ν μ]
    rw [← Finset.sum_sub_distrib, ← Finset.sum_sub_distrib, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun σ _ => ?_
    unfold riemann
    rw [Finset.sum_sub_distrib]
    ring
  rw [expand]
  ring

end Commutator

end BryantVerification
