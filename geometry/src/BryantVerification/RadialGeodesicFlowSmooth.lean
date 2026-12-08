import BryantVerification.RadialGeodesicFlowLocalSmooth
import BryantVerification.RadialManifoldFlowSmooth

/-! # Global smooth dependence of the actual complete Riemannian geodesics

Both the complete family and its smoothness are conclusions of ordinary
metric completeness and a smooth Riemannian bundle.
-/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} [Nonempty (Fin N)] {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Fin N → ℝ) M] [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin N → ℝ) M]

theorem completeGeodesicFlow_contMDiff :
    ContMDiff ((𝓘(ℝ, Fin N → ℝ).prod 𝓘(ℝ, Fin N → ℝ)).prod 𝓘(ℝ, ℝ))
      (𝓘(ℝ, Fin N → ℝ).prod 𝓘(ℝ, Fin N → ℝ)) ∞
      (fun z : TangentBundle 𝓘(ℝ, Fin N → ℝ) M × ℝ => completeGeodesicFlow z.1 z.2) :=
  manifold_flow_contMDiff completeGeodesicFlow_zero completeGeodesicFlow_add
    completeGeodesicFlow_continuous_time completeGeodesicFlow_smooth_near_zero

theorem completeGeodesicFamily_contMDiff :
    ContMDiff ((𝓘(ℝ, Fin N → ℝ).prod 𝓘(ℝ, Fin N → ℝ)).prod 𝓘(ℝ, ℝ))
      𝓘(ℝ, Fin N → ℝ) ∞ (completeGeodesicFamily (N := N) (M := M)) := by
  exact (contMDiff_proj (TangentSpace 𝓘(ℝ, Fin N → ℝ))).comp completeGeodesicFlow_contMDiff

end BryantVerification.GlobalRadialChart
