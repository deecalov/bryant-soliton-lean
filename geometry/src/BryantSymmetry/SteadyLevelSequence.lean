import BryantSymmetry.SteadyChartSublevel

/-! The deviation on a whole level, along a sequence of solutions on sublevels.

Let `u` be the shifted potential, `a/u ≤ R ≤ b/u`, `R + |∇f|² = C₀`. Take points `x_m` with
`u(x_m) → ∞`, fields `V_m`, numbers `d_m` and the sublevels `{u ≤ ρ_m}`,
`ρ_m = (2 + C₀ λ / a) u(x_m)`. Suppose that on its sublevel the drift of `V_m` decays like
`B u^{-9/16}` and `|V_m| ≤ C₁ d_m`, and that `d_m ≥ r_m^{15/32}`, `r_m = 1 / R(x_m)`. Then for
some `m` the deviation of `V_m` on the whole level `{u = 2 u(x_m)}` is at most

    √((2 K C₁² (1 + 2b/C₀) + 1) / λ) · d_m,

`K` the constant of the window estimate on the cylinder
(`steady_level_estimate_along_sequence`).

The level `{u = 2 u(x_m)}` is reached from `x_m` by the soliton flow at a normalized time of
`[-2b/C₀, -a/C₀]`, found by the intermediate value theorem; at that time the whole level lies
in the image of the slab `|ζ| < 1` of the cylinder (`steady_cgh_level_deviation`), where the
cylinder estimate for the fields holds. The hypotheses of that estimate are supplied at the
chart points because these lie in the sublevels (`steady_cgh_flowed_potential_upper`). -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter MeasureTheory Metric
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open DifferentialGeometry.Geometry.Metric DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.CylinderGradient BryantVerification.LevelTransfer
open BryantVerification.ParabolicLp BryantVerification.Killing
open BryantVerification.CGHCoordinates BryantVerification.UpstreamAdapter BryantVerification.Symmetry
open BryantVerification.CylinderVector BryantVerification.Angular BryantVerification.EternalFlow
set_option maxHeartbeats 1600000
set_option synthInstance.maxHeartbeats 200000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "E2" => EuclideanSpace ℝ (Fin 2)
local notation "ST" => WithLp 2 (ℝ × E3)
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩

/-- The room in the sublevel: the potential of a flowed chart point is below
`(2 + C₀ λ / a) u`. -/
theorem room_aux {u r a C₀ lam τ₀ c₁ : ℝ} (ha : 0 < a) (hC₀ : 0 ≤ C₀) (hr : 0 ≤ r)
    (hra : r * a ≤ u) (hτ : 1 + |τ₀| ≤ lam) (hbig : c₁^2/a ≤ u) (hu1 : 1 ≤ u) :
    u + C₀*r*(1+|τ₀|) + c₁*Real.sqrt r ≤ (2 + C₀*lam/a)*u := by
  have hu0 : 0 ≤ u := by linarith
  have hr' : r ≤ u/a := (le_div_iff₀ ha).mpr hra
  have h1 : C₀*r*(1+|τ₀|) ≤ C₀*lam/a*u := by
    have h2 : r*(1+|τ₀|) ≤ u/a*lam :=
      mul_le_mul hr' hτ (by positivity) (div_nonneg hu0 ha.le)
    calc C₀*r*(1+|τ₀|) = C₀*(r*(1+|τ₀|)) := by ring
      _ ≤ C₀*(u/a*lam) := mul_le_mul_of_nonneg_left h2 hC₀
      _ = C₀*lam/a*u := by ring
  have h3 : c₁*Real.sqrt r ≤ u := by
    have h5 : c₁^2 ≤ u*a := (div_le_iff₀ ha).mp hbig
    have h6 : Real.sqrt r * Real.sqrt r = r := Real.mul_self_sqrt hr
    have h4 : (c₁*Real.sqrt r)*(c₁*Real.sqrt r) ≤ u*u := by
      have e1 : (c₁*Real.sqrt r)*(c₁*Real.sqrt r) = c₁^2*r := by
        calc (c₁*Real.sqrt r)*(c₁*Real.sqrt r) = c₁^2*(Real.sqrt r * Real.sqrt r) := by ring
          _ = c₁^2*r := by rw [h6]
      rw [e1]
      nlinarith [mul_le_mul_of_nonneg_right h5 hr, mul_le_mul_of_nonneg_left hra hu0]
    refine le_of_not_gt (fun hc => ?_)
    have h7 := mul_self_lt_mul_self hu0 hc
    linarith
  have e : (2 + C₀*lam/a)*u = u + C₀*lam/a*u + u := by ring
  rw [e]
  linarith

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

