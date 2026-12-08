import BryantSymmetry.NeckLevelHessian
import BryantSymmetry.NearRoundConformalCorrection
import BryantSymmetry.NeckGradientEstimate
import BryantSymmetry.RicciDeterminant
import DifferentialGeometry.Geometry.Operator.Pullback

/-!
# The high levels of the soliton have nearly round Hessians, and the goal from solvability

* `neck_potential_hessian_le`: in a neck with `ε ≤ 1/10000`, if `|Hess^g F (u, u)| ≤ (R / 2) |u|²`
  and `R(p) ≤ C`, the normalised potential satisfies `|Hess^ĝ P (v, v)| ≤ 2 ĝ(v, v)` on the core
  (`Hess^ĝ P = a W^* Hess^g F` with `a = √(R(p) / (2C)) ≤ 1`, accepted `neck_metric_eq`, library
  `hessFun_localPull`, and `R ≤ 2 R(p)` on the core, accepted `neck_scalar_upper`);
* `steady_three_potential_hessian`: on a steady soliton, `Hess F = Ric` and `0 ≤ Ric ≤ (R / 2) g`
  give `|Hess F (u, u)| ≤ (R / 2) |u|²` in the Euclidean charts of the necks;
* `neck_level_diffeomorph_hessian`: the diffeomorphism `Φ` of Part 105 from the sphere of a neck
  onto a level satisfies the metric bounds of Part 99 and the Hessian bound of Part 106 for the
  pulled back level metric `γ = Φ^* g_Σ`;
* `NearRoundLevelMapsH` (`NearRoundLevelMaps` of Part 100 with the Hessian clause
  `|ρ² Hess^γ x_j (v, v) + x_j γ(v, v)| ≤ ε γ(v, v)`); **`steady_nearRoundLevelMapsH`**: every
  steady noncollapsed soliton has it;
* `nearRoundLevels_of_mapsH`: with `ApproxConformalFieldsH` (Part 104) it gives `NearRoundLevels`
  (Part 97);
* **`rotationalSymmetryGoal_of_conformalKillingSolvable`**: the goal of the program from the
  solvability of `S_γ(div T) = S_γ Y` alone.
-/

noncomputable section
open DifferentialGeometry.Topology.Morse.Polymorphic (levelSetMetric levelSetMetric_inner)
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold Topology ContDiff InnerProductSpace RealInnerProductSpace
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.NeckLevel
open DifferentialGeometry DifferentialGeometry.Geometry
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.Geometry.Riemannian
open DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.CylinderGradient BryantVerification.LevelTransfer
open BryantVerification.RoundSphere
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

local notation "g₃" => roundMetric (E := EuclideanSpace ℝ (Fin 3)) (n := 2)
local notation "x[" w "]" => innerCoordFun (E := E3) (n := 2) w

private local instance neckBufferSigma (ε : ℝ) : SigmaCompactSpace (spatialNeckBuffer ε) :=
  isSigmaCompact_iff_sigmaCompactSpace.mp
    (Geometry.isSigmaCompact_of_isOpen SpatialNeckCylinderModel (spatialNeckBuffer ε).isOpen)

