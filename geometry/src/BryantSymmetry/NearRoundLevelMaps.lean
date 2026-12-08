import BryantSymmetry.NeckLevelProjection
import BryantSymmetry.LevelGapOfNearRound
import BryantSymmetry.CylindricalAsymptotics
import BryantSymmetry.NeckWholeLevel

/-!
# Stage 2: the high levels are nearly round spheres

* `NearRoundLevelMaps g f C p`: for every `ε > 0`, every high level `{F = c}` is the image of a
  diffeomorphism `Φ` from the unit sphere with `(1 - ε) ρ² g₀ ≤ Φ^* g_Σ ≤ (1 + ε) ρ² g₀` and
  `|ρ² R_{Φ^* g_Σ} / 2 - 1| ≤ ε`, where `ρ² = 2 u / C`, `u = c + 1 - F(p)`;
* **`steady_nearRoundLevelMaps`**: every steady noncollapsed soliton has `NearRoundLevelMaps`
  (unconditionally). A high level lies in a thin slab of an accurate neck (accepted
  `steady_cylindrical_gradient_convergence`, `neck_whole_level_in_slab`); Part 99 gives the
  diffeomorphism from the sphere of the neck with
  `(1 - ε) |V|² ≤ (R(p_n) / 2) |dΦ V|² ≤ (1 + ε) / (1 - e²) |V|²`; `R u → C` uniformly
  (`steady_scalar_mul_potential_uniform_at_critical`) turns `R(p_n) / 2` into `1 / ρ²`, and the
  Gauss bound of Part 96 gives the scalar curvature;
* `ApproxConformalFields` (the hypothesis of Stage 3, a statement about metrics on the unit sphere
  only): for every `ε > 0` there is `δ > 0` such that every metric `γ` on the unit sphere with
  `(1 - δ) ρ² g₀ ≤ γ ≤ (1 + δ) ρ² g₀` and `|ρ² R_γ / 2 - 1| ≤ δ` has three conformal vector fields
  `X_j` with `∫ (div_γ X_j + 2 x_j)² dμ_γ ≤ ε² |S²|_γ`;
* `nearRoundLevels_of_maps`: `NearRoundLevelMaps` and `ApproxConformalFields` give the hypothesis
  `NearRoundLevels` of Part 97;
* **`rotationalSymmetryGoal_of_approxConformalFields`**: the goal of the program from
  `ApproxConformalFields` alone.
-/

noncomputable section
open DifferentialGeometry.Topology.Morse.Polymorphic (levelSetMetric levelSetMetric_inner)
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold Topology ContDiff InnerProductSpace RealInnerProductSpace
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Roundness
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.Topology.Morse DifferentialGeometry.Integral.DivergenceTheorem
open DifferentialGeometry.Integral.Measure
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.LevelGeometry
open BryantVerification.Symmetry BryantVerification.Killing BryantVerification.RoundSphere
open BryantVerification.NeckLevel BryantVerification.LevelTransfer
open BryantVerification.CylinderGradient
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

local notation "g₀" => roundMetric (E := E3) (n := 2)

private local instance : MeasurableSpace S2 := borel S2
private local instance : BorelSpace S2 := ⟨rfl⟩

