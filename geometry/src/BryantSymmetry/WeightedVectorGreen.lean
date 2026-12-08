import BryantSymmetry.ChartEnergyIntegral
import DifferentialGeometry.Geometry.Operator.Gradient.MetricSharpSmoothness
import DifferentialGeometry.Analysis.Elliptic.ConnectionLaplacian.IntegrationByParts.CovariantTwoTensor.Basic

/-! The weighted Green identity for the vector drift operator.

For a smooth vector field `W` and a smooth vector field `Φ` with compact support,

    ∫ (⟨P W, Φ⟩ + ⟨∇W, ∇Φ⟩) exp(-f) = 0,

where `P W = Δ W - ∇_{∇f} W` is `vectorDrift` and `⟨∇W, ∇Φ⟩` is `vectorEnergyDensity`. The field
`W` is not required to have compact support. The proof is the divergence theorem for the field
`exp(-f) Y`, where `Y` is the metric dual of the one-form `X ↦ ⟨∇_X W, Φ⟩`
(`adjointGradientField`); its divergence is computed in the orthonormal frame centred at the
point, with the metric compatibility of the Levi-Civita connection. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology BigOperators

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Integral.Measure DifferentialGeometry.Integral.DivergenceTheorem
open DifferentialGeometry.Analysis.Elliptic
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
set_option maxHeartbeats 1200000

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
local notation "dvol" g => riemannianVolumeMeasure (I := model 3) (M := M) g
private local instance : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩

/-- The one-form `X ↦ ⟨∇_X W, Φ⟩`. -/
def adjointGradientForm (g : SmoothRiemannianMetric (model 3) M) (W Φ : SmoothVectorField M)
    (b : M) : TangentSpace (model 3) b →ₗ[ℝ] ℝ where
  toFun X := g.inner b ((LeviCivita g) W b X) (Φ b)
  map_add' X Y := by rw [map_add, map_add, add_apply]
  map_smul' c X := by
    rw [map_smul, map_smul, smul_apply]
    rfl

omit [SigmaCompactSpace M] in
/-- The components of the one-form in the frame of a chart are smooth on the chart domain. -/
theorem adjointGradientForm_chart_component (g : SmoothRiemannianMetric (model 3) M)
    (W Φ : SmoothVectorField M) (α : M) (j : Fin (Module.finrank ℝ (Model 3))) :
    ContMDiffOn (model 3) 𝓘(ℝ) ∞
      (fun b : M => adjointGradientForm g W Φ b
        (DifferentialGeometry.Tensor.Coordinates.chartBasisVecFiber (I := model 3) α j b))
      (chartAt (Model 3) α).source := by
  have hcov : CovariantDerivative.ContMDiffCovariantDerivative (LeviCivita g) ∞ := by
    simpa [LeviCivita] using leviCivitaConnectionOfMetric_contMDiffCovariantDerivative g
  have hbasis :=
    DifferentialGeometry.Tensor.Coordinates.chartBasisVec_contMDiffOn (I := model 3) α j
  rw [trivializationAt_baseSet_eq_chartAt_source (I := model 3) α] at hbasis
  intro x hx
  have h1 := (hcov.contMDiffAt (m := ⊤) (W.contMDiff x) (by simp)).contMDiffWithinAt
    (s := (chartAt (Model 3) α).source)
  have h3 := h1.clm_bundle_apply (hbasis x hx)
  have h4 := ContMDiffWithinAt.clm_bundle_apply₂ (E₁ := TangentSpace (model 3))
    (E₂ := TangentSpace (model 3)) (E₃ := fun _ : M => ℝ) (b := id) (ψ := fun y => g.inner y)
    (g.contMDiff x).contMDiffWithinAt h3 (Φ.contMDiff x).contMDiffWithinAt
  exact (contMDiffWithinAt_totalSpace.mp h4).2

/-- The smooth vector field `Y` with `⟨Y, X⟩ = ⟨∇_X W, Φ⟩`. -/
def adjointGradientField (g : SmoothRiemannianMetric (model 3) M)
    (W Φ : SmoothVectorField M) : SmoothVectorField M :=
  ⟨fun b => metricSharp g b (adjointGradientForm g W Φ b),
    metricSharp_contMDiff_total g fun α j => adjointGradientForm_chart_component g W Φ α j⟩

