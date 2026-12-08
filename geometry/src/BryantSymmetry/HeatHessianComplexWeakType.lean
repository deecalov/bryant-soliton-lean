import BryantSymmetry.ParabolicWeakType

noncomputable section
open MeasureTheory Set Filter Real
open scoped Topology ContDiff ENNReal
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean

set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
local notation "ST" => WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))

theorem heatHessianL2_weak_one_one_complex (v w : EuclideanSpace ℝ (Fin 3))
    (f : ST → ℂ) (hf : ContDiff ℝ ∞ f) (hc : HasCompactSupport f)
    {lam : ℝ} (hlam : 0<lam) :
    volume {z : ST | lam<‖heatHessL2 v w ((hf.continuous.memLp_of_hasCompactSupport hc).toLp f) z‖}≤
      ENNReal.ofReal ((4*heatHessianWeakConstant v w)*(∫ p : ST, ‖f p‖)/lam) := by
  let fre : ST → ℝ := fun z => (f z).re
  let fim : ST → ℝ := fun z => (f z).im
  have hre : ContDiff ℝ ∞ fre := Complex.reCLM.contDiff.comp hf
  have him : ContDiff ℝ ∞ fim := Complex.imCLM.contDiff.comp hf
  have hrc : HasCompactSupport fre := hc.comp_left (map_zero Complex.reCLM)
  have hic : HasCompactSupport fim := hc.comp_left (map_zero Complex.imCLM)
  let F : Lp ℂ 2 (volume : Measure ST) := (hf.continuous.memLp_of_hasCompactSupport hc).toLp f
  let R := (compactRealSource_memLp fre hre.continuous hrc).toLp (fun z => (fre z : ℂ))
  let Q := (compactRealSource_memLp fim him.continuous hic).toLp (fun z => (fim z : ℂ))
  have hFrep : ∀ᵐ z : ST ∂volume, F z=f z := (hf.continuous.memLp_of_hasCompactSupport hc).coeFn_toLp
  have hRrep : ∀ᵐ z : ST ∂volume, R z=(fre z : ℂ) := (compactRealSource_memLp fre hre.continuous hrc).coeFn_toLp
  have hQrep : ∀ᵐ z : ST ∂volume, Q z=(fim z : ℂ) := (compactRealSource_memLp fim him.continuous hic).coeFn_toLp
  have hsplit : F=R+Complex.I • Q := by
    apply Lp.ext
    filter_upwards [hFrep,hRrep,hQrep,Lp.coeFn_add R (Complex.I • Q),Lp.coeFn_smul Complex.I Q]
      with z hz hr hq ha hm
    simp only [Pi.add_apply] at ha
    simp only [Pi.smul_apply,smul_eq_mul] at hm
    rw [hz,ha,hr,hm,hq]
    simpa only [fre,fim,mul_comm] using (Complex.re_add_im (f z)).symm
  let TR := heatHessL2 v w R
  let TQ := heatHessL2 v w Q
  let C := heatHessianWeakConstant v w
  let mass := ∫ z : ST, ‖f z‖
  have hC : 0<C := heatHessianWeakConstant_pos v w
  have hmass : 0≤mass := integral_nonneg (fun _ => norm_nonneg _)
  have hhalf : 0<lam/2 := by positivity
  have hfi : Integrable f volume := hf.continuous.integrable_of_hasCompactSupport hc
  have hrI : Integrable fre volume := hre.continuous.integrable_of_hasCompactSupport hrc
  have hiI : Integrable fim volume := him.continuous.integrable_of_hasCompactSupport hic
  have hrMass : (∫ z, ‖fre z‖)≤mass := integral_mono hrI.norm hfi.norm (fun z => Complex.abs_re_le_norm (f z))
  have hiMass : (∫ z, ‖fim z‖)≤mass := integral_mono hiI.norm hfi.norm (fun z => Complex.abs_im_le_norm (f z))
  have hrW : volume {z : ST | lam/2<‖TR z‖}≤ENNReal.ofReal (2*C*mass/lam) := by
    apply (heatHessianL2_weak_one_one_real v w fre hre hrc hhalf).trans
    apply ENNReal.ofReal_le_ofReal
    exact (div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left hrMass hC.le) hhalf.le).trans_eq
      (by field_simp)
  have hiW : volume {z : ST | lam/2<‖TQ z‖}≤ENNReal.ofReal (2*C*mass/lam) := by
    apply (heatHessianL2_weak_one_one_real v w fim him hic hhalf).trans
    apply ENNReal.ofReal_le_ofReal
    exact (div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left hiMass hC.le) hhalf.le).trans_eq
      (by field_simp)
  have hunit : volume {z : ST | lam/2<‖(Complex.I • TQ) z‖}=volume {z : ST | lam/2<‖TQ z‖} := by
    apply measure_congr
    filter_upwards [Lp.coeFn_smul Complex.I TQ] with z hz
    apply propext
    change (lam/2<‖(Complex.I • TQ) z‖) ↔ (lam/2<‖TQ z‖)
    simp only [Pi.smul_apply,smul_eq_mul] at hz
    rw [hz,norm_mul,Complex.norm_I,one_mul]
  have hsum : volume {z : ST | lam<‖(TR+Complex.I • TQ) z‖}≤
      volume {z : ST | lam/2<‖TR z‖}+volume {z : ST | lam/2<‖TQ z‖} := by
    have hh := measure_sum_level_with_exception TR (Complex.I • TQ) (∅ : Set ST) MeasurableSet.empty lam
    simpa only [measure_empty,zero_add,compl_empty,Measure.restrict_univ,hunit] using hh
  have hT : heatHessL2 v w F=TR+Complex.I • TQ := by
    rw [hsplit,heat_hessian_L2_add,heat_hessian_L2_smul]
  change volume {z : ST | lam<‖heatHessL2 v w F z‖}≤_
  rw [hT]
  calc
    _ ≤ volume {z : ST | lam/2<‖TR z‖}+volume {z : ST | lam/2<‖TQ z‖} := hsum
    _ ≤ ENNReal.ofReal (2*C*mass/lam)+ENNReal.ofReal (2*C*mass/lam) := add_le_add hrW hiW
    _ = _ := by
      rw [← ENNReal.ofReal_add (by positivity : 0≤2*C*mass/lam) (by positivity : 0≤2*C*mass/lam)]
      congr 1
      ring

end BryantVerification.ParabolicLp
