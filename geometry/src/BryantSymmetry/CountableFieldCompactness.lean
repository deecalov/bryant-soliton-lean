import BryantSymmetry.WeightedWsixCompactness
import DifferentialGeometry.Topology.Compactness.CountableSubsequence

noncomputable section
set_option autoImplicit false
open MeasureTheory Set Filter
open scoped ENNReal ContDiff Topology BoundedContinuousFunction
namespace BryantVerification.ParabolicLp
set_option maxHeartbeats 1200000
set_option backward.isDefEq.respectTransparency false
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST" => WithLp 2 (ℝ × E3)

theorem countable_local_Wsix_compactness (b : OrthonormalBasis (Fin 3) ℝ E3)
    {R s : ℝ} (hR : 0 ≤ R) (hRs : R < s) (K : ℕ → Set ST)
    (hK : ∀ j, IsCompact (K j)) (hKR : ∀ j, K j ⊆ parabolicCylinder R)
    (u : ℕ → Fin 3 → ST → ℂ)
    (hu : ∀ n k, ContDiffOn ℝ ∞ (u n k) (parabolicCylinder s))
    {A B : ℝ} (hA : 0 ≤ A) (hB : 0 ≤ B)
    (hval : ∀ n k z, z ∈ parabolicCylinder R → ‖u n k z‖ ≤ A)
    (hder : ∀ n, rawSystemT (u n) (parabolicCylinder R)+
      rawSystemG b (u n) (parabolicCylinder R) ≤ B) :
    ∃ σ : ℕ → ℕ, StrictMono σ ∧ ∀ j, ∃ v : K j → (Fin 3 → ℂ),
      Continuous v ∧ TendstoUniformly (fun n (z : K j) k => u (σ n) k z) v atTop := by
  classical
  let : ∀ j, CompactSpace (K j) := fun j => isCompact_iff_compactSpace.mp (hK j)
  have hc (n j : ℕ) : Continuous (fun (z : K j) k => u n k z) :=
    continuous_pi fun k => (hu n k).continuousOn.comp_continuous continuous_subtype_val
      (fun z => parabolicCylinder_mono hR hRs.le (hKR j z.property))
  let fc : ℕ → ∀ j : ℕ, (K j →ᵇ (Fin 3 → ℂ)) := fun n j =>
    BoundedContinuousFunction.mkOfCompact ⟨fun z k => u n k z,hc n j⟩
  have hs (j : ℕ) (σ : ℕ → ℕ) (_hσ : StrictMono σ) :
      ∃ τ : ℕ → ℕ, StrictMono τ ∧ ∃ v : K j →ᵇ (Fin 3 → ℂ),
        Tendsto (fun n => fc (σ (τ n)) j) atTop (𝓝 v) := by
    obtain ⟨τ,hτ,v,hv,ht⟩ := local_Wsix_compactness b hR hRs (hK j) (hKR j)
      (fun n => u (σ n)) (fun n => hu (σ n)) hA hB
      (fun n k z hz => hval (σ n) k z (hKR j hz)) (fun n => hder (σ n))
    refine ⟨τ,hτ,BoundedContinuousFunction.mkOfCompact ⟨v,hv⟩,?_⟩
    exact BoundedContinuousFunction.tendsto_iff_tendstoUniformly.mpr ht
  obtain ⟨σ,hσ,ht⟩ := exists_subseq_tendsto_of_countable_coordinatewise_subseq fc hs
  refine ⟨σ,hσ,fun j => ?_⟩
  obtain ⟨v,hv⟩ := ht j
  exact ⟨v,v.continuous,BoundedContinuousFunction.tendsto_iff_tendstoUniformly.mp hv⟩

theorem countable_weighted_Wsix_compactness (b : OrthonormalBasis (Fin 3) ℝ E3)
    {R s δ : ℝ} (hR : 0 ≤ R) (hRs : R < s) (hδ : 0 < δ) (K : ℕ → Set ST)
    (hK : ∀ j, IsCompact (K j)) (hKR : ∀ j, K j ⊆ parabolicCylinder R)
    (u : ℕ → Fin 3 → ST → ℂ)
    (hu : ∀ n k, ContDiffOn ℝ ∞ (u n k) (parabolicCylinder s))
    {A L : ℝ} (hA : 0 ≤ A) (hL : 0 ≤ L)
    (hval : ∀ n k z, z ∈ parabolicCylinder R → ‖u n k z‖ ≤ A)
    (hnorm : ∀ n, δ^2*(rawSystemT (u n) (parabolicCylinder R)+
      rawSystemH b (u n) (parabolicCylinder R))+
      δ*rawSystemG b (u n) (parabolicCylinder R)+heatSystemValueNorm (u n) (parabolicCylinder R) ≤ L) :
    ∃ σ : ℕ → ℕ, StrictMono σ ∧ ∀ j, ∃ v : K j → (Fin 3 → ℂ),
      Continuous v ∧ TendstoUniformly (fun n (z : K j) k => u (σ n) k z) v atTop :=
  countable_local_Wsix_compactness b hR hRs K hK hKR u hu hA (by positivity) hval
    (fun n => raw_weighted_norm_controls_gradient b (u n) _ hδ (hnorm n))

theorem compact_field_limits_agree {K L : Set ST} (u : ℕ → ST → (Fin 3 → ℂ))
    (v : K → (Fin 3 → ℂ)) (w : L → (Fin 3 → ℂ))
    (hv : TendstoUniformly (fun n (z : K) => u n z) v atTop)
    (hw : TendstoUniformly (fun n (z : L) => u n z) w atTop)
    (z : ST) (hzK : z ∈ K) (hzL : z ∈ L) : v ⟨z,hzK⟩ = w ⟨z,hzL⟩ :=
  tendsto_nhds_unique (hv.tendsto_at ⟨z,hzK⟩) (hw.tendsto_at ⟨z,hzL⟩)

end BryantVerification.ParabolicLp
