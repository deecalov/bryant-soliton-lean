import BryantSymmetry.SteadyLevelCapture
import BryantSymmetry.SolitonPotentialWindows
import BryantSymmetry.VectorSublevelEstimate
import BryantSymmetry.ScalarPotentialComparison
import BryantSymmetry.SphericalLevels
import BryantSymmetry.GradientNormalizationGauge

/-! The potential along the soliton flow, the deviation on a level, and the constants of the
soliton with one base point.

* `flow_potential_between`, `flow_potential_growth`, `flow_potential_ivt`: between two times
  the shifted potential along the flow decreases by at most `C r (s₂ - s₁)`, by at least
  `c r (s₂ - s₁)` where the gradient is at least `c`, and takes every intermediate value.
* `levelVectorDeviation_sub_gradient`: the deviation on a level does not change when a
  multiple of the gradient of the potential is subtracted.
* `exists_level_gauge`: on a level the deviation is almost realized by one multiple.
* `steady_level_isPreconnected`: the high levels of the potential are connected.
* `steady_barrier_data`: one base point of the shifted potential for which the potential is
  at least one, the scalar curvature is comparable with its inverse, and the barrier estimate
  on the sublevels holds. -/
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
open BryantVerification.Killing
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯}

/-! ### The potential along the flow -/

/-- Between two times the shifted potential along the flow does not increase, and decreases
by at most `C r (s₂ - s₁)`. -/
theorem flow_potential_between (flow : EternalRicciFlow g f) (p x : M) {C r : ℝ} (hr : 0 ≤ r)
    (henergy : ∀ y, g.inner y (gradFun g f y) (gradFun g f y) ≤ C) {s₁ s₂ : ℝ}
    (h12 : s₁ ≤ s₂) :
    shiftedPotential f p (flow.phi (r*s₂) x) ≤ shiftedPotential f p (flow.phi (r*s₁) x) ∧
      shiftedPotential f p (flow.phi (r*s₁) x) ≤
        shiftedPotential f p (flow.phi (r*s₂) x) + C*r*(s₂ - s₁) := by
  have hd := scaled_shiftedPotential_hasDerivAt flow p x r
  have ha : Antitone (fun s => shiftedPotential f p (flow.phi (r*s) x)) := by
    apply antitone_of_deriv_nonpos (fun s => (hd s).differentiableAt)
    intro s
    rw [(hd s).deriv]
    have he := metric_inner_self_nonneg g (flow.phi (r*s) x) (gradFun g f (flow.phi (r*s) x))
    nlinarith
  have hb : Monotone (fun s => shiftedPotential f p (flow.phi (r*s) x) + r*C*s) := by
    have hh (s : ℝ) := (hd s).add ((hasDerivAt_id s).const_mul (r*C))
    apply monotone_of_deriv_nonneg (fun s => (hh s).differentiableAt)
    intro s
    rw [(hh s).deriv]
    have he := henergy (flow.phi (r*s) x)
    nlinarith
  have h1 := ha h12
  have h2 := hb h12
  dsimp only at h1 h2
  constructor
  · exact h1
  · nlinarith

/-- Where the squared gradient is at least `c`, the shifted potential along the flow decreases
by at least `c r (s₂ - s₁)`. -/
theorem flow_potential_growth (flow : EternalRicciFlow g f) (p x : M) {c r : ℝ} (hr : 0 ≤ r)
    {s₁ s₂ : ℝ} (h12 : s₁ ≤ s₂)
    (hlow : ∀ s ∈ Icc s₁ s₂, c ≤ g.inner (flow.phi (r*s) x) (gradFun g f (flow.phi (r*s) x))
      (gradFun g f (flow.phi (r*s) x))) :
    shiftedPotential f p (flow.phi (r*s₂) x) + c*r*(s₂ - s₁) ≤
      shiftedPotential f p (flow.phi (r*s₁) x) := by
  have hd := scaled_shiftedPotential_hasDerivAt flow p x r
  have hh (s : ℝ) : HasDerivAt (fun s => shiftedPotential f p (flow.phi (r*s) x) + r*c*s)
      (-r*g.inner (flow.phi (r*s) x) (gradFun g f (flow.phi (r*s) x))
        (gradFun g f (flow.phi (r*s) x)) + r*c*1) s :=
    (hd s).add ((hasDerivAt_id s).const_mul (r*c))
  have ha : AntitoneOn (fun s => shiftedPotential f p (flow.phi (r*s) x) + r*c*s)
      (Icc s₁ s₂) := by
    apply antitoneOn_of_deriv_nonpos (convex_Icc s₁ s₂)
    · exact fun s _ => (hh s).continuousAt.continuousWithinAt
    · exact fun s _ => (hh s).differentiableAt.differentiableWithinAt
    · intro s hs
      rw [interior_Icc] at hs
      rw [(hh s).deriv]
      have he := mul_le_mul_of_nonneg_left (hlow s ⟨hs.1.le, hs.2.le⟩) hr
      nlinarith
  have h1 := ha (left_mem_Icc.mpr h12) (right_mem_Icc.mpr h12) h12
  dsimp only at h1
  nlinarith

