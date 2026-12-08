import BryantSymmetry.SolitonLevelFlux
import BryantSymmetry.LevelVariance

/-!
The weighted variance of the scalar curvature on the levels of the potential of the soliton.

With the weight `|∇F| = √(C - R)` on the level `{F = c}`: the area `A = ∫ |∇F|`, the mass
`B = ∫ R |∇F|`, the second moment `Q = ∫ R² |∇F|`, the mean `m = B / A` and the variance
`V = Q - B² / A = ∫ (R - m)² |∇F|`. The area is positive above the critical point, and
`V' = ∫ (R (R - m)² + 2 (R - m) ⟨∇R, ∇F⟩) / √(C - R)`. This is the weighted form of the
quantity of Proposition 2.11 of Brendle, arXiv 1202.1264.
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

/-- The pointwise algebra of the derivative of the variance. -/
theorem variance_pointwise_real {R m P P' w i0 i2 : ℝ} (h0 : i0 = 0) (h2 : i2 = 2 * R * P)
    (hP : P = P') :
    (R ^ 2 * R + i2) * w - 2 * m * ((R * R + P) * w) + m ^ 2 * ((1 * R + i0) * w) =
      (R * (R - m) ^ 2 + 2 * (R - m) * P') * w := by
  rw [h0, h2, ← hP]
  ring

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]

private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩
private local instance (F : M → ℝ) (a : ℝ) : MeasurableSpace (LevelSetSpace F a) :=
  borel (LevelSetSpace F a)
private local instance (F : M → ℝ) (a : ℝ) : BorelSpace (LevelSetSpace F a) := ⟨rfl⟩

/-- The weighted area `∫_{F = c} |∇F|` of a level of the potential. -/
def levelArea (G : SmoothRiemannianMetric (model 3) M) (φ : C^∞⟮model 3, M; ℝ⟯) (c : ℝ) : ℝ :=
  levelFlux (model 3) G (paperPotential φ) (fun _ : M => (1 : ℝ)) c

/-- The weighted mass `∫_{F = c} R |∇F|` of the scalar curvature on a level. -/
def levelMass (G : SmoothRiemannianMetric (model 3) M) (φ : C^∞⟮model 3, M; ℝ⟯) (c : ℝ) : ℝ :=
  levelFlux (model 3) G (paperPotential φ) (fun x : M => metricScalarAt G x) c

/-- The weighted second moment `∫_{F = c} R² |∇F|` of the scalar curvature on a level. -/
def levelSecond (G : SmoothRiemannianMetric (model 3) M) (φ : C^∞⟮model 3, M; ℝ⟯) (c : ℝ) :
    ℝ :=
  levelFlux (model 3) G (paperPotential φ) (fun x : M => metricScalarAt G x ^ 2) c

/-- The weighted mean of the scalar curvature on a level. -/
def levelMean (G : SmoothRiemannianMetric (model 3) M) (φ : C^∞⟮model 3, M; ℝ⟯) (c : ℝ) : ℝ :=
  levelMass G φ c / levelArea G φ c

/-- The weighted variance of the scalar curvature on a level. -/
def levelVariance (G : SmoothRiemannianMetric (model 3) M) (φ : C^∞⟮model 3, M; ℝ⟯)
    (c : ℝ) : ℝ :=
  levelSecond G φ c - levelMass G φ c ^ 2 / levelArea G φ c

variable {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

omit [T2Space M] [SigmaCompactSpace M] in
/-- On a regular level `|∇F|² = C - R` is positive. -/
theorem level_gradient_sq_pos {C : ℝ}
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {c : ℝ} (hreg : ∀ x : M, paperPotential f x = c →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    (x : M) (hx : paperPotential f x = c) : 0 < C - metricScalarAt g x := by
  have h0 := normGradSqFun_nonneg g (paperPotential f) x
  have hne : normGradSqFun g (paperPotential f) x ≠ 0 :=
    fun hz => hreg x hx (normGradSqFun_eq_zero_iff.mp hz)
  have hpos : 0 < normGradSqFun g (paperPotential f) x := lt_of_le_of_ne h0 (Ne.symm hne)
  have hN : normGradSqFun g (paperPotential f) x = C - metricScalarAt g x := by
    have hx' := hC x
    change g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = _
    linarith
  rw [← hN]
  exact hpos

omit [T2Space M] [SigmaCompactSpace M] in
/-- `⟨∇F, ∇u⟩` is continuous for a smooth `u`. -/
theorem inner_gradient_continuous {u : M → ℝ} (hu : ContMDiff (model 3) 𝓘(ℝ, ℝ) ∞ u) :
    Continuous (fun x : M => g.inner x (gradFun g (paperPotential f) x) (gradFun g u x)) := by
  have heq : (fun x : M => g.inner x (gradFun g (paperPotential f) x) (gradFun g u x)) =
      tangentSectionAction (gradG g (paperPotential f)) u :=
    funext (fun x =>
      (tangentSectionAction_grad_g_eq_inner g hu (gradG g (paperPotential f)) x).symm)
  rw [heq]
  exact (tangentSectionAction_contMDiff (gradG g (paperPotential f)) hu).continuous

omit [T2Space M] [SigmaCompactSpace M] in
/-- The gradient of a constant is orthogonal to everything. -/
theorem inner_gradient_const (x : M) :
    g.inner x (gradFun g (paperPotential f) x) (gradFun g (fun _ : M => (1 : ℝ)) x) = 0 := by
  have h1 := tangentSectionAction_grad_g_eq_inner g
    (contMDiff_const : ContMDiff (model 3) 𝓘(ℝ, ℝ) ∞ (fun _ : M => (1 : ℝ)))
    (gradG g (paperPotential f)) x
  rw [tangentSectionAction_const] at h1
  exact h1.symm

omit [SigmaCompactSpace M] in
/-- `⟨∇F, ∇(R²)⟩ = 2 R ⟨∇F, ∇R⟩`. -/
theorem inner_gradient_sq (x : M) :
    g.inner x (gradFun g (paperPotential f) x)
        (gradFun g (fun y : M => metricScalarAt g y ^ 2) x) =
      2 * metricScalarAt g x *
        g.inner x (gradFun g (paperPotential f) x)
          (gradFun g (fun y : M => metricScalarAt g y) x) := by
  have hR := metricScalar_smooth g
  have hR2 : ContMDiff (model 3) 𝓘(ℝ, ℝ) ∞ (fun y : M => metricScalarAt g y ^ 2) := hR.pow 2
  have h1 : tangentSectionAction (gradG g (paperPotential f))
      (fun y : M => metricScalarAt g y ^ 2) x =
      g.inner x (gradFun g (paperPotential f) x)
        (gradFun g (fun y : M => metricScalarAt g y ^ 2) x) :=
    tangentSectionAction_grad_g_eq_inner g hR2 (gradG g (paperPotential f)) x
  have h2 : tangentSectionAction (gradG g (paperPotential f))
      (fun y : M => metricScalarAt g y) x =
      g.inner x (gradFun g (paperPotential f) x)
        (gradFun g (fun y : M => metricScalarAt g y) x) :=
    tangentSectionAction_grad_g_eq_inner g hR (gradG g (paperPotential f)) x
  have h3 := tangentSectionAction_mul (gradG g (paperPotential f)) hR hR x
  have hfun : (fun y : M => metricScalarAt g y ^ 2) =
      (fun y : M => metricScalarAt g y) * (fun y : M => metricScalarAt g y) := by
    funext y
    simp only [Pi.mul_apply, pow_two]
  calc g.inner x (gradFun g (paperPotential f) x)
        (gradFun g (fun y : M => metricScalarAt g y ^ 2) x) =
      tangentSectionAction (gradG g (paperPotential f))
        (fun y : M => metricScalarAt g y ^ 2) x := h1.symm
    _ = tangentSectionAction (gradG g (paperPotential f)) (fun y : M => metricScalarAt g y) x *
          metricScalarAt g x +
        metricScalarAt g x *
          tangentSectionAction (gradG g (paperPotential f))
            (fun y : M => metricScalarAt g y) x := by
      rw [hfun]
      exact h3
    _ = 2 * metricScalarAt g x *
        g.inner x (gradFun g (paperPotential f) x)
          (gradFun g (fun y : M => metricScalarAt g y) x) := by
      rw [h2]
      ring

/-- Continuous functions are integrable on a level of the potential. -/
theorem level_integrable (h : SteadyNoncollapsed3 g f kappa) {c : ℝ}
    (hreg : ∀ x : M, paperPotential f x = c →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    {φ : LevelSetSpace (paperPotential f) c → ℝ} (hφ : Continuous φ) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) c
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) c
      (paperPotential f).contMDiff hreg
    letI : SigmaCompactSpace (LevelSetSpace (paperPotential f) c) :=
      (isClosed_eq (paperPotential f).contMDiff.continuous continuous_const).sigmaCompactSpace
    Integrable φ (Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
      (M := LevelSetSpace (paperPotential f) c)
      (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg)) := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) c
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) c
    (paperPotential f).contMDiff hreg
  let : SigmaCompactSpace (LevelSetSpace (paperPotential f) c) :=
    (isClosed_eq (paperPotential f).contMDiff.continuous continuous_const).sigmaCompactSpace
  have hK : IsCompact {x : M | paperPotential f x = c} :=
    (steady_potential_sublevel_compact h c).of_isClosed_subset
      (isClosed_eq (paperPotential f).contMDiff.continuous continuous_const)
      (fun x hx => le_of_eq hx)
  have : CompactSpace (LevelSetSpace (paperPotential f) c) := isCompact_iff_compactSpace.mp hK
  have := Integral.Measure.riemannianVolumeMeasure_isFiniteMeasureOnCompacts
    (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg)
  exact hφ.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)

