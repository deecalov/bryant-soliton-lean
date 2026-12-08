import BryantSymmetry.SolitonAreaGrowth
import BryantSymmetry.RicciRoundnessEstimate
import BryantSymmetry.RicciNablaRoundness
import BryantSymmetry.LevelScalarTransfer
import BryantKappa.Static
import DifferentialGeometry.Geometry.Metric.SmoothLipschitz
import DifferentialGeometry.Geometry.Flow.RicciFlow.Perelman.KappaSolutions.CrossModelCurvatureTransport

/-!
Bounds on the metric balls of the soliton.

* A bound `|dφ| ≤ B` on a metric ball gives `|φ(y) - φ(x)| ≤ B ρ` on the ball (library
  `abs_sub_le_mul_of_mfderiv_bound_on_ball`).
* `|dF| ≤ √C` (because `|∇F|² = C - R`), so `|F(y) - F(x)| ≤ √C ρ` on a ball of radius `ρ`.
* `|dR| ≤ K R √R` (the identity `dR = -2 Ric(∇F, ·)` of the steady soliton and the bound of
  `Ric(∇F, ·)` of Part 40). On a ball around a point with a large shifted potential `u` and
  with `√C ρ ≤ u / 2`, the potential stays above `u / 2`, so `R ≤ 3 C / u` there (Part 50) and
  `|R(y) - R(x)| ≤ K ρ / (u √u)`.
* `|Rm|² ≤ (C₀ R)²` (Part 40), so the curvature condition of the kappa noncollapsing holds on
  such a ball when `ρ² ≤ u / (3 C C₀)`, and the ball has volume at least `κ ρ³`.
-/

noncomputable section
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold Topology ContDiff ENNReal
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Roundness
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Tensor0SBundle
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
open BryantVerification.Kappa
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

section General
variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
  {M : Type*} [TopologicalSpace M] [ChartedSpace H M] [IsManifold I ∞ M]

/-- A bound of the differential on a metric ball gives a Lipschitz bound on the ball. -/
theorem abs_sub_le_of_ball_bound (g : SmoothRiemannianMetric I M) {φ : M → ℝ}
    (hφ : ContMDiff I 𝓘(ℝ) ∞ φ) (x : M) {ρ B : ℝ} (hB : 0 ≤ B)
    (hbound : ∀ z, riemannianEDistOf g x z < ENNReal.ofReal ρ → ∀ v : TangentSpace I z,
      |(show ℝ from mfderiv I 𝓘(ℝ) φ z v)| ≤ B * Real.sqrt (g.inner z v v))
    {y : M} (hy : riemannianEDistOf g x y < ENNReal.ofReal ρ) :
    |φ y - φ x| ≤ B * ρ := by
  have hne : riemannianEDistOf g x y ≠ ⊤ := ne_top_of_lt hy
  have hr0 : 0 ≤ (riemannianEDistOf g x y).toReal := ENNReal.toReal_nonneg
  have hrρ : (riemannianEDistOf g x y).toReal < ρ := ENNReal.toReal_lt_of_lt_ofReal hy
  have hyr : riemannianEDistOf g x y ≤ ENNReal.ofReal (riemannianEDistOf g x y).toReal := by
    rw [ENNReal.ofReal_toReal hne]
  have h1 := abs_sub_le_mul_of_mfderiv_bound_on_ball g (hφ.of_le (by decide)) x hB hbound hr0
    hrρ hyr
  exact h1.trans (mul_le_mul_of_nonneg_left hrρ.le hB)

end General

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

