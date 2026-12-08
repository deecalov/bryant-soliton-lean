import BryantVerification.RadialGeodesicForwardComplete
import BryantVerification.RadialGeodesicTimeReversal

/-! # Every local geodesic extends to all real times -/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} [Nonempty (Fin N)] {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Fin N → ℝ) M] [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin N → ℝ) M]

theorem IsRiemannianGeodesicOn.extends_global
    {γ : ℝ → M} {a b : ℝ} (hγ : IsRiemannianGeodesicOn (N := N) γ (Ioo a b))
    (ha : a < 0) (hb : 0 < b) :
    ∃ δ : ℝ → M, IsRiemannianGeodesicOn (N := N) δ univ ∧ EqOn γ δ (Ioo a b) := by
  classical
  obtain ⟨β, hβ, hγβ⟩ := hγ.extends_forward ha hb
  have hrev : IsRiemannianGeodesicOn (N := N) (fun t => γ (-t)) (Ioo (-b) (-a)) := by
    convert hγ.time_reversal using 1
    ext t
    change (-b < t ∧ t < -a) ↔ (a < -t ∧ -t < b)
    constructor <;> intro h <;> constructor <;> linarith [h.1, h.2]
  obtain ⟨η, hη, hγη⟩ := hrev.extends_forward (by linarith) (by linarith)
  have hleft : IsRiemannianGeodesicOn (N := N) (fun t => η (-t)) (Iio b) := by
    convert hη.time_reversal using 1
    ext t
    simp only [mem_preimage, mem_Ioi, mem_Iio, neg_lt_neg_iff]
  have hγleft : EqOn γ (fun t => η (-t)) (Ioo a b) := by
    intro t ht
    simpa only [neg_neg] using hγη (show -t ∈ Ioo (-b) (-a) from
      ⟨by linarith [ht.2], by linarith [ht.1]⟩)
  let δ := fun t => if 0 ≤ t then β t else η (-t)
  have hright : EqOn δ β (Ioi a) := by
    intro t ht
    dsimp [δ]
    split_ifs with h0
    · rfl
    · have htab : t ∈ Ioo a b := ⟨ht, (lt_of_not_ge h0).trans hb⟩
      exact (hγleft htab).symm.trans (hγβ htab)
  have hleftEq : EqOn δ (fun t => η (-t)) (Iio b) := by
    intro t ht
    dsimp [δ]
    split_ifs with h0
    · have htab : t ∈ Ioo a b := ⟨ha.trans_le h0, ht⟩
      exact (hγβ htab).symm.trans (hγleft htab)
    · rfl
  refine ⟨δ, ?_, ?_⟩
  · apply isRiemannianGeodesicOn_of_local_germs isOpen_univ
    intro t _
    by_cases ht : 0 ≤ t
    · have hat : t ∈ Ioi a := ha.trans_le ht
      exact ⟨β, Ioi a, isOpen_Ioi, hat, hβ,
        Filter.eventuallyEq_of_mem (isOpen_Ioi.mem_nhds hat) hright⟩
    · have htb : t ∈ Iio b := (lt_of_not_ge ht).trans hb
      exact ⟨(fun t => η (-t)), Iio b, isOpen_Iio, htb, hleft,
        Filter.eventuallyEq_of_mem (isOpen_Iio.mem_nhds htb) hleftEq⟩
  · intro t ht
    exact (hγβ ht).trans (hright ht.1).symm

end BryantVerification.GlobalRadialChart
