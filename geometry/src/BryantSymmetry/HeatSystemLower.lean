import BryantSymmetry.HeatMatrixLower

noncomputable section
open MeasureTheory Set LineDeriv
open scoped ENNReal LineDeriv
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 2000000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ

def heatSystemLower (b : OrthonormalBasis (Fin 3) ℝ E3) (B : ST3 → Fin 3 → M3)
    (C : ST3 → M3) (f : Fin 3 → SchwartzMap ST3 ℂ) (k : Fin 3) (z : ST3) : ℂ :=
  (∑ i, heatMatrixAction (fun z => B z i) (fun l => (∂_{heatSpaceDirection (b i)} (f l) : SchwartzMap ST3 ℂ)) k z) +
    heatMatrixAction C (fun l => f l) k z

def heatSystemOperator (b : OrthonormalBasis (Fin 3) ℝ E3) (a : ST3 → M3)
    (B : ST3 → Fin 3 → M3) (C : ST3 → M3) (f : Fin 3 → SchwartzMap ST3 ℂ)
    (k : Fin 3) (z : ST3) : ℂ :=
  heatVariableOperator b a (f k) z - heatSystemLower b B C f k z

theorem heatSystemLower_component_bound (b : OrthonormalBasis (Fin 3) ℝ E3)
    (B : ST3 → Fin 3 → M3) (C : ST3 → M3) (f : Fin 3 → SchwartzMap ST3 ℂ)
    (Ω : Set ST3) (hΩ : MeasurableSet Ω) {KB KC : ℝ} (hKB : 0 ≤ KB) (hKC : 0 ≤ KC)
    (hBm : ∀ i k l, AEStronglyMeasurable (fun z => (B z i k l : ℂ)) volume)
    (hCm : ∀ k l, AEStronglyMeasurable (fun z => (C z k l : ℂ)) volume)
    (hBb : ∀ z ∈ Ω, ∀ i k l, |B z i k l| ≤ KB)
    (hCb : ∀ z ∈ Ω, ∀ k l, |C z k l| ≤ KC) (k : Fin 3) :
    MemLp (Ω.indicator (heatSystemLower b B C f k)) 6 volume ∧
      lpNorm (Ω.indicator (heatSystemLower b B C f k)) 6 volume ≤
        KB*heatSystemFirstNorm b f Ω + KC*heatSystemValueNorm (fun l => f l) Ω := by
  classical
  let d (i l : Fin 3) : ST3 → ℂ := (∂_{heatSpaceDirection (b i)} (f l) : SchwartzMap ST3 ℂ)
  let g (i : Fin 3) := Ω.indicator (heatMatrixAction (fun z => B z i) (d i) k)
  let c := Ω.indicator (heatMatrixAction C (fun l => f l) k)
  have hp (i : Fin 3) := heatMatrixAction_component_bound (fun z => B z i) (d i) Ω hKB
    (fun l => ((∂_{heatSpaceDirection (b i)} (f l) : SchwartzMap ST3 ℂ).memLp 6 volume).indicator hΩ)
    (hBm i) (fun z hz => hBb z hz i) k
  have hc := heatMatrixAction_component_bound C (fun l => f l) Ω hKC
    (fun l => ((f l).memLp 6 volume).indicator hΩ) hCm hCb k
  have he : Ω.indicator (heatSystemLower b B C f k) = (∑ i, g i) + c := by
    funext z
    by_cases hz : z ∈ Ω
    · simp only [indicator_of_mem hz, heatSystemLower, Pi.add_apply, Finset.sum_apply, g, c, d]
    · simp only [indicator_of_notMem hz, Pi.add_apply, Finset.sum_apply, g, c, Finset.sum_const_zero, add_zero]
  have hgm : MemLp (∑ i, g i) 6 volume := memLp_finsetSum Finset.univ (fun i hi => (hp i).1)
  have hgn : lpNorm (∑ i, g i) 6 volume ≤ KB*heatSystemFirstNorm b f Ω := by
    calc
      _ ≤ ∑ i, lpNorm (g i) 6 volume := lpNorm_sum_le (fun i hi => (hp i).1) (by norm_num)
      _ ≤ ∑ i, KB*heatSystemValueNorm (d i) Ω := Finset.sum_le_sum (fun i hi => (hp i).2)
      _ = _ := by
        simp only [← Finset.mul_sum, heatSystemValueNorm, heatSystemFirstNorm, heatFirstSixNormOn, d]
        rw [Finset.sum_comm]
  rw [he]
  exact ⟨hgm.add hc.1, (lpNorm_add_le hgm (g := c) (by norm_num)).trans (add_le_add hgn hc.2)⟩

end BryantVerification.ParabolicLp
