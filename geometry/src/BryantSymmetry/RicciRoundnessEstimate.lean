import BryantSymmetry.RicciLevelRoundness

/-! The roundness of the Ricci tensor on the levels of the potential, with the rate `u^(-3/2)`.

With `N = ∇F`, `s = |N|²` and `R` the scalar curvature the tensor
`s (2 Ric - R g) + R dF ⊗ dF` is bounded by `K u^(-3/2)` on every pair of vectors. On the
vectors tangent to a level this is `s |Ric(v, w) - (R/2) g(v, w)| ≤ K u^(-3/2) |v| |w|`:
the second fundamental form `Ric/|N|` of the level is umbilic up to `O(u^(-3/2))`, while its
size is of the order `u^(-1)`. -/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Roundness
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.Killing BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

/-! ### Real inequalities -/

/-- The tangential bound from the bound of the defect. -/
theorem tangential_real_bound {s Δ ρ γ K R σR σs a b η c : ℝ}
    (hs : 0 ≤ s) (hK : 0 ≤ K) (ha : 0 ≤ a) (hb : 0 ≤ b) (hR : 0 ≤ R) (hη : 0 ≤ η)
    (hσR0 : 0 ≤ σR) (hσRR : σR * σR = R) (hσRc : σR ≤ c)
    (hσsc : σs ≤ c)
    (hρ0 : 0 ≤ ρ) (hρ : 2 * ρ ≤ η * R ^ 2) (hγ : |γ| ≤ a * b)
    (hd : |s * Δ + ρ * γ| ≤ K * (R * σR) * (σs * a * b)) :
    s * |Δ| ≤ (K + η / 2) * c * (R * σR) * (a * b) := by
  have hab : 0 ≤ a * b := mul_nonneg ha hb
  have hRσ : 0 ≤ R * σR := mul_nonneg hR hσR0
  have h0 : s * |Δ| = |s * Δ| := by rw [abs_mul, abs_of_nonneg hs]
  have h1 : |s * Δ| ≤ |s * Δ + ρ * γ| + |ρ * γ| := by
    have h := abs_sub (s * Δ + ρ * γ) (ρ * γ)
    rwa [add_sub_cancel_right] at h
  have h2 : |ρ * γ| ≤ ρ * (a * b) := by
    rw [abs_mul, abs_of_nonneg hρ0]
    exact mul_le_mul_of_nonneg_left hγ hρ0
  have h3 : K * (R * σR) * (σs * a * b) ≤ K * c * (R * σR) * (a * b) := by
    have h := mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right hσsc hab)
      (mul_nonneg hK hRσ)
    calc K * (R * σR) * (σs * a * b) = K * (R * σR) * (σs * (a * b)) := by ring
      _ ≤ K * (R * σR) * (c * (a * b)) := h
      _ = K * c * (R * σR) * (a * b) := by ring
  have h4 : ρ * (a * b) ≤ η / 2 * c * (R * σR) * (a * b) := by
    have hR2 : R ^ 2 = R * σR * σR := by rw [pow_two, mul_assoc, hσRR]
    have h5 : R * σR * σR ≤ R * σR * c := mul_le_mul_of_nonneg_left hσRc hRσ
    have h6 : η * R ^ 2 ≤ η * (R * σR * c) := by
      rw [hR2]
      exact mul_le_mul_of_nonneg_left h5 hη
    have h7 : ρ ≤ η / 2 * c * (R * σR) := by linarith
    exact mul_le_mul_of_nonneg_right h7 hab
  calc s * |Δ| = |s * Δ| := h0
    _ ≤ |s * Δ + ρ * γ| + |ρ * γ| := h1
    _ ≤ K * (R * σR) * (σs * a * b) + ρ * (a * b) := add_le_add hd h2
    _ ≤ K * c * (R * σR) * (a * b) + η / 2 * c * (R * σR) * (a * b) := add_le_add h3 h4
    _ = (K + η / 2) * c * (R * σR) * (a * b) := by ring

