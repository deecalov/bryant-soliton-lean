import BryantSymmetry.CylinderLogTime

noncomputable section
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology RealInnerProductSpace InnerProductSpace
namespace BryantVerification.CylinderVector
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.Analysis.Elliptic DifferentialGeometry.Integral.L2
open DifferentialGeometry.Integral.DivergenceTheorem
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.Angular

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩
private local instance : MeasurableSpace SpatialNeckSphere := borel SpatialNeckSphere
private local instance : BorelSpace SpatialNeckSphere := ⟨rfl⟩
private local instance : ∀ y : SpatialNeckSphere, NormedAddCommGroup (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (EuclideanSpace ℝ (Fin 2)))
private local instance : ∀ y : SpatialNeckSphere, NormedSpace ℝ (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (EuclideanSpace ℝ (Fin 2)))

def roundAngularVolume : ℝ :=
  (DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure
    (I := 𝓡 2) (M := SpatialNeckSphere) roundAngularMetric).real univ

theorem roundAngularVolume_nonneg : 0≤roundAngularVolume := ENNReal.toReal_nonneg

theorem vectorFlat_fiber_norm (g : SmoothRiemannianMetric (𝓡 2) SpatialNeckSphere)
    (W : SphereVector) (x : SpatialNeckSphere) :
    riemannianFiberNormSq g 0 1 x ((vectorFlatCc g W).toSection x)=g.inner x (W x) (W x) := by
  rw [riemannianFiberNormSq_eq_tensorInnerPointwise]
  change tensorInnerPointwise g 0 1 x ((vectorFlatCc g W).toFun x) ((vectorFlatCc g W).toFun x)=_
  rw [tensor_pointwise_sharp_pair,tensorSharp_flat]

theorem vectorFlat_l2_bound (W : SphereVector) {B : ℝ}
    (hB : ∀ x, roundAngularMetric.inner x (W x) (W x)≤B) :
    ‖(vectorFlatCc roundAngularMetric W : TensorL2 0 1 roundAngularMetric)‖^2≤B*roundAngularVolume := by
  let μ := DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure
    (I := 𝓡 2) (M := SpatialNeckSphere) roundAngularMetric
  have : IsFiniteMeasure μ :=
    DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure_isFiniteMeasure_of_compactSpace roundAngularMetric
  rw [← real_inner_self_eq_norm_sq,tensor_l2_sharp_pair,tensorSharp_flat]
  have hi : Integrable (fun x => roundAngularMetric.inner x (W x) (W x)) μ :=
    (Metric.contMDiff_metric_inner roundAngularMetric W W).continuous.integrable_of_hasCompactSupport_riemannianVolumeMeasure roundAngularMetric (HasCompactSupport.of_compactSpace _)
  have hh := integral_mono hi (integrable_const B) hB
  simpa only [integral_const,smul_eq_mul,mul_comm,roundAngularVolume,μ] using hh

theorem shrinking_vector_norm_split (t : ℝ) (ht : t<1) (W : SphereVector)
    (u : C^∞⟮𝓡 2,SpatialNeckSphere;ℝ⟯) (x : SpatialNeckCylinder) :
    (shrinkingCylinderMetric t ht).inner x (splitField W u x) (splitField W u x)=
      2*(1-t)*roundAngularMetric.inner x.1 (W x.1) (W x.1)+(u x.1)^2 := by
  rw [shrinkingCylinderMetric,cylinderMetric_inner,scaleMetric_inner,splitField_apply]
  ring

/-- The genuine cylindrical PDE yields a uniform spherical tangential bound. -/
theorem shrinking_vector_tangential_bound :
    ∃ K : ℝ, 0≤K ∧ ∀ (W : ℝ → SphereVector)
      (u : ℝ → C^∞⟮𝓡 2,SpatialNeckSphere;ℝ⟯),
      SphereFamilySmoothOn W (Ioo 0 1) → ShrinkingVectorPDE W u →
      ∀ {B : ℝ}, 0≤B →
      (∀ s (hs : s ∈ Ioc (0:ℝ) (1/2)), ∀ x : SpatialNeckCylinder,
        (shrinkingCylinderMetric s (by linarith [hs.2])).inner x
          (splitField (W s) (u s) x) (splitField (W s) (u s) x)≤B) →
      ∀ t ∈ Ico (1/2:ℝ) 1, ∀ y,
        roundAngularMetric.inner y (W t y) (W t y)≤K*B := by
  obtain ⟨C,hC,hbound⟩ := angularHeat_pointwise_after_delay
    (by simp : Module.finrank ℝ (EuclideanSpace ℝ (Fin 2))=2)
    roundAngularMetric roundAngular_ricci (δ := 1/8) (by norm_num) (by norm_num)
  refine ⟨C ^ 2*roundAngularVolume,mul_nonneg (sq_nonneg C) roundAngularVolume_nonneg,?_⟩
  intro W u hW hpde B _hB hearly t ht y
  have hinit (q : SpatialNeckSphere) :
      roundAngularMetric.inner q (W (1/4) q) (W (1/4) q)≤B := by
    have hh := hearly (1/4) ⟨by norm_num,by norm_num⟩ (q,0)
    rw [shrinking_vector_norm_split] at hh
    have hn := metric_inner_self_nonneg roundAngularMetric q (W (1/4) q)
    norm_num only [show 2*(1-(1/4:ℝ))=3/2 by norm_num] at hh
    nlinarith [sq_nonneg (u (1/4) q)]
  have hL2 := vectorFlat_l2_bound (W (1/4)) hinit
  have hp := hbound (cylinderLogTime t) (cylinderLogTime_lower ht)
    (vectorFlatCc roundAngularMetric (W (1/4))) (vectorFlatCc roundAngularMetric (W t))
    (shrinking_vector_semigroup W u hW hpde ht) y
  rw [vectorFlat_fiber_norm] at hp
  exact hp.trans (by nlinarith [mul_le_mul_of_nonneg_left hL2 (sq_nonneg C)])

end BryantVerification.CylinderVector
