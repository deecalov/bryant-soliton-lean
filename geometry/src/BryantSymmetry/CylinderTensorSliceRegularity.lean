import BryantSymmetry.CylinderTensorComponentEvolution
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

open DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.Tensor.Coordinates
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "J" => (Ioo (0:ℝ) 1)
private abbrev sphereTimeDomain : Set (ℝ × S) := J ×ˢ univ
private abbrev SphereSmooth (f : ℝ × S → ℝ) :=
  ContMDiffOn (𝓘(ℝ).prod (𝓡 2)) 𝓘(ℝ) ∞ f sphereTimeDomain

/-- Joint smoothness of the family as a map into the total tensor bundle. -/
def CylinderJointSmooth (A : ℝ → CylinderTwoTensor) : Prop :=
  ContMDiffOn (𝓘(ℝ).prod Ic) ((Ic).prod 𝓘(ℝ, Tensor0SModel 2 ℝ (E₂ × ℝ))) ∞
    (fun z : ℝ × Cyl => TotalSpace.mk' (Tensor0SModel 2 ℝ (E₂ × ℝ))
      (E := fun x : Cyl => Tensor0SSpace 2 Ic x) z.2 (A z.1 z.2)) (J ×ˢ univ)

private theorem central_eval_smooth (A : ℝ → CylinderTwoTensor) (ha : CylinderJointSmooth A)
    (V W : CylinderSection) :
    SphereSmooth (fun z => A z.1 (z.2,0) (vec2 (V (z.2,0)) (W (z.2,0)))) := by
  let b (z : ℝ × S) : Cyl := (z.2,0)
  have hb : ContMDiff (𝓘(ℝ).prod (𝓡 2)) Ic ∞ b := contMDiff_snd.prodMk contMDiff_const
  let f (z : ℝ × S) : ℝ × Cyl := (z.1,b z)
  have hf : ContMDiff (𝓘(ℝ).prod (𝓡 2)) (𝓘(ℝ).prod Ic) ∞ f := contMDiff_fst.prodMk hb
  have hm : MapsTo f sphereTimeDomain (J ×ˢ univ) := fun z hz => ⟨hz.1,trivial⟩
  let v (i : Fin 2) := if i=0 then V else W
  intro z hz
  have h := TensorMultilinear.contMDiffWithinAt_section_apply_base 2 b (hb z).contMDiffWithinAt
    (fun p => A p.1 (b p)) ((ha.comp hf.contMDiffOn hm) z hz)
    (fun i p => v i (b p)) (fun i => (((v i).contMDiff.comp hb) z).contMDiffWithinAt)
  apply h.congr_of_eventuallyEq (Filter.Eventually.of_forall fun p => ?_) ?_
  all_goals
    apply congrArg (fun vs => A _ _ vs)
    funext i
    fin_cases i <;> simp [v,vec2,b]

private abbrev Idx := Fin (Module.finrank ℝ E₂)
private def frame (p : S) (i : Idx) : SphereVector :=
  ⟨smoothOrthoFrame roundAngularMetric p i, smoothOrthoFrame_smooth roundAngularMetric p i⟩

private theorem frame_basis (p : S) {y : S} (hy : y ∈ smoothOrthoFrameNeighborhood (I := 𝓡 2) p) :
    ∃ b : Module.Basis Idx ℝ (TangentSpace (𝓡 2) y),
      (∀ i, b i = frame p i y) ∧
      (∀ i j, roundAngularMetric.inner y (b i) (b j) = if i=j then (1:ℝ) else 0) := by
  let b := (smoothOrtho_isLocal roundAngularMetric p).toBasisAt hy
  refine ⟨b, fun i => ?_, fun i j => ?_⟩
  · simp [b,frame,IsLocalFrameOn.toBasisAt_coe]
  · simpa only [b,IsLocalFrameOn.toBasisAt_coe] using smoothOrthoFrame_orthonormal roundAngularMetric p hy i j

private theorem norm_smooth_of_evals {k : ℕ} (T : ℝ → SphereCov k)
    (h : ∀ v : Fin k → SphereVector, SphereSmooth (fun z => T z.1 z.2 (fun i => v i z.2))) :
    SphereSmooth (fun z => normSq0S roundAngularMetric z.2 k (T z.1 z.2)) := by
  classical
  intro z hz
  let p := z.2
  let F (K : Fin k → Idx) (v : ℝ × S) := T v.1 v.2 (fun i => frame p (K i) v.2)
  have hl : ContMDiffAt (𝓘(ℝ).prod (𝓡 2)) 𝓘(ℝ) ∞ (fun v => ∑ K, (F K v)^2) z := by
    apply ContMDiffAt.sum
    intro K _
    exact ((h (fun i => frame p (K i)) z hz).contMDiffAt
      ((isOpen_Ioo.prod isOpen_univ).mem_nhds hz)).pow 2
  apply (hl.congr_of_eventuallyEq ?_).contMDiffWithinAt
  filter_upwards [continuousAt_snd (p := z) (smoothOrthoFrameNeighborhood_mem_nhds (I := 𝓡 2) p)] with v hv
  obtain ⟨b, hb, ho⟩ := frame_basis p hv
  rw [normSq0S_identity_eq_sum_sq _ _ _ b (metricInverseInBasis_identity_of_orthonormal _ b ho)]
  simp only [F, component0S_apply, hb]

