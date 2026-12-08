import BryantVerification.CovarianceTransfer

/-!
# The rotationally symmetric metric in one global Cartesian chart

`g_ij(x) = A(|x|²) δ_ij + B(|x|²) x_i x_j`, with the normalisation
`A(s) + s·B(s) = 1` — which says exactly that `r = |x|` is arclength.

This chart has no coordinate singularity anywhere, the origin included: at
`x = 0` the normalisation forces `A(0) = 1`, so `g(0) = δ`.  The smoothness
condition at the tip is carried by `A` and `B` being functions of `s = |x|²`
rather than of `r`.

Two facts are proved here.  First, the inverse is explicit — the
Sherman–Morrison denominator collapses to `1` by the normalisation.  Second,
orthogonal maps are isometries of this metric and their `PullbackData` is
cheap, because a linear map has a constant Jacobian and every `∂J` term dies.
-/

namespace BryantVerification
namespace CartesianChart

open Finset

variable {N : ℕ}

/-- `|x|²`. -/
noncomputable def sq (x : Fin N → ℝ) : ℝ := ∑ i, x i * x i

/-- `g_ij = A(|x|²) δ_ij + B(|x|²) x_i x_j`. -/
noncomputable def gCart (A B : ℝ → ℝ) (x : Fin N → ℝ) : Matrix (Fin N) (Fin N) ℝ :=
  Matrix.of fun i j => A (sq x) * (if i = j then 1 else 0) + B (sq x) * (x i * x j)

/-- `g⁻¹_ij = (δ_ij − B(|x|²) x_i x_j) / A(|x|²)`. -/
noncomputable def ginvCart (A B : ℝ → ℝ) (x : Fin N → ℝ) : Matrix (Fin N) (Fin N) ℝ :=
  Matrix.of fun i j =>
    (1 / A (sq x)) * ((if i = j then 1 else 0) - B (sq x) * (x i * x j))

/-! ## The chart is nondegenerate -/

lemma gCart_symm (A B : ℝ → ℝ) (x : Fin N → ℝ) (i j : Fin N) :
    gCart A B x i j = gCart A B x j i := by
  simp only [gCart, Matrix.of_apply]
  by_cases h : i = j
  · rw [h]
  · rw [ite_eq_right h, ite_eq_right (Ne.symm h)]
    ring

lemma ginvCart_symm (A B : ℝ → ℝ) (x : Fin N → ℝ) (i j : Fin N) :
    ginvCart A B x i j = ginvCart A B x j i := by
  simp only [ginvCart, Matrix.of_apply]
  by_cases h : i = j
  · rw [h]
  · rw [ite_eq_right h, ite_eq_right (Ne.symm h)]
    ring

