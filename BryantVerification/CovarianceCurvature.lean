import BryantVerification.CovarianceJacobian

/-!
# Covariance of the curvature and of the Ricci contraction

The last step.  `CovarianceJacobian` showed the curvature of the transformed
connection carries `J⁻¹` as an overall factor; what remained was to identify the
surviving bracket with `riemann` contracted against three Jacobians.  That is
`pbRaw_antisym_eq_riemann` here, and from it:

```text
R[Γ̃]^ρ_σμν = ∑_c (J⁻¹)^ρ_c ∑_{e,a,b} R[g]^c_bea J^e_μ J^a_ν J^b_σ
Ric[Γ̃]_σν  = ∑_{a,b} Ric[g]_ba J^a_ν J^b_σ
```

Every inhomogeneous term cancels: `Γ·∂J` pairwise, the mixed second derivatives
of `ψ` by Clairaut.  What is left are the two halves of `riemann`, matched by
reindexing the three- and four-fold sums.

The Ricci statement is the Riemann one contracted: summing `ρ` against `μ`
collapses a Jacobian against its inverse and leaves `Ric[g]` against the two
remaining Jacobians.
-/

namespace BryantVerification

open Finset

variable {N : ℕ}

/-! ## Reindexings -/

lemma sum3_rot (T : Fin N → Fin N → Fin N → ℝ) :
    (∑ a, ∑ b, ∑ e, T a b e) = ∑ w, ∑ x, ∑ y, T x y w := by
  have h1 : (∑ a, ∑ b, ∑ e, T a b e) = ∑ a, ∑ e, ∑ b, T a b e :=
    Finset.sum_congr rfl fun a _ => Finset.sum_comm
  have h2 : (∑ a, ∑ e, ∑ b, T a b e) = ∑ e, ∑ a, ∑ b, T a b e := Finset.sum_comm
  rw [h1, h2]

lemma sum3_swap23 (T : Fin N → Fin N → Fin N → ℝ) :
    (∑ a, ∑ b, ∑ e, T a b e) = ∑ w, ∑ x, ∑ y, T w y x :=
  Finset.sum_congr rfl fun _a _ => Finset.sum_comm

lemma sum3_swap12 (T : Fin N → Fin N → Fin N → ℝ) :
    (∑ a, ∑ b, ∑ e, T a b e) = ∑ w, ∑ x, ∑ y, T x w y := Finset.sum_comm

lemma sum4_perm3 (T : Fin N → Fin N → Fin N → Fin N → ℝ) :
    (∑ a, ∑ b, ∑ c, ∑ e, T a b c e) = ∑ w, ∑ x, ∑ y, ∑ z, T z x y w := by
  have h1 : (∑ a, ∑ b, ∑ c, ∑ e, T a b c e) = ∑ a, ∑ b, ∑ e, ∑ c, T a b c e :=
    Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun b _ => Finset.sum_comm
  have h2 : (∑ a, ∑ b, ∑ e, ∑ c, T a b c e) = ∑ a, ∑ e, ∑ b, ∑ c, T a b c e :=
    Finset.sum_congr rfl fun a _ => Finset.sum_comm
  have h3 : (∑ a, ∑ e, ∑ b, ∑ c, T a b c e) = ∑ e, ∑ a, ∑ b, ∑ c, T a b c e :=
    Finset.sum_comm
  have h4 : (∑ e, ∑ a, ∑ b, ∑ c, T a b c e) = ∑ e, ∑ b, ∑ a, ∑ c, T a b c e :=
    Finset.sum_congr rfl fun e _ => Finset.sum_comm
  have h5 : (∑ e, ∑ b, ∑ a, ∑ c, T a b c e) = ∑ e, ∑ b, ∑ c, ∑ a, T a b c e :=
    Finset.sum_congr rfl fun e _ => Finset.sum_congr rfl fun b _ => Finset.sum_comm
  rw [h1, h2, h3, h4, h5]

lemma sum4_perm4 (T : Fin N → Fin N → Fin N → Fin N → ℝ) :
    (∑ a, ∑ b, ∑ c, ∑ e, T a b c e) = ∑ w, ∑ x, ∑ y, ∑ z, T z w y x := by
  rw [sum4_perm3 T]
  exact Finset.sum_comm

