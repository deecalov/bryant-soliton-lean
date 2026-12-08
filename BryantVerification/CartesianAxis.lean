import BryantVerification.CartesianChart

/-!
# Derivatives in the Cartesian chart, and the closed form of the connection

The analytic layer here is shorter than `WarpedProfile`: `sq` is a polynomial
and the chart has no singularity, so closed forms hold at every point and no
`pderiv_congr` through a neighbourhood is needed.

The connection is stated through named coefficients `P`, `Q`, `R` rather than
through `A₁/A` directly, so that nothing downstream has to differentiate a
quotient.
-/

namespace BryantVerification
namespace CartesianChart

open Finset

variable {N : ℕ}

/-! ## Derivatives along coordinate lines -/

lemma update_ne' {i j : Fin N} (h : i ≠ j) (x : Fin N → ℝ) :
    (fun t => Function.update x i t j) = fun _ => x j :=
  funext fun _ => Function.update_of_ne (Ne.symm h) _ _

lemma pdiff_coord (i j : Fin N) (x : Fin N → ℝ) : PDiffAt i (fun y => y j) x := by
  by_cases h : i = j
  · subst h
    have hu : (fun t => Function.update x i t i) = fun t => t :=
      funext fun t => Function.update_self ..
    simp only [PDiffAt, hu]
    exact differentiableAt_id
  · simp only [PDiffAt, update_ne' h x]
    exact differentiableAt_const _

@[simp] lemma pderiv_coord (i j : Fin N) (x : Fin N → ℝ) :
    pderiv i (fun y => y j) x = if i = j then 1 else 0 := by
  by_cases h : i = j
  · subst h
    simp [pderiv]
  · simp [pderiv, update_ne' h x, h]

lemma pdiff_const' (i : Fin N) (c : ℝ) (x : Fin N → ℝ) :
    PDiffAt i (fun _ => c) x := differentiableAt_const c

@[simp] lemma pderiv_const' (i : Fin N) (c : ℝ) (x : Fin N → ℝ) :
    pderiv i (fun _ => c) x = 0 := by simp [pderiv]

/-- `|x|²` along a coordinate line. -/
lemma hasDerivAt_sq_line (x : Fin N → ℝ) (k : Fin N) :
    HasDerivAt (fun t => sq (Function.update x k t)) (2 * x k) (x k) := by
  have h : (fun t => sq (Function.update x k t))
      = fun t => t * t + ∑ i ∈ Finset.univ.erase k, x i * x i := by
    funext t
    unfold sq
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ k), Function.update_self]
    congr 1
    exact Finset.sum_congr rfl fun i hi => by
      rw [Function.update_of_ne (Finset.ne_of_mem_erase hi) _ _]
  rw [h]
  have hid : HasDerivAt (fun t : ℝ => t) 1 (x k) := hasDerivAt_id (x k)
  have hd : (2 : ℝ) * x k = 1 * x k + x k * 1 := by ring
  rw [hd]
  exact (hid.fun_mul hid).add_const _

@[simp] lemma pderiv_sq (x : Fin N → ℝ) (k : Fin N) :
    pderiv k (fun y => sq y) x = 2 * x k := (hasDerivAt_sq_line x k).deriv

lemma pdiff_sq (x : Fin N → ℝ) (k : Fin N) : PDiffAt k (fun y => sq y) x :=
  (hasDerivAt_sq_line x k).differentiableAt

/-- Chain rule for a function of `|x|²`. -/
lemma hasDerivAt_comp_sq {C C1 : ℝ → ℝ} (hC : ∀ s, HasDerivAt C (C1 s) s)
    (x : Fin N → ℝ) (k : Fin N) :
    HasDerivAt (fun t => C (sq (Function.update x k t))) (C1 (sq x) * (2 * x k)) (x k) := by
  have h1 := hasDerivAt_sq_line x k
  have h2 : HasDerivAt C (C1 (sq (Function.update x k (x k))))
      (sq (Function.update x k (x k))) := hC _
  have h3 := h2.comp (x k) h1
  rw [Function.update_eq_self] at h3
  exact h3

lemma pderiv_comp_sq {C C1 : ℝ → ℝ} (hC : ∀ s, HasDerivAt C (C1 s) s)
    (x : Fin N → ℝ) (k : Fin N) :
    pderiv k (fun y => C (sq y)) x = C1 (sq x) * (2 * x k) :=
  (hasDerivAt_comp_sq hC x k).deriv

lemma pdiff_comp_sq {C C1 : ℝ → ℝ} (hC : ∀ s, HasDerivAt C (C1 s) s)
    (x : Fin N → ℝ) (k : Fin N) : PDiffAt k (fun y => C (sq y)) x :=
  (hasDerivAt_comp_sq hC x k).differentiableAt

/-- Kronecker deltas written as `if` are symmetric; needed to make the
cancellation inside the Koszul bracket syntactic. -/
lemma ite_eq_symm (a b : Fin N) :
    (if a = b then (1 : ℝ) else 0) = if b = a then 1 else 0 := by
  by_cases h : a = b
  · rw [h]
  · rw [ite_eq_right h, ite_eq_right (Ne.symm h)]

/-! ## The derivative of the metric -/

