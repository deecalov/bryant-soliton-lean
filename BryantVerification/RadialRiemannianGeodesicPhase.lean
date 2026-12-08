import BryantVerification.RadialRiemannianGeodesic
import Mathlib.Geometry.Manifold.ContMDiffMFDeriv

/-! # The genuine tangent-bundle phase of a Riemannian geodesic -/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Fin N → ℝ) M]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]

noncomputable def riemannianGeodesicPhase (γ : ℝ → M) (t : ℝ) :
    TangentBundle 𝓘(ℝ, Fin N → ℝ) M :=
  ⟨γ t, mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) γ t 1⟩

omit [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M] in
theorem riemannianGeodesicPhase_eq_of_eventuallyEq {γ δ : ℝ → M} {t : ℝ}
    (heq : γ =ᶠ[𝓝 t] δ) :
    riemannianGeodesicPhase (N := N) γ t = riemannianGeodesicPhase δ t := by
  refine TotalSpace.ext heq.eq_of_nhds ?_
  simp only [riemannianGeodesicPhase, heq.mfderiv_eq]
  rfl

theorem tangentBundle_t2Space [T2Space M] :
    T2Space (TangentBundle 𝓘(ℝ, Fin N → ℝ) M) := by
  apply t2Space_iff_disjoint_nhds.mpr
  intro x y hne
  by_cases hb : x.proj = y.proj
  · let e := trivializationAt (Fin N → ℝ) (TangentSpace 𝓘(ℝ, Fin N → ℝ)) x.proj
    have hx : x ∈ e.source := e.mem_source.mpr (FiberBundle.mem_baseSet_trivializationAt' x.proj)
    have hy : y ∈ e.source := e.mem_source.mpr (hb ▸ FiberBundle.mem_baseSet_trivializationAt' x.proj)
    have hxy : e x ≠ e y := fun h => hne (e.injOn hx hy h)
    exact (e.toOpenPartialHomeomorph.continuousAt hx).disjoint
      (disjoint_nhds_nhds.mpr hxy) (e.toOpenPartialHomeomorph.continuousAt hy)
  · exact (FiberBundle.continuous_proj (Fin N → ℝ)
      (TangentSpace 𝓘(ℝ, Fin N → ℝ))).continuousAt.disjoint
      (disjoint_nhds_nhds.mpr hb)
      (FiberBundle.continuous_proj (Fin N → ℝ) (TangentSpace 𝓘(ℝ, Fin N → ℝ))).continuousAt

theorem riemannianGeodesicPhase_continuousAt
    {γ : ℝ → M} {U : Set ℝ} (hU : IsOpen U)
    (hγ : ContMDiffOn 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) 1 γ U) {t : ℝ} (ht : t ∈ U) :
    ContinuousAt (riemannianGeodesicPhase (N := N) γ) t := by
  have hTM := hγ.continuousOn_tangentMapWithin (by simp) hU.uniqueMDiffOn
  have hparam : Continuous (fun s : ℝ => (⟨s, 1⟩ : TangentBundle 𝓘(ℝ, ℝ) ℝ)) := by
    simpa only [tangentBundleModelSpaceHomeomorph_coe_symm, Function.comp_def] using!
      (tangentBundleModelSpaceHomeomorph 𝓘(ℝ, ℝ)).symm.continuous.comp
        (continuous_id.prodMk (continuous_const : Continuous (fun _ : ℝ => (1 : ℝ))))
  have hdomain : (π ℝ (TangentSpace 𝓘(ℝ, ℝ))) ⁻¹' U ∈
      𝓝 (⟨t, 1⟩ : TangentBundle 𝓘(ℝ, ℝ) ℝ) :=
    (hU.preimage (FiberBundle.continuous_proj ℝ (TangentSpace 𝓘(ℝ, ℝ)))).mem_nhds ht
  have hwithin := (hTM ⟨t, 1⟩ ht).continuousAt hdomain
  have hcomp : ContinuousAt
      (fun s : ℝ => tangentMapWithin 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) γ U
        (⟨s, 1⟩ : TangentBundle 𝓘(ℝ, ℝ) ℝ)) t :=
    ContinuousAt.comp (f := fun s : ℝ => (⟨s, 1⟩ : TangentBundle 𝓘(ℝ, ℝ) ℝ))
      (g := tangentMapWithin 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) γ U)
      hwithin hparam.continuousAt
  apply hcomp.congr_of_eventuallyEq
  filter_upwards [hU.mem_nhds ht] with s hs
  simp only [riemannianGeodesicPhase, tangentMapWithin,
    mfderivWithin_of_isOpen hU hs]

theorem riemannianGeodesicPhase_coordinate_velocity (p : M) {γ : ℝ → M}
    {t : ℝ} {v : Fin N → ℝ}
    (hq : γ t ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).source)
    (hγ : MDifferentiableAt 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) γ t)
    (hv : HasDerivAt (fun s => extChartAt 𝓘(ℝ, Fin N → ℝ) p (γ s)) v t) :
    ((trivializationAt (Fin N → ℝ) (TangentSpace 𝓘(ℝ, Fin N → ℝ)) p)
      (riemannianGeodesicPhase (N := N) γ t)).2 = v := by
  have hbase : γ t ∈
      (trivializationAt (Fin N → ℝ) (TangentSpace 𝓘(ℝ, Fin N → ℝ)) p).baseSet := by
    simpa only [TangentBundle.trivializationAt_baseSet, extChartAt_source] using hq
  unfold riemannianGeodesicPhase
  rw [← Bundle.Trivialization.continuousLinearMapAt_apply_of_mem ℝ _ hbase]
  rw [← coordinateTangentLift_of_curve_derivative p hq hγ hv, coordinateTangentLift]
  exact Bundle.Trivialization.continuousLinearMapAt_symmL _ hbase v

end BryantVerification.GlobalRadialChart
