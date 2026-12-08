import BryantVerification.RadialCompleteGeodesicEndpoint

/-! # Endpoint limits on a finite geodesic interval -/

namespace BryantVerification.GlobalRadialChart

open Set Filter MeasureTheory Bundle Manifold
open scoped Topology Manifold ContDiff Bundle ENNReal NNReal

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Fin N → ℝ) M] [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin N → ℝ) M]

omit [CompleteSpace M] [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)] in
private theorem edist_le_interval_speed_mul_time
    {γ : ℝ → M} {a T s t : ℝ} {C : ℝ≥0}
    (hγ : ContMDiffOn 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) 1 γ (Ioo a T))
    (hspeed : ∀ u ∈ Ioo a T,
      ‖mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) γ u 1‖ₑ ≤ (C : ℝ≥0∞))
    (hs : a < s) (hst : s ≤ t) (ht : t < T) :
    edist (γ s) (γ t) ≤ (C : ℝ≥0∞) * ENNReal.ofReal (t - s) := by
  have hsub : Icc s t ⊆ Ioo a T := fun u hu => ⟨hs.trans_le hu.1, hu.2.trans_lt ht⟩
  rw [IsRiemannianManifold.out (I := 𝓘(ℝ, Fin N → ℝ))]
  apply (Manifold.riemannianEDist_le_pathELength (hγ.mono hsub) rfl rfl hst).trans
  rw [Manifold.pathELength_eq_lintegral_mfderiv_Icc]
  calc
    _ ≤ ∫⁻ _u in Icc s t, (C : ℝ≥0∞) :=
      setLIntegral_mono' measurableSet_Icc (fun u hu => hspeed u (hsub hu))
    _ = _ := by simp [Real.volume_Icc]

theorem IsRiemannianGeodesicOn.exists_position_limit_Ioo
    {γ : ℝ → M} {a T : ℝ} (h : IsRiemannianGeodesicOn (N := N) γ (Ioo a T))
    (haT : a < T) : ∃ p : M, Tendsto γ (𝓝[<] T) (𝓝 p) := by
  let t₀ := (a + T) / 2
  have ht₀ : t₀ ∈ Ioo a T := by dsimp [t₀]; constructor <;> linarith
  let C := ‖mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) γ t₀ 1‖₊
  have hspeed : ∀ t ∈ Ioo a T,
      ‖mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) γ t 1‖ₑ ≤ (C : ℝ≥0∞) := by
    intro t ht
    have heq := h.speed_constant isOpen_Ioo (convex_Ioo a T).isPreconnected ht ht₀
    rw [← ofReal_norm, heq]
    exact (ofReal_norm _).le
  have hLip : LipschitzOnWith C γ (Ioo a T) := by
    intro s hs t ht
    rcases le_total s t with hst | hts
    · have hd : edist s t = ENNReal.ofReal (t - s) := by
        rw [edist_dist, Real.dist_eq, abs_of_nonpos (sub_nonpos.mpr hst), neg_sub]
      rw [hd]
      exact edist_le_interval_speed_mul_time h.1 hspeed hs.1 hst ht.2
    · have hd : edist s t = ENNReal.ofReal (s - t) := by
        rw [edist_dist, Real.dist_eq, abs_of_nonneg (sub_nonneg.mpr hts)]
      rw [hd, edist_comm (γ s)]
      exact edist_le_interval_speed_mul_time h.1 hspeed ht.1 hts hs.2
  have hid : Tendsto (id : ℝ → ℝ) (𝓝[<] T) (𝓝 T) := nhdsWithin_le_nhds
  have hc : Cauchy (𝓝[<] T) := by simpa using hid.cauchy_map
  have htail : Ioo a T ∈ 𝓝[<] T :=
    mem_nhdsLT_iff_exists_Ioo_subset.mpr ⟨a, haT, Subset.rfl⟩
  exact cauchy_map_iff_exists_tendsto.mp
    (hc.map_of_le hLip.uniformContinuousOn (le_principal_iff.mpr htail))

theorem IsRiemannianGeodesicOn.extends_in_endpoint_chart_Ioo [Nonempty (Fin N)]
    {γ : ℝ → M} {a T : ℝ} (h : IsRiemannianGeodesicOn (N := N) γ (Ioo a T))
    (haT : a < T) :
    ∃ p : M, ∃ c, a ≤ c ∧ c < T ∧
      ∃ γext velocityExt : ℝ → (Fin N → ℝ), ∃ vT : Fin N → ℝ, ∃ ε > (0 : ℝ),
        Tendsto γ (𝓝[<] T) (𝓝 p) ∧
        EqOn (fun t => extChartAt 𝓘(ℝ, Fin N → ℝ) p (γ t)) γext (Ioo c T) ∧
        EqOn (deriv (fun t => extChartAt 𝓘(ℝ, Fin N → ℝ) p (γ t))) velocityExt (Ioo c T) ∧
        γext T = extChartAt 𝓘(ℝ, Fin N → ℝ) p p ∧ velocityExt T = vT ∧
        Tendsto (deriv (fun t => extChartAt 𝓘(ℝ, Fin N → ℝ) p (γ t)))
          (𝓝[<] T) (𝓝 vT) ∧
        ∀ t ∈ Ioo c (T + ε), HasDerivAt γext (velocityExt t) t ∧
          HasDerivAt velocityExt
            (geodesicAcceleration (riemannianChartMetric p) (riemannianChartInverse p)
              (γext t) (velocityExt t)) t := by
  obtain ⟨p, hp⟩ := h.exists_position_limit_Ioo haT
  have hsource := mem_extChartAt_source (I := 𝓘(ℝ, Fin N → ℝ)) p
  have hev := hp.eventually ((isOpen_extChartAt_source p).mem_nhds hsource)
  obtain ⟨b, hb, hchart⟩ := mem_nhdsLT_iff_exists_Ioo_subset.mp hev
  let c := max a b
  have hcT : c < T := max_lt haT hb
  have hchart' : ∀ t ∈ Ioo c T, γ t ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).source :=
    fun t ht => hchart ⟨(le_max_right a b).trans_lt ht.1, ht.2⟩
  have hc : ContinuousAt (extChartAt 𝓘(ℝ, Fin N → ℝ) p) p :=
    (mdifferentiableAt_extChartAt (I := 𝓘(ℝ, Fin N → ℝ))
      (by simpa only [extChartAt_source] using hsource)).continuousAt
  have hd := fun (t : ℝ) (ht : t ∈ Ioo c T) =>
    h.coordinate_derivatives ⟨(le_max_left a b).trans_lt ht.1, ht.2⟩ p (hchart' t ht)
  obtain ⟨γext, velocityExt, vT, ε, hε, hγ, hv, hposition, hvelocity, hvlimit, hode⟩ :=
    riemannian_chart_geodesic_extends_past_position_limit p
      ((extChartAt 𝓘(ℝ, Fin N → ℝ) p).map_source hsource)
      (fun t ht => (extChartAt 𝓘(ℝ, Fin N → ℝ) p).map_source (hchart' t ht))
      hcT (hc.tendsto.comp hp) (fun t ht => (hd t ht).1) (fun t ht => (hd t ht).2)
  exact ⟨p, c, le_max_left a b, hcT, γext, velocityExt, vT, ε, hε, hp,
    hγ, hv, hposition, hvelocity, hvlimit, hode⟩

end BryantVerification.GlobalRadialChart
