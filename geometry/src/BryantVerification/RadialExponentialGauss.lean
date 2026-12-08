import BryantVerification.RadialNormalFamilyGauss
import BryantVerification.RadialGeodesicTimeScaling
import BryantVerification.RadialManifoldCurveDerivative

/-! # Gauss' lemma and the tip differential of the actual Riemannian exponential -/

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

theorem completeRiemannianExp_zero (p : M) : completeRiemannianExp (N := N) p 0 = p := by
  have h := completeRiemannianExp_ray p (0 : TangentSpace 𝓘(ℝ, Fin N → ℝ) p) 0
  simpa only [zero_smul, completeNormalFamily_zero_time] using h

theorem completeRiemannianExp_gauss (p : M)
    (v w : TangentSpace 𝓘(ℝ, Fin N → ℝ) p) :
    inner ℝ
      (mfderiv 𝓘(ℝ, TangentSpace 𝓘(ℝ, Fin N → ℝ) p) 𝓘(ℝ, Fin N → ℝ)
        (completeRiemannianExp (N := N) p) v v)
      (mfderiv 𝓘(ℝ, TangentSpace 𝓘(ℝ, Fin N → ℝ) p) 𝓘(ℝ, Fin N → ℝ)
        (completeRiemannianExp (N := N) p) v w) = inner ℝ v w := by
  let F := fun z : ℝ × ℝ => completeNormalFamily (N := N) p (v + z.1 • w, z.2)
  have hz : v + (0 : ℝ) • w = v := by simp
  have hpoint : F (0, 1) = completeRiemannianExp (N := N) p v := by
    dsimp [F, completeRiemannianExp]
    rw [hz]
  have hdiff := (completeRiemannianExp_contMDiff (N := N) p).mdifferentiable (by simp)
  have htime : variationTimeVelocity (N := N) F 0 1 =
      mfderiv 𝓘(ℝ, TangentSpace 𝓘(ℝ, Fin N → ℝ) p) 𝓘(ℝ, Fin N → ℝ)
        (completeRiemannianExp (N := N) p) v v := by
    unfold variationTimeVelocity
    dsimp only [F, Prod.fst, Prod.snd]
    rw [hz]
    have heq : (fun r => completeNormalFamily (N := N) p (v, r)) =
        (fun r => completeRiemannianExp p (r • v)) :=
      funext fun r => (completeRiemannianExp_ray p v r).symm
    rw [heq]
    have hd : HasDerivAt (fun r : ℝ => r • v) v 1 := by
      simpa only [Function.id_def, one_smul] using! (hasDerivAt_id (1 : ℝ)).smul_const v
    have hc := mfderiv_comp_curve_apply_one (hdiff (1 • v)) hd
    have hone : (1 : ℝ) • v = v := by simp
    rw [hone] at hc
    exact hc
  have hparam : variationParameterVelocity (N := N) F 0 1 =
      mfderiv 𝓘(ℝ, TangentSpace 𝓘(ℝ, Fin N → ℝ) p) 𝓘(ℝ, Fin N → ℝ)
        (completeRiemannianExp (N := N) p) v w := by
    have hd : HasDerivAt (fun r : ℝ => v + r • w) w 0 := by
      simpa only [Function.id_def, one_smul] using!
        ((hasDerivAt_id (0 : ℝ)).smul_const w).const_add v
    have hc := mfderiv_comp_curve_apply_one (hdiff (v + (0 : ℝ) • w)) hd
    rw [hz] at hc
    simpa only [variationParameterVelocity, F, completeRiemannianExp] using! hc
  have h := completeNormalFamily_gauss_variation p v w 1
  change inner ℝ (variationTimeVelocity (N := N) F 0 1)
    (variationParameterVelocity F 0 1) = 1 * inner ℝ v w at h
  simp only [htime, hparam, one_mul] at h
  let B := fun (q : M) (u z : Fin N → ℝ) =>
    inner ℝ (show TangentSpace 𝓘(ℝ, Fin N → ℝ) q from u)
      (show TangentSpace 𝓘(ℝ, Fin N → ℝ) q from z)
  change B (F (0, 1))
    (mfderiv 𝓘(ℝ, TangentSpace 𝓘(ℝ, Fin N → ℝ) p) 𝓘(ℝ, Fin N → ℝ)
      (completeRiemannianExp (N := N) p) v v)
    (mfderiv 𝓘(ℝ, TangentSpace 𝓘(ℝ, Fin N → ℝ) p) 𝓘(ℝ, Fin N → ℝ)
      (completeRiemannianExp (N := N) p) v w) = inner ℝ v w at h
  rw [hpoint] at h
  exact h

theorem completeRiemannianExp_differential_zero (p : M)
    (v : TangentSpace 𝓘(ℝ, Fin N → ℝ) p) :
    mfderiv 𝓘(ℝ, TangentSpace 𝓘(ℝ, Fin N → ℝ) p) 𝓘(ℝ, Fin N → ℝ)
      (completeRiemannianExp (N := N) p) 0 v = v := by
  have hd : HasDerivAt (fun r : ℝ => r • v) v 0 := by
    simpa only [Function.id_def, one_smul] using! (hasDerivAt_id (0 : ℝ)).smul_const v
  have hc := mfderiv_comp_curve_apply_one
    ((completeRiemannianExp_contMDiff (N := N) p).mdifferentiable (by simp) (0 • v)) hd
  have heq : (fun r => completeRiemannianExp (N := N) p (r • v)) =
      (fun r => completeNormalFamily p (v, r)) := funext (completeRiemannianExp_ray p v)
  rw [heq, zero_smul] at hc
  have hv := congrArg (fun q : TangentBundle 𝓘(ℝ, Fin N → ℝ) M => (q.2 : Fin N → ℝ))
    (completeNormalFamily_initial_phase p v)
  exact hc.symm.trans hv

end BryantVerification.GlobalRadialChart
