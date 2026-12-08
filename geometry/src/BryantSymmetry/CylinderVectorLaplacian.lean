import BryantSymmetry.CylinderVectorConnection

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff BigOperators
namespace BryantVerification.CylinderVector
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩
private local instance : NeZero (Module.finrank ℝ (EuclideanSpace ℝ (Fin 2) × ℝ)) := ⟨by simp⟩
private local instance : ∀ x : SpatialNeckCylinder,
    NormedAddCommGroup (TangentSpace SpatialNeckCylinderModel x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (EuclideanSpace ℝ (Fin 2) × ℝ))
private local instance : ∀ x : SpatialNeckCylinder,
    NormedSpace ℝ (TangentSpace SpatialNeckCylinderModel x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (EuclideanSpace ℝ (Fin 2) × ℝ))

theorem cylinder_scalar_trace {ι : Type*} [Fintype ι] [DecidableEq ι]
    (G : SmoothRiemannianMetric SpatialNeckCylinderModel SpatialNeckCylinder)
    (x : SpatialNeckCylinder)
    (A : TangentSpace SpatialNeckCylinderModel x →ₗ[ℝ]
      TangentSpace SpatialNeckCylinderModel x →ₗ[ℝ] ℝ)
    (e : ι → TangentSpace SpatialNeckCylinderModel x)
    (hcard : Fintype.card ι=Module.finrank ℝ (EuclideanSpace ℝ (Fin 2) × ℝ))
    (he : ∀ i j, G.inner x (e i) (e j)=if i=j then 1 else 0) :
    (∑ i, A (smoothOrthoFrame G x i x) (smoothOrthoFrame G x i x)) = ∑ i, A (e i) (e i) := by
  classical
  let : Nonempty ι := Fintype.card_pos_iff.mp (by rw [hcard]; simp)
  let D := (tangentMetricData G x).metric
  let : InnerProductSpace.Core ℝ (TangentSpace SpatialNeckCylinderModel x) := D.toCore
  let : NormedAddCommGroup (TangentSpace SpatialNeckCylinderModel x) :=
    @InnerProductSpace.Core.toNormedAddCommGroup ℝ (TangentSpace SpatialNeckCylinderModel x) _ _ _ D.toCore
  let : InnerProductSpace ℝ (TangentSpace SpatialNeckCylinderModel x) :=
    @InnerProductSpace.ofCore ℝ (TangentSpace SpatialNeckCylinderModel x) _ _ _ D.toCore.toCore
  have hg (v w : TangentSpace SpatialNeckCylinderModel x) : G.inner x v w=inner ℝ v w := by
    rw [← TangentMetricData.inner_eq (tangentMetricData G x) v w]
    exact (MetricFiberData.toCore_inner D v w).symm
  let f := fun i => smoothOrthoFrame G x i x
  have hf : Orthonormal ℝ f := by
    rw [orthonormal_iff_ite]
    intro i j
    rw [← hg]
    exact smoothOrthoFrame_orthonormal_at_center G x i j
  have he' : Orthonormal ℝ e := by
    rw [orthonormal_iff_ite]
    intro i j
    rw [← hg]
    exact he i j
  let b := OrthonormalBasis.mk hf (ge_of_eq
    (hf.linearIndependent.span_eq_top_of_card_eq_finrank (by rw [Fintype.card_fin]; rfl)))
  let c := OrthonormalBasis.mk he' (ge_of_eq
    (he'.linearIndependent.span_eq_top_of_card_eq_finrank hcard))
  simpa only [b,c,OrthonormalBasis.coe_mk,f] using b.sum_bilinear_diag_eq c A

/-- Frame independence for the true cylinder rough Laplacian, with any finite
orthonormal frame of the right cardinality. -/
theorem cylinder_rawLap_trace {ι : Type*} [Fintype ι] [DecidableEq ι]
    (G : SmoothRiemannianMetric SpatialNeckCylinderModel SpatialNeckCylinder)
    (W : CylinderSection) (x : SpatialNeckCylinder) (e : ι → CylinderSection)
    (hcard : Fintype.card ι=Module.finrank ℝ (EuclideanSpace ℝ (Fin 2) × ℝ))
    (he : ∀ i j, G.inner x (e i x) (e j x)=if i=j then 1 else 0) :
    rawBundleConnLap G (LeviCivita G) W x =
      ∑ i, (LeviCivita G (fun y => LeviCivita G W y (e i y)) x (e i x) -
        LeviCivita G W x (LeviCivita G (e i) x (e i x))) := by
  classical
  let cov := LeviCivita G
  have hcov : CovariantDerivative.ContMDiffCovariantDerivative cov ∞ := by
    simpa [cov,LeviCivita] using leviCivitaConnectionOfMetric_contMDiffCovariantDerivative G
  have hW2 : ContMDiffAt SpatialNeckCylinderModel
      (SpatialNeckCylinderModel.prod 𝓘(ℝ,EuclideanSpace ℝ (Fin 2) × ℝ)) 2 (T% (fun y => W y)) x :=
    (W.contMDiff x).of_le (by decide)
  have hD := (hcov.contMDiffAt (m := 1) hW2
    (by norm_num)).mdifferentiableAt (by simp)
  rw [rawBundleConnLap_eq_sum_hessian G cov (σ := fun y => W y) (x := x) hD]
  let A := cov.hessian (LeviCivita G) W x
  let B (z : TangentSpace SpatialNeckCylinderModel x) :
      TangentSpace SpatialNeckCylinderModel x →ₗ[ℝ]
        TangentSpace SpatialNeckCylinderModel x →ₗ[ℝ] ℝ :=
    { toFun := fun v => ((G.inner x).flip z).toLinearMap.comp (A v).toLinearMap
      map_add' := by intro v w; ext q; simp
      map_smul' := by intro a v; ext q; simp }
  have hB (z v w) : B z v w=G.inner x (A v w) z := rfl
  have htrace : (∑ i, A (smoothOrthoFrame G x i x) (smoothOrthoFrame G x i x)) =
      ∑ i, A (e i x) (e i x) := by
    apply SmoothRiemannianMetric.eq_of_inner_eq G
    intro z
    have hh := cylinder_scalar_trace G x (B z) (fun i => e i x) hcard he
    simp only [hB] at hh
    simpa only [map_sum,sum_apply] using hh
  rw [htrace]
  apply Finset.sum_congr rfl
  intro i _
  exact cov.hessian_apply (LeviCivita G) hD
    ((e i).contMDiff.mdifferentiableAt (by simp)) (e i x)

/-- The axis-independent horizontal field has exactly the sphere rough Laplacian. -/
theorem cylinder_horizontal_rawLap
    (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere) (W : SphereVector)
    (x : SpatialNeckCylinder) :
    rawBundleConnLap (cylinderMetric g) (LeviCivita (cylinderMetric g)) (horizontalLift W) x =
      (rawBundleConnLap g (LeviCivita g) W x.1,0) := by
  classical
  let e : Option (Fin (Module.finrank ℝ (EuclideanSpace ℝ (Fin 2)))) → CylinderSection :=
    fun i => match i with
      | none => axisSection
      | some j => horizontalLift ⟨smoothOrthoFrame g x.1 j,smoothOrthoFrame_smooth g x.1 j⟩
  have he (i j) : (cylinderMetric g).inner x (e i x) (e j x)=if i=j then 1 else 0 := by
    cases i with
    | none => cases j <;> simp [e,cylinderMetric_inner,axisSection,horizontalLift,cylinderAxis]
    | some i =>
      cases j with
      | none => simp [e,cylinderMetric_inner,axisSection,horizontalLift,cylinderAxis]
      | some j =>
        dsimp only [e]
        rw [cylinderMetric_inner]
        change g.inner x.1 (smoothOrthoFrame g x.1 i x.1) (smoothOrthoFrame g x.1 j x.1)+0*0 = _
        simpa only [mul_zero,add_zero,Option.some.injEq] using
          smoothOrthoFrame_orthonormal_at_center g x.1 i j
  rw [cylinder_rawLap_trace (cylinderMetric g) (horizontalLift W) x e (by
    simp [Module.finrank_prod,Nat.add_comm]) he]
  rw [Fintype.sum_option]
  change _ + _ = _
  have hnone := cylinder_second_axis g W x
  have hsome (i : Fin (Module.finrank ℝ (EuclideanSpace ℝ (Fin 2)))) :=
    cylinder_second_horizontal g W ⟨smoothOrthoFrame g x.1 i,smoothOrthoFrame_smooth g x.1 i⟩ x
  simp only [e] at *
  rw [hnone,zero_add]
  simp_rw [hsome]
  let term (i : Fin (Module.finrank ℝ (EuclideanSpace ℝ (Fin 2)))) : TangentSpace (𝓡 2) x.1 :=
    LeviCivita g (fun y => LeviCivita g W y (smoothOrthoFrame g x.1 i y)) x.1
      (smoothOrthoFrame g x.1 i x.1) -
    LeviCivita g W x.1 (LeviCivita g (smoothOrthoFrame g x.1 i) x.1 (smoothOrthoFrame g x.1 i x.1))
  change (∑ i, (term i,(0:ℝ)) : TangentSpace (𝓡 2) x.1 × ℝ) = _
  apply Prod.ext
  · simp only [Prod.fst_sum]
    rfl
  · simp only [Prod.snd_sum,Finset.sum_const_zero]

end BryantVerification.CylinderVector
