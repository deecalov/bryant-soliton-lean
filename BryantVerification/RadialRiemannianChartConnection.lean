import BryantVerification.RadialRiemannianChartTransition
import BryantVerification.CoordinateGeodesicGerms

/-! # Coordinate covariance of the actual Riemannian chart connection -/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Fin N → ℝ) M]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]

noncomputable def riemannianChartJacobianInverse (p q : M) (x : Fin N → ℝ) :
    Matrix (Fin N) (Fin N) ℝ := (riemannianChartJacobian (N := N) p q x)⁻¹

theorem riemannianChartJacobian_mul_inverse (p q : M) {x : Fin N → ℝ}
    (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target)
    (hq : (extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x ∈
      (extChartAt 𝓘(ℝ, Fin N → ℝ) q).source) (i j : Fin N) :
    ∑ k, riemannianChartJacobian (N := N) p q x i k *
      riemannianChartJacobianInverse (N := N) p q x k j = if i = j then 1 else 0 := by
  have h := Matrix.mul_nonsing_inv (riemannianChartJacobian (N := N) p q x)
    ((Matrix.isUnit_iff_isUnit_det _).mp (riemannianChartJacobian_isUnit p q hx hq))
  exact congrArg (fun A : Matrix (Fin N) (Fin N) ℝ => A i j) h

theorem riemannianChartJacobian_inverse_mul (p q : M) {x : Fin N → ℝ}
    (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target)
    (hq : (extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x ∈
      (extChartAt 𝓘(ℝ, Fin N → ℝ) q).source) (i j : Fin N) :
    ∑ k, riemannianChartJacobianInverse (N := N) p q x i k *
      riemannianChartJacobian (N := N) p q x k j = if i = j then 1 else 0 := by
  have h := Matrix.nonsing_inv_mul (riemannianChartJacobian (N := N) p q x)
    ((Matrix.isUnit_iff_isUnit_det _).mp (riemannianChartJacobian_isUnit p q hx hq))
  exact congrArg (fun A : Matrix (Fin N) (Fin N) ℝ => A i j) h

variable [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]

theorem riemannianChartInverse_transition (p q : M) {x : Fin N → ℝ}
    (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target)
    (hq : (extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x ∈
      (extChartAt 𝓘(ℝ, Fin N → ℝ) q).source) :
    riemannianChartInverse p x =
      pullbackMetricInv (riemannianChartInverse q) (riemannianChartTransition (N := N) p q)
        (riemannianChartJacobianInverse (N := N) p q) x := by
  have hg : riemannianChartMetric p x =
      pullbackMetric (riemannianChartMetric q) (riemannianChartTransition (N := N) p q)
        (riemannianChartJacobian (N := N) p q) x := by
    ext i j
    exact riemannianChartMetric_transition p q hx hq i j
  have hpull := pullbackMetricInv_mul (g := riemannianChartMetric q)
    (ginv := riemannianChartInverse q) (ψ := riemannianChartTransition (N := N) p q)
    (J := riemannianChartJacobian (N := N) p q)
    (Jinv := riemannianChartJacobianInverse (N := N) p q) (x := x)
    (riemannianChartInverse_identity q ((extChartAt 𝓘(ℝ, Fin N → ℝ) q).map_source hq))
    (riemannianChartJacobian_mul_inverse p q hx hq)
    (riemannianChartJacobian_inverse_mul p q hx hq)
  apply Matrix.inv_eq_left_inv
  ext i j
  simp only [Matrix.mul_apply, Matrix.one_apply]
  have h := hpull i j
  rw [← hg] at h
  simpa only [riemannianChartMetric_symm p x] using h

variable [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
  (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]

theorem riemannianChartChristoffel_transition (p q : M) {x : Fin N → ℝ}
    (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target)
    (hq : (extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x ∈
      (extChartAt 𝓘(ℝ, Fin N → ℝ) q).source) (ρ i j : Fin N) :
    christoffel (riemannianChartMetric p) (riemannianChartInverse p) x ρ i j =
      pullbackChristoffel (riemannianChartMetric q) (riemannianChartInverse q)
        (riemannianChartJacobian (N := N) p q) (riemannianChartJacobianInverse (N := N) p q)
        (riemannianChartTransition (N := N) p q) x ρ i j := by
  let ψ := riemannianChartTransition (N := N) p q
  have hψ : ContDiffAt ℝ ∞ ψ x := riemannianChartTransition_contDiffAt p q hx hq
  have htarget : ψ x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) q).target :=
    (extChartAt 𝓘(ℝ, Fin N → ℝ) q).map_source hq
  have hg : ∀ a b, ContDiffAt ℝ ∞ (fun y => riemannianChartMetric q y a b) (ψ x) :=
    riemannianChartMetric_contDiffAt q htarget
  have hcomp : ∀ a b, ContDiffAt ℝ ∞ (fun y => riemannianChartMetric q (ψ y) a b) x := by
    intro a b
    exact ContDiffAt.comp (f := ψ) (g := fun y => riemannianChartMetric q y a b) x (hg a b) hψ
  have htransform := christoffel_pullback
    (g := riemannianChartMetric q) (ginv := riemannianChartInverse q)
    (J := riemannianChartJacobian (N := N) p q)
    (Jinv := riemannianChartJacobianInverse (N := N) p q) (ψ := ψ) (x := x)
    (riemannianChartMetric_symm q) (riemannianChartInverse_symm q htarget)
    (riemannianChartInverse_identity q htarget)
    (riemannianChartJacobian_mul_inverse p q hx hq)
    (riemannianChartJacobian_inverse_mul p q hx hq)
    (fun a b => ((hg a b).differentiableAt (by simp)).hasFDerivAt)
    (fun m => coordinate_slice_hasDerivAt (hψ.differentiableAt (by simp)) m)
    (fun _ _ => rfl)
    (fun m a b => pdiffAt_of_differentiableAt ((hcomp a b).differentiableAt (by simp)) m)
    (fun m a c => pdiffAt_of_differentiableAt
      ((riemannianChartJacobian_contDiffAt p q hx hq a c).differentiableAt (by simp)) m)
    (fun c a b => coordinateJacobian_mixed_symmetric hψ c a b) ρ i j
  exact (christoffel_eq_of_metric_germ (riemannianChartMetric_eventually_transition p q hx hq)
    (riemannianChartInverse_transition p q hx hq) ρ i j).trans htransform.symm

end BryantVerification.GlobalRadialChart
