import BryantSymmetry.DampedHessianKernel
import BryantSymmetry.HeatPotentialDamping
import BryantSymmetry.HeatHessianDampingLimit
import Mathlib.MeasureTheory.Function.ConvergenceInMeasure

noncomputable section
open Complex MeasureTheory Real Filter Set
open scoped ContDiff Topology
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
  [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V] [Nontrivial V]

omit [Nontrivial V] in
theorem hessian_slice_eq_heat_source (v w x : V) (s tau : ℝ)
    (f : ℝ × V → ℝ) (hf : ContDiff ℝ ∞ f) (hc : HasCompactSupport f) :
    (∫ y : V, ((heatD2 tau v w (x-y)*f (s,y) : ℝ) : ℂ))=
      ∫ y : V, (heatKernel tau (x-y) : ℂ)*
        spaceSecondSchwartz v w (compactHeatSource f hf hc) (WithLp.toLp 2 (s,y)) := by
  rw [integral_complex_ofReal,heatD2_slice2 v w x s f hf hc,← integral_complex_ofReal]
  apply integral_congr_ae
  exact Eventually.of_forall fun y => by
    dsimp only
    rw [compactHeatSource_second_apply]
    push_cast
    rfl

omit [Nontrivial V] in
theorem dampedHessianPast_eq_heatPotential (delta : ℝ) (v w : V)
    (f : ℝ × V → ℝ) (hf : ContDiff ℝ ∞ f) (hc : HasCompactSupport f)
    (z : WithLp 2 (ℝ × V)) :
    dampedHessianPast delta v w f z=dampedSchwartzHeatPast delta
      (spaceSecondSchwartz v w (compactHeatSource f hf hc)) z := by
  unfold dampedHessianPast dampedSchwartzHeatPast schwartzHeatSlice
  apply integral_congr_ae
  exact Eventually.of_forall fun s => by
    by_cases hs : s<z.fst
    · simp only [if_pos hs,hessian_slice_eq_heat_source v w z.snd s (z.fst-s) f hf hc]
    · simp only [if_neg hs]

theorem dampedHessianPast_tendsto (v w : V)
    (f : ℝ × V → ℝ) (hf : ContDiff ℝ ∞ f) (hc : HasCompactSupport f)
    (delta : ℕ → ℝ) (hpos : ∀ n, 0≤delta n) (hzero : Tendsto delta atTop (𝓝 0))
    (z : WithLp 2 (ℝ × V)) :
    Tendsto (fun n => dampedHessianPast (delta n) v w f z) atTop
      (𝓝 (dampedHessianPast 0 v w f z)) := by
  have hsc := spaceSecondSchwartz_hasCompactSupport (compactHeatSource f hf hc)
    (compactHeatSource_hasCompactSupport f hf hc) v w
  simpa only [dampedHessianPast_eq_heatPotential _ v w f hf hc] using
    dampedSchwartzHeatPast_tendsto _ hsc delta hpos hzero z

theorem dampedHessianPast_memLp {delta : ℝ} (hd : 0<delta) (v w : V)
    (f : ℝ × V → ℝ) (hf : ContDiff ℝ ∞ f) (hc : HasCompactSupport f) :
    MemLp (dampedHessianPast delta v w f) 2 volume :=
  MemLp.ae_eq (dampedHessianPast_eq_convolution hd v w f hf hc).symm
    (dampedHeatHessian_memLp hd v w (compactHeatSource f hf hc))

theorem dampedHessianPast_tendsto_L2 (v w : V)
    (f : ℝ × V → ℝ) (hf : ContDiff ℝ ∞ f) (hc : HasCompactSupport f)
    (delta : ℕ → ℝ) (hpos : ∀ n, 0<delta n) (hzero : Tendsto delta atTop (𝓝 0)) :
    Tendsto (fun n => (dampedHessianPast_memLp (hpos n) v w f hf hc).toLp
      (dampedHessianPast (delta n) v w f)) atTop
      (𝓝 (heatHessL2 v w ((compactHeatSource f hf hc).toLp 2))) := by
  have he (n : ℕ) :
      (dampedHessianPast_memLp (hpos n) v w f hf hc).toLp (dampedHessianPast (delta n) v w f)=
      (dampedHeatHessian_memLp (hpos n) v w (compactHeatSource f hf hc)).toLp
        (dampedHeatHessian (delta n) v w (compactHeatSource f hf hc)) :=
    MemLp.toLp_congr _ _ (dampedHessianPast_eq_convolution (hpos n) v w f hf hc)
  simpa only [he] using
    dampedHeatHessian_tendsto_L2 v w (compactHeatSource f hf hc) delta hpos hzero

