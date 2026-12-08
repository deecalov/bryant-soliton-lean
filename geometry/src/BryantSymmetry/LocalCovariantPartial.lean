import BryantSymmetry.LocalConnectionCoordinates

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))

def localCovariantPartial (Γ : Model 3 → Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3)
    (u : Model 3 → Model 3) (w y : Model 3) : Model 3 :=
  fderiv ℝ u y w + Γ y w (u y)

def localCovariantField (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (w : Model 3) (σ : ∀ x : M, TangentSpace (model 3) x) (x : M) : TangentSpace (model 3) x :=
  LeviCivita g σ x (localCoordinateFrame α w x)

omit [T2Space M] in
theorem localCovariantField_coordinates (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (σ : ∀ x : M, TangentSpace (model 3) x)
    (hσ : ContMDiff (model 3) (model 3).tangent ∞ (T% σ)) (w : Model 3)
    {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) :
    localVectorCoordinates α (localCovariantField g α w σ) y =
      localCovariantPartial (localConnectionForm g α) (localVectorCoordinates α σ) w y := by
  let x := (extChartAt (model 3) α).symm y
  have hx : x ∈ chartLeviCivitaGoodSet (I := model 3) α :=
    (mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α x).mpr
      ((extChartAt (model 3) α).map_target hy)
  have hb := chartLeviCivitaGoodSet_mem_baseSet hx
  have he : extChartAt (model 3) α x = y := (extChartAt (model 3) α).right_inv hy
  have hh := local_leviCivita_coordinates g α σ hx
    ((hσ x).mdifferentiableAt (by simp)) (trivFromE (model 3) α x w)
  rw [trivToE_trivFromE (model 3) α hb, he] at hh
  exact hh

omit [T2Space M] in
theorem localCovariantField_coordinates_eventually (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (σ : ∀ x : M, TangentSpace (model 3) x)
    (hσ : ContMDiff (model 3) (model 3).tangent ∞ (T% σ)) (w : Model 3)
    {x : M} (hx : x ∈ (extChartAt (model 3) α).source) :
    localVectorCoordinates α (localCovariantField g α w σ) =ᶠ[𝓝 (extChartAt (model 3) α x)]
      localCovariantPartial (localConnectionForm g α) (localVectorCoordinates α σ) w := by
  filter_upwards [(isOpen_extChartAt_target (I := model 3) α).mem_nhds
    ((extChartAt (model 3) α).map_source hx)] with y hy
  exact localCovariantField_coordinates g α σ hσ w hy

theorem localCovariantField_smoothAt (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (σ : ∀ x : M, TangentSpace (model 3) x)
    (hσ : ContMDiff (model 3) (model 3).tangent ∞ (T% σ)) (w : Model 3) {x : M}
    (hx : x ∈ (trivializationAt (Model 3) (TangentSpace (model 3)) α).baseSet) :
    ContMDiffAt (model 3) (model 3).tangent ∞ (T% (localCovariantField g α w σ)) x := by
  have hc : CovariantDerivative.ContMDiffCovariantDerivative (LeviCivita g) ∞ := by
    simpa [LeviCivita] using leviCivitaConnectionOfMetric_contMDiffCovariantDerivative g
  exact (hc.contMDiffAt (m := ⊤) (hσ x) (by simp)).clm_bundle_apply
    (localCoordinateFrame_smoothAt α w hx)

end BryantVerification.VectorTransport
