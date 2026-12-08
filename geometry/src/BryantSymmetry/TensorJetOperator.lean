import BryantSymmetry.LocalConnectionCoefficients
import Mathlib.LinearAlgebra.Pi

/-! The rough Laplacian of a covariant two-tensor as an operator on coordinate jets.

This module is linear algebra only. The components of a bilinear form in a chart are a
`3 × 3` matrix `K0`; its first and second coordinate derivatives are `K1 k` and `K2 k l`.
The connection of the chart enters through the matrices `Γ0 l` with the entries
`(Γ0 l) i m = Γ^m_{l i}` and their derivatives `Γ1 k l`. A connection matrix `γ` acts on
the components by `conAct γ X = γ X + X γᵀ` (one term for each slot of the form). Then

    jetNabla    (∇K)_l      = K1 l - conAct (Γ0 l) K0,
    jetHess     (∇²K)_{kl}  = ∂_k (∇K)_l - Σ_m Γ^m_{kl} (∇K)_m - conAct (Γ0 k) (∇K)_l,
    jetLaplacian            = Σ_{kl} P_{kl} (∇²K)_{kl},

`P` being the inverse metric matrix. `jetLaplacian_eq` separates the principal part
`Σ P_{kl} K2 k l` from the lower order part `jetLower`, which is linear in `(K0, K1)`
(`jetLower_add`, `jetLower_smul`). Its coefficients on the matrix units are `jetFirst` and
`jetZero`, and `jetLower_eq_sum` is the expansion

    jetLower_{ij} = Σ_k Σ_{pq} jetFirst k (ij) (pq) · K1 k p q + Σ_{pq} jetZero (ij) (pq) · K0 p q,

the form of the lower order terms of a parabolic system with the components as unknowns. No
general Leibniz or index computation is used: the coefficients are values of the linear
operator.

The Lichnerowicz operator subtracts from the rough Laplacian the zeroth order terms
`2 tr(Rm_{ab} P K0ᵀ P)` and `conAct Ric K0` (`curvLin`); `lich_jet_system` is the system form
of the whole operator, with the zeroth order coefficients `lichZero`. -/
noncomputable section
set_option autoImplicit false
open scoped BigOperators
namespace BryantVerification.TensorChart
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ
local notation "J" => Fin 3 × Fin 3

/-- The action of a connection matrix on the components of a bilinear form. -/
def conAct (γ X : M3) : M3 := γ * X + X * γ.transpose

theorem conAct_apply (γ X : M3) (i j : Fin 3) :
    conAct γ X i j = ∑ m, γ i m * X m j + ∑ m, γ j m * X i m := by
  unfold conAct
  rw [Matrix.add_apply, Matrix.mul_apply, Matrix.mul_apply]
  congr 1
  exact Finset.sum_congr rfl fun m _ => by rw [Matrix.transpose_apply, mul_comm]

theorem conAct_add (γ X Y : M3) : conAct γ (X + Y) = conAct γ X + conAct γ Y := by
  unfold conAct
  rw [Matrix.mul_add, Matrix.add_mul]
  abel

theorem conAct_smul (γ : M3) (c : ℝ) (X : M3) : conAct γ (c • X) = c • conAct γ X := by
  unfold conAct
  rw [Matrix.mul_smul, Matrix.smul_mul, smul_add]

theorem conAct_zero (γ : M3) : conAct γ 0 = 0 := by
  unfold conAct
  rw [Matrix.mul_zero, Matrix.zero_mul, add_zero]

/-- The components of the covariant derivative from the jet. -/
def jetNabla (Γ0 : Fin 3 → M3) (K0 : M3) (K1 : Fin 3 → M3) (l : Fin 3) : M3 :=
  K1 l - conAct (Γ0 l) K0

/-- The components of the second covariant derivative from the jet. -/
def jetHess (Γ0 : Fin 3 → M3) (Γ1 : Fin 3 → Fin 3 → M3) (K0 : M3) (K1 : Fin 3 → M3)
    (K2 : Fin 3 → Fin 3 → M3) (k l : Fin 3) : M3 :=
  (K2 k l - conAct (Γ1 k l) K0 - conAct (Γ0 l) (K1 k)) -
    (∑ m, Γ0 k l m • jetNabla Γ0 K0 K1 m) - conAct (Γ0 k) (jetNabla Γ0 K0 K1 l)

