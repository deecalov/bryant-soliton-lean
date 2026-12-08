import BryantVerification.RadialOrdinaryDirectHomothety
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

variable
  {M : Type*} [MetricSpace M] [CompleteSpace M] [PreconnectedSpace M]
  [ChartedSpace (Fin 7 → ℝ) M] [IsManifold 𝓘(ℝ, Fin 7 → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin 7 → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin 7 → ℝ) ∞ (Fin 7 → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin 7 → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin 7 → ℝ) M]
  {M' : Type*} [MetricSpace M'] [CompleteSpace M'] [PreconnectedSpace M']
  [ChartedSpace (Fin 7 → ℝ) M'] [IsManifold 𝓘(ℝ, Fin 7 → ℝ) ∞ M']
  [RiemannianBundle (fun p : M' => TangentSpace 𝓘(ℝ, Fin 7 → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin 7 → ℝ) ∞ (Fin 7 → ℝ)
    (fun p : M' => TangentSpace 𝓘(ℝ, Fin 7 → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin 7 → ℝ) M']

variable {p : M} {f : M → ℝ} (R : RotationalIsometryFamily (N := 7) p)
  (hsol : IsSteadyGradientRicciSoliton (N := 7) f)
  (hinv : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
    ∀ q, f (R.rotation Q q) = f q)
  {p' : M'} {f' : M' → ℝ} (S : RotationalIsometryFamily (N := 7) p')
  (hsol' : IsSteadyGradientRicciSoliton (N := 7) f')
  (hinv' : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
    ∀ q, f' (S.rotation Q q) = f' q)
  (z a : Fin 7) (haz : a ≠ z)
  (htip : 0 < tensorEvaluation (riemannianRicciTensor (N := 7) p)
    (normalFrameEquiv p (Pi.single z 1)) (normalFrameEquiv p (Pi.single z 1)))
  (htip' : 0 < tensorEvaluation (riemannianRicciTensor (N := 7) p')
    (normalFrameEquiv p' (Pi.single z 1)) (normalFrameEquiv p' (Pi.single z 1)))

include R hsol hinv S hsol' hinv' haz htip htip'

example : IntrinsicSolitonHomothetic (N := 7) p f p' f' :=
  ordinary_rotational_solitons_direct_unique R hsol hinv S hsol' hinv' z a haz htip htip'
    (by norm_num)

end BryantVerification.GlobalRadialChart