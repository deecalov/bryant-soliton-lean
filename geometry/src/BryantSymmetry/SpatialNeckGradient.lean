import BryantSymmetry.CylinderAxisAlgebra
import DifferentialGeometry.Geometry.Curvature.Naturality.Pullback.LocalCross
import DifferentialGeometry.Geometry.Operator.Scaling
import DifferentialGeometry.Topology.Manifold.ImmersionEqualDimension

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 600000
namespace BryantVerification.CylinderGradient
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {E H N : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E] [TopologicalSpace H]
  {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  [TopologicalSpace N] [ChartedSpace H N] [IsManifold I ∞ N]
  [T2Space N] [SigmaCompactSpace N]
  {g : SmoothRiemannianMetric I N} {mark : SpatialNeckSphere} {p : N} {ε : ℝ}

theorem neck_localDiffeomorph (W : SpatialNeckWitness g mark p ε) :
    IsLocalDiffeomorph SpatialNeckCylinderModel I ∞ W.embedding := by
  have hdim : Module.finrank ℝ (EuclideanSpace ℝ (Fin 2) × ℝ) = Module.finrank ℝ E := by
    simpa [Module.finrank_prod] using W.dimension_three.symm
  exact fun x => immersionAt_isLocalDiffeomorphAt_of_finrank_eq hdim
    (W.smooth_embedding.isImmersion.isImmersionAt x)

theorem neck_metric_eq (W : SpatialNeckWitness g mark p ε) :
    W.normalizedMetric = localPullMetric
      (scaleMetric (metricScalarAt g p / 2) (by have := W.scalar_pos; positivity) g)
      W.embedding (neck_localDiffeomorph W) := by
  apply SmoothRiemannianMetric.ext_inner
  intro x v w
  rw [W.normalized_inner, spatialNeckScale_inv_sq g p W.scalar_pos,
    localPullMetric_inner, scaleMetric_inner]

/-- The actual pulled gradient, normalized in the frozen metric (R(p)/2)g. -/
def neckPotentialGradient (W : SpatialNeckWitness g mark p ε) (F : N → ℝ)
    (C : ℝ) (x : spatialNeckBuffer ε) : TangentSpace SpatialNeckCylinderModel x :=
  ((metricScalarAt g p / 2) / Real.sqrt (C * (metricScalarAt g p / 2))) •
    gradFun W.normalizedMetric (F ∘ W.embedding) x

theorem neckPotentialGradient_transport (W : SpatialNeckWitness g mark p ε)
    (F : N → ℝ) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F) (C : ℝ)
    (x : spatialNeckBuffer ε) :
    mfderiv SpatialNeckCylinderModel I W.embedding x (neckPotentialGradient W F C x) =
      (Real.sqrt (C * (metricScalarAt g p / 2)))⁻¹ • gradFun g F (W.embedding x) := by
  have hscale : 0 < metricScalarAt g p / 2 := by have := W.scalar_pos; positivity
  have hh := mfderiv_gradientFun_eq_of_pullback_inner W.normalizedMetric
    (scaleMetric (metricScalarAt g p / 2) hscale g) W.embedding x
    (W.smooth_embedding.contMDiff.mdifferentiableAt (by simp))
    (fun v w => by rw [W.normalized_inner, spatialNeckScale_inv_sq g p W.scalar_pos,
      scaleMetric_inner])
    (((neck_localDiffeomorph W).mfderivToContinuousLinearEquiv (by decide) x).surjective)
    F (hF.mdifferentiableAt (by simp))
  change mfderiv SpatialNeckCylinderModel I W.embedding x
    (gradFun W.normalizedMetric (F ∘ W.embedding) x) =
    gradFun (scaleMetric (metricScalarAt g p / 2) hscale g) F (W.embedding x) at hh
  change mfderiv SpatialNeckCylinderModel I W.embedding x
    (((metricScalarAt g p / 2) / Real.sqrt (C * (metricScalarAt g p / 2))) •
      gradFun W.normalizedMetric (F ∘ W.embedding) x) = _
  rw [map_smul, hh]
  change _ • gradientFun (scaleMetric (metricScalarAt g p / 2) hscale g) F (W.embedding x) = _
  rw [gradientFun_scale, smul_smul]
  congr 1
  field_simp [W.scalar_pos.ne']

theorem neckPotentialGradient_energy (W : SpatialNeckWitness g mark p ε)
    (F : N → ℝ) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F) {C : ℝ} (hC : 0 < C)
    (hid : ∀ y, metricScalarAt g y + g.inner y (gradFun g F y) (gradFun g F y) = C)
    (x : spatialNeckBuffer ε) :
    W.normalizedMetric.inner x (neckPotentialGradient W F C x) (neckPotentialGradient W F C x) =
      1 - metricScalarAt g (W.embedding x) / C := by
  have hscale : 0 < metricScalarAt g p / 2 := by have := W.scalar_pos; positivity
  have hs : Real.sqrt (C * (metricScalarAt g p / 2)) ≠ 0 :=
    (Real.sqrt_pos.mpr (mul_pos hC hscale)).ne'
  rw [W.normalized_inner, spatialNeckScale_inv_sq g p W.scalar_pos,
    neckPotentialGradient_transport W F hF]
  simp only [map_smul, smul_apply, smul_eq_mul]
  field_simp
  rw [Real.sq_sqrt (show 0 ≤ metricScalarAt g p * C / 2 by have := W.scalar_pos; positivity)]
  field_simp [W.scalar_pos.ne']
  nlinarith [hid (W.embedding x)]

theorem neckPotentialGradient_ricci (W : SpatialNeckWitness g mark p ε)
    (F : N → ℝ) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F) {C : ℝ} (hC : 0 < C)
    (x : spatialNeckBuffer ε) :
    ricciTensor W.normalizedMetric x (neckPotentialGradient W F C x)
      (neckPotentialGradient W F C x) =
    ricciTensor g (W.embedding x) (gradFun g F (W.embedding x)) (gradFun g F (W.embedding x)) /
      (C * (metricScalarAt g p / 2)) := by
  have hscale : 0 < metricScalarAt g p / 2 := by have := W.scalar_pos; positivity
  have hs : Real.sqrt (C * (metricScalarAt g p / 2)) ≠ 0 :=
    (Real.sqrt_pos.mpr (mul_pos hC hscale)).ne'
  conv_lhs => arg 1; rw [neck_metric_eq W]
  rw [ricciTensor_localPull, ricciTensor_scaleMetric,
    neckPotentialGradient_transport W F hF]
  simp only [map_smul, smul_apply, smul_eq_mul]
  field_simp
  rw [Real.sq_sqrt (show 0 ≤ C * metricScalarAt g p / 2 by have := W.scalar_pos; positivity)]
  field_simp

theorem neck_scalar (W : SpatialNeckWitness g mark p ε) (x : spatialNeckBuffer ε) :
    metricScalarAt W.normalizedMetric x =
      (metricScalarAt g p / 2)⁻¹ * metricScalarAt g (W.embedding x) := by
  rw [neck_metric_eq W, metricScalarAt_localPull, Curvature.metricScalarAt_scaleMetric]

end BryantVerification.CylinderGradient
