import BryantSymmetry.CylinderTensorSliceRegularity
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff BigOperators Topology
namespace BryantVerification.CylinderTensor
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.Angular BryantVerification.CylinderVector BryantVerification.Killing
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 2400000
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩
local notation "S" => SpatialNeckSphere
local notation "Cyl" => SpatialNeckCylinder
local notation "Ic" => SpatialNeckCylinderModel
local notation "E₂" => EuclideanSpace ℝ (Fin 2)


private abbrev TimeSpace := ℝ × Cyl
private abbrev SpaceTimeModel := 𝓘(ℝ).prod Ic
private abbrev FiberModel := Tensor0SModel 2 ℝ (E₂ × ℝ)
private abbrev TotalModel := (Ic).prod 𝓘(ℝ, FiberModel)
abbrev CylinderRawTensorSection := (p : TimeSpace) → Tensor0SSpace 2 Ic p.2
def cylinderTensorGraph (A : CylinderRawTensorSection) (p : TimeSpace) :=
  TotalSpace.mk' FiberModel (E := fun x : Cyl => Tensor0SSpace 2 Ic x) p.2 (A p)

/-- Glue smooth local limits of one and the same tensor subsequence. The
input sections and the convergence are needed only in a neighborhood of each
interior spacetime point. Uniqueness of fiber limits enforces the overlap law. -/
theorem cylinderTensor_glue_local_limits
    (P : ℕ → (p : ℝ × Cyl) → Tensor0SSpace 2 Ic p.2)
    (hloc : ∀ p : ℝ × Cyl, p.1 ∈ Ioo (0:ℝ) 1 →
      ∃ a : CylinderRawTensorSection, ContMDiffAt SpaceTimeModel TotalModel ∞ (cylinderTensorGraph a) p ∧
        ∀ᶠ q in 𝓝 p, Tendsto (fun n => P n q) atTop (𝓝 (a q))) :
    ∃ A : ℝ → CylinderTwoTensor, CylinderJointSmooth A ∧
      (∀ p : ℝ × Cyl, p.1 ∈ Ioo (0:ℝ) 1 → Tendsto (fun n => P n p) atTop (𝓝 (A p.1 p.2))) ∧
      ∀ p : ℝ × Cyl, p.1 ∈ Ioo (0:ℝ) 1 → ∀ a : CylinderRawTensorSection,
        (∀ᶠ q in 𝓝 p, Tendsto (fun n => P n q) atTop (𝓝 (a q))) →
        ∀ᶠ q in 𝓝 p, A q.1 q.2 = a q := by
  classical
  let J := Ioo (0:ℝ) 1
  have ht (p : TimeSpace) (hp : p.1 ∈ J) :
      ∃ v, Tendsto (fun n => P n p) atTop (𝓝 v) := by
    obtain ⟨a,_,hc⟩ := hloc p hp
    exact ⟨a p,hc.self_of_nhds⟩
  let b : CylinderRawTensorSection := fun p => if h : p.1 ∈ J then (ht p h).choose else 0
  have hb (p : TimeSpace) (hp : p.1 ∈ J) : Tendsto (fun n => P n p) atTop (𝓝 (b p)) := by
    simpa only [b,dif_pos hp] using (ht p hp).choose_spec
  have he (p : TimeSpace) (hp : p.1 ∈ J) (a : CylinderRawTensorSection)
      (ha : ∀ᶠ q in 𝓝 p, Tendsto (fun n => P n q) atTop (𝓝 (a q))) :
      ∀ᶠ q in 𝓝 p, b q = a q := by
    have hU : {q : TimeSpace | q.1 ∈ J} ∈ 𝓝 p :=
      (isOpen_Ioo.preimage continuous_fst).mem_nhds hp
    filter_upwards [hU,ha] with q hq hc
    exact tendsto_nhds_unique (hb q hq) hc
  have hgraph (p : TimeSpace) (hp : p.1 ∈ J) :
      ContMDiffAt SpaceTimeModel TotalModel ∞ (cylinderTensorGraph b) p := by
    obtain ⟨a,ha,hc⟩ := hloc p hp
    apply ha.congr_of_eventuallyEq
    filter_upwards [he p hp a hc] with q hq
    simp only [cylinderTensorGraph,hq]
  have hs (t : ℝ) (ht : t ∈ J) : ContMDiff Ic TotalModel ∞
      (fun x : Cyl => cylinderTensorGraph b (t,x)) := by
    intro x
    exact (hgraph (t,x) ht).comp x (contMDiffAt_const.prodMk contMDiffAt_id)
  let A (t : ℝ) : CylinderTwoTensor := if ht : t ∈ J then
    ⟨fun x => b (t,x), hs t ht⟩ else 0
  have hAb (q : TimeSpace) (hq : q.1 ∈ J) : A q.1 q.2 = b q := by
    simp only [A,dif_pos hq]; rfl
  refine ⟨A,?_,fun p hp => (hAb p hp) ▸ hb p hp,?_⟩
  · intro p hp
    have hU : {q : TimeSpace | q.1 ∈ J} ∈ 𝓝 p :=
      (isOpen_Ioo.preimage continuous_fst).mem_nhds hp.1
    apply ContMDiffAt.contMDiffWithinAt
    apply (hgraph p hp.1).congr_of_eventuallyEq
    filter_upwards [hU] with q hq
    simp only [cylinderTensorGraph,hAb q hq]
  · intro p hp a ha
    have hU : {q : TimeSpace | q.1 ∈ J} ∈ 𝓝 p :=
      (isOpen_Ioo.preimage continuous_fst).mem_nhds hp
    filter_upwards [hU,he p hp a ha] with q hq hqa using (hAb q hq).trans hqa

end BryantVerification.CylinderTensor
