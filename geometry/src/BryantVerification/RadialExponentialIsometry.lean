import BryantVerification.RadialIsometryGeodesic
import BryantVerification.RadialCompleteNormalFamily

/-! # The constructed Riemannian exponential is natural under metric isometries -/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {M : Type*} [MetricSpace M] [ChartedSpace (Fin N → ℝ) M]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]

omit [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M] in
theorem riemannianGeodesicPhase_comp {ρ : M → M} {γ : ℝ → M} {t : ℝ}
    (hρ : MDifferentiableAt 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ρ (γ t))
    (hγ : MDifferentiableAt 𝓘(ℝ, ℝ) 𝓘(ℝ, Fin N → ℝ) γ t) :
    riemannianGeodesicPhase (N := N) (fun s => ρ (γ s)) t =
      tangentMap 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ρ (riemannianGeodesicPhase γ t) := by
  have hc := mfderiv_comp_apply t hρ hγ (1 : ℝ)
  refine TotalSpace.ext rfl ?_
  exact heq_of_eq (by simpa only [riemannianGeodesicPhase, tangentMap, Function.comp_def] using! hc)

variable [Nonempty (Fin N)] [CompleteSpace M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsRiemannianManifold 𝓘(ℝ, Fin N → ℝ) M]

theorem completeNormalFamily_isometry {ρ : M → M}
    (hρ : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ ρ)
    (hmetric : IsRiemannianMetricIsometry (N := N) ρ) (p : M)
    (v : TangentSpace 𝓘(ℝ, Fin N → ℝ) p) (t : ℝ) :
    ρ (completeNormalFamily (N := N) p (v, t)) =
      completeNormalFamily (ρ p)
        (mfderiv 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ρ p v, t) := by
  have hgeo := completeNormalFamily_isGeodesic p v
  have hmapped := hgeo.map_isometry isOpen_univ hρ hmetric
  have hγ := (hgeo.1 0 (mem_univ _)).contMDiffAt univ_mem |>.mdifferentiableAt (by simp)
  have hinitial := riemannianGeodesicPhase_comp
    ((hρ _).mdifferentiableAt (by simp)) hγ
  rw [completeNormalFamily_initial_phase] at hinitial
  have hphase : riemannianGeodesicPhase (N := N)
      (fun s => ρ (completeNormalFamily p (v, s))) 0 =
      (⟨ρ p, mfderiv 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ρ p v⟩ :
        TangentBundle 𝓘(ℝ, Fin N → ℝ) M) := hinitial
  exact congrFun (completeGeodesicCurve_unique _ hmapped hphase) t

theorem completeRiemannianExp_isometry {ρ : M → M}
    (hρ : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ ρ)
    (hmetric : IsRiemannianMetricIsometry (N := N) ρ) (p : M)
    (v : TangentSpace 𝓘(ℝ, Fin N → ℝ) p) :
    ρ (completeRiemannianExp (N := N) p v) =
      completeRiemannianExp (ρ p)
        (mfderiv 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ρ p v) :=
  completeNormalFamily_isometry hρ hmetric p v 1

end BryantVerification.GlobalRadialChart
