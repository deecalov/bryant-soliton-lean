import BryantSymmetry.SolitonScalarPointwise

/-!
Corollary 2.14 of Brendle, arXiv 1202.1264, from Lemma 2.10 taken as a hypothesis.

Write `u = F + 1 - F(p)`, `N = ∇F`, `s = (-5 + δ) / 4` and let `v, w` be orthogonal to `N`.
The Hessian of the potential is the Ricci tensor (accepted `paperPotential_hessian`), and the
second fundamental form of a level is `D²F / |∇F|` on its tangent plane (accepted
`level_secondFundamentalForm_formula`). By Part 40, `|N|² |Ric(v, w) - (R/2) g(v, w)| =
O(u^(-3/2)) |v| |w|`, and by Part 53 (under `LevelGap`) `|R - C / u| = O(u^s)`. Hence
* `|2 D²F(v, w) / |N|² - g(v, w) / u| = O(u^s) |v| |w|`: the derivative in the level of the
  metric of the levels transported by `N / |N|²` is `g / u + O(u^s)` (the form used in
  Section 3 of the paper);
* `|D²F(v, w) / |N| - (√C / (2 u)) g(v, w)| = O(u^s) |v| |w|`: the principal curvatures of the
  levels are `√C / (2 u) + O(u^s)` (with `C = 1`, `1 / (2 r) + O(r^(-5/4 + δ/4))`);
* the Gauss curvature of the levels is `C / (2 u) + O(u^s)` (with the accepted
  `steady_level_curvature_roundness`, `|K_Σ - R/2| ≤ D R²`);
