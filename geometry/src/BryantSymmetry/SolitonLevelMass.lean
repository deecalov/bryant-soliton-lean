import BryantSymmetry.SolitonLevelGreen

/-!
The derivatives in the level of the weighted area, mass and mean of the scalar curvature.

On the level `Σ = {F = c}` with `w = 1 / √(C - R)`: `A' = ∫ R w`, so the weighted area is
nondecreasing above the critical point; Green's identity on `Σ` and `dw = (1/2) w³ dR` give
`B' = ∫ (R² + ⟨∇F, ∇R⟩) w = ∫ e w + (1/2) ∫ w³ |∇^Σ R|²` with
`e = ⟨∇R, ∇F⟩ + Δ_Σ R + R²` (the quantity of Lemma 2.9 of Brendle, arXiv 1202.1264); hence
`m' = (∫ e w + (1/2) ∫ w³ |∇^Σ R|² - m ∫ R w) / A` for the weighted mean `m = B / A`.
-/

noncomputable section
open DifferentialGeometry.Topology.Morse.Polymorphic (levelSetMetric)
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Roundness
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Topology.Morse DifferentialGeometry.Integral.DivergenceTheorem
open BryantVerification.UpstreamAdapter BryantVerification.LevelGeometry
open BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

/-- The pointwise algebra of the derivative of the mass. -/
theorem mass_pointwise_real {R P P' L w : ℝ} (hP : P = P') :
    (R * R + P) * w = (P' + L + R ^ 2) * w + (-1) * (w * L) := by
  rw [hP]
  ring

/-- The derivative of the mean from those of the mass and the area. -/
theorem mean_derivative_real {A B A' B' : ℝ} (hA : A ≠ 0) :
    (B' * A - B * A') / A ^ 2 = (B' - B / A * A') / A := by
  field_simp

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩
private local instance (F : M → ℝ) (a : ℝ) : MeasurableSpace (LevelSetSpace F a) :=
  borel (LevelSetSpace F a)
private local instance (F : M → ℝ) (a : ℝ) : BorelSpace (LevelSetSpace F a) := ⟨rfl⟩

/-- The derivative of the weighted area: `A' = ∫ R / √(C - R)`. -/
theorem steady_levelArea_hasDerivAt (h : SteadyNoncollapsed3 g f kappa) {C : ℝ}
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
    HasDerivAt (levelArea g f)
      (∫ y : LevelSetSpace (paperPotential f) c,
        metricScalarAt g y.1 * (Real.sqrt (C - metricScalarAt g y.1))⁻¹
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
  have hA := steady_levelFlux_hasDerivAt h hC hcrit
    (u := fun _ : M => (1 : ℝ)) contMDiff_const hc
  refine hA.congr_deriv ?_
  apply integral_congr_ae
  filter_upwards with y
  have h0 := inner_gradient_const (g := g) (f := f) y.1
  have hval : ((fun _ : M => (1 : ℝ)) y.1 * metricScalarAt g y.1 +
        g.inner y.1 (gradFun g (paperPotential f) y.1)
          (gradFun g (fun _ : M => (1 : ℝ)) y.1)) *
      (Real.sqrt (C - metricScalarAt g y.1))⁻¹ =
      metricScalarAt g y.1 * (Real.sqrt (C - metricScalarAt g y.1))⁻¹ := by
    rw [h0, add_zero, one_mul]
  exact hval

/-- The weighted area is nondecreasing above the critical point. -/
theorem steady_levelArea_monotoneOn (h : SteadyNoncollapsed3 g f kappa) {C : ℝ}
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p) :
    MonotoneOn (levelArea g f) (Ioi (paperPotential f p)) := by
  have hd (c : ℝ) (hc : paperPotential f p < c) :
      ∃ D, HasDerivAt (levelArea g f) D c ∧ 0 ≤ D := by
    refine ⟨_, steady_levelArea_hasDerivAt h hC hcrit hc, ?_⟩
    refine integral_nonneg (fun y => ?_)
    exact mul_nonneg (steady_scalar_positive h y.1).le (inv_nonneg.mpr (Real.sqrt_nonneg _))
  apply monotoneOn_of_deriv_nonneg (convex_Ioi _)
  · intro x hx
    exact (Classical.choose_spec (hd x hx)).1.continuousAt.continuousWithinAt
  · rw [interior_Ioi]
    intro x hx
    exact (Classical.choose_spec (hd x hx)).1.differentiableAt.differentiableWithinAt
  · rw [interior_Ioi]
    intro x hx
    rw [(Classical.choose_spec (hd x hx)).1.deriv]
    exact (Classical.choose_spec (hd x hx)).2

/-- The derivative of the weighted mass after Green's identity on the level:
`B' = ∫ e w + (1/2) ∫ w³ |∇^Σ R|²`. -/
theorem steady_levelMass_hasDerivAt_green (h : SteadyNoncollapsed3 g f kappa) {C : ℝ}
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
    HasDerivAt (levelMass g f)
      ((∫ y : LevelSetSpace (paperPotential f) c,
          (g.inner y.1 (gradFun g (fun z : M => metricScalarAt g z) y.1)
              (gradFun g (paperPotential f) y.1) +
            laplacian (LeviCivita (levelSetMetric (model 3) g (paperPotential f) c
                (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hc)))
              (levelSetMetric (model 3) g (paperPotential f) c
                (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hc))
              (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y +
            metricScalarAt g y.1 ^ 2) *
          (Real.sqrt (C - metricScalarAt g y.1))⁻¹
        ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential f) c)
          (levelSetMetric (model 3) g (paperPotential f) c
            (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hc)))) +
        1 / 2 * ∫ y : LevelSetSpace (paperPotential f) c,
          (Real.sqrt (C - metricScalarAt g y.1))⁻¹ ^ 3 *
            normGradSqFun (levelSetMetric (model 3) g (paperPotential f) c
              (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hc))
              (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y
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
  have hK : IsCompact {x : M | paperPotential f x = c} :=
    (steady_potential_sublevel_compact h c).of_isClosed_subset
      (isClosed_eq (paperPotential f).contMDiff.continuous continuous_const)
      (fun x hx => le_of_eq hx)
  have : CompactSpace (LevelSetSpace (paperPotential f) c) := isCompact_iff_compactSpace.mp hK
  have hι : ContMDiff 𝓘(ℝ, MorseModel 2) (model 3) ∞
      (fun y : LevelSetSpace (paperPotential f) c => y.1) :=
    contMDiff_levelSetInclusion (model 3) (paperPotential f) c (paperPotential f).contMDiff hreg
  have hR := metricScalar_smooth g
  have hRS : ContMDiff 𝓘(ℝ, MorseModel 2) 𝓘(ℝ, ℝ) ∞
      (fun y : LevelSetSpace (paperPotential f) c => metricScalarAt g y.1) := hR.comp hι
  have hpos (y : LevelSetSpace (paperPotential f) c) : 0 < C - metricScalarAt g y.1 :=
    level_gradient_sq_pos hC hreg y.1 y.2
  have hsq (y : LevelSetSpace (paperPotential f) c) :
      0 < Real.sqrt (C - metricScalarAt g y.1) := Real.sqrt_pos.mpr (hpos y)
  have hwS : ContMDiff 𝓘(ℝ, MorseModel 2) 𝓘(ℝ, ℝ) ∞
      (fun y : LevelSetSpace (paperPotential f) c =>
        (Real.sqrt (C - metricScalarAt g y.1))⁻¹) := by
    intro y
    have h1 : ContMDiffAt 𝓘(ℝ, MorseModel 2) 𝓘(ℝ, ℝ) ∞
        (fun y : LevelSetSpace (paperPotential f) c => C - metricScalarAt g y.1) y :=
      (contMDiff_const.sub hRS) y
    have h2 : ContMDiffAt 𝓘(ℝ, MorseModel 2) 𝓘(ℝ, ℝ) ∞
        (fun y : LevelSetSpace (paperPotential f) c => Real.sqrt (C - metricScalarAt g y.1)) y :=
      ContDiffAt.comp_contMDiffAt (g := fun t : ℝ => Real.sqrt t)
        (f := fun y : LevelSetSpace (paperPotential f) c => C - metricScalarAt g y.1)
        (Real.contDiffAt_sqrt (hpos y).ne') h1
    exact h2.inv₀ (hsq y).ne'
  have hwid (y : LevelSetSpace (paperPotential f) c) :
      (Real.sqrt (C - metricScalarAt g y.1))⁻¹ * (Real.sqrt (C - metricScalarAt g y.1))⁻¹ *
        (metricScalarAt g y.1 - C) = -1 := by
    have hs := Real.mul_self_sqrt (hpos y).le
    have hne := (hsq y).ne'
    field_simp
    linarith
  set G := levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg
    with hGdef
  set X := gradG G ⟨fun y : LevelSetSpace (paperPotential f) c => metricScalarAt g y.1, hRS⟩
    with hXdef
  have hdw (y : LevelSetSpace (paperPotential f) c) :
      tangentSectionAction X (fun y : LevelSetSpace (paperPotential f) c =>
        (Real.sqrt (C - metricScalarAt g y.1))⁻¹) y =
      1 / 2 * (Real.sqrt (C - metricScalarAt g y.1))⁻¹ ^ 3 *
        tangentSectionAction X
          (fun y : LevelSetSpace (paperPotential f) c => metricScalarAt g y.1) y :=
    tangentSectionAction_inv_sqrt X hRS hwS C (fun y => inv_pos.mpr (hsq y)) hwid y
  have hdR (y : LevelSetSpace (paperPotential f) c) :
      tangentSectionAction X
          (fun y : LevelSetSpace (paperPotential f) c => metricScalarAt g y.1) y =
        normGradSqFun G (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y :=
    tangentSectionAction_gradient_self G ⟨_, hRS⟩ y
  -- the pointwise form of the gradient term
  have hgrad (y : LevelSetSpace (paperPotential f) c) :
      G.inner y (gradG G ⟨_, hwS⟩ y) (X y) =
        1 / 2 * ((Real.sqrt (C - metricScalarAt g y.1))⁻¹ ^ 3 *
          normGradSqFun G (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y) := by
    have h1 := tangentSectionAction_grad_g_eq_inner G hwS X y
    rw [G.symm, ← h1, hdw y, hdR y]
    ring
  -- Green's identity on the level
  have hgreen := green_first_integral_inner_grad_eq_neg_integral_smul_laplacian G hwS hRS
    (HasCompactSupport.of_compactSpace _)
  have cR : Continuous (fun y : LevelSetSpace (paperPotential f) c => metricScalarAt g y.1) :=
    hRS.continuous
  have cw : Continuous (fun y : LevelSetSpace (paperPotential f) c =>
      (Real.sqrt (C - metricScalarAt g y.1))⁻¹) := hwS.continuous
  have cP : Continuous (fun y : LevelSetSpace (paperPotential f) c =>
      g.inner y.1 (gradFun g (fun z : M => metricScalarAt g z) y.1)
        (gradFun g (paperPotential f) y.1)) := by
    have hsw : (fun x : M => g.inner x (gradFun g (fun z : M => metricScalarAt g z) x)
        (gradFun g (paperPotential f) x)) =
        fun x : M => g.inner x (gradFun g (paperPotential f) x)
          (gradFun g (fun z : M => metricScalarAt g z) x) :=
      funext (fun x => g.symm x _ _)
    have hc0 := inner_gradient_continuous (g := g) (f := f) hR
    rw [← hsw] at hc0
    exact hc0.comp continuous_subtype_val
  have cΔ : Continuous (fun y : LevelSetSpace (paperPotential f) c =>
      ΔG G ⟨fun y : LevelSetSpace (paperPotential f) c => metricScalarAt g y.1, hRS⟩ y) :=
    (divergence_g_contMDiff G _).continuous
  have hlap (y : LevelSetSpace (paperPotential f) c) :
      laplacian (LeviCivita G) G
          (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y =
        ΔG G ⟨fun y : LevelSetSpace (paperPotential f) c => metricScalarAt g y.1, hRS⟩ y :=
    laplacian_levi_eq G hRS y
  have cL : Continuous (fun y : LevelSetSpace (paperPotential f) c =>
      laplacian (LeviCivita G) G
        (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y) := by
    have hfun : (fun y : LevelSetSpace (paperPotential f) c =>
        laplacian (LeviCivita G) G
          (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y) =
        fun y : LevelSetSpace (paperPotential f) c =>
          ΔG G ⟨fun y : LevelSetSpace (paperPotential f) c => metricScalarAt g y.1, hRS⟩ y :=
      funext hlap
    rw [hfun]
    exact cΔ
  have iE : Integrable (fun y : LevelSetSpace (paperPotential f) c =>
      (g.inner y.1 (gradFun g (fun z : M => metricScalarAt g z) y.1)
          (gradFun g (paperPotential f) y.1) +
        laplacian (LeviCivita G) G
          (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y +
        metricScalarAt g y.1 ^ 2) *
      (Real.sqrt (C - metricScalarAt g y.1))⁻¹)
      (Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
        (M := LevelSetSpace (paperPotential f) c) G) :=
    level_integrable h hreg (((cP.add cL).add (cR.pow 2)).mul cw)
  have iL : Integrable (fun y : LevelSetSpace (paperPotential f) c =>
      (Real.sqrt (C - metricScalarAt g y.1))⁻¹ *
        ΔG G ⟨fun y : LevelSetSpace (paperPotential f) c => metricScalarAt g y.1, hRS⟩ y)
      (Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
        (M := LevelSetSpace (paperPotential f) c) G) :=
    level_integrable h hreg (cw.mul cΔ)
  -- the integral of the gradient term
  have hG3 : (∫ y : LevelSetSpace (paperPotential f) c,
      (Real.sqrt (C - metricScalarAt g y.1))⁻¹ *
        ΔG G ⟨fun y : LevelSetSpace (paperPotential f) c => metricScalarAt g y.1, hRS⟩ y
      ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
        (M := LevelSetSpace (paperPotential f) c) G)) =
      -(1 / 2 * ∫ y : LevelSetSpace (paperPotential f) c,
        (Real.sqrt (C - metricScalarAt g y.1))⁻¹ ^ 3 *
          normGradSqFun G (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y
        ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential f) c) G)) := by
    rw [← integral_const_mul, ← integral_congr_ae (Filter.Eventually.of_forall hgrad)]
    rw [hgreen, neg_neg]
  -- the decomposition of the derivative of the mass
  have hP (y : LevelSetSpace (paperPotential f) c) :
      (metricScalarAt g y.1 * metricScalarAt g y.1 +
          g.inner y.1 (gradFun g (paperPotential f) y.1)
            (gradFun g (fun z : M => metricScalarAt g z) y.1)) *
        (Real.sqrt (C - metricScalarAt g y.1))⁻¹ =
      (g.inner y.1 (gradFun g (fun z : M => metricScalarAt g z) y.1)
          (gradFun g (paperPotential f) y.1) +
        laplacian (LeviCivita G) G
          (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y +
        metricScalarAt g y.1 ^ 2) *
      (Real.sqrt (C - metricScalarAt g y.1))⁻¹ +
      (-1) * ((Real.sqrt (C - metricScalarAt g y.1))⁻¹ *
        ΔG G ⟨fun y : LevelSetSpace (paperPotential f) c => metricScalarAt g y.1, hRS⟩ y) := by
    rw [← hlap y]
    exact mass_pointwise_real (g.symm y.1 _ _)
  have hsplit := integral_congr_ae (μ := Integral.Measure.riemannianVolumeMeasure
    (I := 𝓘(ℝ, MorseModel 2)) (M := LevelSetSpace (paperPotential f) c) G)
    (Filter.Eventually.of_forall hP)
  rw [integral_add iE (iL.const_mul (-1)), integral_const_mul, hG3] at hsplit
  refine (steady_levelFlux_hasDerivAt h hC hcrit hR hc).congr_deriv ?_
  change (∫ y : LevelSetSpace (paperPotential f) c,
      (metricScalarAt g y.1 * metricScalarAt g y.1 +
          g.inner y.1 (gradFun g (paperPotential f) y.1)
            (gradFun g (fun z : M => metricScalarAt g z) y.1)) *
        (Real.sqrt (C - metricScalarAt g y.1))⁻¹
      ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
        (M := LevelSetSpace (paperPotential f) c) G)) = _
  rw [hsplit]
  ring

/-- The derivative of the weighted mean:
`m' = (∫ e w + (1/2) ∫ w³ |∇^Σ R|² - m ∫ R w) / A`. -/
theorem steady_levelMean_hasDerivAt (h : SteadyNoncollapsed3 g f kappa) {C : ℝ}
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
    HasDerivAt (levelMean g f)
      ((((∫ y : LevelSetSpace (paperPotential f) c,
          (g.inner y.1 (gradFun g (fun z : M => metricScalarAt g z) y.1)
              (gradFun g (paperPotential f) y.1) +
            laplacian (LeviCivita (levelSetMetric (model 3) g (paperPotential f) c
                (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hc)))
              (levelSetMetric (model 3) g (paperPotential f) c
                (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hc))
              (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y +
            metricScalarAt g y.1 ^ 2) *
          (Real.sqrt (C - metricScalarAt g y.1))⁻¹
        ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential f) c)
          (levelSetMetric (model 3) g (paperPotential f) c
            (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hc)))) +
        1 / 2 * ∫ y : LevelSetSpace (paperPotential f) c,
          (Real.sqrt (C - metricScalarAt g y.1))⁻¹ ^ 3 *
            normGradSqFun (levelSetMetric (model 3) g (paperPotential f) c
              (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hc))
              (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y
          ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
            (M := LevelSetSpace (paperPotential f) c)
            (levelSetMetric (model 3) g (paperPotential f) c
              (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hc)))) -
        levelMean g f c * ∫ y : LevelSetSpace (paperPotential f) c,
          metricScalarAt g y.1 * (Real.sqrt (C - metricScalarAt g y.1))⁻¹
          ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
            (M := LevelSetSpace (paperPotential f) c)
            (levelSetMetric (model 3) g (paperPotential f) c
              (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hc)))) /
        levelArea g f c) c := by
  have hA0 := (steady_levelArea_pos h hc).ne'
  have hd := HasDerivAt.div (steady_levelMass_hasDerivAt_green h hC hcrit hc)
    (steady_levelArea_hasDerivAt h hC hcrit hc) hA0
  refine hd.congr_deriv ?_
  unfold levelMean
  exact mean_derivative_real hA0

end BryantVerification.Roundness
