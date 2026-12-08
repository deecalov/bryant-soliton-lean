import BryantSymmetry.ParabolicSpaceTimeCoordinates
import Mathlib.Analysis.BoxIntegral.Partition.Measure

noncomputable section
open MeasureTheory Set Real BoxIntegral
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false

def ParabolicBoxScale (I : Box (Fin 4)) (r : ℝ) : Prop :=
  I.upper 0-I.lower 0=r^2 ∧ ∀ i : Fin 3, I.upper i.succ-I.lower i.succ=r

def parabolicBoxCenter (I : Box (Fin 4)) : WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3)) :=
  parabolicSpaceTimeCoordinates.symm (fun i => (I.lower i+I.upper i)/2)

theorem parabolicBoxCenter_coordinate (I : Box (Fin 4)) (i : Fin 4) :
    parabolicSpaceTimeCoordinates (parabolicBoxCenter I) i=(I.lower i+I.upper i)/2 := by
  unfold parabolicBoxCenter
  rw [parabolicSpaceTimeCoordinates.apply_symm_apply]

/-- A genuine time-first parabolic rectangle lies in the core used in
the translated Gaussian-Hessian estimate, with radius its spatial width. -/
theorem parabolicBoxClosure_subset_sourceBox (I : Box (Fin 4)) {r : ℝ} (hr : 0<r)
    (hshape : ParabolicBoxScale I r) :
    rectangularClosure parabolicSpaceTimeCoordinates I.lower I.upper ⊆
      hessianSourceBox r (parabolicBoxCenter I) := by
  intro p hp
  let q := parabolicBoxCenter I
  have hqt : q.fst=(I.lower 0+I.upper 0)/2 := parabolicBoxCenter_coordinate I 0
  have hqs (i : Fin 3) : q.snd i=(I.lower i.succ+I.upper i.succ)/2 :=
    parabolicBoxCenter_coordinate I i.succ
  constructor
  · have hl : I.lower 0≤p.fst := hp.1 0
    have hu : p.fst≤I.upper 0 := hp.2 0
    rw [WithLp.sub_fst,hqt,abs_le]
    constructor <;> nlinarith [hshape.1,sq_nonneg r]
  · have hc (i : Fin 3) : |((p-q).snd) i|≤r/2 := by
      have hl : I.lower i.succ≤p.snd i := hp.1 i.succ
      have hu : p.snd i≤I.upper i.succ := hp.2 i.succ
      change |p.snd i-q.snd i|≤r/2
      rw [hqs i,abs_le]
      constructor <;> linarith [hshape.2 i]
    have hn : ‖(p-q).snd‖^2≤3*(r/2)^2 := by
      calc
        ‖(p-q).snd‖^2=∑ i : Fin 3, ((p-q).snd i)^2 := EuclideanSpace.real_norm_sq_eq _
        _ ≤ ∑ _ : Fin 3, (r/2)^2 := by
          apply Finset.sum_le_sum
          intro i hi
          have hh := (sq_le_sq₀ (abs_nonneg (((p-q).snd) i)) (by positivity : 0≤r/2)).mpr (hc i)
          simpa only [sq_abs] using hh
        _ = 3*(r/2)^2 := by norm_num
    nlinarith [norm_nonneg ((p-q).snd)]

theorem parabolicBox_volume_real (I : Box (Fin 4)) {r : ℝ} (hshape : ParabolicBoxScale I r) :
    (volume (I : Set (Fin 4 → ℝ))).toReal=r^5 := by
  rw [Box.volume_apply']
  rw [Fin.prod_univ_succ,hshape.1]
  simp only [hshape.2,Finset.prod_const,Finset.card_univ,Fintype.card_fin]
  ring

theorem parabolicBox_volume (I : Box (Fin 4)) {r : ℝ} (hshape : ParabolicBoxScale I r) :
    volume (I : Set (Fin 4 → ℝ))=ENNReal.ofReal (r^5) := by
  rw [← ENNReal.ofReal_toReal (I.measure_coe_lt_top volume).ne,parabolicBox_volume_real I hshape]

end BryantVerification.ParabolicLp