variable {E H N : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [FiniteDimensional ℝ E] [CompleteSpace E] [TopologicalSpace H]
  {I : ModelWithCorners ℝ E H} [I.Boundaryless]
  [TopologicalSpace N] [ChartedSpace H N] [IsManifold I ∞ N]
  [T2Space N] [SigmaCompactSpace N]
  {g : SmoothRiemannianMetric I N} {mark : SpatialNeckSphere} {p : N} {ε : ℝ}

/-- **The Hessian of the normalised potential in a neck**: `|Hess^ĝ P (v, v)| ≤ 2 ĝ(v, v)` on the
core, if `|Hess^g F (u, u)| ≤ (R / 2) g(u, u)` and `R(p) ≤ C`. -/
theorem neck_potential_hessian_le (W : SpatialNeckWitness g mark p ε) (hε : ε ≤ 1 / 10000)
    (F : C^∞⟮I, N; ℝ⟯) {C : ℝ} (hC : 0 < C) (hRC : metricScalarAt g p ≤ C)
    (hHess : ∀ (z : N) (u : TangentSpace I z),
      |hessFun g F z u u| ≤ metricScalarAt g z / 2 * g.inner z u u)
    (x : spatialNeckBuffer ε) (hx : x ∈ spatialNeckClosedCore ε)
    (v : TangentSpace SpatialNeckCylinderModel x) :
    |hessFun W.normalizedMetric (neckNormalizedPotential W F F.contMDiff C) x v v| ≤
      2 * W.normalizedMetric.inner x v v := by
  have hR := W.scalar_pos
  have hl : 0 < metricScalarAt g p / 2 := by positivity
  set a : ℝ := (metricScalarAt g p / 2) / Real.sqrt (C * (metricScalarAt g p / 2)) with hadef
  have hsq : 0 < Real.sqrt (C * (metricScalarAt g p / 2)) := Real.sqrt_pos.mpr (by positivity)
  have ha0 : 0 ≤ a := div_nonneg hl.le hsq.le
  have ha1 : a ≤ 1 := by
    rw [hadef, div_le_one hsq]
    calc metricScalarAt g p / 2 = Real.sqrt ((metricScalarAt g p / 2) ^ 2) :=
          (Real.sqrt_sq hl.le).symm
      _ ≤ Real.sqrt (C * (metricScalarAt g p / 2)) := Real.sqrt_le_sqrt (by nlinarith)
  -- the pulled back potential as a smooth function
  let Fb : C^∞⟮SpatialNeckCylinderModel, spatialNeckBuffer ε; ℝ⟯ :=
    ⟨fun y => F (W.embedding y), F.contMDiff.comp W.smooth_embedding.contMDiff⟩
  have hfun : (⇑(neckNormalizedPotential W F F.contMDiff C) : spatialNeckBuffer ε → ℝ) =
      a • (fun y => Fb y + -F p) := by
    funext y
    change a * (F (W.embedding y) - F p) = a * (F (W.embedding y) + -F p)
    ring
  have h1 : hessFun W.normalizedMetric (neckNormalizedPotential W F F.contMDiff C) x v v =
      a * hessFun W.normalizedMetric (fun y => Fb y + -F p) x v v := by
    rw [hfun, hessFun_smul]
    rfl
  have h2 : hessFun W.normalizedMetric (fun y => Fb y + -F p) x v v =
      hessFun W.normalizedMetric Fb x v v := hessFun_add_const _ Fb (-F p) x v v
  have h3 : hessFun W.normalizedMetric Fb x v v =
      hessFun g F (W.embedding x) (mfderiv SpatialNeckCylinderModel I W.embedding x v)
        (mfderiv SpatialNeckCylinderModel I W.embedding x v) := by
    rw [neck_metric_eq W]
    have h := hessFun_localPull (scaleMetric (metricScalarAt g p / 2) hl g) W.embedding
      (neck_localDiffeomorph W) F x v v
    rw [hessFun_scaleMetric] at h
    exact h
  have hinner : W.normalizedMetric.inner x v v = metricScalarAt g p / 2 *
      g.inner (W.embedding x) (mfderiv SpatialNeckCylinderModel I W.embedding x v)
        (mfderiv SpatialNeckCylinderModel I W.embedding x v) := by
    rw [W.normalized_inner, spatialNeckScale_inv_sq g p hR]
  have hup := neck_scalar_upper W hε x hx
  have hH := hHess (W.embedding x) (mfderiv SpatialNeckCylinderModel I W.embedding x v)
  have hg0 := metric_inner_self_nonneg g (W.embedding x)
    (mfderiv SpatialNeckCylinderModel I W.embedding x v)
  rw [h1, h2, h3, abs_mul, abs_of_nonneg ha0, hinner]
  have hb : metricScalarAt g (W.embedding x) / 2 *
      g.inner (W.embedding x) (mfderiv SpatialNeckCylinderModel I W.embedding x v)
        (mfderiv SpatialNeckCylinderModel I W.embedding x v) ≤
      2 * (metricScalarAt g p / 2 *
        g.inner (W.embedding x) (mfderiv SpatialNeckCylinderModel I W.embedding x v)
          (mfderiv SpatialNeckCylinderModel I W.embedding x v)) := by
    nlinarith
  calc a * |hessFun g F (W.embedding x) (mfderiv SpatialNeckCylinderModel I W.embedding x v)
          (mfderiv SpatialNeckCylinderModel I W.embedding x v)|
      ≤ 1 * |hessFun g F (W.embedding x) (mfderiv SpatialNeckCylinderModel I W.embedding x v)
          (mfderiv SpatialNeckCylinderModel I W.embedding x v)| :=
        mul_le_mul_of_nonneg_right ha1 (abs_nonneg _)
    _ ≤ _ := by linarith

/-- **A level in a neck: the diffeomorphism with the metric and the Hessian bounds.** -/
theorem neck_level_diffeomorph_hessian (W : SpatialNeckWitness g mark p ε) (hε : ε ≤ 1 / 10000)
    (F : N → ℝ) (hF : ContMDiff I 𝓘(ℝ, ℝ) ∞ F) {C : ℝ} (hC : 0 < C)
    {δ σ L K : ℝ} (hδ0 : 0 ≤ δ) (hσ : σ = 1 ∨ σ = -1) (he : Real.sqrt δ + 2 * ε ≤ 1 / 2)
    (hZ : ∀ x ∈ spatialNeckClosedCore ε,
      (unitCylinderMetric.restrictOpen (spatialNeckBuffer ε)).inner x
        (neckPotentialGradient W F C x - σ • restrictedCylinderAxis (spatialNeckBuffer ε) x)
        (neckPotentialGradient W F C x - σ • restrictedCylinderAxis (spatialNeckBuffer ε) x) ≤ δ)
    (hL : 0 < L) (hLe : L ≤ ε⁻¹) (herr : (Real.sqrt δ + 2 * ε) * (Real.pi + L) < L)
    (hK0 : 0 ≤ K)
    (hK : ∀ x ∈ spatialNeckClosedCore ε, ∀ v : TangentSpace SpatialNeckCylinderModel x,
      |hessFun W.normalizedMetric (neckNormalizedPotential W F hF C) x v v| ≤
        K * W.normalizedMetric.inner x v v)
    {EY HY Y : Type*} [NormedAddCommGroup EY] [NormedSpace ℝ EY] [FiniteDimensional ℝ EY]
    [CompleteSpace EY] [TopologicalSpace HY] {IY : ModelWithCorners ℝ EY HY} [IY.Boundaryless]
    [TopologicalSpace Y] [ChartedSpace HY Y] [IsManifold IY ∞ Y]
    (hfin : Module.finrank ℝ EY = 2) (gY : SmoothRiemannianMetric IY Y)
    (ι : Y → N) (hι : ContMDiff IY I ∞ ι) (hinj : Function.Injective ι)
    (himm : ∀ q, Function.Injective (mfderiv IY I ι q))
    (hmet : ∀ (q : Y) (u v : TangentSpace IY q),
      g.inner (ι q) (mfderiv IY I ι q u) (mfderiv IY I ι q v) = gY.inner q u v)
    (hlev : ∀ q, F (ι q) = F p) (honto : ∀ z, F z = F p → ∃ q, ι q = z)
    (hslab : {z | F z = F p} ⊆ W.embedding '' {x : spatialNeckBuffer ε | |x.val.2| < L}) :
    ∃ Φ : SpatialNeckSphere ≃ₘ⟮𝓡 2, IY⟯ Y,
      (∀ (y : SpatialNeckSphere) (V : TangentSpace (𝓡 2) y),
        (1 - ε) * (g₃).inner y V V ≤
            ((spatialNeckScale g p) ^ 2)⁻¹ * (Diffeomorph.pullbackMetricCross gY Φ).inner y V V ∧
          (1 - (Real.sqrt δ + 2 * ε) ^ 2) *
              (((spatialNeckScale g p) ^ 2)⁻¹ *
                (Diffeomorph.pullbackMetricCross gY Φ).inner y V V) ≤
            (1 + ε) * (g₃).inner y V V) ∧
      ∀ w : E3, ‖w‖ = 1 → ∀ (y : SpatialNeckSphere) (V : TangentSpace (𝓡 2) y),
        |hessFun (Diffeomorph.pullbackMetricCross gY Φ) x[w] y V V +
            ⟪w, (y : E3)⟫ * (((spatialNeckScale g p) ^ 2)⁻¹ *
              (Diffeomorph.pullbackMetricCross gY Φ).inner y V V)| ≤
          (40 + 8 * K) * (Real.sqrt δ + 2 * ε) *
            (((spatialNeckScale g p) ^ 2)⁻¹ * (Diffeomorph.pullbackMetricCross gY Φ).inner y V V) := by
  have hε0 := W.epsilon_pos
  have hsδ := Real.sqrt_nonneg δ
  have hδ1 : δ ≤ 1 := by nlinarith [Real.sq_sqrt hδ0]
  have he1 : Real.sqrt δ + 2 * ε < 1 := by linarith
  obtain ⟨Φ, hπ⟩ := neck_level_diffeomorph_proj W F hF hC hδ1 hσ he1 hZ hL hLe herr hfin ι hι
    hinj himm hlev honto hslab
  have hs := neck_level_section_contMDiff W F hι hlev hslab Φ
  have hcore (z : SpatialNeckSphere) : neckInv W (ι (Φ z)) ∈ spatialNeckClosedCore ε :=
    neck_level_core W F hLe hlev hslab (Φ z)
  have hmetric (z : SpatialNeckSphere) (a b : TangentSpace (𝓡 2) z) :
      W.normalizedMetric.inner (neckInv W (ι (Φ z)))
          (mfderiv (𝓡 2) SpatialNeckCylinderModel (fun y => neckInv W (ι (Φ y))) z a)
          (mfderiv (𝓡 2) SpatialNeckCylinderModel (fun y => neckInv W (ι (Φ y))) z b) =
        ((spatialNeckScale g p) ^ 2)⁻¹ * (Diffeomorph.pullbackMetricCross gY Φ).inner z a b := by
    rw [neck_level_section_inner W F hι hlev hslab Φ z a b, hmet,
      Diffeomorph.pullbackMetricCross_inner]
  refine ⟨Φ, fun y V => ?_, fun w hw y V => ?_⟩
  · have hfst := neck_level_section_fst W F hι hlev hslab Φ hπ y V
    have htan := neck_level_section_tangent W F hF hC hι hlev hslab Φ y V
    have hb := neck_level_metric_bounds W (by linarith) F hF C hδ1 hσ _ (hcore y) (hZ _ (hcore y))
      _ htan
    rw [hfst, metric_inner_congr_base (g₃) (hπ y), hmetric y V V] at hb
    exact hb
  · have hlam : 0 < ((spatialNeckScale g p) ^ 2)⁻¹ := by
      rw [spatialNeckScale_inv_sq g p W.scalar_pos]
      have := W.scalar_pos
      positivity
    have hlevel (z : SpatialNeckSphere) :
        neckNormalizedPotential W F hF C (neckInv W (ι (Φ z))) = 0 :=
      (neckNormalizedPotential_eq_zero_iff W F hF hC _).mpr
        (by rw [embedding_neckInv W (neck_level_mem W F hlev hslab (Φ z)).1]; exact hlev (Φ z))
    exact neck_section_hessian W hε F hF C hδ0 hσ he hZ hK0 hK
      (Diffeomorph.pullbackMetricCross gY Φ) hlam hs hcore hπ hlevel hmetric w hw y V

end BryantVerification.NeckLevel

namespace BryantVerification.Roundness
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.Topology.Morse DifferentialGeometry.Integral.DivergenceTheorem
open DifferentialGeometry.Integral.Measure
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.LevelGeometry
open BryantVerification.Symmetry BryantVerification.Killing BryantVerification.RoundSphere
open BryantVerification.NeckLevel BryantVerification.LevelTransfer
open BryantVerification.CylinderGradient BryantVerification.ConformalFields
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

local notation "g₀" => roundMetric (E := E3) (n := 2)
local notation "x[" w "]" => innerCoordFun (E := E3) (n := 2) w

private local instance : MeasurableSpace S2 := borel S2
private local instance : BorelSpace S2 := ⟨rfl⟩

/-- The real algebra of the Hessian clause: from `|H + c λ G| ≤ 56 e λ G`, `e ≤ ε₁ / 4` and
`|ρ² λ - 1| ≤ ε₁ / 8`, `|ρ² H + c G| ≤ 15 ε₁ G`. -/
theorem level_hessian_algebra {H c G lam ρ e ε₁ : ℝ}
    (hb : |H + c * (lam * G)| ≤ 56 * e * (lam * G)) (hr : |ρ * lam - 1| ≤ ε₁ / 8)
    (he : e ≤ ε₁ / 4) (hc : |c| ≤ 1) (hG : 0 ≤ G) (hρ : 0 < ρ)
    (hlam : 0 < lam) (hε₁ : ε₁ ≤ 1 / 2) (hε₁0 : 0 < ε₁) :
    |ρ * H + c * G| ≤ 15 * ε₁ * G := by
  have hsplit : ρ * H + c * G = ρ * (H + c * (lam * G)) + c * G * (1 - ρ * lam) := by ring
  rw [hsplit]
  have hrl := abs_le.mp hr
  have hrl1 : ρ * lam ≤ 1 + ε₁ / 8 := by linarith
  have h1 : |ρ * (H + c * (lam * G))| ≤ (ρ * lam) * (14 * ε₁ * G) := by
    rw [abs_mul, abs_of_pos hρ]
    have h56 : 56 * e * (lam * G) ≤ 14 * ε₁ * (lam * G) :=
      mul_le_mul_of_nonneg_right (by linarith) (mul_nonneg hlam.le hG)
    calc ρ * |H + c * (lam * G)| ≤ ρ * (14 * ε₁ * (lam * G)) :=
          mul_le_mul_of_nonneg_left (hb.trans h56) hρ.le
      _ = (ρ * lam) * (14 * ε₁ * G) := by ring
  have h2 : |c * G * (1 - ρ * lam)| ≤ ε₁ / 8 * G := by
    rw [abs_mul, abs_mul, abs_of_nonneg hG, abs_sub_comm]
    have h0 := abs_nonneg (ρ * lam - 1)
    calc |c| * G * |ρ * lam - 1| ≤ 1 * G * (ε₁ / 8) :=
          mul_le_mul (mul_le_mul_of_nonneg_right hc hG) hr h0 (by positivity)
      _ = ε₁ / 8 * G := by ring
  have h3 : (ρ * lam) * (14 * ε₁ * G) ≤ (1 + ε₁ / 8) * (14 * ε₁ * G) :=
    mul_le_mul_of_nonneg_right hrl1 (by positivity)
  have h4 : 0 ≤ ε₁ * G := mul_nonneg hε₁0.le hG
  have h5 : 0 ≤ ε₁ * (ε₁ * G) := mul_nonneg hε₁0.le h4
  calc |ρ * (H + c * (lam * G)) + c * G * (1 - ρ * lam)|
      ≤ |ρ * (H + c * (lam * G))| + |c * G * (1 - ρ * lam)| := abs_add_le _ _
    _ ≤ 15 * ε₁ * G := by nlinarith

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]