/-- The bound on all vectors from the bounds on the tangential and on the normal parts. -/
theorem roundness_real_bound {s R ρ rv rw rvw γ nv nw α β Δ' rv' rw' a b a' b' τ K₁ K₂ Kρ c : ℝ}
    (hnv : nv = α * s) (hnw : nw = β * s)
    (hΔ' : Δ' = (rvw - β * rv - α * rw + α * β * ρ) - R / 2 * (γ - α * β * s))
    (hrv' : rv' = rv - α * ρ) (hrw' : rw' = rw - β * ρ)
    (hτ : 0 ≤ τ) (hK₁ : 0 ≤ K₁) (hK₂ : 0 ≤ K₂) (hc : 0 ≤ c)
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hb' : 0 ≤ b') (haa : a' ≤ a) (hbb : b' ≤ b)
    (h1 : s * |Δ'| ≤ K₁ * τ * (a' * b'))
    (h2 : |rv'| ≤ K₂ * τ * a') (h3 : |rw'| ≤ K₂ * τ * b')
    (hρ0 : 0 ≤ ρ) (hρ : ρ ≤ Kρ * τ)
    (hnva : |nv| ≤ c * a) (hnwb : |nw| ≤ c * b) (hαnw : |α * nw| ≤ a * b) (hs : 0 ≤ s) :
    |s * (2 * rvw - R * γ) + R * nv * nw| ≤
      (2 * K₁ + 4 * c * K₂ + 2 * Kρ) * τ * (a * b) := by
  have hid : s * (2 * rvw - R * γ) + R * nv * nw =
      2 * (s * Δ') + 2 * (nw * rv') + 2 * (nv * rw') + 2 * ((α * nw) * ρ) := by
    rw [hΔ', hrv', hrw', hnv, hnw]
    ring
  have hab : 0 ≤ a * b := mul_nonneg ha hb
  have t1 : |s * Δ'| ≤ K₁ * τ * (a * b) := by
    rw [abs_mul, abs_of_nonneg hs]
    exact h1.trans (mul_le_mul_of_nonneg_left (mul_le_mul haa hbb hb' ha)
      (mul_nonneg hK₁ hτ))
  have t2 : |nw * rv'| ≤ c * K₂ * τ * (a * b) := by
    rw [abs_mul]
    have h := mul_le_mul hnwb (h2.trans (mul_le_mul_of_nonneg_left haa (mul_nonneg hK₂ hτ)))
      (abs_nonneg _) (mul_nonneg hc hb)
    calc |nw| * |rv'| ≤ c * b * (K₂ * τ * a) := h
      _ = c * K₂ * τ * (a * b) := by ring
  have t3 : |nv * rw'| ≤ c * K₂ * τ * (a * b) := by
    rw [abs_mul]
    have h := mul_le_mul hnva (h3.trans (mul_le_mul_of_nonneg_left hbb (mul_nonneg hK₂ hτ)))
      (abs_nonneg _) (mul_nonneg hc ha)
    calc |nv| * |rw'| ≤ c * a * (K₂ * τ * b) := h
      _ = c * K₂ * τ * (a * b) := by ring
  have t4 : |(α * nw) * ρ| ≤ Kρ * τ * (a * b) := by
    rw [abs_mul, abs_of_nonneg hρ0]
    have h := mul_le_mul hαnw hρ hρ0 hab
    calc |α * nw| * ρ ≤ a * b * (Kρ * τ) := h
      _ = Kρ * τ * (a * b) := by ring
  rw [hid]
  have e2 : |2 * (s * Δ')| = 2 * |s * Δ'| := by rw [abs_mul, abs_of_pos (by norm_num : (0:ℝ) < 2)]
  have e3 : |2 * (nw * rv')| = 2 * |nw * rv'| := by
    rw [abs_mul, abs_of_pos (by norm_num : (0:ℝ) < 2)]
  have e4 : |2 * (nv * rw')| = 2 * |nv * rw'| := by
    rw [abs_mul, abs_of_pos (by norm_num : (0:ℝ) < 2)]
  have e5 : |2 * ((α * nw) * ρ)| = 2 * |(α * nw) * ρ| := by
    rw [abs_mul, abs_of_pos (by norm_num : (0:ℝ) < 2)]
  have tri := (abs_add_le (2 * (s * Δ') + 2 * (nw * rv') + 2 * (nv * rw'))
    (2 * ((α * nw) * ρ))).trans (add_le_add
      (abs_add_three (2 * (s * Δ')) (2 * (nw * rv')) (2 * (nv * rw'))) le_rfl)
  rw [e2, e3, e4, e5] at tri
  calc _ ≤ 2 * |s * Δ'| + 2 * |nw * rv'| + 2 * |nv * rw'| + 2 * |(α * nw) * ρ| := tri
    _ ≤ 2 * (K₁ * τ * (a * b)) + 2 * (c * K₂ * τ * (a * b)) + 2 * (c * K₂ * τ * (a * b)) +
        2 * (Kρ * τ * (a * b)) := by linarith
    _ = (2 * K₁ + 4 * c * K₂ + 2 * Kρ) * τ * (a * b) := by ring

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

/-! ### The metric on two vectors -/

omit [T2Space M] [SigmaCompactSpace M] in
theorem metric_self_nonneg (g : SmoothRiemannianMetric (model 3) M) (x : M)
    (v : TangentSpace (model 3) x) : 0 ≤ g.inner x v v := by
  rcases eq_or_ne v 0 with hv | hv
  · subst hv
    simp
  · exact (g.pos x v hv).le

omit [T2Space M] [SigmaCompactSpace M] in
/-- The inequality of Cauchy and Schwarz for the metric. -/
theorem metric_inner_sq_le (g : SmoothRiemannianMetric (model 3) M) (x : M)
    (a b : TangentSpace (model 3) x) :
    (g.inner x a b) ^ 2 ≤ g.inner x a a * g.inner x b b := by
  have hA := metric_self_nonneg g x a
  have hC := metric_self_nonneg g x b
  have key : ∀ t : ℝ, 0 ≤ g.inner x a a - 2 * t * g.inner x a b + t ^ 2 * g.inner x b b := by
    intro t
    have h := metric_self_nonneg g x (a - t • b)
    simp only [map_sub, map_smul, sub_apply, smul_apply, smul_eq_mul] at h
    rw [g.symm x b a] at h
    nlinarith [h]
  rcases hC.lt_or_eq with hpos | hzero
  · have h := key (g.inner x a b / g.inner x b b)
    have e : g.inner x a a - 2 * (g.inner x a b / g.inner x b b) * g.inner x a b +
        (g.inner x a b / g.inner x b b) ^ 2 * g.inner x b b =
        g.inner x a a - (g.inner x a b) ^ 2 / g.inner x b b := by
      field_simp
      ring
    rw [e, sub_nonneg, div_le_iff₀ hpos] at h
    exact h
  · rw [← hzero, mul_zero]
    have hB : g.inner x a b = 0 := by
      by_contra hne
      have h := key ((g.inner x a a + 1) / (2 * g.inner x a b))
      rw [← hzero, mul_zero, add_zero] at h
      have e : 2 * ((g.inner x a a + 1) / (2 * g.inner x a b)) * g.inner x a b =
          g.inner x a a + 1 := by
        field_simp
      rw [e] at h
      linarith
    rw [hB]
    norm_num

omit [T2Space M] [SigmaCompactSpace M] in
theorem abs_metric_inner_le (g : SmoothRiemannianMetric (model 3) M) (x : M)
    (a b : TangentSpace (model 3) x) :
    |g.inner x a b| ≤ Real.sqrt (g.inner x a a) * Real.sqrt (g.inner x b b) := by
  rw [← Real.sqrt_mul (metric_self_nonneg g x a)]
  exact Real.abs_le_sqrt (metric_inner_sq_le g x a b)

omit [T2Space M] [SigmaCompactSpace M] in
/-- The part of a vector orthogonal to a vector `N` is not longer than the vector. -/
theorem metric_tangential_part_le (g : SmoothRiemannianMetric (model 3) M) (x : M)
    (N v : TangentSpace (model 3) x) (hs : 0 < g.inner x N N) :
    g.inner x (v - (g.inner x N v / g.inner x N N) • N)
        (v - (g.inner x N v / g.inner x N N) • N) ≤ g.inner x v v := by
  have hsne := hs.ne'
  simp only [map_sub, map_smul, sub_apply, smul_apply, smul_eq_mul]
  rw [g.symm x v N]
  have hq : 0 ≤ (g.inner x N v) ^ 2 / g.inner x N N := div_nonneg (sq_nonneg _) hs.le
  have key : g.inner x v v - (g.inner x N v) ^ 2 / g.inner x N N ≤ g.inner x v v := by
    linarith
  convert key using 1
  field_simp
  ring

/-! ### The tangential part -/

/-- The Ricci tensor on the vectors orthogonal to `N = ∇F`:
`|N|² |Ric(v, w) - (R/2) g(v, w)| ≤ K R^(3/2) |v| |w|`. -/
theorem steady_ricci_tangential_scalar_bound (h : SteadyNoncollapsed3 g f kappa) :
    ∃ K : ℝ, 0 < K ∧ ∀ (x : M) (v w : TangentSpace (model 3) x),
      g.inner x (gradFun g (paperPotential f) x) v = 0 →
      g.inner x (gradFun g (paperPotential f) x) w = 0 →
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) *
          |ricciTensor g x v w - metricScalarAt g x / 2 * g.inner x v w| ≤
        K * (metricScalarAt g x * Real.sqrt (metricScalarAt g x)) *
          (Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w)) := by
  obtain ⟨C, hC, hid, _⟩ := steady_potential_gradient_energy h
  obtain ⟨η, hη, hRic⟩ := steady_scalar_time_control h
  obtain ⟨K₁, hK₁, hdef⟩ := steady_tangential_defect h
  refine ⟨(K₁ + η / 2) * Real.sqrt C, by positivity, fun x v w hv hw => ?_⟩
  have hR : 0 < metricScalarAt g x := steady_scalar_positive h x
  have hs0 := metric_self_nonneg g x (gradFun g (paperPotential f) x)
  have hsC : g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) ≤ C := by
    linarith [hid x]
  have hRC : metricScalarAt g x ≤ C := by linarith [hid x]
  exact tangential_real_bound hs0 hK₁.le (Real.sqrt_nonneg _) (Real.sqrt_nonneg _) hR.le
    (by linarith) (Real.sqrt_nonneg _) (Real.mul_self_sqrt hR.le) (Real.sqrt_le_sqrt hRC)
    (Real.sqrt_le_sqrt hsC) (hRic x).1 (hRic x).2
    (abs_metric_inner_le g x v w) (hdef x v w hv hw)

/-! ### The normal part -/

section Euclidean

attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

/-- The Ricci tensor with the gradient of the potential in one slot, in the Euclidean charts:
it is half of the differential of the scalar curvature. -/
theorem steady_three_ricci_gradient_bound (h : SteadyNoncollapsed3 g f kappa) :
    ∃ K : ℝ, 0 < K ∧ ∀ (x : M) (b : TangentSpace (𝓡 3) x),
      |ricciTensor (r17ThreeMetric g) x
          (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) b| ≤
        K * (metricScalarAt g x * Real.sqrt (metricScalarAt g x)) *
          Real.sqrt ((r17ThreeMetric g).inner x b b) := by
  obtain ⟨C₁, hC₁, hjet⟩ := exists_universal_mixed_jet_bound_unconditional 1 0
  refine ⟨9 * C₁, by positivity, fun x b => ?_⟩
  have hd := abs_scalarDifferential_le_of_universal hjet kappa
    (steadyPointed h x) (steady_three_kappa h x) (show (0 : ℝ) ≤ 0 from le_rfl) x b
  rw [scalarDifferential_eq_mfderiv_metricScalarAt, steadyPointed_metric_zero,
    steadyPointed_scalar] at hd
  have hi := gradientRicciSoliton_differential_scalar (steady_three_soliton h) x b
  rw [differential1FormFun_apply_eq_mvfderiv] at hi
  have hm : (show ℝ from mfderiv (𝓡 3) 𝓘(ℝ, ℝ)
      (fun y : M => metricScalarAt (r17ThreeMetric g) y) x b) =
      2 * ricciTensor (r17ThreeMetric g) x
        (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) b := hi
  rw [hm, abs_mul, abs_of_pos (by norm_num : (0:ℝ) < 2)] at hd
  have hnn : 0 ≤ |ricciTensor (r17ThreeMetric g) x
      (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) b| := abs_nonneg _
  calc |ricciTensor (r17ThreeMetric g) x
          (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) b|
      ≤ 2 * |ricciTensor (r17ThreeMetric g) x
          (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) b| := by linarith
    _ ≤ 9 * C₁ * metricScalarAt g x * Real.sqrt (metricScalarAt g x) *
          Real.sqrt ((r17ThreeMetric g).inner x b b) := hd
    _ = _ := by ring

/-- The Ricci tensor with `N = ∇F` in one slot: `|Ric(N, w)| ≤ K R^(3/2) |w|`. -/
theorem steady_ricci_gradient_scalar_bound (h : SteadyNoncollapsed3 g f kappa) :
    ∃ K : ℝ, 0 < K ∧ ∀ (x : M) (w : TangentSpace (model 3) x),
      |ricciTensor g x (gradFun g (paperPotential f) x) w| ≤
        K * (metricScalarAt g x * Real.sqrt (metricScalarAt g x)) *
          Real.sqrt (g.inner x w w) := by
  obtain ⟨K, hK, hbound⟩ := steady_three_ricci_gradient_bound h
  refine ⟨K, hK, fun x w => ?_⟩
  have hb := hbound x (r17EuclideanEquiv w)
  rw [r17_gradient_equiv] at hb
  simp only [r17_inner_equiv, r17_ricci_equiv, map_neg, neg_apply, abs_neg] at hb
  exact hb

end Euclidean

/-! ### All vectors -/

/-- The roundness of the Ricci tensor in terms of the scalar curvature: with `N = ∇F`
`| |N|² (2 Ric(v, w) - R g(v, w)) + R g(N, v) g(N, w) | ≤ K R^(3/2) |v| |w|`. -/
theorem steady_ricci_roundness_scalar_bound (h : SteadyNoncollapsed3 g f kappa) :
    ∃ K : ℝ, 0 < K ∧ ∀ (x : M) (v w : TangentSpace (model 3) x),
      |g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) *
            (2 * ricciTensor g x v w - metricScalarAt g x * g.inner x v w) +
          metricScalarAt g x * g.inner x (gradFun g (paperPotential f) x) v *
            g.inner x (gradFun g (paperPotential f) x) w| ≤
        K * (metricScalarAt g x * Real.sqrt (metricScalarAt g x)) *
          (Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w)) := by
  obtain ⟨C, hC, hid, _⟩ := steady_potential_gradient_energy h
  obtain ⟨η, hη, hRic⟩ := steady_scalar_time_control h
  obtain ⟨K₁, hK₁, htan⟩ := steady_ricci_tangential_scalar_bound h
  obtain ⟨K₂, hK₂, hnor⟩ := steady_ricci_gradient_scalar_bound h
  refine ⟨2 * K₁ + 4 * Real.sqrt C * K₂ + 2 * (η / 2 * Real.sqrt C), by positivity,
    fun x v w => ?_⟩
  have hR : 0 < metricScalarAt g x := steady_scalar_positive h x
  have hRC : metricScalarAt g x ≤ C := by
    linarith [hid x, metric_self_nonneg g x (gradFun g (paperPotential f) x)]
  have hτ : 0 ≤ metricScalarAt g x * Real.sqrt (metricScalarAt g x) :=
    mul_nonneg hR.le (Real.sqrt_nonneg _)
  have hs0 := metric_self_nonneg g x (gradFun g (paperPotential f) x)
  have hsC : g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) ≤ C := by
    linarith [hid x]
  rcases hs0.lt_or_eq with hspos | hszero
  · -- the tangential parts of the two vectors
    have hsne := hspos.ne'
    have hv' : g.inner x (gradFun g (paperPotential f) x)
        (v - (g.inner x (gradFun g (paperPotential f) x) v /
          g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x)) •
            gradFun g (paperPotential f) x) = 0 := by
      simp only [map_sub, map_smul, smul_eq_mul]
      field_simp
      ring
    have hw' : g.inner x (gradFun g (paperPotential f) x)
        (w - (g.inner x (gradFun g (paperPotential f) x) w /
          g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x)) •
            gradFun g (paperPotential f) x) = 0 := by
      simp only [map_sub, map_smul, smul_eq_mul]
      field_simp
      ring
    have hnormv := metric_tangential_part_le g x (gradFun g (paperPotential f) x) v hspos
    have hnormw := metric_tangential_part_le g x (gradFun g (paperPotential f) x) w hspos
    have h1 := htan x _ _ hv' hw'
    have h2 := hnor x (v - (g.inner x (gradFun g (paperPotential f) x) v /
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x)) •
        gradFun g (paperPotential f) x)
    have h3 := hnor x (w - (g.inner x (gradFun g (paperPotential f) x) w /
      g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x)) •
        gradFun g (paperPotential f) x)
    have hcv := abs_metric_inner_le g x (gradFun g (paperPotential f) x) v
    have hcw := abs_metric_inner_le g x (gradFun g (paperPotential f) x) w
    have hsqs : Real.sqrt (g.inner x (gradFun g (paperPotential f) x)
        (gradFun g (paperPotential f) x)) ≤ Real.sqrt C := Real.sqrt_le_sqrt hsC
    have hnva : |g.inner x (gradFun g (paperPotential f) x) v| ≤
        Real.sqrt C * Real.sqrt (g.inner x v v) :=
      hcv.trans (mul_le_mul_of_nonneg_right hsqs (Real.sqrt_nonneg _))
    have hnwb : |g.inner x (gradFun g (paperPotential f) x) w| ≤
        Real.sqrt C * Real.sqrt (g.inner x w w) :=
      hcw.trans (mul_le_mul_of_nonneg_right hsqs (Real.sqrt_nonneg _))
    have hαnw : |g.inner x (gradFun g (paperPotential f) x) v /
        g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) *
        g.inner x (gradFun g (paperPotential f) x) w| ≤
        Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w) := by
      rw [abs_mul, abs_div, abs_of_pos hspos, div_mul_eq_mul_div, div_le_iff₀ hspos]
      have hm := mul_le_mul hcv hcw (abs_nonneg _)
        (mul_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _))
      have hss := Real.mul_self_sqrt hs0
      calc |g.inner x (gradFun g (paperPotential f) x) v| *
            |g.inner x (gradFun g (paperPotential f) x) w|
          ≤ Real.sqrt (g.inner x (gradFun g (paperPotential f) x)
                (gradFun g (paperPotential f) x)) * Real.sqrt (g.inner x v v) *
              (Real.sqrt (g.inner x (gradFun g (paperPotential f) x)
                (gradFun g (paperPotential f) x)) * Real.sqrt (g.inner x w w)) := hm
        _ = Real.sqrt (g.inner x (gradFun g (paperPotential f) x)
                (gradFun g (paperPotential f) x)) *
              Real.sqrt (g.inner x (gradFun g (paperPotential f) x)
                (gradFun g (paperPotential f) x)) *
              (Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w)) := by ring
        _ = Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w) *
              g.inner x (gradFun g (paperPotential f) x)
                (gradFun g (paperPotential f) x) := by rw [hss]; ring
    have hρK : ricciTensor g x (gradFun g (paperPotential f) x)
        (gradFun g (paperPotential f) x) ≤
        η / 2 * Real.sqrt C * (metricScalarAt g x * Real.sqrt (metricScalarAt g x)) := by
      have hR2 : metricScalarAt g x ^ 2 =
          metricScalarAt g x * Real.sqrt (metricScalarAt g x) *
            Real.sqrt (metricScalarAt g x) := by
        rw [pow_two, mul_assoc, Real.mul_self_sqrt hR.le]
      have h5 : metricScalarAt g x * Real.sqrt (metricScalarAt g x) *
            Real.sqrt (metricScalarAt g x) ≤
          metricScalarAt g x * Real.sqrt (metricScalarAt g x) * Real.sqrt C :=
        mul_le_mul_of_nonneg_left (Real.sqrt_le_sqrt hRC) hτ
      have h6 : η * metricScalarAt g x ^ 2 ≤
          η * (metricScalarAt g x * Real.sqrt (metricScalarAt g x) * Real.sqrt C) := by
        rw [hR2]
        exact mul_le_mul_of_nonneg_left h5 (by linarith)
      linarith [(hRic x).2]
    refine roundness_real_bound (α := g.inner x (gradFun g (paperPotential f) x) v /
        g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x))
      (β := g.inner x (gradFun g (paperPotential f) x) w /
        g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x))
      (rv := ricciTensor g x (gradFun g (paperPotential f) x) v)
      (rw := ricciTensor g x (gradFun g (paperPotential f) x) w)
      (ρ := ricciTensor g x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x))
      (by field_simp) (by field_simp) ?_ ?_ ?_ hτ hK₁.le hK₂.le (Real.sqrt_nonneg C)
      (Real.sqrt_nonneg _) (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)
      (Real.sqrt_le_sqrt hnormv) (Real.sqrt_le_sqrt hnormw) h1 h2 h3 (hRic x).1 hρK
      hnva hnwb hαnw hs0
    · simp only [map_sub, map_smul, sub_apply, smul_apply, smul_eq_mul]
      rw [ricciTensor_symm g x v (gradFun g (paperPotential f) x),
        g.symm x v (gradFun g (paperPotential f) x)]
      field_simp
      ring
    · simp only [map_sub, map_smul, smul_eq_mul]
    · simp only [map_sub, map_smul, smul_eq_mul]
  · -- the critical point of the potential
    have hN : gradFun g (paperPotential f) x = 0 := by
      by_contra hne
      exact (g.pos x _ hne).ne' hszero.symm
    rw [hN]
    simp only [map_zero, zero_apply, zero_mul, mul_zero, add_zero, abs_zero]
    positivity

