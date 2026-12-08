import BryantEternalFlow.Completeness
import BryantEternalFlow.Steady
import BryantUpstreamAdapter.Rotational
import Mathlib.Topology.Compactness.SigmaCompact

/-! # Eternal Ricci flow from the original ordinary rotational geometry -/

noncomputable section
open Bundle Manifold Set
open scoped Manifold ContDiff Bundle Topology

namespace BryantVerification.EternalFlow

open BryantVerification.UpstreamAdapter
open BryantVerification.GlobalRadialChart
open DifferentialGeometry

set_option backward.isDefEq.respectTransparency false

attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {N : ℕ} [Nonempty (Fin N)] {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Fin N → ℝ) M] [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin N → ℝ) M] [PreconnectedSpace M]

omit [Nonempty (Fin N)] [CompleteSpace M] [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin N → ℝ) M] [PreconnectedSpace M] in
theorem sigmaCompact_of_global_chart
    (Φ : (Fin N → ℝ) ≃ₘ⟮𝓘(ℝ, Fin N → ℝ), 𝓘(ℝ, Fin N → ℝ)⟯ M) : SigmaCompactSpace M := by
  have h := isSigmaCompact_range Φ.continuous
  have hsurj : Function.Surjective (Φ : (Fin N → ℝ) → M) := Φ.surjective
  rw [Set.range_eq_univ.mpr hsurj] at h
  exact isSigmaCompact_univ_iff.mp h

/-- No intrinsic completeness certificate, global flow, radial chart or PDE
certificate is supplied. They are all obtained from the original geometry. -/
theorem ordinary_rotational_eternal_ricciFlow
    {p : M} (R : RotationalIsometryFamily (N := N) p) {f : M → ℝ}
    (hsol : IsSteadyGradientRicciSoliton (N := N) f)
    (hinv : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
      ∀ q, f (R.rotation Q q) = f q)
    (hN : 3 ≤ N) (z a : Fin N) (haz : a ≠ z)
    (htip : 0 < tensorEvaluation (riemannianRicciTensor (N := N) p)
      (normalFrameEquiv p (Pi.single z 1)) (normalFrameEquiv p (Pi.single z 1))) :
    Nonempty (EternalRicciFlow (I := 𝓘(ℝ, Fin N → ℝ))
      (smoothMetric (N := N) (M := M)) ⟨f, hsol.smooth⟩) := by
  have hbranch := (R.tip_ricci_branch_iff hsol hinv hN z a haz).mp htip
  let Φ := R.globalNormalChart hsol hinv hN z a haz hbranch
  let : SigmaCompactSpace M := sigmaCompact_of_global_chart Φ
  let : Nonempty M := ⟨p⟩
  let : ConnectedSpace M := { toPreconnectedSpace := inferInstance, toNonempty := inferInstance }
  let : T2Space (TangentBundle 𝓘(ℝ, Fin N → ℝ) M) := tangentBundle_t2Space
  have hs := ordinary_rotational_steady_adapter R hsol hinv hN z a haz htip
  exact ⟨steadyEternalRicciFlow (smoothMetric (N := N) (M := M)) ⟨f, hsol.smooth⟩
    (smoothMetric_complete (N := N) (M := M)) hs⟩

end BryantVerification.EternalFlow