/-- `|dR(v)| ≤ K R √R |v|`. -/
theorem steady_scalar_mfderiv_bound (h : SteadyNoncollapsed3 g f kappa) :
    ∃ K : ℝ, 0 < K ∧ ∀ (x : M) (v : TangentSpace (model 3) x),
      |(show ℝ from mfderiv (model 3) 𝓘(ℝ) (fun y : M => metricScalarAt g y) x v)| ≤
        K * (metricScalarAt g x * Real.sqrt (metricScalarAt g x)) *
          Real.sqrt (g.inner x v v) := by
  obtain ⟨K, hK, hb⟩ := steady_ricci_gradient_scalar_bound h
  refine ⟨2 * K, by positivity, fun x v => ?_⟩
  have hd := gradientRicciSoliton_differential_scalar h.steady x v
  rw [differential1FormFun_apply_eq_mvfderiv] at hd
  have hf : gradFun g f x = -gradFun g (paperPotential f) x := by
    rw [paperPotential_gradient, neg_neg]
  rw [hf] at hd
  simp only [map_neg, neg_apply] at hd
  have hval : (show ℝ from mfderiv (model 3) 𝓘(ℝ) (fun y : M => metricScalarAt g y) x v) =
      -(2 * ricciTensor g x (gradFun g (paperPotential f) x) v) := by
    refine Eq.trans ?_ (hd.trans (by ring))
    rfl
  rw [hval, abs_neg, abs_mul, abs_two]
  have hbx := hb x v
  calc 2 * |ricciTensor g x (gradFun g (paperPotential f) x) v|
      ≤ 2 * (K * (metricScalarAt g x * Real.sqrt (metricScalarAt g x)) *
          Real.sqrt (g.inner x v v)) := by linarith
    _ = 2 * K * (metricScalarAt g x * Real.sqrt (metricScalarAt g x)) *
          Real.sqrt (g.inner x v v) := by ring

/-- `|dF(v)| ≤ √C |v|`. -/
theorem steady_potential_mfderiv_bound (h : SteadyNoncollapsed3 g f kappa) {C : ℝ}
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    (x : M) (v : TangentSpace (model 3) x) :
    |(show ℝ from mfderiv (model 3) 𝓘(ℝ) (paperPotential f) x v)| ≤
      Real.sqrt C * Real.sqrt (g.inner x v v) := by
  have he : (show ℝ from mfderiv (model 3) 𝓘(ℝ) (paperPotential f) x v) =
      g.inner x (gradFun g (paperPotential f) x) v :=
    (inner_gradFun g (paperPotential f) x v).symm
  rw [he]
  refine (abs_metric_inner_le g x _ _).trans
    (mul_le_mul_of_nonneg_right ?_ (Real.sqrt_nonneg _))
  apply Real.sqrt_le_sqrt
  have h1 := hC x
  have h2 := steady_scalar_positive h x
  linarith

/-- On a metric ball of radius `ρ`, `|F(y) - F(x)| ≤ √C ρ`. -/
theorem steady_potential_ball (h : SteadyNoncollapsed3 g f kappa) {C : ℝ}
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    (x y : M) {ρ : ℝ} (hy : riemannianEDistOf g x y < ENNReal.ofReal ρ) :
    |paperPotential f y - paperPotential f x| ≤ Real.sqrt C * ρ :=
  abs_sub_le_of_ball_bound g (paperPotential f).contMDiff x (Real.sqrt_nonneg C)
    (fun z _ v => steady_potential_mfderiv_bound h hC z v) hy

