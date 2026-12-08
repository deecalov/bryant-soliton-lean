import BryantSymmetry.HarmonicFieldCompactness

/-! The global corrector now depends only on sublevel solvability.
The compactness input of `steady_global_corrector` is discharged by the proved theorem. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
universe u

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Operator
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing

attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

/-- **The global corrector, with compactness proved and only sublevel solvability remaining.** -/
theorem steady_global_corrector_of_sublevel_solvable (h : SteadyNoncollapsed3 g f κ) :
    ∃ p₀ : M, (∀ x : M, 1 ≤ shiftedPotential f p₀ x) ∧
      ∀ (U : SmoothVectorField M) (B : ℝ), 0 ≤ B →
        (∀ x : M, Real.sqrt (g.inner x (vectorDrift g f U x) (vectorDrift g f U x)) ≤
          B * (shiftedPotential f p₀ x)^(-(9/16:ℝ))) →
        SublevelDriftSolvable g f p₀ U →
        ∃ (V : SmoothVectorField M) (K : ℝ),
          (∀ x : M, vectorDrift g f V x = vectorDrift g f U x) ∧
          ∀ x : M, metricFieldNorm g V x ≤ K * (shiftedPotential f p₀ x)^(15/32:ℝ) :=
  steady_global_corrector h (harmonicFieldCompactness g f)

end BryantVerification.VectorTransport
