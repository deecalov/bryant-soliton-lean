import BryantSymmetry.SublevelEnergySolution
import DifferentialGeometry.Analysis.Integration.Measure.LocalRestriction
import Mathlib.MeasureTheory.Function.L2Space

/-! A scalar L2 majorant for the mass and connection energy of an energy test.
The existing chart restriction operator can be applied to this actual L2 function. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology BigOperators RealInnerProductSpace InnerProductSpace ENNReal

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Integral.Measure DifferentialGeometry.Integral.DivergenceTheorem
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
set_option maxHeartbeats 1200000

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩
local notation "dvol" g => riemannianVolumeMeasure (I := model 3) (M := M) g

def vectorEnergyAmplitude (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (W : SmoothVectorField M) (x : M) : ℝ :=
  Real.sqrt ((g.inner x (W x) (W x) + frobeniusSqGradVector g W x) * Real.exp (-f x))

omit [SigmaCompactSpace M] in
theorem vectorEnergyAmplitude_continuous (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (W : SmoothVectorField M) :
    Continuous (vectorEnergyAmplitude g f W) :=
  Real.continuous_sqrt.comp (((Metric.contMDiff_metric_inner g W W).continuous.add
    (continuous_vector_energy g f W)).mul (Real.continuous_exp.comp f.contMDiff.continuous.neg))

omit [T2Space M] [SigmaCompactSpace M] in
theorem vectorEnergyAmplitude_compactSupport (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (W : SmoothVectorField M)
    (hW : HasCompactSupport (W : ∀ x, TangentSpace (model 3) x)) :
    HasCompactSupport (vectorEnergyAmplitude g f W) := by
  have hN : HasCompactSupport (fun x => g.inner x (W x) (W x)) := by
    apply hW.mono
    intro x hx hz
    exact hx (by simp [hz])
  exact ((hN.add (compactSupport_vector_energy g W hW)).mul_right).comp_left Real.sqrt_zero

def VectorEnergyTest.amplitudeLp {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} (W : VectorEnergyTest g f) : Lp ℝ 2 (dvol g) := by
  letI := riemannianVolumeMeasure_isFiniteMeasureOnCompacts (I := model 3) (M := M) g
  exact ((vectorEnergyAmplitude_continuous g f W.field).memLp_of_hasCompactSupport
    (vectorEnergyAmplitude_compactSupport g f W.field W.compactSupport)).toLp _

theorem VectorEnergyTest.amplitudeLp_coeFn {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} (W : VectorEnergyTest g f) :
    (W.amplitudeLp : M → ℝ) =ᵐ[dvol g] vectorEnergyAmplitude g f W.field :=
  MemLp.coeFn_toLp _

theorem VectorEnergyTest.amplitudeLp_norm_sq {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} (W : VectorEnergyTest g f) :
    ‖W.amplitudeLp‖ ^ 2 = vectorWeightedMassSq g f W.field + ‖W‖ ^ 2 := by
  rw [← real_inner_self_eq_norm_sq, L2.inner_def]
  have hNcs : HasCompactSupport (fun x => g.inner x (W.field x) (W.field x)) := by
    apply W.compactSupport.mono
    intro x hx hz
    exact hx (by simp [hz])
  have hiN : Integrable (fun x => g.inner x (W.field x) (W.field x) * Real.exp (-f x)) (dvol g) :=
    Continuous.integrable_of_hasCompactSupport_riemannianVolumeMeasure g
      ((Metric.contMDiff_metric_inner g W.field W.field).continuous.mul
        (Real.continuous_exp.comp f.contMDiff.continuous.neg)) hNcs.mul_right
  have hiD : Integrable (fun x => frobeniusSqGradVector g W.field x * Real.exp (-f x)) (dvol g) :=
    Continuous.integrable_of_hasCompactSupport_riemannianVolumeMeasure g
      ((continuous_vector_energy g f W.field).mul
        (Real.continuous_exp.comp f.contMDiff.continuous.neg))
      (compactSupport_vector_energy g W.field W.compactSupport).mul_right
  calc
    _ = ∫ x, (g.inner x (W.field x) (W.field x) + frobeniusSqGradVector g W.field x) *
        Real.exp (-f x) ∂(dvol g) := by
      apply integral_congr_ae
      filter_upwards [W.amplitudeLp_coeFn] with x hx
      rw [hx]
      change vectorEnergyAmplitude g f W.field x * vectorEnergyAmplitude g f W.field x = _
      rw [← pow_two]
      exact Real.sq_sqrt (mul_nonneg
        (add_nonneg (metric_inner_self_nonneg g x _)
          (Finset.sum_nonneg fun _ _ => metric_inner_self_nonneg g x _)) (Real.exp_pos _).le)
    _ = _ := by
      simp_rw [add_mul]
      rw [integral_add hiN hiD, VectorEnergyTest.norm_sq]
      rfl

/-- Coercivity bounds the scalar majorant by the connection-energy norm. -/
theorem steady_energy_amplitude_bound {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ} (h : SteadyNoncollapsed3 g f κ) :
    ∃ K : ℝ, 0 ≤ K ∧ ∀ W : VectorEnergyTest g f, ‖W.amplitudeLp‖ ≤ K * ‖W‖ := by
  obtain ⟨C, hC, hb⟩ := steady_energy_test_mass_bound h
  let p := 1 + 4 / C
  have hp : 0 ≤ p := by dsimp [p]; positivity
  refine ⟨Real.sqrt p, Real.sqrt_nonneg _, fun W => ?_⟩
  have hm : vectorWeightedMassSq g f W.field ≤ (4 * ‖W‖ ^ 2) / C :=
    (le_div_iff₀ hC).mpr (by simpa only [mul_comm] using hb W)
  have hs : ‖W.amplitudeLp‖ ^ 2 ≤ p * ‖W‖ ^ 2 := by
    rw [W.amplitudeLp_norm_sq]
    dsimp only [p]
    calc
      _ ≤ (4 * ‖W‖ ^ 2) / C + ‖W‖ ^ 2 := add_le_add hm le_rfl
      _ = _ := by ring
  have he : (Real.sqrt p * ‖W‖) ^ 2 = p * ‖W‖ ^ 2 := by
    rw [mul_pow, Real.sq_sqrt hp]
  exact le_of_sq_le_sq (hs.trans_eq he.symm) (mul_nonneg (Real.sqrt_nonneg _) (norm_nonneg _))

end BryantVerification.VectorTransport
