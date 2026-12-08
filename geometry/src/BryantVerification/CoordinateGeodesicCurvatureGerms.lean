import BryantVerification.CoordinateGeodesicGerms
import BryantVerification.CovarianceCurvature

/-! # Curvature and Hessian depend only on local metric and potential germs -/

namespace BryantVerification

open Filter
open scoped Topology ContDiff

variable {N : ℕ}

theorem pderiv_eventuallyEq {F H : (Fin N → ℝ) → ℝ} {x : Fin N → ℝ}
    (h : F =ᶠ[𝓝 x] H) (m : Fin N) : pderiv m F =ᶠ[𝓝 x] pderiv m H :=
  h.eventuallyEq_nhds.mono fun _ hy => pderiv_eq_of_eventuallyEq hy m

theorem christoffel_eventuallyEq
    {g h gi hi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ} {x : Fin N → ℝ}
    (hg : g =ᶠ[𝓝 x] h) (hgi : gi =ᶠ[𝓝 x] hi) (ρ i j : Fin N) :
    (fun y => christoffel g gi y ρ i j) =ᶠ[𝓝 x]
      fun y => christoffel h hi y ρ i j := by
  filter_upwards [hg.eventuallyEq_nhds, hgi] with y hy hyi
  exact christoffel_eq_of_metric_germ hy hyi ρ i j

theorem riemann_eq_of_connection_germ
    {g h gi hi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ} {x : Fin N → ℝ}
    (hΓ : ∀ ρ i j, (fun y => christoffel g gi y ρ i j) =ᶠ[𝓝 x]
      fun y => christoffel h hi y ρ i j) (ρ σ μ ν : Fin N) :
    riemann g gi x ρ σ μ ν = riemann h hi x ρ σ μ ν := by
  unfold riemann
  simp only [pderiv_eq_of_eventuallyEq (hΓ _ _ _), (hΓ _ _ _).eq_of_nhds]

theorem ricci_eq_of_metric_germ
    {g h gi hi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ} {x : Fin N → ℝ}
    (hg : g =ᶠ[𝓝 x] h) (hgi : gi =ᶠ[𝓝 x] hi) (i j : Fin N) :
    ricci g gi x i j = ricci h hi x i j := by
  unfold ricci
  exact Finset.sum_congr rfl fun _ _ =>
    riemann_eq_of_connection_germ (christoffel_eventuallyEq hg hgi) _ _ _ _

theorem hess_eq_of_metric_potential_germ
    {g h gi hi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ}
    {f k : (Fin N → ℝ) → ℝ} {x : Fin N → ℝ}
    (hg : g =ᶠ[𝓝 x] h) (hgi : gi x = hi x) (hf : f =ᶠ[𝓝 x] k) (i j : Fin N) :
    hess g gi f x i j = hess h hi k x i j := by
  unfold hess
  simp only [pderiv_eq_of_eventuallyEq (pderiv_eventuallyEq hf j) i,
    pderiv_eq_of_eventuallyEq hf, christoffel_eq_of_metric_germ hg hgi]

theorem pderiv_pderiv_symmetric {f : (Fin N → ℝ) → ℝ} {x : Fin N → ℝ}
    (hf : ContDiffAt ℝ ∞ f x) (i j : Fin N) :
    pderiv i (pderiv j f) x = pderiv j (pderiv i f) x := by
  let ψ : (Fin N → ℝ) → (Fin N → ℝ) := fun y _ => f y
  have hψ : ContDiffAt ℝ ∞ ψ x := contDiffAt_pi.mpr fun _ => hf
  have he (a b : Fin N) :
      (fun y => coordinateJacobian ψ y a b) =ᶠ[𝓝 x] pderiv b f := by
    filter_upwards [(hf.of_le (show (1 : ℕ∞ω) ≤ ∞ by simp)).eventually (by simp)] with y hy
    have hd := (hy.differentiableAt one_ne_zero).hasFDerivAt
    have hψd : HasFDerivAt ψ (ContinuousLinearMap.pi fun _ : Fin N => fderiv ℝ f y) y :=
      hasFDerivAt_pi.mpr fun _ => hd
    change fderiv ℝ ψ y (Pi.single b 1) a = pderiv b f y
    rw [hψd.fderiv]
    exact (pderiv_eq_fderiv_single hd b).symm
  exact (pderiv_eq_of_eventuallyEq (he i j) i).symm.trans
    ((coordinateJacobian_mixed_symmetric hψ i i j).trans
      (pderiv_eq_of_eventuallyEq (he i i) j))

end BryantVerification