omit [SigmaCompactSpace M] in
theorem inner_adjointGradientField (g : SmoothRiemannianMetric (model 3) M)
    (W Φ : SmoothVectorField M) (b : M) (X : TangentSpace (model 3) b) :
    g.inner b (adjointGradientField g W Φ b) X = g.inner b ((LeviCivita g) W b X) (Φ b) :=
  inner_metricSharp g b _ X

omit [SigmaCompactSpace M] in
theorem adjointGradientField_compactSupport (g : SmoothRiemannianMetric (model 3) M)
    (W Φ : SmoothVectorField M)
    (hΦ : HasCompactSupport (Φ : ∀ x, TangentSpace (model 3) x)) :
    HasCompactSupport (adjointGradientField g W Φ : ∀ x, TangentSpace (model 3) x) := by
  refine hΦ.mono fun b hb => ?_
  rw [Function.mem_support] at hb ⊢
  intro h0
  apply hb
  apply metricFlatLinear_injective g b
  ext X
  rw [metricFlatLinear_apply, metricFlatLinear_apply, inner_adjointGradientField, h0]
  simp

omit [SigmaCompactSpace M] in
/-- The term of one frame field in the divergence of the adjoint field. -/
theorem adjointGradientField_frame_term (g : SmoothRiemannianMetric (model 3) M)
    (W Φ E : SmoothVectorField M) (b : M) :
    g.inner b ((LeviCivita g) (adjointGradientField g W Φ) b (E b)) (E b) =
      g.inner b ((LeviCivita g) (covariantVectorSection g W E) b (E b)) (Φ b) -
        g.inner b ((LeviCivita g) W b ((LeviCivita g) E b (E b))) (Φ b) +
        g.inner b ((LeviCivita g) W b (E b)) ((LeviCivita g) Φ b (E b)) := by
  have hfun : (fun y => g.inner y (adjointGradientField g W Φ y) (E y)) =
      fun y => g.inner y (covariantVectorSection g W E y) (Φ y) := by
    funext y
    exact inner_adjointGradientField g W Φ y (E y)
  have hm1 : mfderiv (model 3) 𝓘(ℝ) (fun y => g.inner y (adjointGradientField g W Φ y) (E y)) b
      (E b) = g.inner b ((LeviCivita g) (adjointGradientField g W Φ) b (E b)) (E b) +
        g.inner b (adjointGradientField g W Φ b) ((LeviCivita g) E b (E b)) :=
    (LeviCivita_isMetricCompatible g) (adjointGradientField g W Φ).mdifferentiableAt
      E.mdifferentiableAt (Set.mem_univ b) (E b)
  have hm2 : mfderiv (model 3) 𝓘(ℝ) (fun y => g.inner y (covariantVectorSection g W E y) (Φ y)) b
      (E b) = g.inner b ((LeviCivita g) (covariantVectorSection g W E) b (E b)) (Φ b) +
        g.inner b ((LeviCivita g) W b (E b)) ((LeviCivita g) Φ b (E b)) :=
    (LeviCivita_isMetricCompatible g) (covariantVectorSection g W E).mdifferentiableAt
      Φ.mdifferentiableAt (Set.mem_univ b) (E b)
  have hY := inner_adjointGradientField g W Φ b ((LeviCivita g) E b (E b))
  have key : g.inner b ((LeviCivita g) (adjointGradientField g W Φ) b (E b)) (E b) +
      g.inner b (adjointGradientField g W Φ b) ((LeviCivita g) E b (E b)) =
      g.inner b ((LeviCivita g) (covariantVectorSection g W E) b (E b)) (Φ b) +
        g.inner b ((LeviCivita g) W b (E b)) ((LeviCivita g) Φ b (E b)) :=
    (hm1.symm.trans (congrArg
      (fun F : M → ℝ => (mfderiv (model 3) 𝓘(ℝ) F b (E b) : ℝ)) hfun)).trans hm2
  linarith [key, hY]

