import BryantKappa.Flow

/-! A true kappa model from the same ordinary soliton hypotheses as R15. -/
noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff

namespace BryantVerification.Kappa
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.PDE.RicciFlow.Perelman
open BryantVerification.UpstreamAdapter BryantVerification.EternalFlow
open BryantVerification.GlobalRadialChart

set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Model 3) M] [IsManifold (model 3) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace (model 3) p)]
  [IsContMDiffRiemannianBundle (model 3) ∞ (Model 3)
    (fun p : M => TangentSpace (model 3) p)]
  [IsRiemannianManifold (model 3) M] [PreconnectedSpace M]

private local instance : IsManifold (model 3) 1 M := IsManifold.of_le (n := ∞) (by decide)

/-- The volume coefficient, ancient PDE solution, completeness, curvature cone,
bounded curvature and nonflatness are all conclusions. -/
theorem ordinary_rotational_kappa_model
    {p : M} (R : RotationalIsometryFamily (N := 3) p) {f : M → ℝ}
    (hsol : IsSteadyGradientRicciSoliton (N := 3) f)
    (hinv : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
      ∀ q, f (R.rotation Q q) = f q)
    (z a : Fin 3) (haz : a ≠ z)
    (htip : 0 < tensorEvaluation (riemannianRicciTensor (N := 3) p)
      (normalFrameEquiv p (Pi.single z 1)) (normalFrameEquiv p (Pi.single z 1))) :
    ∃ F : EternalRicciFlow (smoothMetric (N := 3) (M := M)) ⟨f, hsol.smooth⟩,
      letI : SigmaCompactSpace M := F.sigmaCompact
      ∃ kappa : ℝ, 0 < kappa ∧ KappaSolution (kappa := kappa) (ancientSolution F) := by
  obtain ⟨F⟩ := ordinary_rotational_eternal_ricciFlow R hsol hinv (by norm_num) z a haz htip
  let : Nonempty M := ⟨p⟩
  let : ConnectedSpace M := { toPreconnectedSpace := inferInstance, toNonempty := inferInstance }
  let P := ordinaryPositiveRadialPresentation R hsol hinv (by norm_num) z a haz htip
  have hs := ordinary_rotational_steady_adapter R hsol hinv (by norm_num) z a haz htip
  exact ⟨F, positive_presentation_kappa_solution P hs F⟩

end BryantVerification.Kappa
