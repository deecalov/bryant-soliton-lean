import BryantSymmetry.SolitonLevelVariance
import DifferentialGeometry.Analysis.Integration.DivergenceTheorem.Green.Identities
import DifferentialGeometry.Geometry.Operator.Laplacian.LeviCivitaIdentification
import Mathlib.Analysis.SpecialFunctions.Sqrt

/-!
The derivative of the weighted variance after an integration by parts on the level.

On the level `Σ = {F = c}` with the induced metric, write `w = 1 / √(C - R)` and
`e = ⟨∇R, ∇F⟩ + Δ_Σ R + R²` (the quantity of Lemma 2.9 of Brendle, arXiv 1202.1264, which
is `O(R² √R)`). Green's identity on the closed surface `Σ` and `dw = (1/2) w³ dR` give
`V' = ∫ (2 w + (R - m) w³) |∇^Σ R|² + ∫ (R (R - m)² - 2 (R - m) R²) w + 2 ∫ (R - m) e w`.
-/

noncomputable section
open DifferentialGeometry.Topology.Morse.Polymorphic (levelSetMetric)
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.LevelGeometry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Integral.DivergenceTheorem

/-- The algebra of the derivative of `w` with `w² (C - ρ) = 1`. -/
theorem inv_sqrt_derivative_real {w tw tρ ρ C : ℝ} (hw : 0 < w)
    (hid : w * w * (ρ - C) = -1)
    (h : (tw * w + w * tw) * (ρ - C) + w * w * tρ = 0) :
    tw = 1 / 2 * w ^ 3 * tρ := by
  have hρ : ρ - C = -1 / (w * w) := by
    rw [eq_div_iff (by positivity)]
    linarith
  rw [hρ] at h
  field_simp at h
  nlinarith [h]

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]

omit [FiniteDimensional ℝ E] in
/-- If `w > 0` and `w² (ρ - C) = -1`, then `dw = (1/2) w³ dρ` along every field. -/
theorem tangentSectionAction_inv_sqrt
    (X : Cₛ^∞⟮I; E, (TangentSpace I : M → Type _)⟯) {ρ w : M → ℝ}
    (hρ : ContMDiff I 𝓘(ℝ, ℝ) ∞ ρ) (hw : ContMDiff I 𝓘(ℝ, ℝ) ∞ w) (C : ℝ)
    (hw0 : ∀ x, 0 < w x) (hid : ∀ x, w x * w x * (ρ x - C) = -1) (x : M) :
    tangentSectionAction (I := I) X w x =
      1 / 2 * w x ^ 3 * tangentSectionAction (I := I) X ρ x := by
  have hconst : (w * w) * (fun y => ρ y - C) = fun _ => (-1 : ℝ) := funext (fun y => hid y)
  have h0 : tangentSectionAction (I := I) X ((w * w) * (fun y => ρ y - C)) x = 0 := by
    rw [hconst]
    exact tangentSectionAction_const X (-1) x
  rw [tangentSectionAction_mul X (hw.mul hw) (hρ.sub contMDiff_const) x,
    tangentSectionAction_mul X hw hw x, tangentSectionAction_sub_const X hρ C x] at h0
  exact inv_sqrt_derivative_real (hw0 x) (hid x) h0

end BryantVerification.LevelGeometry

namespace BryantVerification.Roundness
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Topology.Morse DifferentialGeometry.Integral.DivergenceTheorem
open BryantVerification.UpstreamAdapter BryantVerification.LevelGeometry
open BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

/-- The pointwise algebra of the integration by parts. -/
theorem green_pointwise_real {R m P L w : ℝ} :
    (R * (R - m) ^ 2 + 2 * (R - m) * P) * w =
      (R * (R - m) ^ 2 - 2 * (R - m) * R ^ 2) * w + 2 * ((R - m) * (P + L + R ^ 2) * w) +
        (-2) * ((R - m) * w * L) := by
  ring

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩
private local instance (F : M → ℝ) (a : ℝ) : MeasurableSpace (LevelSetSpace F a) :=
  borel (LevelSetSpace F a)
private local instance (F : M → ℝ) (a : ℝ) : BorelSpace (LevelSetSpace F a) := ⟨rfl⟩