/-- **The inverse is explicit.** The normalisation `A + sB = 1` collapses the
Sherman–Morrison denominator, so only `A ≠ 0` is needed. -/
lemma ginvCart_mul_gCart (A B : ℝ → ℝ) (x : Fin N → ℝ)
    (hA : A (sq x) ≠ 0) (hnorm : A (sq x) + sq x * B (sq x) = 1) (m l : Fin N) :
    ∑ c, ginvCart A B x m c * gCart A B x l c = if m = l then 1 else 0 := by
  have hterm : ∀ c : Fin N,
      ginvCart A B x m c * gCart A B x l c
        = (1 / A (sq x)) *
            ((if m = c then 1 else 0) * (A (sq x) * (if l = c then 1 else 0))
              + (if m = c then 1 else 0) * (B (sq x) * (x l * x c))
              - B (sq x) * (x m * x c) * (A (sq x) * (if l = c then 1 else 0))
              - B (sq x) * (x m * x c) * (B (sq x) * (x l * x c))) := by
    intro c
    simp only [ginvCart, gCart, Matrix.of_apply]
    ring
  rw [Finset.sum_congr rfl fun c _ => hterm c, ← Finset.mul_sum]
  have h1 : (∑ c, (if m = c then 1 else 0) * (A (sq x) * (if l = c then 1 else 0)))
      = A (sq x) * (if m = l then 1 else 0) := by
    rw [Finset.sum_eq_single m]
    · by_cases h : m = l
      · subst h; simp
      · rw [ite_eq_right (Ne.symm h), ite_eq_right h]; ring
    · intro b _ hb
      rw [ite_eq_right (Ne.symm hb)]
      ring
    · intro hm
      exact absurd (Finset.mem_univ m) hm
  have h2 : (∑ c, (if m = c then 1 else 0) * (B (sq x) * (x l * x c)))
      = B (sq x) * (x l * x m) := by
    rw [Finset.sum_eq_single m]
    · simp
    · intro b _ hb
      rw [ite_eq_right (Ne.symm hb)]
      ring
    · intro hm
      exact absurd (Finset.mem_univ m) hm
  have h3 : (∑ c, B (sq x) * (x m * x c) * (A (sq x) * (if l = c then 1 else 0)))
      = B (sq x) * A (sq x) * (x m * x l) := by
    rw [Finset.sum_eq_single l]
    · simp; ring
    · intro b _ hb
      rw [ite_eq_right (Ne.symm hb)]
      ring
    · intro hm
      exact absurd (Finset.mem_univ l) hm
  have h4 : (∑ c, B (sq x) * (x m * x c) * (B (sq x) * (x l * x c)))
      = B (sq x) * B (sq x) * (x m * x l) * sq x := by
    unfold sq
    rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun c _ => by ring
  rw [Finset.sum_sub_distrib, Finset.sum_sub_distrib, Finset.sum_add_distrib, h1, h2, h3, h4]
  have hcollapse : B (sq x) * (x l * x m) - B (sq x) * A (sq x) * (x m * x l)
      - B (sq x) * B (sq x) * (x m * x l) * sq x
      = B (sq x) * (x m * x l) * (1 - A (sq x) - sq x * B (sq x)) := by
    ring
  rw [show A (sq x) * (if m = l then 1 else 0) + B (sq x) * (x l * x m)
        - B (sq x) * A (sq x) * (x m * x l)
        - B (sq x) * B (sq x) * (x m * x l) * sq x
      = A (sq x) * (if m = l then 1 else 0)
        + (B (sq x) * (x l * x m) - B (sq x) * A (sq x) * (x m * x l)
           - B (sq x) * B (sq x) * (x m * x l) * sq x) from by ring, hcollapse]
  have hzero : 1 - A (sq x) - sq x * B (sq x) = 0 := by
    rw [← hnorm]; ring
  rw [hzero, mul_zero, add_zero]
  field_simp

/-- At the origin the normalisation forces `g = δ`: the chart is regular at the
tip, which is where polar coordinates fail. -/
lemma gCart_at_zero (A B : ℝ → ℝ) (hnorm : A (sq (0 : Fin N → ℝ))
      + sq (0 : Fin N → ℝ) * B (sq (0 : Fin N → ℝ)) = 1) (i j : Fin N) :
    gCart A B (fun _ => 0) i j = if i = j then 1 else 0 := by
  have hs : sq (fun _ : Fin N => (0 : ℝ)) = 0 := by
    unfold sq; simp
  have hs0 : (0 : Fin N → ℝ) = fun _ => 0 := rfl
  rw [hs0] at hnorm
  rw [hs] at hnorm
  simp only [gCart, Matrix.of_apply, hs]
  have hA : A 0 = 1 := by linarith [hnorm]
  rw [hA]
  ring

/-! ## Orthogonal maps -/

variable {Q : Matrix (Fin N) (Fin N) ℝ}

/-- A linear map, written so that its Jacobian is the constant matrix `Q`. -/
noncomputable def orthoMap (Q : Matrix (Fin N) (Fin N) ℝ) (x : Fin N → ℝ) : Fin N → ℝ :=
  fun i => ∑ j, Q i j * x j

/-- Contracting `Qx` against a column of `Q` returns `x`. -/
lemma ortho_contract (hQtQ : ∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0)
    (x : Fin N → ℝ) (i : Fin N) :
    ∑ a, orthoMap Q x a * Q a i = x i := by
  have hexp : ∀ a : Fin N, orthoMap Q x a * Q a i = ∑ k, x k * (Q a k * Q a i) := by
    intro a
    simp only [orthoMap]
    rw [Finset.sum_mul]
    exact Finset.sum_congr rfl fun k _ => by ring
  rw [Finset.sum_congr rfl fun a _ => hexp a, Finset.sum_comm]
  have hin : ∀ k : Fin N, (∑ a, x k * (Q a k * Q a i)) = x k * (if k = i then 1 else 0) := by
    intro k
    rw [← Finset.mul_sum, hQtQ k i]
  rw [Finset.sum_congr rfl fun k _ => hin k]
  simp