/-- The shifted potential along the flow takes every intermediate value. -/
theorem flow_potential_ivt (flow : EternalRicciFlow g f) (p x : M) (r : ℝ) {s₁ s₂ v : ℝ}
    (h12 : s₁ ≤ s₂) (h2 : shiftedPotential f p (flow.phi (r*s₂) x) ≤ v)
    (h1 : v ≤ shiftedPotential f p (flow.phi (r*s₁) x)) :
    ∃ s ∈ Icc s₁ s₂, shiftedPotential f p (flow.phi (r*s) x) = v := by
  have hd := scaled_shiftedPotential_hasDerivAt flow p x r
  have hc : ContinuousOn (fun s => shiftedPotential f p (flow.phi (r*s) x)) (Icc s₁ s₂) :=
    fun s _ => (hd s).continuousAt.continuousWithinAt
  obtain ⟨s, hs, hsv⟩ := intermediate_value_Icc' h12 hc ⟨h2, h1⟩
  exact ⟨s, hs, hsv⟩

/-! ### The deviation on a level -/

omit [T2Space M] in
/-- **The deviation on a level is unchanged by subtracting a multiple of the gradient of the
potential.** -/
theorem levelVectorDeviation_sub_gradient (V : SmoothVectorField M) (a s : ℝ) :
    levelVectorDeviation g f (V - a • potentialGradientSection g f) s =
      levelVectorDeviation g f V s := by
  unfold levelVectorDeviation
  congr 1
  ext A
  constructor
  · rintro ⟨hA, ell, hb⟩
    refine ⟨hA, a + ell, fun x hx => ?_⟩
    have e1 : V - (a + ell) • potentialGradientSection g f =
        V - a • potentialGradientSection g f - ell • potentialGradientSection g f := by
      rw [add_smul, sub_sub]
    rw [e1]
    exact hb x hx
  · rintro ⟨hA, ell, hb⟩
    refine ⟨hA, ell - a, fun x hx => ?_⟩
    have e1 : V - a • potentialGradientSection g f - (ell - a) • potentialGradientSection g f =
        V - ell • potentialGradientSection g f := by
      rw [sub_sub, ← add_smul]
      congr 2
      ring
    rw [e1]
    exact hb x hx

variable [SigmaCompactSpace M] {κ : ℝ}

