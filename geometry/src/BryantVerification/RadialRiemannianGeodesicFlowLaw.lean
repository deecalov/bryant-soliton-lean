import BryantVerification.RadialRiemannianGeodesicFlow

/-! # Time translation and the group law of the constructed geodesic flow -/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {M : Type*} [MetricSpace M] [ChartedSpace (Fin N → ℝ) M]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]

theorem IsRiemannianGeodesicOn.time_translation
    {γ : ℝ → M} {U : Set ℝ} (h : IsRiemannianGeodesicOn (N := N) γ U) (u : ℝ) :
    IsRiemannianGeodesicOn (N := N) (fun t => γ (t + u)) ((fun t => t + u) ⁻¹' U) := by
  refine ⟨h.1.comp ((contDiff_id.add contDiff_const).contMDiff.contMDiffOn)
    (fun _ ht => ht), ?_⟩
  intro t ht p hp
  obtain ⟨a, b, hat, htb, hab, velocity, hv⟩ := h.2 (t + u) ht p hp
  refine ⟨a - u, b - u, by linarith, by linarith, ?_, fun s => velocity (s + u), ?_⟩
  · intro s hs
    exact hab ⟨by linarith [hs.1], by linarith [hs.2]⟩
  · intro s hs
    have hs' : s + u ∈ Ioo a b := ⟨by linarith [hs.1], by linarith [hs.2]⟩
    refine ⟨(hv (s + u) hs').1, ?_, ?_⟩
    · simpa only [Function.comp_def, Function.id_def, one_smul] using!
        (hv (s + u) hs').2.1.scomp s ((hasDerivAt_id s).add_const u)
    · simpa only [Function.comp_def, Function.id_def, one_smul] using!
        (hv (s + u) hs').2.2.scomp s ((hasDerivAt_id s).add_const u)

omit [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M] in
theorem riemannianGeodesicPhase_time_translation {γ : ℝ → M} (t u : ℝ)
    (hγ : MDifferentiableAt 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) γ (t + u)) :
    riemannianGeodesicPhase (N := N) (fun s => γ (s + u)) t =
      riemannianGeodesicPhase γ (t + u) := by
  have hd := (hasDerivAt_id t).add_const u
  simp only [Function.id_def] at hd
  have hm : mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, ℝ) (fun s : ℝ => s + u) t 1 = 1 := by
    simpa only [mfderiv_eq_fderiv, ContinuousLinearMap.toSpanSingleton_apply, one_smul] using!
      congrArg (fun L : ℝ →L[ℝ] ℝ => L 1) hd.hasFDerivAt.fderiv
  have hc := mfderiv_comp_apply t hγ hd.differentiableAt.mdifferentiableAt (1 : ℝ)
  rw [hm] at hc
  refine TotalSpace.ext rfl ?_
  exact heq_of_eq (by simpa only [riemannianGeodesicPhase, Function.comp_def] using! hc)

section Complete

variable [Nonempty (Fin N)] [CompleteSpace M]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin N → ℝ) M]

theorem completeGeodesicFlow_add
    (q : TangentBundle 𝓘(ℝ, Fin N → ℝ) M) (s t : ℝ) :
    completeGeodesicFlow q (t + s) = completeGeodesicFlow (completeGeodesicFlow q s) t := by
  have hgeo := completeGeodesicCurve_isGeodesic q
  have hshift : IsRiemannianGeodesicOn (N := N)
      (fun r => completeGeodesicCurve q (r + s)) univ := by
    simpa only [preimage_univ] using hgeo.time_translation s
  have hdiff (r : ℝ) : MDifferentiableAt 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ)
      (completeGeodesicCurve q) (r + s) :=
    (hgeo.1 (r + s) (mem_univ _)).contMDiffAt (univ_mem) |>.mdifferentiableAt (by simp)
  have hinitial : riemannianGeodesicPhase (N := N)
      (fun r => completeGeodesicCurve q (r + s)) 0 = completeGeodesicFlow q s := by
    simpa only [zero_add, completeGeodesicFlow] using!
      riemannianGeodesicPhase_time_translation 0 s (hdiff 0)
  have heq := completeGeodesicCurve_unique (completeGeodesicFlow q s) hshift hinitial
  change riemannianGeodesicPhase (completeGeodesicCurve q) (t + s) = _
  rw [← riemannianGeodesicPhase_time_translation t s (hdiff t), heq]
  rfl

end Complete
end BryantVerification.GlobalRadialChart
