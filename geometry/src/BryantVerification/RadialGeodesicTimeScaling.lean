import BryantVerification.RadialCompleteNormalFamily

/-! # Affine time scaling of the constructed normal geodesics -/

namespace BryantVerification

open Set Filter Bundle Manifold
open scoped Topology Manifold ContDiff Bundle

theorem geodesicAcceleration_smul_velocity {N : ℕ}
    (g gi : (Fin N → ℝ) → Matrix (Fin N) (Fin N) ℝ) (x v : Fin N → ℝ) (a : ℝ) :
    geodesicAcceleration g gi x (a • v) = a ^ 2 • geodesicAcceleration g gi x v := by
  ext k
  simp only [geodesicAcceleration, Pi.smul_apply, smul_eq_mul]
  have h (i j : Fin N) : christoffel g gi x k i j * (a * v i) * (a * v j) =
      a ^ 2 * (christoffel g gi x k i j * v i * v j) := by ring
  simp_rw [h, ← Finset.mul_sum]
  ring

namespace GlobalRadialChart

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {M : Type*} [MetricSpace M] [ChartedSpace (Fin N → ℝ) M]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]

theorem IsRiemannianGeodesicOn.time_scaling
    {γ : ℝ → M} {U : Set ℝ} (h : IsRiemannianGeodesicOn (N := N) γ U) (a : ℝ) :
    IsRiemannianGeodesicOn (N := N) (fun t => γ (a * t)) ((fun t => a * t) ⁻¹' U) := by
  refine ⟨h.1.comp ((contDiff_const.mul contDiff_id).contMDiff.contMDiffOn)
    (fun _ ht => ht), ?_⟩
  intro t ht p hp
  obtain ⟨b, c, hbt, htc, hbc, velocity, hv⟩ := h.2 (a * t) ht p hp
  have hnear : (fun s : ℝ => a * s) ⁻¹' Ioo b c ∈ 𝓝 t :=
    (isOpen_Ioo.preimage (continuous_const.mul continuous_id)).mem_nhds ⟨hbt, htc⟩
  obtain ⟨d, e, ⟨hdt, hte⟩, hde⟩ := mem_nhds_iff_exists_Ioo_subset.mp hnear
  refine ⟨d, e, hdt, hte, fun s hs => hbc (hde hs), fun s => a • velocity (a * s), ?_⟩
  intro s hs
  have hd : HasDerivAt (fun r : ℝ => a * r) a s := by
    simpa only [one_mul, mul_one, Function.id_def] using (hasDerivAt_id s).const_mul a
  refine ⟨(hv (a * s) (hde hs)).1, ?_, ?_⟩
  · simpa only [Function.comp_def] using! (hv (a * s) (hde hs)).2.1.scomp s hd
  · simpa only [Function.comp_def, smul_smul, ← pow_two, geodesicAcceleration_smul_velocity] using!
      ((hv (a * s) (hde hs)).2.2.scomp s hd).const_smul a

noncomputable def tangentScale (a : ℝ) (q : TangentBundle 𝓘(ℝ, Fin N → ℝ) M) :
    TangentBundle 𝓘(ℝ, Fin N → ℝ) M := ⟨q.proj, a • q.2⟩

omit [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M] in
theorem riemannianGeodesicPhase_time_scaling {γ : ℝ → M} (a t : ℝ)
    (hγ : MDifferentiableAt 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) γ (a * t)) :
    riemannianGeodesicPhase (N := N) (fun s => γ (a * s)) t =
      tangentScale a (riemannianGeodesicPhase γ (a * t)) := by
  have hd : HasDerivAt (fun r : ℝ => a * r) a t := by
    simpa only [one_mul, mul_one, Function.id_def] using (hasDerivAt_id t).const_mul a
  have hm : mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, ℝ) (fun r : ℝ => a * r) t 1 = a := by
    simpa only [mfderiv_eq_fderiv, ContinuousLinearMap.toSpanSingleton_apply, one_smul] using!
      congrArg (fun L : ℝ →L[ℝ] ℝ => L 1) hd.hasFDerivAt.fderiv
  have hc := mfderiv_comp_apply t hγ hd.differentiableAt.mdifferentiableAt (1 : ℝ)
  rw [hm] at hc
  have hmap : mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) γ (a * t) a =
      a • mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) γ (a * t) 1 := by
    simpa only [smul_eq_mul, mul_one] using!
      (mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) γ (a * t)).map_smul a (1 : ℝ)
  rw [hmap] at hc
  refine TotalSpace.ext rfl ?_
  apply heq_of_eq
  simpa only [riemannianGeodesicPhase, tangentScale, Function.comp_def] using! hc

section Complete

variable [Nonempty (Fin N)] [CompleteSpace M]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin N → ℝ) M]

theorem completeNormalFamily_time_scaling (p : M)
    (v : TangentSpace 𝓘(ℝ, Fin N → ℝ) p) (a t : ℝ) :
    completeNormalFamily (N := N) p (a • v, t) = completeNormalFamily p (v, a * t) := by
  have hgeo := completeNormalFamily_isGeodesic p v
  have hscaled : IsRiemannianGeodesicOn (N := N)
      (fun s => completeNormalFamily p (v, a * s)) univ := by
    simpa only [preimage_univ] using hgeo.time_scaling a
  have hd := (hgeo.1 (a * 0) (mem_univ _)).contMDiffAt univ_mem |>.mdifferentiableAt (by simp)
  have hphase := riemannianGeodesicPhase_time_scaling a 0 hd
  simp only [mul_zero, completeNormalFamily_initial_phase] at hphase
  have heq := completeGeodesicCurve_unique (⟨p, a • v⟩ : TangentBundle 𝓘(ℝ, Fin N → ℝ) M)
    hscaled hphase
  exact (congrFun heq t).symm

theorem completeRiemannianExp_ray (p : M)
    (v : TangentSpace 𝓘(ℝ, Fin N → ℝ) p) (t : ℝ) :
    completeRiemannianExp (N := N) p (t • v) = completeNormalFamily p (v, t) := by
  simpa only [completeRiemannianExp, mul_one] using completeNormalFamily_time_scaling p v t 1

end Complete
end GlobalRadialChart
end BryantVerification
