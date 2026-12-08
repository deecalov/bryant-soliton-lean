import BryantSymmetry.ShrinkingCylinderOperator
import BryantSymmetry.TensorDriftIntrinsic
import BryantSymmetry.AngularCovariantIdentities
import DifferentialGeometry.Geometry.Curvature.Product
import DifferentialGeometry.Geometry.Curvature.Line
import DifferentialGeometry.Geometry.Flow.RicciFlow.Perelman.KappaSolutions.CylinderConnection
import DifferentialGeometry.Geometry.Connection.Laplacian.CovariantTensor
import DifferentialGeometry.Geometry.Connection.TensorNabla.Tensor0S.MetricConnectionDifference

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff BigOperators
namespace BryantVerification.CylinderTensor
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.Angular BryantVerification.CylinderVector BryantVerification.Killing

set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 2400000
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩
private local instance : NeZero (Module.finrank ℝ (EuclideanSpace ℝ (Fin 2) × ℝ)) := ⟨by simp⟩

abbrev CylinderTwoTensor := Tensor0SField (I := SpatialNeckCylinderModel)
  (M := SpatialNeckCylinder) (n := ∞) 2

theorem shrinking_metric_eq (t : ℝ) (ht : t < 1) :
    shrinkingCylinderMetric t ht = scalarOneShrinkingCylinderMetric t ht := by
  apply SmoothRiemannianMetric.ext_inner
  rintro ⟨y,z⟩ ⟨v,a⟩ ⟨w,b⟩
  rw [shrinkingCylinderMetric, cylinderMetric_inner, scaleMetric_inner,
    scalarOneShrinkingCylinderMetric_inner]

/-- The unit spherical metric on the horizontal factor, with both axial slots killed. -/
def horizontalMetric : CylinderTwoTensor := metricRicci (shrinkingCylinderMetric 0 (by norm_num))

theorem shrinking_ricci_apply (t : ℝ) (ht : t < 1) (x : SpatialNeckCylinder)
    (v w : TangentSpace SpatialNeckCylinderModel x) :
    ricciTensor (shrinkingCylinderMetric t ht) x v w = roundAngularMetric.inner x.1 v.1 w.1 := by
  rw [shrinkingCylinderMetric, ricciTensor_cylinderMetric, ricciTensor_scaleMetric]
  change ricciTensor (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)) _ _ _ = _
  rw [ricciTensor_roundSphere]
  norm_num

theorem horizontalMetric_apply (x : SpatialNeckCylinder)
    (v w : TangentSpace SpatialNeckCylinderModel x) :
    horizontalMetric x (vec2 v w) = roundAngularMetric.inner x.1 v.1 w.1 := by
  rw [horizontalMetric, metricRicci_apply, metricRicciAt_apply_eq_ricciTensor, shrinking_ricci_apply]

theorem shrinking_ricciSharp_apply (t : ℝ) (ht : t < 1) (x : SpatialNeckCylinder)
    (v : TangentSpace SpatialNeckCylinderModel x) :
    ricciSharp (shrinkingCylinderMetric t ht) x v = ((2*(1-t))⁻¹ • v.1, 0) := by
  rw [shrinkingCylinderMetric, cylinder_ricciSharp, sphere_ricciSharp_scaled, round_ricciSharp]

/-- The coefficient uses the unit sphere metric at every time. -/
def horizontalTraceLift (u : C^∞⟮𝓡 2,SpatialNeckSphere;ℝ⟯) : CylinderTwoTensor :=
  ⟨fun x => u x.1 • horizontalMetric x,
    (u.contMDiff.comp contMDiff_fst).smul_section horizontalMetric.contMDiff⟩

theorem horizontalTraceLift_apply (u : C^∞⟮𝓡 2,SpatialNeckSphere;ℝ⟯)
    (x : SpatialNeckCylinder) (v w : TangentSpace SpatialNeckCylinderModel x) :
    horizontalTraceLift u x (vec2 v w) = u x.1 * roundAngularMetric.inner x.1 v.1 w.1 := by
  change u x.1 * horizontalMetric x (vec2 v w) = _
  rw [horizontalMetric_apply]

