import BryantVerification.CovarianceCurvature

/-!
# Covariance of the pullback metric

`CovarianceCurvature` proves covariance for the candidate connection `pullbackChristoffel`.
Here we identify it with the Christoffel symbols of the pullback metric at **every point**.
`PullbackData` records the hypotheses of `christoffel_pullback` everywhere so that the
identity can be differentiated. Covariance then holds for `riemann`, `ricci` and `hess`
of the pullback metric.

The theorem `soliton_pullback` transfers `Ric + Hess f = 0` for `g` at `ψ x` to the
pullback metric `ψ*g` at `x` with potential `f ∘ ψ`. A calculation in polar coordinates
therefore gives the soliton equation in every chart.
-/

namespace BryantVerification

open Finset

section Transfer

variable {N : ℕ} {g ginv J Jinv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
  {ψ : (Fin N → ℝ) → (Fin N → ℝ)} {x : Fin N → ℝ} {f : (Fin N → ℝ) → ℝ}
  {Gd : (Fin N → ℝ) → Fin N → Fin N → ((Fin N → ℝ) →L[ℝ] ℝ)}
  {GamD : Fin N → Fin N → Fin N → ((Fin N → ℝ) →L[ℝ] ℝ)}
  {Vf : (Fin N → ℝ) → Fin N → Fin N → ℝ}

/-! ## Identifying the connection at every point -/

/-- The hypotheses of `christoffel_pullback`, gathered at every point, so that
the identification can be used under a derivative. -/
structure PullbackData (g ginv J Jinv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ)
    (ψ : (Fin N → ℝ) → (Fin N → ℝ))
    (Gd : (Fin N → ℝ) → Fin N → Fin N → ((Fin N → ℝ) →L[ℝ] ℝ))
    (Vf : (Fin N → ℝ) → Fin N → Fin N → ℝ) : Prop where
  gsymm : ∀ y a b, g y a b = g y b a
  ginvsymm : ∀ y m l, ginv (ψ y) m l = ginv (ψ y) l m
  ginvmul : ∀ y m l, ∑ c, ginv (ψ y) m c * g (ψ y) l c = if m = l then 1 else 0
  jk : ∀ y a b, ∑ c, J y a c * Jinv y c b = if a = b then 1 else 0
  kj : ∀ y a b, ∑ c, Jinv y a c * J y c b = if a = b then 1 else 0
  gF : ∀ y a b, HasFDerivAt (fun z => g z a b) (Gd y a b) (ψ y)
  psi : ∀ y m, HasDerivAt (fun t => ψ (Function.update y m t)) (Vf y m) (y m)
  jv : ∀ y m c, J y c m = Vf y m c
  gd : ∀ y m a b, PDiffAt m (fun z => g (ψ z) a b) y
  jd : ∀ y m a c, PDiffAt m (fun z => J z a c) y
  jsymm : ∀ y c a b, pderiv a (fun z => J z c b) y = pderiv b (fun z => J z c a) y

/-- With the data at every point, the Christoffel symbols of the pullback metric
are the transformed ones everywhere. -/
theorem christoffel_pullback_all (hD : PullbackData g ginv J Jinv ψ Gd Vf)
    (y : Fin N → ℝ) (m i j : Fin N) :
    christoffel (pullbackMetric g ψ J) (pullbackMetricInv ginv ψ Jinv) y m i j
      = pullbackChristoffel g ginv J Jinv ψ y m i j :=
  (christoffel_pullback (x := y) hD.gsymm (hD.ginvsymm y) (hD.ginvmul y) (hD.jk y)
    (hD.kj y) (hD.gF y) (hD.psi y) (hD.jv y) (hD.gd y) (hD.jd y) (hD.jsymm y) m i j).symm

/-- **Covariance of the curvature of the pullback metric.** -/
theorem riemann_pullbackMetric (hD : PullbackData g ginv J Jinv ψ Gd Vf)
    (hRawd : ∀ m c i j, PDiffAt m (fun y => pbRaw g ginv J ψ y c i j) x)
    (hKd : ∀ m a c, PDiffAt m (fun y => Jinv y a c) x)
    (hGamF : ∀ c a b, HasFDerivAt (fun z => christoffel g ginv z c a b) (GamD c a b) (ψ x))
    (hGamd : ∀ m c a b, PDiffAt m (fun y => christoffel g ginv (ψ y) c a b) x)
    (hJ2d : ∀ m c n s, PDiffAt m (fun y => pderiv n (fun z => J z c s) y) x)
    (hJ2symm : ∀ c s m n, pderiv m (fun y => pderiv n (fun z => J z c s) y) x
      = pderiv n (fun y => pderiv m (fun z => J z c s) y) x)
    (ρ σ μ ν : Fin N) :
    riemann (pullbackMetric g ψ J) (pullbackMetricInv ginv ψ Jinv) x ρ σ μ ν
      = ∑ c, Jinv x ρ c * ∑ e, ∑ a, ∑ b,
          riemann g ginv (ψ x) c b e a * J x e μ * J x a ν * J x b σ := by
  unfold riemann
  simp only [christoffel_pullback_all hD]
  exact riemann_pullbackChristoffel (hD.jk) (hD.kj x) (fun m a c => hD.jd x m a c)
    hKd hRawd hGamF (fun m => hD.psi x m) (fun m e => hD.jv x m e) hGamd hJ2d
    (fun a m n => hD.jsymm x a m n) hJ2symm ρ σ μ ν

/-- **Covariance of the Ricci contraction of the pullback metric.** -/
theorem ricci_pullbackMetric (hD : PullbackData g ginv J Jinv ψ Gd Vf)
    (hRawd : ∀ m c i j, PDiffAt m (fun y => pbRaw g ginv J ψ y c i j) x)
    (hKd : ∀ m a c, PDiffAt m (fun y => Jinv y a c) x)
    (hGamF : ∀ c a b, HasFDerivAt (fun z => christoffel g ginv z c a b) (GamD c a b) (ψ x))
    (hGamd : ∀ m c a b, PDiffAt m (fun y => christoffel g ginv (ψ y) c a b) x)
    (hJ2d : ∀ m c n s, PDiffAt m (fun y => pderiv n (fun z => J z c s) y) x)
    (hJ2symm : ∀ c s m n, pderiv m (fun y => pderiv n (fun z => J z c s) y) x
      = pderiv n (fun y => pderiv m (fun z => J z c s) y) x)
    (σ ν : Fin N) :
    ricci (pullbackMetric g ψ J) (pullbackMetricInv ginv ψ Jinv) x σ ν
      = ∑ a, ∑ b, ricci g ginv (ψ x) b a * J x a ν * J x b σ := by
  unfold ricci riemann
  simp only [christoffel_pullback_all hD]
  exact ricci_pullbackChristoffel (hD.jk) (hD.kj x) (fun m a c => hD.jd x m a c)
    hKd hRawd hGamF (fun m => hD.psi x m) (fun m e => hD.jv x m e) hGamd hJ2d
    (fun a m n => hD.jsymm x a m n) hJ2symm σ ν

/-! ## Covariance of the Hessian of a connection -/

/-- Contracting the transformed connection against a Jacobian removes the
inverse and returns the raw candidate. -/
lemma pullbackChristoffel_contract_J
    (hJK : ∀ a b, ∑ c, J x a c * Jinv x c b = if a = b then 1 else 0)
    (c i j : Fin N) :
    (∑ k, pullbackChristoffel g ginv J Jinv ψ x k i j * J x c k)
      = pbRaw g ginv J ψ x c i j := by
  have hstep : ∀ k : Fin N,
      pullbackChristoffel g ginv J Jinv ψ x k i j * J x c k
        = ∑ d, pbRaw g ginv J ψ x d i j * (J x c k * Jinv x k d) := by
    intro k
    show (∑ d, Jinv x k d * pbRaw g ginv J ψ x d i j) * J x c k = _
    rw [Finset.sum_mul]
    exact Finset.sum_congr rfl fun d _ => by ring
  rw [Finset.sum_congr rfl fun k _ => hstep k, Finset.sum_comm]
  have hin : ∀ d : Fin N,
      (∑ k, pbRaw g ginv J ψ x d i j * (J x c k * Jinv x k d))
        = pbRaw g ginv J ψ x d i j * (if c = d then 1 else 0) := by
    intro d
    rw [← Finset.mul_sum, hJK c d]
  rw [Finset.sum_congr rfl fun d _ => hin d]
  simp

/-- **The connection Hessian of a radial-type potential is covariant.**

The two `∂J` terms cancel identically — no Clairaut is needed here, unlike in
the curvature. -/
theorem hess_pullbackChristoffel
    {fD : (Fin N → ℝ) → ((Fin N → ℝ) →L[ℝ] ℝ)}
    {fD2 : Fin N → ((Fin N → ℝ) →L[ℝ] ℝ)}
    (hJK : ∀ a b, ∑ c, J x a c * Jinv x c b = if a = b then 1 else 0)
    (hfF : ∀ y, HasFDerivAt f (fD y) (ψ y))
    (hfF2 : ∀ b, HasFDerivAt (fun z => pderiv b f z) (fD2 b) (ψ x))
    (hpsi : ∀ y m, HasDerivAt (fun t => ψ (Function.update y m t)) (Vf y m) (y m))
    (hjv : ∀ y m c, J y c m = Vf y m c)
    (hfd : ∀ m b, PDiffAt m (fun y => pderiv b f (ψ y)) x)
    (hJd : ∀ m a c, PDiffAt m (fun y => J y a c) x)
    (i j : Fin N) :
    (pderiv i (fun y => pderiv j (fun z => f (ψ z)) y) x
       - ∑ k, pullbackChristoffel g ginv J Jinv ψ x k i j
             * pderiv k (fun z => f (ψ z)) x)
      = ∑ a, ∑ b,
          (pderiv a (fun z => pderiv b f z) (ψ x)
             - ∑ c, christoffel g ginv (ψ x) c a b * pderiv c f (ψ x))
            * J x a i * J x b j := by
  -- the inner derivative, as a function
  have hinner : (fun y => pderiv j (fun z => f (ψ z)) y)
      = fun y => ∑ b, pderiv b f (ψ y) * J y b j := by
    funext y
    rw [pderiv_comp j (hfF y) (hpsi y j)]
    exact Finset.sum_congr rfl fun b _ => by rw [hjv y j b]
  -- differentiate it
  have hprod : ∀ b : Fin N,
      PDiffAt i (fun y => pderiv b f (ψ y) * J y b j) x :=
    fun b => PDiffAt.mul (hfd i b) (hJd i b j)
  have hleft : pderiv i (fun y => pderiv j (fun z => f (ψ z)) y) x
      = (∑ b, (∑ a, pderiv a (fun z => pderiv b f z) (ψ x) * J x a i) * J x b j)
        + ∑ b, pderiv b f (ψ x) * pderiv i (fun y => J y b j) x := by
    rw [hinner, pderiv_finsum hprod]
    rw [Finset.sum_congr rfl fun b _ => pderiv_mul (hfd i b) (hJd i b j)]
    rw [Finset.sum_add_distrib]
    congr 1
    refine Finset.sum_congr rfl fun b _ => ?_
    congr 1
    rw [pderiv_comp i (hfF2 b) (hpsi x i)]
    exact Finset.sum_congr rfl fun a _ => by rw [hjv x i a]
  -- the connection term
  have hfirst : ∀ k : Fin N, pderiv k (fun z => f (ψ z)) x
      = ∑ c, pderiv c f (ψ x) * J x c k := by
    intro k
    rw [pderiv_comp k (hfF x) (hpsi x k)]
    exact Finset.sum_congr rfl fun c _ => by rw [hjv x k c]
  have hright : (∑ k, pullbackChristoffel g ginv J Jinv ψ x k i j
        * pderiv k (fun z => f (ψ z)) x)
      = ∑ c, pderiv c f (ψ x) * pbRaw g ginv J ψ x c i j := by
    rw [Finset.sum_congr rfl fun k _ => by rw [hfirst k]]
    have hexp : ∀ k : Fin N,
        pullbackChristoffel g ginv J Jinv ψ x k i j
            * ∑ c, pderiv c f (ψ x) * J x c k
          = ∑ c, pderiv c f (ψ x)
              * (pullbackChristoffel g ginv J Jinv ψ x k i j * J x c k) := by
      intro k
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun c _ => by ring
    rw [Finset.sum_congr rfl fun k _ => hexp k, Finset.sum_comm]
    refine Finset.sum_congr rfl fun c _ => ?_
    rw [← Finset.mul_sum, pullbackChristoffel_contract_J hJK c i j]
  rw [hleft, hright]
  -- expand the raw candidate; the `∂J` terms cancel
  have hraw : ∀ c : Fin N,
      pderiv c f (ψ x) * pbRaw g ginv J ψ x c i j
        = pderiv c f (ψ x)
            * (∑ a, ∑ b, christoffel g ginv (ψ x) c a b * J x a i * J x b j)
          + pderiv c f (ψ x) * pderiv i (fun y => J y c j) x := by
    intro c
    unfold pbRaw
    ring
  rw [Finset.sum_congr rfl fun c _ => hraw c, Finset.sum_add_distrib]
  -- the right-hand side, expanded
  have hRHS : (∑ a, ∑ b,
        (pderiv a (fun z => pderiv b f z) (ψ x)
           - ∑ c, christoffel g ginv (ψ x) c a b * pderiv c f (ψ x))
          * J x a i * J x b j)
      = (∑ b, (∑ a, pderiv a (fun z => pderiv b f z) (ψ x) * J x a i) * J x b j)
        - ∑ c, pderiv c f (ψ x)
            * ∑ a, ∑ b, christoffel g ginv (ψ x) c a b * J x a i * J x b j := by
    have hsplit : ∀ a b : Fin N,
        (pderiv a (fun z => pderiv b f z) (ψ x)
           - ∑ c, christoffel g ginv (ψ x) c a b * pderiv c f (ψ x))
          * J x a i * J x b j
        = pderiv a (fun z => pderiv b f z) (ψ x) * J x a i * J x b j
          - ∑ c, pderiv c f (ψ x)
              * (christoffel g ginv (ψ x) c a b * J x a i * J x b j) := by
      intro a b
      rw [sub_mul, sub_mul, Finset.sum_mul, Finset.sum_mul]
      congr 1
      exact Finset.sum_congr rfl fun c _ => by ring
    rw [Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun b _ => hsplit a b]
    simp only [Finset.sum_sub_distrib]
    congr 1
    · rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun b _ => ?_
      rw [Finset.sum_mul]
    · rw [sum3_rot (fun a b c => pderiv c f (ψ x)
        * (christoffel g ginv (ψ x) c a b * J x a i * J x b j))]
      refine Finset.sum_congr rfl fun c _ => ?_
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun a _ => ?_
      rw [Finset.mul_sum]
  rw [hRHS]
  ring

/-! ## The Hessian of the pullback metric -/

/-- **Covariance of the Hessian of the pullback metric.** -/
theorem hess_pullbackMetric (hD : PullbackData g ginv J Jinv ψ Gd Vf)
    {fD : (Fin N → ℝ) → ((Fin N → ℝ) →L[ℝ] ℝ)}
    {fD2 : Fin N → ((Fin N → ℝ) →L[ℝ] ℝ)}
    (hfF : ∀ y, HasFDerivAt f (fD y) (ψ y))
    (hfF2 : ∀ b, HasFDerivAt (fun z => pderiv b f z) (fD2 b) (ψ x))
    (hfd : ∀ m b, PDiffAt m (fun y => pderiv b f (ψ y)) x)
    (i j : Fin N) :
    hess (pullbackMetric g ψ J) (pullbackMetricInv ginv ψ Jinv)
        (fun z => f (ψ z)) x i j
      = ∑ a, ∑ b, hess g ginv f (ψ x) a b * J x a i * J x b j := by
  unfold hess
  simp only [christoffel_pullback_all hD]
  exact hess_pullbackChristoffel (hD.jk x) hfF hfF2 hD.psi hD.jv hfd
    (fun m a c => hD.jd x m a c) i j

/-! ## Transferring the soliton equation between charts -/

/-- **The soliton equation is invariant under a change of chart.**

If `Ric[g] + Hess[g] f = 0` at `ψ x`, then `Ric[ψ*g] + Hess[ψ*g] (f ∘ ψ) = 0` at `x`.
The tensor identity obtained in a polar chart thus holds in every other chart. -/
theorem soliton_pullback (hD : PullbackData g ginv J Jinv ψ Gd Vf)
    {fD : (Fin N → ℝ) → ((Fin N → ℝ) →L[ℝ] ℝ)}
    {fD2 : Fin N → ((Fin N → ℝ) →L[ℝ] ℝ)}
    (hRawd : ∀ m c i j, PDiffAt m (fun y => pbRaw g ginv J ψ y c i j) x)
    (hKd : ∀ m a c, PDiffAt m (fun y => Jinv y a c) x)
    (hGamF : ∀ c a b, HasFDerivAt (fun z => christoffel g ginv z c a b) (GamD c a b) (ψ x))
    (hGamd : ∀ m c a b, PDiffAt m (fun y => christoffel g ginv (ψ y) c a b) x)
    (hJ2d : ∀ m c n s, PDiffAt m (fun y => pderiv n (fun z => J z c s) y) x)
    (hJ2symm : ∀ c s m n, pderiv m (fun y => pderiv n (fun z => J z c s) y) x
      = pderiv n (fun y => pderiv m (fun z => J z c s) y) x)
    (hfF : ∀ y, HasFDerivAt f (fD y) (ψ y))
    (hfF2 : ∀ b, HasFDerivAt (fun z => pderiv b f z) (fD2 b) (ψ x))
    (hfd : ∀ m b, PDiffAt m (fun y => pderiv b f (ψ y)) x)
    (hsol : ∀ a b, ricci g ginv (ψ x) a b + hess g ginv f (ψ x) a b = 0)
    (σ ν : Fin N) :
    ricci (pullbackMetric g ψ J) (pullbackMetricInv ginv ψ Jinv) x σ ν
        + hess (pullbackMetric g ψ J) (pullbackMetricInv ginv ψ Jinv)
            (fun z => f (ψ z)) x σ ν
      = 0 := by
  rw [ricci_pullbackMetric hD hRawd hKd hGamF hGamd hJ2d hJ2symm σ ν,
    hess_pullbackMetric hD hfF hfF2 hfd σ ν]
  have hswap : (∑ a, ∑ b, hess g ginv f (ψ x) a b * J x a σ * J x b ν)
      = ∑ a, ∑ b, hess g ginv f (ψ x) b a * J x a ν * J x b σ := by
    rw [Finset.sum_comm]
    exact Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun b _ => by ring
  rw [hswap, ← Finset.sum_add_distrib]
  refine Finset.sum_eq_zero fun a _ => ?_
  rw [← Finset.sum_add_distrib]
  refine Finset.sum_eq_zero fun b _ => ?_
  have hcomb : ricci g ginv (ψ x) b a * J x a ν * J x b σ
        + hess g ginv f (ψ x) b a * J x a ν * J x b σ
      = (ricci g ginv (ψ x) b a + hess g ginv f (ψ x) b a) * (J x a ν * J x b σ) := by
    ring
  rw [hcomb, hsol b a, zero_mul]

end Transfer

end BryantVerification