/-- The genuine Fourier operator agrees a.e. with the actual iterated causal
Gaussian-Hessian integral, including its local cancellation. Absolute joint
off-diagonal integrability is a separate result. -/
theorem heatHessianL2_eq_causal_integral (v w : V)
    (f : ℝ × V → ℝ) (hf : ContDiff ℝ ∞ f) (hc : HasCompactSupport f) :
    (heatHessL2 v w ((compactHeatSource f hf hc).toLp 2) : WithLp 2 (ℝ × V) → ℂ)=ᵐ[volume]
      dampedHessianPast 0 v w f := by
  let delta : ℕ → ℝ := fun n => (1/2)^n
  have hpos (n : ℕ) : 0<delta n := pow_pos (by norm_num : (0:ℝ)<1/2) n
  have hzero : Tendsto delta atTop (𝓝 0) :=
    tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num) (by norm_num)
  have hL := dampedHessianPast_tendsto_L2 v w f hf hc delta hpos hzero
  obtain ⟨ns,hns,hae⟩ := (tendstoInMeasure_of_tendsto_Lp hL).exists_seq_tendsto_ae
  have hreps : ∀ᵐ z : WithLp 2 (ℝ × V) ∂volume, ∀ n : ℕ,
      (dampedHessianPast_memLp (hpos n) v w f hf hc).toLp
        (dampedHessianPast (delta n) v w f) z=dampedHessianPast (delta n) v w f z := by
    rw [ae_all_iff]
    intro n
    exact (dampedHessianPast_memLp (hpos n) v w f hf hc).coeFn_toLp
  filter_upwards [hae,hreps] with z hz hr
  have hp := (dampedHessianPast_tendsto v w f hf hc delta
    (fun n => (hpos n).le) hzero z).comp hns.tendsto_atTop
  have heq : (fun n => (dampedHessianPast_memLp (hpos (ns n)) v w f hf hc).toLp
      (dampedHessianPast (delta (ns n)) v w f) z)=ᶠ[atTop]
      (fun n => dampedHessianPast (delta (ns n)) v w f z) :=
    Eventually.of_forall fun n => hr (ns n)
  have hz' := (tendsto_congr' heq).mp hz
  exact tendsto_nhds_unique hz' hp

theorem heatHessianCausal_memLp (v w : V)
    (f : ℝ × V → ℝ) (hf : ContDiff ℝ ∞ f) (hc : HasCompactSupport f) :
    MemLp (dampedHessianPast 0 v w f) 2 volume := by
  have he := heatHessianL2_eq_causal_integral v w f hf hc
  have hh := Lp.memLp (heatHessL2 v w ((compactHeatSource f hf hc).toLp 2))
  exact hh.ae_eq he

theorem heatHessianCausal_toLp (v w : V)
    (f : ℝ × V → ℝ) (hf : ContDiff ℝ ∞ f) (hc : HasCompactSupport f) :
    (heatHessianCausal_memLp v w f hf hc).toLp (dampedHessianPast 0 v w f)=
      heatHessL2 v w ((compactHeatSource f hf hc).toLp 2) := by
  apply Lp.ext
  exact (heatHessianCausal_memLp v w f hf hc).coeFn_toLp.trans
    (heatHessianL2_eq_causal_integral v w f hf hc).symm

theorem heatHessianCausal_L2_bound (v w : V)
    (f : ℝ × V → ℝ) (hf : ContDiff ℝ ∞ f) (hc : HasCompactSupport f) :
    ‖(heatHessianCausal_memLp v w f hf hc).toLp (dampedHessianPast 0 v w f)‖≤
      ‖v‖*‖w‖*‖(compactHeatSource f hf hc).toLp 2‖ := by
  rw [heatHessianCausal_toLp]
  exact heatHessL2_norm v w _

end BryantVerification.ParabolicLp