* `|R u - C| = O(u^((-1 + δ) / 4))` (the paper's `f R = 1 + O(r^(-1/4))`).
-/

noncomputable section
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000
namespace BryantVerification.Roundness
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Topology.Morse
open BryantVerification.UpstreamAdapter BryantVerification.LevelGeometry
open BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

/-- The real inequality of the normal variation of the metric of the levels. -/
theorem normal_variation_real {C u R H G nv nw K₁ K₂ P Q : ℝ} (hC : 0 < C) (hu : 1 ≤ u)
    (hR0 : 0 < R) (hR : R ≤ C / 2) (hRu : R ≤ 2 * C / u)
    (hP : P ≤ Q) (hQ : 1 / u ^ 2 ≤ Q) (hK₁ : 0 ≤ K₁) (hK₂ : 0 ≤ K₂) (hnv : 0 ≤ nv)
    (hnw : 0 ≤ nw) (hG : |G| ≤ nv * nw)
    (hround : (C - R) * |H - R / 2 * G| ≤ K₁ * P * (nv * nw))
    (hmean : |R - C / u| ≤ K₂ * Q) :
    |2 * H / (C - R) - G / u| ≤ (8 * K₁ / C ^ 2 + 2 * K₂ / C + 4) * Q * (nv * nw) := by
  have hu0 : 0 < u := by linarith
  have hCR : C / 2 ≤ C - R := by linarith
  have hCR0 : 0 < C - R := by linarith
  have hnn : 0 ≤ nv * nw := mul_nonneg hnv hnw
  have hK₂Q : 0 ≤ K₂ * Q := (abs_nonneg _).trans hmean
  have hQ0 : 0 ≤ Q := (by positivity : (0 : ℝ) ≤ 1 / u ^ 2).trans hQ
  have split : 2 * H / (C - R) - G / u =
      2 * (H - R / 2 * G) / (C - R) + (R / (C - R) - 1 / u) * G := by
    field_simp
    ring
  -- the first term
  have hX : |H - R / 2 * G| ≤ 2 * K₁ * Q * (nv * nw) / C := by
    have h1 : (C - R) * |H - R / 2 * G| ≤ K₁ * Q * (nv * nw) :=
      hround.trans (mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hP hK₁) hnn)
    have h2 : C / 2 * |H - R / 2 * G| ≤ K₁ * Q * (nv * nw) :=
      (mul_le_mul_of_nonneg_right hCR (abs_nonneg _)).trans h1
    rw [le_div_iff₀ hC]
    linarith
  have hT1 : |2 * (H - R / 2 * G) / (C - R)| ≤ 8 * K₁ / C ^ 2 * Q * (nv * nw) := by
    rw [abs_div, abs_mul, abs_two, abs_of_pos hCR0, div_le_iff₀ hCR0]
    have h3 : 8 * K₁ / C ^ 2 * Q * (nv * nw) * (C / 2) ≤
        8 * K₁ / C ^ 2 * Q * (nv * nw) * (C - R) :=
      mul_le_mul_of_nonneg_left hCR (by positivity)
    have e : 8 * K₁ / C ^ 2 * Q * (nv * nw) * (C / 2) = 2 * (2 * K₁ * Q * (nv * nw) / C) := by
      field_simp
      ring
    linarith
  -- the second term
  have hY : |R / (C - R) - 1 / u| ≤ (2 * K₂ / C + 4) * Q := by
    have e : R / (C - R) - 1 / u = (u * (R - C / u) + R) / (u * (C - R)) := by
      field_simp
      ring
    rw [e, abs_div, abs_of_pos (mul_pos hu0 hCR0), div_le_iff₀ (mul_pos hu0 hCR0)]
    have h1 : |u * (R - C / u) + R| ≤ u * (K₂ * Q) + R := by
      refine (abs_add_le _ _).trans ?_
      rw [abs_mul, abs_of_pos hu0, abs_of_pos hR0]
      exact add_le_add (mul_le_mul_of_nonneg_left hmean hu0.le) le_rfl
    have h2 : R * u ≤ 2 * C := by
      have := (le_div_iff₀ hu0).mp hRu
      linarith
    have h3 : 2 * C ≤ C * u ^ 2 * Q * 2 := by
      have := (div_le_iff₀ (by positivity : (0 : ℝ) < u ^ 2)).mp hQ
      nlinarith
    have h4 : (2 * K₂ / C + 4) * Q * (u * (C - R)) ≥ (2 * K₂ / C + 4) * Q * (u * (C / 2)) :=
      mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left hCR hu0.le) (by positivity)
    have e2 : (2 * K₂ / C + 4) * Q * (u * (C / 2)) = u * (K₂ * Q) + 2 * C * u * Q := by
      field_simp
      ring
    have h5 : R ≤ 2 * C * u * Q := by
      have h6 : R * u ^ 2 ≤ 2 * C * u := by nlinarith
      have h7 : 2 * C * u ≤ 2 * C * u * Q * u ^ 2 := by nlinarith
      nlinarith
    linarith
  have hT2 : |(R / (C - R) - 1 / u) * G| ≤ (2 * K₂ / C + 4) * Q * (nv * nw) := by
    rw [abs_mul]
    exact mul_le_mul hY hG (abs_nonneg _) (by positivity)
  rw [split]
  refine (abs_add_le _ _).trans ?_
  have e3 : (8 * K₁ / C ^ 2 + 2 * K₂ / C + 4) * Q * (nv * nw) =
      8 * K₁ / C ^ 2 * Q * (nv * nw) + (2 * K₂ / C + 4) * Q * (nv * nw) := by ring
  rw [e3]
  exact add_le_add hT1 hT2

