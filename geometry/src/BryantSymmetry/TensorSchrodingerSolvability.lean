import BryantSymmetry.TensorSchrodingerWeak
import BryantSymmetry.ConformalKillingFromSchrodinger
import DifferentialGeometry.Geometry.Flow.RicciFlow.Uniqueness.Forward.Energy.Inequality
import DifferentialGeometry.Analysis.Spectral.Tensor.CovGrad.Bridge.Metric
import DifferentialGeometry.Analysis.Spectral.Tensor.CovGrad.RicciDeTurck.Linearization
import DifferentialGeometry.Geometry.Metric.TensorInner.TensorRS.Pairing

/-!
# The weak tensor Schrödinger equation is solvable, and the goal of the program

On a compact boundaryless Riemannian manifold with inner-product model:

* `lowerCc g S`: the covariant two-tensor field of a smooth spectral two-tensor `S`
  (`x ↦ S(x)(1)`), with `ccLift0S g (lowerCc g S) = S` (the library's lift of the Ricci-flow
  uniqueness theory, `smoothCcTensor_ext_of_unitModel`);
* `covInner_lift`, `inner_lift_scalarSmul`, `inner_lift`: the three integrands of the weak
  equation of Part 112 for lifted tensors are `⟨∇T, ∇T'⟩`, `V ⟨T, T'⟩` and `⟨T, T'⟩` (library
  `covGradLift_eq`, `innerPt_eq_inner0S`, `l2Inner_eq_integral`);
* **`exists_weak_solution_0S`**: for every smooth `V > 0` and every smooth covariant two-tensor
  field `F` there is a smooth `T` with `∫ ⟨∇T, ∇T'⟩ + ∫ V ⟨T, T'⟩ = ∫ ⟨F, T'⟩` for every `T'`;
* **`tensorSchrodingerSolvable`**: the hypothesis `TensorSchrodingerSolvable` of Part 109 holds;
* **`rotationalSymmetryGoal`**: the goal of the program, `RotationalSymmetryGoal f kappa`, on every
  three-manifold, with no hypothesis.
-/

noncomputable section
open Bundle Manifold MeasureTheory Set Filter
open scoped Manifold Topology ContDiff ENNReal BigOperators RealInnerProductSpace InnerProductSpace
namespace BryantVerification.TensorSchrodinger
open DifferentialGeometry DifferentialGeometry.Analysis.Spectral
open DifferentialGeometry.Analysis.Parabolic.TensorHeatEquation
open DifferentialGeometry.Analysis.Parabolic.TensorSpectral
open DifferentialGeometry.Integral.Measure DifferentialGeometry.Integral.L2
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.Geometry.Operator

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [FiniteDimensional ℝ E] [NeZero (Module.finrank ℝ E)]
variable {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
variable {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]
  [CompactSpace M] [I.Boundaryless] [BoundarylessManifold I M] [T2Space M] [SigmaCompactSpace M]

private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩

/-- The covariant two-tensor field `x ↦ S(x)(1)` of a smooth spectral two-tensor. -/
def lowerCc (g : SmoothRiemannianMetric I M) (S : SmoothCcTensor g 0 2) :
    Tensor0SField (I := I) (M := M) (n := ∞) 2 :=
  ⟨fun x => (show Tensor0SSpace 0 I x →L[ℝ] Tensor0SSpace 2 I x from S.toSection x)
      (unitZeroSec (I := I) (M := M) x),
    ContMDiff.clm_bundle_apply (b := id) S.toSection.contMDiff
      (unitZeroSec (I := I) (M := M)).contMDiff⟩

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] [BoundarylessManifold I M] [SigmaCompactSpace M] in
theorem ccLift0S_lowerCc (g : SmoothRiemannianMetric I M) (S : SmoothCcTensor g 0 2) :
    ccLift0S (I := I) g (lowerCc g S) = S :=
  smoothCcTensor_ext_of_unitModel (I := I) (M := M) g fun x => by
    rw [ccLift0S_unitModel]
    rfl

