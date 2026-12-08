import BryantVerification.CartesianChart

/-!
# Area and radial weights of an arbitrary two-plane

The three-vector Gram determinant gives the bound on the radial weight.
It makes positivity of two principal curvatures sufficient for every plane.
-/

namespace BryantVerification.CartesianChart

open Finset

variable {N : ℕ}

def cartDot (u v : Fin N → ℝ) : ℝ := ∑ i, u i * v i

lemma cartDot_comm (u v : Fin N → ℝ) : cartDot u v = cartDot v u := by
  unfold cartDot
  apply Finset.sum_congr rfl
  intro i _
  ring

@[simp] lemma cartDot_self (u : Fin N → ℝ) : cartDot u u = sq u := rfl

noncomputable def planeAreaSq (u v : Fin N → ℝ) : ℝ := sq u * sq v - cartDot u v ^ 2

noncomputable def radialPlaneWeight (x u v : Fin N → ℝ) : ℝ :=
  cartDot x u ^ 2 * sq v + cartDot x v ^ 2 * sq u
    - 2 * cartDot x u * cartDot x v * cartDot u v

private lemma euclidean_inner (u v : Fin N → ℝ) :
    inner ℝ (WithLp.toLp 2 u : EuclideanSpace ℝ (Fin N)) (WithLp.toLp 2 v) =
      cartDot u v := by
  simp [PiLp.inner_apply, cartDot, mul_comm]

lemma planeAreaSq_pos {u v : Fin N → ℝ} (huv : LinearIndependent ℝ ![u, v]) :
    0 < planeAreaSq u v := by
  let e := (WithLp.linearEquiv 2 ℝ (Fin N → ℝ)).symm
  have hli := huv.map' e.toLinearMap (LinearMap.ker_eq_bot.mpr e.injective)
  have hdet := (Matrix.posDef_gram_of_linearIndependent hli).det_pos
  change 0 < (Matrix.gram ℝ ![WithLp.toLp 2 u, WithLp.toLp 2 v]).det at hdet
  simpa only [Matrix.det_fin_two, Matrix.gram_apply, Matrix.cons_val_zero,
    Matrix.cons_val_one, euclidean_inner, cartDot_self, cartDot_comm v u,
    planeAreaSq, pow_two] using hdet

lemma cartDot_sq_le (u v : Fin N → ℝ) : cartDot u v ^ 2 ≤ sq u * sq v := by
  have hdet := (Matrix.posSemidef_gram ℝ
    ![(WithLp.toLp 2 u : EuclideanSpace ℝ (Fin N)), WithLp.toLp 2 v]).det_nonneg
  simp only [Matrix.det_fin_two, Matrix.gram_apply, Matrix.cons_val_zero,
    Matrix.cons_val_one, euclidean_inner, cartDot_self, cartDot_comm v u] at hdet
  nlinarith

lemma radialPlaneWeight_nonneg (x u v : Fin N → ℝ) : 0 ≤ radialPlaneWeight x u v := by
  have hs : 0 ≤ ∑ i, (cartDot x u * v i - cartDot x v * u i) ^ 2 :=
    Finset.sum_nonneg fun i _ => sq_nonneg _
  have heq : (∑ i, (cartDot x u * v i - cartDot x v * u i) ^ 2) =
      radialPlaneWeight x u v := by
    calc
      _ = ∑ i, (cartDot x u ^ 2 * (v i * v i) + cartDot x v ^ 2 * (u i * u i)
          - 2 * cartDot x u * cartDot x v * (u i * v i)) := by
        apply Finset.sum_congr rfl
        intro i _
        ring
      _ = _ := by
        simp only [Finset.sum_sub_distrib, Finset.sum_add_distrib, ← Finset.mul_sum]
        rfl
  rwa [heq] at hs

lemma radialPlaneWeight_le (x u v : Fin N → ℝ) :
    radialPlaneWeight x u v ≤ sq x * planeAreaSq u v := by
  have hdet := (Matrix.posSemidef_gram ℝ
    ![(WithLp.toLp 2 x : EuclideanSpace ℝ (Fin N)), WithLp.toLp 2 u, WithLp.toLp 2 v]).det_nonneg
  simp only [Matrix.det_fin_three, Matrix.gram_apply, Matrix.cons_val_zero,
    Matrix.cons_val_one, Matrix.cons_val_two, Matrix.cons_val_succ, Matrix.vecHead, Matrix.vecTail, Function.comp_apply,
    euclidean_inner, cartDot_self,
    cartDot_comm u x, cartDot_comm v x, cartDot_comm v u] at hdet
  unfold radialPlaneWeight planeAreaSq
  nlinarith [hdet]

lemma cartDot_lincomb (a b c : ℝ) (u v w z : Fin N → ℝ) :
    cartDot (fun i => a * u i + b * v i + c * w i) z =
      a * cartDot u z + b * cartDot v z + c * cartDot w z := by
  simp only [cartDot, add_mul, Finset.sum_add_distrib, mul_assoc, ← Finset.mul_sum]

lemma cartDot_lincomb₂ (a b : ℝ) (u v z : Fin N → ℝ) :
    cartDot (fun i => a * u i + b * v i) z = a * cartDot u z + b * cartDot v z := by
  simp only [cartDot, add_mul, Finset.sum_add_distrib, mul_assoc, ← Finset.mul_sum]

lemma cartDot_lincomb_right (a b c : ℝ) (u v w z : Fin N → ℝ) :
    cartDot z (fun i => a * u i + b * v i + c * w i) =
      a * cartDot z u + b * cartDot z v + c * cartDot z w := by
  rw [cartDot_comm, cartDot_lincomb, cartDot_comm u z, cartDot_comm v z, cartDot_comm w z]

@[simp] lemma cartDot_delta (k : Fin N) (v : Fin N → ℝ) :
    cartDot (fun i => if i = k then 1 else 0) v = v k := by
  simp [cartDot, ite_mul]

/-- A positive weighted sum of the radial and tangential parts is positive. -/
lemma weighted_plane_pos {s H V c k : ℝ} (hs : 0 < s) (hH : 0 < H)
    (hV : 0 ≤ V) (hVH : V ≤ s * H) (hc : 0 < c) (hk : 0 < k) :
    0 < c * (H - V / s) + k * (V / s) := by
  have hv : 0 ≤ V / s := div_nonneg hV hs.le
  have hrest : 0 ≤ H - V / s := sub_nonneg.mpr ((div_le_iff₀ hs).mpr (by nlinarith))
  rcases eq_or_lt_of_le hv with heq | hpos
  · rw [← heq]
    simpa using mul_pos hc hH
  · exact add_pos_of_nonneg_of_pos (mul_nonneg hc.le hrest) (mul_pos hk hpos)

end BryantVerification.CartesianChart
