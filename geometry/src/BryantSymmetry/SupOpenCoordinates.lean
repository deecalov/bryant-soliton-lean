import BryantSymmetry.OpenRechartCompatibility
import BryantSymmetry.OpenModelCoordinates

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set
open scoped Manifold ContDiff
namespace BryantVerification.CGHCoordinates
open DifferentialGeometry DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter
set_option maxHeartbeats 600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) M]
  [IsManifold (𝓡 3) ∞ M]
attribute [local instance] cghSupCharted cghSup_isManifold

omit [IsManifold (𝓡 3) ∞ M] in
theorem cghSup_open_target (U : TopologicalSpace.Opens M) (α : U) (y : Model 3) :
    y ∈ (extChartAt (model 3) α).target ↔
      y ∈ (extChartAt (model 3) (α : M)).target ∧ (extChartAt (model 3) (α : M)).symm y ∈ U := by
  exact open_extChartAt_target (E := Model 3) U α y

omit [IsManifold (𝓡 3) ∞ M] in
theorem cghSup_open_symm_val (U : TopologicalSpace.Opens M) (α : U) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target) :
    ((extChartAt (model 3) α).symm y : M) = (extChartAt (model 3) (α : M)).symm y := by
  exact open_extChartAt_symm_val U α hy

theorem cghSup_open_trivFromE (U : TopologicalSpace.Opens M) (α x : U)
    (hx : (x : M) ∈ (extChartAt (model 3) (α : M)).source) (v : Model 3) :
    trivFromE (model 3) α x v = trivFromE (model 3) (α : M) (x : M) v := by
  exact open_trivFromE (E := Model 3) U α x hx v

end BryantVerification.CGHCoordinates
