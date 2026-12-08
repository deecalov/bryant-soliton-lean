import BryantSymmetry.CylinderTensorBlockNorm
import BryantSymmetry.CylinderTensorSliceRegularity
import BryantSymmetry.ShrinkingTensorHeat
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

open BryantVerification.CylinderHeat
open DifferentialGeometry.Tensor.RSTensor
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

private theorem damped_bound_from_eighth {k : ℕ} (F : ℝ → SphereCov k) {μ D : ℝ}
    (hμ : (k:ℝ) ≤ μ) (hD : 0 ≤ D)
    (hc : ContinuousOn (fun z : ℝ × S => normSq0S roundAngularMetric z.2 k (F z.1 z.2))
      (Ioo 0 1 ×ˢ univ))
    (hp : ∀ s ∈ Ioo (0:ℝ) 1, ∀ y v, HasDerivAt (fun r => F r y v)
      ((2*(1-s))⁻¹ * (roughLap0SField roundAngularMetric (F s) y v - μ*F s y v)) s)
    (hi : ∀ y, normSq0S roundAngularMetric y k (F (1/8) y) ≤ D)
    (t : ℝ) (ht : t ∈ Ico (1/2:ℝ) 1) (y : S) :
    normSq0S (scaleMetric (2*(1-t)) (by linarith [ht.2]) roundAngularMetric) y k (F t y) ≤ D := by
  let e : ℝ := 1/8
  let T := t-e
  let V := fun s => F (s+e)
  have hT : T < 1-e := by dsimp [T]; linarith [ht.2]
  have hpar (s : ℝ) (hs : s ∈ Icc 0 T) : s+e ∈ Ioo (0:ℝ) 1 := by
    dsimp [T,e] at *; constructor <;> linarith [hs.1,hs.2,ht.2]
  have hc' : ContinuousOn (fun z : ℝ × S => normSq0S roundAngularMetric z.2 k (V z.1 z.2))
      (Icc 0 T ×ˢ univ) :=
    hc.comp ((continuous_fst.add continuous_const).prodMk continuous_snd).continuousOn
      (fun z hz => ⟨hpar _ hz.1,trivial⟩)
  have hb := shrinking_damped_tensor_scaled_bound roundAngularMetric V (R := 1-e) (T := T) (μ := μ)
    (by norm_num [e]) hT hμ hD hc' (fun s hs _ z v => by
      have h := (hp (s+e) (hpar s hs) z v).comp s ((hasDerivAt_id s).add_const e)
      have hz : weightedRoughLaplacian0S roundAngularMetric (ContMDiffMap.const 0) (V s) z =
          roughLap0SField roundAngularMetric (V s) z := by
        change _ - tensor0SCurry k z _ (gradFun roundAngularMetric (fun _ : S => 0) z) = _
        rw [DifferentialGeometry.Geometry.Operator.gradFun_const,map_zero,sub_zero]
        rfl
      rw [hz]
      change HasDerivAt (fun r => F (r+e) z v) ((2*((1-e)-s))⁻¹ *
        (roughLap0SField roundAngularMetric (V s) z v - μ*V s z v)) s
      simpa only [Function.comp_def, id_eq, mul_one, show 1-e-s=1-(s+e) by ring] using h)
    (fun z => by simpa only [V,zero_add] using hi z)
  have h := hb T ⟨by dsimp [T,e]; linarith [ht.1], le_rfl⟩ y
  have h1 : 1-e-T=1-t := by dsimp [T]; ring
  have h2 : T+e=t := by dsimp [T]; ring
  have hh : (1:ℝ) ≤ (2*(1-e))^k := one_le_pow₀ (by norm_num [e])
  exact (by simpa only [V,h1,h2] using h : _ ≤ D/(2*(1-e))^k).trans (div_le_self hD hh)

