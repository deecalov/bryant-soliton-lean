import BryantVerification.Generated.ScalarChainAssemblyFamily

/-!
# Public capstone for the verified Bryant scalar profiles

The four numerical chain instantiations live in generated namespaces.  This
module exposes their common mathematical content through one stable predicate
and one dimension-dispatch theorem.  In particular, unlike the earlier short
`solitonBounds` API, the predicate records that its witnesses are the exact
tip-normalized scalar solution: `p` is the derivative of `h`, the physical
signs hold, and the Bryant first integral is exactly one on the positive ray.

The predicate comes in two layers.  `NormalizedBryantProfile n h p` is the
statement about a *given* pair of functions; it is what the geometric
reconstruction (`BryantSolitonData`) keeps hold of, so that the metric it
builds stays tied to the profile it was built from.
`VerifiedNormalizedBryantProfile n` is its existential closure.

This is the exact reduced scalar profile on the unit-first-integral branch.
It does not claim that the MPFI/MPFR byte-generation process runs in Lean.
-/

namespace BryantVerification

open Set Filter Topology

/-- The dimensions for which the frozen numerical chain has been
kernel-instantiated. -/
def SupportedBryantDimension (n : ℝ) : Prop :=
  n = 3 ∨ n = 4 ∨ n = 5 ∨ n = 6

/-- A readable, generated-name-free specification of the verified normalized
Bryant scalar profile, for a given pair `h, p`.

The same witnesses run from the analytic tip germ to the cigar tail, solve
the original second-order Bryant equation `familyResidual = 0` through
`h' = p`, `p' = q` and `I = 1` on the whole positive ray,
are unique on the certified interval, and satisfy its uniform quantitative
bounds. -/
def NormalizedBryantProfile (n : ℝ) (h p : ℝ → ℝ) : Prop :=
  h 0 = 1 ∧
  p 0 = normalizedTipSlope n ∧
  HasDerivAt h (normalizedTipSlope n) 0 ∧
  (∃ δ > 0, ∀ ξ ∈ Icc (0 : ℝ) δ,
    h ξ = tipAnalyticSolution n (normalizedTipSlope n) ξ) ∧
  ContinuousOn h (Ici (0 : ℝ)) ∧
  (∀ ξ, 0 < ξ → HasDerivAt h (p ξ) ξ) ∧
  (∀ ξ, 0 < ξ → ∃ q : ℝ, HasDerivAt p q ξ ∧
    familyResidual n ξ (h ξ) (p ξ) q = 0) ∧
  (∀ ξ, 0 < ξ → 0 < h ξ ∧ p ξ ≤ 0 ∧
    bryantFirstIntegral n ξ (h ξ) (p ξ) = 1) ∧
  Tendsto h atTop (nhds 0) ∧
  Tendsto (fun ξ => ξ * p ξ) atTop (nhds 0) ∧
  Tendsto (fun ξ => ξ * h ξ) atTop (nhds 1) ∧
  (∀ u v : ℝ → ℝ, ContinuousOn u (Icc (0 : ℝ) 400) →
    (∀ ξ ∈ Ioo (0 : ℝ) 400, HasDerivWithinAt u (v ξ) (Ici ξ) ξ) →
    (∀ ξ ∈ Ioo (0 : ℝ) 400, 0 < u ξ ∧ v ξ ≤ 0 ∧
      bryantFirstIntegral n ξ (u ξ) (v ξ) = 1) →
    u 0 = 1 →
    (∀ ξ ∈ Icc (0 : ℝ) 400, u ξ = h ξ) ∧
    (∀ ξ ∈ Ioo (0 : ℝ) 400, v ξ = p ξ)) ∧
  (∀ ξ ∈ Icc (0 : ℝ) 400, (1 / 500 : ℝ) ≤ h ξ) ∧
  (∀ ξ ∈ Ico (1 / 1000 : ℝ) 400,
    p ξ ≤ -(1 / 1000000 : ℝ))

/-- The existential form: some pair `h, p` is a verified normalized Bryant
profile in dimension `n`. -/
def VerifiedNormalizedBryantProfile (n : ℝ) : Prop :=
  ∃ h p : ℝ → ℝ, NormalizedBryantProfile n h p

set_option maxHeartbeats 4000000 in
/-- **One public theorem for all four certified dimensions.**

No generated definition occurs in the conclusion.  The case split merely
selects one of the four independently kernel-checked chain assemblies. -/
theorem verifiedNormalizedBryantProfile_of_supportedDimension
    {n : ℝ} (hn : SupportedBryantDimension n) :
    VerifiedNormalizedBryantProfile n := by
  change n = 3 ∨ n = 4 ∨ n = 5 ∨ n = 6 at hn
  rcases hn with h3 | h4 | h5 | h6
  · subst n
    simpa [VerifiedNormalizedBryantProfile, NormalizedBryantProfile] using
      Generated.ScalarChainAssemblyChunks.N3.solitonBounds
  · subst n
    simpa [VerifiedNormalizedBryantProfile, NormalizedBryantProfile] using
      Generated.ScalarChainAssemblyChunks.N4.solitonBounds
  · subst n
    simpa [VerifiedNormalizedBryantProfile, NormalizedBryantProfile] using
      Generated.ScalarChainAssemblyChunks.N5.solitonBounds
  · subst n
    simpa [VerifiedNormalizedBryantProfile, NormalizedBryantProfile] using
      Generated.ScalarChainAssemblyChunks.N6.solitonBounds

end BryantVerification
