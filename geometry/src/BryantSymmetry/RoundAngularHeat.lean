import BryantSymmetry.AngularPointwiseSmoothing
import BryantSymmetry.RoundSphereOscillation

noncomputable section
open Bundle Manifold MeasureTheory
open scoped Manifold ContDiff RealInnerProductSpace InnerProductSpace
namespace BryantVerification.Angular
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.PDE.RicciFlow
open DifferentialGeometry.Integral.L2
open DifferentialGeometry.Analysis.Parabolic.TensorHeatEquation
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩

abbrev roundAngularMetric := roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)

theorem roundAngular_ricci (x : SpatialNeckSphere) (v : TangentSpace (𝓡 2) x) :
    ricciTensor roundAngularMetric x v v = roundAngularMetric.inner x v v := by
  rw [ricciTensor_roundSphere]
  norm_num

/-- Conformal Korn identity for actual smooth tangent fields on the unit round sphere. -/
theorem roundAngular_korn (W : SmoothTangent (I := 𝓡 2) (M := SpatialNeckSphere)) :
    (∫ x, roundAngularMetric.inner x (angularOperator roundAngularMetric W x) (W x)
      ∂(DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) roundAngularMetric)) =
    2 * ∫ x, normSq0S roundAngularMetric x 2 (conformalStrain roundAngularMetric W x)
      ∂(DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure (I := 𝓡 2) (M := SpatialNeckSphere) roundAngularMetric) := by
  exact angular_operator_korn (by simp) roundAngularMetric roundAngular_ricci W

theorem roundAngular_spectral_lower_bound
    (i : TensorEigenIdx (I := 𝓡 2) (M := SpatialNeckSphere) roundAngularMetric 0 1) :
    1 ≤ TensorEigenIdx.lambda i :=
  angular_connection_eigenvalue_ge_one (by simp) roundAngularMetric roundAngular_ricci i

/-- Uniform smoothing on the full covector Sobolev space: no zero-mode projection. -/
theorem roundAngular_uniform_smoothing {a b : ℝ} (hab : a ≤ b) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ (t : ℝ) (ht : 1 ≤ t)
      (T : TensorHs (I := 𝓡 2) (M := SpatialNeckSphere) roundAngularMetric 0 1 a),
      ‖angularHeatHs roundAngularMetric (show 0 < t by linarith) a b T‖ ≤ C * ‖T‖ := by
  exact angularHeatHs_uniform_after_one (by simp) roundAngularMetric roundAngular_ricci hab

theorem roundAngular_zero_mode_preserved {t : ℝ} (ht : 0 < t) (a b : ℝ)
    (T : TensorHs (I := 𝓡 2) (M := SpatialNeckSphere) roundAngularMetric 0 1 a)
    (i : TensorEigenIdx (I := 𝓡 2) (M := SpatialNeckSphere) roundAngularMetric 0 1)
    (hi : TensorEigenIdx.lambda i = 1) :
    (angularHeatHs roundAngularMetric ht a b T).coeff i = T.coeff i :=
  angularHeatHs_zero_mode roundAngularMetric ht a b T i hi

theorem roundAngular_uniform_pointwise :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ (t : ℝ) (_ht : 1 ≤ t)
      (U : TensorL2 0 1 roundAngularMetric) (S : DifferentialGeometry.Integral.L2.SmoothCcTensor roundAngularMetric 0 1),
      (S : TensorL2 0 1 roundAngularMetric) = Real.exp t •
        DifferentialGeometry.Analysis.Spectral.tensorHeatSemigroup roundAngularMetric 0 1 t U →
      ∀ x, DifferentialGeometry.Analysis.Elliptic.riemannianFiberNormSq roundAngularMetric 0 1 x (S.toSection x) ≤
        C ^ 2 * ‖U‖ ^ 2 := by
  exact angularHeat_uniform_pointwise (by simp) roundAngularMetric roundAngular_ricci

end BryantVerification.Angular