/-! ### In terms of the potential -/

/-- Brendle's roundness estimate for the Ricci tensor (Lemma 2.8 of the paper, zeroth
order): with `u` the shifted potential, `N = ∇F` and `R` the scalar curvature
`| |N|² (2 Ric(v, w) - R g(v, w)) + R g(N, v) g(N, w) | ≤ K u^(-3/2) |v| |w|`. -/
theorem steady_ricci_roundness (h : SteadyNoncollapsed3 g f kappa) :
    ∃ p : M, (∀ x : M, 1 ≤ shiftedPotential f p x) ∧ ∃ K : ℝ, 0 < K ∧
      ∀ (x : M) (v w : TangentSpace (model 3) x),
        |g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) *
              (2 * ricciTensor g x v w - metricScalarAt g x * g.inner x v w) +
            metricScalarAt g x * g.inner x (gradFun g (paperPotential f) x) v *
              g.inner x (gradFun g (paperPotential f) x) w| ≤
          K * (shiftedPotential f p x) ^ (-(3 / 2 : ℝ)) *
            (Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w)) := by
  obtain ⟨p, a, B, _ha, hB, hu, hb⟩ := steady_scalar_potential_comparison h
  obtain ⟨K, hK, hbound⟩ := steady_ricci_roundness_scalar_bound h
  refine ⟨p, hu, K * B ^ (3 / 2 : ℝ), by positivity, fun x v w => ?_⟩
  have hux : 0 < shiftedPotential f p x := lt_of_lt_of_le zero_lt_one (hu x)
  have hp := Real.rpow_le_rpow (steady_scalar_positive h x).le (hb x).2
    (by norm_num : (0 : ℝ) ≤ 3 / 2)
  have heq : (B / shiftedPotential f p x) ^ (3 / 2 : ℝ) =
      B ^ (3 / 2 : ℝ) * (shiftedPotential f p x) ^ (-(3 / 2 : ℝ)) := by
    rw [Real.div_rpow hB.le hux.le, div_eq_mul_inv, Real.rpow_neg hux.le]
  have hpow : (metricScalarAt g x) ^ (3 / 2 : ℝ) =
      metricScalarAt g x * Real.sqrt (metricScalarAt g x) := by
    rw [show (3 / 2 : ℝ) = 1 + 1 / 2 by norm_num,
      Real.rpow_add (steady_scalar_positive h x), Real.rpow_one, ← Real.sqrt_eq_rpow]
  rw [heq, hpow] at hp
  have hnn : 0 ≤ Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w) :=
    mul_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)
  calc _ ≤ K * (metricScalarAt g x * Real.sqrt (metricScalarAt g x)) *
        (Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w)) := hbound x v w
    _ ≤ K * (B ^ (3 / 2 : ℝ) * (shiftedPotential f p x) ^ (-(3 / 2 : ℝ))) *
        (Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w)) :=
      mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hp hK.le) hnn
    _ = _ := by ring

