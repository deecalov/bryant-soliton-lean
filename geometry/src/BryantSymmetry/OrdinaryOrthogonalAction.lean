import BryantSymmetry.GlobalOrthogonalAction

noncomputable section
open Bundle Manifold Set Filter Matrix
open scoped Manifold Topology ContDiff BigOperators Matrix.Norms.Operator
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 600000
namespace BryantVerification.GlobalRadialChart
open CartesianChart

variable {N : ℕ} [Nonempty (Fin N)] {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Fin N → ℝ) M] [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin N → ℝ) M]

/-- A genuine global action: the group law is contained in the monoid homomorphism.
The ambient extension records joint smooth dependence, not only smooth orbit maps. -/
structure GlobalOrthogonalIsometricAction (p : M) (f : M → ℝ) where
  hom : OrthogonalMatrices N →* Equiv.Perm M
  faithful : Function.Injective hom
  fixed : ∀ Q, hom Q p = p
  smooth : ∀ Q, ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ (hom Q)
  metric : ∀ Q, IsRiemannianMetricIsometry (N := N) (hom Q)
  potential : ∀ Q q, f (hom Q q) = f q
  continuous : Continuous (fun z : OrthogonalMatrices N × M => hom z.1 z.2)
  ambient : Matrix (Fin N) (Fin N) ℝ × M → M
  ambient_smooth : ContMDiff ((𝓘(ℝ, Matrix (Fin N) (Fin N) ℝ)).prod 𝓘(ℝ, Fin N → ℝ))
    𝓘(ℝ, Fin N → ℝ) ∞ ambient
  ambient_eq : ∀ (Q : OrthogonalMatrices N) (q : M),
    ambient ((Q : Matrix (Fin N) (Fin N) ℝ), q) = hom Q q
  tangent : ∀ Q x,
    mfderiv 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) (hom Q) p (normalFrameEquiv p x) =
      normalFrameEquiv p (orthoMap Q x)

variable [PreconnectedSpace M]

namespace RotationalIsometryFamily

/-- The original complete rotational soliton assumptions force the full O(N) group law.
This theorem starts with the ordinary rotational family; it does not assert R24 rigidity. -/
def globalOrthogonalAction_of_positive_tip {p : M} (R : RotationalIsometryFamily (N := N) p)
    {f : M → ℝ} (hsol : IsSteadyGradientRicciSoliton (N := N) f)
    (hinv : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
      ∀ q, f (R.rotation Q q) = f q)
    (hN : 3 ≤ N) (z a : Fin N) (haz : a ≠ z)
    (htip : 0 < tensorEvaluation (riemannianRicciTensor (N := N) p)
      (normalFrameEquiv p (Pi.single z 1)) (normalFrameEquiv p (Pi.single z 1))) :
    GlobalOrthogonalIsometricAction (N := N) p f := by
  let e := R.globalNormalChart hsol hinv hN z a haz
    ((R.tip_ricci_branch_iff hsol hinv hN z a haz).mp htip)
  have he (x) : e x = framedNormalMap p x := rfl
  have hrot (Q : OrthogonalMatrices N) (q : M) :
      R.rotation Q q = normalOrthogonalHom e.toEquiv Q q :=
    R.rotation_eq_normalOrthogonalHom e.toEquiv he Q q
  have hfun (Q : OrthogonalMatrices N) :
      (normalOrthogonalHom e.toEquiv Q : M → M) = R.rotation Q :=
    funext (fun q => (hrot Q q).symm)
  refine {
    hom := normalOrthogonalHom e.toEquiv
    faithful := normalOrthogonalHom_injective e.toEquiv
    fixed := ?_
    smooth := ?_
    metric := ?_
    potential := ?_
    continuous := normalOrthogonalHom_continuous e.toHomeomorph
    ambient := normalOrthogonalAmbient e
    ambient_smooth := normalOrthogonalAmbient_contMDiff e
    ambient_eq := fun _ _ => rfl
    tangent := ?_ }
  · intro Q
    rw [← hrot]
    exact R.fixed Q (orthogonalMatrices_columns Q)
  · intro Q
    rw [hfun]
    exact R.smooth Q (orthogonalMatrices_columns Q)
  · intro Q
    rw [hfun]
    exact R.metric Q (orthogonalMatrices_columns Q)
  · intro Q q
    rw [← hrot]
    exact hinv Q (orthogonalMatrices_columns Q) q
  · intro Q x
    rw [hfun]
    exact R.tangent Q (orthogonalMatrices_columns Q) x

end RotationalIsometryFamily
end BryantVerification.GlobalRadialChart
