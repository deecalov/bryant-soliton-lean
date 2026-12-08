import BryantSymmetry.LocalConnectionRegularity
import BryantSymmetry.FlowVectorRegularity

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set
open scoped Manifold ContDiff Topology
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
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

omit [T2Space M] in
theorem vectorFamily_coordinates_contDiffAt (U : ℝ → SmoothVectorField M)
    (hU : ContMDiff (𝓘(ℝ).prod (model 3)) (model 3).tangent ∞
      (fun p : ℝ × M => (TotalSpace.mk' (Model 3) p.2 (U p.1 p.2) : TangentBundle (model 3) M)))
    (α : M) (p : ℝ × Model 3) (hy : p.2 ∈ (extChartAt (model 3) α).target) :
    ContDiffAt ℝ ∞ (fun q : ℝ × Model 3 => localVectorCoordinates α (U q.1) q.2) p := by
  let e := trivializationAt (Model 3) (TangentSpace (model 3)) α
  have hχ : ContMDiffAt 𝓘(ℝ,ℝ × Model 3) (𝓘(ℝ).prod (model 3)) ∞
      (fun q : ℝ × Model 3 => (q.1,(extChartAt (model 3) α).symm q.2)) p :=
    (contDiff_fst.contDiffAt.contMDiffAt).prodMk
      ((local_chart_symm_smoothAt α hy).comp p contDiff_snd.contDiffAt.contMDiffAt)
  have hf := (hU _).comp p hχ
  have hx := (mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α _).mpr
    ((extChartAt (model 3) α).map_target hy)
  have hs : (TotalSpace.mk' (Model 3) ((extChartAt (model 3) α).symm p.2)
      (U p.1 ((extChartAt (model 3) α).symm p.2)) : TangentBundle (model 3) M) ∈ e.source :=
    chartLeviCivitaGoodSet_mem_baseSet hx
  have hh := (e.contMDiffAt_iff (IM := 𝓘(ℝ,ℝ × Model 3)) (IB := model 3)
    (f := fun q : ℝ × Model 3 => (TotalSpace.mk' (Model 3)
      ((extChartAt (model 3) α).symm q.2)
      (U q.1 ((extChartAt (model 3) α).symm q.2)) : TangentBundle (model 3) M))
    (x₀ := p) hs).mp hf
  have hreal := contMDiffAt_iff_contDiffAt.mp hh.2
  have he : (fun q : ℝ × Model 3 => localVectorCoordinates α (U q.1) q.2) =ᶠ[𝓝 p]
      (fun q => (e (TotalSpace.mk' (Model 3) ((extChartAt (model 3) α).symm q.2)
        (U q.1 ((extChartAt (model 3) α).symm q.2)))).2) := by
    filter_upwards [((isOpen_extChartAt_target (I := model 3) α).preimage continuous_snd).mem_nhds hy] with q hq
    exact chartE_section_repr_eq_trivialization_snd α (U q.1)
      (chartLeviCivitaGoodSet_mem_baseSet
        ((mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α _).mpr
          ((extChartAt (model 3) α).map_target hq)))
  exact hreal.congr_of_eventuallyEq he

theorem normalizedVector_coordinates_contDiffAt
    {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯}
    (flow : EternalRicciFlow g f) (V : SmoothVectorField M) (r d : ℝ) (α : M)
    (p : ℝ × Model 3) (hy : p.2 ∈ (extChartAt (model 3) α).target) :
    ContDiffAt ℝ ∞ (fun q : ℝ × Model 3 =>
      localVectorCoordinates α (normalizedSolitonVector flow r d V q.1) q.2) p :=
  vectorFamily_coordinates_contDiffAt _ (normalizedSolitonVector_family_smooth flow V r d) α p hy

end BryantVerification.VectorTransport