private theorem horizontalMetric_eq_difference :
    horizontalMetric = metricTensorField (shrinkingCylinderMetric 0 (by norm_num)) -
      metricTensorField (shrinkingCylinderMetric (1/2) (by norm_num)) := by
  apply DFunLike.ext
  intro x
  apply ContinuousMultilinearMap.ext
  intro V
  have he : V = vec2 (V 0) (V 1) := by funext i; fin_cases i <;> rfl
  change horizontalMetric x V = metricTensorField (shrinkingCylinderMetric 0 (by norm_num)) x V -
    metricTensorField (shrinkingCylinderMetric (1/2) (by norm_num)) x V
  rw [metricTensorField_apply, metricTensorField_apply]
  conv_lhs => rw [he, horizontalMetric_apply]
  simp only [shrinkingCylinderMetric, cylinderMetric_inner, scaleMetric_inner]
  ring

private theorem shrinking_metric_parallel (s t : ℝ) (hs : s < 1) (ht : t < 1) :
    metricNabla0S (shrinkingCylinderMetric t ht) (metricTensorField (shrinkingCylinderMetric s hs)) = 0 := by
  rw [shrinking_metric_eq s hs, shrinking_metric_eq t ht]
  let G := scalarOneShrinkingCylinderMetric s hs
  let C := metricCov (scalarOneShrinkingCylinderMetric t ht)
  have hc : IsMetricCompatible C G := by
    intro Y Z x hY hZ hx v
    have hy := shrinkingCylinder_leviCivita_apply_eq s t hs ht x Y hY v
    have hz := shrinkingCylinder_leviCivita_apply_eq s t hs ht x Z hZ v
    exact hy ▸ hz ▸ (leviCivitaConnectionOfMetric_isMetricCompatible G hY hZ hx v)
  apply DFunLike.ext
  intro x
  apply ContinuousMultilinearMap.ext
  intro slots
  obtain ⟨X, hX⟩ := ContMDiffSection.exists_eq_at
    (I := SpatialNeckCylinderModel) (F := EuclideanSpace ℝ (Fin 2) × ℝ)
    (V := TangentSpace SpatialNeckCylinderModel) (n := (⊤ : ℕ∞)) x (slots 0)
  have he : Fin.cons (X x) (Fin.tail slots) = slots := by rw [hX, Fin.cons_self_tail]
  have hh := totalNabla0SFun_apply_section 2 C X (metricTensorField G) x (Fin.tail slots)
  rw [he, nabla_metric_zero C G hc X x] at hh
  exact hh

theorem horizontalMetric_parallel (t : ℝ) (ht : t < 1) :
    metricNabla0S (shrinkingCylinderMetric t ht) horizontalMetric = 0 := by
  rw [horizontalMetric_eq_difference, metricNabla0S_sub, shrinking_metric_parallel,
    shrinking_metric_parallel, sub_zero]

