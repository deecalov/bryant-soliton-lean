import BryantVerification.Covariance

/-!
# Reindexing the quadruple sums of the covariance argument

Both sides of the pullback metric-compatibility identity are the same quadruple
sum entered with the summation variables feeding different slots.  Matching them
is a permutation of the nesting order, which `simp only [Finset.sum_comm]` cannot
carry out — it loops — so it is done here explicitly, once.

Writing `[i, j, k, l]` for "the outermost binder feeds slot `i`, the next slot
`j`, …", the permutations needed are `[1,2,3,4] → [4,3,1,2]` for the first
curvature term and `[1,2,3,4] → [4,3,2,1]` for the second.  The two Jacobian
terms need only a transposition.

Everything here is about arbitrary real-valued functions of indices; no geometry
enters.
-/

namespace BryantVerification

open Finset

variable {N : ℕ}

/-! ## Reindexing a quadruple sum -/

lemma sum4_perm (T : Fin N → Fin N → Fin N → Fin N → ℝ) :
    (∑ a, ∑ b, ∑ c, ∑ e, T a b c e) = ∑ w, ∑ x, ∑ y, ∑ z, T y z x w := by
  have h1 : (∑ a, ∑ b, ∑ c, ∑ e, T a b c e) = ∑ a, ∑ b, ∑ e, ∑ c, T a b c e :=
    Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun b _ => Finset.sum_comm
  have h2 : (∑ a, ∑ b, ∑ e, ∑ c, T a b c e) = ∑ a, ∑ e, ∑ b, ∑ c, T a b c e :=
    Finset.sum_congr rfl fun a _ => Finset.sum_comm
  have h3 : (∑ a, ∑ e, ∑ b, ∑ c, T a b c e) = ∑ e, ∑ a, ∑ b, ∑ c, T a b c e :=
    Finset.sum_comm
  have h4 : (∑ e, ∑ a, ∑ b, ∑ c, T a b c e) = ∑ e, ∑ a, ∑ c, ∑ b, T a b c e :=
    Finset.sum_congr rfl fun e _ => Finset.sum_congr rfl fun a _ => Finset.sum_comm
  have h5 : (∑ e, ∑ a, ∑ c, ∑ b, T a b c e) = ∑ e, ∑ c, ∑ a, ∑ b, T a b c e :=
    Finset.sum_congr rfl fun e _ => Finset.sum_comm
  rw [h1, h2, h3, h4, h5]

lemma sum4_perm2 (T : Fin N → Fin N → Fin N → Fin N → ℝ) :
    (∑ a, ∑ b, ∑ c, ∑ e, T a b c e) = ∑ w, ∑ x, ∑ y, ∑ z, T z y x w := by
  rw [sum4_perm T]
  exact Finset.sum_congr rfl fun w _ =>
    Finset.sum_congr rfl fun x _ => Finset.sum_comm

/-! ## The four term-by-term matchings -/

section Match

variable (Gam : Fin N → Fin N → Fin N → ℝ) (Gm : Fin N → Fin N → ℝ)
  (Jm : Fin N → Fin N → ℝ) (D : Fin N → ℝ) (k i j : Fin N)

lemma match_gamma_1 :
    (∑ a, ∑ b, (∑ c, (∑ e, Gam e c a * Gm e b) * Jm c k) * Jm a i * Jm b j)
      = ∑ c, (∑ a, ∑ b, Gam c a b * Jm a k * Jm b i) * ∑ e, Gm c e * Jm e j := by
  have hL : (∑ a, ∑ b, (∑ c, (∑ e, Gam e c a * Gm e b) * Jm c k) * Jm a i * Jm b j)
      = ∑ a, ∑ b, ∑ c, ∑ e, Gam e c a * Gm e b * Jm c k * Jm a i * Jm b j := by
    refine Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun b _ => ?_
    rw [Finset.sum_mul, Finset.sum_mul]
    refine Finset.sum_congr rfl fun c _ => ?_
    rw [Finset.sum_mul, Finset.sum_mul, Finset.sum_mul]
  have hR : (∑ c, (∑ a, ∑ b, Gam c a b * Jm a k * Jm b i) * ∑ e, Gm c e * Jm e j)
      = ∑ c, ∑ a, ∑ b, ∑ e, Gam c a b * Gm c e * Jm a k * Jm b i * Jm e j := by
    refine Finset.sum_congr rfl fun c _ => ?_
    rw [Finset.sum_mul]
    refine Finset.sum_congr rfl fun a _ => ?_
    rw [Finset.sum_mul]
    refine Finset.sum_congr rfl fun b _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun e _ => by ring
  rw [hL, hR]
  exact sum4_perm (fun a b c e => Gam e c a * Gm e b * Jm c k * Jm a i * Jm b j)

lemma match_gamma_2 :
    (∑ a, ∑ b, (∑ c, (∑ e, Gam e c b * Gm a e) * Jm c k) * Jm a i * Jm b j)
      = ∑ c, (∑ a, ∑ b, Gam c a b * Jm a k * Jm b j) * ∑ e, Gm e c * Jm e i := by
  have hL : (∑ a, ∑ b, (∑ c, (∑ e, Gam e c b * Gm a e) * Jm c k) * Jm a i * Jm b j)
      = ∑ a, ∑ b, ∑ c, ∑ e, Gam e c b * Gm a e * Jm c k * Jm a i * Jm b j := by
    refine Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun b _ => ?_
    rw [Finset.sum_mul, Finset.sum_mul]
    refine Finset.sum_congr rfl fun c _ => ?_
    rw [Finset.sum_mul, Finset.sum_mul, Finset.sum_mul]
  have hR : (∑ c, (∑ a, ∑ b, Gam c a b * Jm a k * Jm b j) * ∑ e, Gm e c * Jm e i)
      = ∑ c, ∑ a, ∑ b, ∑ e, Gam c a b * Gm e c * Jm a k * Jm e i * Jm b j := by
    refine Finset.sum_congr rfl fun c _ => ?_
    rw [Finset.sum_mul]
    refine Finset.sum_congr rfl fun a _ => ?_
    rw [Finset.sum_mul]
    refine Finset.sum_congr rfl fun b _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun e _ => by ring
  rw [hL, hR]
  exact sum4_perm2 (fun a b c e => Gam e c b * Gm a e * Jm c k * Jm a i * Jm b j)

lemma match_dj_1 :
    (∑ a, ∑ b, Gm a b * D a * Jm b j) = ∑ c, D c * ∑ e, Gm c e * Jm e j := by
  refine Finset.sum_congr rfl fun c _ => ?_
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun e _ => by ring

lemma match_dj_2 :
    (∑ a, ∑ b, Gm a b * Jm a i * D b) = ∑ c, D c * ∑ e, Gm e c * Jm e i := by
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun c _ => ?_
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun e _ => by ring

end Match

end BryantVerification
