import BryantSymmetry.HeatHessianOffDiagonal
import BryantSymmetry.HeatHessianL2Operator
import Mathlib.MeasureTheory.Function.LpSpace.Indicator

noncomputable section
open MeasureTheory Set Filter Real
open scoped Topology ContDiff
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
  [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V] [Nontrivial V]

def spaceTimeHessian (v w : V) (z : WithLp 2 (ℝ × V)) : ℝ :=
  heatD2 z.fst v w z.snd

omit [Nontrivial V] in
@[fun_prop]
theorem spaceTimeHessian_measurable (v w : V) : Measurable (spaceTimeHessian v w) := by
  unfold spaceTimeHessian heatD2 baseD2 baseHeat baseHeatMass heatScale
  fun_prop

omit [Nontrivial V] in
theorem compactRealSource_memLp (g : WithLp 2 (ℝ × V) → ℝ) (hg : Continuous g)
    (hc : HasCompactSupport g) : MemLp (fun z => (g z : ℂ)) 2 volume := by
  have hcg : HasCompactSupport (fun z => (g z : ℂ)) :=
    hc.comp_left (map_zero Complex.ofRealCLM)
  exact (Complex.continuous_ofReal.comp hg).memLp_of_hasCompactSupport hcg

theorem heatHessian_test_integrable (v w : V) (g : WithLp 2 (ℝ × V) → ℝ)
    (hg : ContDiff ℝ ∞ g) (hc : HasCompactSupport g) (z : WithLp 2 (ℝ × V))
    (hz : z ∉ tsupport g) :
    Integrable (fun p => spaceTimeHessian v w (z-p)*g p) volume := by
  let f : ℝ × V → ℝ := fun p => g (WithLp.toLp 2 p)
  have hf : ContDiff ℝ ∞ f := hg.comp (WithLp.prodContinuousLinearEquiv 2 ℝ ℝ V).symm.contDiff
  have hfc : HasCompactSupport f := hc.comp_homeomorph (WithLp.homeomorphProd 2 ℝ V).symm
  have hsupport : tsupport f ⊆ (WithLp.toLp 2) ⁻¹' tsupport g := by
    apply closure_minimal _ ((isClosed_tsupport g).preimage
      (WithLp.prodContinuousLinearEquiv 2 ℝ ℝ V).symm.continuous)
    intro p hp
    exact subset_tsupport g hp
  have hzf : z.ofLp ∉ tsupport f := fun h => hz (hsupport h)
  rw [← (WithLp.volume_preserving_toLp (U := ℝ) (V := V)).integrable_comp_emb
    (MeasurableEquiv.toLp 2 (ℝ × V)).measurableEmbedding,Measure.volume_eq_prod]
  exact heatHessian_off_diagonal_integrable v w f hf hfc z.ofLp hzf

/-- The actual test-source representation in the Hilbert space-time
coordinates used by the L2 operator, with an ordinary joint integral. -/
theorem heatHessianL2_test_source (v w : V) (g : WithLp 2 (ℝ × V) → ℝ)
    (hg : ContDiff ℝ ∞ g) (hc : HasCompactSupport g) :
    ∀ᵐ z : WithLp 2 (ℝ × V) ∂volume, z ∉ tsupport g →
      Integrable (fun p => spaceTimeHessian v w (z-p)*g p) volume ∧
      heatHessL2 v w ((compactRealSource_memLp g hg.continuous hc).toLp
        (fun p => (g p : ℂ))) z=
        ∫ p : WithLp 2 (ℝ × V), ((spaceTimeHessian v w (z-p)*g p : ℝ) : ℂ) := by
  let f : ℝ × V → ℝ := fun p => g (WithLp.toLp 2 p)
  have hf : ContDiff ℝ ∞ f := hg.comp (WithLp.prodContinuousLinearEquiv 2 ℝ ℝ V).symm.contDiff
  have hfc : HasCompactSupport f := hc.comp_homeomorph (WithLp.homeomorphProd 2 ℝ V).symm
  have hin : (compactHeatSource f hf hfc).toLp 2=
      (compactRealSource_memLp g hg.continuous hc).toLp (fun p => (g p : ℂ)) := by
    apply Lp.ext
    filter_upwards [(compactHeatSource f hf hfc).coeFn_toLp 2,
      (compactRealSource_memLp g hg.continuous hc).coeFn_toLp] with z hl hr
    rw [hl,hr]
    rfl
  have hsupport : tsupport f ⊆ (WithLp.toLp 2) ⁻¹' tsupport g := by
    apply closure_minimal _ ((isClosed_tsupport g).preimage
      (WithLp.prodContinuousLinearEquiv 2 ℝ ℝ V).symm.continuous)
    intro p hp
    exact subset_tsupport g hp
  filter_upwards [heatHessianL2_off_diagonal v w f hf hfc] with z hz
  intro hzg
  have hzf : z.ofLp ∉ tsupport f := fun h => hzg (hsupport h)
  obtain ⟨hi,he⟩ := hz hzf
  have hE : Integrable (fun p => spaceTimeHessian v w (z-p)*g p) volume := by
    rw [← (WithLp.volume_preserving_toLp (U := ℝ) (V := V)).integrable_comp_emb
      (MeasurableEquiv.toLp 2 (ℝ × V)).measurableEmbedding,Measure.volume_eq_prod]
    exact hi
  refine ⟨hE,?_⟩
  rw [← hin,he]
  rw [← (WithLp.volume_preserving_toLp (U := ℝ) (V := V)).integral_comp
    (MeasurableEquiv.toLp 2 (ℝ × V)).measurableEmbedding,Measure.volume_eq_prod]
  rfl

end BryantVerification.ParabolicLp
