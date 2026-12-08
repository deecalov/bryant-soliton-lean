import BryantSymmetry.AngularClassicalSemigroup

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

/-- Any positive waiting time suffices. The bound includes the full kernel. -/
theorem angularHeat_pointwise_after_delay
    (hdim : Module.finrank ℝ E = 2) (g : SmoothRiemannianMetric I M)
    (hRic : ∀ x v, DifferentialGeometry.Geometry.Curvature.ricciTensor g x v v = g.inner x v v)
    {δ : ℝ} (hδ : 0<δ) (hδ1 : δ≤1) :
    ∃ C : ℝ, 0≤C ∧ ∀ (t : ℝ) (_ht : δ<t) (U : TensorL2 0 1 g)
      (S : SmoothCcTensor g 0 1),
      (S : TensorL2 0 1 g) = Real.exp t • tensorHeatSemigroup g 0 1 t U →
      ∀ x, riemannianFiberNormSq g 0 1 x (S.toSection x) ≤ C ^ 2*‖U‖^2 := by
  obtain ⟨Cp,hCp,hp⟩ := hsC0_fiber_sq g 1
  let Cs := Real.exp δ*Real.sqrt (tensorSmoothingConst (2-0))*δ^(-(((2:ℝ)-0)/2))
  have hCs : 0≤Cs := by dsimp [Cs]; positivity
  refine ⟨Cp*Cs,mul_nonneg hCp hCs,?_⟩
  intro t ht U S hS x
  have hp' := hp S x
  have hindex : ((Module.finrank ℝ E/2+1:ℕ):ℝ)=2 := by rw [hdim]; norm_num
  rw [hindex,angularHeatHs_smooth_output g (show 0<t by linarith) 2 U S hS] at hp'
  have hs := angularHeatHs_uniform_smoothing hdim g hRic hδ hδ1 ht
    (a := 0) (b := 2) (by norm_num) (angularBaseH0 g U)
  rw [angularBaseH0_norm] at hs
  change ‖angularHeatHs g _ 0 2 (angularBaseH0 g U)‖≤Cs*‖U‖ at hs
  calc
    _ ≤ Cp^2*‖angularHeatHs g (show 0<t by linarith) 0 2 (angularBaseH0 g U)‖^2 := hp'
    _ ≤ Cp^2*(Cs*‖U‖)^2 := mul_le_mul_of_nonneg_left
      (pow_le_pow_left₀ (norm_nonneg _) hs 2) (sq_nonneg Cp)
    _ = _ := by ring

end BryantVerification.Angular