private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩
private local instance (F : M → ℝ) (a : ℝ) : MeasurableSpace (LevelSetSpace F a) :=
  borel (LevelSetSpace F a)
private local instance (F : M → ℝ) (a : ℝ) : BorelSpace (LevelSetSpace F a) := ⟨rfl⟩

/-- **The output of Stage 2 with the Hessian clause**: `NearRoundLevelMaps` (Part 100) together
with `|ρ² Hess^γ x_j (v, v) + x_j γ(v, v)| ≤ ε γ(v, v)` for `γ = Φ^* g_Σ`. -/
def NearRoundLevelMapsH (G : SmoothRiemannianMetric (model 3) M) (φ : C^∞⟮model 3, M; ℝ⟯)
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
      (∀ x : S2, |2 * (c + 1 - paperPotential φ p) / C *
        metricScalarAt (Diffeomorph.pullbackMetricCross (levelSetMetric (model 3) G
          (paperPotential φ) c (paperPotential φ).contMDiff
          (level_regular_of_unique_critical hcrit hc)) Φ) x / 2 - 1| ≤ ε) ∧
      ∀ (j : Fin (2 + 1)) (x : S2) (v : TangentSpace (𝓡 2) x),
        |2 * (c + 1 - paperPotential φ p) / C *
            hessFun (Diffeomorph.pullbackMetricCross (levelSetMetric (model 3) G
              (paperPotential φ) c (paperPotential φ).contMDiff
              (level_regular_of_unique_critical hcrit hc)) Φ) x[e3 j] x v v +
          ⟪e3 j, (x : E3)⟫ * (Diffeomorph.pullbackMetricCross (levelSetMetric (model 3) G
              (paperPotential φ) c (paperPotential φ).contMDiff
              (level_regular_of_unique_critical hcrit hc)) Φ).inner x v v| ≤
        ε * (Diffeomorph.pullbackMetricCross (levelSetMetric (model 3) G (paperPotential φ) c
          (paperPotential φ).contMDiff (level_regular_of_unique_critical hcrit hc)) Φ).inner x v v

