import BryantVerification.RadialRiemannianGeodesic

/-! # Locality and gluing of the intrinsic geodesic equation -/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Fin N → ℝ) M]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]

theorem isRiemannianGeodesicOn_of_coordinate_derivatives
    {γ : ℝ → M} {U : Set ℝ} (hU : IsOpen U)
    (hγ : ContMDiffOn 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) 1 γ U)
    (hODE : ∀ t ∈ U, ∀ p : M,
      γ t ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).source →
      HasDerivAt (fun r => extChartAt 𝓘(ℝ, Fin N → ℝ) p (γ r))
        (deriv (fun r => extChartAt 𝓘(ℝ, Fin N → ℝ) p (γ r)) t) t ∧
      HasDerivAt (deriv (fun r => extChartAt 𝓘(ℝ, Fin N → ℝ) p (γ r)))
        (geodesicAcceleration (riemannianChartMetric p) (riemannianChartInverse p)
          (extChartAt 𝓘(ℝ, Fin N → ℝ) p (γ t))
          (deriv (fun r => extChartAt 𝓘(ℝ, Fin N → ℝ) p (γ r)) t)) t) :
    IsRiemannianGeodesicOn (N := N) γ U := by
  refine ⟨hγ, ?_⟩
  intro t ht p hp
  have hcont := (hγ t ht).contMDiffAt (hU.mem_nhds ht) |>.continuousAt
  have hnear : ∀ᶠ s in 𝓝 t, s ∈ U ∧ γ s ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).source := by
    filter_upwards [hU.mem_nhds ht,
      hcont.eventually ((isOpen_extChartAt_source p).mem_nhds hp)] with s hs hsp
    exact ⟨hs, hsp⟩
  obtain ⟨a, b, ⟨hat, htb⟩, hab⟩ := mem_nhds_iff_exists_Ioo_subset.mp hnear
  exact ⟨a, b, hat, htb, fun s hs => (hab hs).1,
    deriv (fun r => extChartAt 𝓘(ℝ, Fin N → ℝ) p (γ r)),
    fun s hs => ⟨(hab hs).2, hODE s (hab hs).1 p (hab hs).2⟩⟩

theorem isRiemannianGeodesicOn_of_local_germs
    {γ : ℝ → M} {U : Set ℝ} (hU : IsOpen U)
    (h : ∀ t ∈ U, ∃ δ : ℝ → M, ∃ W : Set ℝ, IsOpen W ∧ t ∈ W ∧
      IsRiemannianGeodesicOn (N := N) δ W ∧ γ =ᶠ[𝓝 t] δ) :
    IsRiemannianGeodesicOn (N := N) γ U := by
  apply isRiemannianGeodesicOn_of_coordinate_derivatives hU
  · intro t ht
    obtain ⟨δ, W, hW, htW, hδ, heq⟩ := h t ht
    exact ((hδ.1 t htW).contMDiffAt (hW.mem_nhds htW)
      |>.congr_of_eventuallyEq heq).contMDiffWithinAt
  · intro t ht p hp
    obtain ⟨δ, W, hW, htW, hδ, heq⟩ := h t ht
    have hcoord := heq.fun_comp (extChartAt 𝓘(ℝ, Fin N → ℝ) p)
    simp only [Function.comp_def] at hcoord
    have hd := hδ.coordinate_derivatives htW p (heq.eq_of_nhds ▸ hp)
    constructor
    · rw [hcoord.deriv_eq]
      exact hd.1.congr_of_eventuallyEq hcoord
    · rw [hcoord.eq_of_nhds, hcoord.deriv_eq]
      exact hd.2.congr_of_eventuallyEq hcoord.deriv

theorem IsRiemannianGeodesicOn.mono_open
    {γ : ℝ → M} {U W : Set ℝ} (h : IsRiemannianGeodesicOn (N := N) γ U)
    (hW : IsOpen W) (hsub : W ⊆ U) : IsRiemannianGeodesicOn (N := N) γ W :=
  isRiemannianGeodesicOn_of_coordinate_derivatives hW (h.1.mono hsub)
    (fun _ ht p hp => h.coordinate_derivatives (hsub ht) p hp)

theorem IsRiemannianGeodesicOn.congr_open
    {γ δ : ℝ → M} {U : Set ℝ} (h : IsRiemannianGeodesicOn (N := N) γ U)
    (hU : IsOpen U) (heq : EqOn δ γ U) : IsRiemannianGeodesicOn (N := N) δ U := by
  apply isRiemannianGeodesicOn_of_local_germs hU
  intro t ht
  exact ⟨γ, U, hU, ht, h, Filter.eventuallyEq_of_mem (hU.mem_nhds ht) heq⟩

end BryantVerification.GlobalRadialChart
