import BryantSymmetry.SublevelCoareaDerivative

/-!
Integrals over the levels with the weight `|∇F|`, as a function of the level.

`levelFlux g F u c` is the integral of `u ΔF + ⟨∇F, ∇u⟩` over the sublevel `{F ≤ c}`. For a
regular level with a compact sublevel it is `∫_{F = c} u |∇F|`, and its derivative in the
level is `∫_{F = c} (u ΔF + ⟨∇F, ∇u⟩) / |∇F|`.
-/

noncomputable section
open DifferentialGeometry.Topology.Morse.Polymorphic (levelSetMetric)
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000
namespace BryantVerification.LevelGeometry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Topology.Morse DifferentialGeometry.Integral.DivergenceTheorem
open DifferentialGeometry.Integral.DivergenceTheorem.WithBoundary

variable {m : ℕ} {H : Type*} [TopologicalSpace H] {M : Type*} [TopologicalSpace M]
  [ChartedSpace H M] (I : ModelWithCorners ℝ (MorseModel (m + 1)) H)
  [I.Boundaryless] [IsManifold I ∞ M] [T2Space M] [SigmaCompactSpace M]

private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩
private local instance (f : M → ℝ) (a : ℝ) : MeasurableSpace (LevelSetSpace f a) :=
  borel (LevelSetSpace f a)
private local instance (f : M → ℝ) (a : ℝ) : BorelSpace (LevelSetSpace f a) := ⟨rfl⟩

/-- The integral of `u |∇F|` over the level `{F = c}`, written as the integral of the
divergence of `u ∇F` over the sublevel. -/
def levelFlux (g : SmoothRiemannianMetric I M) (F : C^∞⟮I, M; ℝ⟯) (u : M → ℝ) (c : ℝ) : ℝ :=
  ∫ x in {x | F x ≤ c}, (u x * ΔG g F x + tangentSectionAction (gradG g F) u x)
    ∂(Integral.Measure.riemannianVolumeMeasure (I := I) (M := M) g)

/-- On a regular level with a compact sublevel, `levelFlux` is the integral of `u |∇F|` over
the level. -/
theorem levelFlux_eq_level_integral
    (g : SmoothRiemannianMetric I M) (F : C^∞⟮I, M; ℝ⟯) (c : ℝ)
    (hreg : ∀ x : M, F x = c → ¬ IsCriticalPointAt I F x)
    (hcompact : IsCompact {x : M | F x ≤ c})
    (u : M → ℝ) (hu : ContMDiff I 𝓘(ℝ, ℝ) ∞ u) :
    letI := manifoldLevelSetChartedSpace I F c F.contMDiff hreg
    letI := manifoldLevelSetIsManifold I F c F.contMDiff hreg
    letI : SigmaCompactSpace (LevelSetSpace F c) :=
      (isClosed_eq F.contMDiff.continuous continuous_const).sigmaCompactSpace
    levelFlux I g F u c =
      ∫ y : LevelSetSpace F c, u y.1 * Real.sqrt (normGradSqFun g F y.1)
        ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel m))
          (M := LevelSetSpace F c) (levelSetMetric I g F c F.contMDiff hreg)) :=
  (level_weighted_integral_eq_sublevel I g F c hreg hcompact u hu).symm

/-- The derivative of `levelFlux` in the level:
`d/dc ∫_{F = c} u |∇F| = ∫_{F = c} (u ΔF + ⟨∇F, ∇u⟩) / |∇F|`. -/
theorem levelFlux_hasDerivAt
    (g : SmoothRiemannianMetric I M) (F : C^∞⟮I, M; ℝ⟯)
    {u : M → ℝ} (hu : ContMDiff I 𝓘(ℝ, ℝ) ∞ u) {a b : ℝ}
    (hreg : ∀ c : ℝ, a ≤ c → c ≤ b → ∀ x : M, F x = c → ¬ IsCriticalPointAt I F x)
    (hcompact : IsCompact {x : M | F x ≤ b}) {c : ℝ} (hac : a < c) (hcb : c < b) :
    letI := manifoldLevelSetChartedSpace I F c F.contMDiff (hreg c hac.le hcb.le)
    letI := manifoldLevelSetIsManifold I F c F.contMDiff (hreg c hac.le hcb.le)
    letI : SigmaCompactSpace (LevelSetSpace F c) :=
      (isClosed_eq F.contMDiff.continuous continuous_const).sigmaCompactSpace
    HasDerivAt (levelFlux I g F u)
      (∫ y : LevelSetSpace F c,
        (u y.1 * ΔG g F y.1 + tangentSectionAction (gradG g F) u y.1) *
          (Real.sqrt (normGradSqFun g F y.1))⁻¹
        ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel m))
          (M := LevelSetSpace F c)
          (levelSetMetric I g F c F.contMDiff (hreg c hac.le hcb.le)))) c :=
  sublevel_integral_hasDerivAt_level I g F
    ((hu.mul (divergence_g_contMDiff g (gradG g F))).add
      (tangentSectionAction_contMDiff (gradG g F) hu)) hreg hcompact hac hcb

end BryantVerification.LevelGeometry
