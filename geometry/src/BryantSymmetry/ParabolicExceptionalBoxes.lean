import BryantSymmetry.ParabolicBoxSources

noncomputable section
open MeasureTheory Set Filter Real BoxIntegral
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false

def exceptionLower (rho : ℝ) (q : WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))) : Fin 4 → ℝ :=
  Fin.cons (q.fst-4*rho^2) (fun i => q.snd i-4*rho)

def exceptionUpper (rho : ℝ) (q : WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))) : Fin 4 → ℝ :=
  Fin.cons (q.fst+4*rho^2) (fun i => q.snd i+4*rho)

def hessianException (rho : ℝ) (q : WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))) :
    Set (WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))) :=
  rectangularClosure parabolicSpaceTimeCoordinates (exceptionLower rho q) (exceptionUpper rho q)

theorem hessianException_measurable (rho : ℝ) (q : WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))) :
    MeasurableSet (hessianException rho q) :=
  (rectangularClosure_isClosed _ _ _).measurableSet

def exceptionRawBox {rho : ℝ} (hrho : 0<rho)
    (q : WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))) : Box (Fin 4) where
  lower := exceptionLower rho q
  upper := exceptionUpper rho q
  lower_lt_upper i := by
    refine Fin.cases ?_ (fun j => ?_) i
    · change q.fst-4*rho^2<q.fst+4*rho^2
      nlinarith [sq_pos_of_pos hrho]
    · change q.snd j-4*rho<q.snd j+4*rho
      linarith

theorem hessianException_measure {rho : ℝ} (hrho : 0<rho)
    (q : WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))) :
    volume (hessianException rho q)=ENNReal.ofReal (4096*rho^5) := by
  let I := exceptionRawBox hrho q
  have hreal : (volume (I : Set (Fin 4 → ℝ))).toReal=4096*rho^5 := by
    rw [Box.volume_apply',Fin.prod_univ_succ]
    simp only [I,exceptionRawBox,exceptionLower,exceptionUpper,Fin.cons_zero,Fin.cons_succ]
    have he : ∏ i : Fin 3, (q.snd i+4*rho-(q.snd i-4*rho))=(8*rho)^3 := by
      simp only [show ∀ i : Fin 3, q.snd i+4*rho-(q.snd i-4*rho)=8*rho by intro i; ring,
        Finset.prod_const,Finset.card_univ,Fintype.card_fin]
    rw [he]
    ring
  change volume (parabolicSpaceTimeCoordinates ⁻¹' Box.Icc I)=_
  rw [parabolicSpaceTimeCoordinates_measurePreserving.measure_preimage_emb
    parabolicSpaceTimeCoordinates.toHomeomorph.measurableEmbedding,
    ← measure_congr I.coe_ae_eq_Icc,← ENNReal.ofReal_toReal (I.measure_coe_lt_top volume).ne,hreal]

theorem outside_hessianException (rho : ℝ)
    (q z : WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))) (hz : z ∉ hessianException rho q) :
    z ∈ hessianExterior rho q := by
  classical
  have hex : ∃ i : Fin 4,
      parabolicSpaceTimeCoordinates z i<exceptionLower rho q i ∨
      exceptionUpper rho q i<parabolicSpaceTimeCoordinates z i := by
    by_contra! hh
    exact hz ⟨fun i => (hh i).1,fun i => (hh i).2⟩
  obtain ⟨i,hi⟩ := hex
  revert hi
  refine Fin.cases ?_ (fun j => ?_) i
  · intro hi
    apply Or.inl
    change 4*rho^2 < |z.fst-q.fst|
    change z.fst<q.fst-4*rho^2 ∨ q.fst+4*rho^2<z.fst at hi
    rw [lt_abs]
    rcases hi with h | h
    · right; linarith
    · left; linarith
  · intro hi
    apply Or.inr
    have hc : 4*rho < |((z-q).snd) j| := by
      change z.snd j<q.snd j-4*rho ∨ q.snd j+4*rho<z.snd j at hi
      change 4*rho < |z.snd j-q.snd j|
      rw [lt_abs]
      rcases hi with h | h
      · right; linarith
      · left; linarith
    exact (hc.trans_le (PiLp.norm_apply_le ((z-q).snd) j)).le

end BryantVerification.ParabolicLp
