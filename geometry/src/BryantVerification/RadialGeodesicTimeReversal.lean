import BryantVerification.RadialGeodesicLocality

/-! # Time reversal of affine Riemannian geodesics -/

namespace BryantVerification

open Set Filter Bundle Manifold
open scoped Topology Manifold ContDiff Bundle

theorem geodesicAcceleration_neg_velocity {N : ℕ}
    (g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ) (x v : Fin N → ℝ) :
    geodesicAcceleration g gi x (-v) = geodesicAcceleration g gi x v := by
  ext k
  simp only [geodesicAcceleration, Pi.neg_apply, mul_neg, neg_mul, neg_neg]

namespace GlobalRadialChart

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Fin N → ℝ) M]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]

theorem IsRiemannianGeodesicOn.time_reversal
    {γ : ℝ → M} {U : Set ℝ} (h : IsRiemannianGeodesicOn (N := N) γ U) :
    IsRiemannianGeodesicOn (N := N) (fun t => γ (-t)) ((fun t : ℝ => -t) ⁻¹' U) := by
  refine ⟨h.1.comp (contDiff_id.neg.contMDiff.contMDiffOn) (fun _ ht => ht), ?_⟩
  intro t ht p hp
  obtain ⟨a, b, hat, htb, hab, velocity, hv⟩ := h.2 (-t) ht p hp
  refine ⟨-b, -a, by linarith, by linarith, ?_, fun s => -velocity (-s), ?_⟩
  · intro s hs
    exact hab ⟨by linarith [hs.2], by linarith [hs.1]⟩
  · intro s hs
    have hs' : -s ∈ Ioo a b := ⟨by linarith [hs.2], by linarith [hs.1]⟩
    refine ⟨(hv (-s) hs').1, ?_, ?_⟩
    · simpa only [Function.comp_def, neg_one_smul] using
        (hv (-s) hs').2.1.scomp s (hasDerivAt_id s).neg
    · simpa only [Function.comp_def, Pi.neg_apply, neg_one_smul, neg_neg,
        geodesicAcceleration_neg_velocity] using!
        ((hv (-s) hs').2.2.scomp s (hasDerivAt_id s).neg).neg

end GlobalRadialChart
end BryantVerification
