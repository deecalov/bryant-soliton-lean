import BryantVerification.CoordinateGeodesicMetricPullback
import BryantVerification.CoordinateGeodesicCurvatureGerms
import BryantVerification.CoordinateGeodesicInvertibleGerm

/-! # Ricci covariance on a local chart overlap

All derivative and inverse-Jacobian conditions of the algebraic curvature
formula are derived here from smoothness. Only a local metric pullback is
required, so the result applies before a normal map is known globally invertible.
-/

namespace BryantVerification

open Filter
open scoped Topology ContDiff

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ}

theorem pullbackChristoffel_eq_of_jacobian_germ
    {g gi J K J' K' : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    {ψ : (Fin N → ℝ) → (Fin N → ℝ)} {x : Fin N → ℝ}
    (hJ : J =ᶠ[𝓝 x] J') (hK : K x = K' x) (ρ i j : Fin N) :
    pullbackChristoffel g gi J K ψ x ρ i j =
      pullbackChristoffel g gi J' K' ψ x ρ i j := by
  have hp (a b m : Fin N) : pderiv m (fun y => J y a b) x =
      pderiv m (fun y => J' y a b) x :=
    pderiv_eq_of_eventuallyEq (hJ.mono fun _ he =>
      congrArg (fun B : Matrix (Fin N) (Fin N) ℝ => B a b) he) m
  simp only [pullbackChristoffel, hJ.eq_of_nhds, hK, hp]

theorem ricci_of_smooth_metric_pullback
    {g₁ g₂ gi₂ : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    {ψ : (Fin N → ℝ) → (Fin N → ℝ)} {x : Fin N → ℝ}
    (hψ : ∀ᶠ y in 𝓝 x, ContDiffAt ℝ ∞ ψ y)
    (hJ : IsUnit (coordinateJacobian ψ x))
    (hg₂ : ∀ᶠ y in 𝓝 x, ∀ i j, ContDiffAt ℝ ∞ (fun u => g₂ u i j) (ψ y))
    (hgi₂ : ∀ i j, ContDiffAt ℝ ∞ (fun u => gi₂ u i j) (ψ x))
    (hsym : ∀ y i j, g₂ y i j = g₂ y j i)
    (hgisym : ∀ᶠ y in 𝓝 x, ∀ i j, gi₂ (ψ y) i j = gi₂ (ψ y) j i)
    (hinv : ∀ᶠ y in 𝓝 x, ∀ i j,
      ∑ k, gi₂ (ψ y) i k * g₂ (ψ y) j k = if i = j then 1 else 0)
    (hmetric : g₁ =ᶠ[𝓝 x] pullbackMetric g₂ ψ (coordinateJacobian ψ)) (σ ν : Fin N) :
    ricci g₁ (fun y => (g₁ y)⁻¹) x σ ν =
      ∑ a, ∑ b, ricci g₂ gi₂ (ψ x) b a * coordinateJacobian ψ x a ν *
        coordinateJacobian ψ x b σ := by
  let J := invertibleMatrixRepresentative (coordinateJacobian ψ)
  let K := fun y => (J y)⁻¹
  have hψx := hψ.self_of_nhds
  have hJs (a b : Fin N) : ContDiffAt ℝ ∞ (fun y => J y a b) x :=
    invertibleMatrixRepresentative_contDiffAt (coordinateJacobian_contDiffAt hψx) hJ a b
  have hJeq : J =ᶠ[𝓝 x] coordinateJacobian ψ :=
    invertibleMatrixRepresentative_germ (coordinateJacobian_contDiffAt hψx) hJ
  have hKs (a b : Fin N) : ContDiffAt ℝ ∞ (fun y => K y a b) x :=
    matrix_inverse_contDiffAt hJs
      ((Matrix.isUnit_iff_isUnit_det _).mp (invertibleMatrixRepresentative_isUnit _ x)).ne_zero a b
  have hJK (y : Fin N → ℝ) (a b : Fin N) :
      ∑ c, J y a c * K y c b = if a = b then 1 else 0 :=
    congrArg (fun B : Matrix (Fin N) (Fin N) ℝ => B a b)
      (Matrix.mul_nonsing_inv (J y) ((Matrix.isUnit_iff_isUnit_det _).mp
        (invertibleMatrixRepresentative_isUnit _ y)))
  have hKJ (a b : Fin N) : ∑ c, K x a c * J x c b = if a = b then 1 else 0 :=
    congrArg (fun B : Matrix (Fin N) (Fin N) ℝ => B a b)
      (Matrix.nonsing_inv_mul (J x) ((Matrix.isUnit_iff_isUnit_det _).mp
        (invertibleMatrixRepresentative_isUnit _ x)))
  have hΓ (ρ i j : Fin N) :
      (fun y => christoffel g₁ (fun u => (g₁ u)⁻¹) y ρ i j) =ᶠ[𝓝 x]
        fun y => pullbackChristoffel g₂ gi₂ J K ψ y ρ i j := by
    filter_upwards [hψ, hg₂, hgisym, hinv, hmetric.eventuallyEq_nhds,
      matrix_isUnit_eventually (coordinateJacobian_contDiffAt hψx) hJ,
      hJeq.eventuallyEq_nhds] with y hyψ hyg hygi hyinv hym hyJ hyJeq
    have h := christoffel_of_smooth_metric_pullback hyψ hyJ hyg hsym hygi hyinv hym ρ i j
    exact h.trans (pullbackChristoffel_eq_of_jacobian_germ hyJeq
      (congrArg (fun B : Matrix (Fin N) (Fin N) ℝ => B⁻¹) hyJeq.eq_of_nhds) ρ i j).symm
  have hGam (c a b : Fin N) : ContDiffAt ℝ ∞ (fun u => christoffel g₂ gi₂ u c a b) (ψ x) :=
    christoffel_contDiffAt hg₂.self_of_nhds hgi₂ c a b
  have hGamcomp (c a b : Fin N) :
      ContDiffAt ℝ ∞ (fun y => christoffel g₂ gi₂ (ψ y) c a b) x :=
    ContDiffAt.comp (f := ψ) (g := fun u => christoffel g₂ gi₂ u c a b) x (hGam c a b) hψx
  have hRaw (c i j : Fin N) : ContDiffAt ℝ ∞ (fun y => pbRaw g₂ gi₂ J ψ y c i j) x := by
    unfold pbRaw
    apply ContDiffAt.add
    · exact ContDiffAt.sum fun a _ => ContDiffAt.sum fun b _ =>
        ((hGamcomp c a b).mul (hJs a i)).mul (hJs b j)
    · exact contDiffAt_pderiv (hJs c j) i
  have hJsym (a m n : Fin N) :
      pderiv m (fun y => J y a n) x = pderiv n (fun y => J y a m) x := by
    rw [pderiv_eq_of_eventuallyEq (hJeq.mono fun _ he => congrArg (fun B => B a n) he),
      pderiv_eq_of_eventuallyEq (hJeq.mono fun _ he => congrArg (fun B => B a m) he)]
    exact coordinateJacobian_mixed_symmetric hψx a m n
  have hR := ricci_pullbackChristoffel (g := g₂) (ginv := gi₂) (J := J) (Jinv := K)
    (ψ := ψ) hJK hKJ
    (fun m a c => pdiffAt_of_differentiableAt ((hJs a c).differentiableAt (by simp)) m)
    (fun m a c => pdiffAt_of_differentiableAt ((hKs a c).differentiableAt (by simp)) m)
    (fun m c i j => pdiffAt_of_differentiableAt ((hRaw c i j).differentiableAt (by simp)) m)
    (fun c a b => ((hGam c a b).differentiableAt (by simp)).hasFDerivAt)
    (fun m => coordinate_slice_hasDerivAt (hψx.differentiableAt (by simp)) m)
    (fun m e => congrArg (fun B : Matrix (Fin N) (Fin N) ℝ => B e m) hJeq.eq_of_nhds)
    (fun m c a b => pdiffAt_of_differentiableAt ((hGamcomp c a b).differentiableAt (by simp)) m)
    (fun m c n s => pdiffAt_of_differentiableAt
      ((contDiffAt_pderiv (hJs c s) n).differentiableAt (by simp)) m)
    hJsym (fun c s m n => pderiv_pderiv_symmetric (hJs c s) m n) σ ν
  have hleft : ricci g₁ (fun y => (g₁ y)⁻¹) x σ ν =
      ∑ ρ, (pderiv ρ (fun y => pullbackChristoffel g₂ gi₂ J K ψ y ρ ν σ) x -
        pderiv ν (fun y => pullbackChristoffel g₂ gi₂ J K ψ y ρ ρ σ) x +
        ∑ l, (pullbackChristoffel g₂ gi₂ J K ψ x ρ ρ l *
          pullbackChristoffel g₂ gi₂ J K ψ x l ν σ -
          pullbackChristoffel g₂ gi₂ J K ψ x ρ ν l *
          pullbackChristoffel g₂ gi₂ J K ψ x l ρ σ)) := by
    unfold ricci riemann
    simp only [pderiv_eq_of_eventuallyEq (hΓ _ _ _), (hΓ _ _ _).eq_of_nhds]
  exact hleft.trans (by simpa only [hJeq.eq_of_nhds] using hR)

end BryantVerification
