import BryantSymmetry.LocalConnectionTrace

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
open BryantVerification.Killing BryantVerification.EternalFlow
set_option maxHeartbeats 2400000
set_option synthInstance.maxHeartbeats 200000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))

def localRicciEndomorphism (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (y : Model 3) : Model 3 →L[ℝ] Model 3 :=
  let x := (extChartAt (model 3) α).symm y
  (trivToE (model 3) α x).comp ((ricciSharp g x).comp (trivFromE (model 3) α x))

def localHeatOperator (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (u : Model 3 → Model 3) (y : Model 3) : Model 3 :=
  localConnectionLaplacian (localConnectionForm g α) (localMetricFrameCoordinates g α) u y +
    localRicciEndomorphism g α y (u y)

theorem local_heatVector_coordinates (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (σ : SmoothVectorField M) {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) :
    localVectorCoordinates α (heatVector g σ) y =
      localHeatOperator g α (localVectorCoordinates α σ) y := by
  let x := (extChartAt (model 3) α).symm y
  have hx := (mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α x).mpr
    ((extChartAt (model 3) α).map_target hy)
  have hb := chartLeviCivitaGoodSet_mem_baseSet hx
  have he : extChartAt (model 3) α x = y := (extChartAt (model 3) α).right_inv hy
  have hL := local_roughLaplacian_coordinates g α σ σ.contMDiff hx
  rw [he] at hL
  have hR : trivToE (model 3) α x (ricciSharp g x (σ x)) =
      localRicciEndomorphism g α y (localVectorCoordinates α σ y) := by
    change trivToE (model 3) α x (ricciSharp g x (σ x)) =
      trivToE (model 3) α x (ricciSharp g x (trivFromE (model 3) α x (trivToE (model 3) α x (σ x))))
    rw [trivFromE_trivToE (model 3) α hb]
  change trivToE (model 3) α x (rawBundleConnLap g (LeviCivita g) σ x + ricciSharp g x (σ x)) =
    localConnectionLaplacian (localConnectionForm g α) (localMetricFrameCoordinates g α)
      (localVectorCoordinates α σ) y + localRicciEndomorphism g α y (localVectorCoordinates α σ y)
  rw [map_add]
  exact congrArg₂ (fun a b : Model 3 => a+b) hL hR

theorem normalizedSoliton_local_coordinate_PDE
    {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯}
    (flow : EternalRicciFlow g f) (hs : gradientRicciSoliton g f 0)
    (V : SmoothVectorField M) (r : ℝ) (hr : 0 < r) (d : ℝ) (α : M)
    (t : ℝ) {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) :
    HasDerivAt (fun s => localVectorCoordinates α (normalizedSolitonVector flow r d V s) y)
      (localHeatOperator (normalizedSolitonMetric flow r hr t) α
          (localVectorCoordinates α (normalizedSolitonVector flow r d V t)) y -
        localVectorCoordinates α (normalizedSolitonSource flow r d V t) y) t := by
  let x := (extChartAt (model 3) α).symm y
  have hd := (hasDerivAt_const t (trivToE (model 3) α x)).clm_apply
    (normalizedSolitonVector_hasDerivAt_all_time flow hs V hr d x t)
  simp only [zero_apply, zero_add, map_sub] at hd
  have hh := local_heatVector_coordinates (normalizedSolitonMetric flow r hr t) α
    (normalizedSolitonVector flow r d V t) hy
  change trivToE (model 3) α x
      (heatVector (normalizedSolitonMetric flow r hr t) (normalizedSolitonVector flow r d V t) x) = _ at hh
  rw [hh] at hd
  exact hd

end BryantVerification.VectorTransport
