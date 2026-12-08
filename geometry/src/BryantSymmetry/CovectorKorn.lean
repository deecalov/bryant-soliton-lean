import BryantSymmetry.AngularOperatorEnergy
import DifferentialGeometry.Geometry.Operator.Gradient.CotangentSharpSmoothness
import DifferentialGeometry.Geometry.Metric.TensorInner.Cotangent.InverseMetricField
import DifferentialGeometry.Analysis.Spectral.Tensor.CovGrad.Metric.LoweringJetTower

noncomputable section
open Bundle Manifold Set MeasureTheory
open scoped Manifold ContDiff BigOperators
namespace BryantVerification.Angular
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.DeTurck
open DifferentialGeometry.Integral.DivergenceTheorem
open BryantVerification.Killing

set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {E H M : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [FiniteDimensional ℝ E] [NeZero (Module.finrank ℝ E)]
  [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M] [I.Boundaryless]

def sharpCovector (g : SmoothRiemannianMetric I M)
    (A : Tensor0SField (I := I) (M := M) (n := ∞) 1) : SmoothTangent (I := I) (M := M) :=
  ⟨fun x => cotangentSharp g x (A x), by
    apply cotangentSharp_gen_contMDiff_total g
    intro α j
    with_unfolding_all exact cotangentSection_chartComponent_contMDiffOn A α j⟩

omit [NeZero (Module.finrank ℝ E)] [T2Space M] [I.Boundaryless] in
theorem flat_sharpCovector (g : SmoothRiemannianMetric I M)
    (A : Tensor0SField (I := I) (M := M) (n := ∞) 1) :
    metricFlatTensor g (sharpCovector g A) = A := by
  apply DFunLike.ext
  intro x
  apply tensor0SSpace_ext 1
  intro slots
  rw [metricFlatTensor_apply]
  change g.inner x (cotangentSharp g x (A x)) (slots 0) = A x slots
  rw [cotangentSharp_inner,cotangentToDual_apply]
  congr 1
  funext i; fin_cases i; rfl

omit [NeZero (Module.finrank ℝ E)] [T2Space M] [I.Boundaryless] in
theorem sharpCovector_norm (g : SmoothRiemannianMetric I M)
    (A : Tensor0SField (I := I) (M := M) (n := ∞) 1) (x : M) :
    g.inner x (sharpCovector g A x) (sharpCovector g A x) = normSq0S g x 1 (A x) := by
  rw [normSq0S,inner0S_one_eq_cotangent,cotangentInner_eq_sharp]
  rfl

private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩

theorem covector_conformal_korn [CompactSpace M]
    (hdim : Module.finrank ℝ E = 2) (g : SmoothRiemannianMetric I M)
    (hRic : ∀ x v, ricciTensor g x v v = g.inner x v v)
    (A : Tensor0SField (I := I) (M := M) (n := ∞) 1) :
    (∫ x, normSq0S g x 2 (metricNabla0S g A x) - normSq0S g x 1 (A x)
      ∂(DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure (I := I) (M := M) g)) =
    2*∫ x, normSq0S g x 2 (conformalStrain g (sharpCovector g A) x)
      ∂(DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure (I := I) (M := M) g) := by
  have hh := integral_conformal_korn hdim g (sharpCovector g A)
  simpa only [flat_sharpCovector,hRic,sharpCovector_norm] using hh

theorem covector_angular_energy_nonnegative [CompactSpace M]
    (hdim : Module.finrank ℝ E = 2) (g : SmoothRiemannianMetric I M)
    (hRic : ∀ x v, ricciTensor g x v v = g.inner x v v)
    (A : Tensor0SField (I := I) (M := M) (n := ∞) 1) :
    0 ≤ ∫ x, normSq0S g x 2 (metricNabla0S g A x) - normSq0S g x 1 (A x)
      ∂(DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure (I := I) (M := M) g) := by
  rw [covector_conformal_korn hdim g hRic]
  exact mul_nonneg (by norm_num) (integral_nonneg fun x => normSq0S_nonneg g x 2 _)

end BryantVerification.Angular
