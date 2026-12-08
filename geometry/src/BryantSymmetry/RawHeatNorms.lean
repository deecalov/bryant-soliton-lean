import BryantSymmetry.RawHeatSystem

noncomputable section
open MeasureTheory Set Filter
open scoped Topology
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)

def rawSystemH (b : OrthonormalBasis (Fin 3) ℝ E3) (u : Fin 3 → ST3 → ℂ) (Ω : Set ST3) : ℝ :=
  ∑ k, ∑ i, ∑ j, lpNorm (Ω.indicator (rawHeatSecond (b i) (b j) (u k))) 6 volume
def rawSystemG (b : OrthonormalBasis (Fin 3) ℝ E3) (u : Fin 3 → ST3 → ℂ) (Ω : Set ST3) : ℝ :=
  ∑ k, ∑ i, lpNorm (Ω.indicator (rawHeatFirst (b i) (u k))) 6 volume
def rawSystemT (u : Fin 3 → ST3 → ℂ) (Ω : Set ST3) : ℝ :=
  ∑ k, lpNorm (Ω.indicator (rawHeatTime (u k))) 6 volume

@[simp] theorem rawSystemH_schwartz (b : OrthonormalBasis (Fin 3) ℝ E3)
    (u : Fin 3 → SchwartzMap ST3 ℂ) (Ω : Set ST3) :
    rawSystemH b (fun k => u k) Ω = heatSystemSecondNorm b u Ω := by
  simp only [rawSystemH, rawHeatSecond_schwartz, heatSystemSecondNorm, heatSecondSixNormOn]
@[simp] theorem rawSystemG_schwartz (b : OrthonormalBasis (Fin 3) ℝ E3)
    (u : Fin 3 → SchwartzMap ST3 ℂ) (Ω : Set ST3) :
    rawSystemG b (fun k => u k) Ω = heatSystemFirstNorm b u Ω := by
  simp only [rawSystemG, rawHeatFirst_schwartz, heatSystemFirstNorm, heatFirstSixNormOn]
@[simp] theorem rawSystemT_schwartz (u : Fin 3 → SchwartzMap ST3 ℂ) (Ω : Set ST3) :
    rawSystemT (fun k => u k) Ω = heatSystemTimeNorm u Ω := by
  simp only [rawSystemT, rawHeatTime_schwartz, heatSystemTimeNorm]

theorem rawSystemNorms_congr (b : OrthonormalBasis (Fin 3) ℝ E3) (u v : Fin 3 → ST3 → ℂ)
    (Ω : Set ST3) (hΩ : IsOpen Ω) (he : ∀ k z, z ∈ Ω → u k z = v k z) :
    rawSystemH b u Ω = rawSystemH b v Ω ∧ rawSystemG b u Ω = rawSystemG b v Ω ∧
      rawSystemT u Ω = rawSystemT v Ω ∧ heatSystemValueNorm u Ω = heatSystemValueNorm v Ω := by
  have hev (k : Fin 3) (z : ST3) (hz : z ∈ Ω) : u k =ᶠ[𝓝 z] v k := by
    filter_upwards [hΩ.mem_nhds hz] with x hx
    exact he k x hx
  have h2 (k i j : Fin 3) : Ω.indicator (rawHeatSecond (b i) (b j) (u k)) =
      Ω.indicator (rawHeatSecond (b i) (b j) (v k)) := indicator_congr (fun z hz => rawHeatSecond_congr (hev k z hz) _ _)
  have h1 (k i : Fin 3) : Ω.indicator (rawHeatFirst (b i) (u k)) =
      Ω.indicator (rawHeatFirst (b i) (v k)) := indicator_congr (fun z hz => rawHeatFirst_congr (hev k z hz) _)
  have ht (k : Fin 3) : Ω.indicator (rawHeatTime (u k)) = Ω.indicator (rawHeatTime (v k)) := by
    apply indicator_congr
    intro z hz
    unfold rawHeatTime
    rw [(hev k z hz).fderiv_eq]
  have h0 (k : Fin 3) : Ω.indicator (u k) = Ω.indicator (v k) := indicator_congr (he k)
  simp only [rawSystemH, rawSystemG, rawSystemT, heatSystemValueNorm, h2, h1, ht, h0, and_self]

end BryantVerification.ParabolicLp
