import BryantSymmetry.SolitonLevelAssembly
import BryantSymmetry.SolitonLevelUmbilic
import BryantSymmetry.LevelRoundness
import DifferentialGeometry.Geometry.Curvature.DimensionTwo.SectionalCurvature
import DifferentialGeometry.Geometry.Curvature.SectionalOrthonormalization
import DifferentialGeometry.Geometry.Curvature.Metric.Scaling

/-!
# The curvature of the rescaled level metrics tends to one

Under `LevelGap` (Lemma 2.10 of [Brendle, arXiv 1202.1264](https://arxiv.org/abs/1202.1264) as a
hypothesis), the second hypothesis of Part 77 holds for the normalisation `c = 2 / C`.

* `steady_immersed_level_scalar_of_gap`: Corollary 2.14 for an arbitrary surface immersed
  isometrically in a high level `{F = c}` of the soliton: its Gauss curvature (half of its scalar
  curvature) is `C / (2 u) + O(u^((-5 + δ) / 4))`, `u = c + 1 - F(p)`.  The proof is the one of the
  accepted `steady_level_curvature_roundness` and of Part 53, with the Gauss equation of the
  accepted `level_gauss_equation` for a general isometric immersion instead of the inclusion of
  the level.
* `steady_levelFamily_curvature_tendsto`: applied to the embeddings `ι_s` of the level `{F = r}`
  onto the level `{F = r + s}` (Part 70), with the transported metric `G_s = ι_s^* g` and
  `γ_s = G_s / (c u_s)`, `c C = 2`: for vectors `X, Y` on which `γ_s` stays bounded,
  `Rm_{γ_s}(X, Y, Y, X) - (γ_s(X, X) γ_s(Y, Y) - γ_s(X, Y)²) → 0` (in dimension two
  `Rm(X, Y, Y, X) = (scal / 2) (|X|² |Y|² - ⟨X, Y⟩²)`, and the scalar curvature scales by the
  inverse factor).
* `levelRotationFields_of_gap_family_bounds`: Part 77 with its curvature hypothesis discharged:
  under `LevelGap`, the reference-independent bounds of the family `γ_s = C G_s / (2 u_s)` and
  the derivative bound of step 5 for the lifted Killing frame give `LevelRotationFields`.
-/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.LevelLift
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Analysis.ODE DifferentialGeometry.Topology.Morse
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.PDE.RicciFlow
open DifferentialGeometry.CheegerGromovCompactness
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
open BryantVerification.Roundness BryantVerification.LevelGeometry BryantVerification.MetricLimit
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

/-- The Gauss curvature `S` of a level from its roundness `|S - R / 2| ≤ D R²` and the pointwise
rate `|R - C / u| ≤ K₂ Q`: `|S - C / (2 u)| ≤ (4 D C² + K₂ / 2) Q` when `1 / u² ≤ Q`. -/
theorem gauss_rate_real {S R C u D K₂ Q : ℝ} (hu : 0 < u) (hD : 0 ≤ D) (hR0 : 0 ≤ R)
    (hRu : R ≤ 2 * C / u) (hround : |S - R / 2| ≤ D * R ^ 2)
    (hmean : |R - C / u| ≤ K₂ * Q) (hQ : 1 / u ^ 2 ≤ Q) :
    |S - C / (2 * u)| ≤ (4 * D * C ^ 2 + K₂ / 2) * Q := by
  have hR2 : R ^ 2 ≤ 4 * C ^ 2 * (1 / u ^ 2) := by
    calc R ^ 2 ≤ (2 * C / u) ^ 2 := pow_le_pow_left₀ hR0 hRu 2
      _ = 4 * C ^ 2 * (1 / u ^ 2) := by field_simp; ring
  have hsplit : S - C / (2 * u) = (S - R / 2) + (R - C / u) / 2 := by
    field_simp
    ring
  rw [hsplit]
  refine (abs_add_le _ _).trans ?_
  rw [abs_div, abs_two]
  have t1 : D * R ^ 2 ≤ 4 * D * C ^ 2 * Q := by
    calc D * R ^ 2 ≤ D * (4 * C ^ 2 * (1 / u ^ 2)) := mul_le_mul_of_nonneg_left hR2 hD
      _ = 4 * D * C ^ 2 * (1 / u ^ 2) := by ring
      _ ≤ 4 * D * C ^ 2 * Q := mul_le_mul_of_nonneg_left hQ (by positivity)
  have t2 : |R - C / u| / 2 ≤ K₂ * Q / 2 := div_le_div_of_nonneg_right hmean (by norm_num)
  have e : (4 * D * C ^ 2 + K₂ / 2) * Q = 4 * D * C ^ 2 * Q + K₂ * Q / 2 := by ring
  rw [e]
  linarith

/-- The normalised curvature of a rescaled surface: with `c C = 2`, the scalar curvature `S` of
the surface, `|S / 2 - C / (2 u)| ≤ K Q`, and the Gram determinant `a b - m²` of two vectors in
the rescaled metric, `a ≤ B₁`, `b ≤ B₂`. -/
theorem normalised_curvature_real {S c C u K Q a b m B₁ B₂ : ℝ} (hc : 0 < c) (hcC : c * C = 2)
    (hu : 0 < u) (hS : |S / 2 - C / (2 * u)| ≤ K * Q) (ha : 0 ≤ a) (hb : 0 ≤ b)
    (haB : a ≤ B₁) (hbB : b ≤ B₂) (hm : 0 ≤ a * b - m ^ 2) :
    |(1 / (c * u))⁻¹ * S / 2 * (a * b - m * m) - (a * b - m * m)| ≤
      c * (B₁ * B₂) * K * (u * Q) := by
  have hKQ : 0 ≤ K * Q := (abs_nonneg _).trans hS
  have h1 : (1 / (c * u))⁻¹ = c * u := by rw [one_div, inv_inv]
  have h2 : c * u * (C / (2 * u)) = 1 := by
    have e : c * u * (C / (2 * u)) = c * C / 2 := by
      field_simp
    rw [e, hcC]
    norm_num
  have e : (1 / (c * u))⁻¹ * S / 2 * (a * b - m * m) - (a * b - m * m) =
      c * u * (S / 2 - C / (2 * u)) * (a * b - m * m) := by
    rw [h1]
    linear_combination (a * b - m * m) * h2
  have hgram0 : 0 ≤ a * b - m * m := by
    have : m * m = m ^ 2 := by ring
    linarith
  have hab : a * b ≤ B₁ * B₂ := mul_le_mul haB hbB hb (ha.trans haB)
  have hgram : a * b - m * m ≤ B₁ * B₂ := by
    have := mul_self_nonneg m
    linarith
  rw [e, abs_mul, abs_mul, abs_of_pos (mul_pos hc hu), abs_of_nonneg hgram0]
  calc c * u * |S / 2 - C / (2 * u)| * (a * b - m * m)
      ≤ c * u * (K * Q) * (B₁ * B₂) :=
        mul_le_mul (mul_le_mul_of_nonneg_left hS (mul_pos hc hu).le) hgram hgram0
          (mul_nonneg (mul_pos hc hu).le hKQ)
    _ = c * (B₁ * B₂) * K * (u * Q) := by ring

/-- A Riemannian metric is nonnegative on the diagonal. -/
theorem surface_metric_nonneg {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {H : Type*} [TopologicalSpace H] {I : ModelWithCorners ℝ E H}
    {N : Type*} [TopologicalSpace N] [ChartedSpace H N] [IsManifold I ∞ N]
    (γ : SmoothRiemannianMetric I N) (y : N) (v : TangentSpace I y) : 0 ≤ γ.inner y v v := by
  rcases eq_or_ne v 0 with hv | hv
  · rw [hv]
    simp
  · exact (γ.pos y v hv).le

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

universe v in
/-- **Corollary 2.14 for a surface immersed isometrically in a high level**: under `LevelGap`,
the Gauss curvature (half of the scalar curvature) of a surface `N` with an isometric immersion
`ι : N → M` into the level `{F = c}` is `C / (2 u) + O(u^((-5 + δ) / 4))`, `u = c + 1 - F(p)`. -/
theorem steady_immersed_level_scalar_of_gap (h : SteadyNoncollapsed3 g f kappa) {C : ℝ}
    (hCpos : 0 < C)
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    (hgap : LevelGap g f C p hcrit) {δ : ℝ} (hδ : 0 < δ) (hδ1 : δ < 1) :
    ∃ a K : ℝ, ∀ c : ℝ, a ≤ c →
      ∀ (N : Type v) [TopologicalSpace N] [ChartedSpace (MorseModel 2) N]
        [IsManifold 𝓘(ℝ, MorseModel 2) ∞ N] [T2Space N]
        (gN : SmoothRiemannianMetric 𝓘(ℝ, MorseModel 2) N) (ι : N → M),
        ContMDiff 𝓘(ℝ, MorseModel 2) (model 3) ∞ ι →
        (∀ (y : N) (u v : TangentSpace 𝓘(ℝ, MorseModel 2) y),
          g.inner (ι y) (mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι y u)
            (mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι y v) = gN.inner y u v) →
        (∀ z : N, paperPotential f (ι z) = c) → ∀ y : N,
        |metricScalarAt gN y / 2 - C / (2 * (c + 1 - paperPotential f p))| ≤
          K * (c + 1 - paperPotential f p) ^ ((-5 + δ) / 4) := by
  obtain ⟨a, K₁, K₂, ha, -, hin⟩ := steady_umbilic_inputs_of_gap h hCpos hC hcrit hgap hδ hδ1
  obtain ⟨η, hη, hRicX⟩ := steady_scalar_time_control h
  refine ⟨a + paperPotential f p, 4 * ((η + 1) / C) * C ^ 2 + K₂ / 2,
    fun c hc N _ _ _ _ gN ι hι hmetric hlevel y => ?_⟩
  have hux : shiftedPotential f p (ι y) = c + 1 - paperPotential f p := by
    rw [shiftedPotential_apply, hlevel y]
    ring
  have hxa : a ≤ shiftedPotential f p (ι y) := by
    rw [hux]
    linarith
  obtain ⟨hmean, hRu, -⟩ := hin (ι y) hxa
  rw [hux] at hmean hRu
  have hu1 : 1 ≤ c + 1 - paperPotential f p := by linarith
  have hu0 : 0 < c + 1 - paperPotential f p := by linarith
  have hR0 := steady_scalar_positive h (ι y)
  have hRsmall : metricScalarAt g (ι y) ≤ C / 2 := by
    have : 2 * C / (c + 1 - paperPotential f p) ≤ C / 2 := by
      rw [div_le_div_iff₀ hu0 two_pos]
      nlinarith
    linarith
  let X := gradFun g (paperPotential f) (ι y)
  let s := g.inner (ι y) X X
  have hslow : C / 2 ≤ s := by
    change C / 2 ≤ g.inner (ι y) (gradFun g (paperPotential f) (ι y))
      (gradFun g (paperPotential f) (ι y))
    linarith [hC (ι y)]
  have hs : 0 < s := lt_of_lt_of_le (half_pos hCpos) hslow
  have hgrad : gradFun g (paperPotential f) (ι y) ≠ 0 := by
    intro hz
    have hsz : s = 0 := by
      change g.inner (ι y) (gradFun g (paperPotential f) (ι y))
        (gradFun g (paperPotential f) (ι y)) = 0
      rw [hz]
      simp
    linarith
  let _ : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩
  let _ : NeZero (Module.finrank ℝ (MorseModel 2)) := ⟨by simp [MorseModel]⟩
  have hker := level_kernel_is_tangent_range gN g hι hmetric (paperPotential f).contMDiff
    hlevel (by simp [Model, MorseModel]) y hgrad
  have horth (w : TangentSpace 𝓘(ℝ, MorseModel 2) y) :
      g.inner (ι y) X (mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι y w) = 0 := by
    rw [inner_gradFun, ← ContinuousLinearMap.comp_apply,
      ← mfderiv_comp y ((paperPotential f).contMDiff.mdifferentiable (by simp) _)
        (hι.mdifferentiable (by simp) _)]
    have heq : (paperPotential f : M → ℝ) ∘ ι = fun _ => c := funext hlevel
    rw [heq]
    simp
  -- an orthonormal pair of the surface
  have hdim : Module.finrank ℝ (MorseModel 2) = 2 := by simp [MorseModel]
  have hdimT : Module.finrank ℝ (TangentSpace 𝓘(ℝ, MorseModel 2) y) = 2 := hdim
  obtain ⟨v₀, hv₀⟩ : ∃ v₀ : TangentSpace 𝓘(ℝ, MorseModel 2) y, v₀ ≠ 0 :=
    Module.finrank_pos_iff_exists_ne_zero.mp (by rw [hdimT]; norm_num)
  obtain ⟨w₀, hind⟩ := exists_linearIndependent_pair_of_one_lt_finrank
    (by rw [hdimT]; norm_num) hv₀
  obtain ⟨u, v, hu, hv, huv, -⟩ := exists_orthonormal_pair_sectional_quotient gN y v₀ w₀ hind
  let U := mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι y u
  let V := mfderiv 𝓘(ℝ, MorseModel 2) (model 3) ι y v
  have hU : g.inner (ι y) U U = 1 := (hmetric y u u).trans hu
  have hV : g.inner (ι y) V V = 1 := (hmetric y v v).trans hv
  have hUV : g.inner (ι y) U V = 0 := (hmetric y u v).trans huv
  have hK : metricRm04StandardAt gN y u v v u =
      metricScalarAt g (ι y) / 2 - ricciTensor g (ι y) X X / s +
      (ricciTensor g (ι y) U U * ricciTensor g (ι y) V V - ricciTensor g (ι y) U V ^ 2) / s := by
    rw [level_gauss_equation gN g hι hmetric (paperPotential f).contMDiff hlevel y hgrad hker]
    rw [tangent_plane_sectional_formula g (ι y) X U V hs hU hV hUV (horth u) (horth v)]
    simp only [paperPotential_hessian g f h.steady]
    rfl
  have hround : |metricRm04StandardAt gN y u v v u - metricScalarAt g (ι y) / 2| ≤
      (η + 1) / C * metricScalarAt g (ι y) ^ 2 := by
    rw [hK]
    exact gauss_roundness_algebra hCpos hs hslow hη (hRicX (ι y)).1 (hRicX (ι y)).2
      (steady_ricci_orthonormal_det_bound h (ι y) U V hU hV)
  have hS : metricRm04StandardAt gN y u v v u = metricScalarAt gN y / 2 := by
    rw [metricRm04StdAt_eq_scalar_div_two_of_finrank_eq_two gN hdim y u v v u,
      gN.symm y v u, hu, hv, huv]
    ring
  rw [hS] at hround
  have hQ := (rpow_compare_real hu1 (s := (-5 + δ) / 4) (by linarith)).2
  exact gauss_rate_real hu0 (div_nonneg (by linarith) hCpos.le) hR0.le hRu hround hmean hQ

/-- **The normalised curvature of the rescaled level metrics tends to one**: under `LevelGap`,
for `γ_s = G_s / (c u_s)` with `c C = 2` and vectors `X, Y` on which `γ_s` stays bounded,
`Rm_{γ_s}(X, Y, Y, X) - (γ_s(X, X) γ_s(Y, Y) - γ_s(X, Y)²) → 0` as `s → ∞`. -/
theorem steady_levelFamily_curvature_tendsto (h : SteadyNoncollapsed3 g f kappa) {C : ℝ}
    (hCpos : 0 < C)
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    (hgap : LevelGap g f C p hcrit)
    {a₀ a₁ r : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) (har : a₁ < r)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    {c : ℝ} (hc0 : 0 < c) (hcC : c * C = 2) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    ∀ (y : LevelSetSpace (paperPotential f) r) (X Y : TangentSpace 𝓘(ℝ, MorseModel 2) y),
      (∃ B : ℝ, ∀ᶠ s in atTop,
        (levelFamily g f hcrit hp h01 hc r hreg hc0 s).inner y X X ≤ B) →
      (∃ B : ℝ, ∀ᶠ s in atTop,
        (levelFamily g f hcrit hp h01 hc r hreg hc0 s).inner y Y Y ≤ B) →
      Tendsto (fun s => metricRm04StandardAt (levelFamily g f hcrit hp h01 hc r hreg hc0 s)
          y X Y Y X -
        ((levelFamily g f hcrit hp h01 hc r hreg hc0 s).inner y X X *
            (levelFamily g f hcrit hp h01 hc r hreg hc0 s).inner y Y Y -
          (levelFamily g f hcrit hp h01 hc r hreg hc0 s).inner y X Y *
            (levelFamily g f hcrit hp h01 hc r hreg hc0 s).inner y X Y)) atTop (𝓝 0) := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  intro y X Y hBX hBY
  obtain ⟨BX, hBX⟩ := hBX
  obtain ⟨BY, hBY⟩ := hBY
  obtain ⟨a, K, hK⟩ := steady_immersed_level_scalar_of_gap h hCpos hC hcrit hgap
    (δ := 1 / 2) (by norm_num) (by norm_num)
  have hdim : Module.finrank ℝ (MorseModel 2) = 2 := by simp [MorseModel]
  have ht : Tendsto (fun s : ℝ => c * (BX * BY) * K *
      (r + s + (1 - paperPotential f p)) ^ (-(1 / 8 : ℝ))) atTop (𝓝 0) := by
    have h1 : Tendsto (fun s : ℝ => r + s + (1 - paperPotential f p)) atTop atTop :=
      tendsto_atTop_add_const_right _ _ (tendsto_atTop_add_const_left _ _ tendsto_id)
    have h2 := ((tendsto_rpow_neg_atTop (by norm_num : (0 : ℝ) < 1 / 8)).comp h1).const_mul
      (c * (BX * BY) * K)
    rw [mul_zero] at h2
    exact h2
  refine squeeze_zero_norm' ?_ ht
  filter_upwards [eventually_ge_atTop (0 : ℝ), eventually_ge_atTop (a - r),
    eventually_ge_atTop (1 - r - (1 - paperPotential f p)), hBX, hBY] with s hs0 hsa hs1 hX hY
  have hu1 : 1 ≤ r + s + (1 - paperPotential f p) := by linarith
  have hu0 : 0 < r + s + (1 - paperPotential f p) := by linarith
  have hus : levelScale f p r s = r + s + (1 - paperPotential f p) := max_eq_right hu1
  have hlevel : ∀ z : LevelSetSpace (paperPotential f) r,
      paperPotential f
        (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s z) = r + s := by
    intro z
    have hz : paperPotential f z.1 = r := z.2
    change paperPotential f (flow (transportSection (g := g) hcrit hp h01) hc s z.1) = r + s
    rw [transport_flow_shift hcrit hp h01 hc z.1 s (by rw [hz]; exact har)
      (by rw [hz]; linarith), hz]
  have hscal := hK (r + s) (by linarith) (LevelSetSpace (paperPotential f) r)
    (levelMetric g (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
      (paperPotential f).contMDiff hreg s)
    (iota (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r s)
    (iota_smooth (transportSection (g := g) hcrit hp h01) hc (paperPotential f) r
      (paperPotential f).contMDiff hreg s)
    (fun z u v => (levelMetric_inner g (transportSection (g := g) hcrit hp h01) hc
      (paperPotential f) r (paperPotential f).contMDiff hreg s z u v).symm)
    hlevel y
  rw [show r + s + 1 - paperPotential f p = r + s + (1 - paperPotential f p) by ring] at hscal
  have hscalγ : metricScalarAt (levelFamily g f hcrit hp h01 hc r hreg hc0 s) y =
      (1 / (c * levelScale f p r s))⁻¹ *
        metricScalarAt (levelMetric g (transportSection (g := g) hcrit hp h01) hc
          (paperPotential f) r (paperPotential f).contMDiff hreg s) y :=
    metricScalarAt_scaleMetric _ _ _ y
  rw [hus] at hscalγ
  have hden := Riemannian.sectionalCurvatureDenominator_nonneg
    (levelFamily g f hcrit hp h01 hc r hreg hc0 s) y X Y
  rw [Riemannian.sectionalCurvatureDenominator_def] at hden
  have hpow : (r + s + (1 - paperPotential f p)) *
      (r + s + (1 - paperPotential f p)) ^ ((-5 + 1 / 2) / 4 : ℝ) =
      (r + s + (1 - paperPotential f p)) ^ (-(1 / 8 : ℝ)) := by
    rw [show (-(1 / 8 : ℝ)) = 1 + (-5 + 1 / 2) / 4 by norm_num, Real.rpow_add hu0, Real.rpow_one]
  rw [Real.norm_eq_abs,
    metricRm04StdAt_eq_scalar_div_two_of_finrank_eq_two
      (levelFamily g f hcrit hp h01 hc r hreg hc0 s) hdim y X Y Y X,
    (levelFamily g f hcrit hp h01 hc r hreg hc0 s).symm y Y X, hscalγ, ← hpow]
  exact normalised_curvature_real hc0 hcC hu0 hscal (surface_metric_nonneg _ y X)
    (surface_metric_nonneg _ y Y) hX hY hden

/-- **`LevelRotationFields` under `LevelGap` from the bounds of the rescaled level metrics**:
Part 77 with its curvature hypothesis discharged, for `γ_s = C G_s / (2 u_s)`. -/
theorem levelRotationFields_of_gap_family_bounds (h : SteadyNoncollapsed3 g f kappa) {C : ℝ}
    (hCpos : 0 < C)
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    (hgap : LevelGap g f C p hcrit)
    {a₀ a₁ r : ℝ} (hp : paperPotential f p < a₀) (h01 : a₀ < a₁) (har : a₁ < r)
    (hc : ∀ x : M, ∃ γ : ℝ → M, γ 0 = x ∧
      IsMIntegralCurve γ (fun y : M ↦ transportSection (g := g) hcrit hp h01 y))
    (hreg : ∀ x : M, paperPotential f x = r →
      ¬ IsCriticalPointAt (model 3) (paperPotential f) x)
    (hproper : IsProperMap (paperPotential f : M → ℝ))
    [CompactSpace (LevelSetSpace (paperPotential f) r)]
    [SimplyConnectedSpace (LevelSetSpace (paperPotential f) r)]
    [Nonempty (LevelSetSpace (paperPotential f) r)]
    {s₀ : ℝ} (hs₀ : 0 < s₀) (hκ : 1 ≤ r + s₀ + (1 - paperPotential f p)) :
    letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
      (paperPotential f).contMDiff hreg
    (∀ gRef : SmoothRiemannianMetric 𝓘(ℝ, MorseModel 2) (LevelSetSpace (paperPotential f) r),
      ∀ q : ℕ, ∃ B : ℝ, ∀ s, s₀ ≤ s → ∀ y : LevelSetSpace (paperPotential f) r,
        metricCovDerivNorm q
          (levelFamily g f hcrit hp h01 hc r hreg (div_pos two_pos hCpos) s) gRef y ≤ B) →
    (∀ gRef : SmoothRiemannianMetric 𝓘(ℝ, MorseModel 2) (LevelSetSpace (paperPotential f) r),
      ∃ c' : ℝ, 0 < c' ∧ ∀ s, s₀ ≤ s → ∀ (y : LevelSetSpace (paperPotential f) r)
        (v : TangentSpace 𝓘(ℝ, MorseModel 2) y),
        c' * gRef.inner y v v ≤
          (levelFamily g f hcrit hp h01 hc r hreg (div_pos two_pos hCpos) s).inner y v v) →
    (∀ gRef : SmoothRiemannianMetric 𝓘(ℝ, MorseModel 2) (LevelSetSpace (paperPotential f) r),
      ∃ A : ℝ, ∀ a : ℕ, a ≤ 1 → ∀ s t, s₀ ≤ s → s ≤ t →
        ∀ y : LevelSetSpace (paperPotential f) r,
          metricDerivNorm a (levelFamily g f hcrit hp h01 hc r hreg (div_pos two_pos hCpos) s)
            (levelFamily g f hcrit hp h01 hc r hreg (div_pos two_pos hCpos) t) gRef y ≤
              A * s ^ (-(1 / 8 : ℝ))) →
    ∃ Ub : Fin 3 → Cₛ^∞⟮𝓘(ℝ, MorseModel 2); MorseModel 2,
      (TangentSpace 𝓘(ℝ, MorseModel 2) : LevelSetSpace (paperPotential f) r → Type _)⟯,
      (∃ B : ℝ, ∀ k x, r + s₀ < paperPotential f x → ∀ a b e,
        |metricNabla0S g (metricLieTensor g (liftField (transportSection (g := g) hcrit hp h01)
            hc har (paperPotential f).contMDiff hreg (transport_flow_shift hcrit hp h01 hc) har
            (lt_add_of_pos_right r hs₀) (Ub k))) x (vec3 a b e)| ≤
          B * shiftedPotential f p x ^ (-(9 / 16 : ℝ)) *
            (Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x b b) *
              Real.sqrt (g.inner x e e))) →
      LevelRotationFields g f p := by
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) r
    (paperPotential f).contMDiff hreg
  intro hbdd hlow htail
  refine levelRotationFields_of_family_bounds hcrit hp h01 har hc hreg hproper
    (div_pos two_pos hCpos) hs₀ hκ hbdd hlow htail ?_
  intro y X Y
  have hbound : ∀ Z : TangentSpace 𝓘(ℝ, MorseModel 2) y, ∃ B : ℝ, ∀ᶠ s in atTop,
      (levelFamily g f hcrit hp h01 hc r hreg (div_pos two_pos hCpos) s).inner y Z Z ≤ B := by
    intro Z
    obtain ⟨A, hA⟩ := htail (levelFamily g f hcrit hp h01 hc r hreg (div_pos two_pos hCpos) s₀)
    refine ⟨(levelFamily g f hcrit hp h01 hc r hreg (div_pos two_pos hCpos) s₀).inner y Z Z +
      A * s₀ ^ (-(1 / 8 : ℝ)) *
        (levelFamily g f hcrit hp h01 hc r hreg (div_pos two_pos hCpos) s₀).inner y Z Z, ?_⟩
    filter_upwards [eventually_ge_atTop s₀] with s hs
    have hq0 := surface_metric_nonneg
      (levelFamily g f hcrit hp h01 hc r hreg (div_pos two_pos hCpos) s₀) y Z
    have h1 := inner_sub_le
      (levelFamily g f hcrit hp h01 hc r hreg (div_pos two_pos hCpos) s₀)
      (levelFamily g f hcrit hp h01 hc r hreg (div_pos two_pos hCpos) s)
      (levelFamily g f hcrit hp h01 hc r hreg (div_pos two_pos hCpos) s₀) y Z Z
    rw [Real.mul_self_sqrt hq0] at h1
    have h2 := hA 0 (Nat.zero_le _) s₀ s le_rfl hs y
    have h3 := (abs_le.mp (h1.trans (mul_le_mul_of_nonneg_right h2 hq0))).1
    linarith
  exact steady_levelFamily_curvature_tendsto h hCpos hC hcrit hgap hp h01 har hc hreg
    (div_pos two_pos hCpos) (div_mul_cancel₀ 2 hCpos.ne') y X Y (hbound X) (hbound Y)

end BryantVerification.LevelLift