/-- The principal curvatures from the normal variation: with `n = √(C - R)`,
`|H / n - (√C / (2 u)) G| ≤ (√C / 2) E + √C Q |v| |w|` when `|2 H / n² - G / u| ≤ E`. -/
theorem principal_real {C u R H G nv nw E Q : ℝ} (hC : 0 < C) (hu : 1 ≤ u)
    (hR0 : 0 < R) (hR : R ≤ C / 2) (hRu : R ≤ 2 * C / u) (hQ : 1 / u ^ 2 ≤ Q)
    (hnv : 0 ≤ nv) (hnw : 0 ≤ nw) (hG : |G| ≤ nv * nw)
    (hE : |2 * H / (C - R) - G / u| ≤ E) :
    |H / Real.sqrt (C - R) - Real.sqrt C / (2 * u) * G| ≤
      Real.sqrt C / 2 * E + Real.sqrt C * Q * (nv * nw) := by
  have hu0 : 0 < u := by linarith
  have hCR0 : 0 < C - R := by linarith
  have hn := Real.sqrt_pos.mpr hCR0
  have hsC := Real.sqrt_pos.mpr hC
  have hnn := Real.mul_self_sqrt hCR0.le
  have hss := Real.mul_self_sqrt hC.le
  have hnle : Real.sqrt (C - R) ≤ Real.sqrt C := Real.sqrt_le_sqrt (by linarith)
  have e1 : Real.sqrt (C - R) * H / (C - R) = H / Real.sqrt (C - R) := by
    rw [div_eq_div_iff hCR0.ne' hn.ne']
    linear_combination H * hnn
  have split : H / Real.sqrt (C - R) - Real.sqrt C / (2 * u) * G =
      Real.sqrt (C - R) / 2 * (2 * H / (C - R) - G / u) +
        (Real.sqrt (C - R) - Real.sqrt C) / 2 * (G / u) := by
    rw [← e1]
    ring
  -- `|n - √C| ≤ 2 √C / u`
  have hdiff : |Real.sqrt (C - R) - Real.sqrt C| ≤ 2 * Real.sqrt C / u := by
    rw [abs_sub_comm, abs_of_nonneg (by linarith)]
    have e : Real.sqrt C - Real.sqrt (C - R) = R / (Real.sqrt C + Real.sqrt (C - R)) := by
      rw [eq_div_iff (by positivity)]
      nlinarith
    rw [e, div_le_div_iff₀ (by positivity) hu0]
    have h1 : R * u ≤ 2 * C := by
      have := (le_div_iff₀ hu0).mp hRu
      linarith
    nlinarith
  rw [split]
  refine (abs_add_le _ _).trans (add_le_add ?_ ?_)
  · rw [abs_mul, abs_of_pos (by positivity : 0 < Real.sqrt (C - R) / 2)]
    exact mul_le_mul (by linarith) hE (abs_nonneg _) (by positivity)
  · rw [abs_mul, abs_div, abs_div, abs_of_pos hu0, abs_two]
    have hGu : |G| / u ≤ nv * nw / u := div_le_div_of_nonneg_right hG hu0.le
    calc |Real.sqrt (C - R) - Real.sqrt C| / 2 * (|G| / u)
        ≤ 2 * Real.sqrt C / u / 2 * (nv * nw / u) :=
          mul_le_mul (div_le_div_of_nonneg_right hdiff (by norm_num)) hGu (by positivity)
            (by positivity)
      _ = Real.sqrt C * (1 / u ^ 2) * (nv * nw) := by field_simp
      _ ≤ Real.sqrt C * Q * (nv * nw) :=
          mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hQ hsC.le) (by positivity)

/-- `u^(-3/2) ≤ u^s` and `1 / u² ≤ u^s` for `u ≥ 1` and `-2 ≤ s`, `-3/2 ≤ s`. -/
theorem rpow_compare_real {u s : ℝ} (hu : 1 ≤ u) (hs : -(3 / 2 : ℝ) ≤ s) :
    u ^ (-(3 / 2 : ℝ)) ≤ u ^ s ∧ 1 / u ^ 2 ≤ u ^ s := by
  have hu0 : 0 < u := by linarith
  refine ⟨Real.rpow_le_rpow_of_exponent_le hu hs, ?_⟩
  have h2 : u ^ (-2 : ℝ) ≤ u ^ s := Real.rpow_le_rpow_of_exponent_le hu (by linarith)
  have e : u ^ (-2 : ℝ) = 1 / u ^ 2 := by
    rw [Real.rpow_neg hu0.le]
    norm_num
  rwa [e] at h2

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

