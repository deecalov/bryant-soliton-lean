import BryantSymmetry.ParabolicBadImageTail
import BryantSymmetry.ParabolicRootBox
import BryantSymmetry.WeakTypeElementary

noncomputable section
open MeasureTheory Set Filter Real BoxIntegral
open scoped Topology ContDiff ENNReal
namespace BryantVerification.ParabolicLp
open DifferentialGeometry.Analysis.Parabolic.Euclidean

set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
local notation "ST" => WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))
local notation "Coord" => (Fin 4 → ℝ)

def heatHessianWeakConstant (v w : EuclideanSpace ℝ (Fin 3)) : ℝ :=
  4096+128*(‖v‖*‖w‖)^2+4*(heatHessianHormanderConst (EuclideanSpace ℝ (Fin 3))*‖v‖*‖w‖)

theorem heatHessianWeakConstant_pos (v w : EuclideanSpace ℝ (Fin 3)) :
    0<heatHessianWeakConstant v w := by
  unfold heatHessianWeakConstant
  have hh := hessianHormanderFactor_nonneg v w
  positivity

theorem heatHessian_weak_on_stopping_root {I : Box (Fin 4)} (pi : Prepartition I) (hpi : pi.IsPartition)
    (f : Coord → ℝ) (hf : ContDiff ℝ ∞ f) (hc : HasCompactSupport f)
    (hs : tsupport f ⊆ (I : Set Coord)) {lam : ℝ} (hlam : 0<lam)
    (hcell : ∀ J ∈ pi, ParabolicStoppingCell f lam J)
    {B : ℝ} (hB : 0≤B) (hb : ∀ x, ‖f x‖≤B) (v w : EuclideanSpace ℝ (Fin 3)) :
    volume {z : ST | lam<‖heatHessL2 v w (coordinateLiftInput f hf.continuous hc) z‖}≤
      ENNReal.ofReal (heatHessianWeakConstant v w*boxAbsMass f I/lam) := by
  let G := coordinateLiftGood pi hpi f hf.continuous hlam hcell
  let bad := ∑ J ∈ stoppingBadBoxes pi f lam, coordinateLiftBad J f hf.continuous hB hb
  let TG := heatHessL2 v w G
  let TB := heatHessL2 v w bad
  let E := stoppingException pi f lam
  let M := ‖v‖*‖w‖
  let H := heatHessianHormanderConst (EuclideanSpace ℝ (Fin 3))*‖v‖*‖w‖
  let mass := boxAbsMass f I
  have hmass : 0≤mass := integral_nonneg (fun _ => norm_nonneg _)
  have hM : 0≤M := mul_nonneg (norm_nonneg _) (norm_nonneg _)
  have hH : 0≤H := hessianHormanderFactor_nonneg v w
  have hhalf : 0<lam/2 := by positivity
  have hdecomp : heatHessL2 v w (coordinateLiftInput f hf.continuous hc)=TG+TB := by
    rw [coordinateLift_L2_decomposition pi hpi f hf.continuous hc hs hlam hcell hB hb,
      heat_hessian_L2_add]
  have hG : ‖G‖^2≤(32*lam)*mass := coordinateLiftGood_norm pi hpi f hf.continuous hlam hcell
  have hTG : ‖TG‖^2≤(32*lam)*M^2*mass := by
    have hn : ‖TG‖≤M*‖G‖ := heatHessL2_norm v w G
    calc
      ‖TG‖^2≤(M*‖G‖)^2 := (sq_le_sq₀ (norm_nonneg _) (mul_nonneg hM (norm_nonneg _))).mpr hn
      _ = M^2*‖G‖^2 := by ring
      _ ≤ M^2*((32*lam)*mass) := mul_le_mul_of_nonneg_left hG (sq_nonneg _)
      _ = _ := by ring
  have hgm : volume {z : ST | lam/2<‖TG z‖}≤ENNReal.ofReal (128*M^2*mass/lam) := by
    apply (measure_norm_gt_le_L2 TG hhalf).trans
    apply ENNReal.ofReal_le_ofReal
    exact (div_le_div_of_nonneg_right hTG (sq_nonneg (lam/2))).trans_eq (by field_simp; ring)
  obtain ⟨hbi,hbb⟩ := stopping_bad_image_tail pi hpi f hf hcell hB hb v w
  change Integrable (TB : ST → ℂ) (volume.restrict Eᶜ) at hbi
  change (∫ z : ST in Eᶜ, ‖TB z‖)≤2*H*mass at hbb
  have hbm : (volume.restrict Eᶜ) {z : ST | lam/2<‖TB z‖}≤ENNReal.ofReal (4*H*mass/lam) := by
    apply (measure_norm_gt_le_L1 (TB : ST → ℂ) hbi hhalf).trans
    apply ENNReal.ofReal_le_ofReal
    exact (div_le_div_of_nonneg_right hbb hhalf.le).trans_eq (by field_simp; ring)
  have hE : volume E≤ENNReal.ofReal (4096*mass/lam) :=
    stoppingException_measure_bound pi hpi f hf.continuous hlam hcell
  rw [hdecomp]
  calc
    _ ≤ volume E+volume {z : ST | lam/2<‖TG z‖}+(volume.restrict Eᶜ) {z : ST | lam/2<‖TB z‖} :=
      measure_sum_level_with_exception TG TB E (stoppingException_measurable pi f lam) lam
    _ ≤ ENNReal.ofReal (4096*mass/lam)+ENNReal.ofReal (128*M^2*mass/lam)+ENNReal.ofReal (4*H*mass/lam) :=
      add_le_add (add_le_add hE hgm) hbm
    _ = _ := by
      rw [← ENNReal.ofReal_add (by positivity : 0≤4096*mass/lam) (by positivity : 0≤128*M^2*mass/lam),
        ← ENNReal.ofReal_add (by positivity : 0≤4096*mass/lam+128*M^2*mass/lam) (by positivity : 0≤4*H*mass/lam)]
      congr 1
      dsimp only [heatHessianWeakConstant,M,H,mass]
      ring