/-- **On a level the deviation is almost realized by one multiple of the gradient.** -/
theorem exists_level_gauge (h : SteadyNoncollapsed3 g f κ) (V : SmoothVectorField M) (s : ℝ)
    {δ : ℝ} (hδ : 0 < δ) :
    ∃ ell : ℝ, ∀ x : M, paperPotential f x = s →
      metricFieldNorm g (V - ell • potentialGradientSection g f) x ≤
        levelVectorDeviation g f V s + δ := by
  have hK : IsCompact {x : M | paperPotential f x = s} :=
    (steady_potential_sublevel_compact h s).of_isClosed_subset
      (isClosed_eq (paperPotential f).contMDiff.continuous continuous_const)
      (fun x hx => le_of_eq hx)
  have hc : Continuous (fun x : M =>
      metricFieldNorm g (V - (0:ℝ) • potentialGradientSection g f) x) :=
    Real.continuous_sqrt.comp (TangentBundle.continuous_g_inner_of_smooth_sections g _ _)
  obtain ⟨A₀, hA₀⟩ := hK.exists_bound_of_continuousOn hc.continuousOn
  have hne : {A : ℝ | 0 ≤ A ∧ ∃ ell : ℝ, ∀ x : M, paperPotential f x = s →
      metricFieldNorm g (V - ell • potentialGradientSection g f) x ≤ A}.Nonempty :=
    ⟨|A₀|, abs_nonneg _, 0, fun x hx =>
      (Real.le_norm_self _).trans ((hA₀ x hx).trans (le_abs_self _))⟩
  obtain ⟨A, ⟨-, ell, hell⟩, hlt⟩ := exists_lt_of_csInf_lt hne
    (show levelVectorDeviation g f V s < levelVectorDeviation g f V s + δ by linarith)
  exact ⟨ell, fun x hx => (hell x hx).trans hlt.le⟩

/-- **The high levels of the potential are connected.** -/
theorem steady_level_isPreconnected (h : SteadyNoncollapsed3 g f κ) :
    ∃ c₀ : ℝ, ∀ c : ℝ, c₀ < c → IsPreconnected {q : M | paperPotential f q = c} := by
  obtain ⟨tip, -, -, -, hlevels⟩ := steady_spherical_potential_levels h
  refine ⟨paperPotential f tip, fun c hc => ?_⟩
  obtain ⟨-, -, ⟨e⟩⟩ := hlevels c hc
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

/-! ### The constants of the soliton with one base point -/

/-- The barrier estimate on the sublevels, together with the lower bound of the shifted
potential (the accepted `steady_vector_sublevel_estimate` with the bound exported). -/
theorem steady_vector_sublevel_estimate_one (h : SteadyNoncollapsed3 g f κ) :
    ∃ p : M, ∃ C : ℝ, 0 < C ∧ (∀ x : M, 1 ≤ shiftedPotential f p x) ∧
      ∀ (r a A B : ℝ), 1 ≤ r → 0 < a → a ≤ 1 → 0 ≤ B →
      ∀ U : SmoothVectorField M,
        (∀ x, shiftedPotential f p x ≤ r →
          Real.sqrt (g.inner x (vectorDrift g f U x) (vectorDrift g f U x)) ≤
            B * (shiftedPotential f p x) ^ (a - 1)) →
        (∀ x, shiftedPotential f p x = r → Real.sqrt (g.inner x (U x) (U x)) ≤ A) →
        ∀ x, shiftedPotential f p x ≤ r →
          Real.sqrt (g.inner x (U x) (U x)) ≤
            A + B / (a ^ 2 * C) * (r ^ a - (shiftedPotential f p x) ^ a) := by
  obtain ⟨p, C, hC, hu, hLu, hbar⟩ := steady_power_barrier h
  refine ⟨p, C, hC, hu, ?_⟩
  intro r a A B hr ha ha1 hB U hQ hb x hx
  let u := shiftedPotential f p
  let K := {y : M | u y ≤ r}
  let β := B / (a ^ 2 * C)
  have hden : 0 < a ^ 2 * C := mul_pos (sq_pos_of_pos ha) hC
  have hβ : 0 ≤ β := div_nonneg hB hden.le
  have hcancel : β * (a ^ 2 * C) = B := div_mul_cancel₀ B hden.ne'
  let v := positivePower u a (fun y => lt_of_lt_of_le zero_lt_one (hu y))
  let w := β • v
  have hK : IsCompact K := shiftedPotential_sublevel_compact h p r
  have hη : ∀ y ∈ K, 0 ≤ u y ∧ u y ≤ r :=
    fun y hy => ⟨(hu y).trans' zero_le_one, hy⟩
  have hLη : ∀ y ∈ interior K, 0 < weightedLaplacian g f u y := by
    intro y _
    rw [hLu]
    exact hC
  have hsource : ∀ y ∈ interior K,
      Real.sqrt (g.inner y (vectorDrift g f U y) (vectorDrift g f U y)) ≤
        weightedLaplacian g f w y := by
    intro y hy
    have hbb := mul_le_mul_of_nonneg_left (hbar a ha.le ha1 y) hβ
    have hww : weightedLaplacian g f w y = β * weightedLaplacian g f v y :=
      weightedLaplacian_const_smul g f v β y
    rw [hww]
    have hyK : y ∈ K := interior_subset hy
    apply (hQ y hyK).trans
    have hc : β * (a ^ 2 * C * u y ^ (a - 1)) = B * u y ^ (a - 1) := by
      rw [← mul_assoc, hcancel]
    rw [← hc]
    exact hbb
  have hbound : ∀ y ∈ frontier K, Real.sqrt (g.inner y (U y) (U y)) + w y ≤ A + β * r ^ a := by
    intro y hy
    have hyr : u y = r :=
      frontier_le_subset_eq u.contMDiff.continuous continuous_const hy
    have hwy : w y = β * r ^ a := by change β * u y ^ a = _; rw [hyr]
    rw [hwy]
    exact add_le_add (hb y hyr) le_rfl
  have hh := vector_boundary_estimate g f U w u hK (zero_le_one.trans hr) hη hLη
    hsource hbound x hx
  change Real.sqrt (g.inner x (U x) (U x)) + β * u x ^ a ≤ A + β * r ^ a at hh
  change Real.sqrt (g.inner x (U x) (U x)) ≤ A + β * (r ^ a - u x ^ a)
  linarith

