import BryantVerification.RadialRiemannianChartInverse
import BryantVerification.RadialSmoothLocalization

/-! # Jointly smooth local geodesics of the given Riemannian manifold

The metric, inverse, spray, phase family and manifold endpoint family are
constructed from the smooth Riemannian bundle. Smooth dependence on initial
position and velocity is a conclusion.
-/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold Metric
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Fin N → ℝ) M]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]

theorem exists_smooth_riemannian_chart_geodesic_family (p : M)
    {x : Fin N → ℝ} (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target)
    (v : Fin N → ℝ) :
    ∃ r > (0 : ℝ), ∃ ε > (0 : ℝ),
      ∃ Φ : (((Fin N → ℝ) × (Fin N → ℝ)) × ℝ) → ((Fin N → ℝ) × (Fin N → ℝ)),
        ContDiffOn ℝ ∞ Φ (ball (x, v) r ×ˢ Ioo (-ε) ε) ∧
        ContMDiffOn 𝓘(ℝ, ((Fin N → ℝ) × (Fin N → ℝ)) × ℝ) 𝓘(ℝ, Fin N → ℝ) ∞
          (fun q => (extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm (Φ q).1)
          (ball (x, v) r ×ˢ Ioo (-ε) ε) ∧
        ∀ z ∈ ball (x, v) r, Φ (z, 0) = z ∧ ∀ t ∈ Ioo (-ε) ε,
          (Φ (z, t)).1 ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target ∧
          HasDerivAt (fun s => (Φ (z, s)).1) (Φ (z, t)).2 t ∧
          HasDerivAt (fun s => (Φ (z, s)).2)
            (geodesicAcceleration (riemannianChartMetric p) (riemannianChartInverse p)
              (Φ (z, t)).1 (Φ (z, t)).2) t := by
  let U := (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target ×ˢ (univ : Set (Fin N → ℝ))
  have hU : IsOpen U := (isOpen_extChartAt_target p).prod isOpen_univ
  have hs : ContDiffOn ℝ ∞
      (geodesicSpray (riemannianChartMetric p) (riemannianChartInverse p)) U := by
    rintro ⟨y, w⟩ hy
    exact (geodesicSpray_contDiffAt (riemannianChartMetric_contDiffAt p hy.1)
      (riemannianChartInverse_contDiffAt p hy.1) w).contDiffWithinAt
  obtain ⟨r, hr, ε, hε, Φ, hΦ, hsol⟩ := exists_smooth_local_flow_on_open hU hs
    (show (x, v) ∈ U from ⟨hx, mem_univ _⟩)
  refine ⟨r, hr, ε, hε, Φ, hΦ, ?_, ?_⟩
  · apply (contMDiffOn_extChartAt_symm p).comp hΦ.fst.contMDiffOn
    intro q hq
    exact ((hsol q.1 hq.1).2 q.2 hq.2).1.1
  · intro z hz
    refine ⟨(hsol z hz).1, ?_⟩
    intro t ht
    have h := (hsol z hz).2 t ht
    exact ⟨h.1.1, h.2.fst, h.2.snd⟩

end BryantVerification.GlobalRadialChart