section Body

variable {g ginv J : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
  {ψ : (Fin N → ℝ) → (Fin N → ℝ)} {x : Fin N → ℝ} {V : Fin N → Fin N → ℝ}
  {GamD : Fin N → Fin N → Fin N → ((Fin N → ℝ) →L[ℝ] ℝ)}

/-! ## Splitting the Riemann tensor over the contraction -/

lemma riemann_contract_split (c μ ν σ : Fin N) :
    (∑ e, ∑ a, ∑ b,
        riemann g ginv (ψ x) c b e a * J x e μ * J x a ν * J x b σ)
      = ((∑ e, ∑ a, ∑ b,
            pderiv e (fun z => christoffel g ginv z c a b) (ψ x)
              * J x e μ * J x a ν * J x b σ)
         - ∑ e, ∑ a, ∑ b,
            pderiv a (fun z => christoffel g ginv z c e b) (ψ x)
              * J x e μ * J x a ν * J x b σ)
        + ((∑ e, ∑ a, ∑ b,
              (∑ l, christoffel g ginv (ψ x) c e l * christoffel g ginv (ψ x) l a b)
                * J x e μ * J x a ν * J x b σ)
           - ∑ e, ∑ a, ∑ b,
              (∑ l, christoffel g ginv (ψ x) c a l * christoffel g ginv (ψ x) l e b)
                * J x e μ * J x a ν * J x b σ) := by
  have hterm : ∀ e a b : Fin N,
      riemann g ginv (ψ x) c b e a * J x e μ * J x a ν * J x b σ
        = (pderiv e (fun z => christoffel g ginv z c a b) (ψ x)
              * J x e μ * J x a ν * J x b σ
           - pderiv a (fun z => christoffel g ginv z c e b) (ψ x)
              * J x e μ * J x a ν * J x b σ)
          + ((∑ l, christoffel g ginv (ψ x) c e l * christoffel g ginv (ψ x) l a b)
                * J x e μ * J x a ν * J x b σ
             - (∑ l, christoffel g ginv (ψ x) c a l * christoffel g ginv (ψ x) l e b)
                * J x e μ * J x a ν * J x b σ) := by
    intro e a b
    unfold riemann
    rw [Finset.sum_sub_distrib]
    ring
  rw [Finset.sum_congr rfl fun e _ => Finset.sum_congr rfl fun a _ =>
    Finset.sum_congr rfl fun b _ => hterm e a b]
  rw [Finset.sum_congr rfl fun e _ => Finset.sum_congr rfl fun a _ =>
    Finset.sum_add_distrib]
  rw [Finset.sum_congr rfl fun e _ => Finset.sum_add_distrib, Finset.sum_add_distrib]
  congr 1 <;> simp only [Finset.sum_sub_distrib]

/-! ## Leibniz and the chain rule on the raw candidate -/

theorem pderiv_pbRaw
    (hGamF : ∀ c a b, HasFDerivAt (fun z => christoffel g ginv z c a b) (GamD c a b) (ψ x))
    (hpsi : ∀ m, HasDerivAt (fun t => ψ (Function.update x m t)) (V m) (x m))
    (hJv : ∀ m e, J x e m = V m e)
    (hGamd : ∀ m c a b, PDiffAt m (fun y => christoffel g ginv (ψ y) c a b) x)
    (hJd : ∀ m a c, PDiffAt m (fun y => J y a c) x)
    (hJ2d : ∀ m c n s, PDiffAt m (fun y => pderiv n (fun z => J z c s) y) x)
    (μ c ν σ : Fin N) :
    pderiv μ (fun y => pbRaw g ginv J ψ y c ν σ) x
      = ((∑ a, ∑ b,
            (∑ e, pderiv e (fun z => christoffel g ginv z c a b) (ψ x) * J x e μ)
              * J x a ν * J x b σ)
         + (∑ a, ∑ b, christoffel g ginv (ψ x) c a b
              * pderiv μ (fun y => J y a ν) x * J x b σ)
         + (∑ a, ∑ b, christoffel g ginv (ψ x) c a b * J x a ν
              * pderiv μ (fun y => J y b σ) x))
        + pderiv μ (fun y => pderiv ν (fun z => J z c σ) y) x := by
  have hprod : ∀ a b : Fin N,
      PDiffAt μ (fun y => christoffel g ginv (ψ y) c a b * J y a ν * J y b σ) x :=
    fun a b => PDiffAt.mul (PDiffAt.mul (hGamd μ c a b) (hJd μ a ν)) (hJd μ b σ)
  have hsum : PDiffAt μ
      (fun y => ∑ a, ∑ b, christoffel g ginv (ψ y) c a b * J y a ν * J y b σ) x :=
    PDiffAt.finsum (fun a => PDiffAt.finsum (fun b => hprod a b))
  have hfun : (fun y => pbRaw g ginv J ψ y c ν σ)
      = fun y => (∑ a, ∑ b, christoffel g ginv (ψ y) c a b * J y a ν * J y b σ)
                   + pderiv ν (fun z => J z c σ) y := rfl
  rw [hfun, pderiv_add hsum (hJ2d μ c ν σ)]
  congr 1
  rw [pderiv_finsum (fun a => PDiffAt.finsum (fun b => hprod a b))]
  rw [Finset.sum_congr rfl fun a _ => pderiv_finsum (fun b => hprod a b)]
  have hterm : ∀ a b : Fin N,
      pderiv μ (fun y => christoffel g ginv (ψ y) c a b * J y a ν * J y b σ) x
        = (∑ e, pderiv e (fun z => christoffel g ginv z c a b) (ψ x) * J x e μ)
            * J x a ν * J x b σ
          + christoffel g ginv (ψ x) c a b
              * pderiv μ (fun y => J y a ν) x * J x b σ
          + christoffel g ginv (ψ x) c a b * J x a ν
              * pderiv μ (fun y => J y b σ) x := by
    intro a b
    have hchain : pderiv μ (fun y => christoffel g ginv (ψ y) c a b) x
        = ∑ e, pderiv e (fun z => christoffel g ginv z c a b) (ψ x) * J x e μ := by
      rw [pderiv_comp μ (hGamF c a b) (hpsi μ)]
      refine Finset.sum_congr rfl fun e _ => ?_
      rw [hJv μ e]
    rw [pderiv_mul3 (hGamd μ c a b) (hJd μ a ν) (hJd μ b σ), hchain]
  rw [Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun b _ => hterm a b]
  have hsplit : ∀ a : Fin N,
      (∑ b, ((∑ e, pderiv e (fun z => christoffel g ginv z c a b) (ψ x) * J x e μ)
                * J x a ν * J x b σ
              + christoffel g ginv (ψ x) c a b
                  * pderiv μ (fun y => J y a ν) x * J x b σ
              + christoffel g ginv (ψ x) c a b * J x a ν
                  * pderiv μ (fun y => J y b σ) x))
        = (∑ b, (∑ e, pderiv e (fun z => christoffel g ginv z c a b) (ψ x) * J x e μ)
              * J x a ν * J x b σ)
          + (∑ b, christoffel g ginv (ψ x) c a b
                * pderiv μ (fun y => J y a ν) x * J x b σ)
          + ∑ b, christoffel g ginv (ψ x) c a b * J x a ν
                * pderiv μ (fun y => J y b σ) x := by
    intro a
    rw [← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
  rw [Finset.sum_congr rfl fun a _ => hsplit a]
  rw [← Finset.sum_add_distrib, ← Finset.sum_add_distrib]

/-! ## The identification -/

/-- **The surviving bracket is the Riemann tensor, contracted against three
Jacobians.**

Everything inhomogeneous cancels: the `Γ·∂J` terms pairwise, the mixed second
derivatives of `ψ` by Clairaut.  What is left are the two halves of `riemann`. -/
theorem pbRaw_antisym_eq_riemann
    (hGamF : ∀ c a b, HasFDerivAt (fun z => christoffel g ginv z c a b) (GamD c a b) (ψ x))
    (hpsi : ∀ m, HasDerivAt (fun t => ψ (Function.update x m t)) (V m) (x m))
    (hJv : ∀ m e, J x e m = V m e)
    (hGamd : ∀ m c a b, PDiffAt m (fun y => christoffel g ginv (ψ y) c a b) x)
    (hJd : ∀ m a c, PDiffAt m (fun y => J y a c) x)
    (hJ2d : ∀ m c n s, PDiffAt m (fun y => pderiv n (fun z => J z c s) y) x)
    (hJsymm : ∀ a m n, pderiv m (fun y => J y a n) x
      = pderiv n (fun y => J y a m) x)
    (hJ2symm : ∀ c s m n, pderiv m (fun y => pderiv n (fun z => J z c s) y) x
      = pderiv n (fun y => pderiv m (fun z => J z c s) y) x)
    (c μ ν σ : Fin N) :
    ((pderiv μ (fun y => pbRaw g ginv J ψ y c ν σ) x
        + ∑ d, pbRaw g ginv J ψ x d ν σ
            * ∑ a, christoffel g ginv (ψ x) c a d * J x a μ)
     - (pderiv ν (fun y => pbRaw g ginv J ψ y c μ σ) x
        + ∑ d, pbRaw g ginv J ψ x d μ σ
            * ∑ a, christoffel g ginv (ψ x) c a d * J x a ν))
      = ∑ e, ∑ a, ∑ b,
          riemann g ginv (ψ x) c b e a * J x e μ * J x a ν * J x b σ := by
  -- split the quadratic sums into their two halves
  have hQ : ∀ m n : Fin N,
      (∑ d, pbRaw g ginv J ψ x d n σ
          * ∑ a, christoffel g ginv (ψ x) c a d * J x a m)
        = (∑ d, (∑ p, ∑ q, christoffel g ginv (ψ x) d p q * J x p n * J x q σ)
              * ∑ a, christoffel g ginv (ψ x) c a d * J x a m)
          + ∑ d, pderiv n (fun z => J z d σ) x
              * ∑ a, christoffel g ginv (ψ x) c a d * J x a m := by
    intro m n
    rw [← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun d _ => ?_
    unfold pbRaw
    ring
  rw [pderiv_pbRaw hGamF hpsi hJv hGamd hJd hJ2d μ c ν σ,
    pderiv_pbRaw hGamF hpsi hJv hGamd hJd hJ2d ν c μ σ,
    hQ μ ν, hQ ν μ, riemann_contract_split]
  -- the derivative-of-Christoffel term
  have hA1 : ∀ m n : Fin N,
      (∑ a, ∑ b, (∑ e, pderiv e (fun z => christoffel g ginv z c a b) (ψ x) * J x e m)
          * J x a n * J x b σ)
        = ∑ e, ∑ a, ∑ b,
            pderiv e (fun z => christoffel g ginv z c a b) (ψ x)
              * J x e m * J x a n * J x b σ := by
    intro m n
    have hdist : ∀ a b : Fin N,
        (∑ e, pderiv e (fun z => christoffel g ginv z c a b) (ψ x) * J x e m)
            * J x a n * J x b σ
          = ∑ e, pderiv e (fun z => christoffel g ginv z c a b) (ψ x)
              * J x e m * J x a n * J x b σ := by
      intro a b
      rw [Finset.sum_mul, Finset.sum_mul]
    rw [Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun b _ => hdist a b]
    exact sum3_rot (fun a b e => pderiv e (fun z => christoffel g ginv z c a b) (ψ x)
      * J x e m * J x a n * J x b σ)
  have hA2 : (∑ e, ∑ a, ∑ b,
        pderiv e (fun z => christoffel g ginv z c a b) (ψ x)
          * J x e ν * J x a μ * J x b σ)
      = ∑ e, ∑ a, ∑ b,
        pderiv a (fun z => christoffel g ginv z c e b) (ψ x)
          * J x e μ * J x a ν * J x b σ := by
    rw [sum3_swap12 (fun e a b => pderiv e (fun z => christoffel g ginv z c a b) (ψ x)
      * J x e ν * J x a μ * J x b σ)]
    refine Finset.sum_congr rfl fun e _ => Finset.sum_congr rfl fun a _ =>
      Finset.sum_congr rfl fun b _ => ?_
    ring
  -- the quadratic Christoffel term
  have hA3 : ∀ m n : Fin N,
      (∑ d, (∑ p, ∑ q, christoffel g ginv (ψ x) d p q * J x p n * J x q σ)
          * ∑ a, christoffel g ginv (ψ x) c a d * J x a m)
        = ∑ e, ∑ a, ∑ b,
            (∑ l, christoffel g ginv (ψ x) c e l * christoffel g ginv (ψ x) l a b)
              * J x e m * J x a n * J x b σ := by
    intro m n
    have hexp : ∀ d : Fin N,
        (∑ p, ∑ q, christoffel g ginv (ψ x) d p q * J x p n * J x q σ)
            * ∑ a, christoffel g ginv (ψ x) c a d * J x a m
          = ∑ p, ∑ q, ∑ a, christoffel g ginv (ψ x) d p q * J x p n * J x q σ
              * (christoffel g ginv (ψ x) c a d * J x a m) := by
      intro d
      rw [Finset.sum_mul]
      refine Finset.sum_congr rfl fun p _ => ?_
      rw [Finset.sum_mul]
      refine Finset.sum_congr rfl fun q _ => ?_
      rw [Finset.mul_sum]
    rw [Finset.sum_congr rfl fun d _ => hexp d]
    have hperm := sum4_perm3 (fun d p q a =>
      christoffel g ginv (ψ x) d p q * J x p n * J x q σ
        * (christoffel g ginv (ψ x) c a d * J x a m))
    rw [hperm]
    refine Finset.sum_congr rfl fun e _ => Finset.sum_congr rfl fun a _ =>
      Finset.sum_congr rfl fun b _ => ?_
    rw [Finset.sum_mul, Finset.sum_mul, Finset.sum_mul]
    exact Finset.sum_congr rfl fun l _ => by ring
  have hA4 : (∑ e, ∑ a, ∑ b,
        (∑ l, christoffel g ginv (ψ x) c e l * christoffel g ginv (ψ x) l a b)
          * J x e ν * J x a μ * J x b σ)
      = ∑ e, ∑ a, ∑ b,
        (∑ l, christoffel g ginv (ψ x) c a l * christoffel g ginv (ψ x) l e b)
          * J x e μ * J x a ν * J x b σ := by
    rw [sum3_swap12 (fun e a b =>
      (∑ l, christoffel g ginv (ψ x) c e l * christoffel g ginv (ψ x) l a b)
        * J x e ν * J x a μ * J x b σ)]
    refine Finset.sum_congr rfl fun e _ => Finset.sum_congr rfl fun a _ =>
      Finset.sum_congr rfl fun b _ => ?_
    ring
  -- the two Clairaut cancellations
  have hA5 : (∑ a, ∑ b, christoffel g ginv (ψ x) c a b
        * pderiv μ (fun y => J y a ν) x * J x b σ)
      = ∑ a, ∑ b, christoffel g ginv (ψ x) c a b
        * pderiv ν (fun y => J y a μ) x * J x b σ :=
    Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun b _ => by
      rw [hJsymm a μ ν]
  have hA6 : pderiv μ (fun y => pderiv ν (fun z => J z c σ) y) x
      = pderiv ν (fun y => pderiv μ (fun z => J z c σ) y) x := hJ2symm c σ μ ν
  -- the cross cancellation between `Γ J ∂J` and the Jacobian half of the
  -- quadratic term
  have hA7 : ∀ m n : Fin N,
      (∑ a, ∑ b, christoffel g ginv (ψ x) c a b * J x a n
          * pderiv m (fun y => J y b σ) x)
        = ∑ d, pderiv m (fun z => J z d σ) x
            * ∑ a, christoffel g ginv (ψ x) c a d * J x a n := by
    intro m n
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun d _ => ?_
    rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun a _ => by ring
  rw [hA1 μ ν, hA1 ν μ, hA2, hA3 μ ν, hA3 ν μ, hA4, hA5, hA6, hA7 μ ν, hA7 ν μ]
  ring

/-! ## Covariance of the curvature and of the Ricci contraction -/

/-- **The curvature transforms as a tensor.** -/
theorem riemann_pullbackChristoffel
    (hJKall : ∀ y a b, ∑ c, J y a c * Jinv y c b = if a = b then 1 else 0)
    (hKJ : ∀ a b, ∑ c, Jinv x a c * J x c b = if a = b then 1 else 0)
    (hJd : ∀ m a c, PDiffAt m (fun y => J y a c) x)
    (hKd : ∀ m a c, PDiffAt m (fun y => Jinv y a c) x)
    (hRawd : ∀ m c i j, PDiffAt m (fun y => pbRaw g ginv J ψ y c i j) x)
    (hGamF : ∀ c a b, HasFDerivAt (fun z => christoffel g ginv z c a b) (GamD c a b) (ψ x))
    (hpsi : ∀ m, HasDerivAt (fun t => ψ (Function.update x m t)) (V m) (x m))
    (hJv : ∀ m e, J x e m = V m e)
    (hGamd : ∀ m c a b, PDiffAt m (fun y => christoffel g ginv (ψ y) c a b) x)
    (hJ2d : ∀ m c n s, PDiffAt m (fun y => pderiv n (fun z => J z c s) y) x)
    (hJsymm : ∀ a m n, pderiv m (fun y => J y a n) x
      = pderiv n (fun y => J y a m) x)
    (hJ2symm : ∀ c s m n, pderiv m (fun y => pderiv n (fun z => J z c s) y) x
      = pderiv n (fun y => pderiv m (fun z => J z c s) y) x)
    (ρ σ μ ν : Fin N) :
    (pderiv μ (fun y => pullbackChristoffel g ginv J Jinv ψ y ρ ν σ) x
       - pderiv ν (fun y => pullbackChristoffel g ginv J Jinv ψ y ρ μ σ) x
       + ∑ l, (pullbackChristoffel g ginv J Jinv ψ x ρ μ l
                 * pullbackChristoffel g ginv J Jinv ψ x l ν σ
               - pullbackChristoffel g ginv J Jinv ψ x ρ ν l
                 * pullbackChristoffel g ginv J Jinv ψ x l μ σ))
      = ∑ c, Jinv x ρ c * ∑ e, ∑ a, ∑ b,
          riemann g ginv (ψ x) c b e a * J x e μ * J x a ν * J x b σ := by
  rw [pullbackChristoffel_curvature_factored hJKall hKJ hJd hKd hRawd ρ σ μ ν]
  refine Finset.sum_congr rfl fun c _ => ?_
  rw [pbRaw_antisym_eq_riemann hGamF hpsi hJv hGamd hJd hJ2d hJsymm hJ2symm c μ ν σ]

/-- **The Ricci contraction transforms as a tensor.**

Contracting `ρ` against `μ` collapses one Jacobian pair against its inverse,
leaving `Ric[g]` against the two remaining Jacobians. -/
theorem ricci_pullbackChristoffel
    (hJKall : ∀ y a b, ∑ c, J y a c * Jinv y c b = if a = b then 1 else 0)
    (hKJ : ∀ a b, ∑ c, Jinv x a c * J x c b = if a = b then 1 else 0)
    (hJd : ∀ m a c, PDiffAt m (fun y => J y a c) x)
    (hKd : ∀ m a c, PDiffAt m (fun y => Jinv y a c) x)
    (hRawd : ∀ m c i j, PDiffAt m (fun y => pbRaw g ginv J ψ y c i j) x)
    (hGamF : ∀ c a b, HasFDerivAt (fun z => christoffel g ginv z c a b) (GamD c a b) (ψ x))
    (hpsi : ∀ m, HasDerivAt (fun t => ψ (Function.update x m t)) (V m) (x m))
    (hJv : ∀ m e, J x e m = V m e)
    (hGamd : ∀ m c a b, PDiffAt m (fun y => christoffel g ginv (ψ y) c a b) x)
    (hJ2d : ∀ m c n s, PDiffAt m (fun y => pderiv n (fun z => J z c s) y) x)
    (hJsymm : ∀ a m n, pderiv m (fun y => J y a n) x
      = pderiv n (fun y => J y a m) x)
    (hJ2symm : ∀ c s m n, pderiv m (fun y => pderiv n (fun z => J z c s) y) x
      = pderiv n (fun y => pderiv m (fun z => J z c s) y) x)
    (σ ν : Fin N) :
    (∑ ρ, (pderiv ρ (fun y => pullbackChristoffel g ginv J Jinv ψ y ρ ν σ) x
             - pderiv ν (fun y => pullbackChristoffel g ginv J Jinv ψ y ρ ρ σ) x
             + ∑ l, (pullbackChristoffel g ginv J Jinv ψ x ρ ρ l
                       * pullbackChristoffel g ginv J Jinv ψ x l ν σ
                     - pullbackChristoffel g ginv J Jinv ψ x ρ ν l
                       * pullbackChristoffel g ginv J Jinv ψ x l ρ σ)))
      = ∑ a, ∑ b, ricci g ginv (ψ x) b a * J x a ν * J x b σ := by
  rw [Finset.sum_congr rfl fun ρ _ =>
    riemann_pullbackChristoffel hJKall hKJ hJd hKd hRawd hGamF hpsi hJv hGamd hJ2d
      hJsymm hJ2symm ρ σ ρ ν]
  -- collapse the contracted Jacobian pair
  have hstep : ∀ ρ : Fin N,
      (∑ c, Jinv x ρ c * ∑ e, ∑ a, ∑ b,
          riemann g ginv (ψ x) c b e a * J x e ρ * J x a ν * J x b σ)
        = ∑ c, ∑ e, ∑ a, ∑ b,
            riemann g ginv (ψ x) c b e a * J x a ν * J x b σ
              * (J x e ρ * Jinv x ρ c) := by
    intro ρ
    refine Finset.sum_congr rfl fun c _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun e _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun a _ => ?_
    rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun b _ => by ring
  rw [Finset.sum_congr rfl fun ρ _ => hstep ρ]
  rw [Finset.sum_comm]
  have hcol : ∀ c : Fin N,
      (∑ ρ, ∑ e, ∑ a, ∑ b,
          riemann g ginv (ψ x) c b e a * J x a ν * J x b σ
            * (J x e ρ * Jinv x ρ c))
        = ∑ a, ∑ b, riemann g ginv (ψ x) c b c a * J x a ν * J x b σ := by
    intro c
    rw [Finset.sum_comm]
    have hinner : ∀ e : Fin N,
        (∑ ρ, ∑ a, ∑ b, riemann g ginv (ψ x) c b e a * J x a ν * J x b σ
            * (J x e ρ * Jinv x ρ c))
          = (if e = c then (1 : ℝ) else 0)
              * ∑ a, ∑ b, riemann g ginv (ψ x) c b e a * J x a ν * J x b σ := by
      intro e
      rw [Finset.sum_comm]
      have h2 : ∀ a : Fin N,
          (∑ ρ, ∑ b, riemann g ginv (ψ x) c b e a * J x a ν * J x b σ
              * (J x e ρ * Jinv x ρ c))
            = (if e = c then (1 : ℝ) else 0)
                * ∑ b, riemann g ginv (ψ x) c b e a * J x a ν * J x b σ := by
        intro a
        rw [Finset.sum_comm]
        have h3 : ∀ b : Fin N,
            (∑ ρ, riemann g ginv (ψ x) c b e a * J x a ν * J x b σ
                * (J x e ρ * Jinv x ρ c))
              = (if e = c then (1 : ℝ) else 0)
                  * (riemann g ginv (ψ x) c b e a * J x a ν * J x b σ) := by
          intro b
          rw [← Finset.mul_sum, hJKall x e c]
          ring
        rw [Finset.sum_congr rfl fun b _ => h3 b, ← Finset.mul_sum]
      rw [Finset.sum_congr rfl fun a _ => h2 a, ← Finset.mul_sum]
    rw [Finset.sum_congr rfl fun e _ => hinner e]
    simp
  rw [Finset.sum_congr rfl fun c _ => hcol c]
  -- the remaining `c` sum is the Ricci contraction
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun a _ => ?_
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun b _ => ?_
  unfold ricci
  rw [Finset.sum_mul, Finset.sum_mul]

end Body

end BryantVerification
