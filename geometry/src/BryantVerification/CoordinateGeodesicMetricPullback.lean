import BryantVerification.CoordinateGeodesicCovariance
import BryantVerification.CoordinateGeodesicGerms

/-! # Computed Christoffel covariance from a local metric pullback germ -/

namespace BryantVerification

open Set Filter
open scoped Topology ContDiff

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ}

theorem christoffel_of_smooth_metric_pullback
    {g₁ g₂ gi₂ : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    {ψ : (Fin N → ℝ) → (Fin N → ℝ)} {x : Fin N → ℝ}
    (hψ : ContDiffAt ℝ ∞ ψ x) (hJ : IsUnit (coordinateJacobian ψ x))
    (hg₂ : ∀ i j, ContDiffAt ℝ ∞ (fun y => g₂ y i j) (ψ x))
    (hsym : ∀ y i j, g₂ y i j = g₂ y j i)
    (hgisym : ∀ i j, gi₂ (ψ x) i j = gi₂ (ψ x) j i)
    (hinv : ∀ i j, ∑ k, gi₂ (ψ x) i k * g₂ (ψ x) j k = if i = j then 1 else 0)
    (hmetric : g₁ =ᶠ[𝓝 x] pullbackMetric g₂ ψ (coordinateJacobian ψ)) (ρ i j : Fin N) :
    christoffel g₁ (fun y => (g₁ y)⁻¹) x ρ i j =
      pullbackChristoffel g₂ gi₂ (coordinateJacobian ψ)
        (fun y => (coordinateJacobian ψ y)⁻¹) ψ x ρ i j := by
  let J := coordinateJacobian ψ
  let K := fun y => (J y)⁻¹
  have hJK (a b : Fin N) : ∑ c, J x a c * K x c b = if a = b then 1 else 0 :=
    congrArg (fun B : Matrix (Fin N) (Fin N) ℝ => B a b)
      (Matrix.mul_nonsing_inv (J x) ((Matrix.isUnit_iff_isUnit_det _).mp hJ))
  have hKJ (a b : Fin N) : ∑ c, K x a c * J x c b = if a = b then 1 else 0 :=
    congrArg (fun B : Matrix (Fin N) (Fin N) ℝ => B a b)
      (Matrix.nonsing_inv_mul (J x) ((Matrix.isUnit_iff_isUnit_det _).mp hJ))
  have hpb := pullbackMetricInv_mul (g := g₂) (ginv := gi₂) (ψ := ψ) (J := J) (Jinv := K)
    hinv hJK hKJ
  have hginv : (g₁ x)⁻¹ = pullbackMetricInv gi₂ ψ K x := by
    apply Matrix.inv_eq_left_inv
    ext a b
    simp only [Matrix.mul_apply, Matrix.one_apply]
    have h := hpb a b
    rw [← hmetric.eq_of_nhds] at h
    have hsym₁ : ∀ a b, g₁ x a b = g₁ x b a := by
      rw [hmetric.eq_of_nhds]
      exact pullbackMetric_symm hsym
    simpa only [hsym₁] using h
  have hcomp (a b : Fin N) : ContDiffAt ℝ ∞ (fun y => g₂ (ψ y) a b) x :=
    ContDiffAt.comp (f := ψ) (g := fun y => g₂ y a b) x (hg₂ a b) hψ
  have hΓ := christoffel_pullback (g := g₂) (ginv := gi₂) (J := J) (Jinv := K) (ψ := ψ)
    hsym hgisym hinv hJK hKJ
    (fun a b => ((hg₂ a b).differentiableAt (by simp)).hasFDerivAt)
    (fun m => coordinate_slice_hasDerivAt (hψ.differentiableAt (by simp)) m)
    (fun _ _ => rfl)
    (fun m a b => pdiffAt_of_differentiableAt ((hcomp a b).differentiableAt (by simp)) m)
    (fun m a c => pdiffAt_of_differentiableAt
      ((coordinateJacobian_contDiffAt hψ a c).differentiableAt (by simp)) m)
    (fun c a b => coordinateJacobian_mixed_symmetric hψ c a b) ρ i j
  exact (christoffel_eq_of_metric_germ hmetric hginv ρ i j).trans hΓ.symm

end BryantVerification
