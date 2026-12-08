import BryantVerification.RadialGeodesicFlowSmooth

/-! # The globally smooth normal geodesic family from a fixed point -/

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

noncomputable def completeNormalFamily (p : M)
    (z : TangentSpace 𝓘(ℝ, Fin N → ℝ) p × ℝ) : M :=
  completeGeodesicCurve (⟨p, z.1⟩ : TangentBundle 𝓘(ℝ, Fin N → ℝ) M) z.2

noncomputable def completeRiemannianExp (p : M)
    (v : TangentSpace 𝓘(ℝ, Fin N → ℝ) p) : M := completeNormalFamily (N := N) p (v, 1)

omit [Nonempty (Fin N)] [CompleteSpace M]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin N → ℝ) M] in
theorem tangent_fiber_inclusion_contMDiff (p : M) :
    ContMDiff 𝓘(ℝ, TangentSpace 𝓘(ℝ, Fin N → ℝ) p)
      (𝓘(ℝ, Fin N → ℝ).prod 𝓘(ℝ, Fin N → ℝ)) ∞
      (fun v : TangentSpace 𝓘(ℝ, Fin N → ℝ) p =>
        (⟨p, v⟩ : TangentBundle 𝓘(ℝ, Fin N → ℝ) M)) := by
  intro v
  apply Bundle.contMDiffAt_totalSpace.mpr
  refine ⟨contMDiffAt_const, ?_⟩
  let e := trivializationAt (Fin N → ℝ) (TangentSpace 𝓘(ℝ, Fin N → ℝ)) p
  have hp : p ∈ e.baseSet := FiberBundle.mem_baseSet_trivializationAt' p
  have heq : (fun w : TangentSpace 𝓘(ℝ, Fin N → ℝ) p => (e ⟨p, w⟩).2) =
      e.continuousLinearMapAt ℝ p :=
    funext fun w => (e.continuousLinearMapAt_apply_of_mem ℝ hp w).symm
  change ContMDiffAt 𝓘(ℝ, TangentSpace 𝓘(ℝ, Fin N → ℝ) p)
    𝓘(ℝ, Fin N → ℝ) ∞ (fun w => (e ⟨p, w⟩).2) v
  rw [heq]
  exact (e.continuousLinearMapAt ℝ p).contDiff.contMDiff.contMDiffAt

theorem completeNormalFamily_contMDiff (p : M) :
    ContMDiff 𝓘(ℝ, TangentSpace 𝓘(ℝ, Fin N → ℝ) p × ℝ)
      𝓘(ℝ, Fin N → ℝ) ∞ (completeNormalFamily (N := N) p) := by
  exact (completeGeodesicFamily_contMDiff (N := N) (M := M)).comp
    (((tangent_fiber_inclusion_contMDiff p).comp contDiff_fst.contMDiff).prodMk
      contDiff_snd.contMDiff)

theorem completeRiemannianExp_contMDiff (p : M) :
    ContMDiff 𝓘(ℝ, TangentSpace 𝓘(ℝ, Fin N → ℝ) p)
      𝓘(ℝ, Fin N → ℝ) ∞ (completeRiemannianExp (N := N) p) :=
  (completeNormalFamily_contMDiff (N := N) p).comp (contDiff_id.prodMk contDiff_const).contMDiff

theorem completeNormalFamily_isGeodesic (p : M)
    (v : TangentSpace 𝓘(ℝ, Fin N → ℝ) p) :
    IsRiemannianGeodesicOn (N := N) (fun t => completeNormalFamily p (v, t)) univ :=
  completeGeodesicCurve_isGeodesic ⟨p, v⟩

theorem completeNormalFamily_initial_phase (p : M)
    (v : TangentSpace 𝓘(ℝ, Fin N → ℝ) p) :
    riemannianGeodesicPhase (N := N) (fun t => completeNormalFamily p (v, t)) 0 =
      (⟨p, v⟩ : TangentBundle 𝓘(ℝ, Fin N → ℝ) M) :=
  completeGeodesicCurve_initial_phase ⟨p, v⟩

theorem completeNormalFamily_zero_time (p : M)
    (v : TangentSpace 𝓘(ℝ, Fin N → ℝ) p) : completeNormalFamily p (v, 0) = p :=
  congrArg Bundle.TotalSpace.proj (completeNormalFamily_initial_phase p v)

end BryantVerification.GlobalRadialChart
