import BryantSymmetry.CGHSupnormModel
import BryantSymmetry.NormedCommonMetricBounds
import DifferentialGeometry.Geometry.Metric.Convergence.Naturality.PullbackCrossConvergence
import DifferentialGeometry.Geometry.Metric.Family.Pullback

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
namespace BryantVerification.CGHCoordinates
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.ParabolicLp
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) M]
  [IsManifold (𝓡 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
attribute [local instance] cghSupCharted cghSup_isManifold

def supMetric (g : SmoothRiemannianMetric (𝓡 3) M) : SmoothRiemannianMetric (model 3) M :=
  Diffeomorph.pullbackMetricCross g (cghSupEquiv M)

omit [SigmaCompactSpace M] in
theorem supMetric_smooth {D : RealTimeInterval} (g : ℝ → SmoothRiemannianMetric (𝓡 3) M)
    (hg : MetricFamilySmoothOn D g) : MetricFamilySmoothOn D (fun t => supMetric (g t)) :=
  hg.pullback g (cghSupEquiv M)

theorem supMetric_uniform_convergence
    (R : SmoothRiemannianMetric (𝓡 3) M) (G : ℕ → ℝ → SmoothRiemannianMetric (𝓡 3) M)
    (g : ℝ → SmoothRiemannianMetric (𝓡 3) M) (J : Set ℝ)
    (hconv : ∀ K : Set M, IsCompact K → ∀ r : ℕ, ∀ ε : ℝ, 0 < ε →
      ∃ N : ℕ, ∀ n ≥ N, ∀ t ∈ J, metricDerivNormSupOn K r (G n t) (g t) R < ε) :
    ∀ K : Set M, IsCompact K → ∀ r : ℕ, ∀ ε : ℝ, 0 < ε →
      ∃ N : ℕ, ∀ n ≥ N, ∀ t ∈ J,
        metricDerivNormSupOn K r (supMetric (G n t)) (supMetric (g t)) (supMetric R) < ε := by
  intro K hK r ε hε
  obtain ⟨N,hN⟩ := hconv ((cghSupEquiv M) '' K) (hK.image (cghSupEquiv M).continuous) r ε hε
  refine ⟨N,fun n hn t ht => ?_⟩
  rw [supMetric,supMetric,supMetric,metricDerivNormSupOn_pullbackCross_image]
  exact hN n hn t ht

end BryantVerification.CGHCoordinates
