import BryantSymmetry.Defs

/-! A checked statement of the future rigidity theorem. This file does not assert
or axiomatize that theorem. -/
noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff

namespace BryantVerification.Symmetry
open BryantVerification.UpstreamAdapter BryantVerification.GlobalRadialChart

set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Model 3) M] [IsManifold (model 3) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace (model 3) p)]
  [IsContMDiffRiemannianBundle (model 3) ∞ (Model 3) (fun p : M => TangentSpace (model 3) p)]
  [IsRiemannianManifold (model 3) M] [SigmaCompactSpace M]

/-- The quantitative symmetry/curvature data are outputs. This is a goal
definition, not a proof of rotational rigidity. -/
def RotationalConclusion (f : M → ℝ) : Prop :=
  ∃ p : M, ∃ R : RotationalIsometryFamily (N := 3) p,
    (∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
      ∀ q, f (R.rotation Q q) = f q) ∧
    0 < tensorEvaluation (riemannianRicciTensor (N := 3) p)
      (normalFrameEquiv p (Pi.single (0 : Fin 3) 1))
      (normalFrameEquiv p (Pi.single (0 : Fin 3) 1))

/-- Exact endpoint of the program, deliberately left as a proposition rather
than a theorem or an extra hypothesis accepted by any proved result. -/
def RotationalSymmetryGoal (f : C^∞⟮model 3, M; ℝ⟯) (kappa : ℝ) : Prop :=
  SteadyNoncollapsed3 (smoothMetric (N := 3) (M := M)) f kappa → RotationalConclusion (f : M → ℝ)

end BryantVerification.Symmetry
