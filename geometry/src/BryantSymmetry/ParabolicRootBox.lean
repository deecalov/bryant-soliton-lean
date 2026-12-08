import BryantSymmetry.ParabolicSourceDecomposition

noncomputable section
open MeasureTheory Set Filter Real BoxIntegral
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false

def centeredParabolicRoot {r : ℝ} (hr : 0<r) : Box (Fin 4) where
  lower := Fin.cons (-r^2/2) (fun _ => -r/2)
  upper := Fin.cons (r^2/2) (fun _ => r/2)
  lower_lt_upper i := by
    refine Fin.cases ?_ (fun j => ?_) i
    · change -r^2/2<r^2/2
      nlinarith [sq_pos_of_pos hr]
    · change -r/2<r/2
      linarith

theorem centeredParabolicRoot_shape {r : ℝ} (hr : 0<r) :
    ParabolicBoxScale (centeredParabolicRoot hr) r := by
  constructor
  · change r^2/2-(-r^2/2)=r^2
    ring
  · intro i
    change r/2-(-r/2)=r
    ring

/-- Every compact continuous source has a genuine parabolic root covering
its whole support and having arbitrarily small prescribed norm average. -/
theorem exists_parabolic_root (f : (Fin 4 → ℝ) → ℝ)
    (hc : HasCompactSupport f) {lam : ℝ} (hlam : 0<lam) :
    ∃ (I : Box (Fin 4)) (r : ℝ), 0<r ∧ ParabolicBoxScale I r ∧
      tsupport f ⊆ Box.Ioo I ∧ boxAbsAverage f I≤lam := by
  obtain ⟨W,hW,hbound⟩ := hc.isBounded.exists_pos_norm_le
  let mass : ℝ := ∫ x : Fin 4 → ℝ, ‖f x‖
  have hm : 0≤mass := integral_nonneg (fun _ => norm_nonneg _)
  let r : ℝ := 4*(W+1)+mass/lam+1
  have hmdiv : 0≤mass/lam := div_nonneg hm hlam.le
  have hr : 0<r := by dsimp only [r]; nlinarith
  have hr1 : 1≤r := by dsimp only [r]; nlinarith
  have hrW : 2*W<r := by dsimp only [r]; nlinarith
  have hr2 : r≤r^2 := by nlinarith
  let I := centeredParabolicRoot hr
  have hs : tsupport f ⊆ Box.Ioo I := by
    intro x hx i hi
    have hb (j : Fin 4) : |x j|≤W :=
      (norm_le_pi_norm x j).trans (hbound x hx)
    refine Fin.cases ?_ (fun j => ?_) i
    · change -r^2/2<x 0 ∧ x 0<r^2/2
      have hh := abs_le.mp (hb 0)
      constructor <;> nlinarith
    · change -r/2<x j.succ ∧ x j.succ<r/2
      have hh := abs_le.mp (hb j.succ)
      constructor <;> linarith
  have hmass : boxAbsMass f I=mass := by
    have he : (I : Set (Fin 4 → ℝ)).indicator (fun x => ‖f x‖)=(fun x => ‖f x‖) := by
      funext x
      by_cases hx : x ∈ I
      · exact indicator_of_mem hx _
      · have hz : f x=0 := image_eq_zero_of_notMem_tsupport
          (fun h => hx (I.Ioo_subset_coe (hs h)))
        have hx' : x ∉ (I : Set (Fin 4 → ℝ)) := hx
        rw [indicator_of_notMem hx',hz,norm_zero]
    rw [boxAbsMass,← integral_indicator I.measurableSet_coe,he]
  have hpow : r≤r^5 := by
    have hh : (1 : ℝ)≤r^4 := by simpa only [one_pow] using pow_le_pow_left₀ zero_le_one hr1 4
    have hh' := mul_le_mul_of_nonneg_left hh hr.le
    nlinarith
  refine ⟨I,r,hr,centeredParabolicRoot_shape hr,hs,?_⟩
  rw [boxAbsAverage,hmass,parabolicBox_volume_real I (centeredParabolicRoot_shape hr)]
  apply (div_le_iff₀ (pow_pos hr 5)).mpr
  have hratio : mass/lam≤r := by dsimp only [r]; nlinarith
  have hh := (div_le_iff₀ hlam).mp (hratio.trans hpow)
  nlinarith

end BryantVerification.ParabolicLp