/-- A proved weak (1,1) estimate for the genuine Gaussian-Hessian L2
operator on compactly supported smooth REAL sources in dimension three.
The stopping partition, good/bad inputs and volume bounds are constructed
inside the proof. -/
theorem heatHessianL2_weak_one_one_coordinates (v w : EuclideanSpace ℝ (Fin 3))
    (f : Coord → ℝ) (hf : ContDiff ℝ ∞ f) (hc : HasCompactSupport f)
    {lam : ℝ} (hlam : 0<lam) :
    volume {z : ST | lam<‖heatHessL2 v w (coordinateLiftInput f hf.continuous hc) z‖}≤
      ENNReal.ofReal (heatHessianWeakConstant v w*(∫ x : Coord, ‖f x‖)/lam) := by
  obtain ⟨I,r,hr,hshape,hs,havg⟩ := exists_parabolic_root f hc hlam
  obtain ⟨pi,hpi,hcell⟩ := exists_parabolic_stopping_partition f hf.continuous I hr hshape hlam havg
  obtain ⟨B,hbound⟩ := hf.continuous.bounded_above_of_compact_support hc
  have hB : 0≤B := (norm_nonneg (f 0)).trans (hbound 0)
  have hs' : tsupport f ⊆ (I : Set Coord) := fun _ h => I.Ioo_subset_coe (hs h)
  have hh := heatHessian_weak_on_stopping_root pi hpi f hf hc hs' hlam hcell hB hbound v w
  rw [boxAbsMass_eq_integral_of_support f I hs'] at hh
  exact hh

theorem heatHessianL2_weak_one_one_real (v w : EuclideanSpace ℝ (Fin 3))
    (g : ST → ℝ) (hg : ContDiff ℝ ∞ g) (hc : HasCompactSupport g)
    {lam : ℝ} (hlam : 0<lam) :
    volume {z : ST | lam<‖heatHessL2 v w
      ((compactRealSource_memLp g hg.continuous hc).toLp (fun p => (g p : ℂ))) z‖}≤
      ENNReal.ofReal (heatHessianWeakConstant v w*(∫ p : ST, ‖g p‖)/lam) := by
  let f : Coord → ℝ := fun x => g (parabolicSpaceTimeCoordinates.symm x)
  have hf : ContDiff ℝ ∞ f := hg.comp parabolicSpaceTimeCoordinates.symm.contDiff
  have hfc : HasCompactSupport f := hc.comp_homeomorph parabolicSpaceTimeCoordinates.toHomeomorph.symm
  have hin : coordinateLiftInput f hf.continuous hfc=
      (compactRealSource_memLp g hg.continuous hc).toLp (fun p => (g p : ℂ)) := by
    apply Lp.ext
    filter_upwards [(coordinateLift_memLp f hf.continuous hfc).coeFn_toLp,
      (compactRealSource_memLp g hg.continuous hc).coeFn_toLp] with z hl hr
    rw [show coordinateLiftInput f hf.continuous hfc z=(coordinateLiftReal f z : ℂ) from hl,hr]
    simp only [coordinateLiftReal,f,parabolicSpaceTimeCoordinates.symm_apply_apply]
  have hmass : (∫ x : Coord, ‖f x‖)=∫ p : ST, ‖g p‖ := by
    have hh := parabolicSpaceTimeCoordinates_measurePreserving.integral_comp
      parabolicSpaceTimeCoordinates.toHomeomorph.measurableEmbedding (fun x : Coord => ‖f x‖)
    simpa only [f,parabolicSpaceTimeCoordinates.symm_apply_apply] using hh.symm
  have hh := heatHessianL2_weak_one_one_coordinates v w f hf hfc hlam
  rw [hin,hmass] at hh
  exact hh

end BryantVerification.ParabolicLp
