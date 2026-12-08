import BryantKappa.Static
import DifferentialGeometry.Geometry.Flow.RicciFlow.Perelman.KappaSolutions.CrossModelCurvatureTransport
import DifferentialGeometry.Geometry.Comparison.Distance.Continuity
import DifferentialGeometry.Geometry.Metric.DistancePullback
import DifferentialGeometry.Analysis.Integration.Measure.PullbackCross

/-! Spatial noncollapse is invariant under genuine diffeomorphisms. -/
noncomputable section
open Bundle Manifold Set MeasureTheory
open scoped Manifold ContDiff ENNReal

namespace BryantVerification.Kappa
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.Geometry.Riemannian
open DifferentialGeometry.Integral.Measure
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions

set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {E F H G M N : Type*}
  [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E] [CompleteSpace E]
  [NormedAddCommGroup F] [NormedSpace ℝ F] [FiniteDimensional ℝ F] [CompleteSpace F]
  [TopologicalSpace H] {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  [TopologicalSpace G] {J : ModelWithCorners ℝ F G}
  [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M] [SigmaCompactSpace M]
  [TopologicalSpace N] [ChartedSpace G N] [IsManifold J ∞ N] [T2Space N] [SigmaCompactSpace N]

private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩
private local instance : MeasurableSpace N := borel N
private local instance : BorelSpace N := ⟨rfl⟩

omit [CompleteSpace E] [CompleteSpace F] [I.Boundaryless] [SigmaCompactSpace M]
  [SigmaCompactSpace N] in
theorem metricBall_pullbackCross (g : SmoothRiemannianMetric J N) (Phi : M ≃ₘ⟮I, J⟯ N)
    (x : M) (rho : ℝ) :
    metricBall (Diffeomorph.pullbackMetricCross g Phi) x rho = Phi ⁻¹' metricBall g (Phi x) rho := by
  ext y
  simp only [metricBall, mem_ofPred_eq, mem_preimage, edistOf_pullbackMetricCross]

omit [CompleteSpace E] [CompleteSpace F] in
theorem metricBall_volume_pullbackCross (g : SmoothRiemannianMetric J N) (Phi : M ≃ₘ⟮I, J⟯ N)
    (x : M) (rho : ℝ) :
    riemannianVolumeMeasure I M (Diffeomorph.pullbackMetricCross g Phi)
        (metricBall (Diffeomorph.pullbackMetricCross g Phi) x rho) =
      riemannianVolumeMeasure J N g (metricBall g (Phi x) rho) := by
  have hmeas : MeasurableSet (metricBall (Diffeomorph.pullbackMetricCross g Phi) x rho) :=
    (isOpen_lt (continuous_riemannianEDist (Diffeomorph.pullbackMetricCross g Phi) x)
      continuous_const).measurableSet
  rw [riemannianVolumeMeasure_pullback_cross,
    Measure.map_apply Phi.symm.continuous.measurable hmeas]
  congr 1
  ext y
  simp only [metricBall, mem_preimage, mem_ofPred_eq, edistOf_pullbackMetricCross,
    Phi.apply_symm_apply]

theorem staticNoncollapsed_pullbackCross_iff
    (g : SmoothRiemannianMetric J N) (Phi : M ≃ₘ⟮I, J⟯ N)
    (hdim : Module.finrank ℝ E = Module.finrank ℝ F) (kappa : ℝ) :
    StaticNoncollapsed (Diffeomorph.pullbackMetricCross g Phi) kappa ↔ StaticNoncollapsed g kappa := by
  constructor
  · intro h y rho hrho hcontrol
    obtain ⟨x, rfl⟩ := Phi.surjective y
    have hp := h x rho hrho (by
      intro z hz
      have hmem : Phi z ∈ metricBall g (Phi x) rho := by
        rw [metricBall_pullbackCross] at hz
        exact hz
      rw [metricRmNormSq_pullbackCross g Phi z]
      exact hcontrol (Phi z) hmem)
    rw [hdim, metricBall_volume_pullbackCross] at hp
    exact hp
  · intro h x rho hrho hcontrol
    have hp := h (Phi x) rho hrho (by
      intro y hy
      obtain ⟨z, rfl⟩ := Phi.surjective y
      have hmem : z ∈ metricBall (Diffeomorph.pullbackMetricCross g Phi) x rho := by
        rw [metricBall_pullbackCross]
        exact hy
      have hc := hcontrol z hmem
      rw [metricRmNormSq_pullbackCross g Phi z] at hc
      exact hc)
    rw [hdim, metricBall_volume_pullbackCross]
    exact hp

end BryantVerification.Kappa
