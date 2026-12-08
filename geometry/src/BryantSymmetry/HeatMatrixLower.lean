import BryantSymmetry.HeatSystemNorms

noncomputable section
open MeasureTheory Set
open scoped ENNReal
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ

def heatMatrixAction (C : ST3 → M3) (f : Fin 3 → ST3 → ℂ) (k : Fin 3) (z : ST3) : ℂ :=
  ∑ l, (C z k l : ℂ)*f l z

theorem heatMatrixAction_component_bound (C : ST3 → M3) (f : Fin 3 → ST3 → ℂ)
    (Ω : Set ST3) {K : ℝ} (hK : 0 ≤ K) (hf : ∀ l, MemLp (Ω.indicator (f l)) 6 volume)
    (hc : ∀ k l, AEStronglyMeasurable (fun z => (C z k l : ℂ)) volume)
    (hb : ∀ z ∈ Ω, ∀ k l, |C z k l| ≤ K) (k : Fin 3) :
    MemLp (Ω.indicator (heatMatrixAction C f k)) 6 volume ∧
      lpNorm (Ω.indicator (heatMatrixAction C f k)) 6 volume ≤ K*heatSystemValueNorm f Ω := by
  classical
  let g (l : Fin 3) := Ω.indicator (fun z => (C z k l : ℂ)*f l z)
  have hp (l : Fin 3) := restricted_bounded_mul (fun z => (C z k l : ℂ)) (f l) Ω hK (hf l) (hc k l)
    (fun z hz => by simpa only [Complex.norm_real, Real.norm_eq_abs] using hb z hz k l)
  have he : Ω.indicator (heatMatrixAction C f k) = ∑ l, g l := by
    funext z
    by_cases hz : z ∈ Ω
    · simp only [indicator_of_mem hz, Finset.sum_apply, g, heatMatrixAction]
    · simp only [indicator_of_notMem hz, Finset.sum_apply, g, Finset.sum_const_zero]
  rw [he]
  refine ⟨memLp_finsetSum Finset.univ (fun l hl => (hp l).1), ?_⟩
  exact (lpNorm_sum_le (fun l hl => (hp l).1) (by norm_num)).trans
    ((Finset.sum_le_sum (fun l hl => (hp l).2)).trans_eq (by simp only [heatSystemValueNorm, Finset.mul_sum]))

theorem heatMatrixAction_bound (C : ST3 → M3) (f : Fin 3 → ST3 → ℂ)
    (Ω : Set ST3) {K : ℝ} (hK : 0 ≤ K) (hf : ∀ l, MemLp (Ω.indicator (f l)) 6 volume)
    (hc : ∀ k l, AEStronglyMeasurable (fun z => (C z k l : ℂ)) volume)
    (hb : ∀ z ∈ Ω, ∀ k l, |C z k l| ≤ K) :
    heatSystemValueNorm (heatMatrixAction C f) Ω ≤ 3*K*heatSystemValueNorm f Ω := by
  have hh := Finset.sum_le_sum (s := Finset.univ)
    (fun k hk => (heatMatrixAction_component_bound C f Ω hK hf hc hb k).2)
  simpa only [heatSystemValueNorm, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul,
    Nat.cast_ofNat, mul_assoc] using hh

end BryantVerification.ParabolicLp
