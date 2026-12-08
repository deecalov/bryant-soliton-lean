import BryantSymmetry.KornDivergence
import DifferentialGeometry.Geometry.Metric.TensorInner.FiberMetric.Tensor0SMetricContinuity
import DifferentialGeometry.Analysis.Integration.DivergenceTheorem.Global.CompactSupport
import DifferentialGeometry.Analysis.Integration.DivergenceTheorem.Global.IntegrationByParts
import DifferentialGeometry.Geometry.Curvature.RoundSphere

noncomputable section
open Bundle Manifold Set MeasureTheory
open scoped Manifold ContDiff BigOperators
namespace BryantVerification.Angular
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.DeTurck
open DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.Integral.DivergenceTheorem DifferentialGeometry.Integral.Measure
open BryantVerification.Killing

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {E H M : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [NeZero (Module.finrank ℝ E)]
  [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] [T2Space M] [I.Boundaryless]

/-- The actual symmetric trace-free derivative in dimension two. -/
def conformalStrain (g : SmoothRiemannianMetric I M) (W : SmoothTangent (I := I) (M := M)) :
    Tensor0SField (I := I) (M := M) (n := ∞) 2 :=
  (1/2 : ℝ) • metricLieTensor g W - ((1/2 : ℝ) • divScalar g W) • metricTensorField g

omit [NeZero (Module.finrank ℝ E)] in
theorem conformalStrain_apply (g : SmoothRiemannianMetric I M)
    (W : SmoothTangent (I := I) (M := M)) (x : M) (v w : TangentSpace I x) :
    conformalStrain g W x (vec2 v w) =
      (g.inner x (LeviCivita g W x v) w + g.inner x (LeviCivita g W x w) v -
        divScalar g W x * g.inner x v w)/2 := by
  change (1/2 : ℝ)*metricLieTensor g W x (vec2 v w) -
    ((1/2 : ℝ)*(divScalar g W x))*g.inner x v w = _
  rw [metricLieTensor_apply, cartan_formula_for_lie_deriv_metric, g.symm x v]
  ring

omit [NeZero (Module.finrank ℝ E)] [T2Space M] [I.Boundaryless] in
theorem norm_sq_two_ortho (g : SmoothRiemannianMetric I M) (x : M)
    {Idx : Type*} [Fintype Idx] [DecidableEq Idx]
    (B : Module.Basis Idx ℝ (TangentSpace I x))
    (hB : ∀ i j, g.inner x (B i) (B j) = if i=j then 1 else 0)
    (A : Tensor0SSpace 2 I x) :
    normSq0S g x 2 A = ∑ i, ∑ j, (A (vec2 (B i) (B j)))^2 := by
  rw [normSq0S_two_eq_coord g x B identityInvMetric
    (metricInverseInBasis_identity_of_orthonormal g B hB)]
  have hv (i j : Idx) : (fun a : Fin 2 => if a=0 then B i else B j) = vec2 (B i) (B j) := by
    funext a; fin_cases a <;> rfl
  simp [identityInvMetric,diagonalInvMetric,hv,pow_two]

/-- Pointwise Korn identity for the genuine metric derivative and flux. -/
theorem conformal_korn_density (g : SmoothRiemannianMetric I M)
    (W : SmoothTangent (I := I) (M := M)) (x : M)
    (B : Module.Basis (Fin 2) ℝ (TangentSpace I x))
    (hB : ∀ i j, g.inner x (B i) (B j) = if i=j then 1 else 0) :
    normSq0S g x 2 (metricNabla0S g (metricFlatTensor g W) x) -
      ricciTensor g x (W x) (W x) + divergence (LeviCivita g) (kornFlux g W) x =
      2*normSq0S g x 2 (conformalStrain g W x) := by
  rw [korn_flux_divergence g W x B hB, norm_sq_two_ortho g x B hB,
    norm_sq_two_ortho g x B hB]
  simp_rw [metricNabla_flat_apply, conformalStrain_apply]
  have hd : divScalar g W x = ∑ i, g.inner x (LeviCivita g W x (B i)) (B i) := by
    exact (divergence_ortho_trace g W x B hB).trans (by simp only [metricNabla_flat_apply])
  rw [hd]
  simp only [Fin.sum_univ_two,hB]
  norm_num
  ring

private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩

/-- The genuine integrated conformal Korn identity on a closed surface. -/
theorem integral_conformal_korn [CompactSpace M]
    (hdim : Module.finrank ℝ E = 2) (g : SmoothRiemannianMetric I M)
    (W : SmoothTangent (I := I) (M := M)) :
    (∫ x, normSq0S g x 2 (metricNabla0S g (metricFlatTensor g W) x) -
      ricciTensor g x (W x) (W x) ∂(DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure (I := I) (M := M) g)) =
      2 * ∫ x, normSq0S g x 2 (conformalStrain g W x) ∂(DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure (I := I) (M := M) g) := by
  have hpoint (x : M) :
      normSq0S g x 2 (metricNabla0S g (metricFlatTensor g W) x) -
        ricciTensor g x (W x) (W x) =
      2*normSq0S g x 2 (conformalStrain g W x) - divergenceG g (kornFlux g W) x := by
    let B := (smoothOrthoFrameBasis g x).reindex (finCongr hdim)
    have hB : ∀ i j, g.inner x (B i) (B j) = if i=j then 1 else 0 := by
      intro i j
      simp only [B,Module.Basis.reindex_apply,smoothOrthoFrameBasis_apply]
      rw [smoothOrthoFrame_orthonormal_at_center]
      simp
    have hh := conformal_korn_density g W x B hB
    have hd := divergence_g_eq_leviCivita_divergence_of_isInteriorPoint g (kornFlux g W)
      (x := x) BoundarylessManifold.isInteriorPoint
    rw [← LeviCivita_eq_leviCivitaConnectionOfMetric] at hd
    rw [hd]
    linarith
  have hS : Integrable (fun x => normSq0S g x 2 (conformalStrain g W x)) (DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure (I := I) (M := M) g) :=
    (normSq0S_cont g (conformalStrain g W)).integrable_of_hasCompactSupport_riemannianVolumeMeasure
      g (HasCompactSupport.of_compactSpace _)
  have hD : Integrable (fun x => divergenceG g (kornFlux g W) x) (DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure (I := I) (M := M) g) :=
    (divergence_g_contMDiff g (kornFlux g W)).continuous.integrable_of_hasCompactSupport_riemannianVolumeMeasure
      g (HasCompactSupport.of_compactSpace _)
  rw [integral_congr_ae (Filter.Eventually.of_forall hpoint),
    integral_sub (hS.const_mul 2) hD, integral_const_mul,
    integral_divergence_eq_zero_of_compact, sub_zero]

theorem integral_angular_energy_nonneg [CompactSpace M]
    (hdim : Module.finrank ℝ E = 2) (g : SmoothRiemannianMetric I M)
    (W : SmoothTangent (I := I) (M := M)) :
    0 ≤ ∫ x, normSq0S g x 2 (metricNabla0S g (metricFlatTensor g W) x) -
      ricciTensor g x (W x) (W x) ∂(DifferentialGeometry.Integral.Measure.riemannianVolumeMeasure (I := I) (M := M) g) := by
  rw [integral_conformal_korn hdim]
  exact mul_nonneg (by norm_num) (integral_nonneg (fun x => normSq0S_nonneg g x 2 _))

end BryantVerification.Angular
