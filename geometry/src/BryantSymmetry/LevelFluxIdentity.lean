import BryantSymmetry.UnivRegularSublevel
import BryantSymmetry.RegularLevelMetric

/-!
Integrals over a regular level as integrals over the sublevel.

For a smooth function `F` with a compact sublevel `{F ≤ a}` whose boundary level is regular,
and a smooth function `u`, the divergence theorem of the library for the field `u ∇F` reads
`∫_{F = a} u |∇F| = ∫_{F ≤ a} (u ΔF + ⟨∇F, ∇u⟩)`.
-/

noncomputable section
open DifferentialGeometry.Topology.Morse.Polymorphic (integral_sublevel_mul_divergence_add_tangentSectionAction_eq_levelSet_flux levelSetMetric)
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

/-- The integral of `u |∇F|` over a regular level is the integral of `u ΔF + ⟨∇F, ∇u⟩` over
the sublevel. -/
theorem level_weighted_integral_eq_sublevel
    (g : SmoothRiemannianMetric I M) (F : C^∞⟮I, M; ℝ⟯) (a : ℝ)
    (hreg : ∀ x : M, F x = a → ¬ IsCriticalPointAt I F x)
    (hcompact : IsCompact {x : M | F x ≤ a})
    (u : M → ℝ) (hu : ContMDiff I 𝓘(ℝ, ℝ) ∞ u) :
    letI := manifoldLevelSetChartedSpace I F a F.contMDiff hreg
    letI := manifoldLevelSetIsManifold I F a F.contMDiff hreg
    letI : SigmaCompactSpace (LevelSetSpace F a) :=
      (isClosed_eq F.contMDiff.continuous continuous_const).sigmaCompactSpace
    (∫ y : LevelSetSpace F a, u y.1 * Real.sqrt (normGradSqFun g F y.1)
        ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel m))
          (M := LevelSetSpace F a) (levelSetMetric I g F a F.contMDiff hreg))) =
      ∫ x in {x | F x ≤ a}, u x * ΔG g F x + tangentSectionAction (gradG g F) u x
        ∂(Integral.Measure.riemannianVolumeMeasure (I := I) (M := M) g) := by
  let := manifoldLevelSetChartedSpace I F a F.contMDiff hreg
  let := manifoldLevelSetIsManifold I F a F.contMDiff hreg
  let : CompactSpace (SublevelSpace F a) := isCompact_iff_compactSpace.mp hcompact
  let : SigmaCompactSpace (LevelSetSpace F a) :=
    (isClosed_eq F.contMDiff.continuous continuous_const).sigmaCompactSpace
  have hs := integral_sublevel_mul_divergence_add_tangentSectionAction_eq_levelSet_flux
    I g F a F.contMDiff hreg (gradG g F) u hu (HasCompactSupport.of_compactSpace _)
  refine Eq.trans ?_ hs.symm
  apply integral_congr_ae
  filter_upwards with y
  have hgrad : mvfderiv I F y.1 (gradG g F y.1) = normGradSqFun g F y.1 := by
    change mvfderiv I F y.1 (gradientFun g F y.1) = _
    exact (inner_gradientFun g F y.1 (gradientFun g F y.1)).symm
  rw [hgrad]
  have hn := normGradSqFun_nonneg g F y.1
  by_cases hzero : Real.sqrt (normGradSqFun g F y.1) = 0
  · have hz : normGradSqFun g F y.1 = 0 := (Real.sqrt_eq_zero hn).mp hzero
    rw [hz, Real.sqrt_zero]
    ring
  · have hsq := Real.mul_self_sqrt hn
    have hinv : (Real.sqrt (normGradSqFun g F y.1))⁻¹ * normGradSqFun g F y.1 =
        Real.sqrt (normGradSqFun g F y.1) := by
      rw [inv_mul_eq_div, div_eq_iff hzero]
      exact hsq.symm
    rw [mul_assoc, hinv]

end BryantVerification.LevelGeometry