omit [SigmaCompactSpace M] in
/-- `NearRoundLevelMapsH` and `ApproxConformalFieldsH` give `NearRoundLevels`. -/
theorem nearRoundLevels_of_mapsH {G : SmoothRiemannianMetric (model 3) M}
    {φ : C^∞⟮model 3, M; ℝ⟯} {C : ℝ} {p : M}
    {hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential φ : M → ℝ) q = 0 → q = p}
    (hC : 0 < C) (hmaps : NearRoundLevelMapsH G φ C p hcrit) (hconf : ApproxConformalFieldsH) :
    NearRoundLevels G φ C p hcrit := by
  intro ε hε
  obtain ⟨δ, hδ, hX⟩ := hconf ε hε
  obtain ⟨a₀, ha₀⟩ := hmaps (min ε δ) (lt_min hε hδ)
  refine ⟨a₀, fun c hc hca => ?_⟩
  obtain ⟨Φ, hclose, hcurv, hhess⟩ := ha₀ c hc hca
  have hρ : 0 < 2 * (c + 1 - paperPotential φ p) / C := by
    have : 0 < c + 1 - paperPotential φ p := by linarith
    positivity
  refine ⟨Φ, fun x v => ?_, hX _ _ hρ (fun j x v => ?_) (fun x => ?_)⟩
  · have hg := metric_inner_self_nonneg g₀ x v
    have hA := mul_nonneg hρ.le hg
    have hm := mul_le_mul_of_nonneg_right (min_le_left ε δ) hA
    obtain ⟨h1, h2⟩ := hclose x v
    constructor <;> nlinarith
  · exact (hhess j x v).trans (mul_le_mul_of_nonneg_right (min_le_right _ _)
      (metric_inner_self_nonneg _ _ _))
  · exact (hcurv x).trans (min_le_right _ _)