private theorem trace_smooth (A : ℝ → CylinderTwoTensor) (ha : CylinderJointSmooth A) :
    SphereSmooth (fun z => sphereTrace (sphereRestriction (A z.1)) z.2) := by
  intro z hz
  let p := z.2
  let F (i : Idx) := horizontalLift (frame p i)
  have hl : ContMDiffAt (𝓘(ℝ).prod (𝓡 2)) 𝓘(ℝ) ∞
      (fun v : ℝ × S => ∑ i, A v.1 (v.2,0) (vec2 (F i (v.2,0)) (F i (v.2,0)))) z := by
    apply ContMDiffAt.sum
    exact fun i _ => ((central_eval_smooth A ha (F i) (F i)) z hz).contMDiffAt
      ((isOpen_Ioo.prod isOpen_univ).mem_nhds hz)
  apply (hl.congr_of_eventuallyEq ?_).contMDiffWithinAt
  filter_upwards [continuousAt_snd (p := z) (smoothOrthoFrameNeighborhood_mem_nhds (I := 𝓡 2) p)] with v hv
  obtain ⟨b, hb, ho⟩ := frame_basis p hv
  change metricTracePair0SAt roundAngularMetric _ = _
  rw [sphereTrace_sum _ _ b ho]
  apply Finset.sum_congr rfl
  intro i _
  rw [sphereRestriction_apply, hb]
  apply congrArg (fun vs => A v.1 (v.2,0) vs)
  funext k
  fin_cases k <;> rfl

/-- The smooth scalar fields and continuous tensor norms needed by the four
heat estimates follow from joint smoothness of the original tensor. -/
theorem cylinderComponent_regularity (A : ℝ → CylinderTwoTensor) (ha : CylinderJointSmooth A) :
    SphereSmooth (fun z => axialComponent (A z.1) z.2) ∧
    SphereSmooth (fun z => sphereTrace (sphereRestriction (A z.1)) z.2) ∧
    ContinuousOn (fun z : ℝ × S => normSq0S roundAngularMetric z.2 1 (mixedComponent (A z.1) z.2)) sphereTimeDomain ∧
    ContinuousOn (fun z : ℝ × S => normSq0S roundAngularMetric z.2 2
      (sphereTraceFree (sphereRestriction (A z.1)) z.2)) sphereTimeDomain := by
  have htr := trace_smooth A ha
  refine ⟨?_,htr,?_,?_⟩
  · simpa only [axialComponent_apply] using central_eval_smooth A ha axisSection axisSection
  · apply (norm_smooth_of_evals (fun s => mixedComponent (A s)) ?_).continuousOn
    intro v
    simpa only [mixedComponent_apply,horizontalLift_apply] using
      central_eval_smooth A ha axisSection (horizontalLift (v 0))
  · apply (norm_smooth_of_evals (fun s => sphereTraceFree (sphereRestriction (A s))) ?_).continuousOn
    intro v
    have he (z : ℝ × S) : (fun i => v i z.2) = vec2 (v 0 z.2) (v 1 z.2) := by
      funext i; fin_cases i <;> rfl
    have hor (z : ℝ × S) : sphereRestriction (A z.1) z.2 (vec2 (v 0 z.2) (v 1 z.2)) =
        A z.1 (z.2,0) (vec2 (horizontalLift (v 0) (z.2,0)) (horizontalLift (v 1) (z.2,0))) := by
      rw [sphereRestriction_apply]
      apply congrArg (fun vs => A z.1 (z.2,0) vs)
      funext i; fin_cases i <;> rfl
    simp_rw [he, sphereTraceFree_apply, hor]
    apply (central_eval_smooth A ha _ _).sub
    apply (contMDiffOn_const.mul htr).mul
    have hg := TensorMultilinear.contMDiff_section_apply (fun y => metricTensorField roundAngularMetric y)
      (metricTensorField roundAngularMetric).contMDiff (fun i y => v i y) (fun i => (v i).contMDiff)
    have hpair (y : S) : (fun i => v i y) = vec2 (v 0 y) (v 1 y) := by funext i; fin_cases i <;> rfl
    change ContMDiff (𝓡 2) 𝓘(ℝ) ∞ (fun y : S => metricTensorField roundAngularMetric y (fun i => v i y)) at hg
    simp_rw [hpair,metricTensorField_apply] at hg
    exact (hg.comp contMDiff_snd).contMDiffOn

end BryantVerification.CylinderTensor