/-- The real algebra of the metric comparison: from `(1 - ε) R₀ ≤ (r / 2) m`,
`(1 - e²) (r / 2) m ≤ (1 + ε) R₀` and `|r u - C| ≤ C ε₁ / 8`,
`(1 - ε₁) (2 u / C) R₀ ≤ m ≤ (1 + ε₁) (2 u / C) R₀`. -/
theorem level_metric_algebra {ε₁ ε e r u C R₀ m : ℝ} (hε₁ : 0 < ε₁) (hε₁h : ε₁ ≤ 1 / 2)
    (hεs : ε ≤ ε₁ / 16) (he0 : 0 ≤ e) (he : e ≤ ε₁ / 4) (hC : 0 < C)
    (hu : 0 < u) (hru : |r * u - C| ≤ C * ε₁ / 8) (hR₀ : 0 ≤ R₀)
    (h1 : (1 - ε) * R₀ ≤ r / 2 * m) (h2 : (1 - e ^ 2) * (r / 2 * m) ≤ (1 + ε) * R₀) :
    (1 - ε₁) * (2 * u / C) * R₀ ≤ m ∧ m ≤ (1 + ε₁) * (2 * u / C) * R₀ := by
  have hρ : 0 < 2 * u / C := by positivity
  have hab := abs_le.mp hru
  have hk1 : r * u / C ≤ 1 + ε₁ / 8 := by
    rw [div_le_iff₀ hC]; nlinarith [hab.2]
  have hk0 : 1 - ε₁ / 8 ≤ r * u / C := by
    rw [le_div_iff₀ hC]; nlinarith [hab.1]
  have hkpos : 0 < r * u / C := by linarith
  have hr2 : r / 2 = r * u / C / (2 * u / C) := by
    field_simp
  rw [hr2] at h1 h2
  have h1' : (2 * u / C) * ((1 - ε) * R₀) ≤ r * u / C * m := by
    have h := mul_le_mul_of_nonneg_left h1 hρ.le
    rwa [show 2 * u / C * (r * u / C / (2 * u / C) * m) = r * u / C * m by
      field_simp] at h
  have h2' : (1 - e ^ 2) * (r * u / C * m) ≤ (2 * u / C) * ((1 + ε) * R₀) := by
    have h := mul_le_mul_of_nonneg_left h2 hρ.le
    rwa [show 2 * u / C * ((1 - e ^ 2) * (r * u / C / (2 * u / C) * m)) =
      (1 - e ^ 2) * (r * u / C * m) by field_simp] at h
  constructor
  · have hc : (1 - ε₁) * (r * u / C) ≤ 1 - ε := by
      nlinarith [mul_le_mul_of_nonneg_left hk1 (by linarith : (0 : ℝ) ≤ 1 - ε₁), sq_nonneg ε₁]
    have h3 : r * u / C * ((1 - ε₁) * (2 * u / C) * R₀) ≤ r * u / C * m := by
      nlinarith [mul_le_mul_of_nonneg_right hc (mul_nonneg hρ.le hR₀)]
    exact le_of_mul_le_mul_left h3 hkpos
  · have he2 : e ^ 2 ≤ ε₁ / 16 := by
      have h4 : e ^ 2 ≤ (ε₁ / 4) ^ 2 := pow_le_pow_left₀ he0 he 2
      nlinarith
    have hq : (1 - ε₁ / 16) * (1 - ε₁ / 8) ≤ (1 - e ^ 2) * (r * u / C) :=
      mul_le_mul (by linarith) hk0 (by linarith) (by linarith)
    have hc : 1 + ε ≤ (1 + ε₁) * ((1 - e ^ 2) * (r * u / C)) := by
      nlinarith [mul_le_mul_of_nonneg_left hq (by linarith : (0 : ℝ) ≤ 1 + ε₁),
        mul_le_mul_of_nonneg_left hε₁h hε₁.le, pow_pos hε₁ 3]
    have hpos : 0 < (1 - e ^ 2) * (r * u / C) := by nlinarith
    have h3 : (1 - e ^ 2) * (r * u / C) * m ≤
        (1 - e ^ 2) * (r * u / C) * ((1 + ε₁) * (2 * u / C) * R₀) := by
      nlinarith [mul_le_mul_of_nonneg_right hc (mul_nonneg hρ.le hR₀)]
    exact le_of_mul_le_mul_left h3 hpos

/-- The real algebra of the scalar curvature: from `|R_Σ - R| ≤ D u⁻²`, `|R u - C| ≤ C ε₁ / 8`
and `2 D ≤ C ε₁ u`, `|(2 u / C) R_Σ / 2 - 1| ≤ ε₁`. -/
theorem level_scalar_algebra {ε₁ D C u RS R : ℝ} (hε₁ : 0 < ε₁) (hC : 0 < C) (hu : 0 < u)
    (huD : 2 * D ≤ C * ε₁ * u) (hG : |RS - R| ≤ D * u ^ (-2 : ℝ))
    (hR : |R * u - C| ≤ C * ε₁ / 8) : |2 * u / C * RS / 2 - 1| ≤ ε₁ := by
  have e2 : u ^ (-2 : ℝ) = 1 / u ^ 2 := by
    rw [Real.rpow_neg hu.le]
    norm_num
  rw [e2] at hG
  have hC0 : C ≠ 0 := hC.ne'
  have hkey : 2 * u / C * RS / 2 - 1 = (u * (RS - R) + (R * u - C)) / C := by
    field_simp
    ring
  rw [hkey, abs_div, abs_of_pos hC, div_le_iff₀ hC]
  have h1 : |u * (RS - R)| ≤ D / u := by
    rw [abs_mul, abs_of_pos hu]
    calc u * |RS - R| ≤ u * (D * (1 / u ^ 2)) := mul_le_mul_of_nonneg_left hG hu.le
      _ = D / u := by field_simp
  have h2 : D / u ≤ C * ε₁ / 2 := by
    rw [div_le_iff₀ hu]
    linarith
  calc |u * (RS - R) + (R * u - C)| ≤ |u * (RS - R)| + |R * u - C| := abs_add_le _ _
    _ ≤ C * ε₁ / 2 + C * ε₁ / 8 := add_le_add (h1.trans h2) hR
    _ ≤ ε₁ * C := by nlinarith

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]

