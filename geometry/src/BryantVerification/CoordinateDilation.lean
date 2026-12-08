import BryantVerification.CartesianChart
import Mathlib.Analysis.Calculus.Deriv.CompMul

/-! # Constant dilations of the coordinate tensor equation

The derivative identities hold even when a derivative is undefined, using
the zero convention for `deriv`.  No additional regularity is assumed.
-/

namespace BryantVerification

open Finset

variable {N : ℕ}

theorem pderiv_const_mul (a : ℝ) (f : (Fin N → ℝ) → ℝ) (x : Fin N → ℝ)
    (i : Fin N) :
    pderiv i (fun y => a * f y) x = a * pderiv i f x := by
  unfold pderiv
  simpa only [smul_eq_mul] using
    (deriv_fun_const_smul_field a (fun t => f (Function.update x i t)) (x := x i))

theorem pderiv_dilation (a : ℝ) (f : (Fin N → ℝ) → ℝ) (x : Fin N → ℝ)
    (i : Fin N) :
    pderiv i (fun y => f (a • y)) x = a * pderiv i f (a • x) := by
  have hu (t : ℝ) : a • Function.update x i t =
      Function.update (a • x) i (a * t) := by
    funext j
    by_cases h : j = i
    · subst j
      simp
    · simp [Function.update_of_ne h]
  unfold pderiv
  simp_rw [hu]
  simpa only [Pi.smul_apply, smul_eq_mul] using
    (deriv_comp_mul_left a (fun t => f (Function.update (a • x) i t)) (x i))

theorem christoffel_dilation
    (g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ)
    (a : ℝ) (x : Fin N → ℝ) (k i j : Fin N) :
    christoffel (fun y => g (a • y)) (fun y => gi (a • y)) x k i j =
      a * christoffel g gi (a • x) k i j := by
  have hp (m u v : Fin N) :
      pderiv m (fun y => g (a • y) u v) x =
        a * pderiv m (fun y => g y u v) (a • x) :=
    pderiv_dilation a (fun y => g y u v) x m
  simp only [christoffel]
  simp_rw [hp]
  rw [← mul_div_assoc, Finset.mul_sum]
  congr 1
  · apply Finset.sum_congr rfl
    intro l _
    ring

theorem riemann_dilation
    (g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ)
    (a : ℝ) (x : Fin N → ℝ) (ρ σ μ ν : Fin N) :
    riemann (fun y => g (a • y)) (fun y => gi (a • y)) x ρ σ μ ν =
      a ^ 2 * riemann g gi (a • x) ρ σ μ ν := by
  unfold riemann
  simp_rw [christoffel_dilation]
  rw [pderiv_const_mul, pderiv_const_mul,
    pderiv_dilation a (fun y => christoffel g gi y ρ ν σ) x μ,
    pderiv_dilation a (fun y => christoffel g gi y ρ μ σ) x ν]
  rw [mul_add, mul_sub, Finset.mul_sum]
  congr 1
  · ring
  · apply Finset.sum_congr rfl
    intro l _
    ring

theorem ricci_dilation
    (g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ)
    (a : ℝ) (x : Fin N → ℝ) (σ ν : Fin N) :
    ricci (fun y => g (a • y)) (fun y => gi (a • y)) x σ ν =
      a ^ 2 * ricci g gi (a • x) σ ν := by
  simp only [ricci, riemann_dilation, Finset.mul_sum]

theorem hess_dilation
    (g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ)
    (F : (Fin N → ℝ) → ℝ) (a : ℝ) (x : Fin N → ℝ) (i j : Fin N) :
    hess (fun y => g (a • y)) (fun y => gi (a • y)) (fun y => F (a • y)) x i j =
      a ^ 2 * hess g gi F (a • x) i j := by
  unfold hess
  simp_rw [pderiv_dilation a F, pderiv_const_mul, christoffel_dilation]
  rw [pderiv_dilation a (fun y => pderiv j F y) x i]
  rw [mul_sub, Finset.mul_sum]
  congr 1
  · ring
  · apply Finset.sum_congr rfl
    intro k _
    ring

theorem soliton_dilation
    (g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ)
    (F : (Fin N → ℝ) → ℝ)
    (h : ∀ x i j, ricci g gi x i j + hess g gi F x i j = 0)
    (a : ℝ) (x : Fin N → ℝ) (i j : Fin N) :
    ricci (fun y => g (a • y)) (fun y => gi (a • y)) x i j +
      hess (fun y => g (a • y)) (fun y => gi (a • y)) (fun y => F (a • y)) x i j = 0 := by
  rw [ricci_dilation, hess_dilation, ← mul_add, h, mul_zero]

end BryantVerification