omit [NeZero (Module.finrank ℝ E)] [BoundarylessManifold I M] [SigmaCompactSpace M] in
/-- The derivative pairing of lifted tensors. -/
theorem covInner_lift (g : SmoothRiemannianMetric I M)
    (T T' : Tensor0SField (I := I) (M := M) (n := ∞) 2) (x : M) :
    tensorCovDerivPointwiseInner (I := I) (M := M) g 0 2 (ccLift0S (I := I) g T)
        (ccLift0S (I := I) g T') x =
      inner0S g x 3 (metricNabla0S g T x) (metricNabla0S g T' x) := by
  rw [tensorCovDerivPointwiseInner_eq_tensorInnerPointwise_grad, covGradLift_eq, covGradLift_eq,
    innerPt_eq_inner0S, ccLift0S_unit, ccLift0S_unit]

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] [BoundarylessManifold I M] in
/-- The potential pairing of lifted tensors. -/
theorem inner_lift_scalarSmul (g : SmoothRiemannianMetric I M) (V : C^∞⟮I, M; ℝ⟯)
    (T T' : Tensor0SField (I := I) (M := M) (n := ∞) 2) :
    ⟪SmoothCcTensor.toL2 (scalarSmul (I := I) (M := M) g 0 2 V (ccLift0S (I := I) g T)),
        SmoothCcTensor.toL2 (ccLift0S (I := I) g T')⟫_ℝ =
      ∫ x, (V : M → ℝ) x * inner0S g x 2 (T x) (T' x)
        ∂(riemannianVolumeMeasure (I := I) (M := M) g) := by
  rw [inner_toL2_scalarSmul]
  refine integral_congr_ae (Eventually.of_forall fun x => ?_)
  beta_reduce
  congr 1
  change tensorInnerPointwise (I := I) (M := M) g 0 2 x
      (TensorRSSpace.toModel ((ccLift0S (I := I) g T).toSection x))
      (TensorRSSpace.toModel ((ccLift0S (I := I) g T').toSection x)) = _
  rw [innerPt_eq_inner0S, ccLift0S_unit, ccLift0S_unit]

omit [NeZero (Module.finrank ℝ E)] [I.Boundaryless] [BoundarylessManifold I M] in
/-- The `L²` pairing of lifted tensors. -/
theorem inner_lift (g : SmoothRiemannianMetric I M)
    (T T' : Tensor0SField (I := I) (M := M) (n := ∞) 2) :
    ⟪SmoothCcTensor.toL2 (ccLift0S (I := I) g T), SmoothCcTensor.toL2 (ccLift0S (I := I) g T')⟫_ℝ =
      ∫ x, inner0S g x 2 (T x) (T' x) ∂(riemannianVolumeMeasure (I := I) (M := M) g) := by
  rw [SmoothCcTensor.inner_toL2, SmoothCcTensor.inner_def, l2Inner_eq_integral]

/-- **The weak tensor Schrödinger equation is solvable**: for a smooth `V > 0` and a smooth
covariant two-tensor field `F` there is a smooth `T` with
`∫ ⟨∇T, ∇T'⟩ + ∫ V ⟨T, T'⟩ = ∫ ⟨F, T'⟩` for every smooth `T'`. -/
theorem exists_weak_solution_0S (g : SmoothRiemannianMetric I M) (V : M → ℝ)
    (hV : ContMDiff I 𝓘(ℝ, ℝ) ∞ V) (hpos : ∀ x, 0 < V x)
    (F : Tensor0SField (I := I) (M := M) (n := ∞) 2) :
    ∃ T : Tensor0SField (I := I) (M := M) (n := ∞) 2,
      ∀ T' : Tensor0SField (I := I) (M := M) (n := ∞) 2,
        ∫ x, inner0S g x 3 (metricNabla0S g T x) (metricNabla0S g T' x)
            ∂(riemannianVolumeMeasure (I := I) (M := M) g) +
          ∫ x, V x * inner0S g x 2 (T x) (T' x) ∂(riemannianVolumeMeasure (I := I) (M := M) g) =
        ∫ x, inner0S g x 2 (F x) (T' x) ∂(riemannianVolumeMeasure (I := I) (M := M) g) := by
  obtain ⟨V', rfl⟩ : ∃ V' : C^∞⟮I, M; ℝ⟯, (V' : M → ℝ) = V := ⟨⟨V, hV⟩, rfl⟩
  obtain ⟨S, hS⟩ := exists_smooth_weak_solution g V' hpos (ccLift0S (I := I) g F)
  obtain ⟨T, hT⟩ : ∃ T, ccLift0S (I := I) g T = S := ⟨lowerCc g S, ccLift0S_lowerCc g S⟩
  refine ⟨T, fun T' => ?_⟩
  have h := hS (ccLift0S (I := I) g T')
  rw [← hT, inner_lift_scalarSmul, inner_lift] at h
  have hcov : ∫ x, tensorCovDerivPointwiseInner (I := I) (M := M) g 0 2 (ccLift0S (I := I) g T)
        (ccLift0S (I := I) g T') x ∂(riemannianVolumeMeasure (I := I) (M := M) g) =
      ∫ x, inner0S g x 3 (metricNabla0S g T x) (metricNabla0S g T' x)
        ∂(riemannianVolumeMeasure (I := I) (M := M) g) :=
    integral_congr_ae (Eventually.of_forall fun x => covInner_lift g T T' x)
  rw [hcov] at h
  exact h

end BryantVerification.TensorSchrodinger

namespace BryantVerification.ConformalFields
open BryantVerification.TensorSchrodinger BryantVerification.RoundSphere

private local instance : NeZero (Module.finrank ℝ (EuclideanSpace ℝ (Fin 2))) := ⟨by simp⟩

/-- **`TensorSchrodingerSolvable` holds.** -/
theorem tensorSchrodingerSolvable : TensorSchrodingerSolvable :=
  fun γ V hV hpos F => exists_weak_solution_0S γ V hV hpos F

end BryantVerification.ConformalFields

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature
open BryantVerification.Roundness BryantVerification.UpstreamAdapter
open BryantVerification.ConformalFields
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Model 3) M] [IsManifold (model 3) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace (model 3) p)]
  [IsContMDiffRiemannianBundle (model 3) ∞ (Model 3) (fun p : M => TangentSpace (model 3) p)]
  [IsRiemannianManifold (model 3) M] [SigmaCompactSpace M]

/-- **The goal of the program**: `RotationalSymmetryGoal f kappa` on every three-manifold. -/
theorem rotationalSymmetryGoal (f : C^∞⟮model 3, M; ℝ⟯) (kappa : ℝ) :
    RotationalSymmetryGoal f kappa :=
  rotationalSymmetryGoal_of_tensorSchrodinger tensorSchrodingerSolvable f kappa

end BryantVerification.Symmetry