/-- The common bounds: the pointwise rate of Part 53, the roundness of the Ricci tensor of
Part 40 with the shifted potential at the critical point, and `R ≤ 2 C / u` on the high
levels. -/
theorem steady_umbilic_inputs_of_gap (h : SteadyNoncollapsed3 g f kappa) {C : ℝ}
    (hCpos : 0 < C)
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    (hgap : LevelGap g f C p hcrit) {δ : ℝ} (hδ : 0 < δ) (hδ1 : δ < 1) :
    ∃ a K₁ K₂ : ℝ, 4 ≤ a ∧ 0 ≤ K₁ ∧ ∀ x : M, a ≤ shiftedPotential f p x →
      |metricScalarAt g x - C / shiftedPotential f p x| ≤
          K₂ * shiftedPotential f p x ^ ((-5 + δ) / 4) ∧
        metricScalarAt g x ≤ 2 * C / shiftedPotential f p x ∧
        ∀ v w : TangentSpace (model 3) x,
          g.inner x (gradFun g (paperPotential f) x) v = 0 →
          g.inner x (gradFun g (paperPotential f) x) w = 0 →
          g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) *
              |ricciTensor g x v w - metricScalarAt g x / 2 * g.inner x v w| ≤
            K₁ * (shiftedPotential f p x) ^ (-(3 / 2 : ℝ)) *
              (Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w)) := by
  obtain ⟨a₅, K₅, h5⟩ := steady_scalar_pointwise_of_gap h hCpos hC hcrit hgap hδ hδ1
  obtain ⟨p', hu', K₁, hK₁, hround⟩ := steady_ricci_tangential_roundness h
  obtain ⟨A₁, hA₁⟩ := steady_scalar_mul_potential_uniform_at_critical h hCpos hC hcrit
    (ε := C / 2) (by positivity)
  obtain ⟨p₀, hp₀, hmin0, -⟩ := steady_unique_potential_minimum h
  have hpp : p₀ = p := hcrit p₀ hp₀
  subst hpp
  -- the two shifted potentials agree
  have hF : paperPotential f p' = paperPotential f p₀ := by
    have h1 := hu' p₀
    rw [shiftedPotential_apply] at h1
    have hle : paperPotential f p' ≤ paperPotential f p₀ := by linarith
    by_cases heq : p' = p₀
    · rw [heq]
    · have := hmin0 p' heq
      linarith
  have hshift : ∀ x : M, shiftedPotential f p' x = shiftedPotential f p₀ x := by
    intro x
    rw [shiftedPotential_apply, shiftedPotential_apply, hF]
  refine ⟨max (max a₅ A₁) 4, K₁, K₅, le_max_right _ _, hK₁.le, fun x hx => ?_⟩
  have hx5 : a₅ ≤ shiftedPotential f p₀ x := ((le_max_left _ _).trans (le_max_left _ _)).trans hx
  have hxA : A₁ ≤ shiftedPotential f p₀ x :=
    ((le_max_right _ _).trans (le_max_left _ _)).trans hx
  have hx4 : 4 ≤ shiftedPotential f p₀ x := (le_max_right _ _).trans hx
  have hu0 : 0 < shiftedPotential f p₀ x := by linarith
  refine ⟨h5 x hx5, ?_, fun v w hv hw => ?_⟩
  · have hb := (abs_le.mp (hA₁ x hxA)).2
    rw [le_div_iff₀ hu0]
    linarith
  · have := hround x v w hv hw
    rwa [hshift x] at this

