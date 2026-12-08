import BryantSymmetry.ChartReading

/-! The weak equations on the sphere for a rough field read from a cover by charts.

A rough field `(W, u)` of the sphere on a window `(a, c)`, `c ≤ 1`. Suppose that for every
time `t₀` of the window and every point `θ₀` of the sphere there is a chart of the manifold
(identified with the cylinder), with a continuous field `v` solving the weak heat system of
the chart on a compact set `K` (`CylinderChartWeak`), such that the chart point over
`(t₀, θ₀)` at some axial height lies in the interior of `K` and `(W, u)` is read from `v` on
`K`. Then `(W, u)` is a weak solution on the window in the sense of `SphereWeakForm`
(`weakSphereHeat_of_chart_cover`): these are the hypotheses of
`weak_cylinder_limit_window_estimate`.

Steps: a box around the interior point (`exists_chart_box`), continuity of the rough field
(`rough_continuousAt_of_chart`), the frame near `θ₀` and continuous extensions of the
coefficients, the local weak equations from the chart (`localWeak_of_chart`), and the gluing
(`sphereVectorWeakIdentity_of_local`, `sphereScalarWeakIdentity_of_local`). -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open DifferentialGeometry.Geometry.Metric DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open DifferentialGeometry.Integral.Measure
open BryantVerification.CylinderGradient
open BryantVerification.ParabolicLp BryantVerification.Killing
open BryantVerification.CGHCoordinates BryantVerification.UpstreamAdapter BryantVerification.Symmetry
open BryantVerification.CylinderVector BryantVerification.Angular
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "E2" => EuclideanSpace ℝ (Fin 2)
local notation "ST" => WithLp 2 (ℝ × E3)
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩
private local instance : MeasurableSpace SpatialNeckSphere := borel SpatialNeckSphere
private local instance : BorelSpace SpatialNeckSphere := ⟨rfl⟩
private local instance : ∀ y : SpatialNeckSphere, NormedAddCommGroup (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (EuclideanSpace ℝ (Fin 2)))
private local instance : ∀ y : SpatialNeckSphere, NormedSpace ℝ (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (EuclideanSpace ℝ (Fin 2)))

section Manifold

variable {N : Type*} [TopologicalSpace N] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) N]
  [IsManifold I3 ∞ N] [T2Space N] [SigmaCompactSpace N]

attribute [local instance] cghSupCharted cghSup_isManifold

variable (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N)