section Neck
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

variable {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

/-- **The Hessian of the potential in the Euclidean charts**: `Hess F = Ric` and
`0 ≤ Ric ≤ (R / 2) g` give `|Hess F (u, u)| ≤ (R / 2) |u|²`. -/
theorem steady_three_potential_hessian (h : SteadyNoncollapsed3 g f kappa) (z : M)
    (u : TangentSpace (𝓡 3) z) :
    |hessFun (r17ThreeMetric g) (threePaperPotential f) z u u| ≤
      metricScalarAt (r17ThreeMetric g) z / 2 * (r17ThreeMetric g).inner z u u := by
  have hfun : (⇑(threePaperPotential f) : M → ℝ) =
      ⇑((paperPotential f).comp (r17ThreeEquiv M).toContMDiffMap) := funext fun _ => rfl
  rw [hfun, hessFun_pullbackCross, paperPotential_hessian g f h.steady,
    r17ThreeMetric_scalar, Diffeomorph.pullbackMetricCross_inner]
  have hb := steady_ricci_quad_bounds h ((r17ThreeEquiv M) z)
    (mfderiv (𝓡 3) (model 3) (r17ThreeEquiv M : M → M) z u)
  rw [abs_of_nonneg hb.1]
  exact hb.2

/-- **Stage 2 with the Hessian clause.** Every steady noncollapsed soliton has
`NearRoundLevelMapsH`. -/
theorem steady_nearRoundLevelMapsH (h : SteadyNoncollapsed3 g f kappa) {C : ℝ} (hCpos : 0 < C)
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p) :
    NearRoundLevelMapsH g f C p hcrit := by
  intro ε₀ hε₀
  set ε₁ : ℝ := min (ε₀ / 15) (1 / 2) with hε₁def
  have hε₁ : 0 < ε₁ := lt_min (by positivity) (by norm_num)
  have hε₁h : ε₁ ≤ 1 / 2 := min_le_right _ _
  have hε₁15 : ε₁ ≤ ε₀ / 15 := min_le_left _ _
  have hε₁0 : ε₁ ≤ ε₀ := by linarith
  -- the necks
  obtain ⟨C', _hC'pos, hid', hneck⟩ := steady_cylindrical_gradient_convergence h
  have hCC : C' = C := (hid' p).symm.trans (hC p)
  rw [hCC] at hneck
  set δ : ℝ := (ε₁ / 8) ^ 2 with hδdef
  set L : ℝ := 16 / ε₁ + 10000 with hLdef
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
  have hε10000 : ε ≤ 1 / 10000 := by
    have h1 : 10000 ≤ L := by
      rw [hLdef]
      have : 0 < 16 / ε₁ := by positivity
      linarith
    have h := mul_le_mul_of_nonneg_left h1 hε.le
    linarith
  have he4 : Real.sqrt δ + 2 * ε ≤ ε₁ / 4 := by rw [hsδ]; linarith
  have he0 : 0 ≤ Real.sqrt δ + 2 * ε := add_nonneg (Real.sqrt_nonneg _) (by linarith)
  have he1 : Real.sqrt δ + 2 * ε < 1 := by linarith
  have heh : Real.sqrt δ + 2 * ε ≤ 1 / 2 := by linarith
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
      (w w' : TangentSpace 𝓘(ℝ, MorseModel 2) q) :
      (r17ThreeMetric g).inner q.1
          (mfderiv 𝓘(ℝ, MorseModel 2) (𝓡 3) (fun y : LevelSetSpace (paperPotential f) c => y.1)
            q w)
          (mfderiv 𝓘(ℝ, MorseModel 2) (𝓡 3) (fun y : LevelSetSpace (paperPotential f) c => y.1)
            q w') =
        (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg).inner
          q w w' := by
    rw [hιd, hιd, r17ThreeMetric_inner, r17ThreeEquiv_symm_mfderiv_apply,
      r17ThreeEquiv_symm_mfderiv_apply]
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
  -- the Hessian of the normalised potential in the neck
  have hRC : metricScalarAt (r17ThreeMetric g) pn ≤ C := by
    rw [r17ThreeMetric_scalar]
    have := hC pn
    have := metric_inner_self_nonneg g pn (gradFun g (paperPotential f) pn)
    linarith
  have hK := neck_potential_hessian_le V hε10000 (threePaperPotential f) hCpos hRC
    (steady_three_potential_hessian h)
  -- the diffeomorphism with the metric and the Hessian bounds
  obtain ⟨Φ, hΦ, hΦH⟩ := neck_level_diffeomorph_hessian V hε10000 (threePaperPotential f)
    (threePaperPotential f).contMDiff hCpos (le_of_lt hδpos) hσ heh (fun x hx => (hZ x hx).le)
    hLpos hlen herr (by norm_num : (0 : ℝ) ≤ 2) hK
    (Y := LevelSetSpace (paperPotential f) c) (IY := 𝓘(ℝ, MorseModel 2))
    (by simp [MorseModel])
    (levelSetMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg)
    (fun y : LevelSetSpace (paperPotential f) c => y.1) hι
    Subtype.val_injective himm hιinner (fun q => q.2.trans hpn.symm)
    (fun z hz => ⟨⟨z, hz.trans hpn⟩, rfl⟩) hslab
  have hscale : ((spatialNeckScale (r17ThreeMetric g) pn) ^ 2)⁻¹ = metricScalarAt g pn / 2 := by
    rw [spatialNeckScale_inv_sq _ _ V.scalar_pos, r17ThreeMetric_scalar]
  have hRpn : 0 < metricScalarAt g pn := by
    have := V.scalar_pos
    rwa [r17ThreeMetric_scalar] at this
  refine ⟨Φ, fun x v => ?_, fun x => ?_, fun j x v => ?_⟩
  · -- the metric
    obtain ⟨hb1, hb2⟩ := hΦ x v
    rw [hscale] at hb1 hb2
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
  · -- the Hessians of the coordinate functions
    have hw : ‖e3 j‖ = 1 := e3.orthonormal.1 j
    have hb := hΦH (e3 j) hw x v
    rw [hscale] at hb
    have hc : |⟪e3 j, (x : E3)⟫| ≤ 1 := by
      have h1 := abs_real_inner_le_norm (e3 j) (x : E3)
      have h2 : ‖(x : E3)‖ = 1 := norm_eq_of_mem_sphere x
      rw [hw, h2, one_mul] at h1
      exact h1
    have hr : |2 * u / C * (metricScalarAt g pn / 2) - 1| ≤ ε₁ / 8 := by
      have hk := hRu pn hpn
      have heq : 2 * u / C * (metricScalarAt g pn / 2) - 1 =
          (metricScalarAt g pn * u - C) / C := by
        field_simp
      rw [heq, abs_div, abs_of_pos hCpos, div_le_iff₀ hCpos]
      linarith
    have hb' : |hessFun (Diffeomorph.pullbackMetricCross (levelSetMetric (model 3) g
          (paperPotential f) c (paperPotential f).contMDiff hreg) Φ) x[e3 j] x v v +
        ⟪e3 j, (x : E3)⟫ * (metricScalarAt g pn / 2 *
          (Diffeomorph.pullbackMetricCross (levelSetMetric (model 3) g (paperPotential f) c
            (paperPotential f).contMDiff hreg) Φ).inner x v v)| ≤
        56 * (Real.sqrt δ + 2 * ε) * (metricScalarAt g pn / 2 *
          (Diffeomorph.pullbackMetricCross (levelSetMetric (model 3) g (paperPotential f) c
            (paperPotential f).contMDiff hreg) Φ).inner x v v) := by
      convert hb using 2
      norm_num
    have halg := level_hessian_algebra hb' hr he4 hc (metric_inner_self_nonneg _ _ _)
      (by positivity) (by positivity) hε₁h hε₁
    refine halg.trans (mul_le_mul_of_nonneg_right (by linarith) (metric_inner_self_nonneg _ _ _))

