import BryantSymmetry.SchwartzConvolutionL2
import BryantSymmetry.HeatHessianL2Operator
import DifferentialGeometry.Analysis.Parabolic.Euclidean.HeatKernel.Resolvent

noncomputable section
open MeasureTheory Real Complex Filter
open scoped Convolution FourierTransform LineDeriv RealInnerProductSpace Topology
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean

set_option maxHeartbeats 2000000
variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
  [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V] [Nontrivial V]

def heatSpaceDirection (v : V) : WithLp 2 (ℝ × V) := WithLp.toLp 2 (0,v)

def spaceSecondSchwartz (v w : V) (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ) :
    SchwartzMap (WithLp 2 (ℝ × V)) ℂ :=
  ∂_{heatSpaceDirection v} (∂_{heatSpaceDirection w} f)

omit [Nontrivial V] in
theorem spaceSecondSchwartz_fourier (v w : V)
    (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ) (q : WithLp 2 (ℝ × V)) :
    𝓕 (spaceSecondSchwartz v w f) q=
      -((4*π^2*inner ℝ v q.snd*inner ℝ w q.snd : ℝ) : ℂ)*𝓕 f q := by
  rw [spaceSecondSchwartz,SchwartzMap.fourier_lineDerivOp_eq,
    SchwartzMap.fourier_lineDerivOp_eq]
  have hv : (fun x : WithLp 2 (ℝ × V) => inner ℝ x (heatSpaceDirection v)).HasTemperateGrowth :=
    ((innerSL ℝ).flip (heatSpaceDirection v)).hasTemperateGrowth
  have hw : (fun x : WithLp 2 (ℝ × V) => inner ℝ x (heatSpaceDirection w)).HasTemperateGrowth :=
    ((innerSL ℝ).flip (heatSpaceDirection w)).hasTemperateGrowth
  rw [← SchwartzMap.smulLeftCLM_ofReal ℂ hv,← SchwartzMap.smulLeftCLM_ofReal ℂ hw]
  rw [smul_apply,SchwartzMap.smulLeftCLM_apply_apply (by fun_prop),
    smul_apply,SchwartzMap.smulLeftCLM_apply_apply (by fun_prop)]
  simp only [smul_eq_mul]
  rw [WithLp.prod_inner_apply,WithLp.prod_inner_apply]
  simp only [heatSpaceDirection,WithLp.ofLp_toLp,inner_zero_right,zero_add,
    real_inner_comm,WithLp.ofLp_snd]
  push_cast
  ring_nf
  rw [Complex.I_sq]
  ring_nf
  rw [neg_inj]
  simp [mul_assoc,mul_left_comm,mul_comm]

def dampedHessianSymbol (delta : ℝ) (v w : V) (q : WithLp 2 (ℝ × V)) : ℂ :=
  -((4*π^2*inner ℝ v q.snd*inner ℝ w q.snd : ℝ) : ℂ)/
    (((delta+4*π^2*‖q.snd‖^2 : ℝ) : ℂ)+((2*π*q.fst : ℝ) : ℂ)*I)

omit [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V] [Nontrivial V] in
theorem dampedHessianSymbol_zero (v w : V) (q : WithLp 2 (ℝ × V)) :
    dampedHessianSymbol 0 v w q=heatHessSym v w q := by
  unfold dampedHessianSymbol heatHessSym
  simp only [zero_add]
  have hd : ((4*π^2*‖q.snd‖^2 : ℝ) : ℂ)+((2*π*q.fst : ℝ) : ℂ)*I=
      ((2*π : ℝ) : ℂ)*(((2*π*‖q.snd‖^2 : ℝ) : ℂ)+I*(q.fst : ℂ)) := by
    push_cast
    ring
  have hn : -((4*π^2*inner ℝ v q.snd*inner ℝ w q.snd : ℝ) : ℂ)=
      ((2*π : ℝ) : ℂ)*(-((2*π*inner ℝ v q.snd*inner ℝ w q.snd : ℝ) : ℂ)) := by
    push_cast
    ring
  rw [hd,hn,mul_div_mul_left]
  exact Complex.ofReal_ne_zero.mpr (by positivity)

