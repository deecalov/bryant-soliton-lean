import BryantVerification.Covariance
import BryantVerification.CovarianceMatching

/-!
# Covariance of the Levi-Civita connection

The last step of the covariance argument.  For a coordinate change `ψ` with
Jacobian `J`, the candidate

```text
Γ̃^k_ij = (J⁻¹)^k_c (Γ[g]^c_ab J^a_i J^b_j + ∂_i ∂_j ψ^c)
```

is shown metric compatible for the pullback metric; together with
`pullbackChristoffel_symm` this feeds `christoffel_unique` and yields
`christoffel_pullback`: the Christoffel symbols of the pullback metric *are*
the transformed symbols.

The classical route derives that transformation law by a long index
computation.  Here it is obtained by verifying two properties of a candidate
and appealing to uniqueness — which is what the characterisation theorems of
`CoordinateCurvature.lean` were proved for.

## Scope

This is covariance of the *connection*.  Covariance of the curvature tensor and
of the Ricci contraction follows from it by algebra — no new analysis is needed,
since only first derivatives of `Γ` are involved — but that computation is not
carried out here.
-/

namespace BryantVerification

open Finset

section Main

variable {N : ℕ} {g ginv J Jinv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
  {ψ : (Fin N → ℝ) → (Fin N → ℝ)} {x v : Fin N → ℝ} {k : Fin N}
  {Gd : Fin N → Fin N → ((Fin N → ℝ) →L[ℝ] ℝ)}

private lemma sum2_split4 (P Q R S : Fin N → Fin N → ℝ) :
    (∑ a, ∑ b, (P a b + Q a b + R a b + S a b))
      = (∑ a, ∑ b, P a b) + (∑ a, ∑ b, Q a b)
        + (∑ a, ∑ b, R a b) + (∑ a, ∑ b, S a b) := by
  rw [← Finset.sum_add_distrib, ← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun a _ => ?_
  rw [← Finset.sum_add_distrib, ← Finset.sum_add_distrib, ← Finset.sum_add_distrib]

private lemma sum_split_mul (P Q S : Fin N → ℝ) :
    (∑ c, (P c + Q c) * S c) = (∑ c, P c * S c) + (∑ c, Q c * S c) := by
  rw [← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun c _ => by ring

/-- **The transformed connection is metric compatible for the pullback metric.**

This is the last step of the covariance argument: with it and
`pullbackChristoffel_symm`, `christoffel_unique` identifies `Γ[ψ*g]` with the
candidate, which is the classical transformation law obtained as a verification
rather than a derivation. -/
theorem pullbackChristoffel_metric_compatible
    (hg : ∀ y i j, g y i j = g y j i)
    (hginvsymm : ∀ m l, ginv (ψ x) m l = ginv (ψ x) l m)
    (hginv : ∀ m l, ∑ c, ginv (ψ x) m c * g (ψ x) l c = if m = l then 1 else 0)
    (hJK : ∀ a b, ∑ c, J x a c * Jinv x c b = if a = b then 1 else 0)
    (hgF : ∀ a b, HasFDerivAt (fun z => g z a b) (Gd a b) (ψ x))
    (hψd : HasDerivAt (fun t => ψ (Function.update x k t)) v (x k))
    (hJv : ∀ c, J x c k = v c)
    (hgd : ∀ a b, PDiffAt k (fun y => g (ψ y) a b) x)
    (hJd : ∀ a c, PDiffAt k (fun y => J y a c) x)
    (i j : Fin N) :
    pderiv k (fun y => pullbackMetric g ψ J y i j) x
      = ∑ l, (pullbackChristoffel g ginv J Jinv ψ x l k i * pullbackMetric g ψ J x l j
              + pullbackChristoffel g ginv J Jinv ψ x l k j
                * pullbackMetric g ψ J x i l) := by
  -- metric compatibility of the Levi-Civita connection at the image point
  have hcompat : ∀ a b c : Fin N, pderiv c (fun z => g z a b) (ψ x)
      = ∑ e, (christoffel g ginv (ψ x) e c a * g (ψ x) e b
              + christoffel g ginv (ψ x) e c b * g (ψ x) a e) :=
    fun a b c => christoffel_metric_compatible hg hginvsymm hginv c a b
  -- the metric is symmetric, in the form the matching lemmas need
  have hGsym : ∀ (c : Fin N) (m : Fin N),
      (∑ e, g (ψ x) c e * J x e m) = ∑ e, g (ψ x) e c * J x e m :=
    fun c m => Finset.sum_congr rfl fun e _ => by rw [hg (ψ x) c e]
  -- right-hand side: pair the candidate against the pullback metric
  have hRHS :
      (∑ l, (pullbackChristoffel g ginv J Jinv ψ x l k i * pullbackMetric g ψ J x l j
             + pullbackChristoffel g ginv J Jinv ψ x l k j
               * pullbackMetric g ψ J x i l))
        = (∑ c, ((∑ a, ∑ b, christoffel g ginv (ψ x) c a b * J x a k * J x b i)
                  + pderiv k (fun y => J y c i) x) * ∑ e, g (ψ x) c e * J x e j)
          + (∑ c, ((∑ a, ∑ b, christoffel g ginv (ψ x) c a b * J x a k * J x b j)
                  + pderiv k (fun y => J y c j) x) * ∑ e, g (ψ x) c e * J x e i) := by
    rw [Finset.sum_add_distrib]
    congr 1
    · simp only [pullbackChristoffel]
      exact contract_pullback_metric hJK _ j
    · have hsym : ∀ l : Fin N,
          pullbackMetric g ψ J x i l = pullbackMetric g ψ J x l i :=
        fun l => pullbackMetric_symm hg i l
      simp only [hsym, pullbackChristoffel]
      exact contract_pullback_metric hJK _ i
  rw [pderiv_pullbackMetric hgF hψd hJv hgd hJd i j, hRHS]
  -- split the curvature term in two
  have hX : ∀ a b : Fin N,
      (∑ c, (∑ e, (christoffel g ginv (ψ x) e c a * g (ψ x) e b
                   + christoffel g ginv (ψ x) e c b * g (ψ x) a e)) * J x c k)
        = (∑ c, (∑ e, christoffel g ginv (ψ x) e c a * g (ψ x) e b) * J x c k)
          + (∑ c, (∑ e, christoffel g ginv (ψ x) e c b * g (ψ x) a e) * J x c k) := by
    intro a b
    rw [← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun c _ => ?_
    rw [Finset.sum_add_distrib]
    ring
  simp only [hcompat, hX]
  -- distribute inside each (a, b) term, then split the double sum
  have hterm : ∀ a b : Fin N,
      (((∑ c, (∑ e, christoffel g ginv (ψ x) e c a * g (ψ x) e b) * J x c k)
          + (∑ c, (∑ e, christoffel g ginv (ψ x) e c b * g (ψ x) a e) * J x c k))
         * J x a i * J x b j
       + g (ψ x) a b * pderiv k (fun y => J y a i) x * J x b j
       + g (ψ x) a b * J x a i * pderiv k (fun y => J y b j) x)
      = ((∑ c, (∑ e, christoffel g ginv (ψ x) e c a * g (ψ x) e b) * J x c k)
            * J x a i * J x b j)
        + ((∑ c, (∑ e, christoffel g ginv (ψ x) e c b * g (ψ x) a e) * J x c k)
            * J x a i * J x b j)
        + (g (ψ x) a b * pderiv k (fun y => J y a i) x * J x b j)
        + (g (ψ x) a b * J x a i * pderiv k (fun y => J y b j) x) := by
    intro a b; ring
  simp only [hterm]
  rw [sum2_split4, sum_split_mul, sum_split_mul]
  rw [match_gamma_1 (christoffel g ginv (ψ x)) (g (ψ x)) (J x) k i j,
    match_dj_1 (g (ψ x)) (J x) (fun c => pderiv k (fun y => J y c i) x) j]
  -- the two remaining right-hand terms carry the metric with its indices the
  -- other way round; `rw` cannot reach them under the binder
  simp only [hGsym]
  rw [match_gamma_2 (christoffel g ginv (ψ x)) (g (ψ x)) (J x) k i j,
    match_dj_2 (g (ψ x)) (J x) (fun c => pderiv k (fun y => J y c j) x) i]
  ring

/-- **Covariance of the Levi-Civita connection.**

The Christoffel symbols of the pullback metric are the classical transformed
symbols

```text
Γ[ψ*g]^k_ij = (J⁻¹)^k_c (Γ[g]^c_ab J^a_i J^b_j + ∂_i ∂_j ψ^c).
```

Obtained not by deriving the transformation law but by verifying that the
candidate is symmetric and metric compatible, and appealing to
`christoffel_unique`.  That is what the characterisation theorems were for. -/
theorem christoffel_pullback
    {V : Fin N → Fin N → ℝ}
    (hg : ∀ y a b, g y a b = g y b a)
    (hginvsymm : ∀ m l, ginv (ψ x) m l = ginv (ψ x) l m)
    (hginv : ∀ m l, ∑ c, ginv (ψ x) m c * g (ψ x) l c = if m = l then 1 else 0)
    (hJK : ∀ a b, ∑ c, J x a c * Jinv x c b = if a = b then 1 else 0)
    (hKJ : ∀ a b, ∑ c, Jinv x a c * J x c b = if a = b then 1 else 0)
    (hgF : ∀ a b, HasFDerivAt (fun z => g z a b) (Gd a b) (ψ x))
    (hpsi : ∀ m, HasDerivAt (fun t => ψ (Function.update x m t)) (V m) (x m))
    (hJv : ∀ m c, J x c m = V m c)
    (hgd : ∀ m a b, PDiffAt m (fun y => g (ψ y) a b) x)
    (hJd : ∀ m a c, PDiffAt m (fun y => J y a c) x)
    (hJsymm : ∀ c a b, pderiv a (fun y => J y c b) x
      = pderiv b (fun y => J y c a) x)
    (m i j : Fin N) :
    pullbackChristoffel g ginv J Jinv ψ x m i j
      = christoffel (pullbackMetric g ψ J) (pullbackMetricInv ginv ψ Jinv) x m i j :=
  christoffel_unique (pullbackMetric g ψ J) (pullbackMetricInv ginv ψ Jinv) x
    (fun y a b => pullbackMetric_symm (x := y) hg a b)
    (fun p q => pullbackMetricInv_mul hginv hJK hKJ p q)
    (pullbackChristoffel g ginv J Jinv ψ x)
    (fun p a b => pullbackChristoffel_symm hg hJsymm p a b)
    (fun p a b => pullbackChristoffel_metric_compatible hg hginvsymm hginv hJK hgF
      (hpsi p) (hJv p) (hgd p) (hJd p) a b)
    m i j

end Main

end BryantVerification
