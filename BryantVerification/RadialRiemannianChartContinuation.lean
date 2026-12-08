import BryantVerification.RadialRiemannianChartInverse

/-! # Geodesic endpoint continuation for coefficients of an actual manifold

The metric, its inverse, coercivity, and their local regularity are all
constructed from the smooth Riemannian bundle. Only the incoming geodesic
equations and its position limit remain hypotheses.
-/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} [Nonempty (Fin N)] {M : Type*} [TopologicalSpace M]
  [ChartedSpace (Fin N → ℝ) M] [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]

theorem riemannian_chart_geodesic_extends_past_position_limit
    (p : M) {γ velocity : ℝ → (Fin N → ℝ)} {x : Fin N → ℝ} {a T : ℝ}
    (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target)
    (hchart : ∀ t ∈ Ioo a T, γ t ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target)
    (ha : a < T) (hlimit : Tendsto γ (𝓝[<] T) (𝓝 x))
    (hγ : ∀ t ∈ Ioo a T, HasDerivAt γ (velocity t) t)
    (hv : ∀ t ∈ Ioo a T, HasDerivAt velocity
      (geodesicAcceleration (riemannianChartMetric p) (riemannianChartInverse p)
        (γ t) (velocity t)) t) :
    ∃ γext velocityExt : ℝ → (Fin N → ℝ), ∃ vT : Fin N → ℝ, ∃ ε > (0 : ℝ),
      EqOn γ γext (Ioo a T) ∧ EqOn velocity velocityExt (Ioo a T) ∧
      γext T = x ∧ velocityExt T = vT ∧ Tendsto velocity (𝓝[<] T) (𝓝 vT) ∧
      ∀ t ∈ Ioo a (T + ε), HasDerivAt γext (velocityExt t) t ∧
        HasDerivAt velocityExt
          (geodesicAcceleration (riemannianChartMetric p) (riemannianChartInverse p)
            (γext t) (velocityExt t)) t := by
  apply coordinate_geodesic_extends_past_position_limit_local
    (riemannianChartMetric_contDiffAt p hx) (riemannianChartInverse_contDiffAt p hx)
    (riemannianChartMetric_symm p)
    (fun t ht => riemannianChartInverse_symm p (hchart t ht))
    (fun t ht => riemannianChartInverse_identity p (hchart t ht))
    (fun t ht i j => (riemannianChartMetric_contDiffAt p (hchart t ht) i j).differentiableAt
      (by simp)) ha
    (fun v hv => riemannianChartMetric_positive p hx hv) hlimit hγ hv

end BryantVerification.GlobalRadialChart
