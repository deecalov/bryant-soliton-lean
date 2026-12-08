import BryantSymmetry.Classification
import BryantVerification.GeometricSolitonHomothety

/-! Identification of a complete steady three-soliton with the certified radial model. -/
noncomputable section
open Bundle Manifold
open scoped Manifold ContDiff ENNReal
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

namespace BryantVerification.Symmetry
open GlobalRadialChart UpstreamAdapter CartesianChart

/-- All manifolds in the theorem are compared to this single normalized certified model. -/
noncomputable def certifiedBryantModel3 : BryantSolitonData 3 :=
  Classical.choice bryantSolitonData_dim3

variable {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Model 3) M] [IsManifold (model 3) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace (model 3) p)]
  [IsContMDiffRiemannianBundle (model 3) ∞ (Model 3) (fun p : M => TangentSpace (model 3) p)]
  [IsRiemannianManifold (model 3) M] [SigmaCompactSpace M]

theorem steady_noncollapsed_homothetic_bryant {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}
    (h : SteadyNoncollapsed3 (smoothMetric (N := 3) (M := M)) f κ) :
    ∃ (p : M) (P : NormalSolitonPresentation (N := 3) p (f : M → ℝ)),
      CartesianSolitonHomothetic 3 P.coefficients.A P.coefficients.B P.coefficients.Fp
        certifiedBryantModel3.A certifiedBryantModel3.B certifiedBryantModel3.Fp := by
  obtain ⟨p, ⟨P⟩⟩ := steady_noncollapsed_normal_presentation h
  exact ⟨p, P, P.coefficients.homothetic_model certifiedBryantModel3⟩

end BryantVerification.Symmetry

#print axioms BryantVerification.Symmetry.steady_noncollapsed_homothetic_bryant
