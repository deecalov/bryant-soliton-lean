import BryantSymmetry.CylinderTensorProjections
import DifferentialGeometry.Geometry.Curvature.Sphere.ConstCurvature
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

theorem sphereTrace_sum {ι : Type*} [Fintype ι] [DecidableEq ι] (g : SmoothRiemannianMetric (𝓡 2) S)
    (y : S) (b : Module.Basis ι ℝ (TangentSpace (𝓡 2) y))
    (hb : ∀ i j, g.inner y (b i) (b j) = if i=j then (1:ℝ) else 0)
    (T : Tensor0SSpace 2 (𝓡 2) y) :
    metricTracePair0SAt g T = ∑ i, T (vec2 (b i) (b i)) := by
  rw [metricTracePair0SAt_eq_sum_basis g b _ (metricInverseInBasis_identity_of_orthonormal g b hb)]
  simp [identityInvMetric, diagonalInvMetric]

private theorem sphere_tensor_expand {ι : Type*} [Fintype ι] [DecidableEq ι]
    (g : SmoothRiemannianMetric (𝓡 2) S) (y : S)
    (b : Module.Basis ι ℝ (TangentSpace (𝓡 2) y))
    (hb : ∀ i j, g.inner y (b i) (b j) = if i=j then (1:ℝ) else 0)
    (T : Tensor0SSpace 2 (𝓡 2) y) (w v : TangentSpace (𝓡 2) y) :
    T (vec2 w v) = ∑ j, ∑ i, g.inner y w (b j) * g.inner y v (b i) * T (vec2 (b j) (b i)) := by
  classical
  rw [tensor0S_apply_eq_sum b T (vec2 w v), sum_fin_two_fun]
  apply Finset.sum_congr rfl
  intro j _
  apply Finset.sum_congr rfl
  intro i _
  rw [component0S_apply]
  have he : (fun a : Fin 2 => b (if a=0 then j else i)) = vec2 (b j) (b i) := by
    funext a
    fin_cases a <;> rfl
  rw [he]
  simp only [Fin.prod_univ_two, vec2, if_true, (by decide : (1 : Fin 2) ≠ 0), if_false,
    Module.Basis.coord_apply, ortho_basis_repr g y b hb]
  ring

private theorem cylinder_rm04_formula (c : ℝ) (hc : 0<c) (x : Cyl) (v p w q : TangentSpace Ic x) :
    let g := scaleMetric c hc roundAngularMetric
    metricRm04At (cylinderMetric g) x (vec4 v p w q) = c⁻¹ *
      (g.inner x.1 w.1 p.1 * g.inner x.1 v.1 q.1 - g.inner x.1 v.1 w.1 * g.inner x.1 p.1 q.1) := by
  dsimp only
  rw [metricRm04At_inner]
  change (cylinderMetric _).inner x (riemannOp (LeviCivita (cylinderMetric _)) x v p w) q = _
  unfold cylinderMetric
  rw [riemannOp_productMetric, riemannOp_scaleMetric, riemannOp_line_eq_zero, round_riemann_one]
  rw [SmoothRiemannianMetric.prod_inner]
  simp only [scaleMetric_inner, map_sub, sub_apply, map_smul, smul_apply, smul_eq_mul,
    map_zero, zero_apply, add_zero]
  rw [roundAngularMetric.symm x.1 w.1 p.1]
  field_simp

/-- The double Riemann contraction for arbitrary slots reads only the horizontal block.
The first term is transposed, even before symmetry is imposed. -/
theorem cylinder_curvature_blocks (c : ℝ) (hc : 0<c) (A : CylinderTwoTensor) (y : S)
    (v w : TangentSpace Ic (y,(0:ℝ))) :
    curvatureActionField (cylinderMetric (scaleMetric c hc roundAngularMetric)) A (y,0) (vec2 v w) =
      c⁻¹ * (sphereRestriction A y (vec2 w.1 v.1) -
        roundAngularMetric.inner y v.1 w.1 * metricTracePair0SAt roundAngularMetric (sphereRestriction A y)) := by
  classical
  let g := scaleMetric c hc roundAngularMetric
  let x : Cyl := (y,0)
  obtain ⟨b,hb⟩ := exists_orthonormal_basis g y
  let B := productBasis (x := x) b
  have hh (i j) : A x (vec2 (b j,0) (b i,0)) = sphereRestriction A y (vec2 (b j) (b i)) := by
    rw [sphereRestriction_apply]
    congr 1
    funext k
    fin_cases k <;> rfl
  rw [curvatureActionField_apply (cylinderMetric g) A x B (productBasis_orthonormal g x b hb), Finset.sum_comm]
  change (∑ j, ∑ i, metricRm04At (cylinderMetric g) x (vec4 v (B j) w (B i)) *
    A x (vec2 (B j) (B i))) = _
  have hcur (j i) : metricRm04At (cylinderMetric g) x (vec4 v (B j) w (B i)) =
      c⁻¹ * (g.inner y w.1 (B j).1 * g.inner y v.1 (B i).1 -
        g.inner y v.1 w.1 * g.inner y (B j).1 (B i).1) := cylinder_rm04_formula c hc x v (B j) w (B i)
  simp_rw [hcur]
  simp only [Fintype.sum_sum_type, B, productBasis_inl (x := x), productBasis_inr (x := x),
    map_zero, zero_apply, zero_mul, mul_zero, sub_self, Finset.sum_const_zero, add_zero]
  conv_lhs =>
    arg 2; ext j; arg 2; ext i; arg 2; exact hh i j
  change (∑ j, ∑ i, c⁻¹ * (g.inner y w.1 (b j)*g.inner y v.1 (b i) -
      g.inner y v.1 w.1*g.inner y (b j) (b i)) * sphereRestriction A y (vec2 (b j) (b i))) = _
  simp_rw [mul_assoc c⁻¹, sub_mul, mul_sub, Finset.sum_sub_distrib, ← Finset.mul_sum]
  rw [← sphere_tensor_expand g y b hb (sphereRestriction A y) w.1 v.1]
  have hd (j) : (∑ i, g.inner y v.1 w.1 * g.inner y (b j) (b i) *
      sphereRestriction A y (vec2 (b j) (b i))) =
      g.inner y v.1 w.1 * sphereRestriction A y (vec2 (b j) (b j)) := by
    simp [hb, mul_ite, ite_mul]
  simp_rw [hd]
  rw [← Finset.mul_sum, ← sphereTrace_sum g y b hb, metricTracePair0SAt_scaleMetric, scaleMetric_inner]
  field_simp

end BryantVerification.CylinderTensor