omit [SigmaCompactSpace M] in
/-- **The divergence of the adjoint field.** -/
theorem divergence_adjointGradientField (g : SmoothRiemannianMetric (model 3) M)
    (W Φ : SmoothVectorField M) (b : M) :
    divergenceG g (adjointGradientField g W Φ) b =
      g.inner b (rawBundleConnLap g (LeviCivita g) W b) (Φ b) + vectorEnergyDensity g W Φ b := by
  rw [divergence_g_eq_smoothOrthoFrame_trace (I := model 3) g (adjointGradientField g W Φ) b]
  calc (∑ i : Fin (Module.finrank ℝ (Model 3)),
        g.inner b ((LeviCivita g).toFun (adjointGradientField g W Φ).toFun b
          (smoothOrthoFrame g b i b)) (smoothOrthoFrame g b i b))
      = ∑ i : Fin (Module.finrank ℝ (Model 3)),
          (g.inner b ((LeviCivita g) (covApply (LeviCivita g) (smoothOrthoFrame g b i) W) b
              (smoothOrthoFrame g b i b) -
            (LeviCivita g) W b ((LeviCivita g) (smoothOrthoFrame g b i) b
              (smoothOrthoFrame g b i b))) (Φ b) +
            g.inner b ((LeviCivita g) W b (smoothOrthoFrame g b i b))
              ((LeviCivita g) Φ b (smoothOrthoFrame g b i b))) := by
        refine Finset.sum_congr rfl fun i _ => ?_
        rw [map_sub, sub_apply]
        exact adjointGradientField_frame_term g W Φ
          ⟨smoothOrthoFrame g b i, smoothOrthoFrame_smooth g b i⟩ b
    _ = (∑ i : Fin (Module.finrank ℝ (Model 3)),
          g.inner b ((LeviCivita g) (covApply (LeviCivita g) (smoothOrthoFrame g b i) W) b
              (smoothOrthoFrame g b i b) -
            (LeviCivita g) W b ((LeviCivita g) (smoothOrthoFrame g b i) b
              (smoothOrthoFrame g b i b))) (Φ b)) +
          ∑ i : Fin (Module.finrank ℝ (Model 3)),
            g.inner b ((LeviCivita g) W b (smoothOrthoFrame g b i b))
              ((LeviCivita g) Φ b (smoothOrthoFrame g b i b)) := Finset.sum_add_distrib
    _ = _ := by
        unfold rawBundleConnLap vectorEnergyDensity
        rw [map_sum, sum_apply]

