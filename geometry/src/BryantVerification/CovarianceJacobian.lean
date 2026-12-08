import BryantVerification.CovarianceChristoffel

/-!
# Towards covariance of the curvature: the Jacobian cancellation

`christoffel_pullback` transports covariance as far as the connection.  Carrying
it on to the Riemann tensor and the Ricci contraction turns on a single
cancellation, and this module proves it.

`J · J⁻¹ = 1` is constant, so differentiating it converts a derivative of `J⁻¹`
into one of `J` (`pderiv_jacobian_inverse`).  Consequently, when the transformed
connection is paired against a pulled-back vector, its inhomogeneous `∂J` part
becomes exactly `-∂J⁻¹` (`pullbackChristoffel_contract`) — which is what cancels
the term produced by differentiating the pulled-back object.  In the curvature
the same cancellation appears between the derivative of the candidate and its
quadratic term, via
`∑_{c,l} (J⁻¹)^ρ_c J^c_l ∂_μ (J⁻¹)^l_d = ∂_μ (J⁻¹)^ρ_d`.

From that cancellation, `pullbackChristoffel_deriv_add_quad` shows the whole
`∂Γ̃ + Γ̃Γ̃` combination carries `J⁻¹` as an overall factor, and
`pullbackChristoffel_curvature_factored` antisymmetrises it:

```text
∂_μ Γ̃^ρ_νσ - ∂_ν Γ̃^ρ_μσ + ∑_l (Γ̃^ρ_μl Γ̃^l_νσ - Γ̃^ρ_νl Γ̃^l_μσ)
  = ∑_c (J⁻¹)^ρ_c ( B^c_μν - B^c_νμ ).
```

So the curvature of the transformed connection already has the shape a tensor
must have.

## Scope

Covariance of `riemann` and of `ricci` is *not* proved here.  What is left is to
identify the bracket above with `riemann` contracted against three Jacobians:

```text
B^c_μν - B^c_νμ = ∑_{e,a,b} R[g]^c_{bea} J^e_μ J^a_ν J^b_σ.
```

On paper that closes — expanding `B` by Leibniz and the chain rule, the `Γ·∂J`
terms cancel pairwise and the second derivatives of `ψ` cancel by Clairaut — but
formalising it needs another round of index reindexing on the pattern of
`CovarianceMatching`, and that has not been done.
-/

namespace BryantVerification

open Finset

section Contract

