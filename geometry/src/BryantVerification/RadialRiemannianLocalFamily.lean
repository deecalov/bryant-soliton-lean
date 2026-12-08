import BryantVerification.RadialRiemannianSmoothGeodesic
import BryantVerification.RadialRiemannianGeodesicAtlas

/-! # A smooth local family of intrinsic Riemannian geodesics -/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold Metric
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Fin N → ℝ) M]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]

theorem exists_smooth_local_riemannian_geodesic_family (p : M)
    {x : Fin N → ℝ} (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target)
    (v : Fin N → ℝ) :
    ∃ r > (0 : ℝ), ∃ ε > (0 : ℝ),
      ∃ Φ : (((Fin N → ℝ) × (Fin N → ℝ)) × ℝ) → ((Fin N → ℝ) × (Fin N → ℝ)),
        ContDiffOn ℝ ∞ Φ (ball (x, v) r ×ˢ Ioo (-ε) ε) ∧
        ContMDiffOn 𝓘(ℝ, ((Fin N → ℝ) × (Fin N → ℝ)) × ℝ) 𝓘(ℝ, Fin N → ℝ) ∞
          (fun q => (extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm (Φ q).1)
          (ball (x, v) r ×ˢ Ioo (-ε) ε) ∧
        ∀ z ∈ ball (x, v) r, Φ (z, 0) = z ∧
          IsRiemannianGeodesicOn (N := N)
            (fun t => (extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm (Φ (z, t)).1) (Ioo (-ε) ε) := by
  obtain ⟨r, hr, ε, hε, Φ, hΦ, hM, hsol⟩ :=
    exists_smooth_riemannian_chart_geodesic_family p hx v
  refine ⟨r, hr, ε, hε, Φ, hΦ, hM, ?_⟩
  intro z hz
  refine ⟨(hsol z hz).1, ?_⟩
  have hparam : ContDiff ℝ ∞ (fun t : ℝ => (z, t)) := contDiff_const.prodMk contDiff_id
  have hcurve : ContMDiffOn 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) ∞
      (fun t => (extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm (Φ (z, t)).1) (Ioo (-ε) ε) :=
    hM.comp hparam.contMDiff.contMDiffOn (fun _ ht => ⟨hz, ht⟩)
  exact chart_geodesic_is_riemannian p (hcurve.of_le (by simp))
    (fun t ht => ((hsol z hz).2 t ht).1)
    (fun t ht => ((hsol z hz).2 t ht).2.1)
    (fun t ht => ((hsol z hz).2 t ht).2.2)

end BryantVerification.GlobalRadialChart