/-- On the tangent planes of the levels: for `v, w` orthogonal to `N = ∇F`
`|N|² |Ric(v, w) - (R/2) g(v, w)| ≤ K u^(-3/2) |v| |w|`. -/
theorem steady_ricci_tangential_roundness (h : SteadyNoncollapsed3 g f kappa) :
    ∃ p : M, (∀ x : M, 1 ≤ shiftedPotential f p x) ∧ ∃ K : ℝ, 0 < K ∧
      ∀ (x : M) (v w : TangentSpace (model 3) x),
        g.inner x (gradFun g (paperPotential f) x) v = 0 →
        g.inner x (gradFun g (paperPotential f) x) w = 0 →
        g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) *
            |ricciTensor g x v w - metricScalarAt g x / 2 * g.inner x v w| ≤
          K * (shiftedPotential f p x) ^ (-(3 / 2 : ℝ)) *
            (Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w)) := by
  obtain ⟨p, hu, K, hK, hbound⟩ := steady_ricci_roundness h
  refine ⟨p, hu, K, hK, fun x v w hv hw => ?_⟩
  have hb := hbound x v w
  simp only [hv, hw, mul_zero, add_zero] at hb
  have hs0 := metric_self_nonneg g x (gradFun g (paperPotential f) x)
  have e : g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) *
      (2 * ricciTensor g x v w - metricScalarAt g x * g.inner x v w) =
      2 * (g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) *
        (ricciTensor g x v w - metricScalarAt g x / 2 * g.inner x v w)) := by ring
  rw [e, abs_mul, abs_of_pos (by norm_num : (0:ℝ) < 2), abs_mul, abs_of_nonneg hs0] at hb
  have hnn : 0 ≤ g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) *
      |ricciTensor g x v w - metricScalarAt g x / 2 * g.inner x v w| :=
    mul_nonneg hs0 (abs_nonneg _)
  linarith