lemma ortho_sq (hQtQ : ∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0)
    (x : Fin N → ℝ) : sq (orthoMap Q x) = sq x := by
  unfold sq
  have hexp : ∀ a : Fin N, orthoMap Q x a * orthoMap Q x a
      = orthoMap Q x a * ∑ k, Q a k * x k := fun _ => rfl
  have hstep : (∑ a, orthoMap Q x a * orthoMap Q x a)
      = ∑ k, (∑ a, orthoMap Q x a * Q a k) * x k := by
    rw [Finset.sum_congr rfl fun a _ => hexp a]
    have h : ∀ a : Fin N, orthoMap Q x a * (∑ k, Q a k * x k)
        = ∑ k, orthoMap Q x a * Q a k * x k := by
      intro a
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun k _ => by ring
    rw [Finset.sum_congr rfl fun a _ => h a, Finset.sum_comm]
    exact Finset.sum_congr rfl fun k _ => by rw [Finset.sum_mul]
  rw [hstep]
  exact Finset.sum_congr rfl fun k _ => by rw [ortho_contract hQtQ x k]

/-- The single algebraic step behind both invariance statements: a matrix of the
shape `u·δ + v·x⊗x` is carried to itself by an orthogonal substitution. -/
lemma ortho_quadratic_congr (hQtQ : ∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0)
    (u v : ℝ) (x : Fin N → ℝ) (i j : Fin N) :
    (∑ a, ∑ b, (u * (if a = b then 1 else 0)
        + v * (orthoMap Q x a * orthoMap Q x b)) * Q a i * Q b j)
      = u * (if i = j then 1 else 0) + v * (x i * x j) := by
  have hsplit : ∀ a b : Fin N,
      (u * (if a = b then 1 else 0) + v * (orthoMap Q x a * orthoMap Q x b)) * Q a i * Q b j
        = u * ((if a = b then 1 else 0) * (Q a i * Q b j))
          + v * ((orthoMap Q x a * Q a i) * (orthoMap Q x b * Q b j)) := by
    intro a b
    ring
  rw [Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun b _ => hsplit a b]
  rw [Finset.sum_congr rfl fun a _ => Finset.sum_add_distrib, Finset.sum_add_distrib]
  congr 1
  · have hdiag : ∀ a : Fin N,
        (∑ b, u * ((if a = b then 1 else 0) * (Q a i * Q b j)))
          = u * (Q a i * Q a j) := by
      intro a
      rw [Finset.sum_eq_single a]
      · simp
      · intro b _ hb
        rw [ite_eq_right (Ne.symm hb)]
        ring
      · intro ha
        exact absurd (Finset.mem_univ a) ha
    rw [Finset.sum_congr rfl fun a _ => hdiag a, ← Finset.mul_sum, hQtQ i j]
  · have hfac : ∀ a : Fin N,
        (∑ b, v * ((orthoMap Q x a * Q a i) * (orthoMap Q x b * Q b j)))
          = v * ((orthoMap Q x a * Q a i) * ∑ b, orthoMap Q x b * Q b j) := by
      intro a
      rw [Finset.mul_sum, Finset.mul_sum]
    rw [Finset.sum_congr rfl fun a _ => hfac a, ortho_contract hQtQ x j]
    have hfac2 : ∀ a : Fin N,
        v * ((orthoMap Q x a * Q a i) * x j) = (orthoMap Q x a * Q a i) * (v * x j) := by
      intro a; ring
    rw [Finset.sum_congr rfl fun a _ => hfac2 a, ← Finset.sum_mul,
      ortho_contract hQtQ x i]
    ring

/-- **Orthogonal maps are isometries of the Cartesian metric.** -/
theorem gCart_ortho_invariant (A B : ℝ → ℝ)
    (hQtQ : ∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) :
    pullbackMetric (gCart A B) (orthoMap Q) (fun _ => Q) = gCart A B := by
  funext x
  ext i j
  simp only [pullbackMetric, gCart, Matrix.of_apply]
  rw [ortho_sq hQtQ x]
  exact ortho_quadratic_congr hQtQ (A (sq x)) (B (sq x)) x i j

/-- The same for the inverse metric. -/
theorem ginvCart_ortho_invariant (A B : ℝ → ℝ)
    (hQtQ : ∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) :
    pullbackMetricInv (ginvCart A B) (orthoMap Q) (fun _ => Matrix.of fun i j => Q j i)
      = ginvCart A B := by
  funext x
  ext i j
  simp only [pullbackMetricInv, ginvCart, Matrix.of_apply]
  rw [ortho_sq hQtQ x]
  have hshape : ∀ a b : Fin N,
      (1 / A (sq x)) * ((if a = b then 1 else 0)
          - B (sq x) * (orthoMap Q x a * orthoMap Q x b)) * Q a i * Q b j
        = ((1 / A (sq x)) * (if a = b then 1 else 0)
            + (-(B (sq x) / A (sq x))) * (orthoMap Q x a * orthoMap Q x b)) * Q a i * Q b j := by
    intro a b
    field_simp
    ring
  rw [Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun b _ => hshape a b,
    ortho_quadratic_congr hQtQ (1 / A (sq x)) (-(B (sq x) / A (sq x))) x i j]
  field_simp
  ring

