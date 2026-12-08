import BryantEternalFlow

open Bundle Manifold
open scoped Manifold ContDiff Bundle

namespace BryantVerification.EternalFlow.InputChecks

open BryantVerification.UpstreamAdapter
open BryantVerification.GlobalRadialChart

attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Fin 7 → ℝ) M] [IsManifold 𝓘(ℝ, Fin 7 → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin 7 → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin 7 → ℝ) ∞ (Fin 7 → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin 7 → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin 7 → ℝ) M] [PreconnectedSpace M]

/-- The public interface in N=7 needs no flow, chart, model, SigmaCompact
or intrinsic-completeness certificate as an additional input. -/
example {p : M} (R : RotationalIsometryFamily (N := 7) p) {f : M → ℝ}
    (hsol : IsSteadyGradientRicciSoliton (N := 7) f)
    (hinv : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
      ∀ q, f (R.rotation Q q) = f q)
    (z a : Fin 7) (haz : a ≠ z)
    (htip : 0 < tensorEvaluation (riemannianRicciTensor (N := 7) p)
      (normalFrameEquiv p (Pi.single z 1)) (normalFrameEquiv p (Pi.single z 1))) :
    Nonempty (EternalRicciFlow (I := 𝓘(ℝ, Fin 7 → ℝ))
      (smoothMetric (N := 7) (M := M)) ⟨f, hsol.smooth⟩) :=
  ordinary_rotational_eternal_ricciFlow R hsol hinv (by norm_num) z a haz htip

end BryantVerification.EternalFlow.InputChecks