/-- Corollary 2.14 of the paper, the normal variation of the metric of the levels: under
`LevelGap`, for `v, w` tangent to the level, `|2 D²F(v, w) / |∇F|² - g(v, w) / u| ≤
K u^((-5 + δ) / 4) |v| |w|`. -/
theorem steady_level_normal_variation_of_gap (h : SteadyNoncollapsed3 g f kappa) {C : ℝ}
    (hCpos : 0 < C)
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    (hgap : LevelGap g f C p hcrit) {δ : ℝ} (hδ : 0 < δ) (hδ1 : δ < 1) :
    ∃ a K : ℝ, 0 ≤ K ∧ ∀ x : M, a ≤ shiftedPotential f p x →
      ∀ v w : TangentSpace (model 3) x,
        g.inner x (gradFun g (paperPotential f) x) v = 0 →
        g.inner x (gradFun g (paperPotential f) x) w = 0 →
        |2 * hessFun g (paperPotential f) x v w /
              g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) -
            g.inner x v w / shiftedPotential f p x| ≤
          K * shiftedPotential f p x ^ ((-5 + δ) / 4) *
            (Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w)) := by
  obtain ⟨a, K₁, K₂, ha, hK₁, hin⟩ := steady_umbilic_inputs_of_gap h hCpos hC hcrit hgap hδ hδ1
  refine ⟨a, 8 * K₁ / C ^ 2 + 2 * max K₂ 0 / C + 4, by positivity, fun x hx v w hv hw => ?_⟩
  obtain ⟨hmean, hRu, hround⟩ := hin x hx
  have hu1 : 1 ≤ shiftedPotential f p x := by linarith
  have hu0 : 0 < shiftedPotential f p x := by linarith
  obtain ⟨hP, hQ⟩ := rpow_compare_real hu1 (s := (-5 + δ) / 4) (by linarith)
  have hR0 := steady_scalar_positive h x
  have hR : metricScalarAt g x ≤ C / 2 := by
    have : 2 * C / shiftedPotential f p x ≤ C / 2 := by
      rw [div_le_div_iff₀ hu0 two_pos]
      nlinarith
    linarith
  have hN : g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) =
      C - metricScalarAt g x := by
    have := hC x
    linarith
  have hmean' : |metricScalarAt g x - C / shiftedPotential f p x| ≤
      max K₂ 0 * shiftedPotential f p x ^ ((-5 + δ) / 4) :=
    hmean.trans (mul_le_mul_of_nonneg_right (le_max_left _ _)
      (Real.rpow_nonneg hu0.le _))
  have hr := hround v w hv hw
  rw [hN] at hr
  rw [paperPotential_hessian g f h.steady x v w, hN]
  exact normal_variation_real hCpos hu1 hR0 hR hRu hP hQ hK₁ (le_max_right _ _) (Real.sqrt_nonneg _)
    (Real.sqrt_nonneg _) (abs_metric_inner_le g x v w) hr hmean'