/-- On a metric ball around a point with a large shifted potential `u`, with `√C ρ ≤ u / 2`:
`R ≤ 3 C / u` and `|R(y) - R(x)| ≤ K ρ / (u √u)`. -/
theorem steady_scalar_ball (h : SteadyNoncollapsed3 g f kappa) {C : ℝ} (hCpos : 0 < C)
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p) :
    ∃ A K : ℝ, 0 < A ∧ 0 < K ∧ ∀ (x y : M) (ρ : ℝ), A ≤ shiftedPotential f p x →
      Real.sqrt C * ρ ≤ shiftedPotential f p x / 2 →
      riemannianEDistOf g x y < ENNReal.ofReal ρ →
      metricScalarAt g y ≤ 3 * C / shiftedPotential f p x ∧
      |metricScalarAt g y - metricScalarAt g x| ≤
        K * ρ / (shiftedPotential f p x * Real.sqrt (shiftedPotential f p x)) := by
  obtain ⟨K₀, hK₀, hdR⟩ := steady_scalar_mfderiv_bound h
  obtain ⟨A₁, hA₁⟩ := steady_scalar_mul_potential_uniform_at_critical h hCpos hC hcrit
    (ε := C / 2) (by positivity)
  refine ⟨max (2 * A₁) 2, K₀ * (3 * C * Real.sqrt (3 * C)), by positivity, by positivity,
    fun x y ρ hx hρ hy => ?_⟩
  have hx2 : 2 ≤ shiftedPotential f p x := (le_max_right _ _).trans hx
  have hxA : 2 * A₁ ≤ shiftedPotential f p x := (le_max_left _ _).trans hx
  have hu0 : 0 < shiftedPotential f p x := by linarith
  -- the bound of `R` on the ball
  have hR (z : M) (hz : riemannianEDistOf g x z < ENNReal.ofReal ρ) :
      metricScalarAt g z ≤ 3 * C / shiftedPotential f p x := by
    have hF := steady_potential_ball h hC x z hz
    have hu : shiftedPotential f p x / 2 ≤ shiftedPotential f p z := by
      rw [shiftedPotential_apply, shiftedPotential_apply]
      rw [shiftedPotential_apply] at hρ
      have := (abs_le.mp hF).1
      linarith
    have hb := hA₁ z (by linarith)
    have hb' := (abs_le.mp hb).2
    have hR0 := (steady_scalar_positive h z).le
    rw [le_div_iff₀ hu0]
    have : metricScalarAt g z * shiftedPotential f p x ≤
        metricScalarAt g z * (2 * shiftedPotential f p z) :=
      mul_le_mul_of_nonneg_left (by linarith) hR0
    nlinarith
  refine ⟨hR y hy, ?_⟩
  -- the Lipschitz bound of `R` on the ball
  have hsq : Real.sqrt (3 * C / shiftedPotential f p x) =
      Real.sqrt (3 * C) / Real.sqrt (shiftedPotential f p x) :=
    Real.sqrt_div (by positivity) _
  have hs0 := Real.sqrt_pos.mpr hu0
  have hB0 : 0 ≤ K₀ * (3 * C * Real.sqrt (3 * C)) /
      (shiftedPotential f p x * Real.sqrt (shiftedPotential f p x)) := by positivity
  have hbound : ∀ z, riemannianEDistOf g x z < ENNReal.ofReal ρ → ∀ v : TangentSpace (model 3) z,
      |(show ℝ from mfderiv (model 3) 𝓘(ℝ) (fun y : M => metricScalarAt g y) z v)| ≤
        K₀ * (3 * C * Real.sqrt (3 * C)) /
          (shiftedPotential f p x * Real.sqrt (shiftedPotential f p x)) *
          Real.sqrt (g.inner z v v) := by
    intro z hz v
    have hRz := hR z hz
    have hR0 := (steady_scalar_positive h z).le
    have hmono : metricScalarAt g z * Real.sqrt (metricScalarAt g z) ≤
        3 * C / shiftedPotential f p x * Real.sqrt (3 * C / shiftedPotential f p x) :=
      mul_le_mul hRz (Real.sqrt_le_sqrt hRz) (Real.sqrt_nonneg _) (by positivity)
    have heq : 3 * C / shiftedPotential f p x * Real.sqrt (3 * C / shiftedPotential f p x) =
        3 * C * Real.sqrt (3 * C) /
          (shiftedPotential f p x * Real.sqrt (shiftedPotential f p x)) := by
      rw [hsq]
      field_simp
    refine (hdR z v).trans ?_
    apply mul_le_mul_of_nonneg_right _ (Real.sqrt_nonneg _)
    calc K₀ * (metricScalarAt g z * Real.sqrt (metricScalarAt g z))
        ≤ K₀ * (3 * C / shiftedPotential f p x * Real.sqrt (3 * C / shiftedPotential f p x)) :=
          mul_le_mul_of_nonneg_left hmono hK₀.le
      _ = K₀ * (3 * C * Real.sqrt (3 * C)) /
          (shiftedPotential f p x * Real.sqrt (shiftedPotential f p x)) := by
          rw [heq]
          ring
  have h1 := abs_sub_le_of_ball_bound g (metricScalar_smooth g) x hB0 hbound hy
  calc |metricScalarAt g y - metricScalarAt g x|
      ≤ K₀ * (3 * C * Real.sqrt (3 * C)) /
          (shiftedPotential f p x * Real.sqrt (shiftedPotential f p x)) * ρ := h1
    _ = K₀ * (3 * C * Real.sqrt (3 * C)) * ρ /
          (shiftedPotential f p x * Real.sqrt (shiftedPotential f p x)) := by ring

section Euclidean
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