omit [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V] [Nontrivial V] in
theorem dampedHessianSymbol_tendsto (v w : V) (q : WithLp 2 (ℝ × V)) :
    Tendsto (fun delta : ℝ => dampedHessianSymbol delta v w q) (𝓝 0)
      (𝓝 (heatHessSym v w q)) := by
  by_cases hx : q.snd=0
  · simp only [dampedHessianSymbol,heatHessSym,hx,inner_zero_right,mul_zero,
      ofReal_zero,neg_zero,zero_div]
    exact tendsto_const_nhds
  · have hpos : 0<4*π^2*‖q.snd‖^2 := by
      have hn := norm_pos_iff.mpr hx
      positivity
    have hd : (((4*π^2*‖q.snd‖^2 : ℝ) : ℂ)+((2*π*q.fst : ℝ) : ℂ)*I)≠0 := by
      intro hz
      have hh := congrArg Complex.re hz
      simp only [Complex.add_re,Complex.ofReal_re,Complex.mul_re,I_re,mul_zero,
        Complex.ofReal_im,I_im,zero_mul,sub_zero,add_zero,Complex.zero_re] at hh
      exact hpos.ne' hh
    have hc : ContinuousAt (fun delta : ℝ => dampedHessianSymbol delta v w q) 0 := by
      unfold dampedHessianSymbol
      apply ContinuousAt.div continuousAt_const (by fun_prop)
      simpa only [zero_add] using hd
    simpa only [dampedHessianSymbol_zero] using hc.tendsto

omit [FiniteDimensional ℝ V] [MeasurableSpace V] [BorelSpace V] [Nontrivial V] in
theorem dampedHessianSymbol_norm {delta : ℝ} (hdelta : 0<delta) (v w : V)
    (q : WithLp 2 (ℝ × V)) : ‖dampedHessianSymbol delta v w q‖≤‖v‖*‖w‖ := by
  let k : ℝ := 4*π^2
  let d : ℂ := ((delta+k*‖q.snd‖^2 : ℝ) : ℂ)+((2*π*q.fst : ℝ) : ℂ)*I
  have hk : 0<k := by dsimp [k]; positivity
  have hd_re : d.re=delta+k*‖q.snd‖^2 := by
    change (↑(delta+k*‖q.snd‖^2)+↑(2*π*q.fst)*I : ℂ).re=_
    simp only [Complex.add_re,Complex.ofReal_re,Complex.mul_re,I_re,mul_zero,
      Complex.ofReal_im,I_im,zero_mul,sub_zero,add_zero]
  have hd_lower : k*‖q.snd‖^2≤‖d‖ := by
    calc
      k*‖q.snd‖^2≤d.re := by rw [hd_re]; linarith
      _ ≤ ‖d‖ := re_le_norm d
  have hd_pos : 0<‖d‖ := by
    have hh : 0<d.re := by rw [hd_re]; positivity
    exact hh.trans_le (re_le_norm d)
  have hv : |inner ℝ v q.snd|≤‖v‖*‖q.snd‖ := by
    simpa only [Real.norm_eq_abs] using norm_inner_le_norm (𝕜 := ℝ) v q.snd
  have hw : |inner ℝ w q.snd|≤‖w‖*‖q.snd‖ := by
    simpa only [Real.norm_eq_abs] using norm_inner_le_norm (𝕜 := ℝ) w q.snd
  change ‖-((k*inner ℝ v q.snd*inner ℝ w q.snd : ℝ) : ℂ)/d‖≤_
  rw [norm_div]
  apply (div_le_iff₀ hd_pos).mpr
  calc
    ‖-((k*inner ℝ v q.snd*inner ℝ w q.snd : ℝ) : ℂ)‖=
        k*|inner ℝ v q.snd| * |inner ℝ w q.snd| := by
      simp only [norm_neg,Complex.norm_real,Real.norm_eq_abs,abs_mul,abs_of_pos hk]
    _ ≤ k*(‖v‖*‖q.snd‖)*(‖w‖*‖q.snd‖) := by gcongr
    _ = (‖v‖*‖w‖)*(k*‖q.snd‖^2) := by ring
    _ ≤ (‖v‖*‖w‖)*‖d‖ :=
      mul_le_mul_of_nonneg_left hd_lower (mul_nonneg (norm_nonneg _) (norm_nonneg _))

omit [Nontrivial V] in
theorem dampedHessianSymbol_memLp_top {delta : ℝ} (hdelta : 0<delta) (v w : V) :
    MemLp (dampedHessianSymbol delta v w) ⊤ volume := by
  have hm : Measurable (dampedHessianSymbol delta v w) := by
    unfold dampedHessianSymbol
    measurability
  exact memLp_top_of_bound hm.aestronglyMeasurable (‖v‖*‖w‖)
    (Eventually.of_forall (dampedHessianSymbol_norm hdelta v w))

/-- An actual convolution with the causal exponentially damped heat kernel.
The spatial derivatives are initially placed on the Schwartz source. -/
def dampedHeatHessian (delta : ℝ) (v w : V) (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ) :=
  dampHeat (V := V) delta ⋆[ContinuousLinearMap.mul ℂ ℂ] spaceSecondSchwartz v w f