end Neck

end BryantVerification.Roundness

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature
open BryantVerification.Roundness BryantVerification.UpstreamAdapter
open BryantVerification.ConformalFields
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Model 3) M] [IsManifold (model 3) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace (model 3) p)]
  [IsContMDiffRiemannianBundle (model 3) ∞ (Model 3) (fun p : M => TangentSpace (model 3) p)]
  [IsRiemannianManifold (model 3) M] [SigmaCompactSpace M]

/-- **The goal of the program from the solvability of `S_γ(div T) = S_γ Y`**: on every
three-manifold, `RotationalSymmetryGoal f kappa`, assuming only `ConformalKillingSolvable`
(the existence of smooth trace-free solutions of a linear elliptic equation on metrics of
positive curvature on the two-sphere). -/
theorem rotationalSymmetryGoal_of_conformalKillingSolvable (hsolv : ConformalKillingSolvable)
    (f : C^∞⟮model 3, M; ℝ⟯) (kappa : ℝ) : RotationalSymmetryGoal f kappa :=
  rotationalSymmetryGoal_of_nearRound f kappa fun h _C _p hcrit hCpos hC =>
    nearRoundLevels_of_mapsH hCpos (steady_nearRoundLevelMapsH h hCpos hC hcrit)
      (approxConformalFieldsH_of_solvable hsolv)

end BryantVerification.Symmetry
