import BryantSymmetry.HeatSystemLower

noncomputable section
open MeasureTheory Set
open scoped ENNReal
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ

def heatSystemSource (b : OrthonormalBasis (Fin 3) ℝ E3) (B : ST3 → Fin 3 → M3) (C : ST3 → M3)
    (f : Fin 3 → SchwartzMap ST3 ℂ) (q : Fin 3 → ST3 → ℂ) (k : Fin 3) (z : ST3) : ℂ :=
  q k z + heatSystemLower b B C f k z

theorem heatSystemSource_pde (b : OrthonormalBasis (Fin 3) ℝ E3) (a : ST3 → M3)
    (B : ST3 → Fin 3 → M3) (C : ST3 → M3) (f : Fin 3 → SchwartzMap ST3 ℂ)
    (q : Fin 3 → ST3 → ℂ) (Ω : Set ST3)
    (hp : ∀ k z, z ∈ Ω → heatSystemOperator b a B C f k z = q k z) :
    ∀ k z, z ∈ Ω → heatVariableOperator b a (f k) z = heatSystemSource b B C f q k z := by
  intro k z hz
  exact sub_eq_iff_eq_add.mp (hp k z hz)

theorem heatSystemSource_component_bound (b : OrthonormalBasis (Fin 3) ℝ E3)
    (B : ST3 → Fin 3 → M3) (C : ST3 → M3) (f : Fin 3 → SchwartzMap ST3 ℂ)
    (q : Fin 3 → ST3 → ℂ) (Ω : Set ST3) (hΩ : MeasurableSet Ω)
    {KB KC : ℝ} (hKB : 0 ≤ KB) (hKC : 0 ≤ KC)
    (hq : ∀ k, MemLp (Ω.indicator (q k)) 6 volume)
    (hBm : ∀ i k l, AEStronglyMeasurable (fun z => (B z i k l : ℂ)) volume)
    (hCm : ∀ k l, AEStronglyMeasurable (fun z => (C z k l : ℂ)) volume)
    (hBb : ∀ z ∈ Ω, ∀ i k l, |B z i k l| ≤ KB)
    (hCb : ∀ z ∈ Ω, ∀ k l, |C z k l| ≤ KC) (k : Fin 3) :
    MemLp (Ω.indicator (heatSystemSource b B C f q k)) 6 volume ∧
      lpNorm (Ω.indicator (heatSystemSource b B C f q k)) 6 volume ≤ lpNorm (Ω.indicator (q k)) 6 volume +
        (KB*heatSystemFirstNorm b f Ω + KC*heatSystemValueNorm (fun l => f l) Ω) := by
  have hl := heatSystemLower_component_bound b B C f Ω hΩ hKB hKC hBm hCm hBb hCb k
  have he : Ω.indicator (heatSystemSource b B C f q k) = Ω.indicator (q k)+Ω.indicator (heatSystemLower b B C f k) := by
    exact indicator_add Ω _ _
  rw [he]
  exact ⟨(hq k).add hl.1, (lpNorm_add_le (hq k) (g := Ω.indicator (heatSystemLower b B C f k))
    (by norm_num)).trans (add_le_add le_rfl hl.2)⟩

theorem heatSystemSource_bound (b : OrthonormalBasis (Fin 3) ℝ E3)
    (B : ST3 → Fin 3 → M3) (C : ST3 → M3) (f : Fin 3 → SchwartzMap ST3 ℂ)
    (q : Fin 3 → ST3 → ℂ) (Ω : Set ST3) (hΩ : MeasurableSet Ω)
    {KB KC : ℝ} (hKB : 0 ≤ KB) (hKC : 0 ≤ KC)
    (hq : ∀ k, MemLp (Ω.indicator (q k)) 6 volume)
    (hBm : ∀ i k l, AEStronglyMeasurable (fun z => (B z i k l : ℂ)) volume)
    (hCm : ∀ k l, AEStronglyMeasurable (fun z => (C z k l : ℂ)) volume)
    (hBb : ∀ z ∈ Ω, ∀ i k l, |B z i k l| ≤ KB)
    (hCb : ∀ z ∈ Ω, ∀ k l, |C z k l| ≤ KC) :
    heatSystemValueNorm (heatSystemSource b B C f q) Ω ≤ heatSystemValueNorm q Ω +
      3*KB*heatSystemFirstNorm b f Ω+3*KC*heatSystemValueNorm (fun l => f l) Ω := by
  have hh := Finset.sum_le_sum (s := Finset.univ) (fun k hk =>
    (heatSystemSource_component_bound b B C f q Ω hΩ hKB hKC hq hBm hCm hBb hCb k).2)
  simp only [Finset.sum_add_distrib, Finset.sum_const, Finset.card_univ, Fintype.card_fin,
    nsmul_eq_mul, Nat.cast_ofNat] at hh
  change heatSystemValueNorm (heatSystemSource b B C f q) Ω ≤ heatSystemValueNorm q Ω + _ at hh
  exact hh.trans_eq (by ring)

end BryantVerification.ParabolicLp
