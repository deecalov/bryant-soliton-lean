import BryantVerification.RadialOrthonormalNormalMap
import BryantVerification.RadialExponentialIsometry

/-! # Equivariance and metric invariance of the constructed Cartesian normal map -/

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

theorem framedNormalMap_equivariant {ρ : M → M}
    (hρ : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ ρ)
    (hmetric : IsRiemannianMetricIsometry (N := N) ρ) (p : M) (hfix : ρ p = p)
    (L : (Fin N → ℝ) →L[ℝ] (Fin N → ℝ))
    (haction : ∀ x, mfderiv 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ρ p (normalFrameEquiv p x) =
      normalFrameEquiv p (L x)) (x : Fin N → ℝ) :
    ρ (framedNormalMap (N := N) p x) = framedNormalMap p (L x) := by
  have hgeo := completeNormalFamily_isGeodesic p (normalFrameEquiv p x)
  have hmapped := hgeo.map_isometry isOpen_univ hρ hmetric
  have hγ := (hgeo.1 0 (mem_univ _)).contMDiffAt univ_mem |>.mdifferentiableAt (by simp)
  have hinitial := riemannianGeodesicPhase_comp ((hρ _).mdifferentiableAt (by simp)) hγ
  rw [completeNormalFamily_initial_phase] at hinitial
  have hstart : tangentMap 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ρ
      (⟨p, normalFrameEquiv p x⟩ : TangentBundle 𝓘(ℝ, Fin N → ℝ) M) =
      (⟨p, normalFrameEquiv p (L x)⟩ : TangentBundle 𝓘(ℝ, Fin N → ℝ) M) := by
    refine TotalSpace.ext hfix ?_
    exact heq_of_eq (haction x)
  exact congrFun (completeGeodesicCurve_unique _ hmapped (hinitial.trans hstart)) 1

theorem framedNormalMap_differential_equivariant {ρ : M → M}
    (hρ : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ ρ)
    (hmetric : IsRiemannianMetricIsometry (N := N) ρ) (p : M) (hfix : ρ p = p)
    (L : (Fin N → ℝ) →L[ℝ] (Fin N → ℝ))
    (haction : ∀ x, mfderiv 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ρ p (normalFrameEquiv p x) =
      normalFrameEquiv p (L x)) (x v : Fin N → ℝ) :
    normalDifferential (framedNormalMap (N := N) p) (L x) (L v) =
      mfderiv 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ρ (framedNormalMap p x)
        (normalDifferential (framedNormalMap p) x v) := by
  have hnormal := (framedNormalMap_contMDiff (N := N) p).mdifferentiable (by simp)
  have hL := L.hasFDerivAt (x := x)
  have hm : mfderiv 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) L x v = L v := by
    simpa only [mfderiv_eq_fderiv] using!
      congrArg (fun A : (Fin N → ℝ) →L[ℝ] (Fin N → ℝ) => A v) hL.fderiv
  have hc₁ := mfderiv_comp_apply x (hnormal (L x)) hL.differentiableAt.mdifferentiableAt v
  have hc₂ := mfderiv_comp_apply x ((hρ _).mdifferentiableAt (by simp)) (hnormal x) v
  rw [hm] at hc₁
  have heq : (fun y => framedNormalMap (N := N) p (L y)) =
      (fun y => ρ (framedNormalMap p y)) := funext fun y =>
    (framedNormalMap_equivariant hρ hmetric p hfix L haction y).symm
  simp only [Function.comp_def] at hc₁ hc₂
  rw [heq] at hc₁
  exact hc₁.symm.trans hc₂

theorem framedNormalMap_metric_invariant {ρ : M → M}
    (hρ : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ ρ)
    (hmetric : IsRiemannianMetricIsometry (N := N) ρ) (p : M) (hfix : ρ p = p)
    (L : (Fin N → ℝ) →L[ℝ] (Fin N → ℝ))
    (haction : ∀ x, mfderiv 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ρ p (normalFrameEquiv p x) =
      normalFrameEquiv p (L x)) (x v w : Fin N → ℝ) :
    (RiemannianBundle.g (E := fun q : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) q)).inner
      (framedNormalMap (N := N) p (L x))
      (normalDifferential (framedNormalMap p) (L x) (L v))
      (normalDifferential (framedNormalMap p) (L x) (L w)) =
    (RiemannianBundle.g (E := fun q : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) q)).inner
      (framedNormalMap p x) (normalDifferential (framedNormalMap p) x v)
      (normalDifferential (framedNormalMap p) x w) := by
  rw [framedNormalMap_differential_equivariant hρ hmetric p hfix L haction,
    framedNormalMap_differential_equivariant hρ hmetric p hfix L haction]
  have hpoint := (framedNormalMap_equivariant hρ hmetric p hfix L haction x).symm
  rw [hpoint]
  exact hmetric _ _ _

end BryantVerification.GlobalRadialChart