/-- Corollary 2.14 of the paper, the principal curvatures of the levels: under `LevelGap`, for
`v, w` tangent to the level, `|D²F(v, w) / |∇F| - (√C / (2 u)) g(v, w)| ≤
K u^((-5 + δ) / 4) |v| |w|`; `D²F / |∇F|` is the second fundamental form of the level. -/
theorem steady_level_principal_curvatures_of_gap (h : SteadyNoncollapsed3 g f kappa) {C : ℝ}
    (hCpos : 0 < C)
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    (hgap : LevelGap g f C p hcrit) {δ : ℝ} (hδ : 0 < δ) (hδ1 : δ < 1) :
    ∃ a K : ℝ, 0 ≤ K ∧ ∀ x : M, a ≤ shiftedPotential f p x →
      ∀ v w : TangentSpace (model 3) x,
        g.inner x (gradFun g (paperPotential f) x) v = 0 →
        g.inner x (gradFun g (paperPotential f) x) w = 0 →
        |hessFun g (paperPotential f) x v w /
              Real.sqrt (g.inner x (gradFun g (paperPotential f) x)
                (gradFun g (paperPotential f) x)) -
            Real.sqrt C / (2 * shiftedPotential f p x) * g.inner x v w| ≤
          K * shiftedPotential f p x ^ ((-5 + δ) / 4) *
            (Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w)) := by
  obtain ⟨a, K₁, K₂, ha, hK₁, hin⟩ := steady_umbilic_inputs_of_gap h hCpos hC hcrit hgap hδ hδ1
  set K : ℝ := 8 * K₁ / C ^ 2 + 2 * max K₂ 0 / C + 4 with hK
  have hK0 : 0 ≤ K := by positivity
  refine ⟨a, Real.sqrt C / 2 * K + Real.sqrt C, by positivity, fun x hx v w hv hw => ?_⟩
  obtain ⟨hmean, hRu, hround⟩ := hin x hx
  have hu1 : 1 ≤ shiftedPotential f p x := by linarith
  have hu0 : 0 < shiftedPotential f p x := by linarith
  obtain ⟨hP, hQ⟩ := rpow_compare_real hu1 (s := (-5 + δ) / 4) (by linarith)
  have hR0 := steady_scalar_positive h x
  have hR : metricScalarAt g x ≤ C / 2 := by
    have : 2 * C / shiftedPotential f p x ≤ C / 2 := by
      rw [div_le_div_iff₀ hu0 two_pos]
      nlinarith
    linarith
  have hN : g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) =
      C - metricScalarAt g x := by
    have := hC x
    linarith
  have hmean' : |metricScalarAt g x - C / shiftedPotential f p x| ≤
      max K₂ 0 * shiftedPotential f p x ^ ((-5 + δ) / 4) :=
    hmean.trans (mul_le_mul_of_nonneg_right (le_max_left _ _)
      (Real.rpow_nonneg hu0.le _))
  have hr := hround v w hv hw
  rw [hN] at hr
  have hE := normal_variation_real hCpos hu1 hR0 hR hRu hP hQ hK₁ (le_max_right _ _) (Real.sqrt_nonneg _)
    (Real.sqrt_nonneg _) (abs_metric_inner_le g x v w) hr hmean'
  rw [← hK] at hE
  have h2 := principal_real hCpos hu1 hR0 hR hRu hQ (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)
    (abs_metric_inner_le g x v w) hE
  rw [paperPotential_hessian g f h.steady x v w, hN]
  calc _ ≤ _ := h2
    _ = (Real.sqrt C / 2 * K + Real.sqrt C) * shiftedPotential f p x ^ ((-5 + δ) / 4) *
          (Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w)) := by ring