attribute [local instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

private theorem horizontalMetric_cov_zero (t : ℝ) (ht : t < 1) (x : SpatialNeckCylinder)
    (v : TangentSpace SpatialNeckCylinderModel x) :
    (LeviCivita (shrinkingCylinderMetric t ht)).multilinear 2 (fun y => horizontalMetric y) x v = 0 := by
  apply ContinuousMultilinearMap.ext
  intro tail
  rw [← totalNabla0SFun_apply_eq_multilinear]
  change metricNabla0S (shrinkingCylinderMetric t ht) horizontalMetric x (Fin.cons v tail) = _
  rw [horizontalMetric_parallel]
  rfl

theorem horizontalTraceLift_roughLap (t : ℝ) (ht : t < 1)
    (u : C^∞⟮𝓡 2,SpatialNeckSphere;ℝ⟯) (x : SpatialNeckCylinder) :
    roughLap0SField (shrinkingCylinderMetric t ht) (horizontalTraceLift u) x =
      ((2*(1-t))⁻¹ * ΔG roundAngularMetric u x.1) • horizontalMetric x := by
  let G := shrinkingCylinderMetric t ht
  let D := CovariantDerivative.trivial SpatialNeckCylinderModel SpatialNeckCylinder ℝ
  let C := (LeviCivita G).multilinear 2
  let φ (y : SpatialNeckCylinder) : ℝ →ₗ[ℝ] Tensor0SSpace 2 SpatialNeckCylinderModel y :=
    { toFun := fun a => a • horizontalMetric y
      map_add' := fun a b => add_smul a b _
      map_smul' := fun a b => mul_smul a b _ }
  have hD := CovariantDerivative.trivial_contMDiff SpatialNeckCylinderModel SpatialNeckCylinder ℝ ∞
  have hmap (S : SpatialNeckCylinder → ℝ)
      (hS : ContMDiff SpatialNeckCylinderModel (SpatialNeckCylinderModel.prod 𝓘(ℝ,ℝ)) 1
        (fun y => TotalSpace.mk' ℝ y (S y)))
      (y : SpatialNeckCylinder) (X : TangentSpace SpatialNeckCylinderModel y) :
      C (fun z => φ z (S z)) y X = φ y (D S y X) := by
    have hSd := ((contMDiffAt_section (F := ℝ) (E := Bundle.Trivial SpatialNeckCylinder ℝ) y).mp
      (hS y)).mdifferentiableAt one_ne_zero
    have hh := congrArg (fun L => L X) (C.isCovariantDerivativeOnUniv.leibniz
      (horizontalMetric.contMDiff.mdifferentiableAt (by simp)) hSd)
    simp only [add_apply, smul_apply, ContinuousLinearMap.smulRight_apply] at hh
    have hz : C (fun z => horizontalMetric z) y X = 0 := horizontalMetric_cov_zero t ht y X
    rw [hz,smul_zero,zero_add] at hh
    exact hh
  have hu : ContMDiff SpatialNeckCylinderModel 𝓘(ℝ,ℝ) ∞
      (fun y : SpatialNeckCylinder => u y.1) := u.contMDiff.comp contMDiff_fst
  have hreg : ContMDiff SpatialNeckCylinderModel (SpatialNeckCylinderModel.prod 𝓘(ℝ,ℝ)) 2
      (fun y : SpatialNeckCylinder => TotalSpace.mk' ℝ y (u y.1)) := by
    intro y
    exact (contMDiffAt_section (F := ℝ) (E := Bundle.Trivial SpatialNeckCylinder ℝ) y).mpr
      ((hu y).of_le (by decide))
  have hh := CovariantDerivative.rawBundleConnLap_map D hD C φ hmap G
    (fun y : SpatialNeckCylinder => u y.1) hreg x
  change rawBundleConnLap G ((LeviCivita G).multilinear 2) (fun y => horizontalTraceLift u y) x =
    rawBundleConnLap G D (fun y : SpatialNeckCylinder => u y.1) x • horizontalMetric x at hh
  rw [rawBundleConnLap_multilinear_eq_roughLap0SField, rawBundleConnLap_trivial_eq_laplacian G
    ((hu x).of_le (by decide)), laplacian_levi_eq G hu x] at hh
  change roughLap0SField G (horizontalTraceLift u) x =
    (ΔG (cylinderMetric _) ⟨fun y : SpatialNeckCylinder => u y.1, hu⟩ x) • horizontalMetric x at hh
  rw [cylinder_scalar_laplacian, sphere_scalarLap_scaled] at hh
  exact hh

private theorem cylinder_curvature_snd (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (x : SpatialNeckCylinder) (a v w : TangentSpace SpatialNeckCylinderModel x) :
    (riemannOp (LeviCivita (cylinderMetric g)) x a v w).2 = 0 := by
  unfold cylinderMetric
  rw [riemannOp_productMetric, riemannOp_line_eq_zero]

private theorem shrinking_inner_curvature_ricciSharp (t : ℝ) (ht : t < 1)
    (x : SpatialNeckCylinder) (a v w b : TangentSpace SpatialNeckCylinderModel x) :
    (shrinkingCylinderMetric t ht).inner x
        (riemannOp (LeviCivita (shrinkingCylinderMetric t ht)) x a v w)
        (ricciSharp (shrinkingCylinderMetric t ht) x b) =
      (2*(1-t))⁻¹ * (shrinkingCylinderMetric t ht).inner x
        (riemannOp (LeviCivita (shrinkingCylinderMetric t ht)) x a v w) b := by
  rw [shrinking_ricciSharp_apply]
  simp only [shrinkingCylinderMetric, cylinderMetric_inner, cylinder_curvature_snd,
    zero_mul, add_zero, map_smul, smul_eq_mul]

/-- With the project's Riemann slot order, the double contraction of the horizontal
trace has a minus sign. The two Ricci insertions cancel it in the full operator. -/
theorem horizontalTraceLift_curvature (t : ℝ) (ht : t < 1)
    (u : C^∞⟮𝓡 2,SpatialNeckSphere;ℝ⟯) (x : SpatialNeckCylinder)
    (v w : TangentSpace SpatialNeckCylinderModel x) :
    curvatureActionField (shrinkingCylinderMetric t ht) (horizontalTraceLift u) x (vec2 v w) =
      - (u x.1 * (2*(1-t))⁻¹ * roundAngularMetric.inner x.1 v.1 w.1) := by
  classical
  let G := shrinkingCylinderMetric t ht
  let B := smoothOrthoFrameBasis G x
  have hB : ∀ i j, G.inner x (B i) (B j) = if i = j then (1:ℝ) else 0 := by
    intro i j
    simpa only [B, smoothOrthoFrameBasis_apply] using smoothOrthoFrame_orthonormal_at_center G x i j
  have expand (a b : TangentSpace SpatialNeckCylinderModel x) :
      ∑ i, G.inner x a (B i) * G.inner x b (B i) = G.inner x a b := by
    conv_rhs => rw [← B.sum_repr b]
    rw [map_sum]
    simp only [map_smul, smul_eq_mul, ortho_basis_repr G x B hB]
    apply Finset.sum_congr rfl
    intro i _
    ring
  have hR (a : TangentSpace SpatialNeckCylinderModel x) :
      riemannOp (LeviCivita G) x v a w = -riemannOp (LeviCivita G) x a v w := by
    let : CovariantDerivative.ContMDiffCovariantDerivative (LeviCivita G) ∞ := by
      simpa [LeviCivita] using leviCivitaConnectionOfMetric_contMDiffCovariantDerivative G
    exact riemannOp_swap (LeviCivita G) x v a w
  have hterm (j : Fin (Module.finrank ℝ (EuclideanSpace ℝ (Fin 2) × ℝ))) :
      ∑ i, metricRm04At G x (vec4 v (B j) w (B i)) *
        horizontalTraceLift u x (vec2 (B j) (B i)) =
      -(u x.1 * (2*(1-t))⁻¹) *
        G.inner x (riemannOp (LeviCivita G) x (B j) v w) (B j) := by
    have hh (i) : horizontalTraceLift u x (vec2 (B j) (B i)) =
        u x.1 * G.inner x (ricciSharp G x (B j)) (B i) := by
      rw [horizontalTraceLift_apply, inner_ricciSharp, shrinking_ricci_apply]
    simp only [metricRm04At_inner, hh]
    change (∑ i, G.inner x (riemannOp (LeviCivita G) x v (B j) w) (B i) *
      (u x.1 * G.inner x (ricciSharp G x (B j)) (B i))) = _
    rw [hR, map_neg]
    simp only [neg_apply]
    calc _ = -(u x.1) * ∑ i, G.inner x (riemannOp (LeviCivita G) x (B j) v w) (B i) *
            G.inner x (ricciSharp G x (B j)) (B i) := by
              rw [Finset.mul_sum]
              apply Finset.sum_congr rfl
              intro i _
              ring
         _ = _ := by rw [expand, shrinking_inner_curvature_ricciSharp]; ring
  rw [curvatureActionField_apply G _ x B hB, Finset.sum_comm]
  change (∑ j, ∑ i, metricRm04At G x (vec4 v (B j) w (B i)) *
    horizontalTraceLift u x (vec2 (B j) (B i))) = _
  simp_rw [hterm]
  rw [← Finset.mul_sum, ← ricciTensor_eq_orthonormal_trace G x v w _ hB,
    shrinking_ricci_apply]
  ring

/-- The covariant two-tensor Lichnerowicz Laplacian evaluated on a pair of vectors,
using the intrinsic double curvature contraction and both Ricci insertions. -/
def lichnerowiczEval (g : SmoothRiemannianMetric SpatialNeckCylinderModel SpatialNeckCylinder)
    (A : CylinderTwoTensor) (x : SpatialNeckCylinder) (v w : TangentSpace SpatialNeckCylinderModel x) : ℝ :=
  roughLap0SField g A x (vec2 v w) - 2 * curvatureActionField g A x (vec2 v w) -
    A x (vec2 (ricciSharp g x v) w) - A x (vec2 v (ricciSharp g x w))

theorem horizontalTraceLift_lichnerowicz (t : ℝ) (ht : t < 1)
    (u : C^∞⟮𝓡 2,SpatialNeckSphere;ℝ⟯) (x : SpatialNeckCylinder)
    (v w : TangentSpace SpatialNeckCylinderModel x) :
    lichnerowiczEval (shrinkingCylinderMetric t ht) (horizontalTraceLift u) x v w =
      ((2*(1-t))⁻¹ * ΔG roundAngularMetric u x.1) * roundAngularMetric.inner x.1 v.1 w.1 := by
  rw [lichnerowiczEval, horizontalTraceLift_roughLap, horizontalTraceLift_curvature,
    horizontalTraceLift_apply, horizontalTraceLift_apply, shrinking_ricciSharp_apply,
    shrinking_ricciSharp_apply]
  change ((2*(1-t))⁻¹ * ΔG roundAngularMetric u x.1) * horizontalMetric x (vec2 v w) -
    2 * _ - u x.1 * roundAngularMetric.inner x.1 ((2*(1-t))⁻¹ • v.1) w.1 -
      u x.1 * roundAngularMetric.inner x.1 v.1 ((2*(1-t))⁻¹ • w.1) = _
  rw [horizontalMetric_apply]
  simp only [map_smul, smul_apply, smul_eq_mul]
  ring

/-- On horizontal trace lifts, the geometric evolution equation is equivalent to
scalar heat on the unit sphere with the shrinking cylinder's time coefficient. -/
theorem horizontalTraceLift_heat_iff (u : ℝ → C^∞⟮𝓡 2,SpatialNeckSphere;ℝ⟯)
    (t : ℝ) (ht : t < 1) :
    (∀ (x : SpatialNeckCylinder) (v w : TangentSpace SpatialNeckCylinderModel x),
      HasDerivAt (fun s => horizontalTraceLift (u s) x (vec2 v w))
        (lichnerowiczEval (shrinkingCylinderMetric t ht) (horizontalTraceLift (u t)) x v w) t) ↔
    (∀ y : SpatialNeckSphere, HasDerivAt (fun s => u s y)
      ((2*(1-t))⁻¹ * ΔG roundAngularMetric (u t) y) t) := by
  simp only [horizontalTraceLift_apply, horizontalTraceLift_lichnerowicz]
  constructor
  · intro h y
    let i : Fin (Module.finrank ℝ (EuclideanSpace ℝ (Fin 2))) := ⟨0, by simp⟩
    let e := smoothOrthoFrame roundAngularMetric y i y
    have he : roundAngularMetric.inner y e e = 1 := by
      simpa [e] using smoothOrthoFrame_orthonormal_at_center roundAngularMetric y i i
    have hd := h (y,0) (e,0) (e,0)
    simpa only [he, mul_one] using hd
  · intro h x v w
    exact (h x.1).mul_const _

end BryantVerification.CylinderTensor
