import BryantVerification.RadialGeodesicComplete
import BryantVerification.RadialRiemannianGeodesicInitial

/-! # The complete geodesic family constructed from the Riemannian manifold

No global geodesic family is an input. Metric completeness and the smooth
Riemannian bundle give existence; intrinsic uniqueness removes choice ambiguity.
Joint smoothness of this constructed family is a subsequent theorem.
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

theorem exists_complete_riemannian_geodesic_with_phase
    (q : TangentBundle 𝓘(ℝ, Fin N → ℝ) M) :
    ∃ γ : ℝ → M, IsRiemannianGeodesicOn (N := N) γ univ ∧
      riemannianGeodesicPhase γ 0 = q := by
  obtain ⟨ε, hε, γ, hγ, hphase⟩ := exists_local_riemannian_geodesic_with_phase q
  obtain ⟨δ, hδ, heq⟩ := hγ.extends_global (by linarith) hε
  refine ⟨δ, hδ, ?_⟩
  have ht : (0 : ℝ) ∈ Ioo (-ε) ε := ⟨by linarith, hε⟩
  exact (riemannianGeodesicPhase_eq_of_eventuallyEq
    (Filter.eventuallyEq_of_mem (isOpen_Ioo.mem_nhds ht) heq)).symm.trans hphase

noncomputable def completeGeodesicCurve
    (q : TangentBundle 𝓘(ℝ, Fin N → ℝ) M) : ℝ → M :=
  Classical.choose (exists_complete_riemannian_geodesic_with_phase q)

theorem completeGeodesicCurve_isGeodesic
    (q : TangentBundle 𝓘(ℝ, Fin N → ℝ) M) :
    IsRiemannianGeodesicOn (N := N) (completeGeodesicCurve q) univ :=
  (Classical.choose_spec (exists_complete_riemannian_geodesic_with_phase q)).1

theorem completeGeodesicCurve_initial_phase
    (q : TangentBundle 𝓘(ℝ, Fin N → ℝ) M) :
    riemannianGeodesicPhase (N := N) (completeGeodesicCurve q) 0 = q :=
  (Classical.choose_spec (exists_complete_riemannian_geodesic_with_phase q)).2

theorem completeGeodesicCurve_unique
    (q : TangentBundle 𝓘(ℝ, Fin N → ℝ) M) {γ : ℝ → M}
    (hγ : IsRiemannianGeodesicOn (N := N) γ univ)
    (hq : riemannianGeodesicPhase (N := N) γ 0 = q) : γ = completeGeodesicCurve q := by
  have he := hγ.phase_eqOn (completeGeodesicCurve_isGeodesic q) isOpen_univ isPreconnected_univ
    (mem_univ 0) (hq.trans (completeGeodesicCurve_initial_phase q).symm)
  exact funext fun t => congrArg Bundle.TotalSpace.proj (he (mem_univ t))

noncomputable def completeGeodesicFamily
    (q : TangentBundle 𝓘(ℝ, Fin N → ℝ) M × ℝ) : M := completeGeodesicCurve q.1 q.2

noncomputable def completeGeodesicFlow
    (q : TangentBundle 𝓘(ℝ, Fin N → ℝ) M) (t : ℝ) :
    TangentBundle 𝓘(ℝ, Fin N → ℝ) M := riemannianGeodesicPhase (completeGeodesicCurve q) t

theorem completeGeodesicFlow_zero
    (q : TangentBundle 𝓘(ℝ, Fin N → ℝ) M) : completeGeodesicFlow q 0 = q :=
  completeGeodesicCurve_initial_phase q

theorem completeGeodesicFamily_zero
    (q : TangentBundle 𝓘(ℝ, Fin N → ℝ) M) : completeGeodesicFamily (q, 0) = q.proj :=
  congrArg Bundle.TotalSpace.proj (completeGeodesicCurve_initial_phase q)

theorem completeGeodesicFlow_continuous_time
    (q : TangentBundle 𝓘(ℝ, Fin N → ℝ) M) : Continuous (completeGeodesicFlow q) :=
  continuous_iff_continuousAt.mpr fun t =>
    riemannianGeodesicPhase_continuousAt isOpen_univ
      (completeGeodesicCurve_isGeodesic q).1 (mem_univ t)

end BryantVerification.GlobalRadialChart
