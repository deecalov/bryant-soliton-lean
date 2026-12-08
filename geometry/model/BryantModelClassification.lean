import BryantModelMembership

/-! Existence and uniqueness up to homothety of the normalized three-dimensional Bryant soliton. -/

noncomputable section
open Bundle Manifold
open scoped Manifold ContDiff ENNReal

namespace BryantVerification.Symmetry
open DifferentialGeometry GlobalRadialChart UpstreamAdapter CartesianChart

set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

universe u

private theorem certified_metric_form (x v w : Model 3) :
    certifiedBryantMetric3.inner x v w = gCLM certifiedBryantModel3.A certifiedBryantModel3.B x v w := by
  rw [Kappa.coordinateMetric_form, certifiedBryantMetric3_coordinates, gCLM_apply]
  rfl

/-- The fixed certified model is a member of the class. Every member is obtained from
it by a global diffeomorphism, a positive length scale and a constant potential shift. -/
theorem certifiedBryantModel3_existence_and_uniqueness :
    0 < certifiedBryantKappa3 ∧
    SteadyNoncollapsed3 certifiedBryantMetric3 certifiedBryantPotential3 certifiedBryantKappa3 ∧
    ∀ {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
      [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
      (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯) (κ : ℝ),
      SteadyNoncollapsed3 g f κ →
      ∃ (a : ℝ) (ha : 0 < a) (Φ : Model 3 ≃ₘ⟮model 3, model 3⟯ M) (k : ℝ),
        DifferentialGeometry.Diffeomorph.pullbackMetricCross g Φ =
          scaleMetric (a ^ 2) (sq_pos_of_pos ha) certifiedBryantMetric3 ∧
        (∀ x y, riemannianEDistOf g (Φ x) (Φ y) =
          ENNReal.ofReal a * riemannianEDistOf certifiedBryantMetric3 x y) ∧
        ∀ x, f (Φ x) = certifiedBryantPotential3 x + k := by
  refine ⟨certifiedBryantKappa3_pos, certifiedBryantModel3_membership, ?_⟩
  intro M _ _ _ _ _ g f κ h
  let : ConnectedSpace M := h.connected
  let : TopologicalSpace.MetrizableSpace M := Manifold.metrizableSpace (model 3) M
  let : T3Space M := inferInstance
  let : RiemannianBundle (fun p : M => TangentSpace (model 3) p) := ⟨g.toRiemannianMetric⟩
  let : IsContMDiffRiemannianBundle (model 3) ∞ (Model 3) (fun p : M => TangentSpace (model 3) p) :=
    ⟨g.inner, g.contMDiff, fun _ _ _ => rfl⟩
  let : IsContinuousRiemannianBundle (Model 3) (fun p : M => TangentSpace (model 3) p) :=
    ⟨g.inner, g.contMDiff.continuous, fun _ _ _ => rfl⟩
  let : EMetricSpace M := EMetricSpace.ofRiemannianMetric (model 3) M
  let : MetricSpace M := EMetricSpace.toMetricSpace (fun x y => riemannianEDistOf_ne_top g x y)
  let : CompleteSpace M := h.complete.complete
  let : IsRiemannianManifold (model 3) M := ⟨fun _ _ => rfl⟩
  have hg : smoothMetric (N := 3) (M := M) = g := SmoothRiemannianMetric.ext_inner fun _ _ _ => rfl
  obtain ⟨p, P, a, ha, _, hform, _, k, hpotential⟩ :=
    steady_noncollapsed_homothetic_bryant (hg.symm ▸ h)
  let D := positiveDilationDiffeomorph (N := 3) a ha
  let Φ := D.trans P.chart
  have hd (x v : Model 3) :
      modelDifferential Φ x v = modelDifferential P.chart (a • x) (a • v) := by
    change modelDifferential (P.chart ∘ D) x v = _
    rw [modelDifferential_comp x (P.chart.mdifferentiable (by simp) _) (D.mdifferentiable (by simp) x),
      ContinuousLinearMap.comp_apply, positiveDilationDiffeomorph_mfderiv, positiveDilationDiffeomorph_apply]
  have hpull : DifferentialGeometry.Diffeomorph.pullbackMetricCross g Φ =
      scaleMetric (a ^ 2) (sq_pos_of_pos ha) certifiedBryantMetric3 := by
    apply SmoothRiemannianMetric.ext_inner
    intro x v w
    rw [DifferentialGeometry.Diffeomorph.pullbackMetricCross_inner, scaleMetric_inner]
    change intrinsicMetric (P.chart (a • x)) (modelDifferential Φ x v) (modelDifferential Φ x w) = _
    rw [hd, hd, P.metric, hform, certified_metric_form]
  refine ⟨a, ha, Φ, k, hpull, ?_, ?_⟩
  · intro x y
    rw [← DifferentialGeometry.Geometry.Metric.edistOf_pullbackMetricCross g Φ, hpull,
      edistOf_scale, Real.sqrt_sq ha.le]
  · intro x
    change f (P.chart (a • x)) = _
    rw [P.potential, hpotential, certifiedBryantPotential3_apply]

end BryantVerification.Symmetry

#print axioms BryantVerification.Symmetry.steady_noncollapsed_faithful_action
#print axioms BryantVerification.Symmetry.steady_noncollapsed_homothetic_bryant
#print axioms BryantVerification.Symmetry.certifiedBryantModel3_membership
#print axioms BryantVerification.Symmetry.certifiedBryantModel3_existence_and_uniqueness
