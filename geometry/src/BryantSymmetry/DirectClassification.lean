import BryantSymmetry.OrdinaryOrthogonalAction
import BryantVerification.RadialOrdinaryDirectHomothety

noncomputable section
open Bundle Manifold Set Filter Matrix
open scoped Manifold Topology ContDiff BigOperators Matrix.Norms.Operator
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 600000
namespace BryantVerification.GlobalRadialChart
open CartesianChart

variable {N : ℕ} [Nonempty (Fin N)]
  {M : Type*} [MetricSpace M] [CompleteSpace M] [PreconnectedSpace M]
  [ChartedSpace (Fin N → ℝ) M] [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin N → ℝ) M]
  {M' : Type*} [MetricSpace M'] [CompleteSpace M'] [PreconnectedSpace M']
  [ChartedSpace (Fin N → ℝ) M'] [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M']
  [RiemannianBundle (fun p : M' => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M' => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin N → ℝ) M']

namespace GlobalOrthogonalIsometricAction

def toRotations {p : M} {f : M → ℝ} (A : GlobalOrthogonalIsometricAction (N := N) p f) :
    RotationalIsometryFamily (N := N) p where
  rotation Q q := A.ambient (Q, q)
  smooth Q hQ := by
    have hh : (fun q => A.ambient (Q, q)) = A.hom (orthogonalOfColumns Q hQ) :=
      funext (fun q => A.ambient_eq (orthogonalOfColumns Q hQ) q)
    rw [hh]
    exact A.smooth _
  metric Q hQ := by
    have hh : (fun q => A.ambient (Q, q)) = A.hom (orthogonalOfColumns Q hQ) :=
      funext (fun q => A.ambient_eq (orthogonalOfColumns Q hQ) q)
    rw [hh]
    exact A.metric _
  fixed Q hQ := by
    rw [show A.ambient (Q, p) = A.hom (orthogonalOfColumns Q hQ) p from
      A.ambient_eq (orthogonalOfColumns Q hQ) p]
    exact A.fixed _
  tangent Q hQ x := by
    have hh : (fun q => A.ambient (Q, q)) = A.hom (orthogonalOfColumns Q hQ) :=
      funext (fun q => A.ambient_eq (orthogonalOfColumns Q hQ) q)
    rw [hh]
    exact A.tangent _ x

omit [Nonempty (Fin N)] [CompleteSpace M] [PreconnectedSpace M]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin N → ℝ) M] in
theorem toRotations_potential {p : M} {f : M → ℝ}
    (A : GlobalOrthogonalIsometricAction (N := N) p f)
    (Q : Matrix (Fin N) (Fin N) ℝ)
    (hQ : ∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) (q : M) :
    f (A.toRotations.rotation Q q) = f q := by
  change f (A.ambient (Q, q)) = f q
  rw [show A.ambient (Q, q) = A.hom (orthogonalOfColumns Q hQ) q from
    A.ambient_eq (orthogonalOfColumns Q hQ) q]
  exact A.potential _ q

/-- R14's direct uniqueness, now compiled in the same Lean environment as the global action. -/
theorem direct_unique {p : M} {f : M → ℝ} {p' : M'} {f' : M' → ℝ}
    (A : GlobalOrthogonalIsometricAction (N := N) p f)
    (B : GlobalOrthogonalIsometricAction (N := N) p' f')
    (hsol : IsSteadyGradientRicciSoliton (N := N) f)
    (hsol' : IsSteadyGradientRicciSoliton (N := N) f')
    (hN : 3 ≤ N) (z a : Fin N) (haz : a ≠ z)
    (htip : 0 < tensorEvaluation (riemannianRicciTensor (N := N) p)
      (normalFrameEquiv p (Pi.single z 1)) (normalFrameEquiv p (Pi.single z 1)))
    (htip' : 0 < tensorEvaluation (riemannianRicciTensor (N := N) p')
      (normalFrameEquiv p' (Pi.single z 1)) (normalFrameEquiv p' (Pi.single z 1))) :
    IntrinsicSolitonHomothetic (N := N) p f p' f' :=
  ordinary_rotational_solitons_direct_unique A.toRotations hsol A.toRotations_potential
    B.toRotations hsol' B.toRotations_potential z a haz htip htip' hN

end GlobalOrthogonalIsometricAction

/-- No action law or normal-chart certificate is an input: both genuine actions are derived. -/
theorem ordinary_actions_and_direct_unique {p : M} {f : M → ℝ} {p' : M'} {f' : M' → ℝ}
    (R : RotationalIsometryFamily (N := N) p) (S : RotationalIsometryFamily (N := N) p')
    (hsol : IsSteadyGradientRicciSoliton (N := N) f)
    (hsol' : IsSteadyGradientRicciSoliton (N := N) f')
    (hinv : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
      ∀ q, f (R.rotation Q q) = f q)
    (hinv' : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
      ∀ q, f' (S.rotation Q q) = f' q)
    (hN : 3 ≤ N) (z a : Fin N) (haz : a ≠ z)
    (htip : 0 < tensorEvaluation (riemannianRicciTensor (N := N) p)
      (normalFrameEquiv p (Pi.single z 1)) (normalFrameEquiv p (Pi.single z 1)))
    (htip' : 0 < tensorEvaluation (riemannianRicciTensor (N := N) p')
      (normalFrameEquiv p' (Pi.single z 1)) (normalFrameEquiv p' (Pi.single z 1))) :
    Nonempty (GlobalOrthogonalIsometricAction (N := N) p f) ∧
      Nonempty (GlobalOrthogonalIsometricAction (N := N) p' f') ∧
        IntrinsicSolitonHomothetic (N := N) p f p' f' := by
  let A := R.globalOrthogonalAction_of_positive_tip hsol hinv hN z a haz htip
  let B := S.globalOrthogonalAction_of_positive_tip hsol' hinv' hN z a haz htip'
  exact ⟨⟨A⟩, ⟨B⟩, A.direct_unique B hsol hsol' hN z a haz htip htip'⟩

end BryantVerification.GlobalRadialChart
