import BryantSymmetry.LevelFluxIdentity
import BryantSymmetry.FluxShiftPointwise
import BryantSymmetry.SublevelDerivative
import DifferentialGeometry.Analysis.Integration.Measure.Riemannian.Properties
import DifferentialGeometry.Geometry.Operator.DirectionalDerivative

/-!
The derivative in the level of an integral over the sublevels of a smooth function.

For a smooth `F` whose levels between `a` and `b` are regular and whose sublevel `{F ≤ b}` is
compact, and a smooth `Θ`,
`d/dc ∫_{F ≤ c} Θ |∇F|² = ∫_{F ≤ c} (Θ ΔF + ⟨∇F, ∇Θ⟩) = ∫_{F = c} Θ |∇F|`
for `a < c < b`. This is the coarea formula in differentiated form; it is obtained from the
divergence theorem of the library for the fields `(F - c) Θ ∇F` and `Θ ∇F`.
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

/-- The divergence theorem for the field `(F - c) Θ ∇F` on the sublevels `{F ≤ c'}` and
`{F ≤ c}`. -/
theorem sublevel_flux_shift
    (g : SmoothRiemannianMetric I M) (F : C^∞⟮I, M; ℝ⟯)
    {Θ : M → ℝ} (hΘ : ContMDiff I 𝓘(ℝ, ℝ) ∞ Θ) {c c' : ℝ}
    (hregc : ∀ x : M, F x = c → ¬ IsCriticalPointAt I F x)
    (hregc' : ∀ x : M, F x = c' → ¬ IsCriticalPointAt I F x)
    (hcc : c ≤ c') (hcompact : IsCompact {x : M | F x ≤ c'}) :
    (∫ x in {x | F x ≤ c'},
        ((F x - c) * (Θ x * ΔG g F x + tangentSectionAction (gradG g F) Θ x) +
          Θ x * normGradSqFun g F x)
        ∂(Integral.Measure.riemannianVolumeMeasure (I := I) (M := M) g)) -
      (∫ x in {x | F x ≤ c},
        ((F x - c) * (Θ x * ΔG g F x + tangentSectionAction (gradG g F) Θ x) +
          Θ x * normGradSqFun g F x)
        ∂(Integral.Measure.riemannianVolumeMeasure (I := I) (M := M) g)) =
      (c' - c) * ∫ x in {x | F x ≤ c'},
        (Θ x * ΔG g F x + tangentSectionAction (gradG g F) Θ x)
        ∂(Integral.Measure.riemannianVolumeMeasure (I := I) (M := M) g) := by
  have hcompactc : IsCompact {x : M | F x ≤ c} :=
    hcompact.of_isClosed_subset (isClosed_le F.contMDiff.continuous continuous_const)
      (fun x hx => le_trans hx hcc)
  have hu : ContMDiff I 𝓘(ℝ, ℝ) ∞ ((fun y => F y - c) * Θ) :=
    (F.contMDiff.sub contMDiff_const).mul hΘ
  have hfun : (fun x : M => ((fun y => F y - c) * Θ) x * ΔG g F x +
      tangentSectionAction (gradG g F) ((fun y => F y - c) * Θ) x) =
      fun x => (F x - c) * (Θ x * ΔG g F x + tangentSectionAction (gradG g F) Θ x) +
        Θ x * normGradSqFun g F x :=
    funext (fun x => flux_shift_pointwise g F hΘ c x)
  have h1 := level_weighted_integral_eq_sublevel I g F c' hregc' hcompact _ hu
  have h0 := level_weighted_integral_eq_sublevel I g F c hregc hcompactc _ hu
  have hΘ1 := level_weighted_integral_eq_sublevel I g F c' hregc' hcompact Θ hΘ
  rw [hfun] at h1 h0
  have hzero : (∫ x in {x | F x ≤ c},
      ((F x - c) * (Θ x * ΔG g F x + tangentSectionAction (gradG g F) Θ x) +
        Θ x * normGradSqFun g F x)
      ∂(Integral.Measure.riemannianVolumeMeasure (I := I) (M := M) g)) = 0 := by
    rw [← h0]
    apply integral_eq_zero_of_ae
    filter_upwards with y
    change (F y.1 - c) * Θ y.1 * Real.sqrt (normGradSqFun g F y.1) = 0
    rw [y.2, sub_self, zero_mul, zero_mul]
  rw [hzero, sub_zero, ← h1, ← hΘ1, ← integral_const_mul]
  apply integral_congr_ae
  filter_upwards with y
  change (F y.1 - c) * Θ y.1 * Real.sqrt (normGradSqFun g F y.1) =
    (c' - c) * (Θ y.1 * Real.sqrt (normGradSqFun g F y.1))
  rw [y.2]
  ring

/-- The coarea formula in differentiated form, with the derivative as an integral over the
sublevel. -/
theorem sublevel_weighted_integral_hasDerivAt
    (g : SmoothRiemannianMetric I M) (F : C^∞⟮I, M; ℝ⟯)
    {Θ : M → ℝ} (hΘ : ContMDiff I 𝓘(ℝ, ℝ) ∞ Θ) {a b : ℝ}
    (hreg : ∀ c : ℝ, a ≤ c → c ≤ b → ∀ x : M, F x = c → ¬ IsCriticalPointAt I F x)
    (hcompact : IsCompact {x : M | F x ≤ b}) {c : ℝ} (hac : a < c) (hcb : c < b) :
    HasDerivAt
      (fun c => ∫ x in {x | F x ≤ c}, Θ x * normGradSqFun g F x
        ∂(Integral.Measure.riemannianVolumeMeasure (I := I) (M := M) g))
      (∫ x in {x | F x ≤ c}, (Θ x * ΔG g F x + tangentSectionAction (gradG g F) Θ x)
        ∂(Integral.Measure.riemannianVolumeMeasure (I := I) (M := M) g)) c := by
  have hfin : IsFiniteMeasureOnCompacts
      (Integral.Measure.riemannianVolumeMeasure (I := I) (M := M) g) :=
    Integral.Measure.riemannianVolumeMeasure_isFiniteMeasureOnCompacts g
  have hΔ : Continuous (ΔG g F) := (divergence_g_contMDiff g (gradG g F)).continuous
  have hN : Continuous (normGradSqFun g F) := normGradSqFun_continuous g F.contMDiff
  have hLΘ : Continuous fun x => Θ x * ΔG g F x + tangentSectionAction (gradG g F) Θ x :=
    (hΘ.continuous.mul hΔ).add
      (tangentSectionAction_contMDiff (gradG g F) hΘ).continuous
  have hNpos : ∀ x : M, a ≤ F x → F x ≤ b → 0 < normGradSqFun g F x := by
    intro x h1 h2
    refine lt_of_le_of_ne (normGradSqFun_nonneg g F x) (fun h0 => ?_)
    exact hreg (F x) h1 h2 x rfl (normGradSqFun_eq_zero_iff.mp h0.symm)
  have hKc (c' : ℝ) (hc' : c' ≤ b) : IsCompact {x : M | F x ≤ c'} :=
    hcompact.of_isClosed_subset (isClosed_le F.contMDiff.continuous continuous_const)
      (fun x hx => le_trans hx hc')
  have hone : ContMDiff I 𝓘(ℝ, ℝ) ∞ (fun _ : M => (1 : ℝ)) := contMDiff_const
  have hL₁ : Continuous fun x => (1 : ℝ) * ΔG g F x +
      tangentSectionAction (gradG g F) (fun _ : M => (1 : ℝ)) x :=
    (continuous_const.mul hΔ).add
      (tangentSectionAction_contMDiff (gradG g F) hone).continuous
  refine sublevel_integral_hasDerivAt
    (μ := Integral.Measure.riemannianVolumeMeasure (I := I) (M := M) g)
    (F := F) (N := normGradSqFun g F) (Θ := Θ)
    (L₁ := fun x => (1 : ℝ) * ΔG g F x +
      tangentSectionAction (gradG g F) (fun _ : M => (1 : ℝ)) x)
    (LΘ := fun x => Θ x * ΔG g F x + tangentSectionAction (gradG g F) Θ x)
    F.contMDiff.continuous hN hΘ.continuous hL₁ hLΘ hcompact hNpos ?_ ?_ hac hcb
  · intro c₁ c₂ h1 h12 h2
    have h := sublevel_flux_shift I g F hone (hreg c₁ h1 (h12.trans h2))
      (hreg c₂ (h1.trans h12) h2) h12 (hKc c₂ h2)
    simp only [one_mul] at h ⊢
    exact h
  · intro c₁ c₂ h1 h12 h2
    exact sublevel_flux_shift I g F hΘ (hreg c₁ h1 (h12.trans h2))
      (hreg c₂ (h1.trans h12) h2) h12 (hKc c₂ h2)

/-- The coarea formula in differentiated form:
`d/dc ∫_{F ≤ c} Θ |∇F|² = ∫_{F = c} Θ |∇F|`. -/
theorem sublevel_weighted_integral_hasDerivAt_level
    (g : SmoothRiemannianMetric I M) (F : C^∞⟮I, M; ℝ⟯)
    {Θ : M → ℝ} (hΘ : ContMDiff I 𝓘(ℝ, ℝ) ∞ Θ) {a b : ℝ}
    (hreg : ∀ c : ℝ, a ≤ c → c ≤ b → ∀ x : M, F x = c → ¬ IsCriticalPointAt I F x)
    (hcompact : IsCompact {x : M | F x ≤ b}) {c : ℝ} (hac : a < c) (hcb : c < b) :
    letI := manifoldLevelSetChartedSpace I F c F.contMDiff (hreg c hac.le hcb.le)
    letI := manifoldLevelSetIsManifold I F c F.contMDiff (hreg c hac.le hcb.le)
    letI : SigmaCompactSpace (LevelSetSpace F c) :=
      (isClosed_eq F.contMDiff.continuous continuous_const).sigmaCompactSpace
    HasDerivAt
      (fun c => ∫ x in {x | F x ≤ c}, Θ x * normGradSqFun g F x
        ∂(Integral.Measure.riemannianVolumeMeasure (I := I) (M := M) g))
      (∫ y : LevelSetSpace F c, Θ y.1 * Real.sqrt (normGradSqFun g F y.1)
        ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel m))
          (M := LevelSetSpace F c)
          (levelSetMetric I g F c F.contMDiff (hreg c hac.le hcb.le)))) c := by
  have hK : IsCompact {x : M | F x ≤ c} :=
    hcompact.of_isClosed_subset (isClosed_le F.contMDiff.continuous continuous_const)
      (fun x hx => le_trans hx hcb.le)
  have h := sublevel_weighted_integral_hasDerivAt I g F hΘ hreg hcompact hac hcb
  rw [← level_weighted_integral_eq_sublevel I g F c (hreg c hac.le hcb.le) hK Θ hΘ] at h
  exact h

end BryantVerification.LevelGeometry
