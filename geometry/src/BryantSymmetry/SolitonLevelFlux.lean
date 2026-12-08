import BryantSymmetry.LevelFlux
import BryantSymmetry.ProperPotential
import BryantSymmetry.PotentialDrift
import BryantSymmetry.LevelRoundness
import DifferentialGeometry.Analysis.Integration.DivergenceTheorem.Green.GradientFormula

/-!
Integrals over the levels of the potential of the soliton, with the weight `|∇F|`.

For the paper potential `F` of a steady soliton, with `R + |∇F|² = C` and the unique critical
point `p`, all levels above `F(p)` are regular and all sublevels are compact, and `ΔF = R`.
So for a smooth `u` the function `c ↦ ∫_{F = c} u |∇F|` is differentiable above `F(p)`, with
the derivative `∫_{F = c} (u R + ⟨∇F, ∇u⟩) / √(C - R)`.

The manifold may lie in any universe: the divergence theorem of the library on the regular
sublevels is used through its universe-polymorphic copy `BryantSymmetry.UnivRegularSublevel`
(Part 90).
-/

noncomputable section
open DifferentialGeometry.Topology.Morse.Polymorphic (levelSetMetric)
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000
namespace BryantVerification.Roundness
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Topology.Morse DifferentialGeometry.Integral.DivergenceTheorem
open BryantVerification.UpstreamAdapter BryantVerification.LevelGeometry
open BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩
private local instance (F : M → ℝ) (a : ℝ) : MeasurableSpace (LevelSetSpace F a) :=
  borel (LevelSetSpace F a)
private local instance (F : M → ℝ) (a : ℝ) : BorelSpace (LevelSetSpace F a) := ⟨rfl⟩

omit [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M] in
/-- The levels above the unique critical point of the potential are regular. -/
theorem level_regular_of_unique_critical {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {c : ℝ} (hc : paperPotential f p < c) :
    ∀ x : M, paperPotential f x = c → ¬ IsCriticalPointAt (model 3) (paperPotential f) x := by
  intro x hx hxc
  have hxp := hcrit x hxc
  subst hxp
  linarith

/-- The derivative in the level of the integral of `u |∇F|` over the levels of the potential
of the soliton: `d/dc ∫_{F = c} u |∇F| = ∫_{F = c} (u R + ⟨∇F, ∇u⟩) / √(C - R)`. -/
theorem steady_levelFlux_hasDerivAt (h : SteadyNoncollapsed3 g f kappa) {C : ℝ}
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {u : M → ℝ} (hu : ContMDiff (model 3) 𝓘(ℝ, ℝ) ∞ u) {c : ℝ}
    (hc : paperPotential f p < c) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) c
      (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hc)
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) c
      (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hc)
    letI : SigmaCompactSpace (LevelSetSpace (paperPotential f) c) :=
      (isClosed_eq (paperPotential f).contMDiff.continuous continuous_const).sigmaCompactSpace
    HasDerivAt (levelFlux (model 3) g (paperPotential f) u)
      (∫ y : LevelSetSpace (paperPotential f) c,
        (u y.1 * metricScalarAt g y.1 +
            g.inner y.1 (gradFun g (paperPotential f) y.1) (gradFun g u y.1)) *
          (Real.sqrt (C - metricScalarAt g y.1))⁻¹
        ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential f) c)
          (levelSetMetric (model 3) g (paperPotential f) c
            (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hc)))) c := by
  have hband : ∀ c' : ℝ, (paperPotential f p + c) / 2 ≤ c' → c' ≤ c + 1 →
      ∀ x : M, paperPotential f x = c' →
        ¬ IsCriticalPointAt (model 3) (paperPotential f) x :=
    fun c' h1 _ => level_regular_of_unique_critical hcrit (by linarith)
  have hd := levelFlux_hasDerivAt (model 3) g (paperPotential f) hu hband
    (steady_potential_sublevel_compact h (c + 1))
    (by linarith : (paperPotential f p + c) / 2 < c) (by linarith : c < c + 1)
  refine hd.congr_deriv ?_
  apply integral_congr_ae
  filter_upwards with y
  have hΔ : ΔG g (paperPotential f) y.1 = metricScalarAt g y.1 :=
    congrFun (paperPotential_laplacian h.steady) y.1
  have hN : normGradSqFun g (paperPotential f) y.1 = C - metricScalarAt g y.1 := by
    have hy := hC y.1
    change g.inner y.1 (gradFun g (paperPotential f) y.1)
      (gradFun g (paperPotential f) y.1) = _
    linarith
  have ht : tangentSectionAction (gradG g (paperPotential f)) u y.1 =
      g.inner y.1 (gradFun g (paperPotential f) y.1) (gradFun g u y.1) :=
    tangentSectionAction_grad_g_eq_inner g hu (gradG g (paperPotential f)) y.1
  have hval : (u y.1 * ΔG g (paperPotential f) y.1 +
        tangentSectionAction (gradG g (paperPotential f)) u y.1) *
      (Real.sqrt (normGradSqFun g (paperPotential f) y.1))⁻¹ =
      (u y.1 * metricScalarAt g y.1 +
          g.inner y.1 (gradFun g (paperPotential f) y.1) (gradFun g u y.1)) *
        (Real.sqrt (C - metricScalarAt g y.1))⁻¹ := by
    rw [hΔ, hN, ht]
  exact hval

end BryantVerification.Roundness
