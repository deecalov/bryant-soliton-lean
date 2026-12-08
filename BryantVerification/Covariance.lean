import BryantVerification.CoordinateCurvature

/-!
# Towards covariance of the coordinate curvature

The remaining external step of the whole development is that a computation in
one chart is the tensor equation on the manifold.  Its mathematically load
bearing half is *covariance*: for a coordinate change `ψ`,

```text
Ric[ψ*g] = ψ*Ric[g].
```

With covariance in hand, an equation verified in the polar chart transfers to
any overlapping chart, and what is left is only the bookkeeping of building the
warped product as a manifold.  This module is the groundwork.

## What is proved here

* `christoffel_metric_compatible` — the *existence* half of the Levi-Civita
  characterisation.  `christoffel_unique` alone says any symmetric
  metric-compatible connection equals `christoffel`; without this companion it
  could conceivably have been vacuous.  Together with `christoffel_symm` the
  characterisation is now complete in both directions.
* `pullbackMetric`, `pullbackMetricInv` and the fact that the second really
  inverts the first (`pullbackMetricInv_mul`), plus symmetry of the pullback.

* the multivariable chain rule (`pderiv_comp`), which is what `pderiv` was
  missing: it differentiates along a coordinate line, and composing with `ψ`
  leaves that line, so the bridge is the Fréchet derivative of the outer
  function applied to the curve's velocity (`pderiv_comp_jacobian` identifies
  the velocity components with the Jacobian column).
* `pderiv_pullbackMetric` — Leibniz and the chain rule applied to the pullback
  metric (step A).
* `pullbackChristoffel`, the candidate transformed connection

  ```text
  Γ̃^k_ij = (J⁻¹)^k_c (Γ[g]^c_ab J^a_i J^b_j + ∂_i ∂_j ψ^c),
  ```

  its symmetry in the lower indices (`pullbackChristoffel_symm`, where the
  second hypothesis is Clairaut for `ψ`), and `contract_pullback_metric`, which
  pairs it against the pullback metric and removes the `J⁻¹` factor (step B).

## What is not proved here

Covariance itself.  What remains is exactly one step: that `Γ̃` is metric
compatible for the pullback metric.  Both sides of that identity are now
available in expanded form — step A for the left, step B for the right, and
`christoffel_metric_compatible` at `ψ x` to eliminate the derivative of `g` —
and the two agree term by term on paper.  Turning that into Lean is a
permutation of four summation indices, which `simp only [Finset.sum_comm]`
cannot do (it loops) and which therefore has to be written out.  It is bulk,
not difficulty, but it is not done.

Once it is, `christoffel_unique` gives `Γ[ψ*g] = Γ̃` — the transformation law
obtained as a verification rather than a derivation, which is why the
characterisation theorems were worth proving — and the curvature and Ricci
steps follow by algebra from `riemann_eq_commutator`, with no new analysis.
-/

namespace BryantVerification

open Finset

/-! ## The multivariable chain rule

`pderiv` differentiates along a coordinate line, so composing with a coordinate
change leaves that line: `t ↦ ψ (update x k t)` is a curve, not a line.  The
bridge is the Fréchet derivative of the outer function applied to the velocity
of that curve, whose components are the Jacobian column. -/

section Chain

variable {N : ℕ}

/-- A coordinate line, as a curve, has velocity the corresponding basis vector. -/
lemma hasDerivAt_update (z : Fin N → ℝ) (i : Fin N) :
    HasDerivAt (fun t => Function.update z i t) (Pi.single i (1 : ℝ)) (z i) := by
  have hfun : (fun t => Function.update z i t)
      = fun t => z + (t - z i) • Pi.single i (1 : ℝ) := by
    funext t
    funext j
    by_cases h : j = i
    · subst h; simp
    · simp [h]
  rw [hfun]
  simpa using
    ((((hasDerivAt_id (z i)).sub_const (z i)).smul_const
      (Pi.single i (1 : ℝ))).const_add z)

