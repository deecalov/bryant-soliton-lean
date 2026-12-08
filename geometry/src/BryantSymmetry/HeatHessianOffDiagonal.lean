import BryantSymmetry.HeatHessianRealization
import BryantSymmetry.HessianKernelIntegrability

noncomputable section
open Complex MeasureTheory Real Filter Set
open scoped ContDiff Topology
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean

set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
  [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V] [Nontrivial V]

/-- Outside the actual support of a compact smooth source, the space-time
kernel integral is absolutely integrable, so no principal value is involved. -/
theorem heatHessian_off_diagonal_integrable (v w : V)
    (f : ℝ × V → ℝ) (hf : ContDiff ℝ ∞ f) (hc : HasCompactSupport f)
    (z : ℝ × V) (hz : z ∉ tsupport f) :
    Integrable (fun p : ℝ × V => heatD2 (z.1-p.1) v w (z.2-p.2)*f p)
      (volume.prod volume) := by
  have hzero := notMem_tsupport_iff_eventuallyEq.mp hz
  change {q : ℝ × V | f q=0} ∈ 𝓝 z at hzero
  obtain ⟨eps,heps,hball⟩ := Metric.mem_nhds_iff.mp hzero
  let rho := min 1 (eps/2)
  have hrho : 0<rho := lt_min (by norm_num) (by positivity)
  have hrho1 : rho≤1 := min_le_left _ _
  have hrhoe : rho<eps := (min_le_right _ _).trans_lt (by linarith)
  have hsq : rho^2≤rho := by nlinarith
  obtain ⟨B,hB⟩ := hf.continuous.bounded_above_of_compact_support hc
  obtain ⟨b,hbi,hb0,hb⟩ := compact_schwartz_temporal_envelope (compactHeatSource f hf hc)
    (compactHeatSource_hasCompactSupport f hf hc)
  have hgap (t : ℝ) (ht : 0<t) (htR : t≤rho^2) (x : V) (hx : ‖x‖<rho) :
      f (z-(t,x))=0 := by
    apply hball
    change dist (z-(t,x)) z<eps
    rw [dist_eq_norm,show (z-(t,x))-z= -(t,x) by abel,norm_neg,Prod.norm_mk,Real.norm_eq_abs]
    apply max_lt
    · rw [abs_of_pos ht]
      exact (htR.trans hsq).trans_lt hrhoe
    · exact hx.trans hrhoe
  have htemp (t : ℝ) (x : V) : ‖f (z-(t,x))‖≤b (z.1-t) := by
    change ‖f (z.1-t,z.2-x)‖≤b (z.1-t)
    have hh := hb (z.1-t) (z.2-x)
    simpa only [compactHeatSource_apply,Complex.norm_real,Real.norm_eq_abs] using hh
  have hi := hessian_kernel_mul_integrable v w (fun p : ℝ × V => f (z-p))
    (hf.continuous.comp (by fun_prop)) hrho (fun p => hB (z-p))
    (fun t => b (z.1-t)) (hbi.comp_sub_left z.1) (fun t => hb0 (z.1-t)) htemp hgap
  have hmp := (Measure.measurePreserving_sub_left (volume : Measure ℝ) z.1).prod
    (Measure.measurePreserving_sub_left (volume : Measure V) z.2)
  have hi' := hmp.integrable_comp_of_integrable hi
  convert hi' using 1
  funext p
  change heatD2 (z.1-p.1) v w (z.2-p.2)*f p=
    heatD2 (z.1-p.1) v w (z.2-p.2)*f (z-(z-p))
  rw [show z-(z-p)=p by abel]

theorem heatHessian_causal_eq_joint_integral (v w : V)
    (f : ℝ × V → ℝ) (hf : ContDiff ℝ ∞ f) (hc : HasCompactSupport f)
    (z : WithLp 2 (ℝ × V)) (hz : z.ofLp ∉ tsupport f) :
    dampedHessianPast 0 v w f z=
      ∫ p : ℝ × V, ((heatD2 (z.fst-p.1) v w (z.snd-p.2)*f p : ℝ) : ℂ)
        ∂(volume.prod volume) := by
  have hi : Integrable (fun p : ℝ × V =>
      ((heatD2 (z.fst-p.1) v w (z.snd-p.2)*f p : ℝ) : ℂ)) (volume.prod volume) :=
    (heatHessian_off_diagonal_integrable v w f hf hc z.ofLp hz).ofReal
  rw [integral_prod _ hi]
  unfold dampedHessianPast
  apply integral_congr_ae
  exact Eventually.of_forall fun s => by
    by_cases hs : s<z.fst
    · simp only [if_pos hs,neg_zero,zero_mul,ofReal_zero,Complex.exp_zero,one_mul]
    · have ht : z.fst-s≤0 := by linarith
      simp only [if_neg hs,heat_hessian_nonpos ht,zero_mul,ofReal_zero,integral_zero]

/-- The bounded L2 multiplier is the very same causal Gaussian Hessian
kernel used in the Hormander estimate, on compact smooth real test sources. -/
theorem heatHessianL2_off_diagonal (v w : V)
    (f : ℝ × V → ℝ) (hf : ContDiff ℝ ∞ f) (hc : HasCompactSupport f) :
    ∀ᵐ z : WithLp 2 (ℝ × V) ∂volume, z.ofLp ∉ tsupport f →
      Integrable (fun p : ℝ × V => heatD2 (z.fst-p.1) v w (z.snd-p.2)*f p)
        (volume.prod volume) ∧
      heatHessL2 v w ((compactHeatSource f hf hc).toLp 2) z=
        ∫ p : ℝ × V, ((heatD2 (z.fst-p.1) v w (z.snd-p.2)*f p : ℝ) : ℂ)
          ∂(volume.prod volume) := by
  filter_upwards [heatHessianL2_eq_causal_integral v w f hf hc] with z he
  intro hz
  exact ⟨heatHessian_off_diagonal_integrable v w f hf hc z.ofLp hz,
    he.trans (heatHessian_causal_eq_joint_integral v w f hf hc z hz)⟩

end BryantVerification.ParabolicLp
