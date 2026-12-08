import BryantVerification.RadialTangentChart
import BryantVerification.RadialRiemannianGeodesicAtlas

/-! # The genuine geodesic phase is the inverse tangent chart of its ODE phase -/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Fin N → ℝ) M]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]

theorem chart_curve_phase_eq_inverse
    (q : TangentBundle 𝓘(ℝ, Fin N → ℝ) M)
    {x v : ℝ → (Fin N → ℝ)} {U : Set ℝ} (hU : IsOpen U)
    (hM : ContMDiffOn 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) 1
      (fun t => (extChartAt 𝓘(ℝ, Fin N → ℝ) q.proj).symm (x t)) U)
    (hx : ∀ t ∈ U, x t ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) q.proj).target)
    (hv : ∀ t ∈ U, HasDerivAt x (v t) t) {t : ℝ} (ht : t ∈ U) :
    riemannianGeodesicPhase (N := N)
      (fun s => (extChartAt 𝓘(ℝ, Fin N → ℝ) q.proj).symm (x s)) t =
      (extChartAt (𝓘(ℝ, Fin N → ℝ).prod 𝓘(ℝ, Fin N → ℝ)) q).symm (x t, v t) := by
  let c := extChartAt 𝓘(ℝ, Fin N → ℝ) q.proj
  let χ := extChartAt (𝓘(ℝ, Fin N → ℝ).prod 𝓘(ℝ, Fin N → ℝ)) q
  let γ := fun s => c.symm (x s)
  have hsource : γ t ∈ c.source := c.map_target (hx t ht)
  have hcoord : (fun s => c (γ s)) =ᶠ[𝓝 t] x := by
    filter_upwards [hU.mem_nhds ht] with s hs
    exact c.right_inv (hx s hs)
  have hd := (hv t ht).congr_of_eventuallyEq hcoord
  have hphase := riemannianGeodesicPhase_extChartAt q hsource
    ((hM t ht).contMDiffAt (hU.mem_nhds ht) |>.mdifferentiableAt (by simp)) hd
  rw [c.right_inv (hx t ht)] at hphase
  have hχsource : riemannianGeodesicPhase (N := N) γ t ∈ χ.source :=
    (tangent_extChartAt_source q _).mpr hsource
  exact (χ.left_inv hχsource).symm.trans (congrArg χ.symm hphase)

end BryantVerification.GlobalRadialChart
