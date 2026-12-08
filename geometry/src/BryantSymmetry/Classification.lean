import BryantSymmetry.TensorSchrodingerSolvability
import BryantSymmetry.DirectClassification

/-! Public action, radial presentation and uniqueness theorems for steady three-solitons. -/

noncomputable section
open Bundle Manifold
open scoped Manifold ContDiff
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry
open BryantVerification.UpstreamAdapter BryantVerification.GlobalRadialChart

section
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}

/-- A faithful smooth action of the orthogonal group fixing the tip and preserving the
supplied metric and potential. Completeness for the distance induced by `g` comes from `h`. -/
theorem steady_noncollapsed_faithful_action (h : SteadyNoncollapsed3 g f κ) :
    ∃ (p : M) (A : OrthogonalMatrices 3 →* Equiv.Perm M), Function.Injective A ∧
      ∀ Q, A Q p = p ∧ (∀ x, f (A Q x) = f x) ∧ ContMDiff (model 3) (model 3) ∞ (A Q) ∧
        ∀ x (v w : TangentSpace (model 3) x),
          g.inner (A Q x) (mfderiv (model 3) (model 3) (A Q) x v)
            (mfderiv (model 3) (model 3) (A Q) x w) = g.inner x v w := by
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
  have h' : SteadyNoncollapsed3 (smoothMetric (N := 3) (M := M)) f κ := hg.symm ▸ h
  obtain ⟨p, R, hf, htip⟩ := rotationalSymmetryGoal f κ h'
  let A := R.globalOrthogonalAction_of_positive_tip
    (ChartBridge.isSteadyGradientRicciSoliton_of_library h'.steady) hf (by decide) 0 1 (by decide) htip
  exact ⟨p, A.hom, A.faithful, fun Q => ⟨A.fixed Q, A.potential Q, A.smooth Q, A.metric Q⟩⟩
end

section
variable {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Model 3) M] [IsManifold (model 3) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace (model 3) p)]
  [IsContMDiffRiemannianBundle (model 3) ∞ (Model 3) (fun p : M => TangentSpace (model 3) p)]
  [IsRiemannianManifold (model 3) M] [SigmaCompactSpace M]
variable {M' : Type*} [MetricSpace M'] [CompleteSpace M']
  [ChartedSpace (Model 3) M'] [IsManifold (model 3) ∞ M']
  [RiemannianBundle (fun p : M' => TangentSpace (model 3) p)]
  [IsContMDiffRiemannianBundle (model 3) ∞ (Model 3) (fun p : M' => TangentSpace (model 3) p)]
  [IsRiemannianManifold (model 3) M'] [SigmaCompactSpace M']

/-- Two complete noncollapsed steady three-solitons carry faithful orthogonal actions and
a pointed homothety preserving their potentials up to an additive constant. -/
theorem steady_noncollapsed_actions_and_homothety {f : C^∞⟮model 3, M; ℝ⟯} {f' : C^∞⟮model 3, M'; ℝ⟯} {k k' : ℝ}
    (h : SteadyNoncollapsed3 (smoothMetric (N := 3) (M := M)) f k)
    (h' : SteadyNoncollapsed3 (smoothMetric (N := 3) (M := M')) f' k') :
    ∃ (p : M) (p' : M'),
      Nonempty (GlobalOrthogonalIsometricAction (N := 3) p (f : M → ℝ)) ∧
      Nonempty (GlobalOrthogonalIsometricAction (N := 3) p' (f' : M' → ℝ)) ∧
      IntrinsicSolitonHomothetic (N := 3) p (f : M → ℝ) p' (f' : M' → ℝ) := by
  let : ConnectedSpace M := h.connected
  let : ConnectedSpace M' := h'.connected
  obtain ⟨p, R, hf, htip⟩ := rotationalSymmetryGoal f k h
  obtain ⟨p', R', hf', htip'⟩ := rotationalSymmetryGoal f' k' h'
  exact ⟨p, p', ordinary_actions_and_direct_unique R R'
    (ChartBridge.isSteadyGradientRicciSoliton_of_library h.steady)
    (ChartBridge.isSteadyGradientRicciSoliton_of_library h'.steady)
    hf hf' (by decide) 0 1 (by decide) htip htip'⟩

/-- The radial coordinates cover the whole manifold and recover both its metric and its potential. -/
theorem steady_noncollapsed_normal_presentation {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}
    (h : SteadyNoncollapsed3 (smoothMetric (N := 3) (M := M)) f κ) :
    ∃ p : M, Nonempty (NormalSolitonPresentation (N := 3) p (f : M → ℝ)) := by
  let : ConnectedSpace M := h.connected
  obtain ⟨p, R, hf, htip⟩ := rotationalSymmetryGoal f κ h
  exact ⟨p, ⟨R.presentation_of_positive_tip
    (ChartBridge.isSteadyGradientRicciSoliton_of_library h.steady) hf
    (by decide) 0 1 (by decide) htip⟩⟩

end
end BryantVerification.Symmetry
