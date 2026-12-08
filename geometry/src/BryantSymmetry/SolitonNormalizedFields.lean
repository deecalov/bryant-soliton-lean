import BryantSymmetry.VectorHeatNaturality
import BryantSymmetry.VectorDriftSmooth
import BryantSymmetry.NormalizedFieldBounds
import BryantSymmetry.ProperPotential
import DifferentialGeometry.Geometry.Metric.Coordinates.InnerExpansion

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Riemannian
open DifferentialGeometry.Geometry.Curvature
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
open BryantVerification.Killing BryantVerification.EternalFlow

set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯}

def normalizedSolitonMetric (flow : EternalRicciFlow g f) (r : ℝ) (hr : 0<r) (t : ℝ) :=
  scaleMetric r⁻¹ (inv_pos.mpr hr) (flow.solution.base.metric (r*t))

def normalizedSolitonVector (flow : EternalRicciFlow g f) (r d : ℝ)
    (V : SmoothVectorField M) (t : ℝ) : SmoothVectorField M :=
  normalizedPullbackVector (flow.phi (r*t)) r⁻¹ d V

/-- The source is constructed from the actual elliptic drift of V. -/
def normalizedSolitonSource (flow : EternalRicciFlow g f) (r d : ℝ)
    (V : SmoothVectorField M) (t : ℝ) : SmoothVectorField M :=
  r • normalizedSolitonVector flow r d (vectorDriftField g f V) t

theorem normalizedSolitonVector_norm (flow : EternalRicciFlow g f)
    {r d : ℝ} (hr : 0<r) (hd : 0<d) (V : SmoothVectorField M) (t : ℝ) (x : M) :
    Real.sqrt ((normalizedSolitonMetric flow r hr t).inner x
      (normalizedSolitonVector flow r d V t x) (normalizedSolitonVector flow r d V t x))=
      metricFieldNorm g V (flow.phi (r*t) x)/d := by
  have hh := normalizedPullbackVector_norm g (flow.phi (r*t)) (inv_pos.mpr hr) hd V x
  rw [Diffeomorph.pullbackMetricCross_eq_pullbackMetric,← flow.metric_pullback] at hh
  exact hh

theorem normalizedSolitonSource_norm (flow : EternalRicciFlow g f)
    {r d : ℝ} (hr : 0<r) (hd : 0<d) (V : SmoothVectorField M) (t : ℝ) (x : M) :
    Real.sqrt ((normalizedSolitonMetric flow r hr t).inner x
      (normalizedSolitonSource flow r d V t x) (normalizedSolitonSource flow r d V t x))=
      r/d*Real.sqrt (g.inner (flow.phi (r*t) x)
        (vectorDrift g f V (flow.phi (r*t) x)) (vectorDrift g f V (flow.phi (r*t) x))) := by
  change Real.sqrt ((normalizedSolitonMetric flow r hr t).inner x
    (r • normalizedSolitonVector flow r d (vectorDriftField g f V) t x)
    (r • normalizedSolitonVector flow r d (vectorDriftField g f V) t x))=_
  rw [sqrt_inner_smul,abs_of_pos hr,normalizedSolitonVector_norm flow hr hd]
  unfold metricFieldNorm
  rw [vectorDriftField_apply]
  ring

/-- Genuine fields have a small genuine source on every common window whose
flowed points remain in the stated potential range. No source derivatives enter. -/
theorem normalizedSolitonSource_bound (flow : EternalRicciFlow g f)
    (p : M) {r d κ B : ℝ} (hr : 1≤r) (hκ : 0<κ) (hB : 0≤B)
    (hd : r^(15/32:ℝ)≤d) (V : SmoothVectorField M) (t : ℝ) (x : M)
    (hwindow : κ*r ≤ shiftedPotential f p (flow.phi (r*t) x))
    (hsource : Real.sqrt (g.inner (flow.phi (r*t) x)
      (vectorDrift g f V (flow.phi (r*t) x)) (vectorDrift g f V (flow.phi (r*t) x)))≤
        B*(shiftedPotential f p (flow.phi (r*t) x))^(-(9/16:ℝ))) :
    Real.sqrt ((normalizedSolitonMetric flow r (by linarith) t).inner x
      (normalizedSolitonSource flow r d V t x) (normalizedSolitonSource flow r d V t x))≤
      B*κ^(-(9/16:ℝ))*r^(-(1/32:ℝ)) := by
  have hr0 : 0<r := by linarith
  have hd0 : 0<d := (Real.rpow_pos_of_pos hr0 (15/32:ℝ)).trans_le hd
  rw [normalizedSolitonSource_norm flow hr0 hd0]
  exact normalized_source_bound hr hκ hwindow hd hB (Real.sqrt_nonneg _) hsource

end BryantVerification.VectorTransport
