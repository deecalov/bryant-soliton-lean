import BryantVerification.RadialOrdinaryCertificates

/-! # The scale-free initial branch is an ordinary tip Ricci condition

The negative radius jet is equivalent to positive Ricci on one unit tip
direction. This is a local initial-branch choice, not a global Ricci premise.
-/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold CartesianChart
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} [Nonempty (Fin N)] {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Fin N → ℝ) M] [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin N → ℝ) M]

theorem framedNormalMap_differential_zero (p : M) (v : Fin N → ℝ) :
    normalDifferential (framedNormalMap (N := N) p) 0 v = normalFrameEquiv p v := by
  rw [framedNormalMap_differential, map_zero, completeRiemannianExp_differential_zero]

namespace RotationalIsometryFamily

variable {p : M} (R : RotationalIsometryFamily (N := N) p) {f : M → ℝ}
  (hsol : IsSteadyGradientRicciSoliton (N := N) f)
  (hinv : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
    ∀ q, f (R.rotation Q q) = f q) (hN : 3 ≤ N) (z a : Fin N) (haz : a ≠ z)

include R hsol hinv hN haz

theorem tip_ricci_branch_iff :
    0 < tensorEvaluation (riemannianRicciTensor (N := N) p)
      (normalFrameEquiv p (Pi.single z 1)) (normalFrameEquiv p (Pi.single z 1)) ↔
      deriv (deriv (normalAngularRadiusProfile (N := N) p z a)) 0 < 0 := by
  have h := normalPullbackRicci_form (framedNormalMap_contMDiff (N := N) p)
    (framedNormalMap_tip_regular p).1 (Pi.single z 1) (Pi.single z 1)
  rw [framedNormalMap_zero, framedNormalMap_differential_zero] at h
  have heq : tensorEvaluation (riemannianRicciTensor (N := N) p)
      (normalFrameEquiv p (Pi.single z 1)) (normalFrameEquiv p (Pi.single z 1)) =
        cartesianRicciTensor (normalPullbackMetric (framedNormalMap (N := N) p)) 0 z z := by
    simpa [tensorEvaluation, cartesianRicciTensor, Pi.single_apply, mul_ite, ite_mul] using h.symm
  rw [heq, R.normal_ricci_tip_profile hsol hinv hN z a haz]
  have hn : -((N : ℝ) - 1) < 0 := by
    have hNr : (3 : ℝ) ≤ N := by exact_mod_cast hN
    linarith
  constructor
  · intro hpos
    have hneg : 3 / 2 * deriv (deriv (normalAngularRadiusProfile (N := N) p z a)) 0 < 0 :=
      ((mul_pos_iff.mp hpos).resolve_left (fun hp => (not_lt_of_ge hn.le) hp.1)).2
    linarith
  · intro hbranch
    exact mul_pos_of_neg_of_neg hn (by linarith)

variable [PreconnectedSpace M]

noncomputable def standardGeometry_of_positive_tip
    (htip : 0 < tensorEvaluation (riemannianRicciTensor (N := N) p)
      (normalFrameEquiv p (Pi.single z 1)) (normalFrameEquiv p (Pi.single z 1))) :
    StandardRotationalGeometry N M :=
  R.standardGeometry hsol hinv hN z a haz ((R.tip_ricci_branch_iff hsol hinv hN z a haz).mp htip)

end RotationalIsometryFamily
end BryantVerification.GlobalRadialChart
