import BryantSymmetry.SolitonAxisDefect
import DifferentialGeometry.Geometry.Curvature.ScalarPullback

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.CheegerGromovCompactness
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
open BryantVerification.Killing BryantVerification.EternalFlow

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯}
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))

theorem normalizedSolitonAxis_inner (flow : EternalRicciFlow g f) {r : ℝ} (hr : 0 < r)
    (t : ℝ) (x : M) :
    (normalizedSolitonMetric flow r hr t).inner x
      (normalizedSolitonAxis flow r t x) (normalizedSolitonAxis flow r t x) =
      g.inner (flow.phi (r*t) x) (potentialGradientSection g f (flow.phi (r*t) x))
        (potentialGradientSection g f (flow.phi (r*t) x)) := by
  have he : normalizedSolitonMetric flow r hr t =
      scaleMetric r⁻¹ (inv_pos.mpr hr) (Diffeomorph.pullbackMetricCross g (flow.phi (r*t))) := by
    unfold normalizedSolitonMetric
    rw [flow.metric_pullback,Diffeomorph.pullbackMetricCross_eq_pullbackMetric]
  rw [he,scaleMetric_inner]
  change r⁻¹ * (Diffeomorph.pullbackMetricCross g (flow.phi (r*t))).inner x
    (Real.sqrt r • pullbackVector (flow.phi (r*t)) (potentialGradientSection g f) x)
    (Real.sqrt r • pullbackVector (flow.phi (r*t)) (potentialGradientSection g f) x) = _
  simp only [map_smul,smul_apply,smul_eq_mul,pullbackVector_inner]
  have hs : Real.sqrt r*Real.sqrt r = r := by nlinarith [Real.sq_sqrt hr.le]
  rw [← mul_assoc (Real.sqrt r),hs,← mul_assoc,inv_mul_cancel₀ hr.ne',one_mul]

theorem normalizedSolitonMetric_scalar (flow : EternalRicciFlow g f) {r : ℝ} (hr : 0 < r)
    (t : ℝ) (x : M) :
    metricScalarAt (normalizedSolitonMetric flow r hr t) x = r*metricScalarAt g (flow.phi (r*t) x) := by
  let : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩
  unfold normalizedSolitonMetric
  rw [metricScalarAt_scaleMetric,flow.metric_pullback,
    ← Diffeomorph.pullbackMetricCross_eq_pullbackMetric,metricScalar_cross,inv_inv]

theorem normalizedSolitonAxis_ricci (flow : EternalRicciFlow g f) {r : ℝ} (hr : 0 < r)
    (t : ℝ) (x : M) :
    ricciTensor (normalizedSolitonMetric flow r hr t) x
      (normalizedSolitonAxis flow r t x) (normalizedSolitonAxis flow r t x) =
      r*ricciTensor g (flow.phi (r*t) x) (potentialGradientSection g f (flow.phi (r*t) x))
        (potentialGradientSection g f (flow.phi (r*t) x)) := by
  have he : normalizedSolitonMetric flow r hr t =
      scaleMetric r⁻¹ (inv_pos.mpr hr) (Diffeomorph.pullbackMetricCross g (flow.phi (r*t))) := by
    unfold normalizedSolitonMetric
    rw [flow.metric_pullback,Diffeomorph.pullbackMetricCross_eq_pullbackMetric]
  rw [he,ricciTensor_scaleMetric,ricciTensor_cross]
  simp only [normalizedSolitonAxis,ContMDiffSection.coe_smul,Pi.smul_apply,map_smul,
    pullbackVector_transport,smul_apply,smul_eq_mul]
  have hs : Real.sqrt r*Real.sqrt r = r := by nlinarith [Real.sq_sqrt hr.le]
  rw [← mul_assoc,hs]

theorem normalizedSolitonAxis_energy (flow : EternalRicciFlow g f) {C : ℝ}
    (hid : ∀ x : M, metricScalarAt g x+g.inner x (potentialGradientSection g f x) (potentialGradientSection g f x)=C)
    {r : ℝ} (hr : 0 < r) (t : ℝ) (x : M) :
    (normalizedSolitonMetric flow r hr t).inner x
      (normalizedSolitonAxis flow r t x) (normalizedSolitonAxis flow r t x)+
      r⁻¹*metricScalarAt (normalizedSolitonMetric flow r hr t) x = C := by
  rw [normalizedSolitonAxis_inner flow hr,normalizedSolitonMetric_scalar flow hr,
    ← mul_assoc,inv_mul_cancel₀ hr.ne',one_mul,add_comm]
  exact hid _

theorem normalizedSolitonAxis_ricci_bound (flow : EternalRicciFlow g f) {η : ℝ}
    (hRic : ∀ x : M, 2*ricciTensor g x (potentialGradientSection g f x) (potentialGradientSection g f x) ≤ η*(metricScalarAt g x)^2)
    {r : ℝ} (hr : 0 < r) (t : ℝ) (x : M) :
    2*ricciTensor (normalizedSolitonMetric flow r hr t) x
      (normalizedSolitonAxis flow r t x) (normalizedSolitonAxis flow r t x) ≤
      η/r*(metricScalarAt (normalizedSolitonMetric flow r hr t) x)^2 := by
  rw [normalizedSolitonAxis_ricci flow hr,normalizedSolitonMetric_scalar flow hr]
  have hh := mul_le_mul_of_nonneg_left (hRic (flow.phi (r*t) x)) hr.le
  have he : η/r*(r*metricScalarAt g (flow.phi (r*t) x))^2 = r*(η*(metricScalarAt g (flow.phi (r*t) x))^2) := by
    field_simp
  rw [he]
  nlinarith only [hh]

end BryantVerification.VectorTransport
