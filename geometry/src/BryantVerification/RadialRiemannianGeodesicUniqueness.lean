import BryantVerification.RadialRiemannianGeodesicPhase
import BryantVerification.CoordinateGeodesicLocal
import Mathlib.Topology.Connected.Clopen

/-! # Intrinsic uniqueness from the actual geodesic equations -/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Fin N → ℝ) M]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]

theorem IsRiemannianGeodesicOn.phase_eventuallyEq
    {γ δ : ℝ → M} {U W : Set ℝ}
    (hγ : IsRiemannianGeodesicOn (N := N) γ U)
    (hδ : IsRiemannianGeodesicOn (N := N) δ W)
    (hU : IsOpen U) (hW : IsOpen W) {t : ℝ} (ht : t ∈ U) (htW : t ∈ W)
    (heq : riemannianGeodesicPhase (N := N) γ t = riemannianGeodesicPhase δ t) :
    riemannianGeodesicPhase (N := N) γ =ᶠ[𝓝 t] riemannianGeodesicPhase δ := by
  let p := γ t
  let c := extChartAt 𝓘(ℝ, Fin N → ℝ) p
  let f := fun s => (c (γ s), deriv (fun r => c (γ r)) s)
  let g := fun s => (c (δ s), deriv (fun r => c (δ r)) s)
  let V := geodesicSpray (riemannianChartMetric (N := N) p) (riemannianChartInverse (N := N) p)
  have hpos : γ t = δ t := congrArg Bundle.TotalSpace.proj heq
  have hp : γ t ∈ c.source := mem_extChartAt_source p
  have hpδ : δ t ∈ c.source := hpos ▸ hp
  have hγt := (hγ.1 t ht).contMDiffAt (hU.mem_nhds ht) |>.mdifferentiableAt (by simp)
  have hδt := (hδ.1 t htW).contMDiffAt (hW.mem_nhds htW) |>.mdifferentiableAt (by simp)
  have hv := congrArg (fun z =>
    ((trivializationAt (Fin N → ℝ) (TangentSpace 𝓘(ℝ, Fin N → ℝ)) p) z).2) heq
  rw [riemannianGeodesicPhase_coordinate_velocity p hp hγt
      (hγ.coordinate_derivatives ht p hp).1,
    riemannianGeodesicPhase_coordinate_velocity p hpδ hδt
      (hδ.coordinate_derivatives htW p hpδ).1] at hv
  have hfg : f t = g t := Prod.ext (congrArg c hpos) hv
  have hnear : ∀ᶠ s in 𝓝 t, s ∈ U ∧ s ∈ W ∧ γ s ∈ c.source ∧ δ s ∈ c.source := by
    filter_upwards [hU.mem_nhds ht, hW.mem_nhds htW,
      hγt.continuousAt.eventually ((isOpen_extChartAt_source p).mem_nhds hp),
      hδt.continuousAt.eventually ((isOpen_extChartAt_source p).mem_nhds hpδ)]
      with s hs hsW hsγ hsδ
    exact ⟨hs, hsW, hsγ, hsδ⟩
  have hf : ∀ᶠ s in 𝓝 t, HasDerivAt f (V (f s)) s := by
    filter_upwards [hnear] with s hs
    exact (hγ.coordinate_derivatives hs.1 p hs.2.2.1).1.prodMk
      (hγ.coordinate_derivatives hs.1 p hs.2.2.1).2
  have hg : ∀ᶠ s in 𝓝 t, HasDerivAt g (V (g s)) s := by
    filter_upwards [hnear] with s hs
    exact (hδ.coordinate_derivatives hs.2.1 p hs.2.2.2).1.prodMk
      (hδ.coordinate_derivatives hs.2.1 p hs.2.2.2).2
  have hV : ContDiffAt ℝ 1 V (f t) :=
    (geodesicSpray_contDiffAt (riemannianChartMetric_contDiffAt p (c.map_source hp))
      (riemannianChartInverse_contDiffAt p (c.map_source hp)) (f t).2).of_le (by simp)
  obtain ⟨K, S, hS, hLip⟩ := hV.exists_lipschitzOnWith
  have hfin := hf.self_of_nhds.continuousAt.eventually hS
  have hgin := hg.self_of_nhds.continuousAt.eventually (hfg ▸ hS)
  have he : f =ᶠ[𝓝 t] g := ODE_solution_unique_of_eventually
    (v := fun _ => V) (s := fun _ => S) (Eventually.of_forall fun _ => hLip)
    (hf.and hfin) (hg.and hgin) hfg
  have hcurves : γ =ᶠ[𝓝 t] δ := by
    filter_upwards [he, hnear] with s hs hsource
    exact c.injOn hsource.2.2.1 hsource.2.2.2 (congrArg Prod.fst hs)
  filter_upwards [hcurves.eventually_nhds] with s hs
  exact riemannianGeodesicPhase_eq_of_eventuallyEq hs

theorem IsRiemannianGeodesicOn.phase_eqOn [T2Space M]
    {γ δ : ℝ → M} {U : Set ℝ}
    (hγ : IsRiemannianGeodesicOn (N := N) γ U)
    (hδ : IsRiemannianGeodesicOn (N := N) δ U)
    (hU : IsOpen U) (hconnected : IsPreconnected U) {t : ℝ} (ht : t ∈ U)
    (heq : riemannianGeodesicPhase (N := N) γ t = riemannianGeodesicPhase δ t) :
    EqOn (riemannianGeodesicPhase (N := N) γ) (riemannianGeodesicPhase δ) U := by
  have : PreconnectedSpace U := isPreconnected_iff_preconnectedSpace.mp hconnected
  have : T2Space (TangentBundle 𝓘(ℝ, Fin N → ℝ) M) := tangentBundle_t2Space
  let S := {s : U | riemannianGeodesicPhase (N := N) γ s = riemannianGeodesicPhase δ s}
  have hclosed : IsClosed S := by
    apply isClosed_eq
    · exact continuous_iff_continuousAt.mpr fun s =>
        (riemannianGeodesicPhase_continuousAt hU hγ.1 s.2).comp continuousAt_subtype_val
    · exact continuous_iff_continuousAt.mpr fun s =>
        (riemannianGeodesicPhase_continuousAt hU hδ.1 s.2).comp continuousAt_subtype_val
  have hopen : IsOpen S := by
    apply isOpen_iff_mem_nhds.mpr
    intro s hs
    exact continuousAt_subtype_val.preimage_mem_nhds
      (hγ.phase_eventuallyEq hδ hU hU s.2 s.2 hs)
  have hall := (show IsClopen S from ⟨hclosed, hopen⟩).eq_univ ⟨⟨t, ht⟩, heq⟩
  intro s hs
  exact show (⟨s, hs⟩ : U) ∈ S by rw [hall]; trivial

end BryantVerification.GlobalRadialChart
