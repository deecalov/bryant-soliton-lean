import BryantSymmetry.OpenModelCoordinates
import BryantSymmetry.BasisMetricMatrix

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set
open scoped Manifold ContDiff
namespace BryantVerification.CGHCoordinates
open DifferentialGeometry DifferentialGeometry.Geometry.Connection DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Integral.Measure BryantVerification.UpstreamAdapter
set_option maxHeartbeats 400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M] [IsManifold (model 3) ∞ M]

theorem open_gram_eq_at (U : TopologicalSpace.Opens M)
    (g : SmoothRiemannianMetric (model 3) U) (h : SmoothRiemannianMetric (model 3) M)
    (α : U) {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target)
    (hi : ∀ v w : Model 3,
      g.inner ((extChartAt (model 3) α).symm y) v w =
        h.inner ((extChartAt (model 3) (α : M)).symm y) v w)
    (i j : Fin (Module.finrank ℝ (Model 3))) :
    chartGramOnE g α i j y = chartGramOnE h (α : M) i j y := by
  have he := open_extChartAt_symm_val U α hy
  have hs := (extChartAt (model 3) (α : M)).map_target ((open_extChartAt_target U α y).mp hy).1
  change g.inner _ (trivFromE (model 3) α _ (chartModelBasis (Model 3) i))
    (trivFromE (model 3) α _ (chartModelBasis (Model 3) j)) = _
  rw [hi,open_trivFromE U α _ (by rwa [he]),open_trivFromE U α _ (by rwa [he])]
  rw [he]
  rfl

end BryantVerification.CGHCoordinates
