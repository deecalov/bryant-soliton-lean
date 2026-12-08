import BryantVerification.RadialGeodesicExtension
import BryantVerification.RadialRiemannianGeodesicUniqueness

/-! # Metric completeness gives forward geodesic completeness

The union of all compatible intervals is constructed by choice. A finite
supremum is excluded by the endpoint continuation theorem, rather than by a
uniform time-of-existence assumption.
-/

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

omit [Nonempty (Fin N)] [CompleteSpace M] [IsRiemannianManifold 𝓘(ℝ, Fin N → ℝ) M] in
private theorem geodesic_interval_compatible {γ δ : ℝ → M} {a b c : ℝ}
    (hγ : IsRiemannianGeodesicOn (N := N) γ (Ioo a b))
    (hδ : IsRiemannianGeodesicOn (N := N) δ (Ioo a c))
    (ha : a < 0) (hb : 0 < b) (hc : 0 < c)
    (heq : riemannianGeodesicPhase (N := N) γ 0 = riemannianGeodesicPhase δ 0) :
    EqOn γ δ (Ioo a (min b c)) := by
  have h₁ := hγ.mono_open isOpen_Ioo (Ioo_subset_Ioo le_rfl (min_le_left b c))
  have h₂ := hδ.mono_open isOpen_Ioo (Ioo_subset_Ioo le_rfl (min_le_right b c))
  have hph := h₁.phase_eqOn h₂ isOpen_Ioo (convex_Ioo a (min b c)).isPreconnected
    (show (0 : ℝ) ∈ Ioo a (min b c) from ⟨ha, lt_min hb hc⟩) heq
  exact fun t ht => congrArg Bundle.TotalSpace.proj (hph ht)

theorem IsRiemannianGeodesicOn.extends_forward
    {γ : ℝ → M} {a b : ℝ} (hγ : IsRiemannianGeodesicOn (N := N) γ (Ioo a b))
    (ha : a < 0) (hb : 0 < b) :
    ∃ β : ℝ → M, IsRiemannianGeodesicOn (N := N) β (Ioi a) ∧ EqOn γ β (Ioo a b) := by
  classical
  let q := riemannianGeodesicPhase (N := N) γ 0
  let S : Set ℝ := {T | 0 < T ∧ ∃ δ : ℝ → M,
    IsRiemannianGeodesicOn (N := N) δ (Ioo a T) ∧ riemannianGeodesicPhase δ 0 = q}
  have hbS : b ∈ S := ⟨hb, γ, hγ, rfl⟩
  have hSne : S.Nonempty := ⟨b, hbS⟩
  let G : S → ℝ → M := fun T => Classical.choose T.2.2
  have hG (T : S) : IsRiemannianGeodesicOn (N := N) (G T) (Ioo a T) ∧
      riemannianGeodesicPhase (G T) 0 = q := Classical.choose_spec T.2.2
  have hcompat (T R : S) : EqOn (G T) (G R) (Ioo a (min (T : ℝ) R)) :=
    geodesic_interval_compatible (hG T).1 (hG R).1 ha T.2.1 R.2.1
      ((hG T).2.trans (hG R).2.symm)
  let β : ℝ → M := fun t => if h : ∃ T : S, t < (T : ℝ)
    then G h.choose t else γ 0
  have hmatch (T : S) : EqOn β (G T) (Ioo a T) := by
    intro t ht
    have hex : ∃ R : S, t < (R : ℝ) := ⟨T, ht.2⟩
    rw [show β t = G hex.choose t by simp only [β, dite_eq_left hex]]
    exact hcompat hex.choose T ⟨ht.1, lt_min hex.choose_spec ht.2⟩
  have hlocal (U : Set ℝ) (hU : IsOpen U)
      (hcover : ∀ t ∈ U, ∃ T : S, t ∈ Ioo a T) :
      IsRiemannianGeodesicOn (N := N) β U := by
    apply isRiemannianGeodesicOn_of_local_germs hU
    intro t ht
    obtain ⟨T, htT⟩ := hcover t ht
    exact ⟨G T, Ioo a T, isOpen_Ioo, htT, (hG T).1,
      Filter.eventuallyEq_of_mem (isOpen_Ioo.mem_nhds htT) (hmatch T)⟩
  have hβq : riemannianGeodesicPhase (N := N) β 0 = q := by
    have ht : (0 : ℝ) ∈ Ioo a b := ⟨ha, hb⟩
    exact (riemannianGeodesicPhase_eq_of_eventuallyEq
      (Filter.eventuallyEq_of_mem (isOpen_Ioo.mem_nhds ht) (hmatch ⟨b, hbS⟩))).trans
      (hG ⟨b, hbS⟩).2
  have hunbounded : ¬ BddAbove S := by
    intro hbound
    let T := sSup S
    have hbT : b ≤ T := le_csSup hbound hbS
    have hT : 0 < T := hb.trans_le hbT
    have hβT : IsRiemannianGeodesicOn (N := N) β (Ioo a T) := by
      apply hlocal _ isOpen_Ioo
      intro t ht
      obtain ⟨R, hRS, htR⟩ := exists_lt_of_lt_csSup hSne ht.2
      exact ⟨⟨R, hRS⟩, ht.1, htR⟩
    obtain ⟨ε, hε, δ, hδ, heq, _⟩ := hβT.extends_past_right_endpoint (ha.trans hT)
    have hδq : riemannianGeodesicPhase (N := N) δ 0 = q := by
      exact (riemannianGeodesicPhase_eq_of_eventuallyEq
        (Filter.eventuallyEq_of_mem
          (isOpen_Ioo.mem_nhds (show (0 : ℝ) ∈ Ioo a T from ⟨ha, hT⟩)) heq)).symm.trans hβq
    have hTS : T + ε ∈ S := ⟨by linarith, δ, hδ, hδq⟩
    have hle : T + ε ≤ T := le_csSup hbound hTS
    linarith
  have hβ : IsRiemannianGeodesicOn (N := N) β (Ioi a) := by
    apply hlocal _ isOpen_Ioi
    intro t ht
    obtain ⟨T, hTS, htT⟩ := not_bddAbove_iff.mp hunbounded t
    exact ⟨⟨T, hTS⟩, ht, htT⟩
  refine ⟨β, hβ, ?_⟩
  intro t ht
  have hseed := geodesic_interval_compatible hγ (hG ⟨b, hbS⟩).1 ha hb hb
    (hG ⟨b, hbS⟩).2.symm
  exact (hseed (by simpa only [min_self] using ht)).trans (hmatch ⟨b, hbS⟩ ht).symm

end BryantVerification.GlobalRadialChart