/-- Every vector is the sum of its components along the standard basis. -/
lemma sum_pi_single_self (v : Fin N → ℝ) : ∑ c, Pi.single c (v c) = v := by
  funext j
  rw [Finset.sum_apply]
  simp [Pi.single_apply]

/-- A partial derivative is the Fréchet derivative on a basis vector. -/
lemma pderiv_eq_fderiv_single {F : (Fin N → ℝ) → ℝ} {F' : (Fin N → ℝ) →L[ℝ] ℝ}
    {z : Fin N → ℝ} (hF : HasFDerivAt F F' z) (i : Fin N) :
    pderiv i F z = F' (Pi.single i 1) := by
  unfold pderiv
  exact (hF.comp_hasDerivAt_of_eq _ (hasDerivAt_update z i) (by simp)).deriv

/-- A continuous linear functional is determined by its values on the basis. -/
lemma clm_apply_eq_sum {F' : (Fin N → ℝ) →L[ℝ] ℝ} (v : Fin N → ℝ) :
    F' v = ∑ c, v c * F' (Pi.single c 1) := by
  conv_lhs => rw [← sum_pi_single_self v]
  rw [map_sum]
  refine Finset.sum_congr rfl fun c _ => ?_
  have hs : Pi.single c (v c) = v c • Pi.single c (1 : ℝ) := by
    funext j
    by_cases h : j = c <;> simp [h]
  rw [hs, map_smul]
  simp [smul_eq_mul]

/-- **The chain rule for coordinate partial derivatives.**

`v` is the velocity of the image curve, whose components `v c` are the Jacobian
entries `∂_k ψ^c (x)` — see `pderiv_comp_jacobian` for that identification. -/
theorem pderiv_comp {F : (Fin N → ℝ) → ℝ} {F' : (Fin N → ℝ) →L[ℝ] ℝ}
    {ψ : (Fin N → ℝ) → (Fin N → ℝ)} {x : Fin N → ℝ} {v : Fin N → ℝ} (k : Fin N)
    (hF : HasFDerivAt F F' (ψ x))
    (hψ : HasDerivAt (fun t => ψ (Function.update x k t)) v (x k)) :
    pderiv k (fun y => F (ψ y)) x = ∑ c, pderiv c F (ψ x) * v c := by
  have hcomp : pderiv k (fun y => F (ψ y)) x = F' v := by
    unfold pderiv
    exact (hF.comp_hasDerivAt_of_eq _ hψ (by simp)).deriv
  rw [hcomp, clm_apply_eq_sum v]
  refine Finset.sum_congr rfl fun c _ => ?_
  rw [pderiv_eq_fderiv_single hF c]
  ring

/-- The velocity components of the image curve are the Jacobian entries. -/
lemma pderiv_comp_jacobian {ψ : (Fin N → ℝ) → (Fin N → ℝ)} {x : Fin N → ℝ}
    {v : Fin N → ℝ} (k : Fin N)
    (hψ : HasDerivAt (fun t => ψ (Function.update x k t)) v (x k)) (c : Fin N) :
    v c = pderiv k (fun y => ψ y c) x := by
  unfold pderiv
  exact ((hasDerivAt_pi.mp hψ) c).deriv.symm

end Chain

section Compat

variable {N : ℕ} {g ginv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ} {x : Fin N → ℝ}

/-- Contracting the inverse metric against the metric collapses an index. -/
private lemma contract_ginv_g
    (hg : ∀ y i j, g y i j = g y j i)
    (hginvsymm : ∀ m l, ginv x m l = ginv x l m)
    (hinv : ∀ m l, ∑ k, ginv x m k * g x l k = if m = l then 1 else 0)
    (p : Fin N → ℝ) (j : Fin N) :
    ∑ l, (∑ m, ginv x l m * p m) * g x l j = p j := by
  have hswap : ∀ l : Fin N, (∑ m, ginv x l m * p m) * g x l j
      = ∑ m, p m * (ginv x m l * g x j l) := by
    intro l
    rw [Finset.sum_mul]
    refine Finset.sum_congr rfl fun m _ => ?_
    rw [hginvsymm l m, hg x l j]
    ring
  rw [Finset.sum_congr rfl fun l _ => hswap l, Finset.sum_comm]
  have hcol : ∀ m : Fin N, (∑ l, p m * (ginv x m l * g x j l))
      = p m * (if m = j then 1 else 0) := by
    intro m
    rw [← Finset.mul_sum, hinv m j]
  rw [Finset.sum_congr rfl fun m _ => hcol m]
  simp

/-- **The Levi-Civita connection is metric compatible.**

Together with `christoffel_symm` this is the existence half of the
characterisation whose uniqueness half is `christoffel_unique`. -/
theorem christoffel_metric_compatible
    (hg : ∀ y i j, g y i j = g y j i)
    (hginvsymm : ∀ m l, ginv x m l = ginv x l m)
    (hinv : ∀ m l, ∑ k, ginv x m k * g x l k = if m = l then 1 else 0)
    (k i j : Fin N) :
    pderiv k (fun y => g y i j) x
      = ∑ l, (christoffel g ginv x l k i * g x l j
              + christoffel g ginv x l k j * g x i l) := by
  -- abbreviations for the three first-derivative combinations
  set q : Fin N → ℝ := fun m =>
    pderiv k (fun y => g y i m) x + pderiv i (fun y => g y k m) x
      - pderiv m (fun y => g y k i) x with hq
  set r : Fin N → ℝ := fun m =>
    pderiv k (fun y => g y j m) x + pderiv j (fun y => g y k m) x
      - pderiv m (fun y => g y k j) x with hr
  have hfirst : ∑ l, christoffel g ginv x l k i * g x l j = q j / 2 := by
    have hexp : ∀ l : Fin N, christoffel g ginv x l k i * g x l j
        = ((∑ m, ginv x l m * q m) * g x l j) / 2 := by
      intro l; rw [christoffel]; ring
    rw [Finset.sum_congr rfl fun l _ => hexp l, ← Finset.sum_div,
      contract_ginv_g hg hginvsymm hinv q j]
  have hsecond : ∑ l, christoffel g ginv x l k j * g x i l = r i / 2 := by
    have hexp : ∀ l : Fin N, christoffel g ginv x l k j * g x i l
        = ((∑ m, ginv x l m * r m) * g x l i) / 2 := by
      intro l; rw [christoffel, hg x i l]; ring
    rw [Finset.sum_congr rfl fun l _ => hexp l, ← Finset.sum_div,
      contract_ginv_g hg hginvsymm hinv r i]
  rw [Finset.sum_add_distrib, hfirst, hsecond, hq, hr]
  -- `g i j` and `g j i` are the same function, so their derivatives agree
  have hsym : (fun y => g y j i) = (fun y => g y i j) := funext fun y => hg y j i
  simp only []
  rw [hsym]
  ring

end Compat

section Pullback

variable {N : ℕ}

/-- Pullback metric `h_ij = g_ab (ψ x) J^a_i J^b_j`, i.e. `Jᵀ (g∘ψ) J`. -/
noncomputable def pullbackMetric (g : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ)
    (ψ : (Fin N → ℝ) → (Fin N → ℝ)) (J : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ)
    (x : Fin N → ℝ) : Matrix (Fin N) (Fin N) ℝ :=
  Matrix.of fun i j => ∑ a, ∑ b, g (ψ x) a b * J x a i * J x b j

/-- Pullback of the inverse metric, `J⁻¹ ginv (J⁻¹)ᵀ`. -/
noncomputable def pullbackMetricInv (ginv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ)
    (ψ : (Fin N → ℝ) → (Fin N → ℝ)) (Jinv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ)
    (x : Fin N → ℝ) : Matrix (Fin N) (Fin N) ℝ :=
  Matrix.of fun i j => ∑ a, ∑ b, ginv (ψ x) a b * Jinv x i a * Jinv x j b

variable {g ginv J Jinv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
  {ψ : (Fin N → ℝ) → (Fin N → ℝ)} {x : Fin N → ℝ}

/-- The pullback metric is symmetric when the metric is. -/
theorem pullbackMetric_symm (hg : ∀ y i j, g y i j = g y j i) (i j : Fin N) :
    pullbackMetric g ψ J x i j = pullbackMetric g ψ J x j i := by
  unfold pullbackMetric
  simp only [Matrix.of_apply]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun b _ => ?_
  rw [hg (ψ x) b a]
  ring

/-- **The pullback inverse really inverts the pullback metric.**

Pure index algebra: the Jacobian relations collapse the middle, then the
metric relation collapses the rest. -/
theorem pullbackMetricInv_mul
    (hginv : ∀ m l, ∑ k, ginv (ψ x) m k * g (ψ x) l k = if m = l then 1 else 0)
    (hJK : ∀ a b, ∑ i, J x a i * Jinv x i b = if a = b then 1 else 0)
    (hKJ : ∀ i j, ∑ a, Jinv x i a * J x a j = if i = j then 1 else 0)
    (m l : Fin N) :
    ∑ k, pullbackMetricInv ginv ψ Jinv x m k * pullbackMetric g ψ J x l k
      = if m = l then 1 else 0 := by
  unfold pullbackMetricInv pullbackMetric
  simp only [Matrix.of_apply]
  -- expand the product of the two double sums into a single quadruple sum
  have step1 : ∀ k : Fin N,
      (∑ a, ∑ b, ginv (ψ x) a b * Jinv x m a * Jinv x k b)
        * (∑ c, ∑ d, g (ψ x) c d * J x c l * J x d k)
        = ∑ a, ∑ b, ∑ c, ∑ d,
            ginv (ψ x) a b * Jinv x m a * g (ψ x) c d * J x c l
              * (Jinv x k b * J x d k) := by
    intro k
    rw [Finset.sum_mul]
    refine Finset.sum_congr rfl fun a _ => ?_
    rw [Finset.sum_mul]
    refine Finset.sum_congr rfl fun b _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun c _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun d _ => ?_
    ring
  rw [Finset.sum_congr rfl fun k _ => step1 k]
  -- move the sum over `k` inside, where it meets the Jacobian relation
  have step2 :
      (∑ k, ∑ a, ∑ b, ∑ c, ∑ d,
          ginv (ψ x) a b * Jinv x m a * g (ψ x) c d * J x c l * (Jinv x k b * J x d k))
        = ∑ a, ∑ b, ∑ c, ∑ d,
            ginv (ψ x) a b * Jinv x m a * g (ψ x) c d * J x c l
              * (∑ k, J x d k * Jinv x k b) := by
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun a _ => ?_
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun b _ => ?_
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun c _ => ?_
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun d _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun k _ => by ring
  rw [step2]
  simp only [hJK]
  -- the `d = b` delta collapses one sum
  have step3 : ∀ a b c : Fin N,
      (∑ d, ginv (ψ x) a b * Jinv x m a * g (ψ x) c d * J x c l * (if d = b then 1 else 0))
        = ginv (ψ x) a b * Jinv x m a * g (ψ x) c b * J x c l := by
    intro a b c
    simp
  rw [Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun b _ =>
    Finset.sum_congr rfl fun c _ => step3 a b c]
  -- now the metric relation collapses `b`
  have step4 : ∀ a c : Fin N,
      (∑ b, ginv (ψ x) a b * Jinv x m a * g (ψ x) c b * J x c l)
        = (if a = c then 1 else 0) * Jinv x m a * J x c l := by
    intro a c
    rw [← hginv a c]
    rw [Finset.sum_mul, Finset.sum_mul]
    refine Finset.sum_congr rfl fun b _ => by ring
  -- the goal has the order (a, b, c); step4 sums over `b`, so swap the inner two
  rw [Finset.sum_congr rfl fun a _ => Finset.sum_comm]
  rw [Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun c _ => step4 a c]
  have step5 : ∀ a : Fin N,
      (∑ c, (if a = c then 1 else 0) * Jinv x m a * J x c l) = Jinv x m a * J x a l := by
    intro a; simp
  rw [Finset.sum_congr rfl fun a _ => step5 a]
  exact hKJ m l

end Pullback

/-! ## Step A: differentiating the pullback metric -/

section StepA

variable {N : ℕ}

/-- A finite sum of coordinate-differentiable functions is coordinate-differentiable. -/
lemma PDiffAt.finsum {i : Fin N} {F : Fin N → (Fin N → ℝ) → ℝ} {x : Fin N → ℝ}
    (h : ∀ l, PDiffAt i (F l) x) : PDiffAt i (fun y => ∑ l, F l y) x :=
  (HasDerivAt.fun_sum (fun l _ => (h l).hasDerivAt)).differentiableAt

/-- Leibniz for a triple product. -/
lemma pderiv_mul3 {i : Fin N} {A B C : (Fin N → ℝ) → ℝ} {x : Fin N → ℝ}
    (hA : PDiffAt i A x) (hB : PDiffAt i B x) (hC : PDiffAt i C x) :
    pderiv i (fun y => A y * B y * C y) x
      = pderiv i A x * B x * C x + A x * pderiv i B x * C x
        + A x * B x * pderiv i C x := by
  rw [pderiv_mul (A := fun y => A y * B y) (B := C) (hA.mul hB) hC,
    pderiv_mul hA hB]
  ring

variable {g J : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
  {ψ : (Fin N → ℝ) → (Fin N → ℝ)} {x v : Fin N → ℝ}
  {G : Fin N → Fin N → ((Fin N → ℝ) →L[ℝ] ℝ)}

/-- **Derivative of the pullback metric.**

The first summand is the chain-rule term, the other two are the Jacobian terms. -/
theorem pderiv_pullbackMetric
    (hgF : ∀ a b, HasFDerivAt (fun z => g z a b) (G a b) (ψ x))
    (hψd : HasDerivAt (fun t => ψ (Function.update x k t)) v (x k))
    (hJv : ∀ c, J x c k = v c)
    (hgd : ∀ a b, PDiffAt k (fun y => g (ψ y) a b) x)
    (hJd : ∀ a i, PDiffAt k (fun y => J y a i) x)
    (i j : Fin N) :
    pderiv k (fun y => pullbackMetric g ψ J y i j) x
      = ∑ a, ∑ b,
          ((∑ c, pderiv c (fun z => g z a b) (ψ x) * J x c k) * J x a i * J x b j
            + g (ψ x) a b * pderiv k (fun y => J y a i) x * J x b j
            + g (ψ x) a b * J x a i * pderiv k (fun y => J y b j) x) := by
  have hterm : ∀ a b : Fin N,
      PDiffAt k (fun y => g (ψ y) a b * J y a i * J y b j) x :=
    fun a b => ((hgd a b).mul (hJd a i)).mul (hJd b j)
  -- differentiate through the two sums
  have hexpand : pderiv k (fun y => pullbackMetric g ψ J y i j) x
      = ∑ a, ∑ b, pderiv k (fun y => g (ψ y) a b * J y a i * J y b j) x := by
    unfold pullbackMetric
    simp only [Matrix.of_apply]
    rw [pderiv_finsum (fun a => PDiffAt.finsum (fun b => hterm a b))]
    exact Finset.sum_congr rfl fun a _ => pderiv_finsum (fun b => hterm a b)
  rw [hexpand]
  refine Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun b _ => ?_
  rw [pderiv_mul3 (hgd a b) (hJd a i) (hJd b j)]
  -- the chain rule replaces the first factor
  have hchain : pderiv k (fun y => g (ψ y) a b) x
      = ∑ c, pderiv c (fun z => g z a b) (ψ x) * J x c k := by
    rw [pderiv_comp k (hgF a b) hψd]
    exact Finset.sum_congr rfl fun c _ => by rw [hJv c]
  rw [hchain]

end StepA

/-! ## Step B: the candidate connection and its contraction -/

section StepB

variable {N : ℕ} {g ginv J Jinv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
  {ψ : (Fin N → ℝ) → (Fin N → ℝ)} {x : Fin N → ℝ}

/-- The candidate transformed connection,
`Γ̃^k_ij = (J⁻¹)^k_c (Γ[g]^c_ab J^a_i J^b_j + ∂_i J^c_j)`. -/
noncomputable def pullbackChristoffel
    (g ginv J Jinv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ)
    (ψ : (Fin N → ℝ) → (Fin N → ℝ)) (x : Fin N → ℝ) (k i j : Fin N) : ℝ :=
  ∑ c, Jinv x k c *
    ((∑ a, ∑ b, christoffel g ginv (ψ x) c a b * J x a i * J x b j)
      + pderiv i (fun y => J y c j) x)

/-- The candidate is symmetric in its lower indices: torsion-freeness.  The
second hypothesis is Clairaut for `ψ`, since `J^c_j = ∂_j ψ^c`. -/
theorem pullbackChristoffel_symm
    (hg : ∀ y i j, g y i j = g y j i)
    (hJsymm : ∀ c i j, pderiv i (fun y => J y c j) x = pderiv j (fun y => J y c i) x)
    (k i j : Fin N) :
    pullbackChristoffel g ginv J Jinv ψ x k i j
      = pullbackChristoffel g ginv J Jinv ψ x k j i := by
  unfold pullbackChristoffel
  refine Finset.sum_congr rfl fun c _ => ?_
  rw [hJsymm c i j]
  congr 2
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun b _ => ?_
  rw [christoffel_symm g ginv hg (ψ x) c b a]
  ring

/-- **Pairing the candidate with the pullback metric removes `J⁻¹`.** -/
theorem contract_pullback_metric
    (hJK : ∀ a b, ∑ i, J x a i * Jinv x i b = if a = b then 1 else 0)
    (p : Fin N → ℝ) (j : Fin N) :
    (∑ l, (∑ c, Jinv x l c * p c) * pullbackMetric g ψ J x l j)
      = ∑ c, p c * ∑ e, g (ψ x) c e * J x e j := by
  unfold pullbackMetric
  simp only [Matrix.of_apply]
  have step1 : ∀ l : Fin N,
      (∑ c, Jinv x l c * p c) * (∑ d, ∑ e, g (ψ x) d e * J x d l * J x e j)
        = ∑ c, ∑ d, ∑ e,
            p c * (g (ψ x) d e * J x e j) * (J x d l * Jinv x l c) := by
    intro l
    rw [Finset.sum_mul]
    refine Finset.sum_congr rfl fun c _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun d _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun e _ => by ring
  rw [Finset.sum_congr rfl fun l _ => step1 l]
  have step2 :
      (∑ l, ∑ c, ∑ d, ∑ e,
          p c * (g (ψ x) d e * J x e j) * (J x d l * Jinv x l c))
        = ∑ c, ∑ d, ∑ e,
            p c * (g (ψ x) d e * J x e j) * (∑ l, J x d l * Jinv x l c) := by
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun c _ => ?_
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun d _ => ?_
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun e _ => ?_
    rw [Finset.mul_sum]
  rw [step2]
  simp only [hJK]
  have step3 : ∀ c : Fin N,
      (∑ d, ∑ e, p c * (g (ψ x) d e * J x e j) * (if d = c then 1 else 0))
        = ∑ e, p c * (g (ψ x) c e * J x e j) := by
    intro c
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun e _ => ?_
    simp
  rw [Finset.sum_congr rfl fun c _ => step3 c]
  refine Finset.sum_congr rfl fun c _ => ?_
  rw [Finset.mul_sum]

end StepB

end BryantVerification
