import BryantVerification.RadialManifoldInverse

/-! # Criticality of an invariant potential at a rotational fixed point

This assertion is intrinsic: it uses the smooth action at the tip and the
standard central reflection in its tangent representation. It does not use
a normal endpoint map or a global radial chart.
-/

namespace BryantVerification
namespace GlobalRadialChart

open scoped Manifold

set_option backward.isDefEq.respectTransparency false

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  {M : Type*} [TopologicalSpace M] [ChartedSpace E M]

/-- A smooth symmetry fixing p and acting by minus the identity on its
tangent space forces every invariant differentiable scalar to be critical
at p. The tangent representation is part of the rotational action, rather
than a criticality certificate for the scalar. -/
theorem mfderiv_potential_zero_of_reflection
    {U : M → ℝ} {rotation : M → M} {p : M}
    (hU : MDifferentiableAt 𝓘(ℝ, E) 𝓘(ℝ, ℝ) U p)
    (hrotation : MDifferentiableAt 𝓘(ℝ, E) 𝓘(ℝ, E) rotation p)
    (hfixed : rotation p = p)
    (hinvariant : ∀ q, U (rotation q) = U q)
    (htangent : (show E →L[ℝ] E from mfderiv 𝓘(ℝ, E) 𝓘(ℝ, E) rotation p) =
      -ContinuousLinearMap.id ℝ E) :
    (show E →L[ℝ] ℝ from mfderiv 𝓘(ℝ, E) 𝓘(ℝ, ℝ) U p) = 0 := by
  have hU' : MDifferentiableAt 𝓘(ℝ, E) 𝓘(ℝ, ℝ) U (rotation p) := by
    rwa [hfixed]
  have hchain := mfderiv_comp p hU' hrotation
  have heq : U ∘ rotation = U := funext hinvariant
  rw [heq, hfixed] at hchain
  change (show E →L[ℝ] ℝ from mfderiv 𝓘(ℝ, E) 𝓘(ℝ, ℝ) U p) =
    (show E →L[ℝ] ℝ from mfderiv 𝓘(ℝ, E) 𝓘(ℝ, ℝ) U p).comp
      (show E →L[ℝ] E from mfderiv 𝓘(ℝ, E) 𝓘(ℝ, E) rotation p) at hchain
  rw [htangent] at hchain
  ext v
  have hv := congrArg (fun (L : E →L[ℝ] ℝ) => L v) hchain
  simp only [ContinuousLinearMap.comp_apply, neg_apply,
    ContinuousLinearMap.id_apply, map_neg] at hv
  change (show E →L[ℝ] ℝ from mfderiv 𝓘(ℝ, E) 𝓘(ℝ, ℝ) U p) v =
    -(show E →L[ℝ] ℝ from mfderiv 𝓘(ℝ, E) 𝓘(ℝ, ℝ) U p) v at hv
  change (show E →L[ℝ] ℝ from mfderiv 𝓘(ℝ, E) 𝓘(ℝ, ℝ) U p) v = (0 : ℝ)
  linarith only [hv]

end GlobalRadialChart
end BryantVerification
