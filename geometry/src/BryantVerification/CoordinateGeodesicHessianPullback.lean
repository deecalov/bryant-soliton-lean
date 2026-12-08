import BryantVerification.CoordinateGeodesicRicciPullback
import BryantVerification.CovarianceTransfer

/-! # Hessian covariance from actual local smooth jets -/

namespace BryantVerification

open Filter Finset
open scoped Topology ContDiff

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ}

theorem hess_of_smooth_metric_pullback
    {g₁ g₂ gi₂ : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    {ψ : (Fin N → ℝ) → (Fin N → ℝ)} {f : (Fin N → ℝ) → ℝ} {x : Fin N → ℝ}
    (hψ : ContDiffAt ℝ ∞ ψ x) (hf : ContDiffAt ℝ ∞ f (ψ x))
    (hJ : IsUnit (coordinateJacobian ψ x))
    (hg₂ : ∀ i j, ContDiffAt ℝ ∞ (fun y => g₂ y i j) (ψ x))
    (hsym : ∀ y i j, g₂ y i j = g₂ y j i)
    (hgisym : ∀ i j, gi₂ (ψ x) i j = gi₂ (ψ x) j i)
    (hinv : ∀ i j, ∑ k, gi₂ (ψ x) i k * g₂ (ψ x) j k = if i = j then 1 else 0)
    (hmetric : g₁ =ᶠ[𝓝 x] pullbackMetric g₂ ψ (coordinateJacobian ψ)) (i j : Fin N) :
    hess g₁ (fun y => (g₁ y)⁻¹) (fun y => f (ψ y)) x i j =
      ∑ a, ∑ b, hess g₂ gi₂ f (ψ x) a b * coordinateJacobian ψ x a i *
        coordinateJacobian ψ x b j := by
  let J := coordinateJacobian ψ
  let K := fun y => (J y)⁻¹
  have hJK (a b : Fin N) : ∑ c, J x a c * K x c b = if a = b then 1 else 0 :=
    congrArg (fun B : Matrix (Fin N) (Fin N) ℝ => B a b)
      (Matrix.mul_nonsing_inv (J x) ((Matrix.isUnit_iff_isUnit_det _).mp hJ))
  have hψd := hψ.differentiableAt (by simp)
  have hfd := hf.differentiableAt (by simp)
  have hJd (m a b : Fin N) : PDiffAt m (fun y => J y a b) x :=
    pdiffAt_of_differentiableAt
      ((coordinateJacobian_contDiffAt hψ a b).differentiableAt (by simp)) m
  have hfdcomp (m b : Fin N) : PDiffAt m (fun y => pderiv b f (ψ y)) x := by
    have hc : ContDiffAt ℝ ∞ (fun y => pderiv b f (ψ y)) x :=
      ContDiffAt.comp (f := ψ) (g := pderiv b f) x (contDiffAt_pderiv hf b) hψ
    exact pdiffAt_of_differentiableAt (hc.differentiableAt (by simp)) m
  have hchain (m : Fin N) : pderiv m (fun y => f (ψ y)) x =
      ∑ b, pderiv b f (ψ x) * J x b m :=
    pderiv_comp m hfd.hasFDerivAt (coordinate_slice_hasDerivAt hψd m)
  have hinner : (fun y => pderiv j (fun z => f (ψ z)) y) =ᶠ[𝓝 x]
      fun y => ∑ b, pderiv b f (ψ y) * J y b j := by
    have hfn := hψ.continuousAt.tendsto.eventually
      ((hf.of_le (show (1 : ℕ∞ω) ≤ ∞ by simp)).eventually (by simp))
    filter_upwards [hfn, (hψ.of_le (show (1 : ℕ∞ω) ≤ ∞ by simp)).eventually (by simp)]
      with y hyf hyψ
    exact pderiv_comp j (hyf.differentiableAt one_ne_zero).hasFDerivAt
      (coordinate_slice_hasDerivAt (hyψ.differentiableAt one_ne_zero) j)
  have hleft : pderiv i (fun y => pderiv j (fun z => f (ψ z)) y) x =
      (∑ b, (∑ a, pderiv a (pderiv b f) (ψ x) * J x a i) * J x b j) +
        ∑ b, pderiv b f (ψ x) * pderiv i (fun y => J y b j) x := by
    rw [pderiv_eq_of_eventuallyEq hinner i,
      pderiv_finsum (fun b => PDiffAt.mul (hfdcomp i b) (hJd i b j))]
    rw [Finset.sum_congr rfl fun b _ => pderiv_mul (hfdcomp i b) (hJd i b j),
      Finset.sum_add_distrib]
    congr 1
    refine Finset.sum_congr rfl fun b _ => ?_
    congr 1
    exact pderiv_comp i ((contDiffAt_pderiv hf b).differentiableAt (by simp)).hasFDerivAt
      (coordinate_slice_hasDerivAt hψd i)
  have hright : (∑ k, pullbackChristoffel g₂ gi₂ J K ψ x k i j *
        pderiv k (fun z => f (ψ z)) x) =
      ∑ c, pderiv c f (ψ x) * pbRaw g₂ gi₂ J ψ x c i j := by
    simp only [hchain]
    have hexp (k : Fin N) : pullbackChristoffel g₂ gi₂ J K ψ x k i j *
        (∑ c, pderiv c f (ψ x) * J x c k) =
        ∑ c, pderiv c f (ψ x) * (pullbackChristoffel g₂ gi₂ J K ψ x k i j * J x c k) := by
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun c _ => by ring
    rw [Finset.sum_congr rfl fun k _ => hexp k, Finset.sum_comm]
    refine Finset.sum_congr rfl fun c _ => ?_
    rw [← Finset.mul_sum, pullbackChristoffel_contract_J hJK c i j]
  have hΓ := christoffel_of_smooth_metric_pullback hψ hJ hg₂ hsym hgisym hinv hmetric
  unfold hess
  simp only [hΓ]
  change _ - (∑ k, pullbackChristoffel g₂ gi₂ J K ψ x k i j *
    pderiv k (fun z => f (ψ z)) x) = _
  rw [hleft, hright]
  have hraw (c : Fin N) : pderiv c f (ψ x) * pbRaw g₂ gi₂ J ψ x c i j =
      pderiv c f (ψ x) * (∑ a, ∑ b, christoffel g₂ gi₂ (ψ x) c a b * J x a i * J x b j) +
        pderiv c f (ψ x) * pderiv i (fun y => J y c j) x := by
    unfold pbRaw
    ring
  rw [Finset.sum_congr rfl fun c _ => hraw c, Finset.sum_add_distrib]
  have hRHS : (∑ a, ∑ b, (pderiv a (pderiv b f) (ψ x) -
      ∑ c, christoffel g₂ gi₂ (ψ x) c a b * pderiv c f (ψ x)) * J x a i * J x b j) =
      (∑ b, (∑ a, pderiv a (pderiv b f) (ψ x) * J x a i) * J x b j) -
        ∑ c, pderiv c f (ψ x) *
          ∑ a, ∑ b, christoffel g₂ gi₂ (ψ x) c a b * J x a i * J x b j := by
    have hsplit (a b : Fin N) : (pderiv a (pderiv b f) (ψ x) -
        ∑ c, christoffel g₂ gi₂ (ψ x) c a b * pderiv c f (ψ x)) * J x a i * J x b j =
        pderiv a (pderiv b f) (ψ x) * J x a i * J x b j -
          ∑ c, pderiv c f (ψ x) * (christoffel g₂ gi₂ (ψ x) c a b * J x a i * J x b j) := by
      rw [sub_mul, sub_mul, Finset.sum_mul, Finset.sum_mul]
      congr 1
      exact Finset.sum_congr rfl fun c _ => by ring
    rw [Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun b _ => hsplit a b]
    simp only [Finset.sum_sub_distrib]
    congr 1
    · rw [Finset.sum_comm]
      exact Finset.sum_congr rfl fun b _ => (Finset.sum_mul ..).symm
    · rw [sum3_rot (fun a b c => pderiv c f (ψ x) *
        (christoffel g₂ gi₂ (ψ x) c a b * J x a i * J x b j))]
      refine Finset.sum_congr rfl fun c _ => ?_
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun a _ => (Finset.mul_sum ..).symm
  change _ = ∑ a, ∑ b, (pderiv a (pderiv b f) (ψ x) -
    ∑ c, christoffel g₂ gi₂ (ψ x) c a b * pderiv c f (ψ x)) * J x a i * J x b j
  rw [hRHS]
  ring

end BryantVerification
