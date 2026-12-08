import BryantSymmetry.RectangularExhaustion
import BryantSymmetry.FiniteSupportL2L1
import Mathlib.Analysis.Normed.Lp.SmoothApprox

noncomputable section
open MeasureTheory Set Filter Real
open scoped Topology ContDiff ENNReal
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
variable {E ι : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E] [Fintype ι]
  {mu : Measure E} [IsFiniteMeasureOnCompacts mu]

/-- A common compact cutoff turns smooth L2 approximation of a source in
a box into approximation in BOTH L1 and L2, with one prescribed error. -/
theorem exists_smooth_box_L1_L2_approx (c : E ≃L[ℝ] (ι → ℝ)) (r : ℝ)
    (f : E → ℂ) (hf : MemLp f 2 mu) (hs : ∀ x, x ∉ exhaustionBox c r → f x=0)
    {eps : ℝ} (heps : 0<eps) :
    ∃ g : E → ℂ, HasCompactSupport g ∧ ContDiff ℝ ∞ g ∧
      (∫ x, ‖f x-g x‖ ∂mu)≤eps ∧ eLpNorm (f-g) 2 mu≤ENNReal.ofReal eps := by
  let K := exhaustionBox c (r+1)
  have hK : MeasurableSet K := (exhaustionBox_isClosed c (r+1)).measurableSet
  have hfin : mu K<⊤ := (exhaustionBox_isCompact c (r+1)).measure_lt_top
  let C := finiteSupportL2Factor mu K hK hfin
  have hC : 0≤C := finiteSupportL2Factor_nonneg K hK hfin
  let delta := eps/(C+1)
  have hdelta : 0<delta := div_pos heps (by linarith)
  have hdeltaEq : delta*(C+1)=eps := by dsimp only [delta]; field_simp
  have hdeltaLe : delta≤eps := by nlinarith [mul_nonneg hdelta.le hC]
  obtain ⟨g0,_,hg0,herr⟩ := hf.exist_eLpNorm_sub_le (by norm_num) (by norm_num) hdelta
  let psi := exhaustionPlateau c r
  let g : E → ℂ := fun x => (psi x : ℂ)*g0 x
  have hpsi : ContDiff ℝ ∞ (fun x => (psi x : ℂ)) :=
    Complex.ofRealCLM.contDiff.comp (exhaustionPlateau_contDiff c r)
  have hpc : HasCompactSupport (fun x => (psi x : ℂ)) :=
    (exhaustionPlateau_hasCompactSupport c r).comp_left (map_zero Complex.ofRealCLM)
  have hgc : HasCompactSupport g := hpc.mul_right
  have hg : ContDiff ℝ ∞ g := hpsi.mul hg0
  have hgm : MemLp g 2 mu := hg.continuous.memLp_of_hasCompactSupport hgc
  have he : MemLp (f-g) 2 mu := hf.sub hgm
  have hfix (x : E) : (psi x : ℂ)*f x=f x := by
    by_cases hx : x ∈ exhaustionBox c r
    · rw [show psi x=1 from exhaustionPlateau_one c r hx]
      simp only [Complex.ofReal_one,one_mul]
    · rw [hs x hx,mul_zero]
  have hnorm (x : E) : ‖f x-g x‖≤‖f x-g0 x‖ := by
    have hp : 0≤psi x ∧ psi x≤1 := exhaustionPlateau_bounds c r x
    have hn : ‖(psi x : ℂ)‖≤1 := by
      simpa only [Complex.norm_real,Real.norm_eq_abs,abs_of_nonneg hp.1] using hp.2
    calc
      _ = ‖(psi x : ℂ)*(f x-g0 x)‖ := by rw [mul_sub,hfix]
      _ = ‖(psi x : ℂ)‖*‖f x-g0 x‖ := norm_mul _ _
      _ ≤ 1*‖f x-g0 x‖ := mul_le_mul_of_nonneg_right hn (norm_nonneg _)
      _ = _ := one_mul _
  have hel2 : eLpNorm (f-g) 2 mu≤ENNReal.ofReal delta := (eLpNorm_mono hnorm).trans herr
  have heNorm : ‖he.toLp (f-g)‖≤delta := by
    rw [Lp.norm_toLp]
    exact (ENNReal.toReal_mono ENNReal.ofReal_ne_top hel2).trans_eq
      (ENNReal.toReal_ofReal hdelta.le)
  have hsupport (x : E) (hx : x ∉ K) : (f-g) x=0 := by
    have hsmall : x ∉ exhaustionBox c r := by
      intro hsx
      apply hx
      exact ⟨fun i => by have hi := hsx.1 i; change -(r+1)≤c x i; linarith,
             fun i => by have hi := hsx.2 i; change c x i≤r+1; linarith⟩
    have hp : psi x=0 := image_eq_zero_of_notMem_tsupport
      (fun ht => hx (exhaustionPlateau_tsupport c r ht))
    simp only [Pi.sub_apply,g,hs x hsmall,hp,Complex.ofReal_zero,zero_mul,sub_self]
  have hL1 := (finite_support_L2_L1 K hK hfin (f-g) he hsupport).2
  refine ⟨g,hgc,hg,?_,hel2.trans (ENNReal.ofReal_le_ofReal hdeltaLe)⟩
  calc
    _ ≤ C*‖he.toLp (f-g)‖ := hL1
    _ ≤ C*delta := mul_le_mul_of_nonneg_left heNorm hC
    _ ≤ eps := by nlinarith

end BryantVerification.ParabolicLp
