import BryantSymmetry.LocalWsixCompactness

noncomputable section
set_option autoImplicit false
open MeasureTheory Set Filter
open scoped ENNReal ContDiff Topology
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 1200000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST" => WithLp 2 (ℝ × E3)

theorem raw_weighted_norm_controls_gradient (b : OrthonormalBasis (Fin 3) ℝ E3)
    (u : Fin 3 → ST → ℂ) (Ω : Set ST) {δ L : ℝ} (hδ : 0 < δ)
    (hb : δ^2*(rawSystemT u Ω+rawSystemH b u Ω)+δ*rawSystemG b u Ω+
      heatSystemValueNorm u Ω ≤ L) :
    rawSystemT u Ω+rawSystemG b u Ω ≤ L/δ^2+L/δ := by
  have hT : 0 ≤ rawSystemT u Ω := Finset.sum_nonneg fun _ _ => lpNorm_nonneg
  have hH : 0 ≤ rawSystemH b u Ω :=
    Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => lpNorm_nonneg
  have hG : 0 ≤ rawSystemG b u Ω := Finset.sum_nonneg fun _ _ => Finset.sum_nonneg fun _ _ => lpNorm_nonneg
  have hV : 0 ≤ heatSystemValueNorm u Ω := Finset.sum_nonneg fun _ _ => lpNorm_nonneg
  have ht : rawSystemT u Ω ≤ L/δ^2 := (le_div_iff₀ (sq_pos_of_pos hδ)).mpr (by nlinarith)
  have hg : rawSystemG b u Ω ≤ L/δ := (le_div_iff₀ hδ).mpr (by nlinarith)
  exact add_le_add ht hg

theorem weighted_Wsix_compactness (b : OrthonormalBasis (Fin 3) ℝ E3)
    {R s δ : ℝ} (hR : 0 ≤ R) (hRs : R < s) (hδ : 0 < δ) {K : Set ST}
    (hK : IsCompact K) (hKR : K ⊆ parabolicCylinder R)
    (u : ℕ → Fin 3 → ST → ℂ)
    (hu : ∀ n k, ContDiffOn ℝ ∞ (u n k) (parabolicCylinder s))
    {A L : ℝ} (hA : 0 ≤ A) (hL : 0 ≤ L)
    (hval : ∀ n k z, z ∈ K → ‖u n k z‖ ≤ A)
    (hnorm : ∀ n, δ^2*(rawSystemT (u n) (parabolicCylinder R)+
      rawSystemH b (u n) (parabolicCylinder R))+
      δ*rawSystemG b (u n) (parabolicCylinder R)+heatSystemValueNorm (u n) (parabolicCylinder R) ≤ L) :
    ∃ σ : ℕ → ℕ, StrictMono σ ∧ ∃ v : K → (Fin 3 → ℂ),
      Continuous v ∧ TendstoUniformly (fun n (z : K) k => u (σ n) k z) v atTop :=
  local_Wsix_compactness b hR hRs hK hKR u hu hA (by positivity) hval
    (fun n => raw_weighted_norm_controls_gradient b (u n) _ hδ (hnorm n))

end BryantVerification.ParabolicLp