private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩
private local instance (F : M → ℝ) (a : ℝ) : MeasurableSpace (LevelSetSpace F a) :=
  borel (LevelSetSpace F a)
private local instance (F : M → ℝ) (a : ℝ) : BorelSpace (LevelSetSpace F a) := ⟨rfl⟩

/-- **The output of Stage 2: diffeomorphisms onto the high levels.** For every `ε > 0`, every
high level `{F = c}` is the image of a diffeomorphism `Φ` from the unit sphere with
`(1 - ε) ρ² g₀ ≤ Φ^* g_Σ ≤ (1 + ε) ρ² g₀` and `|ρ² R_{Φ^* g_Σ} / 2 - 1| ≤ ε`, `ρ² = 2 u / C`,
`u = c + 1 - F(p)`. -/
def NearRoundLevelMaps (G : SmoothRiemannianMetric (model 3) M) (φ : C^∞⟮model 3, M; ℝ⟯)
    (C : ℝ) (p : M)
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential φ : M → ℝ) q = 0 → q = p) :
    Prop :=
  ∀ ε : ℝ, 0 < ε → ∃ a₀ : ℝ, ∀ c : ℝ, ∀ hc : paperPotential φ p < c, a₀ ≤ c →
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential φ) c
      (paperPotential φ).contMDiff (level_regular_of_unique_critical hcrit hc)
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential φ) c
      (paperPotential φ).contMDiff (level_regular_of_unique_critical hcrit hc)
    ∃ Φ : S2 ≃ₘ⟮𝓡 2, 𝓘(ℝ, MorseModel 2)⟯ LevelSetSpace (paperPotential φ) c,
      (∀ (x : S2) (v : TangentSpace (𝓡 2) x),
        (1 - ε) * (2 * (c + 1 - paperPotential φ p) / C) * (g₀).inner x v v ≤
            (Diffeomorph.pullbackMetricCross (levelSetMetric (model 3) G (paperPotential φ) c
              (paperPotential φ).contMDiff (level_regular_of_unique_critical hcrit hc)) Φ).inner
              x v v ∧
          (Diffeomorph.pullbackMetricCross (levelSetMetric (model 3) G (paperPotential φ) c
              (paperPotential φ).contMDiff (level_regular_of_unique_critical hcrit hc)) Φ).inner
              x v v ≤
            (1 + ε) * (2 * (c + 1 - paperPotential φ p) / C) * (g₀).inner x v v) ∧
      ∀ x : S2, |2 * (c + 1 - paperPotential φ p) / C *
        metricScalarAt (Diffeomorph.pullbackMetricCross (levelSetMetric (model 3) G
          (paperPotential φ) c (paperPotential φ).contMDiff
          (level_regular_of_unique_critical hcrit hc)) Φ) x / 2 - 1| ≤ ε

