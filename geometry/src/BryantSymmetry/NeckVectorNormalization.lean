import BryantSymmetry.SpatialNeckGradient
import BryantSymmetry.NormalizedFieldBounds

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff
namespace BryantVerification.LevelTransfer
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.CylinderGradient
set_option maxHeartbeats 1400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {E H N : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E] [TopologicalSpace H]
  {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  [TopologicalSpace N] [ChartedSpace H N] [IsManifold I ∞ N]
  [T2Space N] [SigmaCompactSpace N]
  {g : SmoothRiemannianMetric I N} {mark : SpatialNeckSphere} {p : N} {ε : ℝ}

/-- Pull back a true vector using the inverse derivative of the actual neck map. -/
def neckVectorAt (W : SpatialNeckWitness g mark p ε) (x : spatialNeckBuffer ε)
    (v : TangentSpace I (W.embedding x)) : TangentSpace SpatialNeckCylinderModel x :=
  ((neck_localDiffeomorph W).mfderivToContinuousLinearEquiv (by decide) x).symm v

theorem neckVectorAt_transport (W : SpatialNeckWitness g mark p ε) (x : spatialNeckBuffer ε)
    (v : TangentSpace I (W.embedding x)) :
    mfderiv SpatialNeckCylinderModel I W.embedding x (neckVectorAt W x v)=v := by
  exact ((neck_localDiffeomorph W).mfderivToContinuousLinearEquiv (by decide) x).apply_symm_apply v

def normalizedNeckVectorAt (W : SpatialNeckWitness g mark p ε) (d : ℝ)
    (x : spatialNeckBuffer ε) (v : TangentSpace I (W.embedding x)) :
    TangentSpace SpatialNeckCylinderModel x :=
  (d*Real.sqrt (metricScalarAt g p/2))⁻¹ • neckVectorAt W x v

theorem normalizedNeckVectorAt_norm (W : SpatialNeckWitness g mark p ε)
    {d : ℝ} (hd : 0 < d) (x : spatialNeckBuffer ε) (v : TangentSpace I (W.embedding x)) :
    Real.sqrt (W.normalizedMetric.inner x (normalizedNeckVectorAt W d x v)
      (normalizedNeckVectorAt W d x v)) = Real.sqrt (g.inner (W.embedding x) v v)/d := by
  have hscale : 0 < metricScalarAt g p/2 := by have := W.scalar_pos; positivity
  have hs : Real.sqrt (metricScalarAt g p/2) ≠ 0 := (Real.sqrt_pos.mpr hscale).ne'
  have he : W.normalizedMetric.inner x (normalizedNeckVectorAt W d x v)
      (normalizedNeckVectorAt W d x v) = g.inner (W.embedding x) v v/d^2 := by
    rw [W.normalized_inner,spatialNeckScale_inv_sq g p W.scalar_pos]
    simp only [normalizedNeckVectorAt,map_smul,neckVectorAt_transport,smul_apply,smul_eq_mul]
    have hh := Real.sq_sqrt hscale.le
    field_simp [hd.ne',hs]
    rw [hh]
    ring
  rw [he,Real.sqrt_div,Real.sqrt_sq hd.le]
  exact metric_inner_self_nonneg g (W.embedding x) v

/-- Genuine C0 control in the reference cylinder metric follows from the
source metric norm and the actual metric closeness, without a chart-norm certificate. -/
theorem normalizedNeckVectorAt_reference_bound (W : SpatialNeckWitness g mark p ε)
    (hε : ε ≤ 1/2) {d : ℝ} (hd : 0 < d)
    (x : spatialNeckBuffer ε) (hx : x ∈ spatialNeckClosedCore ε)
    (v : TangentSpace I (W.embedding x)) :
    Real.sqrt ((unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)).inner x
      (normalizedNeckVectorAt W d x v) (normalizedNeckVectorAt W d x v)) ≤
      2*Real.sqrt (g.inner (W.embedding x) v v)/d := by
  let G := unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)
  let Z := normalizedNeckVectorAt W d x v
  have hq := metric_inner_self_nonneg G x Z
  have hh := metricDifference_abs_le W.normalizedMetric G G x Z Z
  rw [mul_assoc,← sq,Real.sq_sqrt hq] at hh
  have heps : metricDerivNorm 0 W.normalizedMetric G G x ≤ ε :=
    (W.metricDerivNorm_lt 0 (Nat.zero_le _) x hx).le
  have hh' : |W.normalizedMetric.inner x Z Z-G.inner x Z Z| ≤ ε*G.inner x Z Z :=
    hh.trans (mul_le_mul_of_nonneg_right heps hq)
  have hG := metric_inner_self_nonneg W.normalizedMetric x Z
  have hsq1 := Real.sq_sqrt hq
  have hsq2 := Real.sq_sqrt hG
  have hroot : Real.sqrt (G.inner x Z Z) ≤ 2*Real.sqrt (W.normalizedMetric.inner x Z Z) := by
    nlinarith [(abs_le.mp hh').1,mul_le_mul_of_nonneg_right hε hq,
      Real.sqrt_nonneg (G.inner x Z Z),Real.sqrt_nonneg (W.normalizedMetric.inner x Z Z)]
  rw [normalizedNeckVectorAt_norm W hd x v] at hroot
  simpa only [mul_div_assoc] using hroot

end BryantVerification.LevelTransfer
