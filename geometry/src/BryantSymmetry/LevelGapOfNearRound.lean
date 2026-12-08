import BryantSymmetry.NearRoundGap
import BryantSymmetry.SolitonLevelGaussBound
import BryantSymmetry.RotationalSymmetryOfGap
import DifferentialGeometry.Geometry.Metric.Convergence.Naturality.PullbackCross
import DifferentialGeometry.Analysis.Integration.Measure.PullbackCross
import DifferentialGeometry.Geometry.Operator.Gradient.PullbackAt

/-!
# Lemma 2.10 from nearly round levels

The hypothesis of Stage 1 of the `LevelGap` block:

* `NearRoundSphere γ ρ² ε`: a metric `γ` on the unit sphere with
  `(1 - ε) ρ² g₀ ≤ γ ≤ (1 + ε) ρ² g₀` which has three conformal vector fields `X_j` with
  `∫ (div_γ X_j + 2 x_j)² dμ_γ ≤ ε² |S²|_γ`;
* `NearRoundLevels g f C p`: for every `ε > 0`, every high level `{F = c}` of the soliton is the
  image of a diffeomorphism `Φ` from the unit sphere (the sphere of the space form theorem, with the
  Euclidean model) such that `Φ^* g_Σ` is `NearRoundSphere` with `ρ² = 2 u / C`,
  `u = c + 1 - F(p)` (the normalisation of the level family of Parts 75 and 78).

Results:

* `levelGap_algebra`: the real algebra of the assembly;
* **`levelGap_of_nearRound`**: `NearRoundLevels` implies `LevelGap` (Lemma 2.10 of
  [Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264)). On a high level `Σ` with
  `ψ = R ∘ Φ`: the Gauss equation `|R_Σ - R| ≤ D u⁻²` (Part 96) and the invariance of the scalar
  curvature under `Φ` (library `metricScalar_cross`) give `|R_γ - ψ| ≤ D u⁻²`; the gap of the nearly
  round sphere (Part 95) gives `4 ∫ (ψ - t)² dμ_γ ≤ ρ² (∫ |∇ψ|²_γ dμ_γ + 650 D² u⁻⁴ A₀)`; the
  integrals are transported to `Σ` (library `riemannianVolumeMeasure_pullback_cross`,
  `normGradSqFun_comp_of_pullback_inner`); the weighted variance is at most
  `∫ (R - t)² √(C - R) ≤ √C ∫ (R - t)²`, the weight of the gradient term is at least `1 / √C`,
  and the weighted area is at least `(√C / 2) |Σ|`;
* **`rotationalSymmetryGoal_of_nearRound`**: the goal of the program from `NearRoundLevels`.
-/

noncomputable section
open DifferentialGeometry.Topology.Morse.Polymorphic (levelSetMetric levelSetMetric_inner)
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold Topology ContDiff InnerProductSpace RealInnerProductSpace
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Roundness
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Topology.Morse DifferentialGeometry.Integral.DivergenceTheorem
open DifferentialGeometry.Integral.Measure
open BryantVerification.UpstreamAdapter BryantVerification.LevelGeometry
open BryantVerification.Symmetry BryantVerification.Killing BryantVerification.RoundSphere
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

local notation "g₀" => roundMetric (E := E3) (n := 2)

private local instance : MeasurableSpace S2 := borel S2
private local instance : BorelSpace S2 := ⟨rfl⟩

/-- **A nearly round sphere**: `(1 - ε) ρ² g₀ ≤ γ ≤ (1 + ε) ρ² g₀`, and three conformal vector
fields `X_j` of `γ` with `∫ (div_γ X_j + 2 x_j)² dμ_γ ≤ ε² |S²|_γ`. -/
def NearRoundSphere (γ : SmoothRiemannianMetric (𝓡 2) S2) (ρsq ε : ℝ) : Prop :=
  (∀ (x : S2) (v : TangentSpace (𝓡 2) x),
      (1 - ε) * ρsq * (g₀).inner x v v ≤ γ.inner x v v ∧
        γ.inner x v v ≤ (1 + ε) * ρsq * (g₀).inner x v v) ∧
    ∃ X : Fin (2 + 1) → SphereField, ∀ j, IsConformalVectorField γ (X j) ∧
      ∫ x, (divergenceG γ (X j) x + 2 * ⟪e3 j, (x : E3)⟫) ^ 2
          ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := S2) γ) ≤
        ε ^ 2 * Measure.real (riemannianVolumeMeasure (I := 𝓡 2) (M := S2) γ) univ

