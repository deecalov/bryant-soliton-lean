import BryantVerification.CovarianceTransfer

/-! # A concrete witness that the transfer theorem is not vacuous -/

namespace BryantVerification
namespace ShearWitness

open Finset

/-! ## The data -/

/-- The shear `ψ(x) = (x₀ + x₁², x₁)` of the plane. Its second derivative does
not vanish, so the inhomogeneous term `∂ᵢ∂ⱼψ` of the transformation law is
genuinely present. -/
noncomputable def psi (x : Fin 2 → ℝ) : Fin 2 → ℝ :=
  fun c => if c = 0 then x 0 + (x 1) ^ 2 else x 1

/-- The flat metric; it is its own inverse. -/
noncomputable def flat (_ : Fin 2 → ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  Matrix.of fun i j => if i = j then 1 else 0

/-- The Jacobian of the shear. -/
noncomputable def jac (x : Fin 2 → ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  Matrix.of fun c m =>
    if c = 0 then (if m = 0 then 1 else 2 * x 1) else (if m = 0 then 0 else 1)

/-- Its inverse. -/
noncomputable def jacInv (x : Fin 2 → ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  Matrix.of fun c m =>
    if c = 0 then (if m = 0 then 1 else (-2) * x 1) else (if m = 0 then 0 else 1)

/-- The velocity of the coordinate line through `ψ`: by definition the `m`-th
column of the Jacobian, so the compatibility field of `PullbackData` is `rfl`. -/
noncomputable def vel (y : Fin 2 → ℝ) (m : Fin 2) : Fin 2 → ℝ := fun c => jac y c m

/-! ## Elementary derivative facts -/

@[simp] lemma pderiv_const {N : ℕ} (i : Fin N) (c : ℝ) (x : Fin N → ℝ) :
    pderiv i (fun _ => c) x = 0 := by
  simp [pderiv]

lemma pdiff_const {N : ℕ} (i : Fin N) (c : ℝ) (x : Fin N → ℝ) :
    PDiffAt i (fun _ => c) x :=
  differentiableAt_const c

lemma pdiff_of_eq_const {N : ℕ} {i : Fin N} {F : (Fin N → ℝ) → ℝ} {x : Fin N → ℝ}
    (c : ℝ) (h : ∀ y, F y = c) : PDiffAt i F x := by
  have hF : F = fun _ => c := funext h
  rw [hF]
  exact pdiff_const i c x

lemma pderiv_of_eq_const {N : ℕ} {i : Fin N} {F : (Fin N → ℝ) → ℝ} {x : Fin N → ℝ}
    (c : ℝ) (h : ∀ y, F y = c) : pderiv i F x = 0 := by
  have hF : F = fun _ => c := funext h
  rw [hF]
  exact pderiv_const i c x

lemma update_ne {N : ℕ} {i j : Fin N} (h : i ≠ j) (x : Fin N → ℝ) :
    (fun t => Function.update x i t j) = fun _ => x j :=
  funext fun _ => Function.update_of_ne (Ne.symm h) _ _

lemma pdiff_coord {N : ℕ} (i j : Fin N) (x : Fin N → ℝ) :
    PDiffAt i (fun y => y j) x := by
  by_cases h : i = j
  · subst h
    have hu : (fun t => Function.update x i t i) = fun t => t :=
      funext fun t => Function.update_self ..
    simp only [PDiffAt, hu]
    exact differentiableAt_id
  · simp only [PDiffAt, update_ne h x]
    exact differentiableAt_const _

@[simp] lemma pderiv_coord {N : ℕ} (i j : Fin N) (x : Fin N → ℝ) :
    pderiv i (fun y => y j) x = if i = j then 1 else 0 := by
  by_cases h : i = j
  · subst h
    simp [pderiv]
  · simp [pderiv, update_ne h x, h]

@[simp] lemma pderiv_const_mul_coord {N : ℕ} (a : ℝ) (m j : Fin N) (x : Fin N → ℝ) :
    pderiv m (fun z => a * z j) x = if m = j then a else 0 := by
  rw [pderiv_mul (pdiff_const m a x) (pdiff_coord m j x), pderiv_const, pderiv_coord]
  by_cases h : m = j <;> simp [h]

lemma pdiff_const_mul_coord {N : ℕ} (a : ℝ) (m j : Fin N) (x : Fin N → ℝ) :
    PDiffAt m (fun z => a * z j) x :=
  PDiffAt.mul (pdiff_const m a x) (pdiff_coord m j x)

/-! ## The Jacobian is invertible; its partials are constants -/

lemma fin2_cases (a : Fin 2) : a = 0 ∨ a = 1 := by revert a; decide

lemma jac_mul_jacInv (x : Fin 2 → ℝ) (a b : Fin 2) :
    ∑ c, jac x a c * jacInv x c b = if a = b then 1 else 0 := by
  fin_cases a <;> fin_cases b <;> simp [jac, jacInv, Fin.sum_univ_two]

lemma jacInv_mul_jac (x : Fin 2 → ℝ) (a b : Fin 2) :
    ∑ c, jacInv x a c * jac x c b = if a = b then 1 else 0 := by
  fin_cases a <;> fin_cases b <;> simp [jac, jacInv, Fin.sum_univ_two]

lemma pderiv_jac (m c s : Fin 2) (x : Fin 2 → ℝ) :
    pderiv m (fun z => jac z c s) x = if c = 0 ∧ s = 1 ∧ m = 1 then 2 else 0 := by
  fin_cases c <;> fin_cases s <;> fin_cases m <;> simp [jac]

lemma pdiff_jac (m c s : Fin 2) (x : Fin 2 → ℝ) :
    PDiffAt m (fun z => jac z c s) x := by
  rcases fin2_cases c with hc | hc <;> rcases fin2_cases s with hs | hs <;> subst hc <;> subst hs
  · exact pdiff_of_eq_const 1 (fun y => by simp [jac])
  · have h : (fun z : Fin 2 → ℝ => jac z 0 1) = fun z => 2 * z 1 :=
      funext fun z => by simp [jac]
    rw [h]
    exact pdiff_const_mul_coord 2 m 1 x
  · exact pdiff_of_eq_const 0 (fun y => by simp [jac])
  · exact pdiff_of_eq_const 1 (fun y => by simp [jac])

lemma pdiff_jacInv (m c s : Fin 2) (x : Fin 2 → ℝ) :
    PDiffAt m (fun z => jacInv z c s) x := by
  rcases fin2_cases c with hc | hc <;> rcases fin2_cases s with hs | hs <;> subst hc <;> subst hs
  · exact pdiff_of_eq_const 1 (fun y => by simp [jacInv])
  · have h : (fun z : Fin 2 → ℝ => jacInv z 0 1) = fun z => (-2) * z 1 :=
      funext fun z => by simp [jacInv]
    rw [h]
    exact pdiff_const_mul_coord (-2) m 1 x
  · exact pdiff_of_eq_const 0 (fun y => by simp [jacInv])
  · exact pdiff_of_eq_const 1 (fun y => by simp [jacInv])

lemma pdiff_pderiv_jac (m n c s : Fin 2) (x : Fin 2 → ℝ) :
    PDiffAt m (fun y => pderiv n (fun z => jac z c s) y) x :=
  pdiff_of_eq_const _ (fun y => pderiv_jac n c s y)

lemma pderiv_pderiv_jac (m n c s : Fin 2) (x : Fin 2 → ℝ) :
    pderiv m (fun y => pderiv n (fun z => jac z c s) y) x = 0 :=
  pderiv_of_eq_const _ (fun y => pderiv_jac n c s y)

/-! ## The flat metric has vanishing connection, curvature and Hessian -/

lemma flat_symm (y : Fin 2 → ℝ) (a b : Fin 2) : flat y a b = flat y b a := by
  by_cases h : a = b
  · rw [h]
  · simp [flat, h, Ne.symm h]

lemma flat_inv_mul (y : Fin 2 → ℝ) (m l : Fin 2) :
    ∑ c, flat y m c * flat y l c = if m = l then 1 else 0 := by
  fin_cases m <;> fin_cases l <;> simp [flat]

lemma flat_christoffel (z : Fin 2 → ℝ) (c a b : Fin 2) :
    christoffel flat flat z c a b = 0 := by
  unfold christoffel
  have hz : ∀ (i j k : Fin 2), pderiv i (fun y => flat y j k) z = 0 := by
    intro i j k
    exact pderiv_of_eq_const _ (fun _ => rfl)
  simp [hz]

lemma flat_riemann (z : Fin 2 → ℝ) (ρ σ μ ν : Fin 2) :
    riemann flat flat z ρ σ μ ν = 0 := by
  unfold riemann
  simp only [flat_christoffel, pderiv_const, mul_zero, sub_self,
    Finset.sum_const_zero, add_zero]

lemma flat_ricci (z : Fin 2 → ℝ) (σ ν : Fin 2) : ricci flat flat z σ ν = 0 := by
  unfold ricci
  simp [flat_riemann]

lemma flat_hess (z : Fin 2 → ℝ) (i j : Fin 2) :
    hess flat flat (fun _ => (0 : ℝ)) z i j = 0 := by
  unfold hess
  simp [flat_christoffel]

/-! ## The shear satisfies `PullbackData` -/

theorem shear_hasDerivAt (y : Fin 2 → ℝ) (m : Fin 2) :
    HasDerivAt (fun t => psi (Function.update y m t)) (vel y m) (y m) := by
  rw [hasDerivAt_pi]
  intro i
  rcases fin2_cases m with hm | hm <;> rcases fin2_cases i with hi | hi <;>
    subst hm <;> subst hi
  · have h : (fun t => psi (Function.update y 0 t) 0) = fun t => t + (y 1) ^ 2 := by
      funext t
      simp [psi, Function.update_self]
    have hv : vel y 0 0 = 1 := by simp [vel, jac]
    rw [h, hv]
    simpa using (hasDerivAt_id (y 0)).add_const ((y 1) ^ 2)
  · have h : (fun t => psi (Function.update y 0 t) 1) = fun _ => y 1 := by
      funext t
      simp [psi]
    have hv : vel y 0 1 = 0 := by simp [vel, jac]
    rw [h, hv]
    exact hasDerivAt_const _ _
  · have h : (fun t => psi (Function.update y 1 t) 0) = fun t => y 0 + t ^ 2 := by
      funext t
      simp [psi, Function.update_self]
    have hv : vel y 1 0 = 2 * y 1 := by simp [vel, jac]
    rw [h, hv]
    have hp := (hasDerivAt_pow 2 (y 1)).const_add (y 0)
    simpa using hp
  · have h : (fun t => psi (Function.update y 1 t) 1) = fun t => t := by
      funext t
      simp [psi, Function.update_self]
    have hv : vel y 1 1 = 1 := by simp [vel, jac]
    rw [h, hv]
    exact hasDerivAt_id (y 1)

/-- The shear, the flat metric and the explicit inverse Jacobian satisfy every
hypothesis of the transfer theorems, at every point. -/
theorem shear_data :
    PullbackData flat flat jac jacInv psi (fun _ _ _ => 0) vel where
  gsymm := flat_symm
  ginvsymm := fun y m l => flat_symm (psi y) m l
  ginvmul := fun y m l => flat_inv_mul (psi y) m l
  jk := fun y a b => jac_mul_jacInv y a b
  kj := fun y a b => jacInv_mul_jac y a b
  gF := by
    intro y a b
    have h : (fun z : Fin 2 → ℝ => flat z a b)
        = fun _ => (if a = b then (1 : ℝ) else 0) := rfl
    rw [h]
    exact hasFDerivAt_const _ _
  psi := shear_hasDerivAt
  jv := fun _ _ _ => rfl
  gd := by
    intro y m a b
    exact pdiff_of_eq_const (if a = b then (1 : ℝ) else 0) (fun _ => rfl)
  jd := fun y m a c => pdiff_jac m a c y
  jsymm := by
    intro y c a b
    rw [pderiv_jac, pderiv_jac]
    by_cases h1 : c = 0 <;> by_cases h2 : a = 1 <;> by_cases h3 : b = 1 <;>
      simp [h1, h2, h3]

/-! ## The remaining differentiability side conditions -/

lemma shear_pbRaw (y : Fin 2 → ℝ) (c i j : Fin 2) :
    pbRaw flat flat jac psi y c i j = pderiv i (fun z => jac z c j) y := by
  unfold pbRaw
  simp [flat_christoffel]

lemma shear_pbRaw_const (y : Fin 2 → ℝ) (c i j : Fin 2) :
    pbRaw flat flat jac psi y c i j = if c = 0 ∧ j = 1 ∧ i = 1 then 2 else 0 := by
  rw [shear_pbRaw, pderiv_jac]

/-! ## The two conclusions -/

/-- **Non-vacuity.** The transformed connection is genuinely nonzero: the shear's
second derivative survives into `Γ[ψ*g]`, so the transfer theorem is not a
statement about a degenerate situation. -/
theorem shear_christoffel_eq_two (x : Fin 2 → ℝ) :
    christoffel (pullbackMetric flat psi jac) (pullbackMetricInv flat psi jacInv)
        x 0 1 1 = 2 := by
  rw [christoffel_pullback_all shear_data]
  unfold pullbackChristoffel
  have h : ∀ c : Fin 2,
      jacInv x 0 c *
          ((∑ a, ∑ b, christoffel flat flat (psi x) c a b * jac x a 1 * jac x b 1)
            + pderiv 1 (fun y => jac y c 1) x)
        = jacInv x 0 c * pderiv 1 (fun y => jac y c 1) x := by
    intro c
    simp [flat_christoffel]
  rw [Finset.sum_congr rfl fun c _ => h c, Fin.sum_univ_two, pderiv_jac, pderiv_jac]
  simp [jacInv]

/-- **Yet its Ricci vanishes** — by covariance, not by a separate computation. -/
theorem shear_ricci_zero (x : Fin 2 → ℝ) (σ ν : Fin 2) :
    ricci (pullbackMetric flat psi jac) (pullbackMetricInv flat psi jacInv) x σ ν = 0 := by
  rw [ricci_pullbackMetric shear_data
    (hRawd := fun m c i j => pdiff_of_eq_const _ (fun y => shear_pbRaw_const y c i j))
    (hKd := fun m a c => pdiff_jacInv m a c x)
    (hGamF := by
      intro c a b
      have h : (fun z : Fin 2 → ℝ => christoffel flat flat z c a b) = fun _ => (0 : ℝ) :=
        funext fun z => flat_christoffel z c a b
      rw [h]
      exact hasFDerivAt_const _ _)
    (hGamd := fun m c a b => pdiff_of_eq_const _ (fun y => flat_christoffel (psi y) c a b))
    (hJ2d := fun m c n s => pdiff_pderiv_jac m n c s x)
    (hJ2symm := fun c s m n => by
      rw [pderiv_pderiv_jac, pderiv_pderiv_jac])
    σ ν]
  simp [flat_ricci]

/-- **The soliton equation transfers.** Instantiating `soliton_pullback` on this
shear: the flat metric with zero potential solves it, hence so does the pullback. -/
theorem shear_soliton (x : Fin 2 → ℝ) (σ ν : Fin 2) :
    ricci (pullbackMetric flat psi jac) (pullbackMetricInv flat psi jacInv) x σ ν
        + hess (pullbackMetric flat psi jac) (pullbackMetricInv flat psi jacInv)
            (fun z => (fun _ : Fin 2 → ℝ => (0 : ℝ)) (psi z)) x σ ν
      = 0 := by
  refine soliton_pullback (f := fun _ => (0 : ℝ)) shear_data
    (hRawd := fun m c i j => pdiff_of_eq_const _ (fun y => shear_pbRaw_const y c i j))
    (hKd := fun m a c => pdiff_jacInv m a c x)
    (hGamF := by
      intro c a b
      have h : (fun z : Fin 2 → ℝ => christoffel flat flat z c a b) = fun _ => (0 : ℝ) :=
        funext fun z => flat_christoffel z c a b
      rw [h]
      exact hasFDerivAt_const _ _)
    (hGamd := fun m c a b => pdiff_of_eq_const _ (fun y => flat_christoffel (psi y) c a b))
    (hJ2d := fun m c n s => pdiff_pderiv_jac m n c s x)
    (hJ2symm := fun c s m n => by rw [pderiv_pderiv_jac, pderiv_pderiv_jac])
    (hfF := fun y => hasFDerivAt_const _ _)
    (hfF2 := by
      intro b
      have h : (fun z : Fin 2 → ℝ => pderiv b (fun _ : Fin 2 → ℝ => (0 : ℝ)) z)
          = fun _ => (0 : ℝ) := funext fun z => pderiv_const b 0 z
      rw [h]
      exact hasFDerivAt_const _ _)
    (hfd := fun m b => pdiff_of_eq_const _ (fun y => pderiv_const b 0 (psi y)))
    ?_ σ ν
  intro a b
  rw [flat_ricci, flat_hess]
  ring

end ShearWitness
end BryantVerification
