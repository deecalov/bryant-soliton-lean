import BryantVerification.CartesianAxis

/-! # Fréchet derivatives of the Cartesian chart data

`soliton_ortho_transfer` asks for `HasFDerivAt` of the metric entries, of the
connection and of the potential.  All of them are `C(|x|²)` times a polynomial
in the coordinates, so everything reduces to the Fréchet derivative of `sq`
and the product rule.  The derivatives themselves are packaged existentially:
downstream they are consumed through `choose`, so their closed forms are never
needed. -/

namespace BryantVerification
namespace CartesianChart

open Finset

variable {N : ℕ}

/-- The Fréchet derivative of `|x|²`. -/
lemma hasFDerivAt_sq' (y : Fin N → ℝ) :
    HasFDerivAt (fun z : Fin N → ℝ => sq z)
      (∑ i, (2 * y i) • (ContinuousLinearMap.proj i : (Fin N → ℝ) →L[ℝ] ℝ)) y := by
  have hterm : ∀ i : Fin N, HasFDerivAt (fun z : Fin N → ℝ => z i * z i)
      ((2 * y i) • (ContinuousLinearMap.proj i : (Fin N → ℝ) →L[ℝ] ℝ)) y := by
    intro i
    have hp := (ContinuousLinearMap.proj i : (Fin N → ℝ) →L[ℝ] ℝ).hasFDerivAt (x := y)
    have h2 := hp.fun_mul hp
    have he : (2 * y i) • (ContinuousLinearMap.proj i : (Fin N → ℝ) →L[ℝ] ℝ)
        = y i • ContinuousLinearMap.proj i + y i • ContinuousLinearMap.proj i := by
      rw [two_mul, add_smul]
    rw [he]
    exact h2
  exact HasFDerivAt.fun_sum fun i _ => hterm i