/-- Corollary 2.14 of the paper, the Gauss curvature of the levels: under `LevelGap`, on the
high levels the Gauss curvature of the induced metric is `C / (2 u) + O(u^((-5 + δ) / 4))`. -/
theorem steady_level_gauss_curvature_of_gap (h : SteadyNoncollapsed3 g f kappa) {C : ℝ}
    (hCpos : 0 < C)
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    (hgap : LevelGap g f C p hcrit) {δ : ℝ} (hδ : 0 < δ) (hδ1 : δ < 1) :
    ∃ a K : ℝ, 0 ≤ K ∧ ∀ c : ℝ, a ≤ c →
      ∃ hreg : ∀ z : M, paperPotential f z = c →
          ¬ IsCriticalPointAt (model 3) (paperPotential f) z,
        letI := manifoldLevelSetChartedSpace (model 3) (paperPotential f) c
          (paperPotential f).contMDiff hreg
        letI := manifoldLevelSetIsManifold (model 3) (paperPotential f) c
          (paperPotential f).contMDiff hreg
        let G := regularLevelMetric (model 3) g (paperPotential f) c
          (paperPotential f).contMDiff hreg
        ∀ (x : LevelSetSpace (paperPotential f) c)
          (u v : TangentSpace 𝓘(ℝ, MorseModel 2) x),
          G.inner x u u = 1 → G.inner x v v = 1 → G.inner x u v = 0 →
          |metricRm04StandardAt G x u v v u - C / (2 * (c + 1 - paperPotential f p))| ≤
            K * (c + 1 - paperPotential f p) ^ ((-5 + δ) / 4) := by
  obtain ⟨a, K₁, K₂, ha, hK₁, hin⟩ := steady_umbilic_inputs_of_gap h hCpos hC hcrit hgap hδ hδ1
  obtain ⟨D, hD, aD, hcurv⟩ := steady_level_curvature_roundness h
  refine ⟨max aD (a + paperPotential f p), 4 * D * C ^ 2 + max K₂ 0 / 2, by positivity,
    fun c hc => ?_⟩
  obtain ⟨hreg, hk⟩ := hcurv c ((le_max_left _ _).trans hc)
  let := manifoldLevelSetChartedSpace (model 3) (paperPotential f) c
    (paperPotential f).contMDiff hreg
  let := manifoldLevelSetIsManifold (model 3) (paperPotential f) c
    (paperPotential f).contMDiff hreg
  refine ⟨hreg, fun x u v hu hv huv => ?_⟩
  have hk' := hk x u v hu hv huv
  have hx2 : paperPotential f x.1 = c := x.2
  have hux : shiftedPotential f p x.1 = c + 1 - paperPotential f p := by
    rw [shiftedPotential_apply, hx2]
    ring
  have hxa : a ≤ shiftedPotential f p x.1 := by
    rw [hux]
    have := (le_max_right aD (a + paperPotential f p)).trans hc
    linarith
  obtain ⟨hmean, hRu, -⟩ := hin x.1 hxa
  rw [hux] at hmean hRu hxa
  have hu1 : 1 ≤ c + 1 - paperPotential f p := by linarith
  have hu0 : 0 < c + 1 - paperPotential f p := by linarith
  obtain ⟨-, hQ⟩ := rpow_compare_real hu1 (s := (-5 + δ) / 4) (by linarith)
  have hR0 := steady_scalar_positive h x.1
  have hmean' : |metricScalarAt g x.1 - C / (c + 1 - paperPotential f p)| ≤
      max K₂ 0 * (c + 1 - paperPotential f p) ^ ((-5 + δ) / 4) :=
    hmean.trans (mul_le_mul_of_nonneg_right (le_max_left _ _)
      (Real.rpow_nonneg hu0.le _))
  have hR2 : metricScalarAt g x.1 ^ 2 ≤ 4 * C ^ 2 * (1 / (c + 1 - paperPotential f p) ^ 2) := by
    have h1 := pow_le_pow_left₀ hR0.le hRu 2
    calc metricScalarAt g x.1 ^ 2 ≤ (2 * C / (c + 1 - paperPotential f p)) ^ 2 := h1
      _ = 4 * C ^ 2 * (1 / (c + 1 - paperPotential f p) ^ 2) := by field_simp; ring
  have hsplit : metricRm04StandardAt
        (regularLevelMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg)
        x u v v u - C / (2 * (c + 1 - paperPotential f p)) =
      (metricRm04StandardAt
        (regularLevelMetric (model 3) g (paperPotential f) c (paperPotential f).contMDiff hreg)
        x u v v u - metricScalarAt g x.1 / 2) +
      (metricScalarAt g x.1 - C / (c + 1 - paperPotential f p)) / 2 := by
    field_simp
    ring
  rw [hsplit]
  refine (abs_add_le _ _).trans ?_
  rw [abs_div, abs_two]
  have hQ0 : 0 ≤ (c + 1 - paperPotential f p) ^ ((-5 + δ) / 4) := Real.rpow_nonneg hu0.le _
  have t1 : D * metricScalarAt g x.1 ^ 2 ≤
      4 * D * C ^ 2 * (c + 1 - paperPotential f p) ^ ((-5 + δ) / 4) := by
    calc D * metricScalarAt g x.1 ^ 2 ≤ D * (4 * C ^ 2 * (1 / (c + 1 - paperPotential f p) ^ 2)) :=
          mul_le_mul_of_nonneg_left hR2 hD.le
      _ = 4 * D * C ^ 2 * (1 / (c + 1 - paperPotential f p) ^ 2) := by ring
      _ ≤ 4 * D * C ^ 2 * (c + 1 - paperPotential f p) ^ ((-5 + δ) / 4) :=
          mul_le_mul_of_nonneg_left hQ (by positivity)
  have e : (4 * D * C ^ 2 + max K₂ 0 / 2) * (c + 1 - paperPotential f p) ^ ((-5 + δ) / 4) =
      4 * D * C ^ 2 * (c + 1 - paperPotential f p) ^ ((-5 + δ) / 4) +
        max K₂ 0 * (c + 1 - paperPotential f p) ^ ((-5 + δ) / 4) / 2 := by ring
  rw [e]
  have t2 : |metricScalarAt g x.1 - C / (c + 1 - paperPotential f p)| / 2 ≤
      max K₂ 0 * (c + 1 - paperPotential f p) ^ ((-5 + δ) / 4) / 2 :=
    div_le_div_of_nonneg_right hmean' (by norm_num)
  linarith

