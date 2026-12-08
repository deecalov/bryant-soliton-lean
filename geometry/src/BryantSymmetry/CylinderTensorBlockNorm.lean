import BryantSymmetry.CylinderTensorComponentEvolution
import BryantSymmetry.CylinderTraceSliceBound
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

/-- Hilbert--Schmidt norm on the shrinking product after subtracting any Ricci
multiple. The two mixed blocks agree by symmetry. -/
theorem cylinderTensor_ricci_normSq (t : ℝ) (ht : t < 1) (A : CylinderTwoTensor)
    (hi : HeightInvariant A) (hs : SymmetricSlice A) (a : ℝ) (x : Cyl) :
    let c := 2*(1-t)
    let g := scaleMetric c (by dsimp [c]; linarith) roundAngularMetric
    let Q := sphereTraceFree (sphereRestriction A)
    let u := halfTrace (sphereRestriction A)
    normSq0S (shrinkingCylinderMetric t ht) x 2
      (A x - a • metricRicci (shrinkingCylinderMetric t ht) x) =
      normSq0S g x.1 2 (Q x.1) + 2*normSq0S g x.1 1 (mixedComponent A x.1) +
        (axialComponent A x.1)^2 + 2*((u x.1-a)/c)^2 := by
  classical
  intro c g Q u
  have hc : 0<c := by dsimp [c]; linarith
  obtain ⟨b,hb⟩ := exists_orthonormal_basis g x.1
  let B := productBasis (x := x) b
  let D := A x - a • horizontalMetric x
  let q i j := Q x.1 (vec2 (b i) (b j))
  let w i := mixedComponent A x.1 (fun _ => b i)
  let d := (u x.1-a)/c
  have hd (i j) : roundAngularMetric.inner x.1 (b i) (b j) = c⁻¹ * (if i=j then 1 else 0) := by
    have h := hb i j
    change c * roundAngularMetric.inner x.1 (b i) (b j) = _ at h
    rw [← h, ← mul_assoc, inv_mul_cancel₀ hc.ne', one_mul]
  have hhh (i j) : D (vec2 (b i,0) (b j,0)) = q i j + (if i=j then d else 0) := by
    change A x _ - a*horizontalMetric x _ = _
    rw [cylinderTensor_reconstruction A hi hs, horizontalMetric_apply, hd]
    by_cases h : i=j <;> simp [h, q, Q, d, u, div_eq_mul_inv]; ring
  have hvh (i) : D (vec2 (0,1) (b i,0)) = w i := by
    change A x _ - a*horizontalMetric x _ = _
    rw [horizontalMetric_apply, hi x.1 x.2]
    simp [w,mixedComponent_apply]
    rfl
  have hhv (i) : D (vec2 (b i,0) (0,1)) = w i := by
    change A x _ - a*horizontalMetric x _ = _
    rw [hs x, horizontalMetric_apply, hi x.1 x.2]
    simp [w,mixedComponent_apply]
    rfl
  have hvv : D (vec2 (0,1) (0,1)) = axialComponent A x.1 := by
    change A x _ - a*horizontalMetric x _ = _
    rw [horizontalMetric_apply, hi x.1 x.2]
    simp [axialComponent_apply]
    rfl
  have hq : normSq0S g x.1 2 (Q x.1) = ∑ i, ∑ j, (q i j)^2 := by
    rw [normSq0S_two_eq_coord g x.1 b _ (metricInverseInBasis_identity_of_orthonormal _ b hb)]
    change (∑ i, ∑ j, ∑ k, ∑ l, identityInvMetric i k * identityInvMetric j l *
      q i j * q k l) = _
    simp [identityInvMetric, diagonalInvMetric, ite_mul, sq]
  have hw : normSq0S g x.1 1 (mixedComponent A x.1) = ∑ i, (w i)^2 := by
    rw [normSq0S_identity_eq_sum_sq g x.1 1 b (metricInverseInBasis_identity_of_orthonormal _ b hb),
      sum_fin_one_fun]
    rfl
  have hz : ∑ i, q i i = 0 := by
    change ∑ i, Q x.1 (vec2 (b i) (b i)) = 0
    rw [← sphereTrace_sum g x.1 b hb, metricTracePair0SAt_scaleMetric]
    change c⁻¹ * sphereTrace Q x.1 = 0
    rw [traceFree_has_zero_trace, mul_zero]
  have he (i j) : (q i j + (if i=j then d else 0))^2 =
      (q i j)^2 + (if j=i then 2*d*q i j+d^2 else 0) := by
    by_cases h : i=j
    · subst j; simp only [if_true]; ring
    · simp [h,Ne.symm h]
  have hsum : (∑ i, ∑ j, (q i j + (if i=j then d else 0))^2) =
      (∑ i, ∑ j, (q i j)^2) + 2*d^2 := by
    simp only [he, Finset.sum_add_distrib, Finset.sum_ite_eq', Finset.mem_univ, if_true]
    rw [← Finset.mul_sum, hz]
    simp [TangentSpace]
  rw [shrinking_metricRicci_eq_horizontal, hq, hw]
  change normSq0S (cylinderMetric g) x 2 D = _
  rw [normSq0S_two_eq_coord (cylinderMetric g) x B _
    (metricInverseInBasis_identity_of_orthonormal _ B (productBasis_orthonormal g x b hb))]
  change (∑ i, ∑ j, ∑ k, ∑ l, identityInvMetric i k * identityInvMetric j l *
    D (vec2 (B i) (B j)) * D (vec2 (B k) (B l))) = _
  trans ∑ i, ∑ j, (D (vec2 (B i) (B j)))^2
  · simp [identityInvMetric, diagonalInvMetric, ite_mul, sq]
  simp only [Fintype.sum_sum_type, Fintype.sum_unique, B, productBasis_inl, productBasis_inr,
    hhh, hvh, hhv, hvv, Finset.sum_add_distrib, hsum]
  dsimp only [d]
  ring

/-- On the initial slice a single geometric norm bound controls all four
projections. The constants below use the fixed unit sphere metric. -/
theorem cylinderTensor_initial_bounds (A : CylinderTwoTensor) (hi : HeightInvariant A)
    (hs : SymmetricSlice A) {B : ℝ} (hB : 0 ≤ B)
    (h : ∀ x : Cyl, Real.sqrt (normSq0S (shrinkingCylinderMetric (1/8) (by norm_num)) x 2 (A x)) ≤ B)
    (y : S) :
    |axialComponent A y| ≤ B ∧ normSq0S roundAngularMetric y 1 (mixedComponent A y) ≤ B^2 ∧
    normSq0S roundAngularMetric y 2 (sphereTraceFree (sphereRestriction A) y) ≤ 4*B^2 ∧
    (sphereTrace (sphereRestriction A) y)^2 ≤ 8*B^2 := by
  let x : Cyl := (y,0)
  have he := cylinderTensor_ricci_normSq (1/8) (by norm_num) A hi hs 0 x
  simp only [zero_smul,sub_zero, normSq0S_scale] at he
  change normSq0S _ x 2 (A x) =
    _ * normSq0S roundAngularMetric y 2 _ + 2 * (_ * normSq0S roundAngularMetric y 1 _) +
    (axialComponent A y)^2 + 2 * (((1/2:ℝ)*sphereTrace (sphereRestriction A) y)/_)^2 at he
  norm_num only [inv_pow] at he
  have hsq := (Real.sqrt_le_iff.mp (h x)).2
  rw [he] at hsq
  have hm := normSq0S_nonneg roundAngularMetric y 1 (mixedComponent A y)
  have hq := normSq0S_nonneg roundAngularMetric y 2 (sphereTraceFree (sphereRestriction A) y)
  have ha := sq_nonneg (axialComponent A y)
  have ht := sq_nonneg (sphereTrace (sphereRestriction A) y)
  refine ⟨abs_le.mpr ⟨?_,?_⟩,?_,?_,?_⟩ <;> nlinarith

end BryantVerification.CylinderTensor