/-! ## `PullbackData` for an orthogonal map -/

lemma orthoMap_hasDerivAt (y : Fin N → ℝ) (m : Fin N) :
    HasDerivAt (fun t => orthoMap Q (Function.update y m t)) (fun c => Q c m) (y m) := by
  rw [hasDerivAt_pi]
  intro i
  have h : (fun t => orthoMap Q (Function.update y m t) i)
      = fun t => Q i m * t + ∑ j ∈ Finset.univ.erase m, Q i j * y j := by
    funext t
    simp only [orthoMap]
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ m), Function.update_self]
    congr 1
    exact Finset.sum_congr rfl fun j hj => by
      rw [Function.update_of_ne (Finset.ne_of_mem_erase hj) _ _]
  rw [h]
  simpa using ((hasDerivAt_id (y m)).const_mul (Q i m)).add_const
    (∑ j ∈ Finset.univ.erase m, Q i j * y j)

/-- **`PullbackData` for an orthogonal map.** Every Jacobian-side field is
discharged here: a linear map has a constant Jacobian, so all `∂J` terms
vanish. Only the metric-side fields remain, and they are supplied. -/
theorem ortho_pullbackData
    {g ginv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    {Gd : (Fin N → ℝ) → Fin N → Fin N → ((Fin N → ℝ) →L[ℝ] ℝ)}
    (hQQt : ∀ a b, ∑ c, Q a c * Q b c = if a = b then 1 else 0)
    (hQtQ : ∀ a b, ∑ c, Q c a * Q c b = if a = b then 1 else 0)
    (hgsymm : ∀ y a b, g y a b = g y b a)
    (hginvsymm : ∀ y m l, ginv (orthoMap Q y) m l = ginv (orthoMap Q y) l m)
    (hginvmul : ∀ y m l, ∑ c, ginv (orthoMap Q y) m c * g (orthoMap Q y) l c
      = if m = l then 1 else 0)
    (hgF : ∀ y a b, HasFDerivAt (fun z => g z a b) (Gd y a b) (orthoMap Q y))
    (hgd : ∀ y m a b, PDiffAt m (fun z => g (orthoMap Q z) a b) y) :
    PullbackData g ginv (fun _ => Q) (fun _ => Matrix.of fun i j => Q j i)
      (orthoMap Q) Gd (fun _ m c => Q c m) where
  gsymm := hgsymm
  ginvsymm := hginvsymm
  ginvmul := hginvmul
  jk := fun _ a b => hQQt a b
  kj := fun _ a b => hQtQ a b
  gF := hgF
  psi := fun y m => orthoMap_hasDerivAt y m
  jv := fun _ _ _ => rfl
  gd := hgd
  jd := fun _ _ a c => differentiableAt_const (Q a c)
  jsymm := fun _ c a b => by
    have h1 : pderiv a (fun _ : Fin N → ℝ => Q c b) = fun _ => 0 := by
      funext z
      simp [pderiv]
    have h2 : pderiv b (fun _ : Fin N → ℝ => Q c a) = fun _ => 0 := by
      funext z
      simp [pderiv]
    simp only [h1, h2]

/-! ## Transfer of the soliton equation by an orthogonal map -/

/-- The `pbRaw` side condition follows from differentiability of the connection:
the Jacobian is constant, so its derivative term drops out. -/
lemma ortho_pbRaw_pdiff
    {g ginv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ} {x : Fin N → ℝ}
    (hGamd : ∀ m c a b, PDiffAt m (fun y => christoffel g ginv (orthoMap Q y) c a b) x)
    (m c i j : Fin N) :
    PDiffAt m (fun y => pbRaw g ginv (fun _ => Q) (orthoMap Q) y c i j) x := by
  have hrw : (fun y => pbRaw g ginv (fun _ => Q) (orthoMap Q) y c i j)
      = fun y => ∑ a, ∑ b, christoffel g ginv (orthoMap Q y) c a b * Q a i * Q b j := by
    funext y
    unfold pbRaw
    have hz : pderiv i (fun _ : Fin N → ℝ => Q c j) y = 0 := by simp [pderiv]
    rw [hz, add_zero]
  rw [hrw]
  refine PDiffAt.finsum (fun a => PDiffAt.finsum (fun b => ?_))
  exact PDiffAt.mul (PDiffAt.mul (hGamd m c a b) (differentiableAt_const (Q a i)))
    (differentiableAt_const (Q b j))

/-- **The soliton equation transfers along an orthogonal map.**

For a metric and a potential invariant under `Q`, the equation at `Qx` gives the
equation at `x`.  Every Jacobian-side condition is discharged inside; what is
left are the regularity hypotheses on the metric and the potential themselves. -/
theorem soliton_ortho_transfer
    {g ginv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    {Gd : (Fin N → ℝ) → Fin N → Fin N → ((Fin N → ℝ) →L[ℝ] ℝ)}
    {GamD : Fin N → Fin N → Fin N → ((Fin N → ℝ) →L[ℝ] ℝ)}
    {f : (Fin N → ℝ) → ℝ} {x : Fin N → ℝ}
    {fD : (Fin N → ℝ) → ((Fin N → ℝ) →L[ℝ] ℝ)} {fD2 : Fin N → ((Fin N → ℝ) →L[ℝ] ℝ)}
    (hQQt : ∀ a b, ∑ c, Q a c * Q b c = if a = b then 1 else 0)
    (hQtQ : ∀ a b, ∑ c, Q c a * Q c b = if a = b then 1 else 0)
    (hgpull : pullbackMetric g (orthoMap Q) (fun _ => Q) = g)
    (hginvpull : pullbackMetricInv ginv (orthoMap Q)
      (fun _ => Matrix.of fun i j => Q j i) = ginv)
    (hfinv : (fun z => f (orthoMap Q z)) = f)
    (hgsymm : ∀ y a b, g y a b = g y b a)
    (hginvsymm : ∀ y m l, ginv (orthoMap Q y) m l = ginv (orthoMap Q y) l m)
    (hginvmul : ∀ y m l, ∑ c, ginv (orthoMap Q y) m c * g (orthoMap Q y) l c
      = if m = l then 1 else 0)
    (hgF : ∀ y a b, HasFDerivAt (fun z => g z a b) (Gd y a b) (orthoMap Q y))
    (hgd : ∀ y m a b, PDiffAt m (fun z => g (orthoMap Q z) a b) y)
    (hGamF : ∀ c a b, HasFDerivAt (fun z => christoffel g ginv z c a b) (GamD c a b)
      (orthoMap Q x))
    (hGamd : ∀ m c a b, PDiffAt m (fun y => christoffel g ginv (orthoMap Q y) c a b) x)
    (hfF : ∀ y, HasFDerivAt f (fD y) (orthoMap Q y))
    (hfF2 : ∀ b, HasFDerivAt (fun z => pderiv b f z) (fD2 b) (orthoMap Q x))
    (hfd : ∀ m b, PDiffAt m (fun y => pderiv b f (orthoMap Q y)) x)
    (hsol : ∀ a b, ricci g ginv (orthoMap Q x) a b + hess g ginv f (orthoMap Q x) a b = 0)
    (σ ν : Fin N) :
    ricci g ginv x σ ν + hess g ginv f x σ ν = 0 := by
  have h := soliton_pullback (f := f)
    (ortho_pullbackData hQQt hQtQ hgsymm hginvsymm hginvmul hgF hgd)
    (fun m c i j => ortho_pbRaw_pdiff hGamd m c i j)
    (fun _ _ _ => differentiableAt_const _)
    hGamF hGamd
    (fun m c n s => by
      have hz : (fun y : Fin N → ℝ => pderiv n (fun _ : Fin N → ℝ => Q c s) y)
          = fun _ => (0 : ℝ) := by
        funext y; simp [pderiv]
      rw [hz]
      exact differentiableAt_const 0)
    (fun c s m n => by simp [pderiv])
    hfF hfF2 hfd hsol σ ν
  rw [hgpull, hginvpull, hfinv] at h
  exact h

/-- The Cartesian metric and a rotationally symmetric potential are invariant, so
the transfer applies to them. -/
theorem cart_potential_ortho_invariant (F : ℝ → ℝ)
    (hQtQ : ∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) :
    (fun z => (fun w => F (sq w)) (orthoMap Q z)) = fun w => F (sq w) := by
  funext z
  simp only []
  rw [ortho_sq hQtQ z]

end CartesianChart
end BryantVerification
