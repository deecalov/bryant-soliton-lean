import BryantSymmetry.LocalConnectionHessian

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

omit [T2Space M] in
theorem local_chart_symm_smoothAt (α : M) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target) :
    ContMDiffAt 𝓘(ℝ, Model 3) (model 3) ∞ (extChartAt (model 3) α).symm y :=
  (contMDiffOn_extChartAt_symm (I := model 3) (n := ∞) α y hy).contMDiffAt
    ((isOpen_extChartAt_target (I := model 3) α).mem_nhds hy)

omit [T2Space M] in
theorem localVectorCoordinates_smoothAt (α : M) (σ : ∀ x : M, TangentSpace (model 3) x)
    (hσ : ContMDiff (model 3) (model 3).tangent ∞ (T% σ))
    {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) :
    ContDiffAt ℝ ∞ (localVectorCoordinates α σ) y := by
  have hx := (mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α _).mpr
    ((extChartAt (model 3) α).map_target hy)
  have hh := ((contMDiffAt_section_iff_chartE (model 3) α σ
    (chartLeviCivitaGoodSet_mem_baseSet hx)).mp (hσ _)).comp y (local_chart_symm_smoothAt α hy)
  exact contMDiffAt_iff_contDiffAt.mp hh

theorem localConnectionForm_apply_smoothAt (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (w : Model 3) {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) :
    ContDiffAt ℝ ∞ (fun z => localConnectionForm g α z w) y := by
  let e := trivializationAt (Model 3) (TangentSpace (model 3)) α
  let x := (extChartAt (model 3) α).symm y
  have hx := (mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α x).mpr
    ((extChartAt (model 3) α).map_target hy)
  have hb : x ∈ e.baseSet := chartLeviCivitaGoodSet_mem_baseSet hx
  have hc : CovariantDerivative.ContMDiffCovariantDerivative (LeviCivita g) ∞ := by
    simpa [LeviCivita] using leviCivitaConnectionOfMetric_contMDiffCovariantDerivative g
  have hv := (localCoordinateFrame_smoothAt α w hb).comp y (local_chart_symm_smoothAt α hy)
  have hmem : (⟨x, localCoordinateFrame α w x⟩ : TangentBundle (model 3) M) ∈
      (TotalSpace.proj : TangentBundle (model 3) M → M) ⁻¹' e.baseSet := hb
  have hA := ((LeviCivita g).contMDiffOn_connectionForm hc e).contMDiffAt
    ((e.open_baseSet.preimage (FiberBundle.continuous_proj (Model 3) (TangentSpace (model 3)))).mem_nhds hmem)
  have hh := hA.comp y hv
  exact contMDiffAt_iff_contDiffAt.mp hh

theorem localConnectionForm_smoothAt (g : SmoothRiemannianMetric (model 3) M) (α : M)
    {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) :
    ContDiffAt ℝ ∞ (localConnectionForm g α) y := by
  have hh : ContMDiffAt 𝓘(ℝ, Model 3) 𝓘(ℝ, Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3) ∞
      (localConnectionForm g α) y := by
    apply contMDiffAt_clm_of_pointwise
    intro w
    exact contMDiffAt_iff_contDiffAt.mpr (localConnectionForm_apply_smoothAt g α w hy)
  exact contMDiffAt_iff_contDiffAt.mp hh

end BryantVerification.VectorTransport