/-- **The hypothesis of Stage 3: approximate conformal fields on nearly round spheres.** For
every `ε > 0` there is `δ > 0` such that every metric `γ` on the unit sphere with
`(1 - δ) ρ² g₀ ≤ γ ≤ (1 + δ) ρ² g₀` and `|ρ² R_γ / 2 - 1| ≤ δ` has three conformal vector fields
`X_j` with `∫ (div_γ X_j + 2 x_j)² dμ_γ ≤ ε² |S²|_γ`. A statement about the unit sphere only. -/
def ApproxConformalFields : Prop :=
  ∀ ε : ℝ, 0 < ε → ∃ δ : ℝ, 0 < δ ∧
    ∀ (γ : SmoothRiemannianMetric (𝓡 2) S2) (ρsq : ℝ), 0 < ρsq →
      (∀ (x : S2) (v : TangentSpace (𝓡 2) x),
        (1 - δ) * ρsq * (g₀).inner x v v ≤ γ.inner x v v ∧
          γ.inner x v v ≤ (1 + δ) * ρsq * (g₀).inner x v v) →
      (∀ x : S2, |ρsq * metricScalarAt γ x / 2 - 1| ≤ δ) →
      ∃ X : Fin (2 + 1) → SphereField, ∀ j, IsConformalVectorField γ (X j) ∧
        ∫ x, (divergenceG γ (X j) x + 2 * ⟪e3 j, (x : E3)⟫) ^ 2
            ∂(riemannianVolumeMeasure (I := 𝓡 2) (M := S2) γ) ≤
          ε ^ 2 * Measure.real (riemannianVolumeMeasure (I := 𝓡 2) (M := S2) γ) univ

omit [SigmaCompactSpace M] in
/-- `NearRoundLevelMaps` and `ApproxConformalFields` give `NearRoundLevels`. -/
theorem nearRoundLevels_of_maps {G : SmoothRiemannianMetric (model 3) M}
    {φ : C^∞⟮model 3, M; ℝ⟯} {C : ℝ} {p : M}
    {hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential φ : M → ℝ) q = 0 → q = p}
    (hC : 0 < C) (hmaps : NearRoundLevelMaps G φ C p hcrit) (hconf : ApproxConformalFields) :
    NearRoundLevels G φ C p hcrit := by
  intro ε hε
  obtain ⟨δ, hδ, hX⟩ := hconf ε hε
  obtain ⟨a₀, ha₀⟩ := hmaps (min ε δ) (lt_min hε hδ)
  refine ⟨a₀, fun c hc hca => ?_⟩
  obtain ⟨Φ, hclose, hcurv⟩ := ha₀ c hc hca
  have hρ : 0 < 2 * (c + 1 - paperPotential φ p) / C := by
    have : 0 < c + 1 - paperPotential φ p := by linarith
    positivity
  refine ⟨Φ, fun x v => ?_, hX _ _ hρ (fun x v => ?_) (fun x => ?_)⟩
  · have hg := metric_inner_self_nonneg g₀ x v
    have hA := mul_nonneg hρ.le hg
    have hm := mul_le_mul_of_nonneg_right (min_le_left ε δ) hA
    obtain ⟨h1, h2⟩ := hclose x v
    constructor <;> nlinarith
  · have hg := metric_inner_self_nonneg g₀ x v
    have hA := mul_nonneg hρ.le hg
    have hm := mul_le_mul_of_nonneg_right (min_le_right ε δ) hA
    obtain ⟨h1, h2⟩ := hclose x v
    constructor <;> nlinarith
  · exact (hcurv x).trans (min_le_right _ _)

section Neck
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

omit [T2Space M] [SigmaCompactSpace M] in
/-- The differential of the identity from the model charts to the Euclidean charts. -/
theorem r17ThreeEquiv_symm_mfderiv_apply (x : M) (u : TangentSpace (model 3) x) :
    r17EuclideanEquiv.symm
      (mfderiv (model 3) (𝓡 3) ((r17ThreeEquiv M).symm : M → M) x u) = u := by
  have hc := mfderiv_comp x
    (((r17ThreeEquiv M).contMDiff ((r17ThreeEquiv M).symm x)).mdifferentiableAt (by simp))
    (((r17ThreeEquiv M).symm.contMDiff x).mdifferentiableAt (by simp))
  have hid : ((r17ThreeEquiv M : M → M) ∘ ((r17ThreeEquiv M).symm : M → M)) = id :=
    funext fun y => (r17ThreeEquiv M).apply_symm_apply y
  rw [hid, mfderiv_id, r17ThreeEquiv_mfderiv] at hc
  have h := congrArg (fun L => L u) hc
  exact h.symm

