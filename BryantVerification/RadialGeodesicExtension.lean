import BryantVerification.RadialGeodesicIntervalEndpoint
import BryantVerification.RadialGeodesicLocality
import BryantVerification.RadialRiemannianGeodesicAtlas
import BryantVerification.RadialRiemannianGeodesicPhase
import Mathlib.Analysis.Calculus.ContDiff.Deriv

/-! # Actual continuation of an intrinsic geodesic past a finite endpoint -/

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

theorem IsRiemannianGeodesicOn.extends_past_right_endpoint
    {γ : ℝ → M} {a T : ℝ} (h : IsRiemannianGeodesicOn (N := N) γ (Ioo a T))
    (haT : a < T) :
    ∃ ε > (0 : ℝ), ∃ β : ℝ → M,
      IsRiemannianGeodesicOn (N := N) β (Ioo a (T + ε)) ∧
      EqOn γ β (Ioo a T) ∧
      Tendsto (riemannianGeodesicPhase (N := N) γ) (𝓝[<] T)
        (𝓝 (riemannianGeodesicPhase β T)) := by
  classical
  obtain ⟨p, c, hac, hcT, x, v, vT, ε, hε, hp, hx, hv, hxT, hvT, hvlimit, hode⟩ :=
    h.extends_in_endpoint_chart_Ioo haT
  let chart := extChartAt 𝓘(ℝ, Fin N → ℝ) p
  have hT : T ∈ Ioo c (T + ε) := ⟨hcT, by linarith⟩
  have hxchart : x T ∈ chart.target := hxT ▸ chart.map_source (mem_extChartAt_source p)
  obtain ⟨b, hbT, hb⟩ := mem_nhdsLT_iff_exists_Ioo_subset.mp
    (hp.eventually ((isOpen_extChartAt_source (I := 𝓘(ℝ, Fin N → ℝ)) p).mem_nhds
      (mem_extChartAt_source (I := 𝓘(ℝ, Fin N → ℝ)) p)))
  have hnear : ∀ᶠ s in 𝓝 T,
      s ∈ Ioo c (T + ε) ∧ x s ∈ chart.target ∧ b < s := by
    filter_upwards [isOpen_Ioo.mem_nhds hT,
      (hode T hT).1.continuousAt.eventually ((isOpen_extChartAt_target p).mem_nhds hxchart),
      Ioi_mem_nhds hbT] with s hs hsx hsb
    exact ⟨hs, hsx, hsb⟩
  obtain ⟨d, e, ⟨hdT, hTe⟩, hde⟩ := mem_nhds_iff_exists_Ioo_subset.mp hnear
  have hxC1 : ContDiffOn ℝ 1 x (Ioo d e) := by
    rw [show (1 : ℕ∞ω) = 0 + 1 from rfl, contDiffOn_succ_iff_deriv_of_isOpen isOpen_Ioo]
    refine ⟨fun s hs => (hode s (hde hs).1).1.differentiableAt.differentiableWithinAt,
      by simp, ?_⟩
    rw [contDiffOn_zero]
    apply (HasDerivAt.continuousOn (fun s hs => (hode s (hde hs).1).2)).congr
    intro s hs
    exact (hode s (hde hs).1).1.deriv
  let η := fun s => chart.symm (x s)
  have hη : IsRiemannianGeodesicOn (N := N) η (Ioo d e) := by
    apply chart_geodesic_is_riemannian p
    · exact (contMDiffOn_extChartAt_symm p).comp hxC1.contMDiffOn
        (fun s hs => (hde hs).2.1)
    · exact fun s hs => (hde hs).2.1
    · exact fun s hs => (hode s (hde hs).1).1
    · exact fun s hs => (hode s (hde hs).1).2
  let β := fun s => if s < T then γ s else η s
  have hβη : EqOn β η (Ioo d e) := by
    intro s hs
    dsimp [β]
    split_ifs with hsT
    · have hsource : γ s ∈ chart.source := hb ⟨(hde hs).2.2, hsT⟩
      have hcs : s ∈ Ioo c T := ⟨(hde hs).1.1, hsT⟩
      dsimp [η]
      rw [← hx hcs, chart.left_inv hsource]
    · rfl
  have hβ : IsRiemannianGeodesicOn (N := N) β (Ioo a e) := by
    apply isRiemannianGeodesicOn_of_local_germs isOpen_Ioo
    intro s hs
    by_cases hsT : s < T
    · refine ⟨γ, Ioo a T, isOpen_Ioo, ⟨hs.1, hsT⟩, h, ?_⟩
      filter_upwards [Iio_mem_nhds hsT] with u hu
      simp only [β, show u < T from hu, ite_true]
    · have hds : d < s := hdT.trans_le (le_of_not_gt hsT)
      exact ⟨η, Ioo d e, isOpen_Ioo, ⟨hds, hs.2⟩, hη,
        Filter.eventuallyEq_of_mem (isOpen_Ioo.mem_nhds ⟨hds, hs.2⟩) hβη⟩
  have heq : EqOn γ β (Ioo a T) := by
    intro s hs
    simp only [β, hs.2, ite_true]
  refine ⟨e - T, sub_pos.mpr hTe, β, ?_, heq, ?_⟩
  · simpa only [add_sub_cancel] using hβ
  · have hcont := riemannianGeodesicPhase_continuousAt isOpen_Ioo hβ.1
      (show T ∈ Ioo a e from ⟨haT, hTe⟩)
    apply (hcont.tendsto.mono_left nhdsWithin_le_nhds).congr'
    have htail : Ioo a T ∈ 𝓝[<] T :=
      mem_nhdsLT_iff_exists_Ioo_subset.mpr ⟨a, haT, Subset.rfl⟩
    filter_upwards [htail] with s hs
    exact (riemannianGeodesicPhase_eq_of_eventuallyEq
      (Filter.eventuallyEq_of_mem (isOpen_Ioo.mem_nhds hs) heq)).symm

end BryantVerification.GlobalRadialChart