/-- The real algebra of the assembly of `LevelGap`. -/
theorem levelGap_algebra {δ₀ u C V L E A A₀ Aγ D RHS : ℝ} (hδ : 0 < δ₀) (hu : 4 ≤ u)
    (hC : 0 < C) (hA₀ : 0 < A₀)
    (hgap : 4 * L ≤ 2 * u / C * (E + 650 * (D * u ^ (-2 : ℝ)) ^ 2 * A₀))
    (hV : V ≤ Real.sqrt C * L) (hV0 : 0 ≤ V)
    (hRHS : (Real.sqrt C)⁻¹ * E ≤ RHS)
    (hA : Real.sqrt C / 2 * Aγ ≤ A) (hAγ : (1 - 1 / 100) * (2 * u / C) * A₀ ≤ Aγ) :
    (2 - δ₀) / u * V - 2000 * D ^ 2 * u ^ (-4 : ℝ) * A ≤ RHS := by
  have hu0 : 0 < u := by linarith
  set s := Real.sqrt C with hs
  have hs0 : 0 < s := Real.sqrt_pos.mpr hC
  have hs2 : s ^ 2 = C := Real.sq_sqrt hC.le
  set w := u ^ (-2 : ℝ) with hw
  have hw0 : 0 < w := Real.rpow_pos_of_pos hu0 _
  have hw4 : u ^ (-4 : ℝ) = w ^ 2 := by
    rw [hw, ← Real.rpow_natCast, ← Real.rpow_mul hu0.le]
    norm_num
  rw [hw4]
  set X := 650 * (D * w) ^ 2 * A₀ with hX
  have hX0 : 0 ≤ X := by positivity
  -- the variance term
  have h1 : (2 - δ₀) / u * V ≤ 2 / u * V := by
    apply mul_le_mul_of_nonneg_right _ hV0
    exact div_le_div_of_nonneg_right (by linarith) hu0.le
  have hL : L ≤ u * (E + X) / (2 * C) := by
    rw [le_div_iff₀ (by positivity)]
    have : 2 * u / C * (E + X) * C = 2 * u * (E + X) := by field_simp
    nlinarith
  have h2 : 2 / u * V ≤ s⁻¹ * (E + X) := by
    calc 2 / u * V ≤ 2 / u * (s * L) := mul_le_mul_of_nonneg_left hV (by positivity)
      _ ≤ 2 / u * (s * (u * (E + X) / (2 * C))) :=
          mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left hL hs0.le) (by positivity)
      _ = s⁻¹ * (E + X) := by
          rw [← hs2]
          field_simp
  -- the area term
  have hA2 : (1 - 1 / 100) * u * A₀ / s ≤ A := by
    refine le_trans ?_ hA
    calc (1 - 1 / 100) * u * A₀ / s = s / 2 * ((1 - 1 / 100) * (2 * u / s ^ 2) * A₀) := by
          field_simp
      _ = s / 2 * ((1 - 1 / 100) * (2 * u / C) * A₀) := by rw [hs2]
      _ ≤ s / 2 * Aγ := mul_le_mul_of_nonneg_left hAγ (by positivity)
  have h3 : s⁻¹ * X ≤ 2000 * D ^ 2 * w ^ 2 * A := by
    have hk : 0 ≤ 2000 * D ^ 2 * w ^ 2 := by positivity
    calc s⁻¹ * X = 650 * D ^ 2 * w ^ 2 * (A₀ / s) := by rw [hX]; field_simp
      _ ≤ 2000 * D ^ 2 * w ^ 2 * ((1 - 1 / 100) * u * A₀ / s) := by
          have hA0s : 0 ≤ A₀ / s := by positivity
          have e : (1 - 1 / 100) * u * A₀ / s = ((1 - 1 / 100) * u) * (A₀ / s) := by ring
          rw [e]
          have hDw : 0 ≤ D ^ 2 * w ^ 2 := by positivity
          nlinarith [mul_nonneg hDw hA0s]
      _ ≤ 2000 * D ^ 2 * w ^ 2 * A := mul_le_mul_of_nonneg_left hA2 hk
  have h4 : s⁻¹ * (E + X) = s⁻¹ * E + s⁻¹ * X := by ring
  linarith

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]

