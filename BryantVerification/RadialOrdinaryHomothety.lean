import BryantVerification.RadialPresentationHomothety

/-! # Uniqueness up to homothety from ordinary rotational soliton assumptions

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

/-- In any dimension with a certified model, the original manifolds and
their actual metric tensors are related by a smooth positive homothety. -/
theorem ordinary_rotational_solitons_homothetic (hN : 3 ≤ N) (d : BryantSolitonData N) :
    IntrinsicSolitonHomothetic (N := N) p f p' f' :=
  (R.presentation_of_positive_tip hsol hinv hN z a haz htip).homothetic
    (S.presentation_of_positive_tip hsol' hinv' hN z a haz htip') d

/-- The ordinary complete connected rotational class has a single member
up to positive homothety and addition of a potential constant, in N=3–6. -/
theorem ordinary_rotational_solitons_unique (hN : SupportedBryantDimension (N : ℝ)) :
    IntrinsicSolitonHomothetic (N := N) p f p' f' := by
  have hn : (3 : ℝ) ≤ N := by
    rcases hN with h | h | h | h <;> rw [h] <;> norm_num
  have hn' : 3 ≤ N := by exact_mod_cast hn
  exact (R.presentation_of_positive_tip hsol hinv hn' z a haz htip).unique
    (S.presentation_of_positive_tip hsol' hinv' hn' z a haz htip') hN

end BryantVerification.GlobalRadialChart
