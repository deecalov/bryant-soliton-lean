import BryantSymmetry.SteadyLevelSequence
import BryantSymmetry.ScaleImprovementBound
import BryantSymmetry.Noncompact
import BryantSymmetry.ProperPotential

/-! The scale improvement for the deviation on the levels of the potential.

Let `u` be the shifted potential of the soliton and, for a field `V`,

    A_V(ρ) = inf_ℓ sup_{u = ρ} |V - ℓ ∇F|

the deviation on the level `{u = ρ}` (`levelVectorDeviation`). For every `B ≥ 0` there are
`τ ∈ (0, 1)` and `ρ₀` such that for every `ρ ≥ ρ₀` and every field `V` whose drift is at most
`B u^{-9/16}` on the sublevel `{u ≤ ρ}`,

    2 τ^{-15/32} A_V(τ ρ) ≤ A_V(ρ) + ρ^{15/32}

(`steady_scale_improvement`). With the accepted iteration lemma this gives the bound
`A_V(r) ≤ max 1 (D τ^{-15/32}) r^{15/32}` on `[r₀, R]` from a crude bound `A_V ≤ D R^a`,
`a ≤ 15/32`, uniformly in the sublevel `{u ≤ R}` (`steady_level_deviation_power_bound`).

The proof is by contradiction. A sequence of counterexamples gives sublevels `{u ≤ ρ_m}`,
`ρ_m → ∞`, and fields; after subtracting an almost optimal multiple of the gradient the
barrier bounds the fields on the sublevels by `C₁ (A(ρ_m) + ρ_m^{15/32})`. With base points on
the levels `{u = ρ_m / N}`, `N = 2 + C₀ λ / a`, `steady_level_estimate_along_sequence` bounds
the deviation on the level `{u = 2 ρ_m / N}` by `√(K_c / λ)` times the same quantity, and `λ`
is chosen so large that `2 (N/2)^{15/32} √(K_c / λ) ≤ 1`. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Metric
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.EternalFlow
open BryantVerification.Killing BryantVerification.CylinderVector
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

