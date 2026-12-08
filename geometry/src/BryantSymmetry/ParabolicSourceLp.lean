import Mathlib.MeasureTheory.Function.LpSpace.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Asymptotics

noncomputable section
open MeasureTheory Filter Set
open scoped Topology ENNReal NNReal
namespace BryantVerification.ParabolicLp

set_option maxHeartbeats 1000000

variable {X F : Type*} [MeasurableSpace X] [NormedAddCommGroup F]
  {μ : Measure X} [IsFiniteMeasure μ] {p : ℝ≥0∞}

/-- On a fixed finite-volume window, a C0 bound is sufficient source data
for every finite Lp estimate; no source derivatives occur. -/
theorem memLp_and_norm_of_c0_bound (q : X → F) (hq : AEStronglyMeasurable q μ)
    {B : ℝ} (hB : 0≤B) (hbound : ∀ᵐ x ∂μ, ‖q x‖≤B) :
    ∃ hmem : MemLp q p μ, ‖hmem.toLp q‖≤
      (measureUnivNNReal μ : ℝ)^(p.toReal⁻¹)*B := by
  have hmem : MemLp q p μ := MemLp.of_bound hq B hbound
  refine ⟨hmem,?_⟩
  apply Lp.norm_le_of_ae_bound hB
  filter_upwards [hmem.coeFn_toLp,hbound] with x hx hbx
  rw [hx]
  exact hbx

theorem lp_norm_vanishes_of_c0_decay [Fact (1≤p)] (q : ℕ → Lp F p μ) (r : ℕ → ℝ)
    {B epsilon : ℝ} (hB : 0≤B) (hepsilon : 0<epsilon)
    (hr : Tendsto r atTop atTop) (hrpos : ∀ m, 0<r m)
    (hbound : ∀ m, ∀ᵐ x ∂μ, ‖q m x‖≤B*(r m)^(-epsilon)) :
    Tendsto (fun m => ‖q m‖) atTop (𝓝 0) := by
  let C : ℝ := (measureUnivNNReal μ : ℝ)^(p.toReal⁻¹)*B
  have hnorm (m : ℕ) : ‖q m‖≤C*(r m)^(-epsilon) := by
    have hh := Lp.norm_le_of_ae_bound
      (mul_nonneg hB (Real.rpow_nonneg (hrpos m).le _)) (hbound m)
    simpa only [C,mul_assoc] using hh
  have hlim : Tendsto (fun m => C*(r m)^(-epsilon)) atTop (𝓝 0) := by
    simpa using ((tendsto_rpow_neg_atTop hepsilon).comp hr).const_mul C
  exact squeeze_zero (fun m => norm_nonneg (q m)) hnorm hlim

/-- A source at the already-proved normalization rate vanishes in L6 on
every common finite-volume chart window. -/
theorem normalized_source_L6_vanishes (q : ℕ → Lp F 6 μ) (r : ℕ → ℝ)
    {B : ℝ} (hB : 0≤B) (hr : Tendsto r atTop atTop) (hrpos : ∀ m, 0<r m)
    (hbound : ∀ m, ∀ᵐ x ∂μ, ‖q m x‖≤B*(r m)^(-(1/32:ℝ))) :
    Tendsto (fun m => ‖q m‖) atTop (𝓝 0) := by
  let : Fact (1≤(6:ℝ≥0∞)) := ⟨by norm_num⟩
  exact lp_norm_vanishes_of_c0_decay q r hB (by norm_num) hr hrpos hbound

end BryantVerification.ParabolicLp