/-- **One base point for the lower bound of the potential, the comparison with the scalar
curvature and the barrier estimate.** -/
theorem steady_barrier_data (h : SteadyNoncollapsed3 g f κ) :
    ∃ p₀ : M, ∃ Cb a b : ℝ, 0 < Cb ∧ 0 < a ∧ 0 < b ∧
      (∀ x : M, 1 ≤ shiftedPotential f p₀ x) ∧
      (∀ x : M, a / shiftedPotential f p₀ x ≤ metricScalarAt g x ∧
        metricScalarAt g x ≤ b / shiftedPotential f p₀ x) ∧
      ∀ (r aa A B : ℝ), 1 ≤ r → 0 < aa → aa ≤ 1 → 0 ≤ B →
      ∀ U : SmoothVectorField M,
        (∀ x, shiftedPotential f p₀ x ≤ r →
          Real.sqrt (g.inner x (vectorDrift g f U x) (vectorDrift g f U x)) ≤
            B * (shiftedPotential f p₀ x) ^ (aa - 1)) →
        (∀ x, shiftedPotential f p₀ x = r → Real.sqrt (g.inner x (U x) (U x)) ≤ A) →
        ∀ x, shiftedPotential f p₀ x ≤ r →
          Real.sqrt (g.inner x (U x) (U x)) ≤
            A + B / (aa ^ 2 * Cb) * (r ^ aa - (shiftedPotential f p₀ x) ^ aa) := by
  obtain ⟨pb, Cb, hCb, hub, hsub⟩ := steady_vector_sublevel_estimate_one h
  obtain ⟨pm, a, b, ha, hb, hum, hcmp⟩ := steady_scalar_potential_comparison h
  have h1 : paperPotential f pb ≤ paperPotential f pm := by
    have := hub pm
    change 1 ≤ paperPotential f pm + (1 - paperPotential f pb) at this
    linarith
  have h2 : paperPotential f pm ≤ paperPotential f pb := by
    have := hum pb
    change 1 ≤ paperPotential f pb + (1 - paperPotential f pm) at this
    linarith
  have hF : paperPotential f pm = paperPotential f pb := le_antisymm h2 h1
  have hueq : ∀ x : M, shiftedPotential f pm x = shiftedPotential f pb x := by
    intro x
    change paperPotential f x + (1 - paperPotential f pm) =
      paperPotential f x + (1 - paperPotential f pb)
    rw [hF]
  refine ⟨pb, Cb, a, b, hCb, ha, hb, hub, fun x => ?_, hsub⟩
  rw [← hueq x]
  exact hcmp x

end BryantVerification.VectorTransport