omit [IsManifold I3 ∞ N] [T2Space N] [SigmaCompactSpace N] in
/-- **A box around an interior point.** If the chart point over `(t₀, θ₀)` at the axial height
`ζ₀` lies in the interior of `K`, then so do the chart points over a product of a time
interval, a compact neighbourhood of `θ₀` and an axial interval. -/
theorem exists_chart_box {α : N} {b : OrthonormalBasis (Fin 3) ℝ E3} {τ : ℝ} {y₀ : Model 3}
    {K : Set ST} {t₀ : ℝ} {θ₀ : SpatialNeckSphere} {ζ₀ : ℝ}
    (hsrc : e (θ₀, ζ₀) ∈ (chartAt (Model 3) α).source)
    (hint : (shiftedRealHomeomorph b τ y₀).symm (t₀, extChartAt (model 3) α (e (θ₀, ζ₀))) ∈
      interior K)
    {Nb : Set SpatialNeckSphere} (hNb : Nb ∈ 𝓝 θ₀) {a c : ℝ} (ht₀ : t₀ ∈ Ioo a c) :
    ∃ ε > 0, ∃ δ > 0, ∃ B : Set SpatialNeckSphere, IsCompact B ∧ B ∈ 𝓝 θ₀ ∧ B ⊆ Nb ∧
      Icc (t₀-ε) (t₀+ε) ⊆ Ioo a c ∧
      e '' (B ×ˢ Icc (ζ₀-δ) (ζ₀+δ)) ⊆ (chartAt (Model 3) α).source ∧
      (shiftedRealHomeomorph b τ y₀) ⁻¹' (Icc (t₀-ε) (t₀+ε) ×ˢ
        ((extChartAt (model 3) α) '' (e '' (B ×ˢ Icc (ζ₀-δ) (ζ₀+δ))))) ⊆ interior K := by
  have hsrcE : (extChartAt (model 3) α).source = (chartAt (Model 3) α).source :=
    extChartAt_source (I := model 3) α
  let Φ : ℝ × SpatialNeckCylinder → ST := fun p =>
    (shiftedRealHomeomorph b τ y₀).symm (p.1, extChartAt (model 3) α (e p.2))
  have hec : Continuous (fun p : ℝ × SpatialNeckCylinder => e p.2) :=
    e.continuous.comp continuous_snd
  have hU : IsOpen {p : ℝ × SpatialNeckCylinder | e p.2 ∈ (chartAt (Model 3) α).source} :=
    (chartAt (Model 3) α).open_source.preimage hec
  have hΦ : ContinuousOn Φ {p : ℝ × SpatialNeckCylinder | e p.2 ∈ (chartAt (Model 3) α).source} :=
    (shiftedRealHomeomorph b τ y₀).symm.continuous.comp_continuousOn
      (continuous_fst.continuousOn.prodMk
        ((continuousOn_extChartAt (I := model 3) α).comp hec.continuousOn
          (fun p hp => by rw [hsrcE]; exact hp)))
  have hO := (hΦ.isOpen_inter_preimage hU isOpen_interior (t := interior K)).inter
    ((isOpen_interior (s := Nb)).preimage (continuous_fst.comp continuous_snd :
      Continuous fun p : ℝ × SpatialNeckCylinder => p.2.1))
  have hp₀ : ((t₀, (θ₀, ζ₀)) : ℝ × SpatialNeckCylinder) ∈
      ({p : ℝ × SpatialNeckCylinder | e p.2 ∈ (chartAt (Model 3) α).source} ∩ Φ ⁻¹' interior K) ∩
        (fun p : ℝ × SpatialNeckCylinder => p.2.1) ⁻¹' interior Nb :=
    ⟨⟨hsrc, hint⟩, mem_interior_iff_mem_nhds.mpr hNb⟩
  obtain ⟨r, hr, hball⟩ := Metric.isOpen_iff.mp hO _ hp₀
  have hmem : ∀ (t : ℝ) (θ : SpatialNeckSphere) (ζ : ℝ), |t - t₀| < r → dist θ θ₀ < r →
      |ζ - ζ₀| < r → ((t, (θ, ζ)) : ℝ × SpatialNeckCylinder) ∈
      ({p : ℝ × SpatialNeckCylinder | e p.2 ∈ (chartAt (Model 3) α).source} ∩ Φ ⁻¹' interior K) ∩
        (fun p : ℝ × SpatialNeckCylinder => p.2.1) ⁻¹' interior Nb := by
    intro t θ ζ h1 h2 h3
    apply hball
    rw [Metric.mem_ball, Prod.dist_eq, Prod.dist_eq]
    exact max_lt (by rwa [Real.dist_eq]) (max_lt h2 (by rwa [Real.dist_eq]))
  have hεpos : 0 < min (r/2) (min ((t₀-a)/2) ((c-t₀)/2)) :=
    lt_min (by positivity) (lt_min (by linarith [ht₀.1]) (by linarith [ht₀.2]))
  have he1 : min (r/2) (min ((t₀-a)/2) ((c-t₀)/2)) ≤ r/2 := min_le_left _ _
  have he2 : min (r/2) (min ((t₀-a)/2) ((c-t₀)/2)) ≤ (t₀-a)/2 :=
    (min_le_right _ _).trans (min_le_left _ _)
  have he3 : min (r/2) (min ((t₀-a)/2) ((c-t₀)/2)) ≤ (c-t₀)/2 :=
    (min_le_right _ _).trans (min_le_right _ _)
  have htI : ∀ t ∈ Icc (t₀ - min (r/2) (min ((t₀-a)/2) ((c-t₀)/2)))
      (t₀ + min (r/2) (min ((t₀-a)/2) ((c-t₀)/2))), |t - t₀| < r := by
    intro t ht
    rw [abs_lt]
    exact ⟨by linarith [ht.1], by linarith [ht.2]⟩
  have hζI : ∀ ζ ∈ Icc (ζ₀ - r/2) (ζ₀ + r/2), |ζ - ζ₀| < r := by
    intro ζ hζ
    rw [abs_lt]
    exact ⟨by linarith [hζ.1], by linarith [hζ.2]⟩
  have hθB : ∀ θ ∈ Metric.closedBall θ₀ (r/2), dist θ θ₀ < r := by
    intro θ hθ
    have := Metric.mem_closedBall.mp hθ
    linarith
  have h0 : |t₀ - t₀| < r := by simpa using hr
  have hζ0 : |ζ₀ - ζ₀| < r := by simpa using hr
  refine ⟨min (r/2) (min ((t₀-a)/2) ((c-t₀)/2)), hεpos, r/2, by positivity,
    Metric.closedBall θ₀ (r/2), ?_, Metric.closedBall_mem_nhds θ₀ (by positivity), ?_, ?_, ?_, ?_⟩
  · exact isCompact_univ.of_isClosed_subset Metric.isClosed_closedBall (subset_univ _)
  · intro θ hθ
    exact interior_subset (hmem t₀ θ ζ₀ h0 (hθB θ hθ) hζ0).2
  · intro t ht
    exact ⟨by linarith [ht.1], by linarith [ht.2]⟩
  · rintro _ ⟨q, hq, rfl⟩
    exact (hmem t₀ q.1 q.2 h0 (hθB q.1 hq.1) (hζI q.2 hq.2)).1.1
  · rintro z ⟨ht, _, ⟨q, hq, rfl⟩, hy⟩
    have hin := (hmem (shiftedRealCoordinates b τ y₀ z).1 q.1 q.2 (htI _ ht) (hθB q.1 hq.1)
      (hζI q.2 hq.2)).1.2
    have hz : Φ ((shiftedRealCoordinates b τ y₀ z).1, q) = z := by
      change (shiftedRealHomeomorph b τ y₀).symm
        ((shiftedRealCoordinates b τ y₀ z).1, extChartAt (model 3) α (e q)) = z
      have hy' : extChartAt (model 3) α (e q) = (shiftedRealCoordinates b τ y₀ z).2 := hy
      rw [hy']
      exact (shiftedRealHomeomorph b τ y₀).symm_apply_apply z
    have hin' : Φ ((shiftedRealCoordinates b τ y₀ z).1, q) ∈ interior K := hin
    rw [hz] at hin'
    exact hin'

/-- **The weak equations on the sphere for a rough field read from a cover by charts.** -/
theorem weakSphereHeat_of_chart_cover {a c : ℝ} (hc : c ≤ 1) (W : ℝ → RoughSphereVector)
    (u : ℝ → SpatialNeckSphere → ℝ)
    (hcover : ∀ t₀ ∈ Ioo a c, ∀ θ₀ : SpatialNeckSphere,
      ∃ (γ : ℝ → SmoothRiemannianMetric I3 N) (S : Set ℝ) (α : N)
        (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3) (Ω K : Set ST)
        (v : ST → Model 3) (ζ₀ : ℝ),
        CylinderChartWeak e γ S α b τ y₀ Ω K v ∧ ContinuousOn v K ∧
        e (θ₀, ζ₀) ∈ (chartAt (Model 3) α).source ∧
        (shiftedRealHomeomorph b τ y₀).symm (t₀, extChartAt (model 3) α (e (θ₀, ζ₀))) ∈
          interior K ∧
        ∀ z ∈ K, (cylVector e α (shiftedRealCoordinates b τ y₀ z).2 (v z) : E2 × ℝ) =
          (W (shiftedRealCoordinates b τ y₀ z).1
            (e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)).1,
          u (shiftedRealCoordinates b τ y₀ z).1
            (e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)).1)) :
    WeakSphereVectorHeat a c W ∧ WeakSphereScalarHeat a c u := by
  -- continuity of the rough field on the window
  have hWc : ∀ Y : SphereVector, ContinuousOn (fun p : ℝ × SpatialNeckSphere =>
      roundAngularMetric.inner p.2 (W p.1 p.2) (Y p.2)) (Ioo a c ×ˢ univ) := by
    rintro Y ⟨t₀, θ₀⟩ hp
    obtain ⟨γ, S, α, b, τ, y₀, Ω, K, v, ζ₀, hC, hv, hsrc, hint, hrep⟩ := hcover t₀ hp.1 θ₀
    exact ((rough_continuousAt_of_chart e (fun z hz => hC.chart z (hC.subset hz)) hv W u hrep
      hsrc hint).1 Y).continuousWithinAt
  have huc : ContinuousOn (fun p : ℝ × SpatialNeckSphere => u p.1 p.2) (Ioo a c ×ˢ univ) := by
    rintro ⟨t₀, θ₀⟩ hp
    obtain ⟨γ, S, α, b, τ, y₀, Ω, K, v, ζ₀, hC, hv, hsrc, hint, hrep⟩ := hcover t₀ hp.1 θ₀
    exact (rough_continuousAt_of_chart e (fun z hz => hC.chart z (hC.subset hz)) hv W u hrep
      hsrc hint).2.continuousWithinAt
  -- the local weak equations
  have hlocal : ∀ t₀ ∈ Ioo a c, ∀ θ₀ : SpatialNeckSphere,
      LocalVectorWeak W t₀ θ₀ ∧ LocalScalarWeak u t₀ θ₀ := by
    intro t₀ ht₀ θ₀
    obtain ⟨γ, S, α, b, τ, y₀, Ω, K, v, ζ₀, hC, hv, hsrc, hint, hrep⟩ := hcover t₀ ht₀ θ₀
    obtain ⟨ε, hε, δ, hδ, B, hBc, hBθ, hBNb, hIcc, hKN, hboxi⟩ :=
      exists_chart_box e hsrc hint (sphereFrameNhd_mem_nhds θ₀) ht₀
    have hbox := hboxi.trans interior_subset
    -- the axial cut-off
    let f : ContDiffBump ζ₀ := ⟨δ/2, δ, by positivity, by linarith⟩
    have hζJ : tsupport (f : ℝ → ℝ) ⊆ Icc (ζ₀-δ) (ζ₀+δ) := by
      rw [f.tsupport_eq, Real.closedBall_eq_Icc]
    -- continuous extensions of the coefficients
    have hswap : ∀ {G : ℝ × SpatialNeckSphere → ℝ}, ContinuousOn G (Ioo a c ×ˢ univ) →
        ContinuousOn (fun q : SpatialNeckCylinder => G (q.2, q.1))
          ((univ : Set SpatialNeckSphere) ×ˢ Icc (t₀-ε) (t₀+ε)) := fun hG =>
      hG.comp continuous_swap.continuousOn (fun q hq => ⟨hIcc hq.2, mem_univ _⟩)
    obtain ⟨w₁, hw₁, hw₁e⟩ := exists_continuous_extension_slab (hswap (hWc (sphereFrameFst θ₀)))
    obtain ⟨w₂, hw₂, hw₂e⟩ := exists_continuous_extension_slab (hswap (hWc (sphereFrameSnd θ₀)))
    obtain ⟨u₀, hu₀, hu₀e⟩ := exists_continuous_extension_slab (hswap huc)
    have hε1 : t₀ + ε ≤ 1 :=
      ((hIcc (right_mem_Icc.mpr (by linarith))).2.le).trans hc
    refine localWeak_of_chart e hC W u hε hε1 hBc hBθ isCompact_Icc f.contDiff f.hasCompactSupport
      (f.integral_pos (μ := volume)).ne' hζJ hKN hbox (fun z hz => hrep z (hbox hz))
      (sphereFrameFst θ₀) (sphereFrameSnd θ₀) w₁ w₂ u₀ hw₁ hw₂ hu₀ ?_ hu₀e
    intro θ hθ t ht
    rw [hw₁e θ t ht, hw₂e θ t ht]
    exact sphereFrame_expand θ₀ (hBNb hθ) (W t θ)
  exact ⟨WeakSphereVectorHeat.of_joint hWc
      (sphereVectorWeakIdentity_of_local hc hWc (fun t₀ ht₀ θ₀ => (hlocal t₀ ht₀ θ₀).1)),
    WeakSphereScalarHeat.of_joint huc
      (sphereScalarWeakIdentity_of_local hc huc (fun t₀ ht₀ θ₀ => (hlocal t₀ ht₀ θ₀).2))⟩

end Manifold

end BryantVerification.VectorTransport