/-- The weighted area of a level above the critical point is positive. -/
theorem steady_levelArea_pos (h : SteadyNoncollapsed3 g f kappa) {p : M} {c : ℝ}
    (hc : paperPotential f p < c) : 0 < levelArea g f c := by
  have hfin := Integral.Measure.riemannianVolumeMeasure_isFiniteMeasureOnCompacts
    (I := model 3) (M := M) g
  have hopen := Integral.Measure.riemannianVolumeMeasure_isOpenPosMeasure
    (I := model 3) (M := M) g
  have hK := steady_potential_sublevel_compact h c
  have hpt : ∀ x : M, (1 : ℝ) * ΔG g (paperPotential f) x +
      tangentSectionAction (gradG g (paperPotential f)) (fun _ : M => (1 : ℝ)) x =
      metricScalarAt g x := by
    intro x
    rw [tangentSectionAction_const, add_zero, one_mul]
    exact congrFun (paperPotential_laplacian h.steady) x
  have heq : levelArea g f c = ∫ x in {x | paperPotential f x ≤ c}, metricScalarAt g x
      ∂(Integral.Measure.riemannianVolumeMeasure (I := model 3) (M := M) g) := by
    unfold levelArea levelFlux
    exact integral_congr_ae (Filter.Eventually.of_forall hpt)
  rw [heq]
  have hint : IntegrableOn (fun x : M => metricScalarAt g x) {x | paperPotential f x ≤ c}
      (Integral.Measure.riemannianVolumeMeasure (I := model 3) (M := M) g) :=
    (metricScalar_smooth g).continuous.continuousOn.integrableOn_compact hK
  rw [setIntegral_pos_iff_support_of_nonneg_ae
    (Filter.Eventually.of_forall (fun x => (steady_scalar_positive h x).le)) hint]
  have hlt : 0 < Integral.Measure.riemannianVolumeMeasure (I := model 3) (M := M) g
      {x | paperPotential f x < c} :=
    (isOpen_lt (paperPotential f).contMDiff.continuous continuous_const).measure_pos _
      ⟨p, hc⟩
  refine lt_of_lt_of_le hlt (measure_mono ?_)
  intro x hx
  have hx' : paperPotential f x < c := hx
  exact ⟨(steady_scalar_positive h x).ne', (le_of_lt hx' : paperPotential f x ≤ c)⟩

