import BryantVerification.RadialRiemannianGeodesicPhase

/-! # Actual tangent-bundle chart coordinates -/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Fin N → ℝ) M]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]

theorem tangent_extChartAt_target (q : TangentBundle 𝓘(ℝ, Fin N → ℝ) M) :
    (extChartAt (𝓘(ℝ, Fin N → ℝ).prod 𝓘(ℝ, Fin N → ℝ)) q).target =
      (extChartAt 𝓘(ℝ, Fin N → ℝ) q.proj).target ×ˢ univ := by
  rw [FiberBundle.extChartAt_target]
  ext z
  simp only [mem_prod, mem_inter_iff, mem_preimage, mem_univ, and_true]
  constructor
  · exact And.left
  · intro hz
    refine ⟨hz, ?_⟩
    simpa only [TangentBundle.trivializationAt_baseSet, extChartAt_source] using
      (extChartAt 𝓘(ℝ, Fin N → ℝ) q.proj).map_target hz

theorem tangent_extChartAt_source (q r : TangentBundle 𝓘(ℝ, Fin N → ℝ) M) :
    r ∈ (extChartAt (𝓘(ℝ, Fin N → ℝ).prod 𝓘(ℝ, Fin N → ℝ)) q).source ↔
      r.proj ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) q.proj).source := by
  let e := trivializationAt (Fin N → ℝ) (TangentSpace 𝓘(ℝ, Fin N → ℝ)) q.proj
  rw [FiberBundle.extChartAt]
  change r ∈ e.source ∩ e ⁻¹'
    ((extChartAt 𝓘(ℝ, Fin N → ℝ) q.proj).source ×ˢ univ) ↔ _
  have hbase : r ∈ e.source ↔ r.proj ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) q.proj).source := by
    rw [e.mem_source]
    simp only [e, TangentBundle.trivializationAt_baseSet, extChartAt_source]
  constructor
  · exact fun h => hbase.mp h.1
  · intro hr
    have he := hbase.mpr hr
    exact ⟨he, by simpa only [mem_preimage, mem_prod, mem_univ, and_true, e.coe_fst he] using hr⟩

theorem tangent_extChartAt_apply (q r : TangentBundle 𝓘(ℝ, Fin N → ℝ) M)
    (hr : r.proj ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) q.proj).source) :
    extChartAt (𝓘(ℝ, Fin N → ℝ).prod 𝓘(ℝ, Fin N → ℝ)) q r =
      (extChartAt 𝓘(ℝ, Fin N → ℝ) q.proj r.proj,
        ((trivializationAt (Fin N → ℝ) (TangentSpace 𝓘(ℝ, Fin N → ℝ)) q.proj) r).2) := by
  let e := trivializationAt (Fin N → ℝ) (TangentSpace 𝓘(ℝ, Fin N → ℝ)) q.proj
  have hb : r.proj ∈ e.baseSet := by
    simpa only [e, TangentBundle.trivializationAt_baseSet, extChartAt_source] using hr
  rw [FiberBundle.extChartAt]
  change (extChartAt 𝓘(ℝ, Fin N → ℝ) q.proj (e r).1, (e r).2) = _
  rw [e.coe_fst' hb]

theorem riemannianGeodesicPhase_extChartAt
    (q : TangentBundle 𝓘(ℝ, Fin N → ℝ) M) {γ : ℝ → M} {t : ℝ} {v : Fin N → ℝ}
    (hr : γ t ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) q.proj).source)
    (hγ : MDifferentiableAt 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) γ t)
    (hv : HasDerivAt (fun s => extChartAt 𝓘(ℝ, Fin N → ℝ) q.proj (γ s)) v t) :
    extChartAt (𝓘(ℝ, Fin N → ℝ).prod 𝓘(ℝ, Fin N → ℝ)) q (riemannianGeodesicPhase γ t) =
      (extChartAt 𝓘(ℝ, Fin N → ℝ) q.proj (γ t), v) := by
  rw [tangent_extChartAt_apply q (riemannianGeodesicPhase γ t) hr,
    riemannianGeodesicPhase_coordinate_velocity q.proj hr hγ hv]
  rfl

end BryantVerification.GlobalRadialChart
