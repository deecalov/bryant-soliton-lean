import BryantSymmetry.SublevelFluxDerivative
import BryantSymmetry.LevelCutoffQuotient

/-!
The derivative in the level of an integral over sublevels, in the classical form.

For a smooth `F` whose levels between `a` and `b` are regular and whose sublevel `{F ≤ b}` is
compact, and any smooth `q`, `d/dc ∫_{F ≤ c} q = ∫_{F = c} q / |∇F|` for `a < c < b`. Near
the level `c` the function `q` is `Θ |∇F|²` for a globally smooth `Θ`, and the statement is
the weighted one of `sublevel_weighted_integral_hasDerivAt_level`.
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

/-- The coarea formula in differentiated form: `d/dc ∫_{F ≤ c} q = ∫_{F = c} q / |∇F|`. -/
theorem sublevel_integral_hasDerivAt_level
    (g : SmoothRiemannianMetric I M) (F : C^∞⟮I, M; ℝ⟯)
    {q : M → ℝ} (hq : ContMDiff I 𝓘(ℝ, ℝ) ∞ q) {a b : ℝ}
    (hreg : ∀ c : ℝ, a ≤ c → c ≤ b → ∀ x : M, F x = c → ¬ IsCriticalPointAt I F x)
    (hcompact : IsCompact {x : M | F x ≤ b}) {c : ℝ} (hac : a < c) (hcb : c < b) :
    letI := manifoldLevelSetChartedSpace I F c F.contMDiff (hreg c hac.le hcb.le)
    letI := manifoldLevelSetIsManifold I F c F.contMDiff (hreg c hac.le hcb.le)
    letI : SigmaCompactSpace (LevelSetSpace F c) :=
      (isClosed_eq F.contMDiff.continuous continuous_const).sigmaCompactSpace
    HasDerivAt
      (fun c => ∫ x in {x | F x ≤ c}, q x
        ∂(Integral.Measure.riemannianVolumeMeasure (I := I) (M := M) g))
      (∫ y : LevelSetSpace F c, q y.1 * (Real.sqrt (normGradSqFun g F y.1))⁻¹
        ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel m))
          (M := LevelSetSpace F c)
          (levelSetMetric I g F c F.contMDiff (hreg c hac.le hcb.le)))) c := by
  have hfin : IsFiniteMeasureOnCompacts
      (Integral.Measure.riemannianVolumeMeasure (I := I) (M := M) g) :=
    Integral.Measure.riemannianVolumeMeasure_isFiniteMeasureOnCompacts g
  have hNs : ContMDiff I 𝓘(ℝ, ℝ) ∞ (normGradSqFun g F) := normGradSqFun_contMDiff g F.contMDiff
  have hNpos : ∀ x : M, a ≤ F x → F x ≤ b → 0 < normGradSqFun g F x := by
    intro x h1 h2
    refine lt_of_le_of_ne (normGradSqFun_nonneg g F x) (fun h0 => ?_)
    exact hreg (F x) h1 h2 x rfl (normGradSqFun_eq_zero_iff.mp h0.symm)
  have haa' : a < (a + c) / 2 := by linarith
  have ha'c : (a + c) / 2 < c := by linarith
  have hcb' : c < (c + b) / 2 := by linarith
  have hb'b : (c + b) / 2 < b := by linarith
  obtain ⟨Θ, hΘ, hΘN⟩ := exists_smooth_quotient_on_band F.contMDiff hNs hq haa' hb'b
    (fun x => normGradSqFun_nonneg g F x) hNpos
  have hd := sublevel_weighted_integral_hasDerivAt_level I g F hΘ hreg hcompact hac hcb
  have hKb' : IsCompact {x : M | F x ≤ (c + b) / 2} :=
    hcompact.of_isClosed_subset (isClosed_le F.contMDiff.continuous continuous_const)
      (fun x hx => le_trans hx hb'b.le)
  have hband := sublevel_integral_hasDerivAt_of_eq_on_band
    (μ := Integral.Measure.riemannianVolumeMeasure (I := I) (M := M) g)
    F.contMDiff.continuous hq.continuous
    (hΘ.continuous.mul (normGradSqFun_continuous g F.contMDiff)) hKb'
    (fun x h1 h2 => hΘN x h1 h2) ha'c hcb' hd
  refine hband.congr_deriv ?_
  apply integral_congr_ae
  filter_upwards with y
  have hN0 := hNpos y.1 (by rw [y.2]; exact hac.le) (by rw [y.2]; exact hcb.le)
  have hs : 0 < Real.sqrt (normGradSqFun g F y.1) := Real.sqrt_pos.mpr hN0
  have hsq := Real.mul_self_sqrt hN0.le
  have hq' := hΘN y.1 (by rw [y.2]; exact ha'c.le) (by rw [y.2]; exact hcb'.le)
  have hval : Θ y.1 * Real.sqrt (normGradSqFun g F y.1) =
      q y.1 * (Real.sqrt (normGradSqFun g F y.1))⁻¹ := by
    rw [← hq', eq_mul_inv_iff_mul_eq₀ hs.ne', mul_assoc, hsq]
  exact hval

end BryantVerification.LevelGeometry
