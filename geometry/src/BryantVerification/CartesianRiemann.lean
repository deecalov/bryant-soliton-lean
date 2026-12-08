import BryantVerification.CartesianCoefficients

/-!
# The full Riemann tensor of a radial Cartesian metric

The closed connection has three scalar coefficients. Its curvature has
three coefficients as well; the derivative of the cubic coefficient cancels.
This formula retains all four tensor slots, not just Ricci contractions.
-/

namespace BryantVerification.CartesianChart

open Finset

variable {N : ℕ}
variable {g ginv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
variable {P P1 Q Q1 R R1 : ℝ → ℝ}

lemma christoffel_contract_vector (hΓ : ClosedForm g ginv P Q R)
    (x V : Fin N → ℝ) (k i : Fin N) :
    (∑ l, christoffel g ginv x k i l * V l) =
      P (sq x) * x i * V k + Q (sq x) * x k * V i
      + (P (sq x) * (if i = k then 1 else 0) + R (sq x) * x i * x k)
        * ∑ l, x l * V l := by
  calc
    _ = ∑ l, (P (sq x) * x i * (if l = k then V l else 0)
        + Q (sq x) * x k * (if l = i then V l else 0)
        + (P (sq x) * (if i = k then 1 else 0) + R (sq x) * x i * x k)
          * (x l * V l)) := by
      apply Finset.sum_congr rfl
      intro l _
      rw [hΓ]
      rw [ite_eq_symm i l]
      split_ifs <;> ring
    _ = _ := by
      rw [Finset.sum_add_distrib, Finset.sum_add_distrib]
      simp only [← Finset.mul_sum, Finset.sum_ite_eq', Finset.mem_univ, ite_true]

lemma christoffel_contract_radius (hΓ : ClosedForm g ginv P Q R)
    (x : Fin N → ℝ) (i j : Fin N) :
    (∑ l, x l * christoffel g ginv x l i j) =
      (2 * P (sq x) + R (sq x) * sq x) * x i * x j
        + Q (sq x) * sq x * (if i = j then 1 else 0) := by
  calc
    _ = ∑ l, (P (sq x) * x i * (if l = j then x l else 0)
        + P (sq x) * x j * (if l = i then x l else 0)
        + (Q (sq x) * (if i = j then 1 else 0) + R (sq x) * x i * x j)
          * (x l * x l)) := by
      apply Finset.sum_congr rfl
      intro l _
      rw [hΓ]
      rw [ite_eq_symm i l, ite_eq_symm j l]
      split_ifs <;> ring
    _ = _ := by
      rw [Finset.sum_add_distrib, Finset.sum_add_distrib]
      simp only [← Finset.mul_sum, Finset.sum_ite_eq', Finset.mem_univ, ite_true,
        sum_coord_self]
      ring

noncomputable def curvatureC (P Q : ℝ → ℝ) (s : ℝ) : ℝ :=
  Q s - P s + P s * Q s * s

noncomputable def curvatureD (Q Q1 R : ℝ → ℝ) (s : ℝ) : ℝ :=
  2 * Q1 s + Q s ^ 2 + Q s * R s * s - R s

noncomputable def curvatureE (P P1 R : ℝ → ℝ) (s : ℝ) : ℝ :=
  2 * P1 s - P s ^ 2 - P s * R s * s - R s

theorem riemann_closed (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s) (x : Fin N → ℝ) (ρ σ μ ν : Fin N) :
    riemann g ginv x ρ σ μ ν =
      curvatureC P Q (sq x) *
        ((if ρ = μ then 1 else 0) * (if σ = ν then 1 else 0)
          - (if ρ = ν then 1 else 0) * (if σ = μ then 1 else 0))
      + curvatureD Q Q1 R (sq x) * x ρ *
        ((if σ = ν then 1 else 0) * x μ - (if σ = μ then 1 else 0) * x ν)
      + curvatureE P P1 R (sq x) * x σ *
        ((if ρ = ν then 1 else 0) * x μ - (if ρ = μ then 1 else 0) * x ν) := by
  unfold riemann
  rw [pderiv_christoffel_closed hΓ hPd hQd hRd,
    pderiv_christoffel_closed hΓ hPd hQd hRd, Finset.sum_sub_distrib,
    christoffel_contract_vector hΓ, christoffel_contract_vector hΓ,
    christoffel_contract_radius hΓ, christoffel_contract_radius hΓ]
  simp only [hΓ, curvatureC, curvatureD, curvatureE]
  simp only [ite_eq_symm σ ρ, ite_eq_symm μ ρ, ite_eq_symm ν ρ,
    ite_eq_symm μ σ, ite_eq_symm ν σ, ite_eq_symm ν μ]
  ring

theorem ricci_closed (hΓ : ClosedForm g ginv P Q R)
    (hPd : ∀ s, HasDerivAt P (P1 s) s) (hQd : ∀ s, HasDerivAt Q (Q1 s) s)
    (hRd : ∀ s, HasDerivAt R (R1 s) s) (x : Fin N → ℝ) (σ ν : Fin N) :
    ricci g ginv x σ ν =
      (((N : ℝ) - 1) * curvatureC P Q (sq x) + curvatureD Q Q1 R (sq x) * sq x)
        * (if σ = ν then 1 else 0)
      - (curvatureD Q Q1 R (sq x) + ((N : ℝ) - 1) * curvatureE P P1 R (sq x)) * x σ * x ν := by
  unfold ricci
  calc
    _ = ∑ μ, ((curvatureC P Q (sq x) * (if σ = ν then 1 else 0)
          - curvatureE P P1 R (sq x) * x σ * x ν)
        + (-curvatureC P Q (sq x) * (if σ = ν then 1 else 0)
          + curvatureE P P1 R (sq x) * x σ * x ν) * (if μ = ν then 1 else 0)
        + (-curvatureD Q Q1 R (sq x) * x σ * x ν) * (if μ = σ then 1 else 0)
        + (curvatureD Q Q1 R (sq x) * (if σ = ν then 1 else 0)) * (x μ * x μ)) := by
      apply Finset.sum_congr rfl
      intro μ _
      rw [riemann_closed hΓ hPd hQd hRd]
      by_cases hμν : μ = ν
      · subst μ
        by_cases hνσ : ν = σ
        · subst ν; simp only [ite_true]; ring
        · simp only [hνσ, Ne.symm hνσ, ite_false, ite_true]; ring
      · by_cases hμσ : μ = σ
        · subst μ
          simp only [hμν, ite_false, ite_true]
          ring
        · simp only [hμν, hμσ, Ne.symm hμσ, ite_false, ite_true]
          ring
    _ = _ := by
      rw [Finset.sum_add_distrib, Finset.sum_add_distrib, Finset.sum_add_distrib]
      simp only [← Finset.mul_sum, Finset.sum_const, Finset.card_univ, Fintype.card_fin,
        nsmul_eq_mul, Finset.sum_ite_eq', Finset.mem_univ, ite_true, mul_one, sum_coord_self]
      ring

end BryantVerification.CartesianChart
