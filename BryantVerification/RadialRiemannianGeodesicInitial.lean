import BryantVerification.RadialRiemannianLocalFamily
import BryantVerification.RadialRiemannianGeodesicPhase

/-! # Local intrinsic geodesics with a prescribed genuine tangent vector -/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold Metric
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Fin N → ℝ) M]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]

theorem exists_local_riemannian_geodesic_with_phase
    (q : TangentBundle 𝓘(ℝ, Fin N → ℝ) M) :
    ∃ ε > (0 : ℝ), ∃ γ : ℝ → M,
      IsRiemannianGeodesicOn (N := N) γ (Ioo (-ε) ε) ∧
      riemannianGeodesicPhase γ 0 = q := by
  let p := q.proj
  let e := trivializationAt (Fin N → ℝ) (TangentSpace 𝓘(ℝ, Fin N → ℝ)) p
  let c := extChartAt 𝓘(ℝ, Fin N → ℝ) p
  let x := c p
  let w := e.continuousLinearMapAt ℝ p q.2
  have hp : p ∈ c.source := mem_extChartAt_source p
  have hx : x ∈ c.target := c.map_source hp
  obtain ⟨r, hr, ε, hε, Φ, hΦ, hM, hsol⟩ :=
    exists_smooth_riemannian_chart_geodesic_family p hx w
  have hz : (x, w) ∈ ball (x, w) r := mem_ball_self hr
  have hzero := (hsol (x, w) hz).1
  have ht0 : (0 : ℝ) ∈ Ioo (-ε) ε := ⟨by linarith, hε⟩
  let γ := fun t => c.symm (Φ ((x, w), t)).1
  have hparam : ContDiff ℝ ∞ (fun t : ℝ => ((x, w), t)) := contDiff_const.prodMk contDiff_id
  have hcurve : ContMDiffOn 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ γ (Ioo (-ε) ε) :=
    hM.comp hparam.contMDiff.contMDiffOn (fun _ ht => ⟨hz, ht⟩)
  have hγ : IsRiemannianGeodesicOn (N := N) γ (Ioo (-ε) ε) :=
    chart_geodesic_is_riemannian p (hcurve.of_le (by simp))
      (fun t ht => ((hsol (x, w) hz).2 t ht).1)
      (fun t ht => ((hsol (x, w) hz).2 t ht).2.1)
      (fun t ht => ((hsol (x, w) hz).2 t ht).2.2)
  have hγ0 : γ 0 = p := by
    dsimp [γ]
    rw [hzero]
    exact c.left_inv hp
  have hcoord : (fun t => c (γ t)) =ᶠ[𝓝 0] (fun t => (Φ ((x, w), t)).1) := by
    filter_upwards [isOpen_Ioo.mem_nhds ht0] with t ht
    exact c.right_inv ((hsol (x, w) hz).2 t ht).1
  have hd : HasDerivAt (fun t => c (γ t)) w 0 := by
    have hd := (((hsol (x, w) hz).2 0 ht0).2.1).congr_of_eventuallyEq hcoord
    simpa only [hzero] using hd
  have hbase : p ∈ e.baseSet := FiberBundle.mem_baseSet_trivializationAt' p
  have hγbase : γ 0 ∈ e.baseSet := hγ0 ▸ hbase
  refine ⟨ε, hε, γ, hγ, ?_⟩
  apply e.injOn (e.mem_source.mpr hγbase) (e.mem_source.mpr hbase)
  apply Prod.ext
  · change (e (riemannianGeodesicPhase γ 0)).1 = (e q).1
    rw [e.coe_fst' (x := riemannianGeodesicPhase γ 0) hγbase, e.coe_fst' (x := q) hbase]
    exact hγ0
  · have hγsource : γ 0 ∈ c.source := by rw [hγ0]; exact hp
    change ((trivializationAt (Fin N → ℝ) (TangentSpace 𝓘(ℝ, Fin N → ℝ)) p)
      (riemannianGeodesicPhase γ 0)).2 = (e q).2
    rw [riemannianGeodesicPhase_coordinate_velocity p hγsource
      ((hcurve 0 ht0).contMDiffAt (isOpen_Ioo.mem_nhds ht0) |>.mdifferentiableAt (by simp)) hd]
    exact e.continuousLinearMapAt_apply_of_mem ℝ hbase q.2

end BryantVerification.GlobalRadialChart