/-- `|Rm|² ≤ (C₀ R)²`. -/
theorem steady_rm_normSq_le (h : SteadyNoncollapsed3 g f kappa) :
    ∃ C₀ : ℝ, 0 < C₀ ∧ ∀ y : M,
      normSq0S g y 4 (metricRm04At g y) ≤ (C₀ * metricScalarAt g y) ^ 2 := by
  obtain ⟨C₀, hC₀, hn⟩ := steady_three_rm04_normSq_bound h
  refine ⟨C₀, hC₀, fun y => ?_⟩
  have h1 := hn y
  have heq := metricRmNormSq_pullbackCross g (r17ThreeEquiv M) y
  have h0 : 0 ≤ normSq0S g y 4 (metricRm04At g y) := normSq0S_nonneg ..
  have h2 : Real.sqrt (normSq0S g y 4 (metricRm04At g y)) ≤ C₀ * metricScalarAt g y := by
    have h3 : normSq0S (r17ThreeMetric g) y 4 (metricRm04 (r17ThreeMetric g) y) =
        normSq0S g y 4 (metricRm04At g y) := heq
    rw [← h3]
    exact h1
  calc normSq0S g y 4 (metricRm04At g y)
      = Real.sqrt (normSq0S g y 4 (metricRm04At g y)) ^ 2 := (Real.sq_sqrt h0).symm
    _ ≤ (C₀ * metricScalarAt g y) ^ 2 := pow_le_pow_left₀ (Real.sqrt_nonneg _) h2 2

end Euclidean

/-- A metric ball around a point with a large shifted potential `u`, of radius `ρ` with
`√C ρ ≤ u / 2` and `ρ² ≤ c₀ u`, has volume at least `κ ρ³`. -/
theorem steady_ball_volume (h : SteadyNoncollapsed3 g f kappa) {C : ℝ} (hCpos : 0 < C)
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p) :
    ∃ A c₀ : ℝ, 0 < A ∧ 0 < c₀ ∧ ∀ (x : M) (ρ : ℝ), A ≤ shiftedPotential f p x → 0 < ρ →
      Real.sqrt C * ρ ≤ shiftedPotential f p x / 2 → ρ ^ 2 ≤ c₀ * shiftedPotential f p x →
      ENNReal.ofReal kappa * ENNReal.ofReal ρ ^ 3 ≤
        Integral.Measure.riemannianVolumeMeasure (model 3) M g (metricBall g x ρ) := by
  obtain ⟨A, K, hA, hK, hball⟩ := steady_scalar_ball h hCpos hC hcrit
  obtain ⟨C₀, hC₀, hrm⟩ := steady_rm_normSq_le h
  refine ⟨A, 1 / (3 * C * C₀), hA, by positivity, fun x ρ hx hρ hρu hρ2 => ?_⟩
  have hfin : Module.finrank ℝ (Model 3) = 3 := by simp [Model]
  have hu0 : 0 < shiftedPotential f p x := lt_of_lt_of_le hA hx
  have hnc := h.noncollapsed x ρ hρ (fun y hy => by
    have hy' : riemannianEDistOf g x y < ENNReal.ofReal ρ := hy
    have hRy := (hball x y ρ hx hρu hy').1
    have hR0 := (steady_scalar_positive h y).le
    have hn := hrm y
    have hCR : C₀ * metricScalarAt g y ≤ 3 * C * C₀ / shiftedPotential f p x := by
      have := mul_le_mul_of_nonneg_left hRy hC₀.le
      calc C₀ * metricScalarAt g y ≤ C₀ * (3 * C / shiftedPotential f p x) := this
        _ = 3 * C * C₀ / shiftedPotential f p x := by ring
    have hsq : (C₀ * metricScalarAt g y) ^ 2 ≤ (3 * C * C₀ / shiftedPotential f p x) ^ 2 :=
      pow_le_pow_left₀ (by positivity) hCR 2
    have hρ' : ρ ^ 2 * (3 * C * C₀ / shiftedPotential f p x) ≤ 1 := by
      have e : ρ ^ 2 * (3 * C * C₀ / shiftedPotential f p x) =
          ρ ^ 2 / (1 / (3 * C * C₀) * shiftedPotential f p x) := by
        field_simp
      rw [e, div_le_one (by positivity)]
      exact hρ2
    have hρ0 : 0 ≤ ρ ^ 2 * (3 * C * C₀ / shiftedPotential f p x) := by positivity
    calc ρ ^ 4 * normSq0S g y 4 (metricRm04At g y)
        ≤ ρ ^ 4 * (3 * C * C₀ / shiftedPotential f p x) ^ 2 :=
          mul_le_mul_of_nonneg_left (hn.trans hsq) (by positivity)
      _ = (ρ ^ 2 * (3 * C * C₀ / shiftedPotential f p x)) ^ 2 := by ring
      _ ≤ 1 := by nlinarith)
  rwa [hfin] at hnc

end BryantVerification.Roundness