/-- The components of the rough Laplacian from the jet and the inverse metric matrix. -/
def jetLaplacian (P : M3) (Γ0 : Fin 3 → M3) (Γ1 : Fin 3 → Fin 3 → M3) (K0 : M3)
    (K1 : Fin 3 → M3) (K2 : Fin 3 → Fin 3 → M3) : M3 :=
  ∑ k, ∑ l, P k l • jetHess Γ0 Γ1 K0 K1 K2 k l

/-- The lower order part of the rough Laplacian. -/
def jetLower (P : M3) (Γ0 : Fin 3 → M3) (Γ1 : Fin 3 → Fin 3 → M3) (K0 : M3)
    (K1 : Fin 3 → M3) : M3 :=
  jetLaplacian P Γ0 Γ1 K0 K1 0

theorem jetNabla_add (Γ0 : Fin 3 → M3) (K0 K0' : M3) (K1 K1' : Fin 3 → M3) (l : Fin 3) :
    jetNabla Γ0 (K0 + K0') (K1 + K1') l = jetNabla Γ0 K0 K1 l + jetNabla Γ0 K0' K1' l := by
  unfold jetNabla
  rw [Pi.add_apply, conAct_add]
  abel

theorem jetNabla_smul (Γ0 : Fin 3 → M3) (c : ℝ) (K0 : M3) (K1 : Fin 3 → M3) (l : Fin 3) :
    jetNabla Γ0 (c • K0) (c • K1) l = c • jetNabla Γ0 K0 K1 l := by
  unfold jetNabla
  rw [Pi.smul_apply, conAct_smul, smul_sub]

