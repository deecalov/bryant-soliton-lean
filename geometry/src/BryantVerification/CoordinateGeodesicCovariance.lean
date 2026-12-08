import BryantVerification.CoordinateGeodesicGerms
import BryantVerification.CoordinateGeodesicPotential
import BryantVerification.CovarianceTransfer

/-! # Covariance of the actual affine geodesic equation -/

namespace BryantVerification

open Set Filter Matrix
open scoped Topology ContDiff

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ}

private theorem sum_swap_pairs (f : Fin N → Fin N → Fin N → Fin N → ℝ) :
    (∑ i, ∑ j, ∑ a, ∑ b, f i j a b) = ∑ a, ∑ b, ∑ i, ∑ j, f i j a b := by
  calc
    _ = ∑ i, ∑ a, ∑ j, ∑ b, f i j a b :=
      Finset.sum_congr rfl (fun _ _ => Finset.sum_comm)
    _ = ∑ a, ∑ i, ∑ j, ∑ b, f i j a b := Finset.sum_comm
    _ = ∑ a, ∑ i, ∑ b, ∑ j, f i j a b :=
      Finset.sum_congr rfl (fun _ _ => Finset.sum_congr rfl (fun _ _ => Finset.sum_comm))
    _ = _ := Finset.sum_congr rfl (fun _ _ => Finset.sum_comm)

theorem quadratic_matrix_substitution (T J : Matrix (Fin N) (Fin N) ℝ) (v : Fin N → ℝ) :
    (∑ i, ∑ j, (∑ a, ∑ b, T a b * J a i * J b j) * v i * v j) =
      ∑ a, ∑ b, T a b * (J *ᵥ v) a * (J *ᵥ v) b := by
  simp only [Matrix.mulVec, dotProduct, Finset.mul_sum, Finset.sum_mul]
  rw [sum_swap_pairs]
  apply Finset.sum_congr rfl
  intro a _
  apply Finset.sum_congr rfl
  intro b _
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro i _
  apply Finset.sum_congr rfl
  intro j _
  ring

noncomputable def jacobianVariation
    (J : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ) (x v : Fin N → ℝ) : Fin N → ℝ :=
  fun c => ∑ i, ∑ j, pderiv i (fun y => J y c j) x * v i * v j

theorem geodesicAcceleration_pullback
    {g gi h hi J Jinv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    {ψ : (Fin N → ℝ) → (Fin N → ℝ)} {x : Fin N → ℝ}
    (hΓ : ∀ k i j, christoffel h hi x k i j = pullbackChristoffel g gi J Jinv ψ x k i j)
    (hJK : ∀ a b, ∑ k, J x a k * Jinv x k b = if a = b then 1 else 0)
    (v : Fin N → ℝ) :
    geodesicAcceleration g gi (ψ x) (J x *ᵥ v) =
      J x *ᵥ geodesicAcceleration h hi x v + jacobianVariation J x v := by
  have hcontract : ∀ c i j,
      (∑ k, christoffel h hi x k i j * J x c k) =
        (∑ a, ∑ b, christoffel g gi (ψ x) c a b * J x a i * J x b j) +
          pderiv i (fun y => J y c j) x := by
    intro c i j
    simp only [hΓ]
    exact pullbackChristoffel_contract_J hJK c i j
  ext c
  have hsum : (J x *ᵥ geodesicAcceleration h hi x v) c =
      -(∑ i, ∑ j, (∑ k, christoffel h hi x k i j * J x c k) * v i * v j) := by
    simp only [Matrix.mulVec, dotProduct, geodesicAcceleration, mul_neg,
      Finset.sum_neg_distrib, Finset.mul_sum, Finset.sum_mul]
    congr 1
    rw [Finset.sum_comm]
    apply Finset.sum_congr rfl
    intro i _
    rw [Finset.sum_comm]
    apply Finset.sum_congr rfl
    intro j _
    apply Finset.sum_congr rfl
    intro k _
    ring
  rw [Pi.add_apply, hsum]
  simp only [hcontract, add_mul, Finset.sum_add_distrib]
  rw [quadratic_matrix_substitution]
  change -(∑ a, ∑ b, christoffel g gi (ψ x) c a b * (J x *ᵥ v) a * (J x *ᵥ v) b) =
    -((∑ a, ∑ b, christoffel g gi (ψ x) c a b * (J x *ᵥ v) a * (J x *ᵥ v) b) +
      jacobianVariation J x v c) + jacobianVariation J x v c
  ring

theorem matrix_velocity_hasDerivAt
    {J : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    {γ velocity : ℝ → (Fin N → ℝ)} {t : ℝ} {a : Fin N → ℝ}
    (hJ : ∀ c j, DifferentiableAt ℝ (fun y => J y c j) (γ t))
    (hγ : HasDerivAt γ (velocity t) t) (hv : HasDerivAt velocity a t) :
    HasDerivAt (fun s => J (γ s) *ᵥ velocity s)
      (jacobianVariation J (γ t) (velocity t) + J (γ t) *ᵥ a) t := by
  apply hasDerivAt_pi.mpr
  intro c
  have hd := HasDerivAt.fun_sum (u := Finset.univ) (fun j _ =>
    (hasDerivAt_potential_along_curve (hJ c j) hγ).mul ((hasDerivAt_pi.mp hv) j))
  convert! hd using 1
  simp only [jacobianVariation, Pi.add_apply, Matrix.mulVec, dotProduct, potentialSlope,
    Finset.sum_add_distrib, Finset.sum_mul]
  congr 1
  rw [Finset.sum_comm]

theorem coordinate_geodesic_under_smooth_map
    {g gi h hi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    {ψ : (Fin N → ℝ) → (Fin N → ℝ)}
    {Jinv : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    {γ velocity : ℝ → (Fin N → ℝ)} {t : ℝ}
    (hψ : ContDiffAt ℝ ∞ ψ (γ t))
    (hΓ : ∀ k i j, christoffel h hi (γ t) k i j =
      pullbackChristoffel g gi (coordinateJacobian ψ) Jinv ψ (γ t) k i j)
    (hJK : ∀ a b, ∑ k, coordinateJacobian ψ (γ t) a k * Jinv (γ t) k b =
      if a = b then 1 else 0)
    (hγ : HasDerivAt γ (velocity t) t)
    (hv : HasDerivAt velocity (geodesicAcceleration h hi (γ t) (velocity t)) t) :
    HasDerivAt (fun s => ψ (γ s)) (coordinateJacobian ψ (γ t) *ᵥ velocity t) t ∧
      HasDerivAt (fun s => coordinateJacobian ψ (γ s) *ᵥ velocity s)
        (geodesicAcceleration g gi (ψ (γ t)) (coordinateJacobian ψ (γ t) *ᵥ velocity t)) t := by
  constructor
  · have hd := (hψ.differentiableAt (by simp)).hasFDerivAt.comp_hasDerivAt t hγ
    have hJv : coordinateJacobian ψ (γ t) *ᵥ velocity t = fderiv ℝ ψ (γ t) (velocity t) :=
      LinearMap.toMatrix'_mulVec (fderiv ℝ ψ (γ t)).toLinearMap (velocity t)
    simpa only [hJv, Function.comp_def] using hd
  · rw [geodesicAcceleration_pullback hΓ hJK (velocity t), add_comm]
    exact matrix_velocity_hasDerivAt
      (fun c j => (coordinateJacobian_contDiffAt hψ c j).differentiableAt (by simp)) hγ hv

end BryantVerification