private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩
private local instance (F : M → ℝ) (a : ℝ) : MeasurableSpace (LevelSetSpace F a) :=
  borel (LevelSetSpace F a)
private local instance (F : M → ℝ) (a : ℝ) : BorelSpace (LevelSetSpace F a) := ⟨rfl⟩

/-- **The hypothesis of Stage 1: nearly round high levels.** For every `ε > 0`, every high
level `{F = c}` is the image of a diffeomorphism `Φ` from the unit sphere such that the pulled
back level metric is a `NearRoundSphere` with `ρ² = 2 u / C`, `u = c + 1 - F(p)`. -/
def NearRoundLevels (G : SmoothRiemannianMetric (model 3) M) (φ : C^∞⟮model 3, M; ℝ⟯) (C : ℝ)
    (p : M)
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential φ : M → ℝ) q = 0 → q = p) :
    Prop :=
  ∀ ε : ℝ, 0 < ε → ∃ a₀ : ℝ, ∀ c : ℝ, ∀ hc : paperPotential φ p < c, a₀ ≤ c →
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential φ) c
      (paperPotential φ).contMDiff (level_regular_of_unique_critical hcrit hc)
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential φ) c
      (paperPotential φ).contMDiff (level_regular_of_unique_critical hcrit hc)
    ∃ Φ : S2 ≃ₘ⟮𝓡 2, 𝓘(ℝ, MorseModel 2)⟯ LevelSetSpace (paperPotential φ) c,
      NearRoundSphere
        (Diffeomorph.pullbackMetricCross (levelSetMetric (model 3) G (paperPotential φ) c
          (paperPotential φ).contMDiff (level_regular_of_unique_critical hcrit hc)) Φ)
        (2 * (c + 1 - paperPotential φ p) / C) ε

