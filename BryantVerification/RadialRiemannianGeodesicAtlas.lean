import BryantVerification.RadialRiemannianChartConnection
import BryantVerification.CoordinateGeodesicCovariance
import BryantVerification.RadialRiemannianGeodesic

/-! # Atlas independence of the Riemannian geodesic equation -/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold Matrix
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Fin N → ℝ) M]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]

theorem riemannian_chart_geodesic_covariance (p q : M)
    {γ velocity : ℝ → (Fin N → ℝ)} {t : ℝ}
    (hx : γ t ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target)
    (hq : (extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm (γ t) ∈
      (extChartAt 𝓘(ℝ, Fin N → ℝ) q).source)
    (hγ : HasDerivAt γ (velocity t) t)
    (hv : HasDerivAt velocity
      (geodesicAcceleration (riemannianChartMetric p) (riemannianChartInverse p)
        (γ t) (velocity t)) t) :
    HasDerivAt (fun s => riemannianChartTransition (N := N) p q (γ s))
      (riemannianChartJacobian (N := N) p q (γ t) *ᵥ velocity t) t ∧
      HasDerivAt (fun s => riemannianChartJacobian (N := N) p q (γ s) *ᵥ velocity s)
        (geodesicAcceleration (riemannianChartMetric q) (riemannianChartInverse q)
          (riemannianChartTransition (N := N) p q (γ t))
          (riemannianChartJacobian (N := N) p q (γ t) *ᵥ velocity t)) t :=
  coordinate_geodesic_under_smooth_map (riemannianChartTransition_contDiffAt p q hx hq)
    (riemannianChartChristoffel_transition p q hx hq)
    (riemannianChartJacobian_mul_inverse p q hx hq) hγ hv

theorem chart_geodesic_is_riemannian (p : M)
    {γ velocity : ℝ → (Fin N → ℝ)} {a b : ℝ}
    (hM : ContMDiffOn 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) 1
      (fun t => (extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm (γ t)) (Ioo a b))
    (hchart : ∀ t ∈ Ioo a b, γ t ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target)
    (hγ : ∀ t ∈ Ioo a b, HasDerivAt γ (velocity t) t)
    (hv : ∀ t ∈ Ioo a b, HasDerivAt velocity
      (geodesicAcceleration (riemannianChartMetric p) (riemannianChartInverse p)
        (γ t) (velocity t)) t) :
    IsRiemannianGeodesicOn (N := N)
      (fun t => (extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm (γ t)) (Ioo a b) := by
  refine ⟨hM, ?_⟩
  intro t ht q hq
  have hc := (hM t ht).contMDiffAt (isOpen_Ioo.mem_nhds ht) |>.continuousAt
  have hnear : ∀ᶠ s in 𝓝 t, s ∈ Ioo a b ∧
      (extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm (γ s) ∈
        (extChartAt 𝓘(ℝ, Fin N → ℝ) q).source := by
    filter_upwards [isOpen_Ioo.mem_nhds ht,
      hc.eventually ((isOpen_extChartAt_source q).mem_nhds hq)] with s hs hsq
    exact ⟨hs, hsq⟩
  obtain ⟨c, d, ⟨hct, htd⟩, hsub⟩ := mem_nhds_iff_exists_Ioo_subset.mp hnear
  refine ⟨c, d, hct, htd, fun s hs => (hsub hs).1,
    (fun s => riemannianChartJacobian (N := N) p q (γ s) *ᵥ velocity s), ?_⟩
  intro s hs
  have h := hsub hs
  exact ⟨h.2, riemannian_chart_geodesic_covariance p q (hchart s h.1) h.2
    (hγ s h.1) (hv s h.1)⟩

end BryantVerification.GlobalRadialChart
