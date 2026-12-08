import BryantSymmetry.AngularInteriorSmoothing
import BryantSymmetry.VectorSmoothRealization

/-! The heat output of a vector field has a bounded smooth representative.

`angularHeat_pointwise_after_delay` bounds every smooth representative of the shifted heat
output `e^t S(t) U` of an `L²` class `U` of (0,1)-tensors, but takes the representative as an
input. The rank-one smooth realization (`spectralSmoothRealizesAsSmooth_holdsVec`) supplies
it: for every `L²` class and every positive time the heat output is the class of a smooth
tensor. So a weak solution, known only through its spectral coefficients, has at each later
time a smooth representative with the uniform pointwise bound. -/
noncomputable section
open Bundle Manifold Set MeasureTheory
open scoped Manifold ContDiff RealInnerProductSpace InnerProductSpace
namespace BryantVerification.Angular
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.Analysis.Elliptic DifferentialGeometry.Integral.L2
open DifferentialGeometry.Analysis.Spectral
open DifferentialGeometry.Analysis.Parabolic.TensorHeatEquation

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {E H M : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
  [FiniteDimensional ℝ E] [NeZero (Module.finrank ℝ E)]
  [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]
  [T2Space M] [I.Boundaryless] [CompactSpace M] [SigmaCompactSpace M]

/-- **Smooth realization of the vector heat output.** -/
theorem exists_smooth_heat_output (g : SmoothRiemannianMetric I M) {t : ℝ} (ht : 0 < t)
    (U : TensorL2 0 1 g) :
    ∃ S : SmoothCcTensor g 0 1, (S : TensorL2 0 1 g) =
      DifferentialGeometry.Analysis.Spectral.tensorHeatSemigroup g 0 1 t U :=
  spectral_smooth_realization_reduction (I := I) (M := M) g 0 1
    (spectralSmoothRealizesAsSmooth_holdsVec (I := I) (M := M) g) ht U

/-- The shifted heat output `e^t S(t) U` is the class of a smooth tensor. -/
theorem exists_smooth_shifted_heat_output (g : SmoothRiemannianMetric I M) {t : ℝ} (ht : 0 < t)
    (U : TensorL2 0 1 g) :
    ∃ S : SmoothCcTensor g 0 1, (S : TensorL2 0 1 g) = Real.exp t •
      DifferentialGeometry.Analysis.Spectral.tensorHeatSemigroup g 0 1 t U := by
  obtain ⟨T, hT⟩ := exists_smooth_heat_output g ht U
  refine ⟨Real.exp t • T, ?_⟩
  rw [← hT]
  exact map_smul (SmoothCcTensor.toL2 (g := g) (r := 0) (s := 1)) (Real.exp t) T

/-- **A bounded smooth representative of the heat output after a delay.** -/
theorem angularHeat_exists_smooth_bounded
    (hdim : Module.finrank ℝ E = 2) (g : SmoothRiemannianMetric I M)
    (hRic : ∀ x v, DifferentialGeometry.Geometry.Curvature.ricciTensor g x v v = g.inner x v v)
    {δ : ℝ} (hδ : 0 < δ) (hδ1 : δ ≤ 1) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ (t : ℝ) (_ht : δ < t) (U : TensorL2 0 1 g),
      ∃ S : SmoothCcTensor g 0 1,
        (S : TensorL2 0 1 g) = Real.exp t •
          DifferentialGeometry.Analysis.Spectral.tensorHeatSemigroup g 0 1 t U ∧
        ∀ x, riemannianFiberNormSq g 0 1 x (S.toSection x) ≤ C ^ 2 * ‖U‖ ^ 2 := by
  obtain ⟨C, hC, hb⟩ := angularHeat_pointwise_after_delay hdim g hRic hδ hδ1
  refine ⟨C, hC, fun t ht U => ?_⟩
  obtain ⟨S, hS⟩ := exists_smooth_shifted_heat_output g (hδ.trans ht) U
  exact ⟨S, hS, hb t ht U S hS⟩

end BryantVerification.Angular