lemma pderiv_gCart {A A1 B B1 : ℝ → ℝ} (hA : ∀ s, HasDerivAt A (A1 s) s)
    (hB : ∀ s, HasDerivAt B (B1 s) s) (x : Fin N → ℝ) (k i j : Fin N) :
    pderiv k (fun y => gCart A B y i j) x
      = A1 (sq x) * (2 * x k) * (if i = j then 1 else 0)
        + (B1 (sq x) * (2 * x k) * (x i * x j)
           + B (sq x) * ((if k = i then 1 else 0) * x j
                          + x i * (if k = j then 1 else 0))) := by
  have hrw : (fun y => gCart A B y i j)
      = fun y => A (sq y) * (if i = j then 1 else 0) + B (sq y) * (y i * y j) := rfl
  rw [hrw]
  rw [pderiv_add (PDiffAt.mul (pdiff_comp_sq hA x k) (pdiff_const' k _ x))
    (PDiffAt.mul (pdiff_comp_sq hB x k) (PDiffAt.mul (pdiff_coord k i x) (pdiff_coord k j x)))]
  rw [pderiv_mul (pdiff_comp_sq hA x k) (pdiff_const' k _ x),
    pderiv_mul (pdiff_comp_sq hB x k) (PDiffAt.mul (pdiff_coord k i x) (pdiff_coord k j x)),
    pderiv_mul (pdiff_coord k i x) (pdiff_coord k j x),
    pderiv_comp_sq hA, pderiv_comp_sq hB, pderiv_const', pderiv_coord, pderiv_coord]
  ring

/-! ## The Koszul bracket -/

lemma koszul_gCart {A A1 B B1 : ℝ → ℝ} (hA : ∀ s, HasDerivAt A (A1 s) s)
    (hB : ∀ s, HasDerivAt B (B1 s) s) (x : Fin N → ℝ) (i j l : Fin N) :
    pderiv i (fun y => gCart A B y j l) x + pderiv j (fun y => gCart A B y i l) x
        - pderiv l (fun y => gCart A B y i j) x
      = 2 * A1 (sq x) * (x i * (if j = l then 1 else 0) + x j * (if i = l then 1 else 0)
            - x l * (if i = j then 1 else 0))
        + 2 * B1 (sq x) * (x i * x j * x l)
        + 2 * B (sq x) * ((if i = j then 1 else 0) * x l) := by
  rw [pderiv_gCart hA hB, pderiv_gCart hA hB, pderiv_gCart hA hB]
  rw [ite_eq_symm l i, ite_eq_symm l j, ite_eq_symm j i]
  ring

/-! ## Elementary contractions -/

lemma sum_ite_left (F : Fin N → ℝ) (k : Fin N) :
    (∑ l, (if k = l then (1 : ℝ) else 0) * F l) = F k := by
  rw [Finset.sum_eq_single k]
  · simp
  · intro b _ hb
    rw [ite_eq_right (Ne.symm hb)]
    ring
  · intro h
    exact absurd (Finset.mem_univ k) h

lemma sum_coord_ite (x : Fin N → ℝ) (j : Fin N) :
    (∑ l, x l * (if j = l then (1 : ℝ) else 0)) = x j := by
  rw [Finset.sum_eq_single j]
  · simp
  · intro b _ hb
    rw [ite_eq_right (Ne.symm hb)]
    ring
  · intro h
    exact absurd (Finset.mem_univ j) h

lemma sum_coord_self (x : Fin N → ℝ) : (∑ l, x l * x l) = sq x := rfl

/-- Contracting the inverse metric against anything: the `δ` part picks out one
index, the rank-one part contracts to a single scalar. -/
lemma ginvCart_contract {A B : ℝ → ℝ} (x : Fin N → ℝ) (k : Fin N) (br : Fin N → ℝ) :
    (∑ l, ginvCart A B x k l * br l)
      = (1 / A (sq x)) * (br k - B (sq x) * (x k * ∑ l, x l * br l)) := by
  have hterm : ∀ l : Fin N, ginvCart A B x k l * br l
      = (1 / A (sq x)) * ((if k = l then 1 else 0) * br l)
        - (1 / A (sq x)) * (B (sq x) * (x k * (x l * br l))) := by
    intro l
    simp only [ginvCart, Matrix.of_apply]
    ring
  have h2 : (∑ l, B (sq x) * (x k * (x l * br l)))
      = B (sq x) * (x k * ∑ l, x l * br l) := by
    rw [Finset.mul_sum, Finset.mul_sum]
  rw [Finset.sum_congr rfl fun l _ => hterm l, Finset.sum_sub_distrib,
    ← Finset.mul_sum, ← Finset.mul_sum, sum_ite_left, h2]
  ring

/-! ## The algebra behind the closed form -/

/-- The whole content of the closed form, as a real-number identity. The
normalisation enters exactly once, with an explicit coefficient. -/
lemma christoffel_algebra (a a1 b b1 p q r s e m xk u : ℝ)
    (hnorm : a + s * b = 1) (hp : a * p = a1) (hq : q = b - a1)
    (hr : a * r = a * b1 - 2 * a1 * b) :
    (2 * a1 * u - 2 * a1 * (e * xk) + 2 * b1 * (m * xk) + 2 * b * (e * xk))
        - b * (xk * (2 * a1 * (2 * m - s * e) + 2 * b1 * m * s + 2 * b * e * s))
      = 2 * a * (p * u + q * (e * xk) + r * (m * xk)) := by
  linear_combination (2 * (a1 - b) * (e * xk) - 2 * b1 * (m * xk)) * hnorm
    + (-2 * u) * hp + (-2 * a * (e * xk)) * hq + (-2 * (m * xk)) * hr

/-! ## The closed form of the connection -/

theorem christoffel_gCart {A A1 B B1 P Q R : ℝ → ℝ}
    (hA : ∀ s, HasDerivAt A (A1 s) s) (hB : ∀ s, HasDerivAt B (B1 s) s)
    (hAne : ∀ s, A s ≠ 0)
    (hnorm : ∀ s, A s + s * B s = 1)
    (hP : ∀ s, A s * P s = A1 s)
    (hQ : ∀ s, Q s = B s - A1 s)
    (hR : ∀ s, A s * R s = A s * B1 s - 2 * A1 s * B s)
    (x : Fin N → ℝ) (k i j : Fin N) :
    christoffel (gCart A B) (ginvCart A B) x k i j
      = P (sq x) * (x i * (if j = k then 1 else 0) + x j * (if i = k then 1 else 0))
        + Q (sq x) * ((if i = j then 1 else 0) * x k)
        + R (sq x) * (x i * x j * x k) := by
  unfold christoffel
  rw [Finset.sum_congr rfl fun l _ => by rw [koszul_gCart hA hB x i j l]]
  rw [ginvCart_contract x k _]
  have hcontract : (∑ l, x l * (2 * A1 (sq x) * (x i * (if j = l then 1 else 0)
          + x j * (if i = l then 1 else 0) - x l * (if i = j then 1 else 0))
        + 2 * B1 (sq x) * (x i * x j * x l)
        + 2 * B (sq x) * ((if i = j then 1 else 0) * x l)))
      = 2 * A1 (sq x) * (2 * (x i * x j) - sq x * (if i = j then 1 else 0))
        + 2 * B1 (sq x) * (x i * x j) * sq x
        + 2 * B (sq x) * (if i = j then 1 else 0) * sq x := by
    have hsplit : ∀ l : Fin N,
        x l * (2 * A1 (sq x) * (x i * (if j = l then 1 else 0)
            + x j * (if i = l then 1 else 0) - x l * (if i = j then 1 else 0))
          + 2 * B1 (sq x) * (x i * x j * x l)
          + 2 * B (sq x) * ((if i = j then 1 else 0) * x l))
        = (2 * A1 (sq x) * x i) * (x l * (if j = l then 1 else 0))
          + (2 * A1 (sq x) * x j) * (x l * (if i = l then 1 else 0))
          + (-(2 * A1 (sq x) * (if i = j then 1 else 0))
             + 2 * B1 (sq x) * (x i * x j)
             + 2 * B (sq x) * (if i = j then 1 else 0)) * (x l * x l) := by
      intro l
      ring
    rw [Finset.sum_congr rfl fun l _ => hsplit l]
    rw [Finset.sum_add_distrib, Finset.sum_add_distrib,
      ← Finset.mul_sum, ← Finset.mul_sum, ← Finset.mul_sum,
      sum_coord_ite, sum_coord_ite, sum_coord_self]
    ring
  rw [hcontract]
  have hcl := christoffel_algebra (A (sq x)) (A1 (sq x)) (B (sq x)) (B1 (sq x))
    (P (sq x)) (Q (sq x)) (R (sq x)) (sq x)
    (if i = j then (1 : ℝ) else 0) (x i * x j) (x k)
    (x i * (if j = k then (1 : ℝ) else 0) + x j * (if i = k then (1 : ℝ) else 0))
    (hnorm (sq x)) (hP (sq x)) (hQ (sq x)) (hR (sq x))
  have ha := hAne (sq x)
  field_simp
  linear_combination (1/2 : ℝ) * hcl

/-! ## The axis -/

/-- The point `t` in direction `z`, zero elsewhere. On it the metric is
diagonal, so the curvature reduces to a warped-product-like computation --
but with no coordinate singularity. -/
noncomputable def axisPt (z : Fin N) (t : ℝ) : Fin N → ℝ :=
  fun i => t * (if i = z then 1 else 0)

@[simp] lemma axisPt_apply (z : Fin N) (t : ℝ) (i : Fin N) :
    axisPt z t i = t * (if i = z then 1 else 0) := rfl

@[simp] lemma sq_axisPt (z : Fin N) (t : ℝ) : sq (axisPt z t) = t * t := by
  unfold sq
  rw [Finset.sum_eq_single z]
  · simp [axisPt]
  · intro b _ hb
    simp [axisPt, hb]
  · intro h
    exact absurd (Finset.mem_univ z) h

/-! ## Sums over `Fin N`: where the dimension enters -/

lemma ite_mul_self (c : Prop) [Decidable c] :
    (if c then (1 : ℝ) else 0) * (if c then 1 else 0) = if c then 1 else 0 := by
  by_cases h : c <;> simp [h]

lemma ite_mul_ite_ne {a b : Fin N} (h : a ≠ b) (μ : Fin N) :
    (if μ = a then (1 : ℝ) else 0) * (if μ = b then 1 else 0) = 0 := by
  by_cases h1 : μ = a
  · subst h1
    simp [h]
  · rw [ite_eq_right h1]
    ring

lemma sum_one (_z : Fin N) : (∑ _μ : Fin N, (1 : ℝ)) = (N : ℝ) := by
  simp

lemma sum_ite_one (z : Fin N) : (∑ μ : Fin N, (if μ = z then (1 : ℝ) else 0)) = 1 := by
  rw [Finset.sum_eq_single z]
  · simp
  · intro b _ hb
    exact ite_eq_right hb
  · intro h
    exact absurd (Finset.mem_univ z) h

/-- Every summand that arises on the axis is affine in the two Kronecker
deltas, so each sum collapses to `N·c₀ + c₁ + c₂`. -/
lemma sum_affine_two (c0 c1 c2 : ℝ) (z a : Fin N) :
    (∑ μ : Fin N, (c0 + c1 * (if μ = z then 1 else 0) + c2 * (if μ = a then 1 else 0)))
      = (N : ℝ) * c0 + c1 + c2 := by
  rw [Finset.sum_add_distrib, Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.mul_sum,
    sum_ite_one z, sum_ite_one a]
  simp

/-! ## The derivative of the closed form -/

lemma pderiv_christoffelForm {P P1 Q Q1 R R1 : ℝ → ℝ}
    (hP : ∀ s, HasDerivAt P (P1 s) s) (hQ : ∀ s, HasDerivAt Q (Q1 s) s)
    (hR : ∀ s, HasDerivAt R (R1 s) s) (x : Fin N → ℝ) (m k i j : Fin N) :
    pderiv m (fun y =>
        P (sq y) * (y i * (if j = k then 1 else 0) + y j * (if i = k then 1 else 0))
          + Q (sq y) * ((if i = j then 1 else 0) * y k)
          + R (sq y) * (y i * y j * y k)) x
      = (P1 (sq x) * (2 * x m)
            * (x i * (if j = k then 1 else 0) + x j * (if i = k then 1 else 0))
          + P (sq x) * ((if m = i then 1 else 0) * (if j = k then 1 else 0)
                        + (if m = j then 1 else 0) * (if i = k then 1 else 0)))
        + (Q1 (sq x) * (2 * x m) * ((if i = j then 1 else 0) * x k)
           + Q (sq x) * ((if i = j then 1 else 0) * (if m = k then 1 else 0)))
        + (R1 (sq x) * (2 * x m) * (x i * x j * x k)
           + R (sq x) * (((if m = i then 1 else 0) * x j * x k
                          + x i * ((if m = j then 1 else 0) * x k))
                         + x i * x j * (if m = k then 1 else 0))) := by
  have hU : PDiffAt m (fun y => y i * (if j = k then (1 : ℝ) else 0)
      + y j * (if i = k then (1 : ℝ) else 0)) x :=
    DifferentiableAt.add (PDiffAt.mul (pdiff_coord m i x) (pdiff_const' m _ x))
      (PDiffAt.mul (pdiff_coord m j x) (pdiff_const' m _ x))
  have hV : PDiffAt m (fun y => (if i = j then (1 : ℝ) else 0) * y k) x :=
    PDiffAt.mul (pdiff_const' m _ x) (pdiff_coord m k x)
  have hW : PDiffAt m (fun y => y i * y j * y k) x :=
    PDiffAt.mul (PDiffAt.mul (pdiff_coord m i x) (pdiff_coord m j x)) (pdiff_coord m k x)
  have hPU : PDiffAt m (fun y => P (sq y)
      * (y i * (if j = k then (1 : ℝ) else 0) + y j * (if i = k then (1 : ℝ) else 0))) x :=
    PDiffAt.mul (pdiff_comp_sq hP x m) hU
  have hQV : PDiffAt m (fun y => Q (sq y)
      * ((if i = j then (1 : ℝ) else 0) * y k)) x :=
    PDiffAt.mul (pdiff_comp_sq hQ x m) hV
  have hRW : PDiffAt m (fun y => R (sq y) * (y i * y j * y k)) x :=
    PDiffAt.mul (pdiff_comp_sq hR x m) hW
  have hsum : PDiffAt m (fun y => P (sq y)
      * (y i * (if j = k then (1 : ℝ) else 0) + y j * (if i = k then (1 : ℝ) else 0))
      + Q (sq y) * ((if i = j then (1 : ℝ) else 0) * y k)) x :=
    DifferentiableAt.add hPU hQV
  rw [pderiv_add hsum hRW,
    pderiv_add hPU hQV,
    pderiv_mul (pdiff_comp_sq hP x m) hU,
    pderiv_mul (pdiff_comp_sq hQ x m) hV,
    pderiv_mul (pdiff_comp_sq hR x m) hW,
    pderiv_comp_sq hP, pderiv_comp_sq hQ, pderiv_comp_sq hR]
  rw [pderiv_add (PDiffAt.mul (pdiff_coord m i x) (pdiff_const' m _ x))
      (PDiffAt.mul (pdiff_coord m j x) (pdiff_const' m _ x)),
    pderiv_mul (pdiff_coord m i x) (pdiff_const' m _ x),
    pderiv_mul (pdiff_coord m j x) (pdiff_const' m _ x),
    pderiv_mul (pdiff_const' m _ x) (pdiff_coord m k x),
    pderiv_mul (PDiffAt.mul (pdiff_coord m i x) (pdiff_coord m j x)) (pdiff_coord m k x),
    pderiv_mul (pdiff_coord m i x) (pdiff_coord m j x),
    pderiv_coord, pderiv_coord, pderiv_coord]
  simp only [pderiv_const']
  ring

/-! ## Splitting a sum at the axis direction -/

/-- A summand that takes one value at the axis index and another everywhere
else. This is where the dimension enters the answer. -/
lemma sum_split_at (z : Fin N) (F : Fin N → ℝ) (cz crest : ℝ)
    (hz : F z = cz) (hne : ∀ μ, μ ≠ z → F μ = crest) :
    (∑ μ, F μ) = cz + ((N : ℝ) - 1) * crest := by
  have hN : 1 ≤ N := Nat.succ_le_of_lt (Nat.lt_of_le_of_lt (Nat.zero_le (z : ℕ)) z.isLt)
  rw [← Finset.add_sum_erase _ F (Finset.mem_univ z), hz]
  congr 1
  rw [Finset.sum_congr rfl (fun μ hμ => hne μ (Finset.ne_of_mem_erase hμ)),
    Finset.sum_const, Finset.card_erase_of_mem (Finset.mem_univ z), Finset.card_univ,
    Fintype.card_fin, nsmul_eq_mul, Nat.cast_sub hN]
  simp

/-! ## The connection on the axis -/

lemma christoffelForm_axis (P Q R : ℝ → ℝ) (z : Fin N) (t : ℝ) (k i j : Fin N) :
    P (sq (axisPt z t))
        * (axisPt z t i * (if j = k then 1 else 0)
           + axisPt z t j * (if i = k then 1 else 0))
      + Q (sq (axisPt z t)) * ((if i = j then 1 else 0) * axisPt z t k)
      + R (sq (axisPt z t)) * (axisPt z t i * axisPt z t j * axisPt z t k)
    = P (t * t) * t * ((if i = z then 1 else 0) * (if j = k then 1 else 0)
          + (if j = z then 1 else 0) * (if i = k then 1 else 0))
      + Q (t * t) * t * ((if i = j then 1 else 0) * (if k = z then 1 else 0))
      + R (t * t) * (t * t * t) * ((if i = z then 1 else 0) * (if j = z then 1 else 0)
          * (if k = z then 1 else 0)) := by
  simp only [axisPt_apply, sq_axisPt]
  ring

/-- Splitting a sum at two distinguished indices. -/
lemma sum_split_two_at (z a : Fin N) (hza : z ≠ a) (F : Fin N → ℝ) (cz ca crest : ℝ)
    (hz : F z = cz) (ha : F a = ca)
    (hrest : ∀ μ, μ ≠ z → μ ≠ a → F μ = crest) :
    (∑ μ, F μ) = cz + ca + ((N : ℝ) - 2) * crest := by
  have hN2 : 2 ≤ N := by
    by_contra hcon
    have hz1 : (z : ℕ) < N := z.isLt
    have ha1 : (a : ℕ) < N := a.isLt
    exact hza (Fin.val_injective (by omega))
  rw [← Finset.add_sum_erase _ F (Finset.mem_univ z), hz]
  rw [← Finset.add_sum_erase _ F (Finset.mem_erase.mpr ⟨Ne.symm hza, Finset.mem_univ a⟩), ha]
  rw [Finset.sum_congr rfl (fun μ hμ => hrest μ
    (Finset.ne_of_mem_erase (Finset.mem_of_mem_erase hμ))
    (Finset.ne_of_mem_erase hμ))]
  rw [Finset.sum_const, Finset.card_erase_of_mem
      (Finset.mem_erase.mpr ⟨Ne.symm hza, Finset.mem_univ a⟩),
    Finset.card_erase_of_mem (Finset.mem_univ z), Finset.card_univ, Fintype.card_fin,
    nsmul_eq_mul]
  have hcast : ((N - 1 - 1 : ℕ) : ℝ) = (N : ℝ) - 2 := by
    have h1 : 1 ≤ N := le_trans (by norm_num) hN2
    have h2 : 1 ≤ N - 1 := by omega
    rw [Nat.cast_sub h2, Nat.cast_sub h1]
    push_cast
    ring
  rw [hcast]
  ring

/-! ## The connection table on the axis

Three index patterns occur, and each collapses to a single Kronecker delta. -/

section AxisTable

variable {g ginv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ} {P Q R : ℝ → ℝ}

/-- The closed form, packaged as a hypothesis: this is exactly what
`christoffel_gCart` supplies. -/
abbrev ClosedForm (g ginv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ) (P Q R : ℝ → ℝ) : Prop :=
  ∀ y k i j, christoffel g ginv y k i j
    = P (sq y) * (y i * (if j = k then 1 else 0) + y j * (if i = k then 1 else 0))
      + Q (sq y) * ((if i = j then 1 else 0) * y k)
      + R (sq y) * (y i * y j * y k)

lemma christoffel_axis_zz (hΓ : ClosedForm g ginv P Q R) (z k : Fin N) (t : ℝ) :
    christoffel g ginv (axisPt z t) k z z
      = t * (2 * P (t * t) + Q (t * t) + R (t * t) * (t * t))
        * (if k = z then 1 else 0) := by
  have hzz : (if z = z then (1 : ℝ) else 0) = 1 := by simp
  rw [hΓ, christoffelForm_axis, hzz, ite_eq_symm z k]
  ring

lemma christoffel_axis_za (hΓ : ClosedForm g ginv P Q R) {z a : Fin N} (haz : a ≠ z)
    (k : Fin N) (t : ℝ) :
    christoffel g ginv (axisPt z t) k z a = P (t * t) * t * (if k = a then 1 else 0) := by
  have hzz : (if z = z then (1 : ℝ) else 0) = 1 := by simp
  rw [hΓ, christoffelForm_axis, hzz, ite_eq_right haz, ite_eq_right (Ne.symm haz),
    ite_eq_symm a k]
  ring

lemma christoffel_axis_az (hΓ : ClosedForm g ginv P Q R) {z a : Fin N} (haz : a ≠ z)
    (k : Fin N) (t : ℝ) :
    christoffel g ginv (axisPt z t) k a z = P (t * t) * t * (if k = a then 1 else 0) := by
  have hzz : (if z = z then (1 : ℝ) else 0) = 1 := by simp
  rw [hΓ, christoffelForm_axis, hzz, ite_eq_right haz, ite_eq_symm a k]
  ring

lemma christoffel_axis_ab (hΓ : ClosedForm g ginv P Q R) {z a b : Fin N}
    (haz : a ≠ z) (hbz : b ≠ z) (k : Fin N) (t : ℝ) :
    christoffel g ginv (axisPt z t) k a b
      = Q (t * t) * t * ((if a = b then 1 else 0) * (if k = z then 1 else 0)) := by
  rw [hΓ, christoffelForm_axis, ite_eq_right haz, ite_eq_right hbz]
  ring

end AxisTable

/-! ## The radial component on the axis -/

section AxisComponents

variable {g ginv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
  {P P1 Q Q1 R R1 Fp F1 F2 : ℝ → ℝ}

/-- `riemann` with coinciding derivative slots vanishes identically: both the
derivative pair and every summand of the quadratic part are `x − x`. -/
lemma riemann_same_pair (g ginv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ)
    (x : Fin N → ℝ) (ρ σ μ : Fin N) : riemann g ginv x ρ σ μ μ = 0 := by
  unfold riemann
  simp only [sub_self, Finset.sum_const_zero, add_zero]

/-- The derivative of the connection through the closed form, at any point. -/
lemma pderiv_christoffel_closed (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s) (x : Fin N → ℝ) (m k i j : Fin N) :
    pderiv m (fun y => christoffel g ginv y k i j) x
      = (P1 (sq x) * (2 * x m)
            * (x i * (if j = k then 1 else 0) + x j * (if i = k then 1 else 0))
          + P (sq x) * ((if m = i then 1 else 0) * (if j = k then 1 else 0)
                        + (if m = j then 1 else 0) * (if i = k then 1 else 0)))
        + (Q1 (sq x) * (2 * x m) * ((if i = j then 1 else 0) * x k)
           + Q (sq x) * ((if i = j then 1 else 0) * (if m = k then 1 else 0)))
        + (R1 (sq x) * (2 * x m) * (x i * x j * x k)
           + R (sq x) * (((if m = i then 1 else 0) * x j * x k
                          + x i * ((if m = j then 1 else 0) * x k))
                         + x i * x j * (if m = k then 1 else 0))) := by
  have he : (fun y => christoffel g ginv y k i j)
      = fun y => P (sq y) * (y i * (if j = k then 1 else 0) + y j * (if i = k then 1 else 0))
          + Q (sq y) * ((if i = j then 1 else 0) * y k)
          + R (sq y) * (y i * y j * y k) :=
    funext fun y => hΓ y k i j
  rw [he]
  exact pderiv_christoffelForm hPd hQd hRd x m k i j

/-- `∂ₐ Γᵃ_zz` on the axis, `a ≠ z`. -/
lemma pderiv_christoffel_axis_r1 (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s) {z a : Fin N} (haz : a ≠ z) (t : ℝ) :
    pderiv a (fun y => christoffel g ginv y a z z) (axisPt z t)
      = Q (t * t) + R (t * t) * (t * t) := by
  rw [pderiv_christoffel_closed hΓ hPd hQd hRd]
  rw [sq_axisPt, axisPt_apply z t a, axisPt_apply z t z]
  have hzz1 : (if z = z then (1 : ℝ) else 0) = 1 := by simp
  have haa1 : (if a = a then (1 : ℝ) else 0) = 1 := by simp
  rw [ite_eq_right haz, ite_eq_right (Ne.symm haz), hzz1, haa1]
  ring

/-- `∂_z Γᵃ_az` on the axis, `a ≠ z`. -/
lemma pderiv_christoffel_axis_r2 (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s) {z a : Fin N} (haz : a ≠ z) (t : ℝ) :
    pderiv z (fun y => christoffel g ginv y a a z) (axisPt z t)
      = P (t * t) + 2 * P1 (t * t) * (t * t) := by
  rw [pderiv_christoffel_closed hΓ hPd hQd hRd]
  rw [sq_axisPt, axisPt_apply z t a, axisPt_apply z t z]
  have hzz1 : (if z = z then (1 : ℝ) else 0) = 1 := by simp
  have haa1 : (if a = a then (1 : ℝ) else 0) = 1 := by simp
  rw [ite_eq_right haz, ite_eq_right (Ne.symm haz), hzz1, haa1]
  ring

/-- For `a ≠ z`, `R^a_{z a z}` on the axis equals the `(N−1)`-bracket of `E₀₀`. -/
lemma riemann_axis_azaz (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s) {z a : Fin N} (haz : a ≠ z) (t : ℝ) :
    riemann g ginv (axisPt z t) a z a z
      = (t * t) * (P (t * t) * P (t * t) + P (t * t) * Q (t * t)
            + P (t * t) * R (t * t) * (t * t) + R (t * t))
        - P (t * t) + Q (t * t) - 2 * P1 (t * t) * (t * t) := by
  unfold riemann
  rw [pderiv_christoffel_axis_r1 hΓ hPd hQd hRd haz t,
    pderiv_christoffel_axis_r2 hΓ hPd hQd hRd haz t]
  have hzz1 : (if z = z then (1 : ℝ) else 0) = 1 := by simp
  have haa1 : (if a = a then (1 : ℝ) else 0) = 1 := by simp
  have hFz : christoffel g ginv (axisPt z t) a a z * christoffel g ginv (axisPt z t) z z z
        - christoffel g ginv (axisPt z t) a z z * christoffel g ginv (axisPt z t) z a z
      = P (t * t) * t * (t * (2 * P (t * t) + Q (t * t) + R (t * t) * (t * t))) := by
    rw [christoffel_axis_az hΓ haz a t, christoffel_axis_zz hΓ z z t,
      christoffel_axis_zz hΓ z a t, christoffel_axis_az hΓ haz z t,
      haa1, hzz1, ite_eq_right haz, ite_eq_right (Ne.symm haz)]
    ring
  have hFa : christoffel g ginv (axisPt z t) a a a * christoffel g ginv (axisPt z t) a z z
        - christoffel g ginv (axisPt z t) a z a * christoffel g ginv (axisPt z t) a a z
      = -(P (t * t) * t * (P (t * t) * t)) := by
    rw [christoffel_axis_ab hΓ haz haz a t, christoffel_axis_zz hΓ z a t,
      christoffel_axis_za hΓ haz a t, christoffel_axis_az hΓ haz a t,
      haa1, ite_eq_right haz]
    ring
  have hFrest : ∀ l, l ≠ z → l ≠ a →
      christoffel g ginv (axisPt z t) a a l * christoffel g ginv (axisPt z t) l z z
        - christoffel g ginv (axisPt z t) a z l * christoffel g ginv (axisPt z t) l a z
      = 0 := by
    intro l hlz hla
    rw [christoffel_axis_ab hΓ haz hlz a t, christoffel_axis_zz hΓ z l t,
      christoffel_axis_za hΓ hlz a t, christoffel_axis_az hΓ haz l t,
      ite_eq_right haz, ite_eq_right hlz, ite_eq_right hla,
      ite_eq_right (Ne.symm hla)]
    ring
  rw [sum_split_two_at z a (Ne.symm haz)
    (fun l => christoffel g ginv (axisPt z t) a a l * christoffel g ginv (axisPt z t) l z z
      - christoffel g ginv (axisPt z t) a z l * christoffel g ginv (axisPt z t) l a z)
    (P (t * t) * t * (t * (2 * P (t * t) + Q (t * t) + R (t * t) * (t * t))))
    (-(P (t * t) * t * (P (t * t) * t))) 0 hFz hFa hFrest]
  ring

/-- The radial Ricci contraction on the axis. -/
lemma ricci_axis_zz (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s) (z : Fin N) (t : ℝ) :
    ricci g ginv (axisPt z t) z z
      = ((N : ℝ) - 1)
          * ((t * t) * (P (t * t) * P (t * t) + P (t * t) * Q (t * t)
                + P (t * t) * R (t * t) * (t * t) + R (t * t))
             - P (t * t) + Q (t * t) - 2 * P1 (t * t) * (t * t)) := by
  unfold ricci
  rw [sum_split_at z (fun μ => riemann g ginv (axisPt z t) μ z μ z) 0
    ((t * t) * (P (t * t) * P (t * t) + P (t * t) * Q (t * t)
        + P (t * t) * R (t * t) * (t * t) + R (t * t))
      - P (t * t) + Q (t * t) - 2 * P1 (t * t) * (t * t))
    (riemann_same_pair g ginv (axisPt z t) z z z)
    (fun a ha => riemann_axis_azaz hΓ hPd hQd hRd ha t)]
  ring

/-- The second `pderiv` of a rotationally symmetric potential, at any point. -/
lemma pderiv_pderiv_comp_sq (hFp : ∀ s, HasDerivAt Fp (F1 s) s)
    (hF1d : ∀ s, HasDerivAt F1 (F2 s) s) (x : Fin N → ℝ) (i j : Fin N) :
    pderiv i (fun y => pderiv j (fun w => Fp (sq w)) y) x
      = F2 (sq x) * (2 * x i) * (2 * x j)
        + F1 (sq x) * (2 * (if i = j then 1 else 0)) := by
  have he : (fun y => pderiv j (fun w => Fp (sq w)) y)
      = fun y => F1 (sq y) * (2 * y j) :=
    funext fun y => pderiv_comp_sq hFp y j
  rw [he, pderiv_mul (pdiff_comp_sq hF1d x i)
      (PDiffAt.mul (pdiff_const' i 2 x) (pdiff_coord i j x)),
    pderiv_comp_sq hF1d,
    pderiv_mul (pdiff_const' i 2 x) (pdiff_coord i j x), pderiv_const', pderiv_coord]
  ring

/-- The radial Hessian on the axis. -/
lemma hess_axis_zz (hΓ : ClosedForm g ginv P Q R)
    (hFp : ∀ s, HasDerivAt Fp (F1 s) s) (hF1d : ∀ s, HasDerivAt F1 (F2 s) s)
    (z : Fin N) (t : ℝ) :
    hess g ginv (fun y => Fp (sq y)) (axisPt z t) z z
      = 2 * F1 (t * t) + 4 * F2 (t * t) * (t * t)
        - 2 * F1 (t * t) * (t * t)
            * (2 * P (t * t) + Q (t * t) + R (t * t) * (t * t)) := by
  unfold hess
  have hterm : ∀ k, christoffel g ginv (axisPt z t) k z z
        * pderiv k (fun y => Fp (sq y)) (axisPt z t)
      = (t * (2 * P (t * t) + Q (t * t) + R (t * t) * (t * t))
          * (F1 (t * t) * (2 * t)))
        * ((if k = z then 1 else 0) * (if k = z then 1 else 0)) := by
    intro k
    rw [christoffel_axis_zz hΓ z k t, pderiv_comp_sq hFp, sq_axisPt, axisPt_apply]
    ring
  have hsum : (∑ k, christoffel g ginv (axisPt z t) k z z
        * pderiv k (fun y => Fp (sq y)) (axisPt z t))
      = t * (2 * P (t * t) + Q (t * t) + R (t * t) * (t * t))
          * (F1 (t * t) * (2 * t)) := by
    rw [Finset.sum_congr rfl fun k _ => hterm k]
    simp only [ite_mul_self]
    rw [← Finset.mul_sum, sum_ite_one z, mul_one]
  rw [pderiv_pderiv_comp_sq hFp hF1d (axisPt z t) z z, hsum]
  rw [sq_axisPt, axisPt_apply z t z]
  have hzz1 : (if z = z then (1 : ℝ) else 0) = 1 := by simp
  rw [hzz1]
  ring

/-- **The radial axis component.** `Ric_zz + Hess_zz` on the axis is `E₀₀`. -/
theorem axis_radial (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s)
    (hFp : ∀ s, HasDerivAt Fp (F1 s) s) (hF1d : ∀ s, HasDerivAt F1 (F2 s) s)
    (z : Fin N) (t : ℝ) :
    ricci g ginv (axisPt z t) z z + hess g ginv (fun y => Fp (sq y)) (axisPt z t) z z
      = 2 * F1 (t * t) + 4 * F2 (t * t) * (t * t)
        - 2 * F1 (t * t) * (t * t)
            * (2 * P (t * t) + Q (t * t) + R (t * t) * (t * t))
        + ((N : ℝ) - 1)
            * ((t * t) * (P (t * t) * P (t * t) + P (t * t) * Q (t * t)
                  + P (t * t) * R (t * t) * (t * t) + R (t * t))
               - P (t * t) + Q (t * t) - 2 * P1 (t * t) * (t * t)) := by
  rw [ricci_axis_zz hΓ hPd hQd hRd z t, hess_axis_zz hΓ hFp hF1d z t]
  ring

end AxisComponents

/-! ## The tangential component on the axis -/

section AxisTangential

variable {g ginv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
  {P P1 Q Q1 R R1 Fp F1 F2 : ℝ → ℝ}

/-- `∂_z Γᶻ_aa` on the axis, `a ≠ z`. -/
lemma pderiv_christoffel_axis_t1 (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s) {z a : Fin N} (haz : a ≠ z) (t : ℝ) :
    pderiv z (fun y => christoffel g ginv y z a a) (axisPt z t)
      = Q (t * t) + 2 * Q1 (t * t) * (t * t) := by
  rw [pderiv_christoffel_closed hΓ hPd hQd hRd]
  rw [sq_axisPt, axisPt_apply z t z, axisPt_apply z t a]
  have hzz1 : (if z = z then (1 : ℝ) else 0) = 1 := by simp
  have haa1 : (if a = a then (1 : ℝ) else 0) = 1 := by simp
  rw [ite_eq_right haz, ite_eq_right (Ne.symm haz), hzz1, haa1]
  ring

/-- `∂ₐ Γᶻ_za` on the axis, `a ≠ z`. -/
lemma pderiv_christoffel_axis_t2 (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s) {z a : Fin N} (haz : a ≠ z) (t : ℝ) :
    pderiv a (fun y => christoffel g ginv y z z a) (axisPt z t)
      = P (t * t) + R (t * t) * (t * t) := by
  rw [pderiv_christoffel_closed hΓ hPd hQd hRd]
  rw [sq_axisPt, axisPt_apply z t z, axisPt_apply z t a]
  have hzz1 : (if z = z then (1 : ℝ) else 0) = 1 := by simp
  have haa1 : (if a = a then (1 : ℝ) else 0) = 1 := by simp
  rw [ite_eq_right haz, ite_eq_right (Ne.symm haz), hzz1, haa1]
  ring

/-- `∂_b Γᵇ_aa` on the axis, `a, b ≠ z`, `b ≠ a`. -/
lemma pderiv_christoffel_axis_t3 (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s) {z a b : Fin N} (haz : a ≠ z)
    (hbz : b ≠ z) (hba : b ≠ a) (t : ℝ) :
    pderiv b (fun y => christoffel g ginv y b a a) (axisPt z t) = Q (t * t) := by
  rw [pderiv_christoffel_closed hΓ hPd hQd hRd]
  rw [sq_axisPt, axisPt_apply z t b, axisPt_apply z t a]
  have haa1 : (if a = a then (1 : ℝ) else 0) = 1 := by simp
  have hbb1 : (if b = b then (1 : ℝ) else 0) = 1 := by simp
  rw [ite_eq_right hbz, ite_eq_right haz, ite_eq_right (Ne.symm hba),
    ite_eq_right hba, haa1, hbb1]
  ring

/-- `∂ₐ Γᵇ_ba` on the axis, `a, b ≠ z`, `b ≠ a`. -/
lemma pderiv_christoffel_axis_t4 (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s) {z a b : Fin N} (haz : a ≠ z)
    (hbz : b ≠ z) (hba : b ≠ a) (t : ℝ) :
    pderiv a (fun y => christoffel g ginv y b b a) (axisPt z t) = P (t * t) := by
  rw [pderiv_christoffel_closed hΓ hPd hQd hRd]
  rw [sq_axisPt, axisPt_apply z t a, axisPt_apply z t b]
  have haa1 : (if a = a then (1 : ℝ) else 0) = 1 := by simp
  have hbb1 : (if b = b then (1 : ℝ) else 0) = 1 := by simp
  rw [ite_eq_right haz, ite_eq_right hbz, ite_eq_right (Ne.symm hba),
    ite_eq_right hba, haa1, hbb1]
  ring

/-- The `μ = z` tangential Riemann summand. -/
lemma riemann_axis_zaza (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s) {z a : Fin N} (haz : a ≠ z) (t : ℝ) :
    riemann g ginv (axisPt z t) z a z a
      = (t * t) * (P (t * t) * Q (t * t) + Q (t * t) * Q (t * t)
            + Q (t * t) * R (t * t) * (t * t) + 2 * Q1 (t * t) - R (t * t))
        - P (t * t) + Q (t * t) := by
  unfold riemann
  rw [pderiv_christoffel_axis_t1 hΓ hPd hQd hRd haz t,
    pderiv_christoffel_axis_t2 hΓ hPd hQd hRd haz t]
  have hzz1 : (if z = z then (1 : ℝ) else 0) = 1 := by simp
  have haa1 : (if a = a then (1 : ℝ) else 0) = 1 := by simp
  have hFz : christoffel g ginv (axisPt z t) z z z * christoffel g ginv (axisPt z t) z a a
        - christoffel g ginv (axisPt z t) z a z * christoffel g ginv (axisPt z t) z z a
      = t * (2 * P (t * t) + Q (t * t) + R (t * t) * (t * t)) * (Q (t * t) * t) := by
    rw [christoffel_axis_zz hΓ z z t, christoffel_axis_ab hΓ haz haz z t,
      christoffel_axis_az hΓ haz z t, christoffel_axis_za hΓ haz z t,
      hzz1, haa1, ite_eq_right (Ne.symm haz)]
    ring
  have hFa : christoffel g ginv (axisPt z t) z z a * christoffel g ginv (axisPt z t) a a a
        - christoffel g ginv (axisPt z t) z a a * christoffel g ginv (axisPt z t) a z a
      = -(Q (t * t) * t * (P (t * t) * t)) := by
    rw [christoffel_axis_za hΓ haz z t, christoffel_axis_ab hΓ haz haz a t,
      christoffel_axis_ab hΓ haz haz z t, christoffel_axis_za hΓ haz a t,
      hzz1, haa1, ite_eq_right haz, ite_eq_right (Ne.symm haz)]
    ring
  have hFrest : ∀ l, l ≠ z → l ≠ a →
      christoffel g ginv (axisPt z t) z z l * christoffel g ginv (axisPt z t) l a a
        - christoffel g ginv (axisPt z t) z a l * christoffel g ginv (axisPt z t) l z a
      = 0 := by
    intro l hlz hla
    rw [christoffel_axis_za hΓ hlz z t, christoffel_axis_ab hΓ haz haz l t,
      christoffel_axis_ab hΓ haz hlz z t, christoffel_axis_za hΓ haz l t,
      ite_eq_right (Ne.symm hlz), ite_eq_right hlz, ite_eq_right (Ne.symm hla),
      ite_eq_right hla]
    ring
  rw [sum_split_two_at z a (Ne.symm haz)
    (fun l => christoffel g ginv (axisPt z t) z z l * christoffel g ginv (axisPt z t) l a a
      - christoffel g ginv (axisPt z t) z a l * christoffel g ginv (axisPt z t) l z a)
    (t * (2 * P (t * t) + Q (t * t) + R (t * t) * (t * t)) * (Q (t * t) * t))
    (-(Q (t * t) * t * (P (t * t) * t))) 0 hFz hFa hFrest]
  ring

/-- The `μ = b` tangential Riemann summand, `b ∉ {z, a}`. -/
lemma riemann_axis_baba (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s) {z a b : Fin N} (haz : a ≠ z)
    (hbz : b ≠ z) (hba : b ≠ a) (t : ℝ) :
    riemann g ginv (axisPt z t) b a b a
      = Q (t * t) - P (t * t) + P (t * t) * Q (t * t) * (t * t) := by
  unfold riemann
  rw [pderiv_christoffel_axis_t3 hΓ hPd hQd hRd haz hbz hba t,
    pderiv_christoffel_axis_t4 hΓ hPd hQd hRd haz hbz hba t]
  have hzz1 : (if z = z then (1 : ℝ) else 0) = 1 := by simp
  have haa1 : (if a = a then (1 : ℝ) else 0) = 1 := by simp
  have hbb1 : (if b = b then (1 : ℝ) else 0) = 1 := by simp
  have hFz : christoffel g ginv (axisPt z t) b b z * christoffel g ginv (axisPt z t) z a a
        - christoffel g ginv (axisPt z t) b a z * christoffel g ginv (axisPt z t) z b a
      = P (t * t) * t * (Q (t * t) * t) := by
    rw [christoffel_axis_az hΓ hbz b t, christoffel_axis_ab hΓ haz haz z t,
      christoffel_axis_az hΓ haz b t, christoffel_axis_ab hΓ hbz haz z t,
      hzz1, haa1, hbb1, ite_eq_right hba]
    ring
  have hFrest : ∀ l, l ≠ z →
      christoffel g ginv (axisPt z t) b b l * christoffel g ginv (axisPt z t) l a a
        - christoffel g ginv (axisPt z t) b a l * christoffel g ginv (axisPt z t) l b a
      = 0 := by
    intro l hlz
    rw [christoffel_axis_ab hΓ hbz hlz b t, christoffel_axis_ab hΓ haz haz l t,
      christoffel_axis_ab hΓ haz hlz b t, christoffel_axis_ab hΓ hbz haz l t,
      ite_eq_right hbz, ite_eq_right hba]
    ring
  rw [sum_split_at z
    (fun l => christoffel g ginv (axisPt z t) b b l * christoffel g ginv (axisPt z t) l a a
      - christoffel g ginv (axisPt z t) b a l * christoffel g ginv (axisPt z t) l b a)
    (P (t * t) * t * (Q (t * t) * t)) 0 hFz hFrest]
  ring

/-- The tangential Ricci contraction on the axis. -/
lemma ricci_axis_aa (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s) {z a : Fin N} (haz : a ≠ z) (t : ℝ) :
    ricci g ginv (axisPt z t) a a
      = (t * t) * (Q (t * t) * Q (t * t) + Q (t * t) * R (t * t) * (t * t)
            + 2 * Q1 (t * t) - R (t * t))
        + ((N : ℝ) - 1) * (P (t * t) * Q (t * t) * (t * t) - P (t * t) + Q (t * t)) := by
  unfold ricci
  rw [sum_split_two_at z a (Ne.symm haz)
    (fun μ => riemann g ginv (axisPt z t) μ a μ a)
    ((t * t) * (P (t * t) * Q (t * t) + Q (t * t) * Q (t * t)
        + Q (t * t) * R (t * t) * (t * t) + 2 * Q1 (t * t) - R (t * t))
      - P (t * t) + Q (t * t))
    0 (Q (t * t) - P (t * t) + P (t * t) * Q (t * t) * (t * t))
    (riemann_axis_zaza hΓ hPd hQd hRd haz t)
    (riemann_same_pair g ginv (axisPt z t) a a a)
    (fun b hbz hba => riemann_axis_baba hΓ hPd hQd hRd haz hbz hba t)]
  ring

/-- The tangential Hessian on the axis. -/
lemma hess_axis_aa (hΓ : ClosedForm g ginv P Q R)
    (hFp : ∀ s, HasDerivAt Fp (F1 s) s) (hF1d : ∀ s, HasDerivAt F1 (F2 s) s)
    {z a : Fin N} (haz : a ≠ z) (t : ℝ) :
    hess g ginv (fun y => Fp (sq y)) (axisPt z t) a a
      = 2 * F1 (t * t) - 2 * F1 (t * t) * Q (t * t) * (t * t) := by
  unfold hess
  have haa1 : (if a = a then (1 : ℝ) else 0) = 1 := by simp
  have hterm : ∀ k, christoffel g ginv (axisPt z t) k a a
        * pderiv k (fun y => Fp (sq y)) (axisPt z t)
      = (Q (t * t) * t * (F1 (t * t) * (2 * t)))
        * ((if k = z then 1 else 0) * (if k = z then 1 else 0)) := by
    intro k
    rw [christoffel_axis_ab hΓ haz haz k t, pderiv_comp_sq hFp, sq_axisPt,
      axisPt_apply z t k, haa1]
    ring
  have hsum : (∑ k, christoffel g ginv (axisPt z t) k a a
        * pderiv k (fun y => Fp (sq y)) (axisPt z t))
      = Q (t * t) * t * (F1 (t * t) * (2 * t)) := by
    rw [Finset.sum_congr rfl fun k _ => hterm k]
    simp only [ite_mul_self]
    rw [← Finset.mul_sum, sum_ite_one z, mul_one]
  rw [pderiv_pderiv_comp_sq hFp hF1d (axisPt z t) a a, hsum]
  rw [sq_axisPt, axisPt_apply z t a]
  rw [ite_eq_right haz, haa1]
  ring

/-- **The tangential axis component.** `Ric_aa + Hess_aa` on the axis is `E₁₁`. -/
theorem axis_tangential (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s)
    (hFp : ∀ s, HasDerivAt Fp (F1 s) s) (hF1d : ∀ s, HasDerivAt F1 (F2 s) s)
    {z a : Fin N} (haz : a ≠ z) (t : ℝ) :
    ricci g ginv (axisPt z t) a a + hess g ginv (fun y => Fp (sq y)) (axisPt z t) a a
      = 2 * F1 (t * t) - 2 * F1 (t * t) * Q (t * t) * (t * t)
        + (t * t) * (Q (t * t) * Q (t * t) + Q (t * t) * R (t * t) * (t * t)
              + 2 * Q1 (t * t) - R (t * t))
        + ((N : ℝ) - 1)
            * (P (t * t) * Q (t * t) * (t * t) - P (t * t) + Q (t * t)) := by
  rw [ricci_axis_aa hΓ hPd hQd hRd haz t, hess_axis_aa hΓ hFp hF1d haz t]
  ring

end AxisTangential

/-! ## Off-diagonal components on the axis, part 1: the pairs `(z,a)` and `(a,z)` -/

section AxisOffDiag

variable {g ginv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
  {P P1 Q Q1 R R1 Fp F1 F2 : ℝ → ℝ}

/-- `R^z_{z z a} = 0` on the axis. -/
lemma riemann_axis_zzza (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s) {z a : Fin N} (haz : a ≠ z) (t : ℝ) :
    riemann g ginv (axisPt z t) z z z a = 0 := by
  unfold riemann
  have hd1 : pderiv z (fun y => christoffel g ginv y z a z) (axisPt z t) = 0 := by
    rw [pderiv_christoffel_closed hΓ hPd hQd hRd]
    simp [sq_axisPt, axisPt_apply, haz, Ne.symm haz]
  have hd2 : pderiv a (fun y => christoffel g ginv y z z z) (axisPt z t) = 0 := by
    rw [pderiv_christoffel_closed hΓ hPd hQd hRd]
    simp [sq_axisPt, axisPt_apply, haz]
  have hsum : (∑ l, (christoffel g ginv (axisPt z t) z z l
        * christoffel g ginv (axisPt z t) l a z
      - christoffel g ginv (axisPt z t) z a l
        * christoffel g ginv (axisPt z t) l z z)) = 0 := by
    refine Finset.sum_eq_zero fun l _ => ?_
    by_cases hlz : l = z
    · subst l
      ring
    · by_cases hla : l = a
      · subst l
        rw [christoffel_axis_za hΓ haz z t, christoffel_axis_zz hΓ z a t,
          ite_eq_right (Ne.symm haz), ite_eq_right haz]
        ring
      · rw [christoffel_axis_az hΓ haz l t, christoffel_axis_zz hΓ z l t,
          ite_eq_right hla, ite_eq_right hlz]
        ring
  rw [hd1, hd2, hsum]
  ring

/-- `R^b_{z b a} = 0` on the axis, `b ∉ {z, a}`. -/
lemma riemann_axis_bzba (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s) {z a b : Fin N} (haz : a ≠ z)
    (hbz : b ≠ z) (hba : b ≠ a) (t : ℝ) :
    riemann g ginv (axisPt z t) b z b a = 0 := by
  unfold riemann
  have hd3 : pderiv b (fun y => christoffel g ginv y b a z) (axisPt z t) = 0 := by
    rw [pderiv_christoffel_closed hΓ hPd hQd hRd]
    simp [sq_axisPt, axisPt_apply, haz, hbz, hba, Ne.symm hbz, Ne.symm hba]
  have hd4 : pderiv a (fun y => christoffel g ginv y b b z) (axisPt z t) = 0 := by
    rw [pderiv_christoffel_closed hΓ hPd hQd hRd]
    simp [sq_axisPt, axisPt_apply, haz, hbz, Ne.symm hbz, Ne.symm hba]
  have hsum : (∑ l, (christoffel g ginv (axisPt z t) b b l
        * christoffel g ginv (axisPt z t) l a z
      - christoffel g ginv (axisPt z t) b a l
        * christoffel g ginv (axisPt z t) l b z)) = 0 := by
    refine Finset.sum_eq_zero fun l _ => ?_
    by_cases hlz : l = z
    · subst l
      rw [christoffel_axis_az hΓ haz z t, christoffel_axis_az hΓ haz b t,
        ite_eq_right (Ne.symm haz), ite_eq_right hba]
      ring
    · by_cases hla : l = a
      · subst l
        rw [christoffel_axis_ab hΓ hbz haz b t, christoffel_axis_az hΓ hbz a t,
          ite_eq_right hba, ite_eq_right (Ne.symm hba)]
        ring
      · by_cases hlb : l = b
        · subst l
          rw [christoffel_axis_az hΓ haz b t, christoffel_axis_ab hΓ haz hbz b t,
            ite_eq_right hba, ite_eq_right hbz]
          ring
        · rw [christoffel_axis_az hΓ haz l t, christoffel_axis_ab hΓ haz hlz b t,
            ite_eq_right hla, ite_eq_right hbz]
          ring
  rw [hd3, hd4, hsum]
  ring

/-- `Ric_{z a} = 0` on the axis, `a ≠ z`. -/
lemma ricci_axis_za (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s) {z a : Fin N} (haz : a ≠ z) (t : ℝ) :
    ricci g ginv (axisPt z t) z a = 0 := by
  unfold ricci
  rw [sum_split_two_at z a (Ne.symm haz)
    (fun μ => riemann g ginv (axisPt z t) μ z μ a) 0 0 0
    (riemann_axis_zzza hΓ hPd hQd hRd haz t)
    (riemann_same_pair g ginv (axisPt z t) a z a)
    (fun b hbz hba => riemann_axis_bzba hΓ hPd hQd hRd haz hbz hba t)]
  ring

/-- `R^a_{a a z} = 0` on the axis. -/
lemma riemann_axis_aaaz (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s) {z a : Fin N} (haz : a ≠ z) (t : ℝ) :
    riemann g ginv (axisPt z t) a a a z = 0 := by
  unfold riemann
  have hd5 : pderiv a (fun y => christoffel g ginv y a z a) (axisPt z t) = 0 := by
    rw [pderiv_christoffel_closed hΓ hPd hQd hRd]
    simp [sq_axisPt, axisPt_apply, haz, Ne.symm haz]
  have hd6 : pderiv z (fun y => christoffel g ginv y a a a) (axisPt z t) = 0 := by
    rw [pderiv_christoffel_closed hΓ hPd hQd hRd]
    simp [sq_axisPt, axisPt_apply, haz, Ne.symm haz]
  have hsum : (∑ l, (christoffel g ginv (axisPt z t) a a l
        * christoffel g ginv (axisPt z t) l z a
      - christoffel g ginv (axisPt z t) a z l
        * christoffel g ginv (axisPt z t) l a a)) = 0 := by
    refine Finset.sum_eq_zero fun l _ => ?_
    by_cases hlz : l = z
    · subst l
      rw [christoffel_axis_za hΓ haz z t, christoffel_axis_zz hΓ z a t,
        ite_eq_right (Ne.symm haz), ite_eq_right haz]
      ring
    · by_cases hla : l = a
      · subst l
        ring
      · rw [christoffel_axis_za hΓ haz l t, christoffel_axis_ab hΓ haz haz l t,
          ite_eq_right hla, ite_eq_right hlz]
        ring
  rw [hd5, hd6, hsum]
  ring

/-- `R^b_{a b z} = 0` on the axis, `b ∉ {z, a}`. -/
lemma riemann_axis_babz (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s) {z a b : Fin N} (haz : a ≠ z)
    (hbz : b ≠ z) (hba : b ≠ a) (t : ℝ) :
    riemann g ginv (axisPt z t) b a b z = 0 := by
  unfold riemann
  have hd7 : pderiv b (fun y => christoffel g ginv y b z a) (axisPt z t) = 0 := by
    rw [pderiv_christoffel_closed hΓ hPd hQd hRd]
    simp [sq_axisPt, axisPt_apply, haz, hbz, hba, Ne.symm haz, Ne.symm hbz, Ne.symm hba]
  have hd8 : pderiv z (fun y => christoffel g ginv y b b a) (axisPt z t) = 0 := by
    rw [pderiv_christoffel_closed hΓ hPd hQd hRd]
    simp [sq_axisPt, axisPt_apply, haz, hbz, hba, Ne.symm haz, Ne.symm hbz, Ne.symm hba]
  have hsum : (∑ l, (christoffel g ginv (axisPt z t) b b l
        * christoffel g ginv (axisPt z t) l z a
      - christoffel g ginv (axisPt z t) b z l
        * christoffel g ginv (axisPt z t) l b a)) = 0 := by
    refine Finset.sum_eq_zero fun l _ => ?_
    by_cases hla : l = a
    · subst l
      rw [christoffel_axis_ab hΓ hbz haz b t, christoffel_axis_ab hΓ hbz haz a t,
        ite_eq_right hba]
      ring
    · rw [christoffel_axis_za hΓ haz l t, christoffel_axis_ab hΓ hbz haz l t,
        ite_eq_right hla, ite_eq_right hba]
      ring
  rw [hd7, hd8, hsum]
  ring

/-- `Ric_{a z} = 0` on the axis, `a ≠ z`. -/
lemma ricci_axis_az' (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s) {z a : Fin N} (haz : a ≠ z) (t : ℝ) :
    ricci g ginv (axisPt z t) a z = 0 := by
  unfold ricci
  rw [sum_split_two_at z a (Ne.symm haz)
    (fun μ => riemann g ginv (axisPt z t) μ a μ z) 0 0 0
    (riemann_same_pair g ginv (axisPt z t) z a z)
    (riemann_axis_aaaz hΓ hPd hQd hRd haz t)
    (fun b hbz hba => riemann_axis_babz hΓ hPd hQd hRd haz hbz hba t)]
  ring

end AxisOffDiag

/-! ## Off-diagonal components on the axis, part 2: the pair `(a,b)`, the
Hessian, and the wrapper -/

section AxisOffDiag2

variable {g ginv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
  {P P1 Q Q1 R R1 Fp F1 F2 : ℝ → ℝ}

/-- `R^z_{a z b} = 0` on the axis, `a ≠ b` both `≠ z`. -/
lemma riemann_axis_zazb (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s) {z a b : Fin N} (haz : a ≠ z)
    (hbz : b ≠ z) (hba : b ≠ a) (t : ℝ) :
    riemann g ginv (axisPt z t) z a z b = 0 := by
  unfold riemann
  have hd9 : pderiv z (fun y => christoffel g ginv y z b a) (axisPt z t) = 0 := by
    rw [pderiv_christoffel_closed hΓ hPd hQd hRd]
    simp [sq_axisPt, axisPt_apply, haz, hbz, hba, Ne.symm haz, Ne.symm hbz]
  have hd10 : pderiv b (fun y => christoffel g ginv y z z a) (axisPt z t) = 0 := by
    rw [pderiv_christoffel_closed hΓ hPd hQd hRd]
    simp [sq_axisPt, axisPt_apply, haz, hbz, hba, Ne.symm haz]
  have hsum : (∑ l, (christoffel g ginv (axisPt z t) z z l
        * christoffel g ginv (axisPt z t) l b a
      - christoffel g ginv (axisPt z t) z b l
        * christoffel g ginv (axisPt z t) l z a)) = 0 := by
    refine Finset.sum_eq_zero fun l _ => ?_
    by_cases hla : l = a
    · subst l
      rw [christoffel_axis_ab hΓ hbz haz a t, christoffel_axis_ab hΓ hbz haz z t,
        ite_eq_right hba]
      ring
    · rw [christoffel_axis_ab hΓ hbz haz l t, christoffel_axis_za hΓ haz l t,
        ite_eq_right hba, ite_eq_right hla]
      ring
  rw [hd9, hd10, hsum]
  ring

/-- `R^a_{a a b} = 0` on the axis, `a ≠ b` both `≠ z`. -/
lemma riemann_axis_aaab (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s) {z a b : Fin N} (haz : a ≠ z)
    (hbz : b ≠ z) (hba : b ≠ a) (t : ℝ) :
    riemann g ginv (axisPt z t) a a a b = 0 := by
  unfold riemann
  have hd11 : pderiv a (fun y => christoffel g ginv y a b a) (axisPt z t) = 0 := by
    rw [pderiv_christoffel_closed hΓ hPd hQd hRd]
    simp [sq_axisPt, axisPt_apply, haz, hbz, hba, Ne.symm hba]
  have hd12 : pderiv b (fun y => christoffel g ginv y a a a) (axisPt z t) = 0 := by
    rw [pderiv_christoffel_closed hΓ hPd hQd hRd]
    simp [sq_axisPt, axisPt_apply, haz, hbz, hba]
  have hsum : (∑ l, (christoffel g ginv (axisPt z t) a a l
        * christoffel g ginv (axisPt z t) l b a
      - christoffel g ginv (axisPt z t) a b l
        * christoffel g ginv (axisPt z t) l a a)) = 0 := by
    refine Finset.sum_eq_zero fun l _ => ?_
    by_cases hlz : l = z
    · subst l
      rw [christoffel_axis_ab hΓ hbz haz z t, christoffel_axis_az hΓ hbz a t,
        ite_eq_right hba, ite_eq_right (Ne.symm hba)]
      ring
    · rw [christoffel_axis_ab hΓ hbz haz l t, christoffel_axis_ab hΓ haz haz l t,
        ite_eq_right hba, ite_eq_right hlz]
      ring
  rw [hd11, hd12, hsum]
  ring

/-- `R^c_{a c b} = 0` on the axis, `a, b, c` pairwise distinct and `≠ z`. -/
lemma riemann_axis_cacb (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s) {z a b c : Fin N} (haz : a ≠ z)
    (hbz : b ≠ z) (hba : b ≠ a) (hcz : c ≠ z) (hca : c ≠ a) (hcb : c ≠ b)
    (t : ℝ) :
    riemann g ginv (axisPt z t) c a c b = 0 := by
  unfold riemann
  have hd13 : pderiv c (fun y => christoffel g ginv y c b a) (axisPt z t) = 0 := by
    rw [pderiv_christoffel_closed hΓ hPd hQd hRd]
    simp [sq_axisPt, axisPt_apply, haz, hbz, hba, hcz, hca, hcb, Ne.symm hca, Ne.symm hcb]
  have hd14 : pderiv b (fun y => christoffel g ginv y c c a) (axisPt z t) = 0 := by
    rw [pderiv_christoffel_closed hΓ hPd hQd hRd]
    simp [sq_axisPt, axisPt_apply, haz, hbz, hba, hcz, hca, Ne.symm hca, Ne.symm hcb]
  have hsum : (∑ l, (christoffel g ginv (axisPt z t) c c l
        * christoffel g ginv (axisPt z t) l b a
      - christoffel g ginv (axisPt z t) c b l
        * christoffel g ginv (axisPt z t) l c a)) = 0 := by
    refine Finset.sum_eq_zero fun l _ => ?_
    rw [christoffel_axis_ab hΓ hbz haz l t, christoffel_axis_ab hΓ hcz haz l t,
      ite_eq_right hba, ite_eq_right hca]
    ring
  rw [hd13, hd14, hsum]
  ring

/-- `Ric_{a b} = 0` on the axis for distinct non-axis indices. -/
lemma ricci_axis_ab (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s) {z a b : Fin N} (haz : a ≠ z)
    (hbz : b ≠ z) (hba : b ≠ a) (t : ℝ) :
    ricci g ginv (axisPt z t) a b = 0 := by
  unfold ricci
  refine Finset.sum_eq_zero fun μ _ => ?_
  by_cases hμz : μ = z
  · subst μ
    exact riemann_axis_zazb hΓ hPd hQd hRd haz hbz hba t
  · by_cases hμa : μ = a
    · subst μ
      exact riemann_axis_aaab hΓ hPd hQd hRd haz hbz hba t
    · by_cases hμb : μ = b
      · subst μ
        exact riemann_same_pair g ginv (axisPt z t) b a b
      · exact riemann_axis_cacb hΓ hPd hQd hRd haz hbz hba hμz hμa hμb t

/-- `Hess_{z a} = 0` on the axis. -/
lemma hess_axis_za0 (hΓ : ClosedForm g ginv P Q R)
    (hFp : ∀ s, HasDerivAt Fp (F1 s) s) (hF1d : ∀ s, HasDerivAt F1 (F2 s) s)
    {z a : Fin N} (haz : a ≠ z) (t : ℝ) :
    hess g ginv (fun y => Fp (sq y)) (axisPt z t) z a = 0 := by
  unfold hess
  have hterm : ∀ k, christoffel g ginv (axisPt z t) k z a
      * pderiv k (fun y => Fp (sq y)) (axisPt z t) = 0 := by
    intro k
    rw [christoffel_axis_za hΓ haz k t, pderiv_comp_sq hFp, sq_axisPt,
      axisPt_apply z t k]
    linear_combination (P (t * t) * t * (F1 (t * t) * (2 * t))) * ite_mul_ite_ne haz k
  rw [pderiv_pderiv_comp_sq hFp hF1d (axisPt z t) z a,
    Finset.sum_eq_zero fun k _ => hterm k, axisPt_apply z t a,
    ite_eq_right haz, ite_eq_right (Ne.symm haz)]
  ring

/-- `Hess_{a z} = 0` on the axis. -/
lemma hess_axis_az0 (hΓ : ClosedForm g ginv P Q R)
    (hFp : ∀ s, HasDerivAt Fp (F1 s) s) (hF1d : ∀ s, HasDerivAt F1 (F2 s) s)
    {z a : Fin N} (haz : a ≠ z) (t : ℝ) :
    hess g ginv (fun y => Fp (sq y)) (axisPt z t) a z = 0 := by
  unfold hess
  have hterm : ∀ k, christoffel g ginv (axisPt z t) k a z
      * pderiv k (fun y => Fp (sq y)) (axisPt z t) = 0 := by
    intro k
    rw [christoffel_axis_az hΓ haz k t, pderiv_comp_sq hFp, sq_axisPt,
      axisPt_apply z t k]
    linear_combination (P (t * t) * t * (F1 (t * t) * (2 * t))) * ite_mul_ite_ne haz k
  rw [pderiv_pderiv_comp_sq hFp hF1d (axisPt z t) a z,
    Finset.sum_eq_zero fun k _ => hterm k, axisPt_apply z t a,
    ite_eq_right haz]
  ring

/-- `Hess_{a b} = 0` on the axis, `a ≠ b` both `≠ z`. -/
lemma hess_axis_ab0 (hΓ : ClosedForm g ginv P Q R)
    (hFp : ∀ s, HasDerivAt Fp (F1 s) s) (hF1d : ∀ s, HasDerivAt F1 (F2 s) s)
    {z a b : Fin N} (haz : a ≠ z) (hbz : b ≠ z) (hba : b ≠ a) (t : ℝ) :
    hess g ginv (fun y => Fp (sq y)) (axisPt z t) a b = 0 := by
  unfold hess
  have hterm : ∀ k, christoffel g ginv (axisPt z t) k a b
      * pderiv k (fun y => Fp (sq y)) (axisPt z t) = 0 := by
    intro k
    rw [christoffel_axis_ab hΓ haz hbz k t, ite_eq_right (Ne.symm hba)]
    ring
  rw [pderiv_pderiv_comp_sq hFp hF1d (axisPt z t) a b,
    Finset.sum_eq_zero fun k _ => hterm k, axisPt_apply z t a,
    ite_eq_right haz, ite_eq_right (Ne.symm hba)]
  ring

/-- **All off-diagonal components vanish on the axis.** -/
theorem axis_offdiag (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s)
    (hFp : ∀ s, HasDerivAt Fp (F1 s) s) (hF1d : ∀ s, HasDerivAt F1 (F2 s) s)
    (z : Fin N) (t : ℝ) {σ ν : Fin N} (hσν : σ ≠ ν) :
    ricci g ginv (axisPt z t) σ ν
        + hess g ginv (fun y => Fp (sq y)) (axisPt z t) σ ν = 0 := by
  by_cases hσz : σ = z
  · subst σ
    rw [ricci_axis_za hΓ hPd hQd hRd (Ne.symm hσν) t,
      hess_axis_za0 hΓ hFp hF1d (Ne.symm hσν) t]
    ring
  · by_cases hνz : ν = z
    · subst ν
      rw [ricci_axis_az' hΓ hPd hQd hRd hσz t, hess_axis_az0 hΓ hFp hF1d hσz t]
      ring
    · rw [ricci_axis_ab hΓ hPd hQd hRd hσz hνz (Ne.symm hσν) t,
        hess_axis_ab0 hΓ hFp hF1d hσz hνz (Ne.symm hσν) t]
      ring

end AxisOffDiag2

end CartesianChart
end BryantVerification