/-- The choice of the window: `2 (N/2)^{15/32} √(K_c/λ) ≤ 1` for a large `λ`,
`N = 2 + C₀ λ / a`. -/
theorem exists_scale_lam {a C₀ Kc lam₀ : ℝ} (ha : 0 < a) (hC₀ : 0 < C₀) (hKc : 0 ≤ Kc) :
    ∃ lam : ℝ, lam₀ ≤ lam ∧ 1 < lam ∧
      2 * ((2 + C₀*lam/a)/2)^(15/32:ℝ) * Real.sqrt (Kc/lam) ≤ 1 := by
  obtain ⟨c₁, hc₁def⟩ : ∃ c₁ : ℝ, c₁ = 1 + C₀/(2*a) := ⟨_, rfl⟩
  have hc₁ : 1 ≤ c₁ := by
    rw [hc₁def]
    have : 0 < C₀/(2*a) := by positivity
    linarith
  obtain ⟨G, hGdef⟩ : ∃ G : ℝ, G = 4*Kc := ⟨_, rfl⟩
  have hG : 0 ≤ G := by
    rw [hGdef]
    exact mul_nonneg (by norm_num) hKc
  obtain ⟨lam, hlamdef⟩ : ∃ lam : ℝ, lam = max (max lam₀ 2) ((G*c₁+1)^16) := ⟨_, rfl⟩
  have h1 : lam₀ ≤ lam := by
    rw [hlamdef]
    exact (le_max_left _ _).trans (le_max_left _ _)
  have h2 : 2 ≤ lam := by
    rw [hlamdef]
    exact (le_max_right _ _).trans (le_max_left _ _)
  have h3 : (G*c₁+1)^16 ≤ lam := by
    rw [hlamdef]
    exact le_max_right _ _
  have hlam0 : 0 < lam := by linarith
  refine ⟨lam, h1, by linarith, ?_⟩
  obtain ⟨N2, hN2def⟩ : ∃ N2 : ℝ, N2 = (2 + C₀*lam/a)/2 := ⟨_, rfl⟩
  have hN2pos : 0 < N2 := by
    rw [hN2def]
    positivity
  have hN2le : N2 ≤ c₁*lam := by
    have e : N2 = 1 + C₀/(2*a)*lam := by
      rw [hN2def]
      ring
    have e' : c₁*lam = lam + C₀/(2*a)*lam := by
      rw [hc₁def]
      ring
    rw [e, e']
    linarith
  have hGc : 0 ≤ G*c₁ + 1 := add_nonneg (mul_nonneg hG (by linarith)) zero_le_one
  have hroot : G*c₁ + 1 ≤ lam^(1/16:ℝ) := by
    have h4 := Real.rpow_le_rpow (pow_nonneg hGc 16) h3 (by norm_num : (0:ℝ) ≤ 1/16)
    have h5 : ((G*c₁+1)^16)^(1/16:ℝ) = G*c₁+1 := by
      rw [← Real.rpow_natCast, ← Real.rpow_mul hGc]
      norm_num
    rwa [h5] at h4
  have hmain : G * N2^(15/16:ℝ) ≤ lam := by
    have h6 : N2^(15/16:ℝ) ≤ (c₁*lam)^(15/16:ℝ) :=
      Real.rpow_le_rpow hN2pos.le hN2le (by norm_num)
    have h7 : (c₁*lam)^(15/16:ℝ) = c₁^(15/16:ℝ) * lam^(15/16:ℝ) :=
      Real.mul_rpow (by linarith) hlam0.le
    have h8 : c₁^(15/16:ℝ) ≤ c₁ := by
      have h := Real.rpow_le_rpow_of_exponent_le hc₁ (by norm_num : (15/16:ℝ) ≤ 1)
      rwa [Real.rpow_one] at h
    have h9 : 0 ≤ lam^(15/16:ℝ) := Real.rpow_nonneg hlam0.le _
    have h10 : lam^(1/16:ℝ) * lam^(15/16:ℝ) = lam := by
      rw [← Real.rpow_add hlam0]
      norm_num
    calc G * N2^(15/16:ℝ) ≤ G * (c₁^(15/16:ℝ) * lam^(15/16:ℝ)) :=
          mul_le_mul_of_nonneg_left (h6.trans h7.le) hG
      _ ≤ G * (c₁ * lam^(15/16:ℝ)) :=
          mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right h8 h9) hG
      _ = (G*c₁) * lam^(15/16:ℝ) := by ring
      _ ≤ lam^(1/16:ℝ) * lam^(15/16:ℝ) := mul_le_mul_of_nonneg_right (by linarith) h9
      _ = lam := h10
  rw [← hN2def]
  have hy0 : 0 ≤ 2 * N2^(15/32:ℝ) * Real.sqrt (Kc/lam) :=
    mul_nonneg (mul_nonneg (by norm_num) (Real.rpow_nonneg hN2pos.le _)) (Real.sqrt_nonneg _)
  have hsq : (2 * N2^(15/32:ℝ) * Real.sqrt (Kc/lam)) * (2 * N2^(15/32:ℝ) * Real.sqrt (Kc/lam)) ≤
      1 := by
    have e1 : N2^(15/32:ℝ) * N2^(15/32:ℝ) = N2^(15/16:ℝ) := by
      rw [← Real.rpow_add hN2pos]
      norm_num
    have e2 : Real.sqrt (Kc/lam) * Real.sqrt (Kc/lam) = Kc/lam :=
      Real.mul_self_sqrt (div_nonneg hKc hlam0.le)
    have e3 : (2 * N2^(15/32:ℝ) * Real.sqrt (Kc/lam)) * (2 * N2^(15/32:ℝ) * Real.sqrt (Kc/lam)) =
        G * N2^(15/16:ℝ) / lam := by
      calc (2 * N2^(15/32:ℝ) * Real.sqrt (Kc/lam)) * (2 * N2^(15/32:ℝ) * Real.sqrt (Kc/lam))
          = 4 * (N2^(15/32:ℝ) * N2^(15/32:ℝ)) * (Real.sqrt (Kc/lam) * Real.sqrt (Kc/lam)) := by
            ring
        _ = 4 * N2^(15/16:ℝ) * (Kc/lam) := by rw [e1, e2]
        _ = G * N2^(15/16:ℝ) / lam := by
            rw [hGdef]
            ring
    rw [e3]
    exact (div_le_one hlam0).mpr hmain
  refine le_of_not_gt (fun hc => ?_)
  have h11 := mul_self_lt_mul_self (zero_le_one' ℝ) hc
  linarith

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

omit [T2Space M] [SigmaCompactSpace M] in
/-- The deviation on a level is nonnegative. -/
theorem levelVectorDeviation_nonneg (V : SmoothVectorField M) (s : ℝ) :
    0 ≤ levelVectorDeviation g f V s :=
  Real.sInf_nonneg (fun _ hA => hA.1)

/-- **Every level of the shifted potential above one is nonempty.** -/
theorem steady_exists_level (h : SteadyNoncollapsed3 g f κ) (p₀ : M) {v : ℝ} (hv : 1 ≤ v) :
    ∃ y : M, shiftedPotential f p₀ y = v := by
  have : NoncompactSpace M := steady_noncompact h
  have : ConnectedSpace M := h.connected
  have hp₀ : shiftedPotential f p₀ p₀ = 1 := by
    change paperPotential f p₀ + (1 - paperPotential f p₀) = 1
    ring
  have hcont : Continuous (shiftedPotential f p₀) :=
    (shiftedPotential f p₀).contMDiff.continuous
  obtain ⟨y₁, hy₁⟩ := ((steady_potential_tendsto_cocompact_atTop h).eventually
    (eventually_ge_atTop (v - (1 - paperPotential f p₀)))).exists
  have hy₁' : v ≤ shiftedPotential f p₀ y₁ := by
    change v ≤ paperPotential f y₁ + (1 - paperPotential f p₀)
    linarith
  exact intermediate_value_univ p₀ y₁ hcont
    (show v ∈ Icc (shiftedPotential f p₀ p₀) (shiftedPotential f p₀ y₁) from
      ⟨by rw [hp₀]; exact hv, hy₁'⟩)

/-- **The scale improvement for the deviation on the levels of the potential.** -/
theorem steady_scale_improvement (h : SteadyNoncollapsed3 g f κ) :
    ∃ p₀ : M, (∀ x : M, 1 ≤ shiftedPotential f p₀ x) ∧ ∀ B : ℝ, 0 ≤ B →
      ∃ τ : ℝ, 0 < τ ∧ τ < 1 ∧ ∃ ρ₀ : ℝ, ∀ ρ : ℝ, ρ₀ ≤ ρ → ∀ V : SmoothVectorField M,
        (∀ q : M, shiftedPotential f p₀ q ≤ ρ →
          Real.sqrt (g.inner q (vectorDrift g f V q) (vectorDrift g f V q)) ≤
            B * (shiftedPotential f p₀ q)^(-(9/16:ℝ))) →
        2 * τ^(-(15/32:ℝ)) * levelVectorDeviation g f V (τ*ρ - (1 - paperPotential f p₀)) ≤
          levelVectorDeviation g f V (ρ - (1 - paperPotential f p₀)) + ρ^(15/32:ℝ) := by
  obtain ⟨p₀, Cb, a, b, hCb, ha, hb, hu, hcmp, hbar⟩ := steady_barrier_data h
  obtain ⟨C₀, hC₀, hid⟩ := hamilton_constant_positive h
  refine ⟨p₀, hu, fun B hB => ?_⟩
  -- the constants
  obtain ⟨β, hβdef⟩ : ∃ β : ℝ, β = B/((7/16:ℝ)^2*Cb) := ⟨_, rfl⟩
  have hβ : 0 ≤ β := by
    rw [hβdef]
    exact div_nonneg hB (by positivity)
  have hK := weakWindowConstant_nonneg
  have hdiv_2b : 0 < 2*b/C₀ := div_pos (by linarith) hC₀
  obtain ⟨Kc, hKcdef⟩ : ∃ Kc : ℝ,
      Kc = 2*weakWindowConstant*(1+β)^2*(1 + 2*b/C₀) + 1 := ⟨_, rfl⟩
  have hKc : 0 ≤ Kc := by
    rw [hKcdef]
    have : 0 ≤ 2*weakWindowConstant*(1+β)^2*(1 + 2*b/C₀) :=
      mul_nonneg (mul_nonneg (mul_nonneg (by norm_num) hK) (sq_nonneg _)) (by linarith)
    linarith
  obtain ⟨lam, hlam₀, hlam1, hlamK⟩ :=
    exists_scale_lam (lam₀ := max (2 + 4*b/C₀) (1/C₀)) ha hC₀ hKc
  have hlamt : 2 + 4*b/C₀ ≤ lam := (le_max_left _ _).trans hlam₀
  have hlamC : 1/C₀ ≤ lam := (le_max_right _ _).trans hlam₀
  have hlam0 : 0 < lam := by linarith
  obtain ⟨N, hNdef⟩ : ∃ N : ℝ, N = 2 + C₀*lam/a := ⟨_, rfl⟩
  rw [← hNdef] at hlamK
  have hN2 : 2 < N := by
    rw [hNdef]
    have : 0 < C₀*lam/a := by positivity
    linarith
  have hN0 : 0 < N := by linarith
  have haN : 1 ≤ a*N := by
    have h1 : 1 ≤ lam*C₀ := (div_le_iff₀ hC₀).mp hlamC
    have e0 : a * (C₀*lam/a) = C₀*lam := by
      field_simp
    have e : a*N = 2*a + C₀*lam := by
      rw [hNdef, mul_add, e0]
      ring
    rw [e]
    linarith
  refine ⟨2/N, by positivity, by rw [div_lt_one hN0]; exact hN2, ?_⟩
  by_contra hneg
  have hneg' : ∀ ρ₀ : ℝ, ∃ ρ : ℝ, ρ₀ ≤ ρ ∧ ∃ V : SmoothVectorField M,
      (∀ q : M, shiftedPotential f p₀ q ≤ ρ →
        Real.sqrt (g.inner q (vectorDrift g f V q) (vectorDrift g f V q)) ≤
          B * (shiftedPotential f p₀ q)^(-(9/16:ℝ))) ∧
      levelVectorDeviation g f V (ρ - (1 - paperPotential f p₀)) + ρ^(15/32:ℝ) <
        2 * (2/N)^(-(15/32:ℝ)) *
          levelVectorDeviation g f V (2/N*ρ - (1 - paperPotential f p₀)) := by
    intro ρ₀
    by_contra hc
    refine hneg ⟨ρ₀, fun ρ hρ V hV => ?_⟩
    by_contra hc2
    exact hc ⟨ρ, hρ, V, hV, not_le.mp hc2⟩
  choose ρs hρs Vs hVs hbad using fun m : ℕ => hneg' ((m:ℝ) + 2*N)
  have hρN : ∀ m, N ≤ ρs m := fun m => by
    have h1 := hρs m
    have h2 : (0:ℝ) ≤ m := Nat.cast_nonneg m
    linarith
  have hρ1 : ∀ m, 1 ≤ ρs m := fun m => by
    have := hρN m
    linarith
  have hρpos : ∀ m, 0 < ρs m := fun m => lt_of_lt_of_le one_pos (hρ1 m)
  -- the base points
  choose xs hxs using fun m : ℕ => steady_exists_level h p₀ (v := ρs m / N)
    ((le_div_iff₀ hN0).mpr (by rw [one_mul]; exact hρN m))
  have hx : Tendsto (fun m => shiftedPotential f p₀ (xs m)) atTop atTop := by
    refine tendsto_atTop_mono (fun m => ?_)
      (tendsto_natCast_atTop_atTop.atTop_div_const hN0)
    rw [hxs]
    exact div_le_div_of_nonneg_right (by linarith [hρs m]) hN0.le
  have hρ : ∀ m, ρs m = (2 + C₀*lam/a) * shiftedPotential f p₀ (xs m) := fun m => by
    rw [hxs, ← hNdef]
    field_simp
  -- the gauges, the fields and the normalizations
  choose ells hells using fun m : ℕ => exists_level_gauge h (Vs m)
    (ρs m - (1 - paperPotential f p₀)) (δ := (ρs m)^(15/32:ℝ))
    (Real.rpow_pos_of_pos (hρpos m) _)
  obtain ⟨V', hV'⟩ : ∃ V' : ℕ → SmoothVectorField M,
      ∀ m, V' m = Vs m - ells m • potentialGradientSection g f := ⟨_, fun _ => rfl⟩
  obtain ⟨d, hd⟩ : ∃ d : ℕ → ℝ, ∀ m,
      d m = levelVectorDeviation g f (Vs m) (ρs m - (1 - paperPotential f p₀)) +
        (ρs m)^(15/32:ℝ) := ⟨_, fun _ => rfl⟩
  have hdρ : ∀ m, (ρs m)^(15/32:ℝ) ≤ d m := fun m => by
    rw [hd]
    have := levelVectorDeviation_nonneg (g := g) (f := f) (Vs m)
      (ρs m - (1 - paperPotential f p₀))
    linarith
  have hd0 : ∀ m, 0 ≤ d m := fun m =>
    (Real.rpow_nonneg (hρpos m).le _).trans (hdρ m)
  have hdr : ∀ m, ((metricScalarAt g (xs m))⁻¹)^(15/32:ℝ) ≤ d m := fun m => by
    have hr : 0 < (metricScalarAt g (xs m))⁻¹ := inv_pos.mpr (steady_scalar_positive h _)
    have h1 := (scale_potential_comparison h p₀ hcmp hu (xs m)).1
    rw [hxs] at h1
    have h2 : (metricScalarAt g (xs m))⁻¹ * a * N ≤ ρs m := (le_div_iff₀ hN0).mp h1
    have h3 : (metricScalarAt g (xs m))⁻¹ ≤ ρs m := by
      have h4 : (metricScalarAt g (xs m))⁻¹ * 1 ≤ (metricScalarAt g (xs m))⁻¹ * (a*N) :=
        mul_le_mul_of_nonneg_left haN hr.le
      rw [mul_one, ← mul_assoc] at h4
      exact h4.trans h2
    exact (Real.rpow_le_rpow hr.le h3 (by norm_num)).trans (hdρ m)
  have hdrift : ∀ m (q : M), shiftedPotential f p₀ q ≤ ρs m →
      Real.sqrt (g.inner q (vectorDrift g f (V' m) q) (vectorDrift g f (V' m) q)) ≤
        B*(shiftedPotential f p₀ q)^(-(9/16:ℝ)) := fun m q hq => by
    rw [hV', vectorDrift_sub_potentialGradient g f h.steady (Vs m) (ells m) q]
    exact hVs m q hq
  have hbound : ∀ m (q : M), shiftedPotential f p₀ q ≤ ρs m →
      metricFieldNorm g (V' m) q ≤ (1+β) * d m := fun m q hq => by
    have hQ' : ∀ x, shiftedPotential f p₀ x ≤ ρs m →
        Real.sqrt (g.inner x (vectorDrift g f (V' m) x) (vectorDrift g f (V' m) x)) ≤
          B * (shiftedPotential f p₀ x) ^ ((7/16:ℝ) - 1) := fun x hx => by
      have e : (7/16:ℝ) - 1 = -(9/16) := by norm_num
      rw [e]
      exact hdrift m x hx
    have hb' : ∀ x, shiftedPotential f p₀ x = ρs m →
        Real.sqrt (g.inner x (V' m x) (V' m x)) ≤ d m := fun x hx => by
      have hF : paperPotential f x = ρs m - (1 - paperPotential f p₀) := by
        have h1 : paperPotential f x + (1 - paperPotential f p₀) = ρs m := hx
        linarith
      have h2 := hells m x hF
      rw [← hV' m, ← hd m] at h2
      exact h2
    have h3 := hbar (ρs m) (7/16) (d m) B (hρ1 m) (by norm_num) (by norm_num) hB (V' m)
      hQ' hb' q hq
    rw [← hβdef] at h3
    have h4 : 0 ≤ (shiftedPotential f p₀ q)^(7/16:ℝ) :=
      Real.rpow_nonneg (zero_le_one.trans (hu q)) _
    have h5 : (ρs m)^(7/16:ℝ) ≤ (ρs m)^(15/32:ℝ) :=
      Real.rpow_le_rpow_of_exponent_le (hρ1 m) (by norm_num)
    have h6 : β * ((ρs m)^(7/16:ℝ) - (shiftedPotential f p₀ q)^(7/16:ℝ)) ≤ β * d m :=
      mul_le_mul_of_nonneg_left (by linarith [hdρ m]) hβ
    have e2 : (1+β) * d m = d m + β * d m := by ring
    rw [e2]
    exact h3.trans (by linarith)
  -- the estimate along the sequence
  obtain ⟨m, hm⟩ := steady_level_estimate_along_sequence h p₀ ha hb hC₀ hcmp hu hid hlam1 hlamt
    hB xs V' d ρs hx hρ hdrift hbound hdr
  rw [hV', levelVectorDeviation_sub_gradient, hxs m, ← hKcdef] at hm
  have hlev : 2 * (ρs m / N) - (1 - paperPotential f p₀) =
      2/N * ρs m - (1 - paperPotential f p₀) := by ring
  rw [hlev] at hm
  have hτpow : (2/N)^(-(15/32:ℝ)) = (N/2)^(15/32:ℝ) := by
    rw [Real.rpow_neg (by positivity), ← Real.inv_rpow (by positivity), inv_div]
  have hb := hbad m
  rw [hτpow, ← hd m] at hb
  have hpow0 : 0 ≤ (N/2)^(15/32:ℝ) := Real.rpow_nonneg (by positivity) _
  have h1 : 2 * (N/2)^(15/32:ℝ) *
      levelVectorDeviation g f (Vs m) (2/N * ρs m - (1 - paperPotential f p₀)) ≤ d m := by
    calc 2 * (N/2)^(15/32:ℝ) *
          levelVectorDeviation g f (Vs m) (2/N * ρs m - (1 - paperPotential f p₀))
        ≤ 2 * (N/2)^(15/32:ℝ) * (Real.sqrt (Kc/lam) * d m) :=
          mul_le_mul_of_nonneg_left hm (mul_nonneg (by norm_num) hpow0)
      _ = (2 * (N/2)^(15/32:ℝ) * Real.sqrt (Kc/lam)) * d m := by ring
      _ ≤ 1 * d m := mul_le_mul_of_nonneg_right hlamK (hd0 m)
      _ = d m := one_mul _
  linarith

/-- **The power bound of the deviation on the levels**, uniform in the sublevel: the scale
improvement and the accepted iteration lemma. -/
theorem steady_level_deviation_power_bound (h : SteadyNoncollapsed3 g f κ) :
    ∃ p₀ : M, (∀ x : M, 1 ≤ shiftedPotential f p₀ x) ∧ ∀ B : ℝ, 0 ≤ B →
      ∃ τ : ℝ, 0 < τ ∧ τ < 1 ∧ ∃ r₀ : ℝ, 0 < r₀ ∧ ∀ R : ℝ, r₀ ≤ R → 1 ≤ R →
        ∀ V : SmoothVectorField M,
        (∀ q : M, shiftedPotential f p₀ q ≤ R →
          Real.sqrt (g.inner q (vectorDrift g f V q) (vectorDrift g f V q)) ≤
            B * (shiftedPotential f p₀ q)^(-(9/16:ℝ))) →
        ∀ (D a' : ℝ), 0 ≤ D → a' ≤ 15/32 →
        (∀ r ∈ Icc r₀ R, levelVectorDeviation g f V (r - (1 - paperPotential f p₀)) ≤
          D * R^a') →
        ∀ r ∈ Icc r₀ R, levelVectorDeviation g f V (r - (1 - paperPotential f p₀)) ≤
          max 1 (D / τ^(15/32:ℝ)) * r^(15/32:ℝ) := by
  obtain ⟨p₀, hu, H⟩ := steady_scale_improvement h
  refine ⟨p₀, hu, fun B hB => ?_⟩
  obtain ⟨τ, hτ0, hτ1, ρ₀, Hτ⟩ := H B hB
  refine ⟨τ, hτ0, hτ1, τ * max ρ₀ 1, mul_pos hτ0 (lt_of_lt_of_le one_pos (le_max_right _ _)),
    ?_⟩
  intro R hrR hR V hV D a' hD ha' hcrude
  refine power_bound_of_scale_improvement
    (fun r => levelVectorDeviation g f V (r - (1 - paperPotential f p₀))) hτ0 hτ1.le
    (mul_pos hτ0 (lt_of_lt_of_le one_pos (le_max_right _ _))) hrR hR (by norm_num) ha' hD
    hcrude ?_
  intro r hr hrτ
  have hr0 : 0 < r := lt_of_lt_of_le
    (mul_pos hτ0 (lt_of_lt_of_le one_pos (le_max_right _ _))) hr.1
  have hρ : ρ₀ ≤ r/τ := by
    rw [le_div_iff₀ hτ0]
    have h1 : ρ₀ * τ ≤ max ρ₀ 1 * τ := mul_le_mul_of_nonneg_right (le_max_left _ _) hτ0.le
    have h2 : max ρ₀ 1 * τ = τ * max ρ₀ 1 := mul_comm _ _
    linarith [hr.1]
  have hS := Hτ (r/τ) hρ V (fun q hq => hV q (hq.trans hrτ))
  have e1 : τ * (r/τ) = r := by
    field_simp
  rw [e1] at hS
  have hτb : 0 < τ^(15/32:ℝ) := Real.rpow_pos_of_pos hτ0 _
  have hrb : 0 < r^(15/32:ℝ) := Real.rpow_pos_of_pos hr0 _
  have hτb' : τ^(15/32:ℝ) ≠ 0 := hτb.ne'
  have hrb' : r^(15/32:ℝ) ≠ 0 := hrb.ne'
  have hP : (r/τ)^(15/32:ℝ) = r^(15/32:ℝ) / τ^(15/32:ℝ) := Real.div_rpow hr0.le hτ0.le _
  have hneg : τ^(-(15/32:ℝ)) = (τ^(15/32:ℝ))⁻¹ := Real.rpow_neg hτ0.le _
  have hPpos : 0 < (r/τ)^(15/32:ℝ) := by
    rw [hP]
    positivity
  have h3 := div_le_div_of_nonneg_right hS hPpos.le
  have e2 : 2 * τ^(-(15/32:ℝ)) *
      levelVectorDeviation g f V (r - (1 - paperPotential f p₀)) / (r/τ)^(15/32:ℝ) =
      2 * (levelVectorDeviation g f V (r - (1 - paperPotential f p₀)) / r^(15/32:ℝ)) := by
    rw [hP, hneg]
    field_simp
  have e3 : (levelVectorDeviation g f V (r/τ - (1 - paperPotential f p₀)) +
      (r/τ)^(15/32:ℝ)) / (r/τ)^(15/32:ℝ) =
      levelVectorDeviation g f V (r/τ - (1 - paperPotential f p₀)) / (r/τ)^(15/32:ℝ) + 1 := by
    rw [add_div, div_self hPpos.ne']
  rw [e2, e3] at h3
  exact h3

end BryantVerification.VectorTransport
