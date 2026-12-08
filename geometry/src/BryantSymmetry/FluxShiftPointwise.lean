import DifferentialGeometry.Analysis.Integration.DivergenceTheorem.Global.IntegrationByParts
import DifferentialGeometry.Geometry.Operator.Gradient.NormSquared
import DifferentialGeometry.Geometry.Operator.Laplacian.Basic

/-!
The divergence of the field `(F - c) Θ ∇F`.

With `L(u) = u ΔF + ⟨∇F, ∇u⟩`, the divergence of `u ∇F`, the product rule gives
`L((F - c) Θ) = (F - c) L(Θ) + Θ |∇F|²`.
-/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000
namespace BryantVerification.LevelGeometry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Integral.DivergenceTheorem

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]

omit [FiniteDimensional ℝ E] in
/-- The derivative of `F - c` along a field is the derivative of `F`. -/
theorem tangentSectionAction_sub_const
    (X : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯) {F : M → ℝ}
    (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F) (c : ℝ) (x : M) :
    tangentSectionAction (I := I) X (fun y => F y - c) x = tangentSectionAction (I := I) X F x := by
  have hd : HasMFDerivAt I 𝓘(ℝ, ℝ) (fun y => F y - c) x (mfderiv I 𝓘(ℝ, ℝ) F x) := by
    have h1 := (hF.mdifferentiableAt (by simp) (x := x)).hasMFDerivAt
    have h2 := hasMFDerivAt_const (I := I) (I' := 𝓘(ℝ, ℝ)) c x
    have h3 := h1.sub h2
    rw [sub_zero] at h3
    exact h3
  change (mfderiv I 𝓘(ℝ, ℝ) (fun y => F y - c) x) (X x) = (mfderiv I 𝓘(ℝ, ℝ) F x) (X x)
  rw [hd.mfderiv]
  rfl

variable [I.Boundaryless]

/-- The derivative of `F` along its gradient is the squared length of the gradient. -/
theorem tangentSectionAction_gradient_self (g : SmoothRiemannianMetric I M)
    (F : C^∞⟮I, M; ℝ⟯) (x : M) :
    tangentSectionAction (I := I) (gradG g F) F x = normGradSqFun g F x := by
  change mvfderiv I F x (gradientFun g F x) = _
  exact (inner_gradientFun g F x (gradientFun g F x)).symm

/-- `L((F - c) Θ) = (F - c) L(Θ) + Θ |∇F|²` for `L(u) = u ΔF + ⟨∇F, ∇u⟩`. -/
theorem flux_shift_pointwise (g : SmoothRiemannianMetric I M) (F : C^∞⟮I, M; ℝ⟯)
    {Θ : M → ℝ} (hΘ : ContMDiff I 𝓘(ℝ, ℝ) ∞ Θ) (c : ℝ) (x : M) :
    (F x - c) * Θ x * ΔG g F x +
        tangentSectionAction (I := I) (gradG g F) ((fun y => F y - c) * Θ) x =
      (F x - c) * (Θ x * ΔG g F x + tangentSectionAction (I := I) (gradG g F) Θ x) +
        Θ x * normGradSqFun g F x := by
  rw [tangentSectionAction_mul (I := I) (gradG g F) (F.contMDiff.sub contMDiff_const) hΘ x,
    tangentSectionAction_sub_const (gradG g F) F.contMDiff c x,
    tangentSectionAction_gradient_self g F x]
  ring

end BryantVerification.LevelGeometry
