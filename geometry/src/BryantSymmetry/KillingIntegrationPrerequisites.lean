import BryantSymmetry.KillingBochner

noncomputable section
open Bundle Manifold
open scoped Manifold ContDiff BigOperators
namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.PDE.DeTurck
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry

attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

/-- Every potential-preserving map fixes the actual critical point. Neither
invertibility of the map nor a fixed-tip certificate is needed. -/
theorem potential_preserving_map_fixes_critical (h : SteadyNoncollapsed3 g f kappa)
    {p : M} (hp : mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) p = 0)
    (A : M → M) (hA : ∀ q, paperPotential f (A q) = paperPotential f q) : A p = p := by
  obtain ⟨p₀, _, hmin, huniq⟩ := steady_unique_potential_minimum h
  have hpp := huniq p hp
  subst p
  by_contra hne
  have hlt := hmin (A p₀) hne
  rw [hA] at hlt
  exact lt_irrefl _ hlt

theorem correctedRotationFlow_fixes_critical (h : SteadyNoncollapsed3 g f kappa)
    {p : M} (hp : mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) p = 0)
    (U V : SmoothVectorField M) (a : ℝ)
    (hsolve : ∀ x, vectorDrift g f V x = vectorDrift g f U x)
    (hdefect : ∀ x v w, lieDerivMetric g U x v w - lieDerivMetric g V x v w =
      a * ricciTensor g x v w) (t : ℝ) :
    correctedRotationFlow h U V a hsolve hdefect t p = p := by
  apply potential_preserving_map_fixes_critical h hp
  exact correctedRotationFlow_preserves_potential h U V a hsolve _ t

/-- All constant linear combinations of potential-preserving fields are
complete. Completeness of a basis alone would not suffice for Lie integration. -/
theorem steady_linear_combination_complete {ι : Type*} [Fintype ι]
    (h : SteadyNoncollapsed3 g f kappa) (W : ι → SmoothVectorField M)
    (hF : ∀ i, potentialAction f (W i) = 0) (c : ι → ℝ) :
    ∀ q : M, ∃ γ : ℝ → M, γ 0 = q ∧
      IsMIntegralCurve γ (∑ i, c i • W i : SmoothVectorField M) := by
  apply steady_complete_of_preserves_potential h (∑ i, c i • W i)
  apply DFunLike.ext
  intro x
  change potentialAction f (∑ i, c i • W i) x = 0
  rw [potentialAction_eq_inner g]
  have hz (i : ι) : g.inner x (W i x) (potentialGradientSection g f x) = 0 := by
    rw [← potentialAction_eq_inner g]
    exact DFunLike.congr_fun (hF i) x
  simp [ContMDiffSection.finset_sum_apply, ContMDiffSection.coe_smul, hz]

end BryantVerification.Killing
