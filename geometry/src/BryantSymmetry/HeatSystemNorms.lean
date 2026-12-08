import BryantSymmetry.HeatUniformLocalization

noncomputable section
open MeasureTheory Set
open scoped ENNReal LineDeriv
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ

theorem restricted_bounded_mul {X : Type*} [MeasurableSpace X] {μ : Measure X}
    (c f : X → ℂ) (Ω : Set X) {K : ℝ} (hK : 0 ≤ K)
    (hf : MemLp (Ω.indicator f) 6 μ) (hc : AEStronglyMeasurable c μ)
    (hb : ∀ z ∈ Ω, ‖c z‖ ≤ K) :
    MemLp (Ω.indicator (fun z => c z*f z)) 6 μ ∧
      lpNorm (Ω.indicator (fun z => c z*f z)) 6 μ ≤ K * lpNorm (Ω.indicator f) 6 μ := by
  classical
  have he : (fun z => c z*Ω.indicator f z) = Ω.indicator (fun z => c z*f z) := by
    funext z
    by_cases hz : z ∈ Ω
    · rw [indicator_of_mem hz, indicator_of_mem hz]
    · rw [indicator_of_notMem hz, indicator_of_notMem hz, mul_zero]
  have hh := lpNorm_bounded_mul hf hc hK (fun z hz => by
    have hzΩ : z ∈ Ω := by
      by_contra hn
      rw [indicator_of_notMem hn] at hz
      exact hz rfl
    exact hb z hzΩ)
  rwa [he] at hh

def heatSystemValueNorm (f : Fin 3 → ST3 → ℂ) (Ω : Set ST3) : ℝ :=
  ∑ k, lpNorm (Ω.indicator (f k)) 6 volume

def heatSystemFirstNorm (b : OrthonormalBasis (Fin 3) ℝ E3) (f : Fin 3 → SchwartzMap ST3 ℂ)
    (Ω : Set ST3) : ℝ := ∑ k, heatFirstSixNormOn b (f k) Ω

def heatSystemSecondNorm (b : OrthonormalBasis (Fin 3) ℝ E3) (f : Fin 3 → SchwartzMap ST3 ℂ)
    (Ω : Set ST3) : ℝ := ∑ k, heatSecondSixNormOn b (f k) Ω

def heatSystemTimeNorm (f : Fin 3 → SchwartzMap ST3 ℂ) (Ω : Set ST3) : ℝ :=
  ∑ k, lpNorm (Ω.indicator (heatTimeSchwartz (f k))) 6 volume

theorem heatSystemValueNorm_nonneg (f : Fin 3 → ST3 → ℂ) (Ω : Set ST3) :
    0 ≤ heatSystemValueNorm f Ω := Finset.sum_nonneg (fun _ _ => lpNorm_nonneg)

theorem heatSystemFirstNorm_nonneg (b : OrthonormalBasis (Fin 3) ℝ E3) (f : Fin 3 → SchwartzMap ST3 ℂ)
    (Ω : Set ST3) : 0 ≤ heatSystemFirstNorm b f Ω :=
  Finset.sum_nonneg (fun _ _ => heatFirstSixNormOn_nonneg b _ Ω)

theorem heatSystemSecondNorm_nonneg (b : OrthonormalBasis (Fin 3) ℝ E3) (f : Fin 3 → SchwartzMap ST3 ℂ)
    (Ω : Set ST3) : 0 ≤ heatSystemSecondNorm b f Ω :=
  Finset.sum_nonneg (fun _ _ => heatSecondSixNormOn_nonneg b _ Ω)

theorem heatSystemValueNorm_mono (f : Fin 3 → ST3 → ℂ) {S T : Set ST3}
    (hf : ∀ k, MemLp (T.indicator (f k)) 6 volume) (hS : MeasurableSet S) (hST : S ⊆ T) :
    heatSystemValueNorm f S ≤ heatSystemValueNorm f T :=
  Finset.sum_le_sum (fun k _ => (restricted_lpNorm_mono (hf k) hS hST).2)

theorem heatSystemSecondNorm_mono (b : OrthonormalBasis (Fin 3) ℝ E3) (f : Fin 3 → SchwartzMap ST3 ℂ)
    {S T : Set ST3} (hS : MeasurableSet S) (hT : MeasurableSet T) (hST : S ⊆ T) :
    heatSystemSecondNorm b f S ≤ heatSystemSecondNorm b f T :=
  Finset.sum_le_sum (fun k _ => heatSecondSixNormOn_mono b (f k) hS hT hST)

theorem heatSystem_gradient_interpolation (b : OrthonormalBasis (Fin 3) ℝ E3)
    (f : Fin 3 → SchwartzMap ST3 ℂ) {r s e : ℝ} (hr : 0 ≤ r) (hrs : r < s) (he : 0 < e) :
    heatSystemFirstNorm b f (parabolicCylinder r) ≤ e*heatSystemSecondNorm b f (parabolicCylinder s)+
      3*(5/e+48*smoothStepBound/(s-r))*heatSystemValueNorm (fun k => f k) (parabolicCylinder s) := by
  have hh := Finset.sum_le_sum (s := Finset.univ) (fun k hk => cylinder_gradient_interpolation b (f k) hr hrs he)
  simpa only [Finset.sum_add_distrib, ← Finset.mul_sum, heatSystemFirstNorm,
    heatSystemSecondNorm, heatSystemValueNorm] using hh

end BryantVerification.ParabolicLp