/-- The derivative of the weighted variance after Green's identity on the level:
`V' = ∫ (2 w + (R - m) w³) |∇^Σ R|² + ∫ (R (R - m)² - 2 (R - m) R²) w + 2 ∫ (R - m) e w`
with `w = 1 / √(C - R)` and `e = ⟨∇R, ∇F⟩ + Δ_Σ R + R²`. -/
theorem steady_levelVariance_hasDerivAt_green (h : SteadyNoncollapsed3 g f kappa) {C : ℝ}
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
      ((∫ y : LevelSetSpace (paperPotential f) c,
          (2 * (Real.sqrt (C - metricScalarAt g y.1))⁻¹ +
              (metricScalarAt g y.1 - levelMean g f c) *
                (Real.sqrt (C - metricScalarAt g y.1))⁻¹ ^ 3) *
            normGradSqFun (levelSetMetric (model 3) g (paperPotential f) c
              (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hc))
              (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y
          ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
            (M := LevelSetSpace (paperPotential f) c)
            (levelSetMetric (model 3) g (paperPotential f) c
              (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hc)))) +
        (∫ y : LevelSetSpace (paperPotential f) c,
          (metricScalarAt g y.1 * (metricScalarAt g y.1 - levelMean g f c) ^ 2 -
              2 * (metricScalarAt g y.1 - levelMean g f c) * metricScalarAt g y.1 ^ 2) *
            (Real.sqrt (C - metricScalarAt g y.1))⁻¹
          ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
            (M := LevelSetSpace (paperPotential f) c)
            (levelSetMetric (model 3) g (paperPotential f) c
              (paperPotential f).contMDiff (level_regular_of_unique_critical hcrit hc)))) +
        2 * ∫ y : LevelSetSpace (paperPotential f) c,
          (metricScalarAt g y.1 - levelMean g f c) *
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
  have hφ : ContMDiff 𝓘(ℝ, MorseModel 2) 𝓘(ℝ, ℝ) ∞
      (fun y : LevelSetSpace (paperPotential f) c =>
        (metricScalarAt g y.1 - levelMean g f c) *
          (Real.sqrt (C - metricScalarAt g y.1))⁻¹) :=
    (hRS.sub contMDiff_const).mul hwS
  -- the derivative of the weight on the level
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
      G.inner y (gradG G ⟨_, hφ⟩ y) (X y) =
        1 / 2 * ((2 * (Real.sqrt (C - metricScalarAt g y.1))⁻¹ +
            (metricScalarAt g y.1 - levelMean g f c) *
              (Real.sqrt (C - metricScalarAt g y.1))⁻¹ ^ 3) *
          normGradSqFun G (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y) := by
    have h1 := tangentSectionAction_grad_g_eq_inner G hφ X y
    have h2 := tangentSectionAction_mul X
      (hRS.sub (contMDiff_const (c := levelMean g f c))) hwS y
    have h3 := tangentSectionAction_sub_const X hRS (levelMean g f c) y
    rw [G.symm, ← h1]
    change tangentSectionAction X ((fun y : LevelSetSpace (paperPotential f) c =>
        metricScalarAt g y.1 - levelMean g f c) *
      (fun y : LevelSetSpace (paperPotential f) c =>
        (Real.sqrt (C - metricScalarAt g y.1))⁻¹)) y = _
    rw [h2, h3, hdw y, hdR y]
    ring
  -- Green's identity on the level
  have hgreen := green_first_integral_inner_grad_eq_neg_integral_smul_laplacian G hφ hRS
    (HasCompactSupport.of_compactSpace _)
  -- continuity of the pieces on the level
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
  have cN : Continuous (normGradSqFun G
      (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1)) :=
    normGradSqFun_continuous G hRS
  -- integrability of the pieces
  have i1 : Integrable (fun y : LevelSetSpace (paperPotential f) c =>
      (metricScalarAt g y.1 * (metricScalarAt g y.1 - levelMean g f c) ^ 2 -
          2 * (metricScalarAt g y.1 - levelMean g f c) * metricScalarAt g y.1 ^ 2) *
        (Real.sqrt (C - metricScalarAt g y.1))⁻¹)
      (Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
        (M := LevelSetSpace (paperPotential f) c) G) :=
    level_integrable h hreg (((cR.mul ((cR.sub continuous_const).pow 2)).sub
      ((continuous_const.mul (cR.sub continuous_const)).mul (cR.pow 2))).mul cw)
  have i2 : Integrable (fun y : LevelSetSpace (paperPotential f) c =>
      (metricScalarAt g y.1 - levelMean g f c) *
        (g.inner y.1 (gradFun g (fun z : M => metricScalarAt g z) y.1)
            (gradFun g (paperPotential f) y.1) +
          laplacian (LeviCivita G) G
            (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y +
          metricScalarAt g y.1 ^ 2) *
        (Real.sqrt (C - metricScalarAt g y.1))⁻¹)
      (Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
        (M := LevelSetSpace (paperPotential f) c) G) := by
    have hfun : (fun y : LevelSetSpace (paperPotential f) c =>
        laplacian (LeviCivita G) G
          (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y) =
        fun y : LevelSetSpace (paperPotential f) c =>
          ΔG G ⟨fun y : LevelSetSpace (paperPotential f) c => metricScalarAt g y.1, hRS⟩ y :=
      funext hlap
    have cL : Continuous (fun y : LevelSetSpace (paperPotential f) c =>
        laplacian (LeviCivita G) G
          (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y) := by
      rw [hfun]
      exact cΔ
    exact level_integrable h hreg
      (((cR.sub continuous_const).mul ((cP.add cL).add (cR.pow 2))).mul cw)
  have i3 : Integrable (fun y : LevelSetSpace (paperPotential f) c =>
      (metricScalarAt g y.1 - levelMean g f c) * (Real.sqrt (C - metricScalarAt g y.1))⁻¹ *
        ΔG G ⟨fun y : LevelSetSpace (paperPotential f) c => metricScalarAt g y.1, hRS⟩ y)
      (Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
        (M := LevelSetSpace (paperPotential f) c) G) :=
    level_integrable h hreg (((cR.sub continuous_const).mul cw).mul cΔ)
  -- the integral of the gradient term
  have hG3 : (∫ y : LevelSetSpace (paperPotential f) c,
      (metricScalarAt g y.1 - levelMean g f c) * (Real.sqrt (C - metricScalarAt g y.1))⁻¹ *
        ΔG G ⟨fun y : LevelSetSpace (paperPotential f) c => metricScalarAt g y.1, hRS⟩ y
      ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
        (M := LevelSetSpace (paperPotential f) c) G)) =
      -(1 / 2 * ∫ y : LevelSetSpace (paperPotential f) c,
        (2 * (Real.sqrt (C - metricScalarAt g y.1))⁻¹ +
            (metricScalarAt g y.1 - levelMean g f c) *
              (Real.sqrt (C - metricScalarAt g y.1))⁻¹ ^ 3) *
          normGradSqFun G (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y
        ∂(Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential f) c) G)) := by
    rw [← integral_const_mul, ← integral_congr_ae (Filter.Eventually.of_forall hgrad)]
    rw [hgreen, neg_neg]
  -- the decomposition of the derivative of Part 48
  have hP (y : LevelSetSpace (paperPotential f) c) :
      (metricScalarAt g y.1 * (metricScalarAt g y.1 - levelMean g f c) ^ 2 +
          2 * (metricScalarAt g y.1 - levelMean g f c) *
            g.inner y.1 (gradFun g (fun z : M => metricScalarAt g z) y.1)
              (gradFun g (paperPotential f) y.1)) *
        (Real.sqrt (C - metricScalarAt g y.1))⁻¹ =
      (metricScalarAt g y.1 * (metricScalarAt g y.1 - levelMean g f c) ^ 2 -
          2 * (metricScalarAt g y.1 - levelMean g f c) * metricScalarAt g y.1 ^ 2) *
        (Real.sqrt (C - metricScalarAt g y.1))⁻¹ +
      2 * ((metricScalarAt g y.1 - levelMean g f c) *
        (g.inner y.1 (gradFun g (fun z : M => metricScalarAt g z) y.1)
            (gradFun g (paperPotential f) y.1) +
          laplacian (LeviCivita G) G
            (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y +
          metricScalarAt g y.1 ^ 2) *
        (Real.sqrt (C - metricScalarAt g y.1))⁻¹) +
      (-2) * ((metricScalarAt g y.1 - levelMean g f c) *
        (Real.sqrt (C - metricScalarAt g y.1))⁻¹ *
        ΔG G ⟨fun y : LevelSetSpace (paperPotential f) c => metricScalarAt g y.1, hRS⟩ y) := by
    rw [← hlap y]
    exact green_pointwise_real
  have hs12 : Integrable (fun y : LevelSetSpace (paperPotential f) c =>
      (metricScalarAt g y.1 * (metricScalarAt g y.1 - levelMean g f c) ^ 2 -
          2 * (metricScalarAt g y.1 - levelMean g f c) * metricScalarAt g y.1 ^ 2) *
        (Real.sqrt (C - metricScalarAt g y.1))⁻¹ +
      2 * ((metricScalarAt g y.1 - levelMean g f c) *
        (g.inner y.1 (gradFun g (fun z : M => metricScalarAt g z) y.1)
            (gradFun g (paperPotential f) y.1) +
          laplacian (LeviCivita G) G
            (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y +
          metricScalarAt g y.1 ^ 2) *
        (Real.sqrt (C - metricScalarAt g y.1))⁻¹))
      (Integral.Measure.riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
        (M := LevelSetSpace (paperPotential f) c) G) := i1.add (i2.const_mul 2)
  have hsplit := integral_congr_ae (μ := Integral.Measure.riemannianVolumeMeasure
    (I := 𝓘(ℝ, MorseModel 2)) (M := LevelSetSpace (paperPotential f) c) G)
    (Filter.Eventually.of_forall hP)
  rw [integral_add hs12 (i3.const_mul (-2)), integral_add i1 (i2.const_mul 2),
    integral_const_mul, integral_const_mul, hG3] at hsplit
  refine (steady_levelVariance_hasDerivAt h hC hcrit hc).congr_deriv ?_
  rw [hsplit]
  ring

end BryantVerification.Roundness
