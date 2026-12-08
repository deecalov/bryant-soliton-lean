import BryantSymmetry.SteadyScaleImprovement
import BryantSymmetry.SteadyGradientGauge

/-! The uniform bound of the normalized fields on the sublevels of the potential.

Let `u` be the shifted potential of the soliton. There are a base point with `u ≥ 1` and a
regular point `q` such that for all `B, E ≥ 0` there is a constant `K` with the following
property: for every sublevel `{u ≤ R}` containing `q` and every field `V` with

* drift at most `B u^{-9/16}` on `{u ≤ R}`, and
* `|V - ℓ ∇F| ≤ E R^{15/32}` on the boundary level `{u = R}` for some multiple `ℓ`
  (in particular for a field vanishing on the boundary),

the field normalized at `q` satisfies `|V̂| ≤ K u^{15/32}` on the whole sublevel
(`steady_normalized_uniform_bound`). The constant does not depend on `R` and `V`.

This removes the explicit hypothesis of the accepted
`steady_normalized_bound_of_level_quotient_control` (the control of the deviation on every
level): the crude bound comes from the barrier, the levels above `r₀` from
`steady_level_deviation_power_bound`, and on the level `max (u q) (u x) r₁` the barrier is
applied once more with an almost optimal multiple of the gradient. -/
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

/-- The last step of the uniform bound, in real numbers. -/
theorem uniform_bound_aux {N A t s Kt : ℝ} (hN : N ≤ 3 * (A * t)) (hA : 0 ≤ A) (hAK : A ≤ Kt)
    (hts : t ≤ s) (hs : 0 ≤ s) : N ≤ 3 * Kt * s := by
  have h1 : A * t ≤ A * s := mul_le_mul_of_nonneg_left hts hA
  have h2 : A * s ≤ Kt * s := mul_le_mul_of_nonneg_right hAK hs
  linarith

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