theorem dampedHeatHessian_memLp {delta : ℝ} (hdelta : 0<delta) (v w : V)
    (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ) :
    MemLp (dampedHeatHessian delta v w f) 2 volume :=
  schwartz_convolution_memLp_two _ (dampHeat_int hdelta) _

theorem dampedHeatHessian_fourier {delta : ℝ} (hdelta : 0<delta) (v w : V)
    (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ) (q : WithLp 2 (ℝ × V)) :
    𝓕 (dampedHeatHessian delta v w f) q=dampedHessianSymbol delta v w q*𝓕 f q := by
  rw [dampedHeatHessian,Real.fourier_mul_convolution_eq (dampHeat_int hdelta)
    (spaceSecondSchwartz v w f).integrable,← SchwartzMap.fourier_coe,
    spaceSecondSchwartz_fourier,dampHeat_fourier hdelta]
  simp only [dampedHessianSymbol,div_eq_mul_inv]
  ring

omit [Nontrivial V] in
theorem dampedHessianProduct_memLp {delta : ℝ} (hdelta : 0<delta) (v w : V)
    (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ) :
    MemLp (fun q => dampedHessianSymbol delta v w q*𝓕 f q) 2 volume := by
  exact MemLp.ae_eq (Eventually.of_forall fun _ => rfl)
    ((𝓕 f).memLp 2 |>.smul (dampedHessianSymbol_memLp_top hdelta v w))

theorem dampedHeatHessian_fourierLp {delta : ℝ} (hdelta : 0<delta) (v w : V)
    (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ) :
    Lp.fourierTransformₗᵢ (WithLp 2 (ℝ × V)) ℂ
      ((dampedHeatHessian_memLp hdelta v w f).toLp (dampedHeatHessian delta v w f))=
      (dampedHessianProduct_memLp hdelta v w f).toLp
        (fun q => dampedHessianSymbol delta v w q*𝓕 f q) := by
  have he : 𝓕 (dampedHeatHessian delta v w f)=ᵐ[volume]
      (fun q => dampedHessianSymbol delta v w q*𝓕 f q) :=
    Eventually.of_forall (dampedHeatHessian_fourier hdelta v w f)
  have hFc := MemLp.ae_eq he.symm (dampedHessianProduct_memLp hdelta v w f)
  calc
    _ = hFc.toLp (𝓕 (dampedHeatHessian delta v w f)) :=
      DifferentialGeometry.Analysis.Fourier.fourier_toLp_two _
        ((dampHeat_int hdelta).integrable_convolution (ContinuousLinearMap.mul ℂ ℂ)
          (spaceSecondSchwartz v w f).integrable)
        (dampedHeatHessian_memLp hdelta v w f) hFc
    _ = _ := MemLp.toLp_congr hFc (dampedHessianProduct_memLp hdelta v w f) he

theorem dampedHeatHessian_L2_bound {delta : ℝ} (hdelta : 0<delta) (v w : V)
    (f : SchwartzMap (WithLp 2 (ℝ × V)) ℂ) :
    ‖(dampedHeatHessian_memLp hdelta v w f).toLp (dampedHeatHessian delta v w f)‖≤
      ‖v‖*‖w‖*‖f.toLp 2‖ := by
  let P := (dampedHessianProduct_memLp hdelta v w f).toLp
    (fun q => dampedHessianSymbol delta v w q*𝓕 f q)
  have hb : ‖P‖≤(‖v‖*‖w‖)*‖(𝓕 f).toLp 2‖ := by
    apply Lp.norm_le_mul_norm_of_ae_le_mul
    filter_upwards [(dampedHessianProduct_memLp hdelta v w f).coeFn_toLp,
      (𝓕 f).coeFn_toLp 2] with q hp hf
    change ‖P q‖≤_
    rw [hp,hf,norm_mul]
    exact mul_le_mul_of_nonneg_right (dampedHessianSymbol_norm hdelta v w q) (norm_nonneg _)
  have hn := LinearIsometryEquiv.norm_map (Lp.fourierTransformₗᵢ (WithLp 2 (ℝ × V)) ℂ)
    (f.toLp 2)
  change ‖𝓕 (f.toLp 2)‖=‖f.toLp 2‖ at hn
  rw [SchwartzMap.toLp_fourier_eq] at hn
  calc
    _ = ‖Lp.fourierTransformₗᵢ (WithLp 2 (ℝ × V)) ℂ
        ((dampedHeatHessian_memLp hdelta v w f).toLp (dampedHeatHessian delta v w f))‖ :=
      (LinearIsometryEquiv.norm_map _ _).symm
    _ = ‖P‖ := congrArg norm (dampedHeatHessian_fourierLp hdelta v w f)
    _ ≤ _ := hb.trans_eq (by rw [hn])

end BryantVerification.ParabolicLp
