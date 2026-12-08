import BryantKappa

open Bundle Manifold
open scoped Manifold ContDiff
namespace R16InputChecks
open BryantVerification
open DifferentialGeometry.PDE.RicciFlow.Perelman
open BryantVerification.UpstreamAdapter BryantVerification.EternalFlow BryantVerification.Kappa
open BryantVerification.GlobalRadialChart

attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Model 3) M] [IsManifold (model 3) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace (model 3) p)]
  [IsContMDiffRiemannianBundle (model 3) ∞ (Model 3) (fun p : M => TangentSpace (model 3) p)]
  [IsRiemannianManifold (model 3) M] [PreconnectedSpace M]

example {p : M} (R : RotationalIsometryFamily (N := 3) p) {f : M → ℝ}
    (hsol : IsSteadyGradientRicciSoliton (N := 3) f)
    (hinv : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
      ∀ q, f (R.rotation Q q) = f q)
    (z a : Fin 3) (haz : a ≠ z)
    (htip : 0 < tensorEvaluation (riemannianRicciTensor (N := 3) p)
      (normalFrameEquiv p (Pi.single z 1)) (normalFrameEquiv p (Pi.single z 1))) :
    ∃ F : EternalRicciFlow (smoothMetric (N := 3) (M := M)) ⟨f, hsol.smooth⟩,
      letI : SigmaCompactSpace M := F.sigmaCompact
      ∃ kappa : ℝ, 0 < kappa ∧ KappaSolution (kappa := kappa) (ancientSolution F) :=
  ordinary_rotational_kappa_model R hsol hinv z a haz htip

end R16InputChecks
