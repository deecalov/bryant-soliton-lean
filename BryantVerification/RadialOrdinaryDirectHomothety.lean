import BryantVerification.RadialPresentationHomothety
import BryantVerification.RadialOrdinarySmoothRepresentative
import BryantVerification.GeometricDirectHomothety

/-! # Direct uniqueness from ordinary assumptions in every dimension N ≥ 3

No radial chart, coefficient jets, Gauss, rank, or global Ricci certificate
is supplied to these theorems. The local positive tip branch fixes only a sign.
-/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold CartesianChart
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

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

variable {p : M} {f : M → ℝ} (R : RotationalIsometryFamily (N := N) p)
  (hsol : IsSteadyGradientRicciSoliton (N := N) f)
  (hinv : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
    ∀ q, f (R.rotation Q q) = f q)
  {p' : M'} {f' : M' → ℝ} (S : RotationalIsometryFamily (N := N) p')
  (hsol' : IsSteadyGradientRicciSoliton (N := N) f')
  (hinv' : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
    ∀ q, f' (S.rotation Q q) = f' q)
  (z a : Fin N) (haz : a ≠ z)
  (htip : 0 < tensorEvaluation (riemannianRicciTensor (N := N) p)
    (normalFrameEquiv p (Pi.single z 1)) (normalFrameEquiv p (Pi.single z 1)))
  (htip' : 0 < tensorEvaluation (riemannianRicciTensor (N := N) p')
    (normalFrameEquiv p' (Pi.single z 1)) (normalFrameEquiv p' (Pi.single z 1)))

include R hsol hinv S hsol' hinv' haz htip htip'

/-- Two given ordinary complete rotational steady solitons on the positive
tip branch are homothetic in every N ≥ 3. No certified model is assumed. -/
theorem ordinary_rotational_solitons_direct_unique (hN : 3 ≤ N) :
    IntrinsicSolitonHomothetic (N := N) p f p' f' := by
  let P := R.presentation_of_positive_tip hsol hinv hN z a haz htip
  let Q := S.presentation_of_positive_tip hsol' hinv' hN z a haz htip'
  apply P.intrinsic_homothetic_of_coordinates Q
  apply P.coefficients.direct_homothetic Q.coefficients
  · exact R.regularNormalA_smooth_representative hsol hinv hN z a haz
  · exact S.regularNormalA_smooth_representative hsol' hinv' hN z a haz

end BryantVerification.GlobalRadialChart

