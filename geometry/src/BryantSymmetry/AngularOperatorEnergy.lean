import BryantSymmetry.ConformalKorn
import BryantSymmetry.VectorBochner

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

set_option maxHeartbeats 1800000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {E H M : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [NeZero (Module.finrank ℝ E)]
  [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M] [I.Boundaryless]

def fieldNormSquare (g : SmoothRiemannianMetric I M) (W : SmoothTangent (I := I) (M := M)) :
    C^∞⟮I,M;ℝ⟯ := ⟨fun x => g.inner x (W x) (W x), Metric.contMDiff_metric_inner g W W⟩

/-- The actual shifted rough Laplacian; zero modes are not projected out. -/
def angularOperator (g : SmoothRiemannianMetric I M) (W : SmoothTangent (I := I) (M := M))
    (x : M) : TangentSpace I x := -rawBundleConnLap g (LeviCivita g) W x - W x

theorem lowered_derivative_norm_eq (g : SmoothRiemannianMetric I M)
    (W : SmoothTangent (I := I) (M := M)) (x : M) :
    normSq0S g x 2 (metricNabla0S g (metricFlatTensor g W) x) = frobeniusSqGradVector g W x := by
  let B := smoothOrthoFrameBasis g x
  have hB : ∀ i j, g.inner x (B i) (B j) = if i=j then 1 else 0 := by
    intro i j
    simp only [B,smoothOrthoFrameBasis_apply]
    exact smoothOrthoFrame_orthonormal_at_center g x i j
  rw [norm_sq_two_ortho g x B hB]
  simp_rw [metricNabla_flat_apply]
  rw [frobeniusSqGradVector]
  simp only [B,smoothOrthoFrameBasis_apply]
  apply Finset.sum_congr rfl
  intro i _
  have hh := congrArg (fun v => g.inner x v (LeviCivita g W x (B i)))
    (B.sum_repr (LeviCivita g W x (B i)))
  simp only [map_sum,sum_apply,map_smul,smul_apply,smul_eq_mul] at hh
  simp_rw [ortho_basis_repr g x B hB, g.symm x (B _)] at hh
  simpa only [pow_two,B,smoothOrthoFrameBasis_apply] using hh

theorem field_norm_laplacian (g : SmoothRiemannianMetric I M)
    (W : SmoothTangent (I := I) (M := M)) (x : M) :
    ΔG g (fieldNormSquare g W) x =
      2*g.inner x (rawBundleConnLap g (LeviCivita g) W x) (W x) +
      2*normSq0S g x 2 (metricNabla0S g (metricFlatTensor g W) x) := by
  classical
  rw [lowered_derivative_norm_eq]
  have ht := sum_abstractHessian_smoothOrthoFrame_eq_laplacian g
    (fieldNormSquare g W).contMDiff x
  have ht' : (∑ i, abstractHessian g (fieldNormSquare g W) x
      (smoothOrthoFrame g x i x) (smoothOrthoFrame g x i x)) = ΔG g (fieldNormSquare g W) x := by
    with_unfolding_all exact ht
  rw [← ht']
  have he (i : Fin (Module.finrank ℝ E)) := abstractHessian_innerSelf_apply g W.contMDiff
    (smoothOrthoFrame_smooth g x i) (fieldNormSquare g W).contMDiff x
  change (∑ i, abstractHessian g (fun b => g.inner b (W b) (W b)) x
    (smoothOrthoFrame g x i x) (smoothOrthoFrame g x i x)) = _
  simp_rw [he]
  simp only [Finset.sum_add_distrib, ← Finset.mul_sum]
  congr 1
  simp only [rawBundleConnLap, map_sum,sum_apply,map_sub,sub_apply]

private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩

omit [NeZero (Module.finrank ℝ E)] in
theorem integral_field_norm_laplacian [CompactSpace M]
    (g : SmoothRiemannianMetric I M) (W : SmoothTangent (I := I) (M := M)) :
    (∫ x, ΔG g (fieldNormSquare g W) x
      ∂(DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure (I := I) (M := M) g)) = 0 := by
  exact integral_divergence_eq_zero_of_compact g (gradG g (fieldNormSquare g W))

/-- The quadratic form of the genuine shifted operator, including its kernel. -/
theorem angular_operator_korn [CompactSpace M]
    (hdim : Module.finrank ℝ E = 2) (g : SmoothRiemannianMetric I M)
    (hRic : ∀ x v, ricciTensor g x v v = g.inner x v v)
    (W : SmoothTangent (I := I) (M := M)) :
    (∫ x, g.inner x (angularOperator g W x) (W x)
      ∂(DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure (I := I) (M := M) g)) =
    2*∫ x, normSq0S g x 2 (conformalStrain g W x)
      ∂(DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure (I := I) (M := M) g) := by
  let μ := DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure (I := I) (M := M) g
  have hp (x : M) : g.inner x (angularOperator g W x) (W x) =
      (normSq0S g x 2 (metricNabla0S g (metricFlatTensor g W) x) - ricciTensor g x (W x) (W x)) -
        (1/2 : ℝ)*ΔG g (fieldNormSquare g W) x := by
    have hb := field_norm_laplacian g W x
    simp only [angularOperator,map_sub,map_neg,sub_apply,neg_apply,hRic]
    linarith
  have hL : Integrable (fun x => ΔG g (fieldNormSquare g W) x) μ :=
    (Δ_g_contMDiff g (fieldNormSquare g W)).continuous.integrable_of_hasCompactSupport_riemannianVolumeMeasure
      g (HasCompactSupport.of_compactSpace _)
  have hE : Integrable (fun x => normSq0S g x 2 (metricNabla0S g (metricFlatTensor g W) x) -
      ricciTensor g x (W x) (W x)) μ := by
    have hc := (normSq0S_cont g (metricNabla0S g (metricFlatTensor g W))).sub
      (fieldNormSquare g W).contMDiff.continuous
    have hh := hc.integrable_of_hasCompactSupport_riemannianVolumeMeasure g (HasCompactSupport.of_compactSpace _)
    simp only [hRic]
    with_unfolding_all exact hh
  rw [integral_congr_ae (Filter.Eventually.of_forall hp), integral_sub hE (hL.const_mul (1/2)),
    integral_const_mul, integral_field_norm_laplacian, mul_zero, sub_zero, integral_conformal_korn hdim]

theorem angular_operator_nonnegative [CompactSpace M]
    (hdim : Module.finrank ℝ E = 2) (g : SmoothRiemannianMetric I M)
    (hRic : ∀ x v, ricciTensor g x v v = g.inner x v v)
    (W : SmoothTangent (I := I) (M := M)) :
    0 ≤ ∫ x, g.inner x (angularOperator g W x) (W x)
      ∂(DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure (I := I) (M := M) g) := by
  rw [angular_operator_korn hdim g hRic]
  exact mul_nonneg (by norm_num) (integral_nonneg fun x => normSq0S_nonneg g x 2 _)

end BryantVerification.Angular
