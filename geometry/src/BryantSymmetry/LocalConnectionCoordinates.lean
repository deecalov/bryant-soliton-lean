import BryantSymmetry.EternalVectorPDE
import DifferentialGeometry.Geometry.Connection.ConnectionForm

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

def localVectorCoordinates (α : M) (σ : ∀ x : M, TangentSpace (model 3) x) : Model 3 → Model 3 :=
  chartESectionRepr (I := model 3) α σ ∘ (extChartAt (model 3) α).symm

def localConnectionForm (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (y : Model 3) : Model 3 →L[ℝ] Model 3 →L[ℝ] Model 3 :=
  ((LeviCivita g).connectionForm (trivializationAt (Model 3) (TangentSpace (model 3)) α)
    ((extChartAt (model 3) α).symm y)).comp
      (trivFromE (model 3) α ((extChartAt (model 3) α).symm y))

omit [T2Space M] in
theorem localVectorCoordinates_at (α : M) (σ : ∀ x : M, TangentSpace (model 3) x)
    {x : M} (hx : x ∈ (extChartAt (model 3) α).source) :
    localVectorCoordinates α σ (extChartAt (model 3) α x) = trivToE (model 3) α x (σ x) := by
  unfold localVectorCoordinates
  rw [Function.comp_apply, (extChartAt (model 3) α).left_inv hx]
  rfl

omit [T2Space M] in
theorem local_leviCivita_coordinates (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (σ : ∀ x : M, TangentSpace (model 3) x) {x : M}
    (hx : x ∈ chartLeviCivitaGoodSet (I := model 3) α)
    (hσ : MDifferentiableAt (model 3) (model 3).tangent (T% σ) x)
    (v : TangentSpace (model 3) x) :
    trivToE (model 3) α x (LeviCivita g σ x v) =
      fderiv ℝ (localVectorCoordinates α σ) (extChartAt (model 3) α x) (trivToE (model 3) α x v) +
        localConnectionForm g α (extChartAt (model 3) α x) (trivToE (model 3) α x v)
          (localVectorCoordinates α σ (extChartAt (model 3) α x)) := by
  have hb := chartLeviCivitaGoodSet_mem_baseSet hx
  have hs := chartLeviCivitaGoodSet_mem_extChartAt_source hx
  have hi := chartLeviCivitaGoodSet_extChartAt_mem_interior hx
  have hh := (LeviCivita g).covariant_derivative_coord
    (trivializationAt (Model 3) (TangentSpace (model 3)) α) hb hσ v
  change trivToE (model 3) α x (LeviCivita g σ x v) =
    mvfderiv (model 3) (chartESectionRepr (I := model 3) α σ) x v +
      (LeviCivita g).connectionForm
        (trivializationAt (Model 3) (TangentSpace (model 3)) α) x v
          (trivToE (model 3) α x (σ x)) at hh
  rw [show mvfderiv (model 3) (chartESectionRepr (I := model 3) α σ) x v =
      fderiv ℝ (localVectorCoordinates α σ) (extChartAt (model 3) α x) (trivToE (model 3) α x v) from
    mfderiv_section_eq_chartE_fderiv (model 3) α σ
      (chartLeviCivitaGoodSet_mem_chartAt_source hx) hb hi hσ v] at hh
  rw [localVectorCoordinates_at α σ hs]
  dsimp only [localConnectionForm]
  rw [ContinuousLinearMap.comp_apply, (extChartAt (model 3) α).left_inv hs,
    trivFromE_trivToE (model 3) α hb]
  exact hh

def localCoordinateFrame (α : M) (w : Model 3) (x : M) : TangentSpace (model 3) x :=
  trivFromE (model 3) α x w

omit [T2Space M] in
theorem localCoordinateFrame_smoothAt (α : M) (w : Model 3) {x : M}
    (hx : x ∈ (trivializationAt (Model 3) (TangentSpace (model 3)) α).baseSet) :
    ContMDiffAt (model 3) (model 3).tangent ∞ (T% (localCoordinateFrame α w)) x := by
  let e := trivializationAt (Model 3) (TangentSpace (model 3)) α
  change ContMDiffAt (model 3) (model 3).tangent ∞
    (fun y : M => (⟨y, e.symmL ℝ y w⟩ : TangentBundle (model 3) M)) x
  rw [e.contMDiffAt_section_iff hx]
  apply (contMDiffAt_const (c := w)).congr_of_eventuallyEq
  filter_upwards [e.open_baseSet.mem_nhds hx] with y hy
  rw [← e.continuousLinearMapAt_apply_of_mem ℝ hy]
  exact e.continuousLinearMapAt_symmL hy w

omit [T2Space M] in
theorem localCoordinateFrame_coordinates (α : M) (w : Model 3) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target) :
    localVectorCoordinates α (localCoordinateFrame α w) y = w := by
  have hx := (mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α _).mpr
    ((extChartAt (model 3) α).map_target hy)
  exact trivToE_trivFromE (model 3) α (chartLeviCivitaGoodSet_mem_baseSet hx) w

omit [T2Space M] in
theorem localCoordinateFrame_coordinates_eventually (α : M) (w : Model 3) {x : M}
    (hx : x ∈ (extChartAt (model 3) α).source) :
    localVectorCoordinates α (localCoordinateFrame α w) =ᶠ[𝓝 (extChartAt (model 3) α x)]
      (fun _ => w) := by
  filter_upwards [(isOpen_extChartAt_target (I := model 3) α).mem_nhds
    ((extChartAt (model 3) α).map_source hx)] with y hy
  exact localCoordinateFrame_coordinates α w hy

omit [T2Space M] in
theorem localCoordinateFrame_covariant (g : SmoothRiemannianMetric (model 3) M) (α : M)
    {x : M} (hx : x ∈ chartLeviCivitaGoodSet (I := model 3) α) (v w : Model 3) :
    trivToE (model 3) α x
      (LeviCivita g (localCoordinateFrame α w) x (trivFromE (model 3) α x v)) =
        localConnectionForm g α (extChartAt (model 3) α x) v w := by
  have hb := chartLeviCivitaGoodSet_mem_baseSet hx
  have hs := chartLeviCivitaGoodSet_mem_extChartAt_source hx
  have hh := local_leviCivita_coordinates g α (localCoordinateFrame α w) hx
    ((localCoordinateFrame_smoothAt α w hb).mdifferentiableAt (by simp))
    (trivFromE (model 3) α x v)
  rw [(localCoordinateFrame_coordinates_eventually α w hs).fderiv_eq] at hh
  simp only [fderiv_fun_const, Pi.zero_apply, zero_apply, zero_add] at hh
  rw [trivToE_trivFromE (model 3) α hb, localCoordinateFrame_coordinates α w
      ((extChartAt (model 3) α).map_source hs)] at hh
  exact hh

end BryantVerification.VectorTransport
