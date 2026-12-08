import BryantSymmetry.DriftHeatBracket
import DifferentialGeometry.Geometry.Curvature.Naturality.Pullback.Cross
import DifferentialGeometry.Geometry.Metric.Scaling

noncomputable section
open Bundle Manifold
open scoped Manifold ContDiff
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Metric

set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E]
  [NormedAddCommGroup F] [NormedSpace ℝ F] [FiniteDimensional ℝ F] [CompleteSpace F]
  {H G : Type*} [TopologicalSpace H] [TopologicalSpace G]
  {I : ModelWithCorners ℝ E H} {J : ModelWithCorners ℝ F G}
  {M N : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]
  [TopologicalSpace N] [ChartedSpace G N] [IsManifold J ∞ N]

abbrev VectorSection (I : ModelWithCorners ℝ E H) (M : Type*)
    [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M] :=
  ContMDiffSection I E ∞ (TangentSpace I : M → Type _)

omit [FiniteDimensional ℝ E] [CompleteSpace E] [FiniteDimensional ℝ F]
  [CompleteSpace F] [IsManifold I ∞ M] [IsManifold J ∞ N] in
theorem diffeomorph_derivative_isInvertible (Φ : M ≃ₘ⟮I,J⟯ N) (x : M) :
    (mfderiv I J Φ x).IsInvertible := by
  rw [← Φ.mfderivToContinuousLinearEquiv_coe (by simp : (∞ : WithTop ℕ∞)≠0)]
  exact ContinuousLinearMap.isInvertible_equiv

/-- Actual smooth inverse-differential pullback, without a supplied transport map. -/
def pullbackVector (Φ : M ≃ₘ⟮I,J⟯ N) (V : VectorSection J N) : VectorSection I M :=
  ⟨VectorField.mpullback I J Φ V, by
    exact ContMDiff.mpullback_vectorField V.contMDiff Φ.contMDiff
      (diffeomorph_derivative_isInvertible Φ) (by simp)⟩

omit [FiniteDimensional ℝ E] [FiniteDimensional ℝ F] [CompleteSpace F] in
theorem pullbackVector_transport (Φ : M ≃ₘ⟮I,J⟯ N) (V : VectorSection J N) (x : M) :
    mfderiv I J Φ x (pullbackVector Φ V x)=V (Φ x) :=
  (diffeomorph_derivative_isInvertible Φ x).self_apply_inverse _

omit [FiniteDimensional ℝ E] [FiniteDimensional ℝ F] in
theorem pushforward_pullbackVector (Φ : M ≃ₘ⟮I,J⟯ N) (V : VectorSection J N) :
    pushFwdSectionCross Φ (pullbackVector Φ V)=V := by
  ext y
  obtain ⟨x,rfl⟩ := Φ.surjective y
  exact (pushFwdSectionCross_apply_at_image Φ (pullbackVector Φ V) x).trans
    (pullbackVector_transport Φ V x)

omit [FiniteDimensional ℝ F] [CompleteSpace F] in
theorem pullbackVector_inner [T2Space M] (g : SmoothRiemannianMetric J N)
    (Φ : M ≃ₘ⟮I,J⟯ N) (V W : VectorSection J N) (x : M) :
    (Diffeomorph.pullbackMetricCross g Φ).inner x (pullbackVector Φ V x) (pullbackVector Φ W x)=
      g.inner (Φ x) (V (Φ x)) (W (Φ x)) := by
  rw [Diffeomorph.pullbackMetricCross_inner,pullbackVector_transport,pullbackVector_transport]

theorem pullbackVector_covariance [T2Space M] (g : SmoothRiemannianMetric J N)
    (Φ : M ≃ₘ⟮I,J⟯ N) (V : VectorSection J N) (x : M) (v : TangentSpace I x) :
    mfderiv I J Φ x (LeviCivita (Diffeomorph.pullbackMetricCross g Φ) (pullbackVector Φ V) x v)=
      LeviCivita g V (Φ x) (mfderiv I J Φ x v) := by
  have hh := metricCov_pullbackCross g Φ (pullbackVector Φ V) x v
  rw [pushforward_pullbackVector] at hh
  exact hh

def normalizedPullbackVector (Φ : M ≃ₘ⟮I,J⟯ N) (c d : ℝ) (V : VectorSection J N) :
    VectorSection I M := (d*Real.sqrt c)⁻¹ • pullbackVector Φ V

omit [FiniteDimensional ℝ F] [CompleteSpace F] in
theorem normalizedPullbackVector_norm [T2Space M] (g : SmoothRiemannianMetric J N)
    (Φ : M ≃ₘ⟮I,J⟯ N) {c d : ℝ} (hc : 0<c) (hd : 0<d)
    (V : VectorSection J N) (x : M) :
    Real.sqrt ((scaleMetric c hc (Diffeomorph.pullbackMetricCross g Φ)).inner x
      (normalizedPullbackVector Φ c d V x) (normalizedPullbackVector Φ c d V x))=
      Real.sqrt (g.inner (Φ x) (V (Φ x)) (V (Φ x)))/d := by
  have hs : Real.sqrt c≠0 := (Real.sqrt_pos.mpr hc).ne'
  have he : (scaleMetric c hc (Diffeomorph.pullbackMetricCross g Φ)).inner x
      (normalizedPullbackVector Φ c d V x) (normalizedPullbackVector Φ c d V x)=
      g.inner (Φ x) (V (Φ x)) (V (Φ x))/d^2 := by
    rw [scaleMetric_inner]
    change c*(Diffeomorph.pullbackMetricCross g Φ).inner x
      ((d*Real.sqrt c)⁻¹ • pullbackVector Φ V x)
      ((d*Real.sqrt c)⁻¹ • pullbackVector Φ V x)=_
    simp only [map_smul,smul_apply,smul_eq_mul,pullbackVector_inner]
    have hh := Real.sq_sqrt hc.le
    field_simp [hd.ne',hs]
    rw [hh]
  rw [he,Real.sqrt_div,Real.sqrt_sq hd.le]
  exact metric_inner_self_nonneg g (Φ x) (V (Φ x))

end BryantVerification.VectorTransport
