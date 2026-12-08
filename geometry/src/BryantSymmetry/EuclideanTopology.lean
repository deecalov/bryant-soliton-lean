import BryantSymmetry.ThreeModel
import DifferentialGeometry.Geometry.Comparison.Soul.PositiveEuclidean

/-! Topology of the nonsymmetric steady class: the soliton manifold is diffeomorphic
to Euclidean three-space.

R18 gives `Rm(v,w,w,v) > 0` for every pair with positive Gram determinant; linear
independence gives that determinant, so the upstream predicate
`HasPositiveSectionalCurvature` holds on the original R17 model. R17 gives
noncompactness. The upstream soul theorem for complete noncompact manifolds with
positive sectional curvature then yields a diffeomorphism onto `ℝ³`. Neither the
topology nor a soul or a critical point is an input. -/
noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry
open BryantVerification.UpstreamAdapter

attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

/-- Strict sectional positivity in the form of the upstream predicate. -/
theorem steady_hasPositiveSectionalCurvature (h : SteadyNoncollapsed3 g f kappa) :
    HasPositiveSectionalCurvature g :=
  fun x v w hvw => steady_sectional_positive h x v w (gram_determinant_pos g x v w hvw)

/-- The soliton manifold is diffeomorphic to `ℝ³`, by a diffeomorphism sending some
point to the origin. -/
theorem steady_diffeomorph_euclidean (h : SteadyNoncollapsed3 g f kappa) :
    ∃ p : M, ∃ e : M ≃ₘ⟮model 3, 𝓡 3⟯ EuclideanSpace ℝ (Fin 3), e p = 0 := by
  let _ : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩
  let _ : ConnectedSpace M := h.connected
  let _ : NoncompactSpace M := steady_noncompact h
  let _ : T2Space (TangentBundle (model 3) M) := BryantVerification.GlobalRadialChart.tangentBundle_t2Space
  let _ : TopologicalSpace.MetrizableSpace M := Manifold.metrizableSpace (model 3) M
  let _ : T3Space M := inferInstance
  let _ : Bundle.RiemannianBundle (fun z : M => TangentSpace (model 3) z) := ⟨g.toRiemannianMetric⟩
  let _ : IsContinuousRiemannianBundle (Model 3) (fun z : M => TangentSpace (model 3) z) :=
    ⟨⟨g.inner, g.contMDiff.continuous, fun _ _ _ => rfl⟩⟩
  let _ : EMetricSpace M := EMetricSpace.ofRiemannianMetric (model 3) M
  let _ : CompleteSpace M := h.complete.complete
  have hEnorm : DifferentialGeometry.Geometry.Riemannian.IsMetricNorm g :=
    fun z v => DifferentialGeometry.Geometry.Riemannian.tensor0SBundle_enorm_eq_riemannianBundle_enorm g z v
  let _ : MetricSpace M :=
    DifferentialGeometry.Geometry.Riemannian.HopfRinow.riemMetricSpace (I := model 3) (M := M)
  let _ : IsRiemannianManifold (model 3) M := ⟨fun z w => by
    rw [edist_dist, DifferentialGeometry.Geometry.Riemannian.HopfRinow.riemMetric_dist_eq (I := model 3)]
    exact ENNReal.ofReal_toReal
      (DifferentialGeometry.Geometry.Riemannian.Exponential.riemannianEDist_ne_top z w)⟩
  exact DifferentialGeometry.Geometry.Topology.exists_diffeomorph_euclidean_three_of_positiveSectionalCurvature
    g hEnorm (steady_hasPositiveSectionalCurvature h) (by simp [Model])

end BryantVerification.Symmetry
