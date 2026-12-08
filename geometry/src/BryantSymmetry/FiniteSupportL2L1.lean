import BryantSymmetry.L2Dominated
import Mathlib.MeasureTheory.Function.LpSpace.Indicator

noncomputable section
open MeasureTheory Set Filter
open scoped Topology ENNReal
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 1200000
set_option backward.isDefEq.respectTransparency false
variable {X : Type*} [MeasurableSpace X] {mu : Measure X}

def finiteSupportL2Factor (mu : Measure X) (K : Set X) (hK : MeasurableSet K)
    (hfin : mu K<⊤) : ℝ :=
  ‖indicatorConstLp 2 hK hfin.ne (1 : ℝ)‖

theorem finiteSupportL2Factor_nonneg (K : Set X) (hK : MeasurableSet K) (hfin : mu K<⊤) :
    0≤finiteSupportL2Factor mu K hK hfin := norm_nonneg _

/-- Cauchy--Schwarz on a fixed finite support controls the genuine L1
error by its L2 norm. The factor is the actual L2 norm of its indicator. -/
theorem finite_support_L2_L1 (K : Set X) (hK : MeasurableSet K) (hfin : mu K<⊤)
    (f : X → ℂ) (hf : MemLp f 2 mu) (hs : ∀ x, x ∉ K → f x=0) :
    Integrable f mu ∧ (∫ x, ‖f x‖ ∂mu)≤finiteSupportL2Factor mu K hK hfin*‖hf.toLp f‖ := by
  let chi : X → ℝ := K.indicator (fun _ => 1)
  have hchi : MemLp chi 2 mu := memLp_indicator_const 2 hK 1 (Or.inr hfin.ne)
  have hpoint (x : X) : ‖f x‖*chi x=‖f x‖ := by
    by_cases hx : x ∈ K
    · simp only [chi,indicator_of_mem hx,mul_one]
    · simp only [chi,indicator_of_notMem hx,hs x hx,norm_zero,zero_mul]
  have hnI : Integrable (fun x => ‖f x‖) mu := by
    have hi := hf.norm.integrable_mul hchi
    change Integrable (fun x => ‖f x‖*chi x) mu at hi
    simpa only [hpoint] using hi
  refine ⟨hnI.mono' hf.aestronglyMeasurable (Eventually.of_forall fun _ => le_rfl),?_⟩
  let A : Lp ℝ 2 mu := hf.norm.toLp (fun x => ‖f x‖)
  let B : Lp ℝ 2 mu := hchi.toLp chi
  have hi : inner ℝ A B=∫ x, ‖f x‖ ∂mu := by
    rw [L2.inner_def]
    apply integral_congr_ae
    filter_upwards [hf.norm.coeFn_toLp,hchi.coeFn_toLp] with x ha hb
    simp only [Real.inner_apply]
    rw [show A x=‖f x‖ from ha,show B x=chi x from hb,hpoint]
  have hA : ‖A‖=‖hf.toLp f‖ := by simp only [A,Lp.norm_toLp,eLpNorm_norm]
  have hB : ‖B‖=finiteSupportL2Factor mu K hK hfin := rfl
  calc
    _ = inner ℝ A B := hi.symm
    _ ≤ ‖A‖*‖B‖ := real_inner_le_norm _ _
    _ = _ := by rw [hA,hB,mul_comm]

end BryantVerification.ParabolicLp