/-- Fréchet derivative of `C(|x|²)`, existentially. -/
lemma exists_fderiv_comp_sq {C C1 : ℝ → ℝ} (hC : ∀ s, HasDerivAt C (C1 s) s)
    (y : Fin N → ℝ) :
    ∃ D : (Fin N → ℝ) →L[ℝ] ℝ, HasFDerivAt (fun z : Fin N → ℝ => C (sq z)) D y :=
  ⟨_, (hC (sq y)).comp_hasFDerivAt y (hasFDerivAt_sq' y)⟩

/-- Fréchet derivative of a metric entry. -/
lemma exists_fderiv_gCart {A A1 B B1 : ℝ → ℝ}
    (hAd : ∀ s, HasDerivAt A (A1 s) s) (hBd : ∀ s, HasDerivAt B (B1 s) s)
    (y : Fin N → ℝ) (a b : Fin N) :
    ∃ D : (Fin N → ℝ) →L[ℝ] ℝ, HasFDerivAt (fun z => gCart A B z a b) D y := by
  obtain ⟨DA, hDA⟩ := exists_fderiv_comp_sq hAd y
  obtain ⟨DB, hDB⟩ := exists_fderiv_comp_sq hBd y
  have hpa := (ContinuousLinearMap.proj a : (Fin N → ℝ) →L[ℝ] ℝ).hasFDerivAt (x := y)
  have hpb := (ContinuousLinearMap.proj b : (Fin N → ℝ) →L[ℝ] ℝ).hasFDerivAt (x := y)
  exact ⟨_, (hDA.mul_const _).add (hDB.mul (hpa.mul hpb))⟩

/-- Fréchet derivative of a connection entry, through the closed form. -/
lemma exists_fderiv_christoffel {g ginv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    {P P1 Q Q1 R R1 : ℝ → ℝ} (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s) (y : Fin N → ℝ) (c a b : Fin N) :
    ∃ D : (Fin N → ℝ) →L[ℝ] ℝ, HasFDerivAt (fun z => christoffel g ginv z c a b) D y := by
  have he : (fun z => christoffel g ginv z c a b) = fun z =>
      P (sq z) * (z a * (if b = c then 1 else 0) + z b * (if a = c then 1 else 0))
        + Q (sq z) * ((if a = b then 1 else 0) * z c)
        + R (sq z) * (z a * z b * z c) :=
    funext fun z => hΓ z c a b
  rw [he]
  obtain ⟨DP, hDP⟩ := exists_fderiv_comp_sq hPd y
  obtain ⟨DQ, hDQ⟩ := exists_fderiv_comp_sq hQd y
  obtain ⟨DR, hDR⟩ := exists_fderiv_comp_sq hRd y
  have hpa := (ContinuousLinearMap.proj a : (Fin N → ℝ) →L[ℝ] ℝ).hasFDerivAt (x := y)
  have hpb := (ContinuousLinearMap.proj b : (Fin N → ℝ) →L[ℝ] ℝ).hasFDerivAt (x := y)
  have hpc := (ContinuousLinearMap.proj c : (Fin N → ℝ) →L[ℝ] ℝ).hasFDerivAt (x := y)
  exact ⟨_, ((hDP.mul ((hpa.mul_const _).add (hpb.mul_const _))).add
      (hDQ.mul (hpc.const_mul _))).add
    (hDR.mul ((hpa.mul hpb).mul hpc))⟩

/-- Fréchet derivative of `∂_b` of the potential. -/
lemma exists_fderiv_pderiv_pot {Fp F1 F2 : ℝ → ℝ}
    (hFp : ∀ s, HasDerivAt Fp (F1 s) s) (hF1d : ∀ s, HasDerivAt F1 (F2 s) s)
    (y : Fin N → ℝ) (b : Fin N) :
    ∃ D : (Fin N → ℝ) →L[ℝ] ℝ, HasFDerivAt (fun z => pderiv b (fun w => Fp (sq w)) z) D y := by
  have he : (fun z => pderiv b (fun w => Fp (sq w)) z)
      = fun z => F1 (sq z) * (2 * z b) :=
    funext fun z => pderiv_comp_sq hFp z b
  rw [he]
  obtain ⟨DF, hDF⟩ := exists_fderiv_comp_sq hF1d y
  have hpb := (ContinuousLinearMap.proj b : (Fin N → ℝ) →L[ℝ] ℝ).hasFDerivAt (x := y)
  exact ⟨_, hDF.mul (hpb.const_mul _)⟩

/-! ## One-dimensional side conditions through an orthogonal map -/

section OrthoSide

variable {M : Matrix (Fin N) (Fin N) ℝ}

lemma pdiff_orthoMap (m : Fin N) (y : Fin N → ℝ) (a : Fin N) :
    PDiffAt m (fun z => orthoMap M z a) y := by
  have h : (fun z : Fin N → ℝ => orthoMap M z a) = fun z => ∑ j, M a j * z j := rfl
  rw [h]
  exact PDiffAt.finsum fun j => PDiffAt.mul (pdiff_const' m (M a j) y) (pdiff_coord m j y)

lemma pdiff_gCart_ortho {A A1 B B1 : ℝ → ℝ}
    (hQtQ : ∀ i j, ∑ c, M c i * M c j = if i = j then 1 else 0)
    (hAd : ∀ s, HasDerivAt A (A1 s) s) (hBd : ∀ s, HasDerivAt B (B1 s) s)
    (m : Fin N) (y : Fin N → ℝ) (a b : Fin N) :
    PDiffAt m (fun z => gCart A B (orthoMap M z) a b) y := by
  have h : (fun z => gCart A B (orthoMap M z) a b)
      = fun z => A (sq z) * (if a = b then 1 else 0)
          + B (sq z) * (orthoMap M z a * orthoMap M z b) := by
    funext z
    show A (sq (orthoMap M z)) * _ + B (sq (orthoMap M z)) * _ = _
    rw [ortho_sq hQtQ z]
  rw [h]
  have h1 : PDiffAt m (fun z => A (sq z) * (if a = b then (1 : ℝ) else 0)) y :=
    PDiffAt.mul (pdiff_comp_sq hAd y m) (pdiff_const' m _ y)
  have h2 : PDiffAt m (fun z => B (sq z) * (orthoMap M z a * orthoMap M z b)) y :=
    PDiffAt.mul (pdiff_comp_sq hBd y m)
      (PDiffAt.mul (pdiff_orthoMap m y a) (pdiff_orthoMap m y b))
  exact DifferentiableAt.add h1 h2

lemma pdiff_christoffel_ortho {g ginv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    {P P1 Q Q1 R R1 : ℝ → ℝ}
    (hQtQ : ∀ i j, ∑ c, M c i * M c j = if i = j then 1 else 0)
    (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s)
    (m : Fin N) (x : Fin N → ℝ) (c a b : Fin N) :
    PDiffAt m (fun y => christoffel g ginv (orthoMap M y) c a b) x := by
  have h : (fun y => christoffel g ginv (orthoMap M y) c a b)
      = fun y => P (sq y) * (orthoMap M y a * (if b = c then 1 else 0)
            + orthoMap M y b * (if a = c then 1 else 0))
          + Q (sq y) * ((if a = b then 1 else 0) * orthoMap M y c)
          + R (sq y) * (orthoMap M y a * orthoMap M y b * orthoMap M y c) := by
    funext y
    rw [hΓ (orthoMap M y) c a b, ortho_sq hQtQ y]
  rw [h]
  have h1 : PDiffAt m (fun y => P (sq y)
      * (orthoMap M y a * (if b = c then (1 : ℝ) else 0)
         + orthoMap M y b * (if a = c then (1 : ℝ) else 0))) x :=
    PDiffAt.mul (pdiff_comp_sq hPd x m)
      (DifferentiableAt.add
        (PDiffAt.mul (pdiff_orthoMap m x a) (pdiff_const' m _ x))
        (PDiffAt.mul (pdiff_orthoMap m x b) (pdiff_const' m _ x)))
  have h2 : PDiffAt m (fun y => Q (sq y)
      * ((if a = b then (1 : ℝ) else 0) * orthoMap M y c)) x :=
    PDiffAt.mul (pdiff_comp_sq hQd x m)
      (PDiffAt.mul (pdiff_const' m _ x) (pdiff_orthoMap m x c))
  have h3 : PDiffAt m (fun y => R (sq y)
      * (orthoMap M y a * orthoMap M y b * orthoMap M y c)) x :=
    PDiffAt.mul (pdiff_comp_sq hRd x m)
      (PDiffAt.mul (PDiffAt.mul (pdiff_orthoMap m x a) (pdiff_orthoMap m x b))
        (pdiff_orthoMap m x c))
  exact DifferentiableAt.add (DifferentiableAt.add h1 h2) h3

lemma pdiff_pot_ortho {Fp F1 F2 : ℝ → ℝ}
    (hQtQ : ∀ i j, ∑ c, M c i * M c j = if i = j then 1 else 0)
    (hFp : ∀ s, HasDerivAt Fp (F1 s) s) (hF1d : ∀ s, HasDerivAt F1 (F2 s) s)
    (m : Fin N) (x : Fin N → ℝ) (b : Fin N) :
    PDiffAt m (fun y => pderiv b (fun w => Fp (sq w)) (orthoMap M y)) x := by
  have h : (fun y => pderiv b (fun w => Fp (sq w)) (orthoMap M y))
      = fun y => F1 (sq y) * (2 * orthoMap M y b) := by
    funext y
    rw [pderiv_comp_sq hFp (orthoMap M y) b, ortho_sq hQtQ y]
  rw [h]
  exact PDiffAt.mul (pdiff_comp_sq hF1d x m)
    (PDiffAt.mul (pdiff_const' m 2 x) (pdiff_orthoMap m x b))

end OrthoSide

/-! ## The Householder reflection onto the axis

For any point `x` the reflection in the hyperplane orthogonal to
`v = x − |x|·e_z` is an orthogonal matrix carrying `x` to the axis point
`|x|·e_z`.  The square root enters only these constants — nothing ever
differentiates it.  The degenerate case `v = 0` (the point already on the
axis) costs nothing: each entry of the matrix degrades to the identity
because the numerators vanish with `v`. -/

noncomputable def housV (z : Fin N) (x : Fin N → ℝ) : Fin N → ℝ :=
  fun k => x k - Real.sqrt (sq x) * (if k = z then 1 else 0)

noncomputable def hous (z : Fin N) (x : Fin N → ℝ) : Matrix (Fin N) (Fin N) ℝ :=
  Matrix.of fun i j => (if i = j then 1 else 0)
    - 2 * housV z x i * housV z x j / sq (housV z x)

lemma sq_nonneg' (x : Fin N → ℝ) : 0 ≤ sq x :=
  Finset.sum_nonneg fun i _ => mul_self_nonneg (x i)

lemma sq_eq_zero' {v : Fin N → ℝ} (h : sq v = 0) (k : Fin N) : v k = 0 := by
  unfold sq at h
  have h0 : ∀ i ∈ Finset.univ, (0 : ℝ) ≤ v i * v i := fun i _ => mul_self_nonneg (v i)
  exact mul_self_eq_zero.mp
    ((Finset.sum_eq_zero_iff_of_nonneg h0).mp h k (Finset.mem_univ k))

lemma sum_coord_ite' (x : Fin N → ℝ) (z : Fin N) :
    (∑ k, x k * (if k = z then (1 : ℝ) else 0)) = x z := by
  rw [Finset.sum_eq_single z]
  · simp
  · intro b _ hb
    rw [ite_eq_right hb]
    ring
  · intro h
    exact absurd (Finset.mem_univ z) h

lemma sum_delta_mul_delta (i j : Fin N) :
    (∑ c, (if i = c then (1 : ℝ) else 0) * (if j = c then 1 else 0))
      = if i = j then 1 else 0 := by
  rw [Finset.sum_eq_single i]
  · have hii : (if i = i then (1 : ℝ) else 0) = 1 := by simp
    rw [hii, one_mul, ite_eq_symm j i]
  · intro b _ hb
    rw [ite_eq_right (Ne.symm hb)]
    ring
  · intro h
    exact absurd (Finset.mem_univ i) h

/-- `|v|² = 2(|x|² − |x|·x_z)`: the Householder inner-product identity. -/
lemma housV_sq (z : Fin N) (x : Fin N → ℝ) :
    sq (housV z x) = 2 * (sq x - Real.sqrt (sq x) * x z) := by
  have hterm : ∀ k, housV z x k * housV z x k
      = x k * x k
        - 2 * Real.sqrt (sq x) * (x k * (if k = z then 1 else 0))
        + Real.sqrt (sq x) * Real.sqrt (sq x)
            * ((if k = z then 1 else 0) * (if k = z then 1 else 0)) := by
    intro k
    unfold housV
    ring
  show (∑ k, housV z x k * housV z x k) = _
  rw [Finset.sum_congr rfl fun k _ => hterm k]
  simp only [ite_mul_self]
  rw [Finset.sum_add_distrib, Finset.sum_sub_distrib, sum_coord_self,
    ← Finset.mul_sum, sum_coord_ite', ← Finset.mul_sum, sum_ite_one z,
    Real.mul_self_sqrt (sq_nonneg' x)]
  ring

lemma hous_degenerate {z : Fin N} {x : Fin N → ℝ} (hS : sq (housV z x) = 0)
    (i j : Fin N) : hous z x i j = if i = j then 1 else 0 := by
  show (if i = j then (1 : ℝ) else 0)
      - 2 * housV z x i * housV z x j / sq (housV z x) = _
  rw [sq_eq_zero' hS i]
  ring

/-- The reflection is orthogonal (rows). -/
lemma hous_mul_self (z : Fin N) (x : Fin N → ℝ) (a b : Fin N) :
    (∑ c, hous z x a c * hous z x b c) = if a = b then 1 else 0 := by
  by_cases hS : sq (housV z x) = 0
  · rw [Finset.sum_congr rfl fun c _ => by
      rw [hous_degenerate hS a c, hous_degenerate hS b c]]
    exact sum_delta_mul_delta a b
  · have hterm : ∀ c, hous z x a c * hous z x b c
        = (if a = c then (1 : ℝ) else 0) * (if b = c then 1 else 0)
          - 2 * housV z x b / sq (housV z x)
              * ((if a = c then 1 else 0) * housV z x c)
          - 2 * housV z x a / sq (housV z x)
              * ((if b = c then 1 else 0) * housV z x c)
          + 4 * housV z x a * housV z x b / (sq (housV z x) * sq (housV z x))
              * (housV z x c * housV z x c) := by
      intro c
      show ((if a = c then (1 : ℝ) else 0)
            - 2 * housV z x a * housV z x c / sq (housV z x))
          * ((if b = c then 1 else 0)
            - 2 * housV z x b * housV z x c / sq (housV z x)) = _
      ring
    rw [Finset.sum_congr rfl fun c _ => hterm c]
    rw [Finset.sum_add_distrib, Finset.sum_sub_distrib, Finset.sum_sub_distrib,
      sum_delta_mul_delta a b, ← Finset.mul_sum, sum_ite_left (housV z x) a,
      ← Finset.mul_sum, sum_ite_left (housV z x) b, ← Finset.mul_sum, sum_coord_self]
    field_simp
    ring

/-- The reflection is orthogonal (columns). -/
lemma hous_mul_self' (z : Fin N) (x : Fin N → ℝ) (a b : Fin N) :
    (∑ c, hous z x c a * hous z x c b) = if a = b then 1 else 0 := by
  have hsymm : ∀ i j, hous z x i j = hous z x j i := by
    intro i j
    show (if i = j then (1 : ℝ) else 0)
        - 2 * housV z x i * housV z x j / sq (housV z x)
      = (if j = i then 1 else 0)
        - 2 * housV z x j * housV z x i / sq (housV z x)
    rw [ite_eq_symm i j]
    ring
  rw [Finset.sum_congr rfl fun c _ => by rw [hsymm c a, hsymm c b]]
  exact hous_mul_self z x a b

lemma housV_inner (z : Fin N) (x : Fin N → ℝ) :
    (∑ j, housV z x j * x j) = sq x - Real.sqrt (sq x) * x z := by
  have hterm : ∀ j, housV z x j * x j
      = x j * x j - Real.sqrt (sq x) * (x j * (if j = z then 1 else 0)) := by
    intro j
    unfold housV
    ring
  rw [Finset.sum_congr rfl fun j _ => hterm j, Finset.sum_sub_distrib,
    sum_coord_self, ← Finset.mul_sum, sum_coord_ite']

/-- **The reflection carries `x` to the axis.** -/
lemma orthoMap_hous (z : Fin N) (x : Fin N → ℝ) :
    orthoMap (hous z x) x = axisPt z (Real.sqrt (sq x)) := by
  funext i
  show (∑ j, hous z x i j * x j) = Real.sqrt (sq x) * (if i = z then 1 else 0)
  by_cases hS : sq (housV z x) = 0
  · rw [Finset.sum_congr rfl fun j _ => by rw [hous_degenerate hS i j],
      sum_ite_left x i]
    have hv : x i - Real.sqrt (sq x) * (if i = z then 1 else 0) = 0 :=
      sq_eq_zero' hS i
    linarith
  · have hterm : ∀ j, hous z x i j * x j
        = (if i = j then (1 : ℝ) else 0) * x j
          - 2 * housV z x i / sq (housV z x) * (housV z x j * x j) := by
      intro j
      show ((if i = j then (1 : ℝ) else 0)
            - 2 * housV z x i * housV z x j / sq (housV z x)) * x j = _
      ring
    rw [Finset.sum_congr rfl fun j _ => hterm j, Finset.sum_sub_distrib,
      sum_ite_left x i, ← Finset.mul_sum, housV_inner z x]
    have key : sq x - Real.sqrt (sq x) * x z = sq (housV z x) / 2 := by
      rw [housV_sq z x]
      ring
    rw [key]
    have hc : 2 * housV z x i / sq (housV z x) * (sq (housV z x) / 2)
        = housV z x i := by
      field_simp
    rw [hc]
    show x i - (x i - Real.sqrt (sq x) * (if i = z then 1 else 0)) = _
    ring

/-! ## The equation transfers from the axis to all of `ℝⁿ` -/

/-- **If the soliton equation holds on the axis, it holds everywhere.**

For every point `x`, the Householder reflection taking `x` to the axis point
`|x|·e_z` is an isometry of the rotationally symmetric metric, so the equation
at `axisPt z |x|` — supplied on the whole axis — forces it at `x`.  The
degenerate case (`x` already on the axis, including the origin) is covered by
the same reflection, which then degrades to the identity. -/
theorem soliton_global_of_axis {A A1 B B1 P P1 Q Q1 R R1 Fp F1 F2 : ℝ → ℝ}
    {z : Fin N}
    (hAd : ∀ s, HasDerivAt A (A1 s) s) (hBd : ∀ s, HasDerivAt B (B1 s) s)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s)
    (hFp : ∀ s, HasDerivAt Fp (F1 s) s) (hF1d : ∀ s, HasDerivAt F1 (F2 s) s)
    (hAne : ∀ s, A s ≠ 0) (hnorm : ∀ s, A s + s * B s = 1)
    (hP : ∀ s, A s * P s = A1 s) (hQ : ∀ s, Q s = B s - A1 s)
    (hR : ∀ s, A s * R s = A s * B1 s - 2 * A1 s * B s)
    (hsolAxis : ∀ (t : ℝ) (σ ν : Fin N),
      ricci (gCart A B) (ginvCart A B) (axisPt z t) σ ν
        + hess (gCart A B) (ginvCart A B) (fun y => Fp (sq y)) (axisPt z t) σ ν = 0)
    (x : Fin N → ℝ) (σ ν : Fin N) :
    ricci (gCart A B) (ginvCart A B) x σ ν
      + hess (gCart A B) (ginvCart A B) (fun y => Fp (sq y)) x σ ν = 0 := by
  have hΓ : ClosedForm (N := N) (gCart A B) (ginvCart A B) P Q R :=
    fun y k i j => christoffel_gCart hAd hBd hAne hnorm hP hQ hR y k i j
  have hQQt := hous_mul_self z x
  have hQtQ := hous_mul_self' z x
  have hmap := orthoMap_hous z x
  choose Gd hGd using fun (w : Fin N → ℝ) (a b : Fin N) =>
    exists_fderiv_gCart hAd hBd w a b
  choose GamD hGamD using fun (c a b : Fin N) =>
    exists_fderiv_christoffel hΓ hPd hQd hRd (orthoMap (hous z x) x) c a b
  choose fD hfD using fun (w : Fin N → ℝ) => exists_fderiv_comp_sq hFp w
  choose fD2 hfD2 using fun (b : Fin N) =>
    exists_fderiv_pderiv_pot hFp hF1d (orthoMap (hous z x) x) b
  refine soliton_ortho_transfer (Q := hous z x) hQQt hQtQ
    (gCart_ortho_invariant A B hQtQ) (ginvCart_ortho_invariant A B hQtQ)
    (cart_potential_ortho_invariant Fp hQtQ)
    (fun y a b => gCart_symm A B y a b)
    (fun y m l => ginvCart_symm A B (orthoMap (hous z x) y) m l)
    (fun y m l => ginvCart_mul_gCart A B (orthoMap (hous z x) y) (hAne _) (hnorm _) m l)
    (fun y a b => hGd (orthoMap (hous z x) y) a b)
    (fun y m a b => pdiff_gCart_ortho hQtQ hAd hBd m y a b)
    (fun c a b => hGamD c a b)
    (fun m c a b => pdiff_christoffel_ortho hQtQ hΓ hPd hQd hRd m x c a b)
    (fun y => hfD (orthoMap (hous z x) y))
    (fun b => hfD2 b)
    (fun m b => pdiff_pot_ortho hQtQ hFp hF1d m x b)
    ?_ σ ν
  intro a b
  rw [hmap]
  exact hsolAxis (Real.sqrt (sq x)) a b

end CartesianChart
end BryantVerification