variable {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

/-- **Lemma 2.10 from nearly round levels**: `NearRoundLevels` implies `LevelGap`. -/
theorem levelGap_of_nearRound (h : SteadyNoncollapsed3 g f kappa) {C : ℝ} (hCpos : 0 < C)
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    (hnear : NearRoundLevels g f C p hcrit) : LevelGap g f C p hcrit := by
  intro δ₀ hδ₀
  obtain ⟨a₁, D, hD, hgauss⟩ := LevelLift.steady_immersed_level_gauss h hCpos hC hcrit
  obtain ⟨a₂, hnr⟩ := hnear (1 / 100) (by norm_num)
  refine ⟨max (max a₁ a₂) (paperPotential f p + 3), 2000 * D ^ 2, by positivity,
    fun c hc hca => ?_⟩
  have hca1 : a₁ ≤ c := ((le_max_left _ _).trans (le_max_left _ _)).trans hca
  have hca2 : a₂ ≤ c := ((le_max_right _ _).trans (le_max_left _ _)).trans hca
  have hu4 : 4 ≤ c + 1 - paperPotential f p := by
    have := (le_max_right (max a₁ a₂) (paperPotential f p + 3)).trans hca
    linarith
  have hu0 : 0 < c + 1 - paperPotential f p := by linarith
  have hreg := level_regular_of_unique_critical hcrit hc
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) c
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) c
    (paperPotential f).contMDiff hreg
  let : SigmaCompactSpace (LevelSetSpace (paperPotential f) c) :=
    (isClosed_eq (paperPotential f).contMDiff.continuous continuous_const).sigmaCompactSpace
  have hK := steady_potential_sublevel_compact h c
  have hKl : IsCompact {x : M | paperPotential f x = c} :=
    hK.of_isClosed_subset (isClosed_eq (paperPotential f).contMDiff.continuous continuous_const)
      (fun x hx => le_of_eq hx)
  have : CompactSpace (LevelSetSpace (paperPotential f) c) := isCompact_iff_compactSpace.mp hKl
  have := riemannianVolumeMeasure_isFiniteMeasure_of_compactSpace
    (I := 𝓘(ℝ, MorseModel 2)) (M := LevelSetSpace (paperPotential f) c)
    (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg)
  have := riemannianVolumeMeasure_isFiniteMeasure_of_compactSpace (I := 𝓡 2) (M := S2) g₀
  let _ : NeZero (Module.finrank ℝ (MorseModel 2)) := ⟨by simp [MorseModel]⟩
  let _ : NeZero (Module.finrank ℝ (EuclideanSpace ℝ (Fin 2))) := ⟨by simp⟩
  -- the level data
  have hR := metricScalar_smooth g
  have hι : ContMDiff 𝓘(ℝ, MorseModel 2) (model 3) ∞
      (fun y : LevelSetSpace (paperPotential f) c => y.1) :=
    contMDiff_levelSetInclusion (model 3) (paperPotential f) c (paperPotential f).contMDiff hreg
  have hRS : ContMDiff 𝓘(ℝ, MorseModel 2) 𝓘(ℝ, ℝ) ∞
      (fun y : LevelSetSpace (paperPotential f) c => metricScalarAt g y.1) := hR.comp hι
  have hRc : Continuous (fun y : LevelSetSpace (paperPotential f) c => metricScalarAt g y.1) :=
    hRS.continuous
  have hlevGauss := fun y => hgauss c hca1 (LevelSetSpace (paperPotential f) c)
    (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg)
    (fun y : LevelSetSpace (paperPotential f) c => y.1) hι
    (fun y u v => (levelSetMetric_inner (model 3) g (paperPotential f) c
      (paperPotential f).contMDiff hreg y u v).symm) (fun z => z.2) y
  have hRpos : ∀ y : LevelSetSpace (paperPotential f) c, 0 < metricScalarAt g y.1 :=
    fun y => (hlevGauss y).2.1
  have hRhalf : ∀ y : LevelSetSpace (paperPotential f) c, metricScalarAt g y.1 ≤ C / 2 := by
    intro y
    have h1 := (hlevGauss y).2.2
    have : 2 * C / (c + 1 - paperPotential f p) ≤ C / 2 := by
      rw [div_le_div_iff₀ hu0 two_pos]
      nlinarith
    linarith
  have hN (y : LevelSetSpace (paperPotential f) c) :
      normGradSqFun g (paperPotential f) y.1 = C - metricScalarAt g y.1 := by
    have hy := hC y.1
    change g.inner y.1 (gradFun g (paperPotential f) y.1)
      (gradFun g (paperPotential f) y.1) = _
    linarith
  have hlev {u : M → ℝ} (hu' : ContMDiff (model 3) 𝓘(ℝ, ℝ) ∞ u) :
      levelFlux (model 3) g (paperPotential f) u c =
        ∫ y : LevelSetSpace (paperPotential f) c,
          u y.1 * Real.sqrt (C - metricScalarAt g y.1)
          ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
            (M := LevelSetSpace (paperPotential f) c)
            (levelSetMetric (model 3) g (paperPotential f) c
              (paperPotential f).contMDiff hreg)) := by
    rw [levelFlux_eq_level_integral (model 3) g (paperPotential f) c hreg hK u hu']
    apply integral_congr_ae
    filter_upwards with y
    rw [hN y]
  -- continuity on the level
  have hWc : Continuous (fun y : LevelSetSpace (paperPotential f) c =>
      Real.sqrt (C - metricScalarAt g y.1)) :=
    Real.continuous_sqrt.comp (continuous_const.sub hRc)
  have hint : ∀ {F : LevelSetSpace (paperPotential f) c → ℝ}, Continuous F →
      Integrable F (riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
        (M := LevelSetSpace (paperPotential f) c)
        (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg)) :=
    fun hF => hF.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  -- the diffeomorphism from the sphere
  obtain ⟨Φ, hclose, X, hX⟩ := hnr c hc hca2
  have hmap := riemannianVolumeMeasure_pullback_cross
    (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg) Φ
  have htr : ∀ {F : S2 → ℝ}, Continuous F →
      ∫ x, F x ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := S2)
          (Diffeomorph.pullbackMetricCross (levelSetMetric (model 3) g (paperPotential f) c
            (paperPotential f).contMDiff hreg) Φ)) =
        ∫ y, F (Φ.symm y) ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential f) c)
          (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg)) := by
    intro F hF
    rw [hmap, integral_map Φ.symm.continuous.aemeasurable hF.aestronglyMeasurable]
  let ψ : C^∞⟮𝓡 2, S2; ℝ⟯ := ⟨fun x => metricScalarAt g (Φ x).1, hRS.comp Φ.contMDiff⟩
  have hψ (x : S2) : ψ x = metricScalarAt g (Φ x).1 := rfl
  -- the Gauss equation on the sphere
  have hgS : ∀ x : S2, |metricScalarAt (Diffeomorph.pullbackMetricCross
      (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg) Φ) x -
        ψ x| ≤ D * (c + 1 - paperPotential f p) ^ (-2 : ℝ) := by
    intro x
    rw [CheegerGromovCompactness.metricScalar_cross, hψ]
    exact (hlevGauss (Φ x)).1
  -- the gap of the nearly round sphere
  have hgap := near_round_gap
    (Diffeomorph.pullbackMetricCross (levelSetMetric (model 3) g (paperPotential f) c
      (paperPotential f).contMDiff hreg) Φ)
    (ρsq := 2 * (c + 1 - paperPotential f p) / C) (ε := 1 / 100) (η := 1 / 100)
    (by positivity) (by norm_num) le_rfl (by norm_num) le_rfl hclose X
    (fun j => (hX j).1) (fun j => (hX j).2) ψ hgS
  set t := (∫ z, ψ z ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := S2) g₀)) / roundArea with ht
  -- transport of the two integrals
  have hT1 : ∫ x, (ψ x - t) ^ 2 ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := S2)
      (Diffeomorph.pullbackMetricCross (levelSetMetric (model 3) g (paperPotential f) c
        (paperPotential f).contMDiff hreg) Φ)) =
      ∫ y, (metricScalarAt g y.1 - t) ^ 2 ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
        (M := LevelSetSpace (paperPotential f) c)
        (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg)) := by
    rw [htr (F := fun x => (ψ x - t) ^ 2) ((ψ.contMDiff.continuous.sub continuous_const).pow 2)]
    apply integral_congr_ae
    filter_upwards with y
    rw [hψ, Φ.apply_symm_apply]
  have hT2 : ∫ x, normGradSqFun (Diffeomorph.pullbackMetricCross (levelSetMetric (model 3) g
      (paperPotential f) c (paperPotential f).contMDiff hreg) Φ) ψ x
        ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := S2)
          (Diffeomorph.pullbackMetricCross (levelSetMetric (model 3) g (paperPotential f) c
            (paperPotential f).contMDiff hreg) Φ)) =
      ∫ y, normGradSqFun (levelSetMetric (model 3) g (paperPotential f) c
          (paperPotential f).contMDiff hreg)
          (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y
        ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential f) c)
          (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg)) := by
    rw [htr (normGradSqFun_continuous _ ψ.contMDiff)]
    apply integral_congr_ae
    filter_upwards with y
    have hsurj : Function.Surjective
        (mfderiv (𝓡 2) 𝓘(ℝ, MorseModel 2) Φ (Φ.symm y)) := by
      have heq := Diffeomorph.mfderivToContinuousLinearEquiv_coe (Φ := Φ) (x := Φ.symm y)
        (by simp : (∞ : WithTop ℕ∞) ≠ 0)
      rw [← heq]
      exact (Φ.mfderivToContinuousLinearEquiv (by simp : (∞ : WithTop ℕ∞) ≠ 0)
        (Φ.symm y)).surjective
    have hpb := normGradSqFun_comp_of_pullback_inner
      (Diffeomorph.pullbackMetricCross (levelSetMetric (model 3) g (paperPotential f) c
        (paperPotential f).contMDiff hreg) Φ)
      (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg)
      (φ := Φ) (x := Φ.symm y) (Φ.contMDiff.mdifferentiableAt (by simp))
      (fun v w => Diffeomorph.pullbackMetricCross_inner _ Φ (Φ.symm y) v w) hsurj
      (f := fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1)
      (hRS.mdifferentiableAt (by simp))
    rw [Φ.apply_symm_apply] at hpb
    exact hpb
  have hT3 : Measure.real (riemannianVolumeMeasure (I := 𝓡 2) (M := S2)
      (Diffeomorph.pullbackMetricCross (levelSetMetric (model 3) g (paperPotential f) c
        (paperPotential f).contMDiff hreg) Φ)) univ =
      Measure.real (riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
        (M := LevelSetSpace (paperPotential f) c)
        (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg))
        univ := by
    rw [hmap, measureReal_def, measureReal_def,
      Measure.map_apply Φ.symm.continuous.measurable MeasurableSet.univ, preimage_univ]
  rw [hT1, hT2] at hgap
  -- the area of the sphere
  have harea := (near_round_area
    (Diffeomorph.pullbackMetricCross (levelSetMetric (model 3) g (paperPotential f) c
      (paperPotential f).contMDiff hreg) Φ)
    (ρsq := 2 * (c + 1 - paperPotential f p) / C) (ε := 1 / 100)
    (by positivity) (by norm_num) (by norm_num) hclose).1
  rw [hT3] at harea
  -- the variance
  have hA : levelArea g f c = ∫ y : LevelSetSpace (paperPotential f) c,
      Real.sqrt (C - metricScalarAt g y.1)
      ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
        (M := LevelSetSpace (paperPotential f) c)
        (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg)) := by
    unfold levelArea
    rw [hlev (u := fun _ : M => (1 : ℝ)) contMDiff_const]
    simp only [one_mul]
  have hB : levelMass g f c = ∫ y : LevelSetSpace (paperPotential f) c,
      metricScalarAt g y.1 * Real.sqrt (C - metricScalarAt g y.1)
      ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
        (M := LevelSetSpace (paperPotential f) c)
        (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg)) :=
    hlev hR
  have hQ : levelSecond g f c = ∫ y : LevelSetSpace (paperPotential f) c,
      metricScalarAt g y.1 ^ 2 * Real.sqrt (C - metricScalarAt g y.1)
      ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
        (M := LevelSetSpace (paperPotential f) c)
        (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg)) :=
    hlev (hR.pow 2)
  have hApos : 0 < levelArea g f c := steady_levelArea_pos h hc
  have hexp : ∫ y : LevelSetSpace (paperPotential f) c,
      (metricScalarAt g y.1 - t) ^ 2 * Real.sqrt (C - metricScalarAt g y.1)
      ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
        (M := LevelSetSpace (paperPotential f) c)
        (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg)) =
      levelSecond g f c - 2 * t * levelMass g f c + t ^ 2 * levelArea g f c := by
    have e : ∀ y : LevelSetSpace (paperPotential f) c,
        (metricScalarAt g y.1 - t) ^ 2 * Real.sqrt (C - metricScalarAt g y.1) =
          metricScalarAt g y.1 ^ 2 * Real.sqrt (C - metricScalarAt g y.1) -
            2 * t * (metricScalarAt g y.1 * Real.sqrt (C - metricScalarAt g y.1)) +
            t ^ 2 * Real.sqrt (C - metricScalarAt g y.1) := fun y => by ring
    have i1 : Integrable (fun y : LevelSetSpace (paperPotential f) c =>
        metricScalarAt g y.1 ^ 2 * Real.sqrt (C - metricScalarAt g y.1)) _ :=
      hint ((hRc.pow 2).mul hWc)
    have i2 : Integrable (fun y : LevelSetSpace (paperPotential f) c =>
        2 * t * (metricScalarAt g y.1 * Real.sqrt (C - metricScalarAt g y.1))) _ :=
      hint (continuous_const.mul (hRc.mul hWc))
    have i3 : Integrable (fun y : LevelSetSpace (paperPotential f) c =>
        metricScalarAt g y.1 ^ 2 * Real.sqrt (C - metricScalarAt g y.1) -
          2 * t * (metricScalarAt g y.1 * Real.sqrt (C - metricScalarAt g y.1))) _ := i1.sub i2
    have i4 : Integrable (fun y : LevelSetSpace (paperPotential f) c =>
        t ^ 2 * Real.sqrt (C - metricScalarAt g y.1)) _ := hint (continuous_const.mul hWc)
    simp only [e]
    rw [integral_add i3 i4, integral_sub i1 i2, integral_const_mul, integral_const_mul, ← hA,
      ← hB, ← hQ]
  have hVle : levelVariance g f c ≤
      ∫ y : LevelSetSpace (paperPotential f) c,
        (metricScalarAt g y.1 - t) ^ 2 * Real.sqrt (C - metricScalarAt g y.1)
        ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential f) c)
          (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg)) := by
    rw [hexp]
    unfold levelVariance
    have key : 0 ≤ (levelMass g f c - t * levelArea g f c) ^ 2 / levelArea g f c :=
      div_nonneg (sq_nonneg _) hApos.le
    have e : levelSecond g f c - 2 * t * levelMass g f c + t ^ 2 * levelArea g f c -
        (levelSecond g f c - levelMass g f c ^ 2 / levelArea g f c) =
        (levelMass g f c - t * levelArea g f c) ^ 2 / levelArea g f c := by
      field_simp
      ring
    linarith
  have hVsq : ∫ y : LevelSetSpace (paperPotential f) c,
        (metricScalarAt g y.1 - t) ^ 2 * Real.sqrt (C - metricScalarAt g y.1)
        ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential f) c)
          (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg)) ≤
      Real.sqrt C * ∫ y, (metricScalarAt g y.1 - t) ^ 2
        ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential f) c)
          (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg)) := by
    rw [← integral_const_mul]
    refine integral_mono (hint ((hRc.sub continuous_const).pow 2 |>.mul hWc))
      (hint (continuous_const.mul ((hRc.sub continuous_const).pow 2))) (fun y => ?_)
    have hW : Real.sqrt (C - metricScalarAt g y.1) ≤ Real.sqrt C :=
      Real.sqrt_le_sqrt (by linarith [hRpos y])
    calc (metricScalarAt g y.1 - t) ^ 2 * Real.sqrt (C - metricScalarAt g y.1)
        ≤ (metricScalarAt g y.1 - t) ^ 2 * Real.sqrt C :=
          mul_le_mul_of_nonneg_left hW (sq_nonneg _)
      _ = Real.sqrt C * (metricScalarAt g y.1 - t) ^ 2 := by ring
  have hV0 : 0 ≤ levelVariance g f c := by
    rw [steady_levelVariance_eq h hC hcrit hc]
    exact integral_nonneg (fun y => mul_nonneg (sq_nonneg _) (Real.sqrt_nonneg _))
  -- the gradient term
  have hRHS : (Real.sqrt C)⁻¹ * ∫ y, normGradSqFun (levelSetMetric (model 3) g
        (paperPotential f) c (paperPotential f).contMDiff hreg)
        (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y
        ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential f) c)
          (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg)) ≤
      ∫ y : LevelSetSpace (paperPotential f) c,
        (Real.sqrt (C - metricScalarAt g y.1))⁻¹ *
          normGradSqFun (levelSetMetric (model 3) g (paperPotential f) c
            (paperPotential f).contMDiff hreg)
            (fun z : LevelSetSpace (paperPotential f) c => metricScalarAt g z.1) y
        ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential f) c)
          (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg)) := by
    rw [← integral_const_mul]
    have hGc := normGradSqFun_continuous (levelSetMetric (model 3) g (paperPotential f) c
      (paperPotential f).contMDiff hreg) hRS
    have hWpos : ∀ y : LevelSetSpace (paperPotential f) c,
        0 < Real.sqrt (C - metricScalarAt g y.1) :=
      fun y => Real.sqrt_pos.mpr (by linarith [hRhalf y])
    refine integral_mono (hint (continuous_const.mul hGc))
      (hint ((hWc.inv₀ fun y => (hWpos y).ne').mul hGc)) (fun y => ?_)
    have hW : Real.sqrt (C - metricScalarAt g y.1) ≤ Real.sqrt C :=
      Real.sqrt_le_sqrt (by linarith [hRpos y])
    exact mul_le_mul_of_nonneg_right ((inv_le_inv₀ (Real.sqrt_pos.mpr hCpos) (hWpos y)).mpr hW)
      (normGradSqFun_nonneg _ _ y)
  -- the weighted area
  have hAw : Real.sqrt C / 2 * Measure.real (riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
        (M := LevelSetSpace (paperPotential f) c)
        (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg))
        univ ≤ levelArea g f c := by
    rw [hA]
    have hle : ∀ y : LevelSetSpace (paperPotential f) c,
        Real.sqrt C / 2 ≤ Real.sqrt (C - metricScalarAt g y.1) := by
      intro y
      have hsq : (Real.sqrt C / 2) ^ 2 ≤ C - metricScalarAt g y.1 := by
        rw [div_pow, Real.sq_sqrt hCpos.le]
        linarith [hRhalf y]
      calc Real.sqrt C / 2 = Real.sqrt ((Real.sqrt C / 2) ^ 2) :=
            (Real.sqrt_sq (by positivity)).symm
        _ ≤ Real.sqrt (C - metricScalarAt g y.1) := Real.sqrt_le_sqrt hsq
    calc Real.sqrt C / 2 * Measure.real (riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
          (M := LevelSetSpace (paperPotential f) c)
          (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg))
          univ = ∫ _y : LevelSetSpace (paperPotential f) c, Real.sqrt C / 2
          ∂(riemannianVolumeMeasure (I := 𝓘(ℝ, MorseModel 2))
            (M := LevelSetSpace (paperPotential f) c)
            (levelSetMetric (model 3) g (paperPotential f) c
              (paperPotential f).contMDiff hreg)) := by
          rw [integral_const, smul_eq_mul]
          ring
      _ ≤ _ := integral_mono (integrable_const _) (hint hWc) hle
  exact levelGap_algebra hδ₀ hu4 hCpos roundArea_pos hgap (hVle.trans hVsq) hV0 hRHS hAw
    harea

end BryantVerification.Roundness

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature
open BryantVerification.Roundness BryantVerification.UpstreamAdapter
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Model 3) M] [IsManifold (model 3) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace (model 3) p)]
  [IsContMDiffRiemannianBundle (model 3) ∞ (Model 3) (fun p : M => TangentSpace (model 3) p)]
  [IsRiemannianManifold (model 3) M] [SigmaCompactSpace M]