/-- The weighted variance is the integral of `(R - m)² |∇F|` over the level. -/
theorem steady_levelVariance_eq (h : SteadyNoncollapsed3 g f kappa) {C : ℝ}
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {c : ℝ} (hc : paperPotential f p < c) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) c
      (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hc)
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) c
      (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hc)
    letI : SigmaCompactSpace (LevelSetSpace (paperPotential f) c) :=
      (isClosed_eq (paperPotential f).contMDiff.continuous continuous_const).sigmaCompactSpace
    levelVariance g f c =
      ∫ y : LevelSetSpace (paperPotential f) c,
        (metricScalarAt g y.1 - levelMean g f c) ^ 2 * Real.sqrt (C - metricScalarAt g y.1)
        ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential f) c)
          (levelSetMetric (model 3) g (paperPotential f) c
            (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hc))) := by
  have hreg := level_regular_of_unique_critical hcrit hc
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) c
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) c
    (paperPotential f).contMDiff hreg
  let : SigmaCompactSpace (LevelSetSpace (paperPotential f) c) :=
    (isClosed_eq (paperPotential f).contMDiff.continuous continuous_const).sigmaCompactSpace
  have hK := steady_potential_sublevel_compact h c
  have hR := metricScalar_smooth g
  have hR2 : ContMDiff (model 3) 𝓘(ℝ, ℝ) ∞ (fun y : M => metricScalarAt g y ^ 2) := hR.pow 2
  have hN (y : LevelSetSpace (paperPotential f) c) :
      normGradSqFun g (paperPotential f) y.1 = C - metricScalarAt g y.1 := by
    have hy := hC y.1
    change g.inner y.1 (gradFun g (paperPotential f) y.1)
      (gradFun g (paperPotential f) y.1) = _
    linarith
  have hlev {u : M → ℝ} (hu : ContMDiff (model 3) 𝓘(ℝ, ℝ) ∞ u) :
      levelFlux (model 3) g (paperPotential f) u c =
        ∫ y : LevelSetSpace (paperPotential f) c,
          u y.1 * Real.sqrt (C - metricScalarAt g y.1)
          ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
            (M := LevelSetSpace (paperPotential f) c)
            (levelSetMetric (model 3) g (paperPotential f) c
              (paperPotential f).contMDiff hreg)) := by
    rw [levelFlux_eq_level_integral (model 3) g (paperPotential f) c hreg hK u hu]
    apply integral_congr_ae
    filter_upwards with y
    rw [hN y]
  have hcs : Continuous (fun y : LevelSetSpace (paperPotential f) c =>
      Real.sqrt (C - metricScalarAt g y.1)) :=
    (continuous_const.sub (hR.continuous.comp continuous_subtype_val)).sqrt
  have hRc : Continuous (fun y : LevelSetSpace (paperPotential f) c => metricScalarAt g y.1) :=
    hR.continuous.comp continuous_subtype_val
  have hA : levelArea g f c =
      ∫ y : LevelSetSpace (paperPotential f) c, Real.sqrt (C - metricScalarAt g y.1)
        ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential f) c)
          (levelSetMetric (model 3) g (paperPotential f) c
            (paperPotential f).contMDiff hreg)) := by
    unfold levelArea
    rw [hlev (u := fun _ : M => (1 : ℝ)) contMDiff_const]
    simp only [one_mul]
  have hB : levelMass g f c =
      ∫ y : LevelSetSpace (paperPotential f) c,
        metricScalarAt g y.1 * Real.sqrt (C - metricScalarAt g y.1)
        ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential f) c)
          (levelSetMetric (model 3) g (paperPotential f) c
            (paperPotential f).contMDiff hreg)) := hlev hR
  have hQ : levelSecond g f c =
      ∫ y : LevelSetSpace (paperPotential f) c,
        metricScalarAt g y.1 ^ 2 * Real.sqrt (C - metricScalarAt g y.1)
        ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential f) c)
          (levelSetMetric (model 3) g (paperPotential f) c
            (paperPotential f).contMDiff hreg)) := hlev hR2
  have hA0 := (steady_levelArea_pos h hc).ne'
  rw [hA] at hA0
  have hv := variance_eq_integral (n := fun y : LevelSetSpace (paperPotential f) c =>
      Real.sqrt (C - metricScalarAt g y.1))
    (r := fun y : LevelSetSpace (paperPotential f) c => metricScalarAt g y.1)
    (level_integrable h hreg hcs) (level_integrable h hreg (hRc.mul hcs))
    (level_integrable h hreg ((hRc.pow 2).mul hcs)) hA0
  unfold levelVariance levelMean
  rw [hA, hB, hQ]
  exact hv