/-- **The weighted Green identity for the vector drift operator.** Only the test field has
compact support. -/
theorem weighted_vector_green (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (W Φ : SmoothVectorField M)
    (hΦ : HasCompactSupport (Φ : ∀ x, TangentSpace (model 3) x)) :
    ∫ x, (g.inner x (vectorDrift g f W x) (Φ x) + vectorEnergyDensity g W Φ x) *
      Real.exp (-f x) ∂(dvol g) = 0 := by
  have he : ContMDiff (model 3) 𝓘(ℝ, ℝ) ∞ (fun x : M => Real.exp (-f x)) :=
    Real.contDiff_exp.contMDiff.comp f.contMDiff.neg
  have hX : HasCompactSupport
      (smoothSmul (I := model 3) (fun x : M => Real.exp (-f x)) he
        (adjointGradientField g W Φ)) := by
    change HasCompactSupport ((fun x : M => Real.exp (-f x)) •
      (adjointGradientField g W Φ : ∀ x, TangentSpace (model 3) x))
    exact (adjointGradientField_compactSupport g W Φ hΦ).smul_left
  have hact (x : M) : tangentSectionAction (adjointGradientField g W Φ)
      (fun x : M => Real.exp (-f x)) x =
      -Real.exp (-f x) * tangentSectionAction (adjointGradientField g W Φ) f x := by
    have h := congrArg (fun L : TangentSpace (model 3) x →ₗ[ℝ] ℝ =>
        L (adjointGradientField g W Φ x))
      (mfderiv_exp_neg_toLinearMap (I := model 3)
        (f.contMDiff.mdifferentiableAt (by simp) :
          MDifferentiableAt (model 3) 𝓘(ℝ, ℝ) (f : M → ℝ) x))
    exact h
  have hdiv (x : M) : divergenceG g (smoothSmul (I := model 3) (fun x : M => Real.exp (-f x)) he
      (adjointGradientField g W Φ)) x =
      (g.inner x (vectorDrift g f W x) (Φ x) + vectorEnergyDensity g W Φ x) *
        Real.exp (-f x) := by
    rw [divergence_g_smoothSmul (I := model 3) g (fun x : M => Real.exp (-f x)) he
      (adjointGradientField g W Φ) x, divergence_adjointGradientField, hact x,
      tangentSectionAction_eq_inner_grad_g g f (adjointGradientField g W Φ) x, grad_g_apply,
      inner_adjointGradientField]
    unfold vectorDrift
    rw [paperPotential_gradient (g := g) (f := f) x]
    simp only [map_neg, map_add, add_apply, neg_apply]
    ring
  calc
    _ = ∫ x, divergenceG g (smoothSmul (I := model 3) (fun x : M => Real.exp (-f x)) he
          (adjointGradientField g W Φ)) x ∂(dvol g) :=
      integral_congr_ae (Eventually.of_forall fun x => (hdiv x).symm)
    _ = 0 := integral_divergence_eq_zero_of_hasCompactSupport g _ hX

/-- The drift pairing with a compactly supported test field is integrable. -/
theorem integrable_drift_pairing (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (W Φ : SmoothVectorField M)
    (hΦ : HasCompactSupport (Φ : ∀ x, TangentSpace (model 3) x)) :
    Integrable (fun x => g.inner x (vectorDrift g f W x) (Φ x) * Real.exp (-f x)) (dvol g) := by
  have hc : Continuous (fun x => g.inner x (vectorDrift g f W x) (Φ x)) := by
    have h := (Metric.contMDiff_metric_inner g (vectorDriftField g f W) Φ).continuous
    simpa only [vectorDriftField_apply] using h
  refine Continuous.integrable_of_hasCompactSupport_riemannianVolumeMeasure g
    (hc.mul (Real.continuous_exp.comp f.contMDiff.continuous.neg)) (hΦ.mono fun x hx => ?_)
  rw [Function.mem_support] at hx ⊢
  intro h0
  apply hx
  rw [h0, map_zero, zero_mul]

/-- The energy density against a compactly supported test field is integrable. -/
theorem integrable_vectorEnergyDensity_of_compact_test (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (W Φ : SmoothVectorField M)
    (hΦ : HasCompactSupport (Φ : ∀ x, TangentSpace (model 3) x)) :
    Integrable (fun x => vectorEnergyDensity g W Φ x * Real.exp (-f x)) (dvol g) :=
  Continuous.integrable_of_hasCompactSupport_riemannianVolumeMeasure g
    ((vectorEnergyDensity_continuous g f W Φ).mul
      (Real.continuous_exp.comp f.contMDiff.continuous.neg))
    (hΦ.of_isClosed_subset (isClosed_tsupport _) (weightedEnergyDensity_tsupport g f W Φ))

/-- **The energy pairing is minus the weighted pairing with the drift operator.** -/
theorem vectorEnergyPair_eq_neg_drift (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (W Φ : SmoothVectorField M)
    (hΦ : HasCompactSupport (Φ : ∀ x, TangentSpace (model 3) x)) :
    vectorEnergyPair g f W Φ =
      -∫ x, g.inner x (vectorDrift g f W x) (Φ x) * Real.exp (-f x) ∂(dvol g) := by
  have hg := weighted_vector_green g f W Φ hΦ
  have h1 := integrable_drift_pairing g f W Φ hΦ
  have h2 := integrable_vectorEnergyDensity_of_compact_test g f W Φ hΦ
  have hsplit : ∫ x, (g.inner x (vectorDrift g f W x) (Φ x) + vectorEnergyDensity g W Φ x) *
      Real.exp (-f x) ∂(dvol g) =
      (∫ x, g.inner x (vectorDrift g f W x) (Φ x) * Real.exp (-f x) ∂(dvol g)) +
        ∫ x, vectorEnergyDensity g W Φ x * Real.exp (-f x) ∂(dvol g) := by
    rw [← integral_add h1 h2]
    exact integral_congr_ae (Eventually.of_forall fun x => add_mul _ _ _)
  unfold vectorEnergyPair
  linarith

end BryantVerification.VectorTransport