/-- The Ricci tensor with `N = ∇F` in one slot: `|Ric(N, w)| ≤ K u^(-3/2) |w|`. -/
theorem steady_ricci_gradient_bound (h : SteadyNoncollapsed3 g f kappa) :
    ∃ p : M, (∀ x : M, 1 ≤ shiftedPotential f p x) ∧ ∃ K : ℝ, 0 < K ∧
      ∀ (x : M) (w : TangentSpace (model 3) x),
        |ricciTensor g x (gradFun g (paperPotential f) x) w| ≤
          K * (shiftedPotential f p x) ^ (-(3 / 2 : ℝ)) * Real.sqrt (g.inner x w w) := by
  obtain ⟨p, a, B, _ha, hB, hu, hb⟩ := steady_scalar_potential_comparison h
  obtain ⟨K, hK, hbound⟩ := steady_ricci_gradient_scalar_bound h
  refine ⟨p, hu, K * B ^ (3 / 2 : ℝ), by positivity, fun x w => ?_⟩
  have hux : 0 < shiftedPotential f p x := lt_of_lt_of_le zero_lt_one (hu x)
  have hp := Real.rpow_le_rpow (steady_scalar_positive h x).le (hb x).2
    (by norm_num : (0 : ℝ) ≤ 3 / 2)
  have heq : (B / shiftedPotential f p x) ^ (3 / 2 : ℝ) =
      B ^ (3 / 2 : ℝ) * (shiftedPotential f p x) ^ (-(3 / 2 : ℝ)) := by
    rw [Real.div_rpow hB.le hux.le, div_eq_mul_inv, Real.rpow_neg hux.le]
  have hpow : (metricScalarAt g x) ^ (3 / 2 : ℝ) =
      metricScalarAt g x * Real.sqrt (metricScalarAt g x) := by
    rw [show (3 / 2 : ℝ) = 1 + 1 / 2 by norm_num,
      Real.rpow_add (steady_scalar_positive h x), Real.rpow_one, ← Real.sqrt_eq_rpow]
  rw [heq, hpow] at hp
  calc _ ≤ K * (metricScalarAt g x * Real.sqrt (metricScalarAt g x)) *
        Real.sqrt (g.inner x w w) := hbound x w
    _ ≤ K * (B ^ (3 / 2 : ℝ) * (shiftedPotential f p x) ^ (-(3 / 2 : ℝ))) *
        Real.sqrt (g.inner x w w) :=
      mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hp hK.le) (Real.sqrt_nonneg _)
    _ = _ := by ring

end BryantVerification.Roundness