/-- The normalization scale and the potential are comparable. -/
theorem scale_potential_comparison (h : SteadyNoncollapsed3 g f κ) (p₀ : M) {a b : ℝ}
    (hcmp : ∀ y : M, a / shiftedPotential f p₀ y ≤ metricScalarAt g y ∧
      metricScalarAt g y ≤ b / shiftedPotential f p₀ y)
    (hu : ∀ y : M, 1 ≤ shiftedPotential f p₀ y) (y : M) :
    (metricScalarAt g y)⁻¹ * a ≤ shiftedPotential f p₀ y ∧
      shiftedPotential f p₀ y ≤ (metricScalarAt g y)⁻¹ * b := by
  have hR := steady_scalar_positive h y
  have hr : 0 < (metricScalarAt g y)⁻¹ := inv_pos.mpr hR
  have hupos : 0 < shiftedPotential f p₀ y := lt_of_lt_of_le one_pos (hu y)
  have h1 : a ≤ metricScalarAt g y * shiftedPotential f p₀ y := (div_le_iff₀ hupos).mp (hcmp y).1
  have h2 : metricScalarAt g y * shiftedPotential f p₀ y ≤ b := (le_div_iff₀ hupos).mp (hcmp y).2
  have e : (metricScalarAt g y)⁻¹ * (metricScalarAt g y * shiftedPotential f p₀ y) =
      shiftedPotential f p₀ y := by
    rw [← mul_assoc, inv_mul_cancel₀ hR.ne', one_mul]
  constructor
  · calc (metricScalarAt g y)⁻¹ * a
        ≤ (metricScalarAt g y)⁻¹ * (metricScalarAt g y * shiftedPotential f p₀ y) :=
          mul_le_mul_of_nonneg_left h1 hr.le
      _ = shiftedPotential f p₀ y := e
  · calc shiftedPotential f p₀ y
        = (metricScalarAt g y)⁻¹ * (metricScalarAt g y * shiftedPotential f p₀ y) := e.symm
      _ ≤ (metricScalarAt g y)⁻¹ * b := mul_le_mul_of_nonneg_left h2 hr.le

/-- The flow at the time zero. -/
theorem compatible_flow_zero (h : SteadyNoncollapsed3 g f κ) (p₀ x₀ : M) (r : ℝ) :
    shiftedPotential f p₀ ((compatibleSteadyFlow h).phi (r*0) x₀) = shiftedPotential f p₀ x₀ := by
  rw [mul_zero, (compatibleSteadyFlow h).phi_zero]
  rfl

attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

/-- **The deviation on the level `{u = 2 u(x_k)}` for one index.** -/
theorem steady_level_estimate_at_index (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ P.M) (mark : SpatialNeckSphere)
    (hmark : e (mark, 0) = P.basepoint) (k : ℕ)
    (p₀ : M) {a b C₀ : ℝ} (ha : 0 < a) (hb : 0 < b) (hC₀ : 0 < C₀)
    (hcmp : ∀ y : M, a / shiftedPotential f p₀ y ≤ metricScalarAt g y ∧
      metricScalarAt g y ≤ b / shiftedPotential f p₀ y)
    (hu : ∀ y : M, 1 ≤ shiftedPotential f p₀ y)
    (hid : ∀ y : M, metricScalarAt g y + g.inner y (gradFun g f y) (gradFun g f y) = C₀)
    (hbuf : ∀ q ∈ spatialNeckBuffer 1, e q ∈ sourceOpen Phi k)
    {s B' : ℝ} (hB' : 0 ≤ B')
    (herr : B' * Real.sqrt (2*(1 + 2*b/C₀)) * (Real.pi + 1) < |s|)
    (hQ : ∀ t ∈ Icc (-(2*b/C₀)) (-(a/C₀)), ∀ (θ : SpatialNeckSphere), ∀ ζ ∈ Icc (-1:ℝ) 1,
      ∃ y : SourceDomain Phi k, (y : P.M) = e (θ, ζ) ∧
        SlabPairingBound Phi hsrc htgt e (steadyCGHAxis h p x Phi) s B' k t y)
    (hub : 2*b/C₀ ≤ shiftedPotential f p₀ (x (phi k)))
    (hconn : IsPreconnected {q : M | paperPotential f q =
      2 * shiftedPotential f p₀ (x (phi k)) - (1 - paperPotential f p₀)})
    (V : SmoothVectorField M) {D : ℝ} (hD : 0 ≤ D)
    (hV : ∀ t ∈ Icc (-(2*b/C₀)) (-(a/C₀)), ∃ ℓ : ℝ, ∀ (θ : SpatialNeckSphere),
      ∀ ζ ∈ Icc (-1:ℝ) 1,
      metricFieldNorm g (V - ℓ • potentialGradientSection g f)
        ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t)
          ((r17ThreeEquiv M) (Phi.map k (e (θ, ζ))))) ≤ D) :
    levelVectorDeviation g f V
      (2 * shiftedPotential f p₀ (x (phi k)) - (1 - paperPotential f p₀)) ≤ D := by
  have hR := steady_scalar_positive h (x (phi k))
  have hr : 0 < (metricScalarAt g (x (phi k)))⁻¹ := inv_pos.mpr hR
  obtain ⟨hra, hrb⟩ := scale_potential_comparison h p₀ hcmp hu (x (phi k))
  have hu0 := hu (x (phi k))
  have hu0pos : 0 < shiftedPotential f p₀ (x (phi k)) := lt_of_lt_of_le one_pos hu0
  have henergy : ∀ y, g.inner y (gradFun g f y) (gradFun g f y) ≤ C₀ := fun y => by
    have h1 := hid y
    have h2 := steady_scalar_positive h y
    linarith
  have hab : a ≤ b := by
    have h1 := (hcmp (x (phi k))).1.trans (hcmp (x (phi k))).2
    have h2 := (div_le_iff₀ hu0pos).mp h1
    rwa [div_mul_cancel₀ b hu0pos.ne'] at h2
  have hdiv_a : 0 < a/C₀ := div_pos ha hC₀
  have hdiv_b : 0 < b/C₀ := div_pos hb hC₀
  have h12 : -(2*b/C₀) ≤ -(a/C₀) := by
    have h1 : a/C₀ ≤ 2*b/C₀ := div_le_div_of_nonneg_right (by linarith) hC₀.le
    linarith
  have ht2neg : -(a/C₀) ≤ 0 := by linarith
  have ht1neg : -(2*b/C₀) ≤ 0 := h12.trans ht2neg
  have hzero := compatible_flow_zero h p₀ (x (phi k)) (metricScalarAt g (x (phi k)))⁻¹
  -- the value at the later time
  have hv2 : shiftedPotential f p₀ ((compatibleSteadyFlow h).phi
      ((metricScalarAt g (x (phi k)))⁻¹ * -(a/C₀)) (x (phi k))) ≤
      2 * shiftedPotential f p₀ (x (phi k)) := by
    have h1 := (compatible_flow_between h p₀ (x (phi k)) hr.le henergy ht2neg).2
    rw [hzero] at h1
    have e1 : C₀ * (metricScalarAt g (x (phi k)))⁻¹ * (0 - -(a/C₀)) =
        (metricScalarAt g (x (phi k)))⁻¹ * a := by
      field_simp
      ring
    rw [e1] at h1
    linarith
  -- the value at the earlier time
  have hlow : ∀ y : M, shiftedPotential f p₀ (x (phi k)) ≤ shiftedPotential f p₀ y →
      C₀/2 ≤ g.inner y (gradFun g f y) (gradFun g f y) := by
    intro y hy
    have huy : 0 < shiftedPotential f p₀ y := lt_of_lt_of_le one_pos (hu y)
    have h4 : 2*b/C₀ ≤ shiftedPotential f p₀ y := hub.trans hy
    have h5 := (div_le_iff₀ hC₀).mp h4
    have h3 : b / shiftedPotential f p₀ y ≤ C₀/2 := by
      rw [div_le_iff₀ huy]
      linarith
    have h6 := (hcmp y).2
    have h7 := hid y
    linarith
  have hv1 : 2 * shiftedPotential f p₀ (x (phi k)) ≤ shiftedPotential f p₀
      ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * -(2*b/C₀))
        (x (phi k))) := by
    have h1 := compatible_flow_growth h p₀ (x (phi k)) (c := C₀/2) hr.le ht1neg hlow le_rfl
    rw [hzero] at h1
    have e1 : C₀/2 * (metricScalarAt g (x (phi k)))⁻¹ * (0 - -(2*b/C₀)) =
        (metricScalarAt g (x (phi k)))⁻¹ * b := by
      field_simp
      ring
    rw [e1] at h1
    linarith
  obtain ⟨t, ht, hteq⟩ := compatible_flow_ivt h p₀ (x (phi k))
    (metricScalarAt g (x (phi k)))⁻¹ h12 hv2 hv1
  have hlev : paperPotential f ((compatibleSteadyFlow h).phi
      ((metricScalarAt g (x (phi k)))⁻¹ * t) (x (phi k))) =
      2 * shiftedPotential f p₀ (x (phi k)) - (1 - paperPotential f p₀) := by
    have h1 : paperPotential f ((compatibleSteadyFlow h).phi
        ((metricScalarAt g (x (phi k)))⁻¹ * t) (x (phi k))) + (1 - paperPotential f p₀) =
        2 * shiftedPotential f p₀ (x (phi k)) := hteq
    linarith
  rw [← hlev] at hconn ⊢
  have hπ : 0 < Real.pi + 1 := by
    have := Real.pi_pos
    linarith
  have hsq : Real.sqrt (2*(1-t)) ≤ Real.sqrt (2*(1 + 2*b/C₀)) :=
    Real.sqrt_le_sqrt (by linarith [ht.1])
  have herr' : B' * Real.sqrt (2*(1-t)) * (Real.pi + 1) < |s| * 1 := by
    rw [mul_one]
    exact lt_of_le_of_lt
      (mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hsq hB') hπ.le) herr
  exact steady_cgh_level_deviation h p x Phi hsrc htgt e mark hmark k (ht.2.trans ht2neg)
    one_pos hbuf hB' one_pos (by norm_num) herr'
    (fun θ ζ hζ => hQ t ht θ ζ (abs_le.mp (by rwa [inv_one] at hζ))) hconn V hD (hV t ht)

/-- **The deviation on a whole level along a sequence of solutions on sublevels.** -/
theorem steady_level_estimate_along_sequence (h : SteadyNoncollapsed3 g f κ)
    (p₀ : M) {a b C₀ : ℝ} (ha : 0 < a) (hb : 0 < b) (hC₀ : 0 < C₀)
    (hcmp : ∀ y : M, a / shiftedPotential f p₀ y ≤ metricScalarAt g y ∧
      metricScalarAt g y ≤ b / shiftedPotential f p₀ y)
    (hu : ∀ y : M, 1 ≤ shiftedPotential f p₀ y)
    (hid : ∀ y : M, metricScalarAt g y + g.inner y (gradFun g f y) (gradFun g f y) = C₀)
    {lam B C₁ : ℝ} (hlam1 : 1 < lam) (hlamt : 2 + 4*b/C₀ ≤ lam) (hB : 0 ≤ B)
    (x : ℕ → M) (V : ℕ → SmoothVectorField M) (d ρ : ℕ → ℝ)
    (hx : Tendsto (fun m => shiftedPotential f p₀ (x m)) atTop atTop)
    (hρ : ∀ m, ρ m = (2 + C₀*lam/a) * shiftedPotential f p₀ (x m))
    (hdrift : ∀ m (q : M), shiftedPotential f p₀ q ≤ ρ m →
      Real.sqrt (g.inner q (vectorDrift g f (V m) q) (vectorDrift g f (V m) q)) ≤
        B*(shiftedPotential f p₀ q)^(-(9/16:ℝ)))
    (hbound : ∀ m (q : M), shiftedPotential f p₀ q ≤ ρ m →
      metricFieldNorm g (V m) q ≤ C₁ * d m)
    (hd : ∀ m, ((metricScalarAt g (x m))⁻¹)^(15/32:ℝ) ≤ d m) :
    ∃ m, levelVectorDeviation g f (V m)
        (2 * shiftedPotential f p₀ (x m) - (1 - paperPotential f p₀)) ≤
      Real.sqrt ((2*weakWindowConstant*C₁^2*(1 + 2*b/C₀) + 1)/lam) * d m := by
  classical
  have hlam0 : 0 < lam := by linarith
  have hdiv_a : 0 < a/C₀ := div_pos ha hC₀
  have hdiv_b : 0 < b/C₀ := div_pos hb hC₀
  have hdiv_2b : 0 < 2*b/C₀ := div_pos (by linarith) hC₀
  have hT1 : 0 < 1 + 2*b/C₀ := by linarith
  have hK := weakWindowConstant_nonneg
  have hKC : 0 ≤ weakWindowConstant*C₁^2*(1 + 2*b/C₀) :=
    mul_nonneg (mul_nonneg hK (sq_nonneg _)) hT1.le
  have henergy : ∀ y, g.inner y (gradFun g f y) (gradFun g f y) ≤ C₀ := fun y => by
    have h1 := hid y
    have h2 := steady_scalar_positive h y
    linarith
  -- the sequence escapes
  have hxF : Tendsto (fun m => paperPotential f (x m)) atTop atTop := by
    have h1 := tendsto_atTop_add_const_right atTop (-(1 - paperPotential f p₀)) hx
    refine h1.congr (fun m => ?_)
    change paperPotential f (x m) + (1 - paperPotential f p₀) + -(1 - paperPotential f p₀) = _
    ring
  have hescape := steady_escape_of_potential_tendsto h p₀ x hxF
  obtain ⟨P, phi, hphi, Phi, R, bf, hsrc, htgt, co, mark, e, hmark, hmodel, Cax, hCax, A, H⟩ :=
    steady_normalized_CGH_field_potential_estimate h p₀ x hescape
  -- the sequences along the CGH indices
  obtain ⟨V', hV'⟩ : ∃ V' : ℕ → SmoothVectorField M, ∀ k, V' k = V (phi k) := ⟨_, fun _ => rfl⟩
  obtain ⟨d', hd'⟩ : ∃ d' : ℕ → ℝ, ∀ k, d' k = d (phi k) := ⟨_, fun _ => rfl⟩
  obtain ⟨ρ', hρ'⟩ : ∃ ρ' : ℕ → ℝ, ∀ k, ρ' k = ρ (phi k) := ⟨_, fun _ => rfl⟩
  have hdr' : ∀ k, ((metricScalarAt g (x (phi k)))⁻¹)^(15/32:ℝ) ≤ d' k := fun k => by
    rw [hd']
    exact hd _
  have hdpos : ∀ k, 0 < d' k := fun k =>
    (Real.rpow_pos_of_pos (inv_pos.mpr (steady_scalar_positive h _)) _).trans_le (hdr' k)
  have hsource' : ∀ k (q : M), shiftedPotential f p₀ q ≤ ρ' k →
      Real.sqrt (g.inner q (vectorDrift g f (V' k) q) (vectorDrift g f (V' k) q)) ≤
        B*(shiftedPotential f p₀ q)^(-(9/16:ℝ)) := fun k q hq => by
    rw [hV']
    exact hdrift _ q (by rw [← hρ']; exact hq)
  have hbound' : ∀ k (q : M), shiftedPotential f p₀ q ≤ ρ' k →
      metricFieldNorm g (V' k) q ≤ C₁ * d' k := fun k q hq => by
    rw [hV', hd']
    exact hbound _ q (by rw [← hρ']; exact hq)
  have hxk : Tendsto (fun k => shiftedPotential f p₀ (x (phi k))) atTop atTop :=
    hx.comp hphi.tendsto_atTop
  obtain ⟨b₀⟩ : Nonempty (OrthonormalBasis (Fin 3) ℝ E3) := ⟨EuclideanSpace.basisFun (Fin 3) ℝ⟩
  -- the chart points lie in the sublevels
  have hsub : ∀ {τ₀ : ℝ} (_ : τ₀ ∈ Ico (1-lam) (0:ℝ)) {α : P.M} {y₀ : Model 3}
      {b : OrthonormalBasis (Fin 3) ℝ E3}
      (a' : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b),
      ∀ᶠ n in atTop, ∀ z ∈ parabolicCylinder a'.radius,
        shiftedPotential f p₀ ((compatibleSteadyFlow h).phi
          ((metricScalarAt g (x (phi (co.φ (a'.start+n)))))⁻¹ *
            (shiftedRealCoordinates b τ₀ y₀ z).1)
          ((r17ThreeEquiv M) (Phi.map (co.φ (a'.start+n))
            (((extChartAt (model 3) (a'.center n)).symm (shiftedRealCoordinates b τ₀ y₀ z).2 :
              SourceDomain Phi (co.φ (a'.start+n))) : P.M)))) ≤ ρ' (co.φ (a'.start+n)) := by
    intro τ₀ hτ₀ α y₀ b a'
    obtain ⟨c₁, -, hup⟩ := steady_cgh_flowed_potential_upper h p₀ x Phi R bf hsrc htgt co e
      mark hmark hmodel A b₀ a' p₀ henergy
    have hidx : Tendsto (fun n => co.φ (a'.start+n)) atTop atTop :=
      co.strictMono.tendsto_atTop.comp
        (tendsto_atTop_mono (fun n => Nat.le_add_left n a'.start) tendsto_id)
    filter_upwards [hup, (hxk.comp hidx).eventually (eventually_ge_atTop (c₁^2/a))]
      with n hn hbig
    intro z hz
    refine (hn z hz).trans ?_
    rw [hρ', hρ]
    have hτ : 1 + |τ₀| ≤ lam := by
      rw [abs_of_neg hτ₀.2]
      linarith [hτ₀.1]
    exact room_aux ha hC₀.le (inv_pos.mpr (steady_scalar_positive h _)).le
      (scale_potential_comparison h p₀ hcmp hu _).1 hτ hbig (hu _)
  -- the hypotheses of the cylinder estimate
  have hdecay := fun (τ₀ : ℝ) (hτ₀ : τ₀ ∈ Ico (1-lam) (0:ℝ)) (θ₀ : SpatialNeckSphere) (ζ₀ : ℝ)
      (_ : ζ₀ ∈ Icc (-1:ℝ) 1) =>
    steady_cgh_source_decay_of_sublevel_drift h p₀ x hescape hphi Phi R bf hsrc htgt co
      (A τ₀ hτ₀.2 (e (θ₀, ζ₀)) (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀)))
        (mem_extChartAt_target (I := model 3) (e (θ₀, ζ₀))) b₀)
      V' d' p₀ hB ρ' hsource' hdr' (hsub hτ₀ _)
  have hfield := fun (τ₀ : ℝ) (hτ₀ : τ₀ ∈ Ico (1-lam) (0:ℝ)) (θ₀ : SpatialNeckSphere) (ζ₀ : ℝ)
      (_ : ζ₀ ∈ Icc (-1:ℝ) 1) =>
    steady_cgh_field_bound_of_sublevel h p₀ x Phi R bf hsrc htgt co
      (A τ₀ hτ₀.2 (e (θ₀, ζ₀)) (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀)))
        (mem_extChartAt_target (I := model 3) (e (θ₀, ζ₀))) b₀)
      V' d' hdpos p₀ (C₁ := C₁) ρ' hbound' (hsub hτ₀ _)
  obtain ⟨μ, hμ, hest, sg, hsg, hpair⟩ := H V' d' b₀ (lam := lam) (C := C₁^2) (Lh := 1) hlam1
    (sq_nonneg C₁) zero_le_one hdpos hdecay hfield
  -- the tolerance of the pairing
  have hsC : 0 < Real.sqrt Cax := Real.sqrt_pos.mpr hCax
  have hsT : 0 < Real.sqrt (2*(1 + 2*b/C₀)) := Real.sqrt_pos.mpr (by linarith)
  have hπ : 0 < Real.pi + 1 := by
    have := Real.pi_pos
    linarith
  obtain ⟨εp, hεp⟩ : ∃ εp : ℝ,
      εp = Real.sqrt Cax/(2*Real.sqrt (2*(1 + 2*b/C₀))*(Real.pi + 1)) := ⟨_, rfl⟩
  have hεp0 : 0 < εp := by
    rw [hεp]
    positivity
  have herr : εp * Real.sqrt (2*(1 + 2*b/C₀)) * (Real.pi + 1) < |sg * Real.sqrt Cax| := by
    have habs : |sg * Real.sqrt Cax| = Real.sqrt Cax := by
      rcases hsg with rfl | rfl
      · rw [one_mul, abs_of_pos hsC]
      · rw [neg_one_mul, abs_neg, abs_of_pos hsC]
    have e1 : εp * Real.sqrt (2*(1 + 2*b/C₀)) * (Real.pi + 1) = Real.sqrt Cax/2 := by
      rw [hεp]
      field_simp
    rw [habs, e1]
    linarith
  -- the times
  have ht2 : -(a/C₀) < 0 := by linarith
  have ht1 : 1 - lam/2 ≤ -(2*b/C₀) := by
    have e2 : 4*b/C₀ = 2*(2*b/C₀) := by ring
    rw [e2] at hlamt
    linarith
  have ht1' : 1 - lam ≤ -(2*b/C₀) := by linarith
  have hεf : 0 < (weakWindowConstant*C₁^2*(1 + 2*b/C₀) + 1)/lam :=
    div_pos (by linarith) hlam0
  have hE1 := hest ht1 ht2 _ hεf
  have hE2 := hpair ht1' ht2 εp hεp0
  have hE3 := hμ.tendsto_atTop.eventually (cgh_buffer_eventually Phi R bf hsrc htgt co e 1)
  obtain ⟨c₀, hc₀⟩ := steady_level_isPreconnected h
  have hidx : Tendsto (fun n => co.φ (μ n)) atTop atTop :=
    co.strictMono.tendsto_atTop.comp hμ.tendsto_atTop
  have hE4 := (hxk.comp hidx).eventually
    (eventually_ge_atTop (max (2*b/C₀) (c₀ + (1 - paperPotential f p₀) + 1)))
  obtain ⟨n, h1, h2, h3, h4⟩ := (hE1.and (hE2.and (hE3.and hE4))).exists
  refine ⟨phi (co.φ (μ n)), ?_⟩
  rw [← hV' (co.φ (μ n)), ← hd' (co.φ (μ n))]
  have hd0 := hdpos (co.φ (μ n))
  have hu0 := hu (x (phi (co.φ (μ n))))
  have h4b : c₀ + (1 - paperPotential f p₀) + 1 ≤ shiftedPotential f p₀ (x (phi (co.φ (μ n)))) :=
    (le_max_right _ _).trans h4
  refine steady_level_estimate_at_index h p₀ x Phi hsrc htgt e mark hmark (co.φ (μ n)) p₀ ha hb
    hC₀ hcmp hu hid h3 hεp0.le herr (fun t ht θ ζ hζ => h2 t ht θ ζ hζ)
    ((le_max_left _ _).trans h4) (hc₀ _ (by linarith)) (V' (co.φ (μ n)))
    (mul_nonneg (Real.sqrt_nonneg _) hd0.le) (fun t ht => ?_)
  obtain ⟨ℓ, hℓ⟩ := h1 t ht
  refine ⟨ℓ, fun θ ζ hζ => ?_⟩
  have hcoef : weakWindowConstant*C₁^2*((1-t)/lam) +
      (weakWindowConstant*C₁^2*(1 + 2*b/C₀) + 1)/lam ≤
      (2*weakWindowConstant*C₁^2*(1 + 2*b/C₀) + 1)/lam := by
    have h5 : (1-t)/lam ≤ (1 + 2*b/C₀)/lam :=
      div_le_div_of_nonneg_right (by linarith [ht.1]) hlam0.le
    have h6 := mul_le_mul_of_nonneg_left h5 (mul_nonneg hK (sq_nonneg C₁))
    have e2 : (2*weakWindowConstant*C₁^2*(1 + 2*b/C₀) + 1)/lam =
        weakWindowConstant*C₁^2*((1 + 2*b/C₀)/lam) +
          (weakWindowConstant*C₁^2*(1 + 2*b/C₀) + 1)/lam := by
      field_simp
      ring
    rw [e2]
    linarith
  have h7 := Real.abs_le_sqrt ((hℓ θ ζ hζ).trans
    (mul_le_mul_of_nonneg_right hcoef (sq_nonneg _)))
  rw [Real.sqrt_mul' _ (sq_nonneg _), Real.sqrt_sq hd0.le] at h7
  exact (le_abs_self _).trans h7

end BryantVerification.VectorTransport
