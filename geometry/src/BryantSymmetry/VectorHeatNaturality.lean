import BryantSymmetry.VectorPullbackLaplacian
import DifferentialGeometry.Geometry.Connection.Laplacian.Scaling
import DifferentialGeometry.Geometry.Curvature.Metric.Scaling

noncomputable section
open Bundle Manifold
open scoped Manifold ContDiff
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature

set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E]
  [NormedAddCommGroup F] [NormedSpace ℝ F] [FiniteDimensional ℝ F] [CompleteSpace F]
  {H G : Type*} [TopologicalSpace H] [TopologicalSpace G]
  {I : ModelWithCorners ℝ E H} {J : ModelWithCorners ℝ F G}
  {M N : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M]
  [TopologicalSpace N] [ChartedSpace G N] [IsManifold J ∞ N] [T2Space N]
  [BoundarylessManifold I M] [BoundarylessManifold J N]

private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace I x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup E)
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace I x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ E)
private local instance : ∀ x : N, NormedAddCommGroup (TangentSpace J x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup F)
private local instance : ∀ x : N, NormedSpace ℝ (TangentSpace J x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ F)

def heatVector (g : SmoothRiemannianMetric I M) (V : VectorSection I M) (x : M) :
    TangentSpace I x := rawBundleConnLap g (LeviCivita g) V x+ricciSharp g x (V x)

theorem heatVector_smul (g : SmoothRiemannianMetric I M) (V : VectorSection I M)
    (a : ℝ) (x : M) : heatVector g (a • V) x=a • heatVector g V x := by
  have hc : CovariantDerivative.ContMDiffCovariantDerivative (LeviCivita g) ∞ := by
    simpa [LeviCivita] using leviCivitaConnectionOfMetric_contMDiffCovariantDerivative g
  have hV2 : ContMDiff I (I.prod 𝓘(ℝ,E)) 2 (T% (fun y => V y)) :=
    V.contMDiff.of_le (by decide)
  have hh := rawBundleConnLap_const_smul g (LeviCivita g) hc V hV2 a x
  unfold heatVector
  change rawBundleConnLap g (LeviCivita g) (fun y => a • V y) x+ricciSharp g x (a • V x)=_
  rw [hh,map_smul,smul_add]

theorem heatVector_scaleMetric
    (g : SmoothRiemannianMetric I M) (V : VectorSection I M)
    (c : ℝ) (hc : 0<c) (x : M) :
    heatVector (scaleMetric c hc g) V x=c⁻¹ • heatVector g V x := by
  have hcov : CovariantDerivative.ContMDiffCovariantDerivative (LeviCivita g) ∞ := by
    simpa [LeviCivita] using leviCivitaConnectionOfMetric_contMDiffCovariantDerivative g
  have hV2 : ContMDiffAt I (I.prod 𝓘(ℝ,E)) 2 (T% (fun y => V y)) x :=
    (V.contMDiff x).of_le (by decide)
  have he : LeviCivita (scaleMetric c hc g)=LeviCivita g := lcConn_scaleMetric c hc g
  unfold heatVector
  rw [he,rawBundleConnLap_scaleMetric c hc g (LeviCivita g)
    ((hcov.contMDiffAt (m := 1) hV2 (by norm_num)).mdifferentiableAt (by simp)),
    ricciSharp_scaleMetric,smul_add]
  rfl

theorem pullbackVector_heatVector [NeZero (Module.finrank ℝ F)]
    (g : SmoothRiemannianMetric J N) (Φ : M ≃ₘ⟮I,J⟯ N)
    (V : VectorSection J N) (x : M) :
    mfderiv I J Φ x (heatVector (Diffeomorph.pullbackMetricCross g Φ) (pullbackVector Φ V) x)=
      heatVector g V (Φ x) := by
  unfold heatVector
  rw [map_add,pullbackVector_roughLaplacian,ricciSharp_pullbackMetricCross,pullbackVector_transport]

/-- Simultaneous metric, amplitude and inverse-differential normalization of
the full operator, including its Ricci term. -/
theorem normalizedPullbackVector_heatVector [NeZero (Module.finrank ℝ F)]
    (g : SmoothRiemannianMetric J N) (Φ : M ≃ₘ⟮I,J⟯ N)
    (c : ℝ) (hc : 0<c) (d : ℝ) (V : VectorSection J N) (x : M) :
    mfderiv I J Φ x (heatVector (scaleMetric c hc (Diffeomorph.pullbackMetricCross g Φ))
      (normalizedPullbackVector Φ c d V) x)=
      ((d*Real.sqrt c)⁻¹*c⁻¹) • heatVector g V (Φ x) := by
  rw [normalizedPullbackVector,heatVector_smul,heatVector_scaleMetric,
    map_smul,map_smul,pullbackVector_heatVector,smul_smul]

end BryantVerification.VectorTransport
