import BryantVerification.RadialRiemannianChartTransition

/-! # Smooth metric isometries and their actual chart derivatives -/

namespace BryantVerification.GlobalRadialChart

open Set Filter Bundle Manifold
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Fin N → ℝ) M]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]

def IsRiemannianMetricIsometry (ρ : M → M) : Prop :=
  ∀ (p : M) (v w : TangentSpace 𝓘(ℝ, Fin N → ℝ) p),
    inner ℝ (mfderiv 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ρ p v)
      (mfderiv 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ρ p w) = inner ℝ v w

omit [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M] in
theorem IsRiemannianMetricIsometry.differential_injective {ρ : M → M}
    (hρ : IsRiemannianMetricIsometry (N := N) ρ) (p : M) :
    Function.Injective (mfderiv 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ρ p) := by
  apply LinearMap.ker_eq_bot.mp
  apply LinearMap.ker_eq_bot'.mpr
  intro v hv
  have h := hρ p v v
  rw [show mfderiv 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ρ p v = 0 from hv] at h
  apply (inner_self_eq_zero (𝕜 := ℝ)).mp
  simpa only [inner_zero_left] using h.symm

noncomputable def isometryChartMap (ρ : M → M) (p q : M) (x : Fin N → ℝ) : Fin N → ℝ :=
  extChartAt 𝓘(ℝ, Fin N → ℝ) q (ρ ((extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x))

omit [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)] in
theorem isometryChartMap_contDiffAt {ρ : M → M}
    (hρ : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ ρ) (p q : M) {x : Fin N → ℝ}
    (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target)
    (hq : ρ ((extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x) ∈
      (extChartAt 𝓘(ℝ, Fin N → ℝ) q).source) :
    ContDiffAt ℝ ∞ (isometryChartMap (N := N) ρ p q) x := by
  have houter := contMDiffAt_extChartAt' (I := 𝓘(ℝ, Fin N → ℝ)) (n := ∞)
    (by simpa only [extChartAt_source] using hq)
  have hinner := (contMDiffWithinAt_extChartAt_symm_target (n := ∞) p hx).contMDiffAt
    ((isOpen_extChartAt_target p).mem_nhds hx)
  exact (houter.comp x ((hρ _).comp x hinner)).contDiffAt

omit [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)] in
theorem isometryChartMap_fderiv {ρ : M → M}
    (hρ : ContMDiff 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ∞ ρ) (p q : M) {x : Fin N → ℝ}
    (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target)
    (hq : ρ ((extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x) ∈
      (extChartAt 𝓘(ℝ, Fin N → ℝ) q).source) :
    fderiv ℝ (isometryChartMap (N := N) ρ p q) x =
      ((trivializationAt (Fin N → ℝ) (TangentSpace 𝓘(ℝ, Fin N → ℝ)) q).continuousLinearMapAt ℝ
        (ρ ((extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x))).comp
      ((mfderiv 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ρ
        ((extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x)).comp
      (coordinateTangentLift p ((extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x))) := by
  let m := (extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x
  have houter := mdifferentiableAt_extChartAt (I := 𝓘(ℝ, Fin N → ℝ))
    (by simpa only [extChartAt_source] using hq)
  have hinner := (contMDiffWithinAt_extChartAt_symm_target (n := ∞) p hx).contMDiffAt
    ((isOpen_extChartAt_target p).mem_nhds hx) |>.mdifferentiableAt (by simp)
  have hmiddle := (hρ m).mdifferentiableAt (by simp)
  have hc := mfderiv_comp x houter (hmiddle.comp x hinner)
  have hi := mfderiv_comp x hmiddle hinner
  rw [hi] at hc
  change mfderiv 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) (isometryChartMap (N := N) ρ p q) x =
    (mfderiv 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ)
      (extChartAt 𝓘(ℝ, Fin N → ℝ) q) (ρ m)).comp
    ((mfderiv 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ) ρ m).comp
      (mfderiv 𝓘(ℝ, Fin N → ℝ) 𝓘(ℝ, Fin N → ℝ)
        (extChartAt 𝓘(ℝ, Fin N → ℝ) p).symm x)) at hc
  have hlift := coordinateTangentLift_eq_chart_inverse_derivative p m ((extChartAt _ p).map_target hx)
  rw [(extChartAt _ p).right_inv hx] at hlift
  rw [← hlift, ← TangentBundle.continuousLinearMapAt_trivializationAt
    (by simpa only [extChartAt_source] using hq)] at hc
  simpa only [isometryChartMap, mfderiv_eq_fderiv, Function.comp_def] using! hc

end BryantVerification.GlobalRadialChart
