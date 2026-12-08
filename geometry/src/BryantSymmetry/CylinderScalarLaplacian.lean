import BryantSymmetry.CylinderVectorLaplacian

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff BigOperators
namespace BryantVerification.CylinderVector
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions

set_option maxHeartbeats 1800000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩
private local instance : NeZero (Module.finrank ℝ (EuclideanSpace ℝ (Fin 2) × ℝ)) := ⟨by simp⟩

theorem line_zero_hessian (z a b : ℝ) : hessFun lineMetric (fun _ : ℝ => (0:ℝ)) z a b=0 := by
  rw [hessFun_eq_cov_grad lineMetric contMDiff_const]
  have hz : (fun y : ℝ => gradFun lineMetric (fun _ : ℝ => (0:ℝ)) y)=0 := by
    funext y
    exact Connection.gradFun_const lineMetric 0 y
  rw [hz,(LeviCivita lineMetric).zero]
  simp

theorem cylinder_scalar_hessian (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (u : C^∞⟮𝓡 2,SpatialNeckSphere;ℝ⟯) (x : SpatialNeckCylinder)
    (v w : TangentSpace SpatialNeckCylinderModel x) :
    hessFun (cylinderMetric g) (fun y : SpatialNeckCylinder => u y.1) x v w =
      hessFun g u x.1 v.1 w.1 := by
  have hh := Operator.hessFun_prod g lineMetric u (0 : C^∞⟮𝓘(ℝ),ℝ;ℝ⟯) x v w
  have hg : g.prod lineMetric=cylinderMetric g := rfl
  rw [hg] at hh
  have he : (fun y : SpatialNeckCylinder => u y.1+(0:C^∞⟮𝓘(ℝ),ℝ;ℝ⟯) y.2) =
      (fun y : SpatialNeckCylinder => u y.1) := by funext y; simp
  rw [he] at hh
  change hessFun (cylinderMetric g) (fun y : SpatialNeckCylinder => u y.1) x v w =
    hessFun g u x.1 v.1 w.1+hessFun lineMetric (fun _ : ℝ => (0:ℝ)) x.2 v.2 w.2 at hh
  rw [line_zero_hessian,add_zero] at hh
  exact hh

theorem cylinder_scalar_laplacian (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (u : C^∞⟮𝓡 2,SpatialNeckSphere;ℝ⟯) (x : SpatialNeckCylinder) :
    ΔG (cylinderMetric g) ⟨fun y : SpatialNeckCylinder => u y.1,u.contMDiff.comp contMDiff_fst⟩ x =
      ΔG g u x.1 := by
  classical
  let G := cylinderMetric g
  let F : C^∞⟮SpatialNeckCylinderModel,SpatialNeckCylinder;ℝ⟯ :=
    ⟨fun y => u y.1,u.contMDiff.comp contMDiff_fst⟩
  let H := hessFun G F x
  let A := H
  have hA (v w) : A v w=hessFun G F x v w := rfl
  let e : Option (Fin (Module.finrank ℝ (EuclideanSpace ℝ (Fin 2)))) →
      TangentSpace SpatialNeckCylinderModel x :=
    fun i => match i with
      | none => (0,1)
      | some j => (smoothOrthoFrame g x.1 j x.1,0)
  have he (i j) : G.inner x (e i) (e j)=if i=j then 1 else 0 := by
    change (cylinderMetric g).inner x (e i) (e j)=_
    rw [cylinderMetric_inner]
    cases i with
    | none => cases j <;> simp [e]
    | some i =>
      cases j with
      | none => simp [e]
      | some j =>
        simpa only [e,Prod.fst,Prod.snd,mul_zero,add_zero,Option.some.injEq] using
          smoothOrthoFrame_orthonormal_at_center g x.1 i j
  have ht := cylinder_scalar_trace G x A e (by simp [Module.finrank_prod,Nat.add_comm]) he
  have hleft : (∑ i, A (smoothOrthoFrame G x i x) (smoothOrthoFrame G x i x)) = ΔG G F x := by
    simp_rw [hA,hessFun_eq_abstract G F.contMDiff]
    exact sum_abstractHessian_smoothOrthoFrame_eq_laplacian G F.contMDiff x
  rw [hleft] at ht
  change ΔG G F x = _
  rw [ht,Fintype.sum_option]
  simp_rw [hA]
  change hessFun (cylinderMetric g) (fun y : SpatialNeckCylinder => u y.1) x (0,1) (0,1) +
    (∑ i, hessFun (cylinderMetric g) (fun y : SpatialNeckCylinder => u y.1) x
      (smoothOrthoFrame g x.1 i x.1,0) (smoothOrthoFrame g x.1 i x.1,0)) = _
  simp_rw [cylinder_scalar_hessian]
  simp only [map_zero,zero_add]
  simp_rw [hessFun_eq_abstract g u.contMDiff]
  exact sum_abstractHessian_smoothOrthoFrame_eq_laplacian g u.contMDiff x.1

end BryantVerification.CylinderVector