/-- **The goal of the program from nearly round levels**: if every steady noncollapsed soliton
structure on the manifold has nearly round high levels (`NearRoundLevels`) for the constant of
Hamilton's identity at its critical point, then `RotationalSymmetryGoal f kappa` holds. -/
theorem rotationalSymmetryGoal_of_nearRound (f : C^∞⟮model 3, M; ℝ⟯) (kappa : ℝ)
    (hnear : SteadyNoncollapsed3 (smoothMetric (N := 3) (M := M)) f kappa →
      ∀ (C : ℝ) (p : M)
        (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p),
        0 < C →
        (∀ x : M, metricScalarAt (smoothMetric (N := 3) (M := M)) x +
          (smoothMetric (N := 3) (M := M)).inner x
            (gradFun (smoothMetric (N := 3) (M := M)) (paperPotential f) x)
            (gradFun (smoothMetric (N := 3) (M := M)) (paperPotential f) x) = C) →
        NearRoundLevels (smoothMetric (N := 3) (M := M)) f C p hcrit) :
    RotationalSymmetryGoal f kappa :=
  rotationalSymmetryGoal_of_levelGap f kappa fun h C p hcrit hCpos hC =>
    levelGap_of_nearRound h hCpos hC hcrit (hnear h C p hcrit hCpos hC)

end BryantVerification.Symmetry