/-- **The uniform bound of the normalized fields on the sublevels.** -/
theorem steady_normalized_uniform_bound (h : SteadyNoncollapsed3 g f κ) :
    ∃ p₀ q : M, (∀ x : M, 1 ≤ shiftedPotential f p₀ x) ∧
      0 < g.inner q (potentialGradientSection g f q) (potentialGradientSection g f q) ∧
      ∀ B E : ℝ, 0 ≤ B → 0 ≤ E → ∃ K : ℝ, 0 ≤ K ∧
        ∀ R : ℝ, shiftedPotential f p₀ q ≤ R → ∀ V : SmoothVectorField M,
        (∀ x : M, shiftedPotential f p₀ x ≤ R →
          Real.sqrt (g.inner x (vectorDrift g f V x) (vectorDrift g f V x)) ≤
            B * (shiftedPotential f p₀ x)^(-(9/16:ℝ))) →
        (∃ ell : ℝ, ∀ x : M, shiftedPotential f p₀ x = R →
          metricFieldNorm g (V - ell • potentialGradientSection g f) x ≤ E * R^(15/32:ℝ)) →
        ∀ x : M, shiftedPotential f p₀ x ≤ R →
          metricFieldNorm g (gradientGaugeNormalize g f q V) x ≤
            K * (shiftedPotential f p₀ x)^(15/32:ℝ) := by
  obtain ⟨p₀, hu, H⟩ := steady_level_deviation_power_bound h
  obtain ⟨pb, Cb, hCb, hub, hsub⟩ := steady_vector_sublevel_estimate_one h
  obtain ⟨q, hq, hcomp⟩ := steady_gradient_gauge_comparison h
  -- the two base points give the same shifted potential
  have hF : paperPotential f pb = paperPotential f p₀ := by
    have h1 := hub p₀
    have h2 := hu pb
    change 1 ≤ paperPotential f p₀ + (1 - paperPotential f pb) at h1
    change 1 ≤ paperPotential f pb + (1 - paperPotential f p₀) at h2
    linarith
  have hueq : ∀ x : M, shiftedPotential f pb x = shiftedPotential f p₀ x := by
    intro x
    change paperPotential f x + (1 - paperPotential f pb) =
      paperPotential f x + (1 - paperPotential f p₀)
    rw [hF]
  -- the barrier estimate with the base point `p₀`
  have hbar : ∀ (r a A B : ℝ), 1 ≤ r → 0 < a → a ≤ 1 → 0 ≤ B →
      ∀ U : SmoothVectorField M,
        (∀ x, shiftedPotential f p₀ x ≤ r →
          Real.sqrt (g.inner x (vectorDrift g f U x) (vectorDrift g f U x)) ≤
            B * (shiftedPotential f p₀ x) ^ (a - 1)) →
        (∀ x, shiftedPotential f p₀ x = r → Real.sqrt (g.inner x (U x) (U x)) ≤ A) →
        ∀ x, shiftedPotential f p₀ x ≤ r →
          Real.sqrt (g.inner x (U x) (U x)) ≤
            A + B / (a ^ 2 * Cb) * (r ^ a - (shiftedPotential f p₀ x) ^ a) := by
    intro r a A B hr ha ha1 hB U hQ hb x hx
    have h1 := hsub r a A B hr ha ha1 hB U
      (fun y hy => by
        rw [hueq y] at hy ⊢
        exact hQ y hy)
      (fun y hy => by
        rw [hueq y] at hy
        exact hb y hy)
      x (by rw [hueq x]; exact hx)
    rw [hueq x] at h1
    exact h1
  refine ⟨p₀, q, hu, hq, fun B E hB hE => ?_⟩
  obtain ⟨τ, hτ0, -, r₀, -, Hp⟩ := H B hB
  obtain ⟨β, hβdef⟩ : ∃ β : ℝ, β = B/((7/16:ℝ)^2*Cb) := ⟨_, rfl⟩
  have hβ : 0 ≤ β := by
    rw [hβdef]
    exact div_nonneg hB (by positivity)
  obtain ⟨r₁, hr₁def⟩ : ∃ r₁ : ℝ, r₁ = max r₀ 1 := ⟨_, rfl⟩
  have hr₁0 : r₀ ≤ r₁ := by
    rw [hr₁def]
    exact le_max_left _ _
  have hr₁1 : 1 ≤ r₁ := by
    rw [hr₁def]
    exact le_max_right _ _
  obtain ⟨K₁, hK₁def⟩ : ∃ K₁ : ℝ, K₁ = max 1 ((E + β) / τ^(15/32:ℝ)) := ⟨_, rfl⟩
  have hK₁ : 1 ≤ K₁ := by
    rw [hK₁def]
    exact le_max_left _ _
  have huq : 1 ≤ shiftedPotential f p₀ q := hu q
  have hruq : 1 ≤ r₁ * shiftedPotential f p₀ q := one_le_mul_of_one_le_of_one_le hr₁1 huq
  obtain ⟨c, hcdef⟩ : ∃ c : ℝ, c = (r₁ * shiftedPotential f p₀ q)^(15/32:ℝ) := ⟨_, rfl⟩
  have hc1 : 1 ≤ c := by
    rw [hcdef]
    exact Real.one_le_rpow hruq (by norm_num)
  refine ⟨3 * (K₁ + 1 + β + E) * c,
    mul_nonneg (mul_nonneg (by norm_num) (by linarith)) (by linarith), ?_⟩
  intro R hqR V hV hbdry x hx
  obtain ⟨ell₀, hell₀⟩ := hbdry
  have hR1 : 1 ≤ R := huq.trans hqR
  have hR0 : 0 < R := lt_of_lt_of_le one_pos hR1
  have hux : 1 ≤ shiftedPotential f p₀ x := hu x
  have hux1 : 1 ≤ (shiftedPotential f p₀ x)^(15/32:ℝ) := Real.one_le_rpow hux (by norm_num)
  have hcu : 0 ≤ c * (shiftedPotential f p₀ x)^(15/32:ℝ) :=
    mul_nonneg (by linarith) (by linarith)
  -- from a level to the sublevel, by the barrier
  have sub : ∀ (r A ell : ℝ), 1 ≤ r → r ≤ R →
      (∀ y : M, shiftedPotential f p₀ y = r →
        metricFieldNorm g (V - ell • potentialGradientSection g f) y ≤ A * r^(15/32:ℝ)) →
      ∀ y : M, shiftedPotential f p₀ y ≤ r →
        metricFieldNorm g (V - ell • potentialGradientSection g f) y ≤
          (A + β) * r^(15/32:ℝ) := by
    intro r A ell hr hrR hlev y hy
    have hQ' : ∀ z, shiftedPotential f p₀ z ≤ r →
        Real.sqrt (g.inner z (vectorDrift g f (V - ell • potentialGradientSection g f) z)
          (vectorDrift g f (V - ell • potentialGradientSection g f) z)) ≤
          B * (shiftedPotential f p₀ z) ^ ((7/16:ℝ) - 1) := fun z hz => by
      have e : (7/16:ℝ) - 1 = -(9/16) := by norm_num
      rw [e, vectorDrift_sub_potentialGradient g f h.steady V ell z]
      exact hV z (hz.trans hrR)
    have h1 := hbar r (7/16) (A * r^(15/32:ℝ)) B hr (by norm_num) (by norm_num) hB
      (V - ell • potentialGradientSection g f) hQ' hlev y hy
    rw [← hβdef] at h1
    have hpow : r^(7/16:ℝ) ≤ r^(15/32:ℝ) :=
      Real.rpow_le_rpow_of_exponent_le hr (by norm_num)
    have h2 : 0 ≤ (shiftedPotential f p₀ y)^(7/16:ℝ) :=
      Real.rpow_nonneg (zero_le_one.trans (hu y)) _
    have h3 : β * (r^(7/16:ℝ) - (shiftedPotential f p₀ y)^(7/16:ℝ)) ≤ β * r^(15/32:ℝ) :=
      mul_le_mul_of_nonneg_left (by linarith) hβ
    have e2 : (A + β) * r^(15/32:ℝ) = A * r^(15/32:ℝ) + β * r^(15/32:ℝ) := by ring
    rw [e2]
    exact h1.trans (by linarith)
  -- from a level containing `q` and `x` in its sublevel to the normalized field at `x`
  have key : ∀ (r A ell : ℝ), 1 ≤ r → r ≤ R → shiftedPotential f p₀ q ≤ r →
      shiftedPotential f p₀ x ≤ r →
      (∀ y : M, shiftedPotential f p₀ y = r →
        metricFieldNorm g (V - ell • potentialGradientSection g f) y ≤ A * r^(15/32:ℝ)) →
      metricFieldNorm g (gradientGaugeNormalize g f q V) x ≤
        3 * ((A + β) * r^(15/32:ℝ)) := by
    intro r A ell hr hrR hqr hxr hlev
    have hc := hcomp V ell x
    have hbx := sub r A ell hr hrR hlev x hxr
    have hbq := sub r A ell hr hrR hlev q hqr
    linarith
  by_cases hcase : r₁ ≤ R
  · -- a large sublevel: the power bound of the deviation
    have hcrude : ∀ r ∈ Icc r₀ R,
        levelVectorDeviation g f V (r - (1 - paperPotential f p₀)) ≤
          (E + β) * R^(15/32:ℝ) := by
      intro r hr
      refine levelVectorDeviation_le_of_bound g f V (ell := ell₀)
        (mul_nonneg (by linarith) (Real.rpow_nonneg hR0.le _)) (fun y hy => ?_)
      have hy' : shiftedPotential f p₀ y ≤ R := by
        change paperPotential f y + (1 - paperPotential f p₀) ≤ R
        linarith [hr.2]
      exact sub R E ell₀ hR1 le_rfl hell₀ y hy'
    have hpow := Hp R (hr₁0.trans hcase) hR1 V hV (E + β) (15/32) (by linarith) le_rfl hcrude
    obtain ⟨r, hrdef⟩ : ∃ r : ℝ,
        r = max (max (shiftedPotential f p₀ q) (shiftedPotential f p₀ x)) r₁ := ⟨_, rfl⟩
    have hrq : shiftedPotential f p₀ q ≤ r := by
      rw [hrdef]
      exact (le_max_left _ _).trans (le_max_left _ _)
    have hrx : shiftedPotential f p₀ x ≤ r := by
      rw [hrdef]
      exact (le_max_right _ _).trans (le_max_left _ _)
    have hrr₁ : r₁ ≤ r := by
      rw [hrdef]
      exact le_max_right _ _
    have hrR : r ≤ R := by
      rw [hrdef]
      exact max_le (max_le hqR hx) hcase
    have hr1 : 1 ≤ r := hr₁1.trans hrr₁
    have hr0 : 0 < r := lt_of_lt_of_le one_pos hr1
    have hrp : 0 < r^(15/32:ℝ) := Real.rpow_pos_of_pos hr0 _
    obtain ⟨ell, hell⟩ := exists_level_gauge h V (r - (1 - paperPotential f p₀)) hrp
    have hdev := hpow r ⟨hr₁0.trans hrr₁, hrR⟩
    rw [← hK₁def] at hdev
    have hlev : ∀ y : M, shiftedPotential f p₀ y = r →
        metricFieldNorm g (V - ell • potentialGradientSection g f) y ≤
          (K₁ + 1) * r^(15/32:ℝ) := by
      intro y hy
      have hF' : paperPotential f y = r - (1 - paperPotential f p₀) := by
        have h1 : paperPotential f y + (1 - paperPotential f p₀) = r := hy
        linarith
      have h2 := hell y hF'
      have e : (K₁ + 1) * r^(15/32:ℝ) = K₁ * r^(15/32:ℝ) + r^(15/32:ℝ) := by ring
      rw [e]
      linarith
    have hfin := key r (K₁ + 1) ell hr1 hrR hrq hrx hlev
    have hprod : r ≤ r₁ * shiftedPotential f p₀ q * shiftedPotential f p₀ x := by
      have hA0 : 0 ≤ r₁ * shiftedPotential f p₀ q := by linarith
      have hstep : r₁ * shiftedPotential f p₀ q ≤
          r₁ * shiftedPotential f p₀ q * shiftedPotential f p₀ x :=
        le_mul_of_one_le_right hA0 hux
      rw [hrdef]
      refine max_le (max_le ?_ ?_) ?_
      · exact (le_mul_of_one_le_left (by linarith) hr₁1).trans hstep
      · exact le_mul_of_one_le_left (by linarith) hruq
      · exact (le_mul_of_one_le_right (by linarith) huq).trans hstep
    have hrpow : r^(15/32:ℝ) ≤ c * (shiftedPotential f p₀ x)^(15/32:ℝ) := by
      rw [hcdef, ← Real.mul_rpow (by linarith) (by linarith)]
      exact Real.rpow_le_rpow hr0.le hprod (by norm_num)
    calc metricFieldNorm g (gradientGaugeNormalize g f q V) x
        ≤ 3 * (K₁ + 1 + β + E) * (c * (shiftedPotential f p₀ x)^(15/32:ℝ)) :=
          uniform_bound_aux hfin (by linarith) (by linarith) hrpow hcu
      _ = 3 * (K₁ + 1 + β + E) * c * (shiftedPotential f p₀ x)^(15/32:ℝ) := by ring
  · -- a small sublevel: the barrier from the boundary level
    have hRr₁ : R ≤ r₁ := le_of_lt (not_le.mp hcase)
    have hfin := key R E ell₀ hR1 le_rfl hqR hx hell₀
    have hRpow : R^(15/32:ℝ) ≤ c * (shiftedPotential f p₀ x)^(15/32:ℝ) := by
      have h1 : R^(15/32:ℝ) ≤ r₁^(15/32:ℝ) := Real.rpow_le_rpow hR0.le hRr₁ (by norm_num)
      have h2 : r₁^(15/32:ℝ) ≤ c := by
        rw [hcdef]
        exact Real.rpow_le_rpow (by linarith) (le_mul_of_one_le_right (by linarith) huq)
          (by norm_num)
      have h3 : c ≤ c * (shiftedPotential f p₀ x)^(15/32:ℝ) :=
        le_mul_of_one_le_right (by linarith) hux1
      linarith
    calc metricFieldNorm g (gradientGaugeNormalize g f q V) x
        ≤ 3 * (K₁ + 1 + β + E) * (c * (shiftedPotential f p₀ x)^(15/32:ℝ)) :=
          uniform_bound_aux hfin (by linarith) (by linarith) hRpow hcu
      _ = 3 * (K₁ + 1 + β + E) * c * (shiftedPotential f p₀ x)^(15/32:ℝ) := by ring

end BryantVerification.VectorTransport