/-- The late slice estimate with an explicit coefficient: one half of the
unit-sphere horizontal trace at any fixed pole. Only the geometric norm on the
single slice at time 1/8 is required. -/
theorem cylinderTensor_uniform_ricci_bound :
    ∃ K > (0:ℝ), ∀ (A : ℝ → CylinderTwoTensor), CylinderJointSmooth A →
      (∀ s, ∀ hs : s ∈ Ioo (0:ℝ) 1,
        HeightInvariant (A s) ∧ SymmetricSlice (A s) ∧ CylinderHeatAt A s hs.2) →
      ∀ {B : ℝ}, 0 ≤ B →
      (∀ x : Cyl, Real.sqrt (normSq0S (shrinkingCylinderMetric (1/8) (by norm_num)) x 2
        (A (1/8) x)) ≤ B) →
      ∀ p : S, ∀ t, ∀ ht : t ∈ Ico (1/2:ℝ) 1, ∀ x : Cyl,
        Real.sqrt (normSq0S (shrinkingCylinderMetric t ht.2) x 2
          (A t x - halfTrace (sphereRestriction (A t)) p • metricRicci (shrinkingCylinderMetric t ht.2) x)) ≤ K*B := by
  obtain ⟨N,hN,hosc⟩ := roundSphere_heat_oscillation_linear
  refine ⟨Real.sqrt (7+N^2), Real.sqrt_pos.mpr (by positivity), fun A hA hgeom {B} hB hinit => ?_⟩
  let tr := fun s => sphereTrace (sphereRestriction (A s))
  let W := fun s => mixedComponent (A s)
  let Q := fun s => sphereTraceFree (sphereRestriction (A s))
  let σ := fun s => axialComponent (A s)
  obtain ⟨hcσ,hctr,hcW,hcQ⟩ := cylinderComponent_regularity A hA
  obtain ⟨hie,hse,_⟩ := hgeom (1/8) (by constructor <;> norm_num)
  have h0 := cylinderTensor_initial_bounds (A (1/8)) hie hse hB hinit
  intro p t ht x
  have hσ := roundSphere_heat_axial_bound σ hcσ (fun s hs y => by
    obtain ⟨hi,_,hp⟩ := hgeom s hs
    simpa only [div_eq_inv_mul] using axialComponent_heat A s hs.2 hi hp y)
    (a := 1/8) (by norm_num) (by linarith [ht.1]) ht.2 (fun y => (h0 y).1) x.1
  have hw := damped_bound_from_eighth W (μ := 1) (by norm_num) (sq_nonneg B) hcW
    (fun s hs y v => by
      obtain ⟨hi,_,hp⟩ := hgeom s hs
      simpa only [one_mul] using mixedComponent_heat A s hs.2 hi hp y v)
    (fun y => (h0 y).2.1) t ht x.1
  have hq := damped_bound_from_eighth Q (μ := 4) (by norm_num) (show 0≤4*B^2 by positivity) hcQ
    (fun s hs y v => by
      obtain ⟨hi,hsym,hp⟩ := hgeom s hs
      have hv : v = vec2 (v 0) (v 1) := by funext i; fin_cases i <;> rfl
      rw [hv]
      exact traceFreeComponent_heat A s hs.2 hi hsym hp y _ _)
    (fun y => (h0 y).2.2.1) t ht x.1
  have ho := hosc tr hctr (fun s hs y => by
    obtain ⟨hi,hsym,hp⟩ := hgeom s hs
    simpa only [div_eq_inv_mul] using horizontalTrace_heat A s hs.2 hi hsym hp y)
    (show 0 ≤ 8*B^2 by positivity) (fun y => (h0 y).2.2.2) t ht p x.1
  have htr := sq_le_sq' (abs_le.mp ho).1 (abs_le.mp ho).2
  rw [mul_pow,mul_pow,Real.sq_sqrt (by positivity)] at htr
  have htpos : 0 < 1-t := sub_pos.mpr ht.2
  have htrace : 2*((halfTrace (sphereRestriction (A t)) x.1 -
      halfTrace (sphereRestriction (A t)) p)/(2*(1-t)))^2 ≤ N^2*B^2 := by
    change 2*(((1/2:ℝ)*tr t x.1-(1/2:ℝ)*tr t p)/(2*(1-t)))^2 ≤ _
    field_simp
    nlinarith [htr]
  have hsigma := sq_le_sq' (abs_le.mp hσ).1 (abs_le.mp hσ).2
  have hinside : t ∈ Ioo (0:ℝ) 1 := ⟨by linarith [ht.1],ht.2⟩
  obtain ⟨hi,hsym,_⟩ := hgeom t hinside
  apply Real.sqrt_le_iff.mpr
  refine ⟨by positivity,?_⟩
  rw [cylinderTensor_ricci_normSq t ht.2 _ hi hsym, mul_pow,Real.sq_sqrt (by positivity)]
  dsimp only [Q,W,σ] at hq hw hsigma
  linarith

/-- Form with the usual early parabolic norm bound. The coefficient depends
only on time and the error constant depends only on the round cylinder. -/
theorem cylinderTensor_early_to_late_ricci_bound :
    ∃ N > (0:ℝ), ∀ (A : ℝ → CylinderTwoTensor), CylinderJointSmooth A →
      (∀ s, ∀ hs : s ∈ Ioo (0:ℝ) 1,
        HeightInvariant (A s) ∧ SymmetricSlice (A s) ∧ CylinderHeatAt A s hs.2) →
      ∀ {B : ℝ}, 0 ≤ B →
      (∀ s, ∀ hs : s ∈ Ioo (0:ℝ) (1/2), ∀ x : Cyl,
        Real.sqrt (normSq0S (shrinkingCylinderMetric s (by linarith [hs.2])) x 2 (A s x)) ≤ B/(1-s)) →
      ∃ a : ℝ → ℝ, ∀ t, ∀ ht : t ∈ Ico (1/2:ℝ) 1, ∀ x : Cyl,
        Real.sqrt (normSq0S (shrinkingCylinderMetric t ht.2) x 2
          (A t x - a t • metricRicci (shrinkingCylinderMetric t ht.2) x)) ≤ N*B := by
  obtain ⟨K,hK,h⟩ := cylinderTensor_uniform_ricci_bound
  refine ⟨K*(8/7), by positivity, fun A hA hg {B} hB he => ?_⟩
  obtain ⟨p⟩ := (inferInstance : Nonempty S)
  refine ⟨fun t => halfTrace (sphereRestriction (A t)) p, fun t ht x => ?_⟩
  have hb := h A hA hg (B := B/(1-1/8)) (by positivity) (he (1/8) (by constructor <;> norm_num)) p t ht x
  convert hb using 1
  ring

end BryantVerification.CylinderTensor