variable {N : ℕ} {g ginv J Jinv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
  {ψ : (Fin N → ℝ) → (Fin N → ℝ)} {x : Fin N → ℝ}

/-- Differentiating `∑_l J^c_l (J⁻¹)^l_d = δ^c_d`. -/
theorem pderiv_jacobian_inverse
    (hJKall : ∀ y a b, ∑ c, J y a c * Jinv y c b = if a = b then 1 else 0)
    (hJd : ∀ m a c, PDiffAt m (fun y => J y a c) x)
    (hKd : ∀ m a c, PDiffAt m (fun y => Jinv y a c) x)
    (m c d : Fin N) :
    (∑ l, pderiv m (fun y => J y c l) x * Jinv x l d)
      = -∑ l, J x c l * pderiv m (fun y => Jinv y l d) x := by
  have hconst : pderiv m (fun y => ∑ l, J y c l * Jinv y l d) x = 0 := by
    have hfun : (fun y => ∑ l, J y c l * Jinv y l d)
        = fun _ : Fin N → ℝ => (if c = d then (1 : ℝ) else 0) := by
      funext y; exact hJKall y c d
    rw [hfun]; unfold pderiv; simp
  rw [pderiv_finsum (fun l => PDiffAt.mul (hJd m c l) (hKd m l d))] at hconst
  have hterm : ∀ l : Fin N,
      pderiv m (fun y => J y c l * Jinv y l d) x
        = pderiv m (fun y => J y c l) x * Jinv x l d
          + J x c l * pderiv m (fun y => Jinv y l d) x :=
    fun l => pderiv_mul (hJd m c l) (hKd m l d)
  rw [Finset.sum_congr rfl fun l _ => hterm l, Finset.sum_add_distrib] at hconst
  linarith [hconst]

/-- The quadratic part of the transformed connection, contracted against the
inverse Jacobian, loses one index. -/
private lemma contract_quadratic
    (hJK : ∀ a b, ∑ c, J x a c * Jinv x c b = if a = b then 1 else 0)
    (μ : Fin N) (c d : Fin N) :
    (∑ l, (∑ a, ∑ b, christoffel g ginv (ψ x) c a b * J x a μ * J x b l)
            * Jinv x l d)
      = ∑ a, christoffel g ginv (ψ x) c a d * J x a μ := by
  have hstep : ∀ l : Fin N,
      (∑ a, ∑ b, christoffel g ginv (ψ x) c a b * J x a μ * J x b l) * Jinv x l d
        = ∑ a, ∑ b, christoffel g ginv (ψ x) c a b * J x a μ
            * (J x b l * Jinv x l d) := by
    intro l
    rw [Finset.sum_mul]
    refine Finset.sum_congr rfl fun a _ => ?_
    rw [Finset.sum_mul]
    refine Finset.sum_congr rfl fun b _ => by ring
  rw [Finset.sum_congr rfl fun l _ => hstep l]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun a _ => ?_
  rw [Finset.sum_comm]
  have hinner : ∀ b : Fin N,
      (∑ l, christoffel g ginv (ψ x) c a b * J x a μ * (J x b l * Jinv x l d))
        = christoffel g ginv (ψ x) c a b * J x a μ * (if b = d then 1 else 0) := by
    intro b
    rw [← Finset.mul_sum, hJK b d]
  rw [Finset.sum_congr rfl fun b _ => hinner b]
  simp

/-- **Pairing the transformed connection with a pulled-back vector.**

The `∂J` part of the candidate becomes `-∂J⁻¹`. -/
theorem pullbackChristoffel_contract
    (hJKall : ∀ y a b, ∑ c, J y a c * Jinv y c b = if a = b then 1 else 0)
    (hKJ : ∀ a b, ∑ c, Jinv x a c * J x c b = if a = b then 1 else 0)
    (hJd : ∀ m a c, PDiffAt m (fun y => J y a c) x)
    (hKd : ∀ m a c, PDiffAt m (fun y => Jinv y a c) x)
    (U : Fin N → ℝ) (μ ρ : Fin N) :
    (∑ l, pullbackChristoffel g ginv J Jinv ψ x ρ μ l * ∑ d, Jinv x l d * U d)
      = (∑ c, ∑ d, Jinv x ρ c * U d
            * ∑ a, christoffel g ginv (ψ x) c a d * J x a μ)
        - ∑ d, U d * pderiv μ (fun y => Jinv y ρ d) x := by
  -- expand the product of the two sums into a triple sum, ordered (l, c, d)
  have hexp : ∀ l : Fin N,
      pullbackChristoffel g ginv J Jinv ψ x ρ μ l * (∑ d, Jinv x l d * U d)
        = ∑ c, ∑ d, Jinv x ρ c * U d
            * (((∑ a, ∑ b, christoffel g ginv (ψ x) c a b * J x a μ * J x b l)
                 + pderiv μ (fun y => J y c l) x) * Jinv x l d) := by
    intro l
    unfold pullbackChristoffel
    rw [Finset.sum_mul]
    refine Finset.sum_congr rfl fun c _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun d _ => by ring
  rw [Finset.sum_congr rfl fun l _ => hexp l]
  -- the inner sum over `l`, evaluated once
  have hmid : ∀ c d : Fin N,
      (∑ l, ((∑ a, ∑ b, christoffel g ginv (ψ x) c a b * J x a μ * J x b l)
              + pderiv μ (fun y => J y c l) x) * Jinv x l d)
        = (∑ a, christoffel g ginv (ψ x) c a d * J x a μ)
          - ∑ l, J x c l * pderiv μ (fun y => Jinv y l d) x := by
    intro c d
    have hsplit : ∀ l : Fin N,
        ((∑ a, ∑ b, christoffel g ginv (ψ x) c a b * J x a μ * J x b l)
            + pderiv μ (fun y => J y c l) x) * Jinv x l d
          = (∑ a, ∑ b, christoffel g ginv (ψ x) c a b * J x a μ * J x b l)
              * Jinv x l d
            + pderiv μ (fun y => J y c l) x * Jinv x l d := fun l => by ring
    rw [Finset.sum_congr rfl fun l _ => hsplit l, Finset.sum_add_distrib,
      contract_quadratic (hJKall x) μ c d,
      pderiv_jacobian_inverse hJKall hJd hKd μ c d]
    ring
  -- move the `l` sum inside and evaluate it
  rw [Finset.sum_comm]
  have hpull : ∀ c : Fin N,
      (∑ l, ∑ d, Jinv x ρ c * U d
          * (((∑ a, ∑ b, christoffel g ginv (ψ x) c a b * J x a μ * J x b l)
               + pderiv μ (fun y => J y c l) x) * Jinv x l d))
        = ∑ d, Jinv x ρ c * U d
            * ((∑ a, christoffel g ginv (ψ x) c a d * J x a μ)
               - ∑ l, J x c l * pderiv μ (fun y => Jinv y l d) x) := by
    intro c
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun d _ => ?_
    rw [← Finset.mul_sum, hmid c d]
  rw [Finset.sum_congr rfl fun c _ => hpull c]
  -- split off the inhomogeneous part
  have hsep : ∀ c : Fin N,
      (∑ d, Jinv x ρ c * U d
          * ((∑ a, christoffel g ginv (ψ x) c a d * J x a μ)
             - ∑ l, J x c l * pderiv μ (fun y => Jinv y l d) x))
        = (∑ d, Jinv x ρ c * U d * ∑ a, christoffel g ginv (ψ x) c a d * J x a μ)
          - ∑ d, ∑ l, U d * (Jinv x ρ c * J x c l)
              * pderiv μ (fun y => Jinv y l d) x := by
    intro c
    have hd : ∀ d : Fin N,
        Jinv x ρ c * U d
            * ((∑ a, christoffel g ginv (ψ x) c a d * J x a μ)
               - ∑ l, J x c l * pderiv μ (fun y => Jinv y l d) x)
          = Jinv x ρ c * U d * (∑ a, christoffel g ginv (ψ x) c a d * J x a μ)
            - ∑ l, U d * (Jinv x ρ c * J x c l)
                * pderiv μ (fun y => Jinv y l d) x := by
      intro d
      rw [mul_sub]
      congr 1
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun l _ => by ring
    rw [Finset.sum_congr rfl fun d _ => hd d, Finset.sum_sub_distrib]
  rw [Finset.sum_congr rfl fun c _ => hsep c, Finset.sum_sub_distrib]
  congr 1
  -- the inhomogeneous part collapses against `J⁻¹ J = 1`
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun d _ => ?_
  rw [Finset.sum_comm]
  have hl : ∀ l : Fin N,
      (∑ c, U d * (Jinv x ρ c * J x c l) * pderiv μ (fun y => Jinv y l d) x)
        = (if ρ = l then (1 : ℝ) else 0)
            * (U d * pderiv μ (fun y => Jinv y l d) x) := by
    intro l
    have hfac : ∀ c : Fin N,
        U d * (Jinv x ρ c * J x c l) * pderiv μ (fun y => Jinv y l d) x
          = (Jinv x ρ c * J x c l)
              * (U d * pderiv μ (fun y => Jinv y l d) x) := fun c => by ring
    rw [Finset.sum_congr rfl fun c _ => hfac c, ← Finset.sum_mul, hKJ ρ l]
  rw [Finset.sum_congr rfl fun l _ => hl l]
  simp

end Contract

section Key

variable {N : ℕ} {g ginv J Jinv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
  {ψ : (Fin N → ℝ) → (Fin N → ℝ)} {x : Fin N → ℝ}

/-- The candidate connection before the inverse Jacobian is applied. -/
noncomputable def pbRaw (g ginv J : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ)
    (ψ : (Fin N → ℝ) → (Fin N → ℝ)) (y : Fin N → ℝ) (c i j : Fin N) : ℝ :=
  (∑ a, ∑ b, christoffel g ginv (ψ y) c a b * J y a i * J y b j)
    + pderiv i (fun z => J z c j) y

lemma pullbackChristoffel_eq_raw (y : Fin N → ℝ) (k i j : Fin N) :
    pullbackChristoffel g ginv J Jinv ψ y k i j
      = ∑ c, Jinv y k c * pbRaw g ginv J ψ y c i j := rfl

/-- **The inhomogeneous parts of the curvature cancel.**

Differentiating the transformed connection produces a `∂J⁻¹` term; the quadratic
term produces exactly its negative, by `pullbackChristoffel_contract`.  What
survives has the inverse Jacobian as an overall factor — the shape a tensor must
have. -/
theorem pullbackChristoffel_deriv_add_quad
    (hJKall : ∀ y a b, ∑ c, J y a c * Jinv y c b = if a = b then 1 else 0)
    (hKJ : ∀ a b, ∑ c, Jinv x a c * J x c b = if a = b then 1 else 0)
    (hJd : ∀ m a c, PDiffAt m (fun y => J y a c) x)
    (hKd : ∀ m a c, PDiffAt m (fun y => Jinv y a c) x)
    (hRawd : ∀ m c i j, PDiffAt m (fun y => pbRaw g ginv J ψ y c i j) x)
    (μ ν σ ρ : Fin N) :
    pderiv μ (fun y => pullbackChristoffel g ginv J Jinv ψ y ρ ν σ) x
        + ∑ l, pullbackChristoffel g ginv J Jinv ψ x ρ μ l
               * pullbackChristoffel g ginv J Jinv ψ x l ν σ
      = ∑ c, Jinv x ρ c
          * (pderiv μ (fun y => pbRaw g ginv J ψ y c ν σ) x
             + ∑ d, pbRaw g ginv J ψ x d ν σ
                 * ∑ a, christoffel g ginv (ψ x) c a d * J x a μ) := by
  -- Leibniz on the derivative of the candidate
  have hL1 : pderiv μ (fun y => pullbackChristoffel g ginv J Jinv ψ y ρ ν σ) x
      = (∑ c, pderiv μ (fun y => Jinv y ρ c) x * pbRaw g ginv J ψ x c ν σ)
        + ∑ c, Jinv x ρ c * pderiv μ (fun y => pbRaw g ginv J ψ y c ν σ) x := by
    have hfun : (fun y => pullbackChristoffel g ginv J Jinv ψ y ρ ν σ)
        = fun y => ∑ c, Jinv y ρ c * pbRaw g ginv J ψ y c ν σ := rfl
    rw [hfun, pderiv_finsum (fun c => PDiffAt.mul (hKd μ ρ c) (hRawd μ c ν σ)),
      Finset.sum_congr rfl fun c _ => pderiv_mul (hKd μ ρ c) (hRawd μ c ν σ),
      Finset.sum_add_distrib]
  -- the quadratic term, via the contraction lemma
  have hswap : (∑ l, pullbackChristoffel g ginv J Jinv ψ x ρ μ l
                 * pullbackChristoffel g ginv J Jinv ψ x l ν σ)
      = ∑ l, pullbackChristoffel g ginv J Jinv ψ x ρ μ l
             * ∑ d, Jinv x l d * pbRaw g ginv J ψ x d ν σ := rfl
  rw [hL1, hswap,
    pullbackChristoffel_contract hJKall hKJ hJd hKd
      (fun d => pbRaw g ginv J ψ x d ν σ) μ ρ]
  -- expand the right-hand side and cancel the two `∂J⁻¹` sums
  have hR : (∑ c, Jinv x ρ c
        * (pderiv μ (fun y => pbRaw g ginv J ψ y c ν σ) x
           + ∑ d, pbRaw g ginv J ψ x d ν σ
               * ∑ a, christoffel g ginv (ψ x) c a d * J x a μ))
      = (∑ c, Jinv x ρ c * pderiv μ (fun y => pbRaw g ginv J ψ y c ν σ) x)
        + ∑ c, ∑ d, Jinv x ρ c * pbRaw g ginv J ψ x d ν σ
            * ∑ a, christoffel g ginv (ψ x) c a d * J x a μ := by
    rw [← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun c _ => ?_
    rw [mul_add]
    congr 1
    rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun d _ => by ring
  rw [hR]
  have hcancel : (∑ c, pderiv μ (fun y => Jinv y ρ c) x * pbRaw g ginv J ψ x c ν σ)
      = ∑ d, pbRaw g ginv J ψ x d ν σ * pderiv μ (fun y => Jinv y ρ d) x :=
    Finset.sum_congr rfl fun c _ => by ring
  rw [hcancel]
  ring

/-- **The curvature of the candidate connection factors through `J⁻¹`.**

Antisymmetrising the previous lemma in `μ` and `ν`: what is left of the
curvature expression has the inverse Jacobian as an overall factor, so it is
already of tensor shape.  Identifying the bracket with `riemann` contracted
against three Jacobians is the remaining step. -/
theorem pullbackChristoffel_curvature_factored
    (hJKall : ∀ y a b, ∑ c, J y a c * Jinv y c b = if a = b then 1 else 0)
    (hKJ : ∀ a b, ∑ c, Jinv x a c * J x c b = if a = b then 1 else 0)
    (hJd : ∀ m a c, PDiffAt m (fun y => J y a c) x)
    (hKd : ∀ m a c, PDiffAt m (fun y => Jinv y a c) x)
    (hRawd : ∀ m c i j, PDiffAt m (fun y => pbRaw g ginv J ψ y c i j) x)
    (ρ σ μ ν : Fin N) :
    (pderiv μ (fun y => pullbackChristoffel g ginv J Jinv ψ y ρ ν σ) x
       - pderiv ν (fun y => pullbackChristoffel g ginv J Jinv ψ y ρ μ σ) x
       + ∑ l, (pullbackChristoffel g ginv J Jinv ψ x ρ μ l
                 * pullbackChristoffel g ginv J Jinv ψ x l ν σ
               - pullbackChristoffel g ginv J Jinv ψ x ρ ν l
                 * pullbackChristoffel g ginv J Jinv ψ x l μ σ))
      = ∑ c, Jinv x ρ c
          * ((pderiv μ (fun y => pbRaw g ginv J ψ y c ν σ) x
              + ∑ d, pbRaw g ginv J ψ x d ν σ
                  * ∑ a, christoffel g ginv (ψ x) c a d * J x a μ)
             - (pderiv ν (fun y => pbRaw g ginv J ψ y c μ σ) x
                + ∑ d, pbRaw g ginv J ψ x d μ σ
                    * ∑ a, christoffel g ginv (ψ x) c a d * J x a ν)) := by
  have h1 := pullbackChristoffel_deriv_add_quad hJKall hKJ hJd hKd hRawd μ ν σ ρ
  have h2 := pullbackChristoffel_deriv_add_quad hJKall hKJ hJd hKd hRawd ν μ σ ρ
  have hrearrange :
      (pderiv μ (fun y => pullbackChristoffel g ginv J Jinv ψ y ρ ν σ) x
         - pderiv ν (fun y => pullbackChristoffel g ginv J Jinv ψ y ρ μ σ) x
         + ∑ l, (pullbackChristoffel g ginv J Jinv ψ x ρ μ l
                   * pullbackChristoffel g ginv J Jinv ψ x l ν σ
                 - pullbackChristoffel g ginv J Jinv ψ x ρ ν l
                   * pullbackChristoffel g ginv J Jinv ψ x l μ σ))
        = (pderiv μ (fun y => pullbackChristoffel g ginv J Jinv ψ y ρ ν σ) x
            + ∑ l, pullbackChristoffel g ginv J Jinv ψ x ρ μ l
                     * pullbackChristoffel g ginv J Jinv ψ x l ν σ)
          - (pderiv ν (fun y => pullbackChristoffel g ginv J Jinv ψ y ρ μ σ) x
            + ∑ l, pullbackChristoffel g ginv J Jinv ψ x ρ ν l
                     * pullbackChristoffel g ginv J Jinv ψ x l μ σ) := by
    rw [Finset.sum_sub_distrib]; ring
  rw [hrearrange, h1, h2, ← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun c _ => ?_
  ring

end Key

end BryantVerification
