import BryantSymmetry.RicciPositive
import DifferentialGeometry.Geometry.Curvature.DimensionThree.CurvatureOperator.Positivity
import DifferentialGeometry.Geometry.Curvature.DimensionThree.CurvatureOperatorNormedSpace
import DifferentialGeometry.Geometry.Curvature.DimensionThree.CurvatureOperatorRank
import DifferentialGeometry.Geometry.Curvature.DimensionThree.CurvatureOperatorEigenvalues
import DifferentialGeometry.Geometry.Curvature.DimensionThree.ExteriorRank
import DifferentialGeometry.Geometry.Flow.RicciFlow.Soliton.NonnegativeCurvature

/-! Strict positivity of the curvature operator for the nonsymmetric steady class.

Three forms of one fact, all on the R17 model and from the original input only.
1. `CurvatureOperatorPositiveAt`: the quadratic form of the curvature operator is
   positive on every nonzero bivector `∑ cᵢ vᵢ ∧ wᵢ`; in dimension three every
   bivector is simple, so this is strict sectional positivity (upstream criterion).
2. Rank three: the upstream rank trichotomy `0, 1, 3` for complete gradient
   solitons with nonnegative curvature operator; rank `0` is excluded by a strict
   sectional term, rank `1` by a Ricci null vector against strict Ricci positivity.
3. The least eigenvalue of the curvature operator is positive at every point. -/
noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff BigOperators

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Curvature.DimensionThree
open DifferentialGeometry.Geometry.Riemannian
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open DifferentialGeometry.PDE.RicciFlow.Soliton
open BryantVerification.UpstreamAdapter BryantVerification.GlobalRadialChart

set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯}

private local instance : IsManifold (model 3) 1 M := IsManifold.of_le (n := ∞) (by decide)
private local instance : IsManifold (model 3) 2 M := IsManifold.of_le (n := ∞) (by decide)

omit [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M] in
theorem model3_tangent_finrank (x : M) : Module.finrank ℝ (TangentSpace (model 3) x) = 3 := by
  change Module.finrank ℝ (Model 3) = 3
  simp [Model]

omit [T2Space M] [SigmaCompactSpace M] in
/-- Every tangent space of the R17 model contains a pair with positive Gram determinant. -/
theorem exists_plane_of_model (g : SmoothRiemannianMetric (model 3) M) (x : M) :
    ∃ a b : TangentSpace (model 3) x,
      0 < g.inner x a a * g.inner x b b - (g.inner x a b) ^ 2 := by
  obtain ⟨v, hv⟩ := (Module.finrank_pos_iff_exists_ne_zero (R := ℝ)
    (M := TangentSpace (model 3) x)).mp (by rw [model3_tangent_finrank]; norm_num)
  have hvv : 0 < g.inner x v v := g.pos x v hv
  obtain ⟨e, hON, hperp⟩ := exists_perp_pos g x v hvv
  have hn : 0 < Module.finrank ℝ (Model 3) - 1 := by simp [Model]
  refine ⟨e ⟨0, hn⟩, v, ?_⟩
  rw [hON, hperp, if_pos rfl]
  simpa using hvv

/-- Strict positivity of the curvature operator on all nonzero bivectors. -/
theorem steady_curvatureOperator_positive {kappa : ℝ} (h : SteadyNoncollapsed3 g f kappa)
    (x : M) : CurvatureOperatorPositiveAt g x :=
  (curvatureOperatorPositiveAt_iff_sectional g x (by simp [Model])).mpr
    (fun a b hab => steady_sectional_positive h x a b hab)

/-- The curvature operator has rank three at every point. -/
theorem steady_curvatureOperatorRank_eq_three {kappa : ℝ} (h : SteadyNoncollapsed3 g f kappa)
    (x : M) : metricCurvatureOperatorRankAt g x (model3_tangent_finrank x) = 3 := by
  let : ConnectedSpace M := h.connected
  obtain ⟨F, _⟩ := nonsymmetric_steady_kappa_model h
  rcases gradientRicciSoliton_metricCurvatureOperatorRankAt_trichotomy_of_nonnegative g f 0
      h.complete h.steady (by simp [Model]) (fun y => initial_operator_nonnegative F y) x
    with h0 | h1 | h3
  · exfalso
    obtain ⟨a, b, hab⟩ := exists_plane_of_model g x
    have hz := (metricCurvatureOperatorRankAt_eq_zero_iff g x (model3_tangent_finrank x)).mp h0
    have hs := steady_sectional_positive h x a b hab
    rw [metricRm04StandardAt_apply, hz] at hs
    simp at hs
  · exfalso
    obtain ⟨v, hv, hnull⟩ := DifferentialGeometry.Geometry.Curvature.DimensionThree.NormedSpace.exists_metricRicciAt_nullVector_of_metricCurvatureOperatorRankAt_eq_one
      g x (model3_tangent_finrank x) h1
    exact (steady_ricci_positive h x v hv).ne' hnull
  · exact h3

/-- The least eigenvalue of the curvature operator is positive at every point. -/
theorem steady_leastCurvatureOperatorEigenvalue_pos {kappa : ℝ}
    (h : SteadyNoncollapsed3 g f kappa) (x : M) :
    0 < leastCurvatureOperatorEigenvalueAt g x (metricAlgebraicCurvatureTensorAt g x) := by
  obtain ⟨F, _⟩ := nonsymmetric_steady_kappa_model h
  refine leastCurvatureOperatorEigenvalueAt_pos_of_image_finrank_eq_three g x
    (model3_tangent_finrank x) _ (initial_operator_nonnegative F x) ?_
  have himage := metricCurvatureOperatorRankAt_eq_curvatureOperatorImageAt_finrank g x
    (model3_tangent_finrank x)
  rw [steady_curvatureOperatorRank_eq_three h x] at himage
  exact himage.symm

end BryantVerification.Symmetry
