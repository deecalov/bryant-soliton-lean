import BryantSymmetry.CylinderTangentialEstimate

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff
namespace BryantVerification.CylinderVector
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.Angular

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩

theorem shrinking_vector_axis_distance (t : ℝ) (ht : t<1) (W : SphereVector)
    (u : C^∞⟮𝓡 2,SpatialNeckSphere;ℝ⟯) (c : ℝ) (x : SpatialNeckCylinder) :
    (shrinkingCylinderMetric t ht).inner x
      (splitField W u x-c • axisSection x) (splitField W u x-c • axisSection x)=
      2*(1-t)*roundAngularMetric.inner x.1 (W x.1) (W x.1)+(u x.1-c)^2 := by
  have he : splitField W u x-c • axisSection x=(W x.1,u x.1-c) := by
    rw [splitField_apply,axisSection_apply]
    change ((W x.1,u x.1) : TangentSpace (𝓡 2) x.1 × ℝ)-
      c • ((0,1) : TangentSpace (𝓡 2) x.1 × ℝ)=(W x.1,u x.1-c)
    simp
  rw [he,shrinkingCylinderMetric,cylinderMetric_inner,scaleMetric_inner]
  ring

/-- Full vector estimate on the exact shrinking cylinder, for actual smooth
axis-independent fields solving the true vector heat equation. Only early
vector size is assumed; no derivative, spectral evolution, or projection
estimate is an input. The removed axial constant may depend on time. -/
theorem full_cylinder_vector_estimate :
    ∃ L : ℝ, 0≤L ∧ ∀ (W : ℝ → SphereVector)
      (u : ℝ → C^∞⟮𝓡 2,SpatialNeckSphere;ℝ⟯),
      SphereFamilySmoothOn W (Ioo 0 1) →
      ContMDiffOn (𝓘(ℝ,ℝ).prod (𝓡 2)) 𝓘(ℝ,ℝ) ∞
        (fun p : ℝ × SpatialNeckSphere => u p.1 p.2) (Ioo 0 1 ×ˢ univ) →
      ShrinkingVectorPDE W u →
      ∀ {B : ℝ}, 0≤B →
      (∀ s (hs : s ∈ Ioc (0:ℝ) (1/2)), ∀ x : SpatialNeckCylinder,
        (shrinkingCylinderMetric s (by linarith [hs.2])).inner x
          (splitField (W s) (u s) x) (splitField (W s) (u s) x)≤B) →
      ∀ t (ht : t ∈ Ico (1/2:ℝ) 1), ∃ c : ℝ, ∀ x : SpatialNeckCylinder,
        Real.sqrt ((shrinkingCylinderMetric t ht.2).inner x
          (splitField (W t) (u t) x-c • axisSection x)
          (splitField (W t) (u t) x-c • axisSection x))≤
          L*Real.sqrt B*Real.sqrt (1-t) := by
  obtain ⟨K,hK,hbound⟩ := shrinking_vector_tangential_bound
  let H : ℝ := 2*K+(3*Real.pi)^2
  have hH : 0≤H := by dsimp [H]; positivity
  refine ⟨Real.sqrt H,Real.sqrt_nonneg _,?_⟩
  intro W u hW hu hpde B hB hearly t ht
  have hscalar (s : ℝ) (hs : s ∈ Ioc (0:ℝ) (1/2)) (y : SpatialNeckSphere) : (u s y)^2≤B := by
    have hh := hearly s hs (y,0)
    rw [shrinking_vector_norm_split] at hh
    have hn := mul_nonneg (show 0≤2*(1-s) by linarith [hs.2])
      (metric_inner_self_nonneg roundAngularMetric y (W s y))
    linarith
  let p : SpatialNeckSphere := Classical.arbitrary SpatialNeckSphere
  refine ⟨u t p,?_⟩
  intro x
  have htang := hbound W u hW hpde hB hearly t ht x.1
  have hosc := shrinking_vector_axial_oscillation W u hpde hu hB hscalar t ht p x.1
  have ht0 : 0≤1-t := by linarith [ht.2]
  have hsquare : (u t x.1-u t p)^2≤(3*Real.pi)^2*B*(1-t) := by
    have hh := pow_le_pow_left₀ (abs_nonneg _) hosc 2
    rw [sq_abs] at hh
    simpa only [mul_pow,Real.sq_sqrt hB,Real.sq_sqrt ht0] using hh
  have hfull : (shrinkingCylinderMetric t ht.2).inner x
      (splitField (W t) (u t) x-u t p • axisSection x)
      (splitField (W t) (u t) x-u t p • axisSection x)≤H*B*(1-t) := by
    rw [shrinking_vector_axis_distance]
    have hh := mul_le_mul_of_nonneg_left htang (show 0≤2*(1-t) by positivity)
    dsimp only [H]
    nlinarith
  have hh := Real.sqrt_le_sqrt hfull
  rw [Real.sqrt_mul (mul_nonneg hH hB),Real.sqrt_mul hH] at hh
  exact hh

end BryantVerification.CylinderVector
