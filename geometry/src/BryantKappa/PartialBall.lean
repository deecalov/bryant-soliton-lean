import BryantKappa.PartialVolume
import DifferentialGeometry.Geometry.Metric.CurveSpeed

/-! A controlled partial coordinate ball supplies actual metric-ball volume. -/
noncomputable section
open Bundle Manifold Set MeasureTheory TopologicalSpace
open scoped Manifold ContDiff ENNReal InnerProductSpace

namespace BryantVerification.Kappa

open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Integral.Measure

set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
private local instance : MeasurableSpace E := borel E
private local instance : BorelSpace E := ⟨rfl⟩

omit [FiniteDimensional ℝ E] in
theorem partial_ball_distance_bound
    (Phi : PartialDiffeomorph 𝓘(ℝ, E) 𝓘(ℝ, E) E E ∞)
    (g : SmoothRiemannianMetric 𝓘(ℝ, E) E)
    {z : E} {R : ℝ} (hU : Metric.ball z R ⊆ Phi.source)
    (hcomp : ∀ x ∈ Metric.ball z R, ∀ v : E,
      g.inner (Phi x) (mfderiv 𝓘(ℝ, E) 𝓘(ℝ, E) Phi x v)
        (mfderiv 𝓘(ℝ, E) 𝓘(ℝ, E) Phi x v) ≤ 4 * ‖v‖ ^ 2)
    {y : E} (hy : y ∈ Metric.ball z R) :
    riemannianEDistOf g (Phi z) (Phi y) ≤ ENNReal.ofReal (2 * ‖y - z‖) := by
  let line : ℝ → E := fun t => t • (y - z) + z
  have hline : ContDiff ℝ ∞ line := contDiff_id.smul contDiff_const |>.add contDiff_const
  have hmem : ∀ t ∈ Icc (0 : ℝ) 1, line t ∈ Metric.ball z R := by
    intro t ht
    have hnorm : ‖line t - z‖ = t * ‖y - z‖ := by
      simp [line, norm_smul, abs_of_nonneg ht.1]
    rw [Metric.mem_ball, dist_eq_norm, hnorm]
    exact (mul_le_of_le_one_left (norm_nonneg _) ht.2).trans_lt (by
      simpa [Metric.mem_ball, dist_eq_norm] using hy)
  have hcurve : ContMDiffOn 𝓘(ℝ, ℝ) 𝓘(ℝ, E) 1 (Phi ∘ line) (Icc 0 1) :=
    (Phi.contMDiffOn_toFun.of_le (by decide)).comp (hline.contMDiff.of_le (by decide)).contMDiffOn
      (fun t ht => hU (hmem t ht))
  have hd (t : ℝ) : mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, E) line t 1 = y - z := by
    have h := ((hasDerivAt_id t).smul_const (y - z)).add_const z
    have h' : HasDerivAt line (y - z) t := by
      simpa only [id_eq, one_smul] using! h
    rw [mfderiv_eq_fderiv, h'.hasFDerivAt.fderiv]
    change (1 : ℝ) • (y - z) = y - z
    exact one_smul ℝ (y - z)
  have hs : ∀ t ∈ Ioo (0 : ℝ) 1,
      Real.sqrt (g.inner ((Phi ∘ line) t)
        (mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, E) (Phi ∘ line) t 1)
        (mfderiv 𝓘(ℝ, ℝ) 𝓘(ℝ, E) (Phi ∘ line) t 1)) ≤ 2 * ‖y - z‖ := by
    intro t ht
    have ht' : t ∈ Icc (0 : ℝ) 1 := ⟨ht.1.le, ht.2.le⟩
    have hp := (Phi.contMDiffOn_toFun.contMDiffAt
      (Phi.open_source.mem_nhds (hU (hmem t ht')))).mdifferentiableAt (by decide)
    have hc := mfderiv_comp_apply t hp (hline.contMDiff.mdifferentiable (by decide) t) 1
    rw [hd] at hc
    rw [hc]
    apply Real.sqrt_le_iff.mpr
    refine ⟨by positivity, ?_⟩
    simpa only [Function.comp_apply, mul_pow, show (2 : ℝ) ^ 2 = 4 by norm_num]
      using hcomp (line t) (hmem t ht') (y - z)
  have hdist := riemannianEDistOf_le_of_curve_speed_bound g (by norm_num : (0 : ℝ) ≤ 1)
    hcurve hs
  simpa [line, Function.comp_def] using hdist

end BryantVerification.Kappa