variable {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

/-- **Stage 2: the high levels are nearly round.** Every steady noncollapsed soliton has
`NearRoundLevelMaps`. -/
theorem steady_nearRoundLevelMaps (h : SteadyNoncollapsed3 g f kappa) {C : ℝ} (hCpos : 0 < C)
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p) :
    NearRoundLevelMaps g f C p hcrit := by
  intro ε₀ hε₀
  set ε₁ : ℝ := min ε₀ (1 / 2) with hε₁def
  have hε₁ : 0 < ε₁ := lt_min hε₀ (by norm_num)
  have hε₁h : ε₁ ≤ 1 / 2 := min_le_right _ _
  have hε₁0 : ε₁ ≤ ε₀ := min_le_left _ _
  -- the necks
  obtain ⟨C', _hC'pos, hid', hneck⟩ := steady_cylindrical_gradient_convergence h
  have hCC : C' = C := (hid' p).symm.trans (hC p)
  rw [hCC] at hneck
  set δ : ℝ := (ε₁ / 8) ^ 2 with hδdef
  set L : ℝ := 16 / ε₁ + 4 with hLdef
  have hδpos : 0 < δ := by positivity
  have hLpos : 0 < L := by positivity
  obtain ⟨ε, hε, hε4, hlen, aN, hN⟩ := hneck δ L hδpos hLpos
  have hsδ : Real.sqrt δ = ε₁ / 8 := Real.sqrt_sq (by positivity)
  have hεL : ε * L ≤ 1 := by
    have h := mul_le_mul_of_nonneg_left hlen hε.le
    rwa [mul_inv_cancel₀ hε.ne'] at h
  have hεs : ε ≤ ε₁ / 16 := by
    have h16 : 16 / ε₁ ≤ L := by rw [hLdef]; linarith
    have h := mul_le_mul_of_nonneg_left h16 hε.le
    have h' : ε * (16 / ε₁) ≤ 1 := h.trans hεL
    rw [mul_div_assoc', div_le_iff₀ hε₁] at h'
    linarith
  have he4 : Real.sqrt δ + 2 * ε ≤ ε₁ / 4 := by rw [hsδ]; linarith
  have he0 : 0 ≤ Real.sqrt δ + 2 * ε := add_nonneg (Real.sqrt_nonneg _) (by linarith)
  have he1 : Real.sqrt δ + 2 * ε < 1 := by linarith
  have hδ1 : δ ≤ 1 := by rw [hδdef]; nlinarith
  have hε1 : ε ≤ 1 := by linarith
  have herr : (Real.sqrt δ + 2 * ε) * (Real.pi + L) < L := by
    have hpi := Real.pi_lt_four
    have h16 : 0 < 16 / ε₁ := by positivity
    have hL4 : 4 ≤ L := by rw [hLdef]; linarith
    have hpL : 0 < Real.pi + L := by positivity
    calc (Real.sqrt δ + 2 * ε) * (Real.pi + L) ≤ (1 / 8) * (Real.pi + L) :=
          mul_le_mul_of_nonneg_right (by linarith) hpL.le
      _ < L := by linarith
  -- `R u → C` and the Gauss bound
  obtain ⟨A, hA⟩ := steady_scalar_mul_potential_uniform_at_critical h hCpos hC hcrit
    (ε := C * ε₁ / 8) (by positivity)
  obtain ⟨a₁, D, hD, hgauss⟩ := LevelLift.steady_immersed_level_gauss h hCpos hC hcrit
  -- the levels are spheres
  obtain ⟨p₀, hp₀, _hmin, _huniq, hlevels⟩ := steady_spherical_potential_levels h
  have hp₀p : p₀ = p := hcrit p₀ hp₀
  subst hp₀p
  refine ⟨max (max aN a₁) (max (A + paperPotential f p₀) (2 * D / (C * ε₁) + paperPotential f p₀ + 3)),
    fun c hc hca => ?_⟩
  have hcaN : aN ≤ c := ((le_max_left _ _).trans (le_max_left _ _)).trans hca
  have hca₁ : a₁ ≤ c := ((le_max_right _ _).trans (le_max_left _ _)).trans hca
  have hcA : A + paperPotential f p₀ ≤ c := ((le_max_left _ _).trans (le_max_right _ _)).trans hca
  have hcD : 2 * D / (C * ε₁) + paperPotential f p₀ + 3 ≤ c :=
    ((le_max_right _ _).trans (le_max_right _ _)).trans hca
  set u : ℝ := c + 1 - paperPotential f p₀ with hudef
  have hDC : 0 ≤ 2 * D / (C * ε₁) := by positivity
  have hu4 : 4 ≤ u := by rw [hudef]; linarith
  have hu0 : 0 < u := by linarith
  have huA : A ≤ u := by rw [hudef]; linarith
  have huD : 2 * D ≤ C * ε₁ * u := by
    have h1 : 2 * D / (C * ε₁) ≤ u := by rw [hudef]; linarith
    rw [div_le_iff₀ (by positivity)] at h1
    linarith
  have hRu (x : M) (hx : paperPotential f x = c) :
      |metricScalarAt g x * u - C| ≤ C * ε₁ / 8 := by
    have hs : shiftedPotential f p₀ x = u := by
      rw [shiftedPotential_apply, hx, hudef]; ring
    have := hA x (by rw [hs]; exact huA)
    rwa [hs] at this
  -- the level and its smooth structure
  have hreg := level_regular_of_unique_critical hcrit hc
  obtain ⟨_hcpt, _hregl, ⟨e⟩⟩ := hlevels c hc
  have hconn : IsPreconnected {q | paperPotential f q = c} := by
    have hr : range (fun z => (e z).val) = {q | paperPotential f q = c} := by
      ext q
      constructor
      · rintro ⟨z, rfl⟩
        exact (e z).property
      · intro hq
        obtain ⟨z, hz⟩ := e.surjective ⟨q, hq⟩
        exact ⟨z, congrArg Subtype.val hz⟩
    rw [← hr]
    exact isPreconnected_range (continuous_subtype_val.comp e.continuous)
  set pn : M := (e (Classical.arbitrary S2)).val with hpndef
  have hpn : paperPotential f pn = c := (e (Classical.arbitrary S2)).property
  have hconn' : IsPreconnected {q | paperPotential f q = paperPotential f pn} := by
    rw [hpn]
    exact hconn
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) c (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) c (paperPotential f).contMDiff hreg
  -- the neck at a point of the level
  obtain ⟨mark, V, σ, hσ, hZ⟩ := hN pn (by rw [hpn]; exact hcaN)
  have hslab := neck_whole_level_in_slab V (threePaperPotential f)
    (threePaperPotential f).contMDiff C hconn' hLpos hlen hδ1 hσ herr (fun x hx => (hZ x hx).le)
  -- the inclusion of the level, seen in the Euclidean charts
  have hincl : ContMDiff 𝓘(ℝ, MorseModel 2) (model 3) ∞
      (fun y : LevelSetSpace (paperPotential f) c => y.1) :=
    contMDiff_levelSetInclusion (model 3) (paperPotential f) c (paperPotential f).contMDiff hreg
  have hι : ContMDiff 𝓘(ℝ, MorseModel 2) (𝓡 3) ∞
      (fun y : LevelSetSpace (paperPotential f) c => y.1) :=
    (r17ThreeEquiv M).symm.contMDiff.comp hincl
  have hιd (q : LevelSetSpace (paperPotential f) c) (w : TangentSpace 𝓘(ℝ, MorseModel 2) q) :
      mfderiv 𝓘(ℝ, MorseModel 2) (𝓡 3) (fun y : LevelSetSpace (paperPotential f) c => y.1) q w =
        mfderiv (model 3) (𝓡 3) ((r17ThreeEquiv M).symm : M → M) q.1
          (mfderiv 𝓘(ℝ, MorseModel 2) (model 3)
            (fun y : LevelSetSpace (paperPotential f) c => y.1) q w) := by
    have hc := mfderiv_comp q
      (((r17ThreeEquiv M).symm.contMDiff q.1).mdifferentiableAt (by simp))
      ((hincl q).mdifferentiableAt (by simp))
    have h := congrArg (fun L => L w) hc
    exact h
  have hιinner (q : LevelSetSpace (paperPotential f) c)
      (w : TangentSpace 𝓘(ℝ, MorseModel 2) q) :
      (r17ThreeMetric g).inner q.1
          (mfderiv 𝓘(ℝ, MorseModel 2) (𝓡 3) (fun y : LevelSetSpace (paperPotential f) c => y.1)
            q w)
          (mfderiv 𝓘(ℝ, MorseModel 2) (𝓡 3) (fun y : LevelSetSpace (paperPotential f) c => y.1)
            q w) =
        (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg).inner
          q w w := by
    rw [hιd, r17ThreeMetric_inner, r17ThreeEquiv_symm_mfderiv_apply]
    rfl
  have himm (q : LevelSetSpace (paperPotential f) c) :
      Function.Injective
        (mfderiv 𝓘(ℝ, MorseModel 2) (𝓡 3) (fun y : LevelSetSpace (paperPotential f) c => y.1)
          q) := by
    refine (injective_iff_map_eq_zero _).mpr fun w hw => ?_
    by_contra hne
    have hpos := (levelSetMetric (model 3) g (paperPotential f) c
      (paperPotential f).contMDiff hreg).pos q w hne
    rw [← hιinner, hw] at hpos
    simp at hpos
  -- the diffeomorphism of Part 99
  obtain ⟨Φ, hΦ⟩ := neck_level_diffeomorph V hε1 (threePaperPotential f)
    (threePaperPotential f).contMDiff hCpos hδ1 hσ he1 (fun x hx => (hZ x hx).le) hLpos hlen herr
    (Y := LevelSetSpace (paperPotential f) c) (IY := 𝓘(ℝ, MorseModel 2))
    (by simp [MorseModel]) (fun y : LevelSetSpace (paperPotential f) c => y.1) hι
    Subtype.val_injective himm (fun q => q.2.trans hpn.symm)
    (fun z hz => ⟨⟨z, hz.trans hpn⟩, rfl⟩) hslab
  have hscale : ((spatialNeckScale (r17ThreeMetric g) pn) ^ 2)⁻¹ = metricScalarAt g pn / 2 := by
    rw [spatialNeckScale_inv_sq _ _ V.scalar_pos, r17ThreeMetric_scalar]
  have hRpn : 0 < metricScalarAt g pn := by
    have := V.scalar_pos
    rwa [r17ThreeMetric_scalar] at this
  refine ⟨Φ, fun x v => ?_, fun x => ?_⟩
  · -- the metric
    obtain ⟨hb1, hb2⟩ := hΦ x v
    rw [hιinner, hscale, ← Diffeomorph.pullbackMetricCross_inner] at hb1 hb2
    have hround : (roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)).inner x v v =
        (g₀).inner x v v := rfl
    rw [hround] at hb1 hb2
    obtain ⟨k1, k2⟩ := level_metric_algebra hε₁ hε₁h hεs he0 he4 hCpos hu0
      (hRu pn hpn) (metric_inner_self_nonneg g₀ x v) hb1 hb2
    have hg := mul_nonneg (by positivity : (0 : ℝ) ≤ 2 * u / C) (metric_inner_self_nonneg g₀ x v)
    have hm1 := mul_le_mul_of_nonneg_right hε₁0 hg
    constructor <;> nlinarith
  · -- the scalar curvature
    rw [CheegerGromovCompactness.metricScalar_cross]
    have hlg := hgauss c hca₁ (LevelSetSpace (paperPotential f) c)
      (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg)
      (fun y : LevelSetSpace (paperPotential f) c => y.1) hincl
      (fun y u v => (levelSetMetric_inner (model 3) g (paperPotential f) c
        (paperPotential f).contMDiff hreg y u v).symm) (fun z => z.2) (Φ x)
    exact (level_scalar_algebra hε₁ hCpos hu0 huD hlg.1 (hRu (Φ x).1 (Φ x).2)).trans hε₁0

end Neck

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

/-- **The goal of the program from `ApproxConformalFields` alone**: on every three-manifold,
`RotationalSymmetryGoal f kappa` (Part 97 with Stage 2). -/
theorem rotationalSymmetryGoal_of_approxConformalFields (hconf : ApproxConformalFields)
    (f : C^∞⟮model 3, M; ℝ⟯) (kappa : ℝ) : RotationalSymmetryGoal f kappa :=
  rotationalSymmetryGoal_of_nearRound f kappa fun h _C _p hcrit hCpos hC =>
    nearRoundLevels_of_maps hCpos (steady_nearRoundLevelMaps h hCpos hC hcrit) hconf

end BryantVerification.Symmetry
