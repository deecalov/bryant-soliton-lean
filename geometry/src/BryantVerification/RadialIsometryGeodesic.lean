import BryantVerification.RadialRiemannianIsometryMetric
import BryantVerification.CoordinateGeodesicMetricPullback
import BryantVerification.RadialRiemannianGeodesic

/-! # A smooth metric isometry carries actual affine geodesics to geodesics -/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold Matrix
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Fin N → ℝ) M]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]

theorem isometry_coordinate_geodesic_covariance {ρ : M → M}
    (hρ : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ ρ)
    (hmetric : IsRiemannianMetricIsometry (N := N) ρ) (p q : M)
    {γ velocity : ℝ → (Fin N → ℝ)} {t : ℝ}
    (hx : γ t ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target)
    (hq : ρ ((extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm (γ t)) ∈
      (extChartAt 𝓘(ℝ, Fin N → ℝ) q).source)
    (hγ : HasDerivAt γ (velocity t) t)
    (hv : HasDerivAt velocity
      (geodesicAcceleration (riemannianChartMetric p) (riemannianChartInverse p)
        (γ t) (velocity t)) t) :
    HasDerivAt (fun s => isometryChartMap (N := N) ρ p q (γ s))
      (coordinateJacobian (isometryChartMap (N := N) ρ p q) (γ t) *ᵥ velocity t) t ∧
    HasDerivAt (fun s => coordinateJacobian (isometryChartMap (N := N) ρ p q) (γ s) *ᵥ velocity s)
      (geodesicAcceleration (riemannianChartMetric q) (riemannianChartInverse q)
        (isometryChartMap (N := N) ρ p q (γ t))
        (coordinateJacobian (isometryChartMap (N := N) ρ p q) (γ t) *ᵥ velocity t)) t := by
  let ψ := isometryChartMap (N := N) ρ p q
  have hψ := isometryChartMap_contDiffAt hρ p q hx hq
  have hJ := isometryChartMap_jacobian_isUnit hρ hmetric p q hx hq
  have htarget : ψ (γ t) ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) q).target :=
    (extChartAt 𝓘(ℝ, Fin N → ℝ) q).map_source hq
  have hΓ := christoffel_of_smooth_metric_pullback hψ hJ
    (riemannianChartMetric_contDiffAt q htarget) (riemannianChartMetric_symm q)
    (riemannianChartInverse_symm q htarget) (riemannianChartInverse_identity q htarget)
    (isometryChartMap_metric_germ hρ hmetric p q hx hq)
  have hJK (a b : Fin N) :
      ∑ k, coordinateJacobian ψ (γ t) a k * (coordinateJacobian ψ (γ t))⁻¹ k b =
        if a = b then 1 else 0 :=
    congrArg (fun B : Matrix (Fin N) (Fin N) ℝ => B a b)
      (Matrix.mul_nonsing_inv _ ((Matrix.isUnit_iff_isUnit_det _).mp hJ))
  exact coordinate_geodesic_under_smooth_map hψ hΓ hJK hγ hv

theorem IsRiemannianGeodesicOn.map_isometry {γ : ℝ → M} {U : Set ℝ}
    (hγ : IsRiemannianGeodesicOn (N := N) γ U) (hU : IsOpen U) {ρ : M → M}
    (hρ : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ ρ)
    (hmetric : IsRiemannianMetricIsometry (N := N) ρ) :
    IsRiemannianGeodesicOn (N := N) (fun t => ρ (γ t)) U := by
  have hρ1 : ContMDiffOn 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) 1 ρ (univ : Set M) :=
    (hρ.of_le (by simp)).contMDiffOn
  have hM : ContMDiffOn 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) 1 (fun t => ρ (γ t)) U :=
    hρ1.comp hγ.1 (fun _ _ => mem_univ _)
  refine ⟨hM, ?_⟩
  intro t ht q hq
  let p := γ t
  let c := extChartAt 𝓘(ℝ, Fin N → ℝ) p
  obtain ⟨a, b, hat, htb, hab, velocity, hv⟩ := hγ.2 t ht p (mem_extChartAt_source p)
  have hc := (hM t ht).contMDiffAt (hU.mem_nhds ht) |>.continuousAt
  have hnear : ∀ᶠ s in 𝓝 t, s ∈ Ioo a b ∧
      ρ (γ s) ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) q).source := by
    filter_upwards [isOpen_Ioo.mem_nhds ⟨hat, htb⟩,
      hc.eventually ((isOpen_extChartAt_source q).mem_nhds hq)] with s hs hsq
    exact ⟨hs, hsq⟩
  obtain ⟨d, e, ⟨hdt, hte⟩, hde⟩ := mem_nhds_iff_exists_Ioo_subset.mp hnear
  let ψ := isometryChartMap (N := N) ρ p q
  let x := fun s => c (γ s)
  have hψeval (s : ℝ) (hs : s ∈ Ioo a b) :
      ψ (x s) = extChartAt 𝓘(ℝ, Fin N → ℝ) q (ρ (γ s)) := by
    change extChartAt 𝓘(ℝ, Fin N → ℝ) q (ρ (c.symm (c (γ s)))) = _
    rw [c.left_inv (hv s hs).1]
  refine ⟨d, e, hdt, hte, fun s hs => hab (hde hs).1,
    (fun s => coordinateJacobian ψ (x s) *ᵥ velocity s), ?_⟩
  intro s hs
  have h := hde hs
  have hq' : ρ (c.symm (x s)) ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) q).source := by
    dsimp [x]
    rw [c.left_inv (hv s h.1).1]
    exact h.2
  have hcov := isometry_coordinate_geodesic_covariance hρ hmetric p q
    (c.map_source (hv s h.1).1) hq' (hv s h.1).2.1 (hv s h.1).2.2
  refine ⟨h.2, ?_, ?_⟩
  · apply hcov.1.congr_of_eventuallyEq
    filter_upwards [isOpen_Ioo.mem_nhds h.1] with r hr
    exact (hψeval r hr).symm
  · have hd := hcov.2
    change HasDerivAt (fun r => coordinateJacobian ψ (x r) *ᵥ velocity r)
      (geodesicAcceleration (riemannianChartMetric q) (riemannianChartInverse q)
        (ψ (x s)) (coordinateJacobian ψ (x s) *ᵥ velocity s)) s at hd
    rw [hψeval s h.1] at hd
    exact hd

end BryantVerification.GlobalRadialChart
