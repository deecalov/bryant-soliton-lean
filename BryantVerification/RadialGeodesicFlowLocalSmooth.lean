import BryantVerification.RadialGeodesicPhaseCoordinates
import BryantVerification.RadialRiemannianGeodesicFlowLaw

/-! # Common-neighborhood smoothness of the constructed intrinsic geodesic flow -/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold Metric
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} [Nonempty (Fin N)] {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Fin N → ℝ) M] [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin N → ℝ) M]

theorem completeGeodesicFlow_smooth_near_zero
    (q : TangentBundle 𝓘(ℝ, Fin N → ℝ) M) :
    ∃ U : Set (TangentBundle 𝓘(ℝ, Fin N → ℝ) M), IsOpen U ∧ q ∈ U ∧
      ∃ ε > (0 : ℝ),
        ContMDiffOn ((𝓘(ℝ, Fin N → ℝ).prod 𝓘(ℝ, Fin N → ℝ)).prod 𝓘(ℝ, ℝ))
          (𝓘(ℝ, Fin N → ℝ).prod 𝓘(ℝ, Fin N → ℝ)) ∞
          (fun z => completeGeodesicFlow z.1 z.2) (U ×ˢ Ioo (-ε) ε) := by
  let I := 𝓘(ℝ, Fin N → ℝ).prod 𝓘(ℝ, Fin N → ℝ)
  let χ := extChartAt I q
  let c := extChartAt 𝓘(ℝ, Fin N → ℝ) q.proj
  let z₀ := χ q
  have hqsource : q ∈ χ.source := mem_extChartAt_source q
  have hz₀ : z₀.1 ∈ c.target := by
    have h := χ.map_source hqsource
    rw [tangent_extChartAt_target] at h
    exact h.1
  obtain ⟨r, hr, ε, hε, Φ, hΦ, hM, hsol⟩ :=
    exists_smooth_riemannian_chart_geodesic_family q.proj hz₀ z₀.2
  let J := Ioo (-ε) ε
  have hJ : IsOpen J := isOpen_Ioo
  have h0 : (0 : ℝ) ∈ J := ⟨by linarith, hε⟩
  let κ := fun z : (Fin N → ℝ) × (Fin N → ℝ) => fun t => c.symm (Φ (z, t)).1
  have hκsmooth (z) (hz : z ∈ ball z₀ r) :
      ContMDiffOn 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ (κ z) J :=
    hM.comp (contDiff_const.prodMk contDiff_id).contMDiff.contMDiffOn
      (fun _ ht => ⟨hz, ht⟩)
  have hκgeo (z) (hz : z ∈ ball z₀ r) : IsRiemannianGeodesicOn (N := N) (κ z) J :=
    chart_geodesic_is_riemannian q.proj ((hκsmooth z hz).of_le (by simp))
      (fun t ht => ((hsol z hz).2 t ht).1)
      (fun t ht => ((hsol z hz).2 t ht).2.1)
      (fun t ht => ((hsol z hz).2 t ht).2.2)
  have hκphase (z) (hz : z ∈ ball z₀ r) (t) (ht : t ∈ J) :
      riemannianGeodesicPhase (N := N) (κ z) t = χ.symm (Φ (z, t)) :=
    chart_curve_phase_eq_inverse q hJ ((hκsmooth z hz).of_le (by simp))
      (fun s hs => ((hsol z hz).2 s hs).1)
      (fun s hs => ((hsol z hz).2 s hs).2.1) ht
  let U := χ.source ∩ χ ⁻¹' ball z₀ r
  have hχsmooth : ContMDiffOn I 𝓘(ℝ, (Fin N → ℝ) × (Fin N → ℝ)) ∞ χ χ.source := by
    simpa only [χ, extChartAt_source] using!
      (contMDiffOn_extChartAt (I := I) (x := q) (n := ∞))
  have hU : IsOpen U := hχsmooth.continuousOn.isOpen_inter_preimage
    (isOpen_extChartAt_source q) isOpen_ball
  have hqU : q ∈ U := ⟨hqsource, mem_ball_self hr⟩
  have hsmooth : ContMDiffOn 𝓘(ℝ, ((Fin N → ℝ) × (Fin N → ℝ)) × ℝ) I ∞
      (fun z => χ.symm (Φ z)) (ball z₀ r ×ˢ J) := by
    apply (contMDiffOn_extChartAt_symm (I := I) q).comp hΦ.contMDiffOn
    intro z hz
    rw [tangent_extChartAt_target]
    exact ⟨((hsol z.1 hz.1).2 z.2 hz.2).1, mem_univ _⟩
  have hparam : ContMDiffOn (I.prod 𝓘(ℝ, ℝ))
      𝓘(ℝ, ((Fin N → ℝ) × (Fin N → ℝ)) × ℝ) ∞
      (fun z : TangentBundle 𝓘(ℝ, Fin N → ℝ) M × ℝ => (χ z.1, z.2)) (U ×ˢ J) :=
    ((hχsmooth.mono inter_subset_left).comp contMDiffOn_fst mapsTo_fst_prod).prodMk_space
      contMDiffOn_snd
  have hcomp := hsmooth.comp hparam (fun z hz => ⟨hz.1.2, hz.2⟩)
  refine ⟨U, hU, hqU, ε, hε, ?_⟩
  apply hcomp.congr
  intro z hz
  have hinit : riemannianGeodesicPhase (N := N) (κ (χ z.1)) 0 = z.1 := by
    rw [hκphase (χ z.1) hz.1.2 0 h0, (hsol (χ z.1) hz.1.2).1]
    exact χ.left_inv hz.1.1
  have hactual := (completeGeodesicCurve_isGeodesic z.1).mono_open hJ (subset_univ J)
  have heq := hactual.phase_eqOn (hκgeo (χ z.1) hz.1.2) hJ
    (convex_Ioo (-ε) ε).isPreconnected h0
    ((completeGeodesicCurve_initial_phase z.1).trans hinit.symm)
  exact (heq hz.2).trans (hκphase (χ z.1) hz.1.2 z.2 hz.2)

end BryantVerification.GlobalRadialChart