theorem jetHess_add (Γ0 : Fin 3 → M3) (Γ1 : Fin 3 → Fin 3 → M3) (K0 K0' : M3)
    (K1 K1' : Fin 3 → M3) (K2 K2' : Fin 3 → Fin 3 → M3) (k l : Fin 3) :
    jetHess Γ0 Γ1 (K0 + K0') (K1 + K1') (K2 + K2') k l =
      jetHess Γ0 Γ1 K0 K1 K2 k l + jetHess Γ0 Γ1 K0' K1' K2' k l := by
  unfold jetHess
  simp only [jetNabla_add, Pi.add_apply, conAct_add, smul_add, Finset.sum_add_distrib]
  abel

theorem jetHess_smul (Γ0 : Fin 3 → M3) (Γ1 : Fin 3 → Fin 3 → M3) (c : ℝ) (K0 : M3)
    (K1 : Fin 3 → M3) (K2 : Fin 3 → Fin 3 → M3) (k l : Fin 3) :
    jetHess Γ0 Γ1 (c • K0) (c • K1) (c • K2) k l = c • jetHess Γ0 Γ1 K0 K1 K2 k l := by
  unfold jetHess
  simp only [jetNabla_smul, Pi.smul_apply, conAct_smul, smul_sub, Finset.smul_sum]
  congr 2
  exact Finset.sum_congr rfl fun m _ => smul_comm _ _ _

theorem jetLaplacian_add (P : M3) (Γ0 : Fin 3 → M3) (Γ1 : Fin 3 → Fin 3 → M3) (K0 K0' : M3)
    (K1 K1' : Fin 3 → M3) (K2 K2' : Fin 3 → Fin 3 → M3) :
    jetLaplacian P Γ0 Γ1 (K0 + K0') (K1 + K1') (K2 + K2') =
      jetLaplacian P Γ0 Γ1 K0 K1 K2 + jetLaplacian P Γ0 Γ1 K0' K1' K2' := by
  unfold jetLaplacian
  simp only [jetHess_add, smul_add, Finset.sum_add_distrib]

theorem jetLaplacian_smul (P : M3) (Γ0 : Fin 3 → M3) (Γ1 : Fin 3 → Fin 3 → M3) (c : ℝ)
    (K0 : M3) (K1 : Fin 3 → M3) (K2 : Fin 3 → Fin 3 → M3) :
    jetLaplacian P Γ0 Γ1 (c • K0) (c • K1) (c • K2) = c • jetLaplacian P Γ0 Γ1 K0 K1 K2 := by
  unfold jetLaplacian
  simp only [jetHess_smul, Finset.smul_sum]
  exact Finset.sum_congr rfl fun k _ => Finset.sum_congr rfl fun l _ => smul_comm _ _ _

theorem jetLower_add (P : M3) (Γ0 : Fin 3 → M3) (Γ1 : Fin 3 → Fin 3 → M3) (K0 K0' : M3)
    (K1 K1' : Fin 3 → M3) :
    jetLower P Γ0 Γ1 (K0 + K0') (K1 + K1') =
      jetLower P Γ0 Γ1 K0 K1 + jetLower P Γ0 Γ1 K0' K1' := by
  unfold jetLower
  rw [← jetLaplacian_add, add_zero]

theorem jetLower_smul (P : M3) (Γ0 : Fin 3 → M3) (Γ1 : Fin 3 → Fin 3 → M3) (c : ℝ)
    (K0 : M3) (K1 : Fin 3 → M3) :
    jetLower P Γ0 Γ1 (c • K0) (c • K1) = c • jetLower P Γ0 Γ1 K0 K1 := by
  unfold jetLower
  rw [← jetLaplacian_smul, smul_zero]

/-- The principal part and the lower order part of the rough Laplacian. -/
theorem jetLaplacian_eq (P : M3) (Γ0 : Fin 3 → M3) (Γ1 : Fin 3 → Fin 3 → M3) (K0 : M3)
    (K1 : Fin 3 → M3) (K2 : Fin 3 → Fin 3 → M3) :
    jetLaplacian P Γ0 Γ1 K0 K1 K2 =
      (∑ k, ∑ l, P k l • K2 k l) + jetLower P Γ0 Γ1 K0 K1 := by
  have h := jetLaplacian_add P Γ0 Γ1 0 K0 0 K1 K2 0
  rw [zero_add, zero_add, add_zero] at h
  rw [h]
  unfold jetLower
  congr 1
  unfold jetLaplacian
  refine Finset.sum_congr rfl fun k _ => Finset.sum_congr rfl fun l _ => ?_
  congr 1
  unfold jetHess jetNabla
  simp only [conAct_zero, Pi.zero_apply, sub_zero, smul_zero, Finset.sum_const_zero]

/-- The lower order part as a linear map of the pair (values, first derivatives). -/
def jetLowerLin (P : M3) (Γ0 : Fin 3 → M3) (Γ1 : Fin 3 → Fin 3 → M3) :
    (M3 × (Fin 3 → M3)) →ₗ[ℝ] M3 where
  toFun K := jetLower P Γ0 Γ1 K.1 K.2
  map_add' K K' := jetLower_add P Γ0 Γ1 K.1 K'.1 K.2 K'.2
  map_smul' c K := jetLower_smul P Γ0 Γ1 c K.1 K.2

/-- The matrix with the given entries indexed by pairs. -/
def pairMatrix (k : J → ℝ) : M3 := fun i j => k (i, j)

/-- The matrix unit of the pair of indices. -/
def unitMatrix (pq : J) : M3 := pairMatrix (fun r => if pq = r then 1 else 0)

/-- The coefficient of the derivative `∂_k K_{pq}` in the entry `ij` of the lower order
part. -/
def jetFirst (P : M3) (Γ0 : Fin 3 → M3) (Γ1 : Fin 3 → Fin 3 → M3) (k : Fin 3) (ij pq : J) :
    ℝ :=
  jetLower P Γ0 Γ1 0 (Pi.single k (unitMatrix pq)) ij.1 ij.2

/-- The coefficient of the value `K_{pq}` in the entry `ij` of the lower order part. -/
def jetZero (P : M3) (Γ0 : Fin 3 → M3) (Γ1 : Fin 3 → Fin 3 → M3) (ij pq : J) : ℝ :=
  jetLower P Γ0 Γ1 (unitMatrix pq) 0 ij.1 ij.2

/-- A linear map of matrices in terms of its values on the matrix units. -/
theorem linear_pairMatrix_expand {V : Type*} [AddCommMonoid V] [Module ℝ V]
    (L : M3 →ₗ[ℝ] V) (X : M3) :
    L X = ∑ pq : J, X pq.1 pq.2 • L (unitMatrix pq) := by
  classical
  let E : (J → ℝ) →ₗ[ℝ] M3 :=
    { toFun := pairMatrix
      map_add' := fun _ _ => rfl
      map_smul' := fun _ _ => rfl }
  have h := LinearMap.pi_apply_eq_sum_univ (L.comp E) (fun r : J => X r.1 r.2)
  have hX : E (fun r : J => X r.1 r.2) = X := rfl
  rw [LinearMap.comp_apply, hX] at h
  rw [h]
  rfl

/-- **The lower order part in the form of a system for the components.** -/
theorem jetLower_eq_sum (P : M3) (Γ0 : Fin 3 → M3) (Γ1 : Fin 3 → Fin 3 → M3) (K0 : M3)
    (K1 : Fin 3 → M3) (ij : J) :
    jetLower P Γ0 Γ1 K0 K1 ij.1 ij.2 =
      (∑ k, ∑ pq : J, jetFirst P Γ0 Γ1 k ij pq * K1 k pq.1 pq.2) +
        ∑ pq : J, jetZero P Γ0 Γ1 ij pq * K0 pq.1 pq.2 := by
  classical
  -- the values and the derivatives separately
  have hsplit : jetLower P Γ0 Γ1 K0 K1 =
      jetLower P Γ0 Γ1 K0 0 + ∑ k, jetLower P Γ0 Γ1 0 (Pi.single k (K1 k)) := by
    have hK1 : K1 = ∑ k, Pi.single k (K1 k) := (Finset.univ_sum_single K1).symm
    have h0 : (K0, K1) = (K0, (0 : Fin 3 → M3)) + ∑ k, ((0 : M3), Pi.single k (K1 k)) := by
      rw [Prod.ext_iff]
      constructor
      · simp [Prod.fst_sum]
      · simp only [Prod.snd_add, Prod.snd_sum, zero_add]
        exact hK1
    have h := congrArg (jetLowerLin P Γ0 Γ1) h0
    rw [map_add, map_sum] at h
    exact h
  -- the dependence on the values
  have hval : jetLower P Γ0 Γ1 K0 0 = ∑ pq : J, K0 pq.1 pq.2 • jetLower P Γ0 Γ1 (unitMatrix pq) 0 := by
    let L : M3 →ₗ[ℝ] M3 :=
      { toFun := fun X => jetLower P Γ0 Γ1 X 0
        map_add' := fun X Y => by
          have h := jetLower_add P Γ0 Γ1 X Y 0 0
          rwa [add_zero] at h
        map_smul' := fun c X => by
          have h := jetLower_smul P Γ0 Γ1 c X 0
          rwa [smul_zero] at h }
    exact linear_pairMatrix_expand L K0
  -- the dependence on the derivative in the direction `k`
  have hder : ∀ k, jetLower P Γ0 Γ1 0 (Pi.single k (K1 k)) =
      ∑ pq : J, K1 k pq.1 pq.2 • jetLower P Γ0 Γ1 0 (Pi.single k (unitMatrix pq)) := by
    intro k
    let L : M3 →ₗ[ℝ] M3 :=
      { toFun := fun X => jetLower P Γ0 Γ1 0 (Pi.single k X)
        map_add' := fun X Y => by
          have h := jetLower_add P Γ0 Γ1 0 0 (Pi.single k X) (Pi.single k Y)
          rw [add_zero, ← Pi.single_add] at h
          exact h
        map_smul' := fun c X => by
          have h := jetLower_smul P Γ0 Γ1 c 0 (Pi.single k X)
          rw [smul_zero, ← Pi.single_smul] at h
          exact h }
    exact linear_pairMatrix_expand L (K1 k)
  rw [hsplit, hval]
  simp only [hder, Matrix.add_apply, Matrix.sum_apply, Matrix.smul_apply, smul_eq_mul]
  unfold jetFirst jetZero
  rw [add_comm]
  congr 1
  · exact Finset.sum_congr rfl fun k _ => Finset.sum_congr rfl fun pq _ => mul_comm _ _
  · exact Finset.sum_congr rfl fun pq _ => mul_comm _ _

/-- The zeroth order terms of the curvature and of the Ricci tensor as a linear functional
of the components. -/
def curvLin (P : M3) (Rm : Fin 3 → Fin 3 → M3) (Ric : M3) (ab : J) : M3 →ₗ[ℝ] ℝ where
  toFun K := 2 * Matrix.trace (Rm ab.1 ab.2 * P * K.transpose * P) + conAct Ric K ab.1 ab.2
  map_add' K K' := by
    rw [Matrix.transpose_add, Matrix.mul_add, Matrix.add_mul, Matrix.trace_add, conAct_add,
      Matrix.add_apply]
    ring
  map_smul' c K := by
    rw [Matrix.transpose_smul, Matrix.mul_smul, Matrix.smul_mul, Matrix.trace_smul, conAct_smul,
      Matrix.smul_apply, RingHom.id_apply, smul_eq_mul, smul_eq_mul, smul_eq_mul]
    ring

/-- The coefficient of the value `K_{pq}` in the entry `ab` of the Lichnerowicz operator. -/
def lichZero (P : M3) (Γ0 : Fin 3 → M3) (Γ1 : Fin 3 → Fin 3 → M3) (Rm : Fin 3 → Fin 3 → M3)
    (Ric : M3) (ab pq : J) : ℝ :=
  jetZero P Γ0 Γ1 ab pq - curvLin P Rm Ric ab (unitMatrix pq)

/-- **The Lichnerowicz operator on jets in the form of a system for the components.** -/
theorem lich_jet_system (P : M3) (Γ0 : Fin 3 → M3) (Γ1 : Fin 3 → Fin 3 → M3)
    (Rm : Fin 3 → Fin 3 → M3) (Ric : M3) (K0 : M3) (K1 : Fin 3 → M3) (K2 : Fin 3 → Fin 3 → M3)
    (ab : J) :
    jetLaplacian P Γ0 Γ1 K0 K1 K2 ab.1 ab.2 -
        2 * Matrix.trace (Rm ab.1 ab.2 * P * K0.transpose * P) - conAct Ric K0 ab.1 ab.2 =
      (∑ k, ∑ l, P k l * K2 k l ab.1 ab.2) +
        (∑ k, ∑ pq : J, jetFirst P Γ0 Γ1 k ab pq * K1 k pq.1 pq.2) +
        ∑ pq : J, lichZero P Γ0 Γ1 Rm Ric ab pq * K0 pq.1 pq.2 := by
  have hc : 2 * Matrix.trace (Rm ab.1 ab.2 * P * K0.transpose * P) + conAct Ric K0 ab.1 ab.2 =
      ∑ pq : J, K0 pq.1 pq.2 * curvLin P Rm Ric ab (unitMatrix pq) :=
    linear_pairMatrix_expand (curvLin P Rm Ric ab) K0
  have hz : ∑ pq : J, lichZero P Γ0 Γ1 Rm Ric ab pq * K0 pq.1 pq.2 =
      (∑ pq : J, jetZero P Γ0 Γ1 ab pq * K0 pq.1 pq.2) -
        ∑ pq : J, K0 pq.1 pq.2 * curvLin P Rm Ric ab (unitMatrix pq) := by
    rw [← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun pq _ => ?_
    unfold lichZero
    ring
  rw [jetLaplacian_eq, Matrix.add_apply, jetLower_eq_sum, hz, ← hc]
  simp only [Matrix.sum_apply, Matrix.smul_apply, smul_eq_mul]
  ring

end BryantVerification.TensorChart