/-- The paper's `f R = 1 + O(r^(-1/4))`, up to `δ`: under `LevelGap`,
`|R u - C| ≤ K u^((-1 + δ) / 4)` on the high levels. -/
theorem steady_scalar_mul_potential_rate_of_gap (h : SteadyNoncollapsed3 g f kappa) {C : ℝ}
    (hCpos : 0 < C)
    (hC : ∀ x : M, metricScalarAt g x +
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) = C)
    {p : M}
    (hcrit : ∀ q : M, mfderiv (model 3) 𝓘(ℝ, ℝ) (paperPotential f : M → ℝ) q = 0 → q = p)
    (hgap : LevelGap g f C p hcrit) {δ : ℝ} (hδ : 0 < δ) (hδ1 : δ < 1) :
    ∃ a K : ℝ, ∀ x : M, a ≤ shiftedPotential f p x →
      |metricScalarAt g x * shiftedPotential f p x - C| ≤
        K * shiftedPotential f p x ^ ((-1 + δ) / 4) := by
  obtain ⟨a, K, h5⟩ := steady_scalar_pointwise_of_gap h hCpos hC hcrit hgap hδ hδ1
  refine ⟨max a 1, K, fun x hx => ?_⟩
  have hxa : a ≤ shiftedPotential f p x := (le_max_left _ _).trans hx
  have hu0 : 0 < shiftedPotential f p x := lt_of_lt_of_le one_pos ((le_max_right _ _).trans hx)
  have hb := h5 x hxa
  have e : metricScalarAt g x * shiftedPotential f p x - C =
      shiftedPotential f p x * (metricScalarAt g x - C / shiftedPotential f p x) := by
    field_simp
  have hpow : shiftedPotential f p x * shiftedPotential f p x ^ ((-5 + δ) / 4) =
      shiftedPotential f p x ^ ((-1 + δ) / 4) := by
    rw [show ((-1 + δ) / 4) = 1 + (-5 + δ) / 4 by ring, Real.rpow_add hu0, Real.rpow_one]
  rw [e, abs_mul, abs_of_pos hu0, ← hpow]
  calc shiftedPotential f p x * |metricScalarAt g x - C / shiftedPotential f p x|
      ≤ shiftedPotential f p x * (K * shiftedPotential f p x ^ ((-5 + δ) / 4)) :=
        mul_le_mul_of_nonneg_left hb hu0.le
    _ = K * (shiftedPotential f p x * shiftedPotential f p x ^ ((-5 + δ) / 4)) := by ring

end BryantVerification.Roundness