/-- The derivative of the weighted variance in the level:
`V' = ∫_{F = c} (R (R - m)² + 2 (R - m) ⟨∇R, ∇F⟩) / √(C - R)`. -/
theorem steady_levelVariance_hasDerivAt (h : SteadyNoncollapsed3 g f kappa) {C : ℝ}
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    {c : ℝ} (hc : paperPotential f p < c) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) c
      (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hc)
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) c
      (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hc)
    letI : SigmaCompactSpace (LevelSetSpace (paperPotential f) c) :=
      (isClosed_eq (paperPotential f).contMDiff.continuous continuous_const).sigmaCompactSpace
    HasDerivAt (levelVariance g f)
      (∫ y : LevelSetSpace (paperPotential f) c,
        (metricScalarAt g y.1 * (metricScalarAt g y.1 - levelMean g f c) ^ 2 +
            2 * (metricScalarAt g y.1 - levelMean g f c) *
              g.inner y.1 (gradFun g (fun z : M => metricScalarAt g z) y.1)
                (gradFun g (paperPotential f) y.1)) *
          (Real.sqrt (C - metricScalarAt g y.1))⁻¹
        ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential f) c)
          (levelSetMetric (model 3) g (paperPotential f) c
            (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hc)))) c := by
  have hreg := level_regular_of_unique_critical hcrit hc
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) c
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) c
    (paperPotential f).contMDiff hreg
  let : SigmaCompactSpace (LevelSetSpace (paperPotential f) c) :=
    (isClosed_eq (paperPotential f).contMDiff.continuous continuous_const).sigmaCompactSpace
  have hR := metricScalar_smooth g
  have hR2 : ContMDiff (model 3) 𝓘(ℝ, ℝ) ∞ (fun y : M => metricScalarAt g y ^ 2) := hR.pow 2
  have hA := steady_levelFlux_hasDerivAt h hC hcrit
    (u := fun _ : M => (1 : ℝ)) contMDiff_const hc
  have hB := steady_levelFlux_hasDerivAt h hC hcrit hR hc
  have hQ := steady_levelFlux_hasDerivAt h hC hcrit hR2 hc
  have hint {u : M → ℝ} (hu : ContMDiff (model 3) 𝓘(ℝ, ℝ) ∞ u) :
      Integrable (fun y : LevelSetSpace (paperPotential f) c =>
        (u y.1 * metricScalarAt g y.1 +
          g.inner y.1 (gradFun g (paperPotential f) y.1) (gradFun g u y.1)) *
          (Real.sqrt (C - metricScalarAt g y.1))⁻¹)
        (Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential f) c)
          (levelSetMetric (model 3) g (paperPotential f) c
            (paperPotential f).contMDiff hreg)) := by
    apply level_integrable h hreg
    have hc1 : Continuous (fun x : M => u x * metricScalarAt g x +
        g.inner x (gradFun g (paperPotential f) x) (gradFun g u x)) :=
      (hu.continuous.mul hR.continuous).add (inner_gradient_continuous hu)
    have hc2 : Continuous (fun y : LevelSetSpace (paperPotential f) c =>
        Real.sqrt (C - metricScalarAt g y.1)) :=
      (continuous_const.sub (hR.continuous.comp continuous_subtype_val)).sqrt
    exact (hc1.comp continuous_subtype_val).mul (hc2.inv₀ (fun y =>
      (Real.sqrt_pos.mpr (level_gradient_sq_pos hC hreg y.1 y.2)).ne'))
  have hd := variance_hasDerivAt_integral (hint contMDiff_const) (hint hR) (hint hR2)
    hA hB hQ (steady_levelArea_pos h hc).ne'
  refine hd.congr_deriv ?_
  apply integral_congr_ae
  filter_upwards with y
  exact variance_pointwise_real (inner_gradient_const y.1) (inner_gradient_sq y.1)
    (g.symm y.1 _ _)

end BryantVerification.Roundness
