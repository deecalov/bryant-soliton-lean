import BryantVerification.RadialRiemannianGeodesic
import BryantVerification.RadialRiemannianChartContinuation

/-! # Complete Riemannian geodesics have finite-time chart continuations

Neither the speed bound nor the position or velocity endpoint is assumed.
They follow from the affine geodesic equations and metric completeness.
The conclusion is a genuine continuation of the incoming chart solution.
-/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold
open scoped Topology Manifold ContDiff Bundle ENNReal NNReal

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Fin N → ℝ) M] [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin N → ℝ) M]

theorem IsRiemannianGeodesicOn.exists_position_limit
    {γ : ℝ → M} {T : ℝ} (h : IsRiemannianGeodesicOn (N := N) γ (Iio T)) :
    ∃ p : M, Tendsto γ (𝓝[<] T) (𝓝 p) := by
  let C := ‖mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) γ (T - 1) 1‖₊
  apply exists_position_limit_of_complete_bounded_speed (C := C) h.1
  intro t ht
  have heq := h.speed_constant isOpen_Iio (convex_Iio T).isPreconnected ht
    (show T - 1 ∈ Iio T by simp)
  have hen : ‖mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) γ t 1‖ₑ = (C : ℝ≥0∞) := by
    rw [← ofReal_norm]
    rw [heq]
    exact ofReal_norm _
  exact hen.le

theorem IsRiemannianGeodesicOn.exists_endpoint_chart
    {γ : ℝ → M} {T : ℝ} (h : IsRiemannianGeodesicOn (N := N) γ (Iio T)) :
    ∃ p : M, ∃ a < T, Tendsto γ (𝓝[<] T) (𝓝 p) ∧
      (∀ t ∈ Ioo a T, γ t ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).source) ∧
      Tendsto (fun t => extChartAt 𝓘(ℝ, Fin N → ℝ) p (γ t))
        (𝓝[<] T) (𝓝 (extChartAt 𝓘(ℝ, Fin N → ℝ) p p)) := by
  obtain ⟨p, hp⟩ := h.exists_position_limit
  have hsource := mem_extChartAt_source (I := 𝓘(ℝ, Fin N → ℝ)) p
  have hev := hp.eventually ((isOpen_extChartAt_source p).mem_nhds hsource)
  obtain ⟨a, ha, hchart⟩ := mem_nhdsLT_iff_exists_Ioo_subset.mp hev
  refine ⟨p, a, ha, hp, fun t ht => hchart ht, ?_⟩
  have hc : ContinuousAt (extChartAt 𝓘(ℝ, Fin N → ℝ) p) p :=
    (mdifferentiableAt_extChartAt (I := 𝓘(ℝ, Fin N → ℝ))
      (by simpa only [extChartAt_source] using hsource)).continuousAt
  exact hc.tendsto.comp hp

theorem IsRiemannianGeodesicOn.extends_in_endpoint_chart [Nonempty (Fin N)]
    {γ : ℝ → M} {T : ℝ} (h : IsRiemannianGeodesicOn (N := N) γ (Iio T)) :
    ∃ p : M, ∃ a < T, ∃ γext velocityExt : ℝ → (Fin N → ℝ),
      ∃ vT : Fin N → ℝ, ∃ ε > (0 : ℝ),
        Tendsto γ (𝓝[<] T) (𝓝 p) ∧
        EqOn (fun t => extChartAt 𝓘(ℝ, Fin N → ℝ) p (γ t)) γext (Ioo a T) ∧
        EqOn (deriv (fun t => extChartAt 𝓘(ℝ, Fin N → ℝ) p (γ t))) velocityExt (Ioo a T) ∧
        γext T = extChartAt 𝓘(ℝ, Fin N → ℝ) p p ∧ velocityExt T = vT ∧
        Tendsto (deriv (fun t => extChartAt 𝓘(ℝ, Fin N → ℝ) p (γ t)))
          (𝓝[<] T) (𝓝 vT) ∧
        ∀ t ∈ Ioo a (T + ε), HasDerivAt γext (velocityExt t) t ∧
          HasDerivAt velocityExt
            (geodesicAcceleration (riemannianChartMetric p) (riemannianChartInverse p)
              (γext t) (velocityExt t)) t := by
  obtain ⟨p, a, ha, hp, hchart, hlimit⟩ := h.exists_endpoint_chart
  have hd := fun (t : ℝ) (ht : t ∈ Ioo a T) =>
    h.coordinate_derivatives ht.2 p (hchart t ht)
  obtain ⟨γext, velocityExt, vT, ε, hε, hγ, hv, hposition, hvelocity, hvlimit, hode⟩ :=
    riemannian_chart_geodesic_extends_past_position_limit p
      ((extChartAt 𝓘(ℝ, Fin N → ℝ) p).map_source (mem_extChartAt_source p))
      (fun t ht => (extChartAt 𝓘(ℝ, Fin N → ℝ) p).map_source (hchart t ht))
      ha hlimit (fun t ht => (hd t ht).1) (fun t ht => (hd t ht).2)
  exact ⟨p, a, ha, γext, velocityExt, vT, ε, hε, hp,
    hγ, hv, hposition, hvelocity, hvlimit, hode⟩

end BryantVerification.GlobalRadialChart
