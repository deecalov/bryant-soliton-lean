import BryantSymmetry.LpLtwoDomain

noncomputable section
open MeasureTheory
open scoped ENNReal
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
variable {X : Type*} [MeasurableSpace X] {mu : Measure X}
variable (p : ℝ≥0∞) [Fact (1 ≤ p)]
  (T : Lp ℂ 2 mu →L[ℂ] Lp ℂ 2 mu) (K : ℝ)
  (hb : ∀ f : Lp ℂ 2 mu, eLpNorm (fun x => T f x) p mu ≤
    ENNReal.ofReal K * eLpNorm (fun x => f x) p mu)

include hb in
theorem lpLtwoImageMem (f : lpLtwoDomain (mu := mu) p) :
    MemLp (fun x => T (lpLtwoMap p f) x) p mu := by
  refine ⟨Lp.aestronglyMeasurable _, (hb _).trans_lt ?_⟩
  rw [lpLtwoMap_Lp]
  exact ENNReal.mul_lt_top ENNReal.ofReal_lt_top (Lp.memLp f.val).eLpNorm_lt_top

def lpLtwoOperator : lpLtwoDomain (mu := mu) p →ₗ[ℂ] Lp ℂ p mu where
  toFun f := (lpLtwoImageMem p T K hb f).toLp (fun x => T (lpLtwoMap p f) x)
  map_add' f g := by
    apply Lp.ext
    have he : T (lpLtwoMap p (f + g)) = T (lpLtwoMap p f) + T (lpLtwoMap p g) := by
      rw [map_add, map_add]
    filter_upwards [(lpLtwoImageMem p T K hb (f + g)).coeFn_toLp,
      (lpLtwoImageMem p T K hb f).coeFn_toLp,
      (lpLtwoImageMem p T K hb g).coeFn_toLp,
      Lp.coeFn_add (T (lpLtwoMap p f)) (T (lpLtwoMap p g)),
      Lp.coeFn_add ((lpLtwoImageMem p T K hb f).toLp _) ((lpLtwoImageMem p T K hb g).toLp _)]
      with x hfg hf hg hsum hout
    rw [hfg, he, hsum, hout]
    change T (lpLtwoMap p f) x + T (lpLtwoMap p g) x =
      (lpLtwoImageMem p T K hb f).toLp _ x + (lpLtwoImageMem p T K hb g).toLp _ x
    rw [hf, hg]
  map_smul' c f := by
    apply Lp.ext
    have he : T (lpLtwoMap p (c • f)) = c • T (lpLtwoMap p f) := by
      rw [map_smul, map_smul]
    filter_upwards [(lpLtwoImageMem p T K hb (c • f)).coeFn_toLp,
      (lpLtwoImageMem p T K hb f).coeFn_toLp,
      Lp.coeFn_smul c (T (lpLtwoMap p f)),
      Lp.coeFn_smul c ((lpLtwoImageMem p T K hb f).toLp _)] with x hcf hf hsm hout
    simp only [RingHom.id_apply]
    rw [hcf, he, hsm, hout]
    change c * T (lpLtwoMap p f) x = c * (lpLtwoImageMem p T K hb f).toLp _ x
    rw [hf]

theorem lpLtwoOperator_norm (hK : 0 ≤ K) (f : lpLtwoDomain (mu := mu) p) :
    ‖lpLtwoOperator p T K hb f‖ ≤ K * ‖f.val‖ := by
  change ‖(lpLtwoImageMem p T K hb f).toLp (fun x => T (lpLtwoMap p f) x)‖ ≤ _
  rw [Lp.norm_toLp]
  have hh := (hb (lpLtwoMap p f)).trans_eq (by rw [lpLtwoMap_Lp])
  have hn := ENNReal.toReal_mono
    (ENNReal.mul_ne_top ENNReal.ofReal_ne_top (Lp.eLpNorm_ne_top f.val)) hh
  simpa only [ENNReal.toReal_mul, ENNReal.toReal_ofReal hK, Lp.norm_def] using hn

/-- The bounded extension uses the entire L2-Lp intersection as its dense
domain, making compatibility available for every intersection source. -/
def lpLtwoExtension : Lp ℂ p mu →L[ℂ] Lp ℂ p mu :=
  (lpLtwoOperator p T K hb).extendOfNorm (lpLtwoDomain p).subtype

theorem lpLtwoExtension_norm (hd : DenseRange (lpLtwoDomain (mu := mu) p).subtype)
    (hK : 0 ≤ K) : ‖lpLtwoExtension p T K hb‖ ≤ K :=
  LinearMap.opNorm_extendOfNorm_le hd hK (lpLtwoOperator_norm p T K hb hK)

theorem lpLtwoExtension_agrees (hd : DenseRange (lpLtwoDomain (mu := mu) p).subtype)
    (hK : 0 ≤ K) (f : Lp ℂ p mu) (hf : MemLp (fun x => f x) 2 mu) :
    lpLtwoExtension p T K hb f =ᵐ[mu] fun x => T (hf.toLp (fun x => f x)) x := by
  have he := LinearMap.extendOfNorm_eq hd ⟨K, lpLtwoOperator_norm p T K hb hK⟩
    (⟨f, hf⟩ : lpLtwoDomain p)
  change lpLtwoExtension p T K hb f = _ at he
  rw [he]
  exact (lpLtwoImageMem p T K hb ⟨f, hf⟩).coeFn_toLp

end BryantVerification.ParabolicLp
