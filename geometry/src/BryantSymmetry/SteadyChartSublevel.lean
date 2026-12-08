import BryantSymmetry.SteadyFieldPotentialEstimate
import BryantSymmetry.SteadyPotentialTime

/-! The points of the common charts lie in a sublevel of the potential.

A solution of the drift equation on a compact sublevel `{u ≤ ρ}` is controlled there only: the
decay of its drift and the barrier bound of the solution hold at the points of the sublevel.
The hypotheses of the cylinder estimate are required at the flowed points of the working
cylinders of the common charts, so these points have to lie in the sublevel.

* `steady_cgh_potential_oscillation`: at a fixed time and on a slab of the cylinder the
  potential in the CGH coordinates oscillates by at most `c √r`, for the whole sequence. Only
  the comparison of the metrics is used.
* `steady_cgh_flowed_potential_upper`: at the flowed points of the working cylinder of a
  common chart centred at the time `τ₀`,

      u ≤ u(x_k) + C₀ r (1 + |τ₀|) + c₁ √r,

  `C₀` a bound of the squared gradient of the potential.
* `steady_cgh_source_decay_of_sublevel_drift`: the coordinate sources of a common chart tend
  to zero when the drift decays on sublevels containing the flowed chart points.
* `steady_cgh_field_bound_of_sublevel`: the normalized fields are bounded in a common chart
  when the fields are bounded on such sublevels. -/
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

variable {τ₀ : ℝ}

/-- The time coordinate of a point of a chart cylinder. -/
theorem shiftedRealCoordinates_fst (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3)
    (z : ST) : (shiftedRealCoordinates b τ y₀ z).1 = τ + z.fst := rfl

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

omit [SigmaCompactSpace M] in
/-- Three steps along the flow: from a time `t ≥ -1 - |τ₀|` to the time `-1`, from a point to
a reference point at the time `-1`, and from the time `-1` to the time `0`. -/
theorem flow_three_step (flow : EternalRicciFlow g f) (p₀ : M) {C₀ r : ℝ} (hr : 0 ≤ r)
    (henergy : ∀ y, g.inner y (gradFun g f y) (gradFun g f y) ≤ C₀) (Y Y₀ x₀ : M)
    {t τ c : ℝ} (ht1 : -1 - t ≤ |τ|)
    (hosc : paperPotential f (flow.phi (r * -1) Y) ≤ paperPotential f (flow.phi (r * -1) Y₀) + c)
    (hY₀ : Y₀ = x₀) :
    shiftedPotential f p₀ (flow.phi (r*t) Y) ≤
      shiftedPotential f p₀ x₀ + C₀*r*(1+|τ|) + c := by
  have hC : 0 ≤ C₀ := (metric_inner_self_nonneg g Y (gradFun g f Y)).trans (henergy Y)
  have hCr : 0 ≤ C₀*r := mul_nonneg hC hr
  have hu : ∀ y : M, shiftedPotential f p₀ y =
      paperPotential f y + (1 - paperPotential f p₀) := fun y => rfl
  -- from the time t to the time -1
  have h1 : shiftedPotential f p₀ (flow.phi (r*t) Y) ≤
      shiftedPotential f p₀ (flow.phi (r * -1) Y) + C₀*r*|τ| := by
    by_cases ht : -1 ≤ t
    · have h := (flow_potential_between flow p₀ Y hr henergy ht).1
      have h' := mul_nonneg hCr (abs_nonneg τ)
      linarith
    · have ht' : t ≤ -1 := (not_le.mp ht).le
      have h := (flow_potential_between flow p₀ Y hr henergy ht').2
      have h' := mul_le_mul_of_nonneg_left ht1 hCr
      linarith
  -- at the time -1
  have h2 : shiftedPotential f p₀ (flow.phi (r * -1) Y) ≤
      shiftedPotential f p₀ (flow.phi (r * -1) Y₀) + c := by
    rw [hu, hu]
    linarith
  -- from the time -1 to the time 0
  have h3 : shiftedPotential f p₀ (flow.phi (r * -1) x₀) ≤
      shiftedPotential f p₀ x₀ + C₀*r := by
    have h := (flow_potential_between flow p₀ x₀ hr henergy
      (show (-1:ℝ) ≤ 0 by norm_num)).2
    rw [mul_zero, flow.phi_zero] at h
    have e1 : C₀*r*(0 - -1) = C₀*r := by ring
    rw [e1] at h
    exact h
  rw [hY₀] at h2
  have e2 : C₀*r*(1+|τ|) = C₀*r + C₀*r*|τ| := by ring
  rw [e2]
  linarith

section Native
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

omit [SigmaCompactSpace M] in
/-- The squared gradient for the metric and the potential of the compatible flow. -/
theorem compatible_energy_eq (y : M) :
    (Diffeomorph.pullbackMetricCross (r17ThreeMetric g) (r17ThreeEquiv M).symm).inner y
      (gradFun (Diffeomorph.pullbackMetricCross (r17ThreeMetric g) (r17ThreeEquiv M).symm)
        ((r17ThreePotential f).comp (r17ThreeEquiv M).symm.toContMDiffMap) y)
      (gradFun (Diffeomorph.pullbackMetricCross (r17ThreeMetric g) (r17ThreeEquiv M).symm)
        ((r17ThreePotential f).comp (r17ThreeEquiv M).symm.toContMDiffMap) y) =
      g.inner y (gradFun g f y) (gradFun g f y) := by
  rw [compatibleSteadyMetric_eq, compatibleSteadyPotential_eq]

omit [SigmaCompactSpace M] in
/-- The bound of the squared gradient, for the metric and the potential of the compatible
flow. -/
theorem compatible_energy {C₀ : ℝ}
    (henergy : ∀ y, g.inner y (gradFun g f y) (gradFun g f y) ≤ C₀) (y : M) :
    (Diffeomorph.pullbackMetricCross (r17ThreeMetric g) (r17ThreeEquiv M).symm).inner y
      (gradFun (Diffeomorph.pullbackMetricCross (r17ThreeMetric g) (r17ThreeEquiv M).symm)
        ((r17ThreePotential f).comp (r17ThreeEquiv M).symm.toContMDiffMap) y)
      (gradFun (Diffeomorph.pullbackMetricCross (r17ThreeMetric g) (r17ThreeEquiv M).symm)
        ((r17ThreePotential f).comp (r17ThreeEquiv M).symm.toContMDiffMap) y) ≤ C₀ :=
  (compatible_energy_eq y).le.trans (henergy y)

/-- `flow_three_step` for the compatible flow of the soliton. -/
theorem compatible_flow_three_step (h : SteadyNoncollapsed3 g f κ) (p₀ : M) {C₀ r : ℝ}
    (hr : 0 ≤ r) (henergy : ∀ y, g.inner y (gradFun g f y) (gradFun g f y) ≤ C₀)
    (Y Y₀ x₀ : M) {t τ c : ℝ} (ht1 : -1 - t ≤ |τ|)
    (hosc : paperPotential f ((compatibleSteadyFlow h).phi (r * -1) Y) ≤
      paperPotential f ((compatibleSteadyFlow h).phi (r * -1) Y₀) + c)
    (hY₀ : Y₀ = x₀) :
    shiftedPotential f p₀ ((compatibleSteadyFlow h).phi (r*t) Y) ≤
      shiftedPotential f p₀ x₀ + C₀*r*(1+|τ|) + c :=
  flow_three_step (compatibleSteadyFlow h) p₀ hr (compatible_energy henergy) Y Y₀ x₀ ht1 hosc
    hY₀

/-- `flow_potential_between` for the compatible flow of the soliton. -/
theorem compatible_flow_between (h : SteadyNoncollapsed3 g f κ) (p₀ x₀ : M) {C₀ r : ℝ}
    (hr : 0 ≤ r) (henergy : ∀ y, g.inner y (gradFun g f y) (gradFun g f y) ≤ C₀) {s₁ s₂ : ℝ}
    (h12 : s₁ ≤ s₂) :
    shiftedPotential f p₀ ((compatibleSteadyFlow h).phi (r*s₂) x₀) ≤
        shiftedPotential f p₀ ((compatibleSteadyFlow h).phi (r*s₁) x₀) ∧
      shiftedPotential f p₀ ((compatibleSteadyFlow h).phi (r*s₁) x₀) ≤
        shiftedPotential f p₀ ((compatibleSteadyFlow h).phi (r*s₂) x₀) + C₀*r*(s₂ - s₁) :=
  flow_potential_between (compatibleSteadyFlow h) p₀ x₀ hr (compatible_energy henergy) h12

/-- `flow_potential_growth` for the compatible flow of the soliton. -/
theorem compatible_flow_growth (h : SteadyNoncollapsed3 g f κ) (p₀ x₀ : M) {c r : ℝ}
    (hr : 0 ≤ r) {s₁ s₂ : ℝ} (h12 : s₁ ≤ s₂)
    (hlow : ∀ y : M, shiftedPotential f p₀ x₀ ≤ shiftedPotential f p₀ y →
      c ≤ g.inner y (gradFun g f y) (gradFun g f y))
    (hs₂ : s₂ ≤ 0) :
    shiftedPotential f p₀ ((compatibleSteadyFlow h).phi (r*s₂) x₀) + c*r*(s₂ - s₁) ≤
      shiftedPotential f p₀ ((compatibleSteadyFlow h).phi (r*s₁) x₀) := by
  refine flow_potential_growth (compatibleSteadyFlow h) p₀ x₀ hr h12 (fun s hs => ?_)
  rw [compatible_energy_eq]
  exact hlow _ (compatible_flow_potential_mono h p₀ x₀ hr (hs.2.trans hs₂))

/-- `flow_potential_ivt` for the compatible flow of the soliton. -/
theorem compatible_flow_ivt (h : SteadyNoncollapsed3 g f κ) (p₀ x₀ : M) (r : ℝ)
    {s₁ s₂ v : ℝ} (h12 : s₁ ≤ s₂)
    (h2 : shiftedPotential f p₀ ((compatibleSteadyFlow h).phi (r*s₂) x₀) ≤ v)
    (h1 : v ≤ shiftedPotential f p₀ ((compatibleSteadyFlow h).phi (r*s₁) x₀)) :
    ∃ s ∈ Icc s₁ s₂, shiftedPotential f p₀ ((compatibleSteadyFlow h).phi (r*s) x₀) = v :=
  flow_potential_ivt (compatibleSteadyFlow h) p₀ x₀ r h12 h2 h1

/-- The normalized native source is small where the flowed potential is at least `c r`, when
the drift decays on a set containing the flowed point. -/
theorem steadyNativeSource_bound_at (h : SteadyNoncollapsed3 g f κ) (p₀ : M) {r d c B : ℝ}
    (hr : 1 ≤ r) (hc : 0 < c) (hB : 0 ≤ B) (hd : r^(15/32:ℝ) ≤ d) (V : SmoothVectorField M)
    (t : ℝ) (y : M)
    (hwindow : c*r ≤ shiftedPotential f p₀ ((compatibleSteadyFlow h).phi (r*t) ((r17ThreeEquiv M) y)))
    (S : Set M)
    (hsource : ∀ q ∈ S, Real.sqrt (g.inner q (vectorDrift g f V q) (vectorDrift g f V q)) ≤
      B*(shiftedPotential f p₀ q)^(-(9/16:ℝ)))
    (hmem : (compatibleSteadyFlow h).phi (r*t) ((r17ThreeEquiv M) y) ∈ S) :
    Real.sqrt ((scaleMetric r⁻¹ (inv_pos.mpr (lt_of_lt_of_le zero_lt_one hr))
      ((r17ThreeFlow h).solution.base.metric (r*t))).inner y
      (steadyNativeSource h r d V t y) (steadyNativeSource h r d V t y)) ≤
      B*c^(-(9/16:ℝ))*r^(-(1/32:ℝ)) := by
  have hr0 : 0 < r := lt_of_lt_of_le zero_lt_one hr
  rw [← compatibleSteadyFlow_metric h r hr0 t]
  change Real.sqrt ((Diffeomorph.pullbackMetricCross
      (normalizedSolitonMetric (compatibleSteadyFlow h) r hr0 t) (r17ThreeEquiv M)).inner y
      (pullbackVector (r17ThreeEquiv M) (normalizedSolitonSource (compatibleSteadyFlow h) r d V t) y)
      (pullbackVector (r17ThreeEquiv M) (normalizedSolitonSource (compatibleSteadyFlow h) r d V t) y))
      ≤ _
  rw [pullbackVector_inner]
  have hs₀ : ∀ q ∈ S, Real.sqrt
      ((Diffeomorph.pullbackMetricCross (r17ThreeMetric g) (r17ThreeEquiv M).symm).inner q
        (vectorDrift (Diffeomorph.pullbackMetricCross (r17ThreeMetric g) (r17ThreeEquiv M).symm)
          ((r17ThreePotential f).comp (r17ThreeEquiv M).symm.toContMDiffMap) V q)
        (vectorDrift (Diffeomorph.pullbackMetricCross (r17ThreeMetric g) (r17ThreeEquiv M).symm)
          ((r17ThreePotential f).comp (r17ThreeEquiv M).symm.toContMDiffMap) V q)) ≤
      B*(shiftedPotential ((r17ThreePotential f).comp (r17ThreeEquiv M).symm.toContMDiffMap)
        p₀ q)^(-(9/16:ℝ)) := by
    intro q hq
    rw [compatibleSteadyMetric_eq, compatibleSteadyPotential_eq]
    exact hsource q hq
  exact normalizedSolitonSource_bound (compatibleSteadyFlow h) p₀ hr hc hB hd V t _ hwindow
    (hs₀ _ hmem)

end Native

attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

section Generic

variable {X : PointedFlowSeq.{u,0,0} (I := I3)} {P : PointedRiemannianManifold.{u,0,0} I3}
  {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi) (R : SmoothRiemannianMetric I3 P.M)
  (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
  (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
  (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ P.M)

variable {α : P.M} {y₀ : Model 3} {b : OrthonormalBasis (Fin 3) ℝ E3}

/-- The closed quarter cylinder of a common chart lies in its working cylinder. -/
theorem cgh_quarter_subset (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b) :
    closedParabolicCylinder (V := E3) (a.radius/4) ⊆ parabolicCylinder a.radius :=
  closedParabolicCylinder_subset (by linarith [a.radius_pos]) (by linarith [a.radius_pos])

/-- From some index on the source domains contain the image of a buffer of the cylinder. -/
theorem cgh_buffer_eventually (ε : ℝ) :
    ∀ᶠ n in atTop, ∀ q ∈ spatialNeckBuffer ε, e q ∈ sourceOpen Phi (co.φ n) := by
  have hK : IsCompact (e '' ((univ : Set SpatialNeckSphere) ×ˢ Icc (-ε⁻¹-1) (ε⁻¹+1))) :=
    (isCompact_univ.prod isCompact_Icc).image e.continuous
  obtain ⟨k0, hk0⟩ := Phi.source_subset hK
  filter_upwards [co.strictMono.tendsto_atTop.eventually (eventually_ge_atTop k0)] with n hn
  intro q hq
  have hq' : -ε⁻¹-1 < q.2 ∧ q.2 < ε⁻¹+1 := hq
  exact hk0 _ hn ⟨q, ⟨mem_univ _, hq'.1.le, hq'.2.le⟩, rfl⟩

/-- The axial heights of the points of the working cylinder of a common chart are bounded. -/
theorem cgh_chart_height_bound (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b) :
    ∃ H : ℝ, ∀ z ∈ parabolicCylinder a.radius,
      |(e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ₀ y₀ z).2)).2| ≤ H := by
  have hsub : closedParabolicCylinder (V := E3) a.radius ⊆ parabolicCylinder a.outer :=
    closedParabolicCylinder_subset a.radius_pos.le a.radius_lt_outer
  have hcrd : Continuous (shiftedRealCoordinates b τ₀ y₀) :=
    continuous_iff_continuousAt.mpr fun w =>
      (shiftedRealCoordinates_hasFDerivAt b τ₀ y₀ w).continuousAt
  have h1 : ContinuousOn (fun z => (extChartAt (model 3) α).symm
      (shiftedRealCoordinates b τ₀ y₀ z).2) (closedParabolicCylinder (V := E3) a.radius) :=
    (continuousOn_extChartAt_symm (I := model 3) α).comp
      (continuous_snd.comp hcrd).continuousOn
      (fun z hz => (cgh_common_chart_point Phi R bf hsrc htgt co α y₀ b a 0 z (hsub hz)).1)
  have hc : ContinuousOn (fun z => (e.symm ((extChartAt (model 3) α).symm
      (shiftedRealCoordinates b τ₀ y₀ z).2)).2) (closedParabolicCylinder (V := E3) a.radius) :=
    continuous_snd.comp_continuousOn (e.symm.continuous.comp_continuousOn h1)
  obtain ⟨H, hH⟩ := (closedParabolicCylinder_compact a.radius).exists_bound_of_continuousOn hc
  refine ⟨H, fun z hz => ?_⟩
  have h2 := hH z (parabolicCylinder_subset_closed a.radius hz)
  rwa [Real.norm_eq_abs] at h2

end Generic

/-- **The oscillation of the potential in the CGH coordinates on a slab at a fixed time** is
`O(√r)`, for the whole sequence. -/
theorem steady_cgh_potential_oscillation (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
    (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ P.M)
    (hmodel : ∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) e =
      scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num)))
    (A : ∀ (τ₀ : ℝ), τ₀ < 0 → ∀ (α : P.M) (y₀ : Model 3),
      y₀ ∈ (extChartAt (model 3) α).target → ∀ b : OrthonormalBasis (Fin 3) ℝ E3,
      CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b)
    (b₀ : OrthonormalBasis (Fin 3) ℝ E3) {ts : ℝ} (hts : ts < 0) {ε : ℝ} (hε : 0 < ε) :
    ∃ c : ℝ, 0 ≤ c ∧ ∀ᶠ n in atTop, ∀ (θ θ' : SpatialNeckSphere) (ζ : ℝ), |ζ| ≤ ε⁻¹ →
      |paperPotential f ((compatibleSteadyFlow h).phi
            ((metricScalarAt g (x (phi (co.φ n))))⁻¹ * ts)
            ((r17ThreeEquiv M) (Phi.map (co.φ n) (e (θ, ζ))))) -
          paperPotential f ((compatibleSteadyFlow h).phi
            ((metricScalarAt g (x (phi (co.φ n))))⁻¹ * ts)
            ((r17ThreeEquiv M) (Phi.map (co.φ n) (e (θ', 0)))))| ≤
        c * Real.sqrt ((metricScalarAt g (x (phi (co.φ n))))⁻¹) := by
  obtain ⟨CE, hCE, haxis⟩ := steady_cgh_axis_norm_le h p x Phi hsrc htgt
  have hslab := cgh_slab_of_charts Phi R bf hsrc htgt co e A b₀
    (SlabMetricBound Phi hsrc htgt e) (μ := fun n => n) tendsto_id (t₁ := ts) (t₂ := ts)
    (L := ε⁻¹) hts
    (fun τ₀ hτ₀ θ₀ ζ₀ _ => cgh_chart_slab_metric Phi R bf hsrc htgt co e rfl hmodel
      (A τ₀ (lt_of_le_of_lt hτ₀.2 hts) (e (θ₀, ζ₀))
        (extChartAt (model 3) (e (θ₀, ζ₀)) (e (θ₀, ζ₀)))
        (mem_extChartAt_target (I := model 3) (e (θ₀, ζ₀))) b₀)
      (closedParabolicCylinder_compact _) (cgh_quarter_subset Phi R bf hsrc htgt co _)
      (μ := fun n => n) tendsto_id)
  have hπ : 0 ≤ Real.pi + ε⁻¹ := add_nonneg Real.pi_pos.le (inv_pos.mpr hε).le
  refine ⟨Real.sqrt (2*CE) * Real.sqrt (2*(1-ts)) * (Real.pi + ε⁻¹),
    mul_nonneg (mul_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)) hπ, ?_⟩
  filter_upwards [hslab, cgh_buffer_eventually Phi R bf hsrc htgt co e ε] with n hn hbuf
  intro θ θ' ζ hζ
  have hh := steady_cgh_potential_height h p x Phi hsrc htgt e (co.φ n) hts.le hε hbuf
    (s := 0) (B := Real.sqrt (2*CE)) (Real.sqrt_nonneg _)
    (fun θ₁ ζ₁ hζ₁ => by
      obtain ⟨y, hy, hm⟩ := hn ts ⟨le_rfl, le_rfl⟩ θ₁ ζ₁ (abs_le.mp hζ₁)
      exact ⟨y, hy, slabPairing_of_metric h p x Phi hsrc htgt e haxis (co.φ n) ts y hm⟩)
    θ θ' hζ
  rw [zero_mul, zero_mul, sub_zero] at hh
  refine hh.trans ?_
  have h1 : Real.pi + |ζ| ≤ Real.pi + ε⁻¹ := by linarith
  have h2 : 0 ≤ Real.sqrt (2*CE) * Real.sqrt (2*(1-ts)) *
      Real.sqrt ((metricScalarAt g (x (phi (co.φ n))))⁻¹) :=
    mul_nonneg (mul_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)) (Real.sqrt_nonneg _)
  calc Real.sqrt (2*CE) * Real.sqrt (2*(1-ts)) *
        Real.sqrt ((metricScalarAt g (x (phi (co.φ n))))⁻¹) * (Real.pi + |ζ|)
      ≤ Real.sqrt (2*CE) * Real.sqrt (2*(1-ts)) *
        Real.sqrt ((metricScalarAt g (x (phi (co.φ n))))⁻¹) * (Real.pi + ε⁻¹) :=
        mul_le_mul_of_nonneg_left h1 h2
    _ = Real.sqrt (2*CE) * Real.sqrt (2*(1-ts)) * (Real.pi + ε⁻¹) *
        Real.sqrt ((metricScalarAt g (x (phi (co.φ n))))⁻¹) := by ring

/-- **The upper potential window at the chart points.** -/
theorem steady_cgh_flowed_potential_upper (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
    (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ P.M) (mark : SpatialNeckSphere)
    (hmark : e (mark, 0) = P.basepoint)
    (hmodel : ∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) e =
      scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num)))
    (A : ∀ (τ₀ : ℝ), τ₀ < 0 → ∀ (α : P.M) (y₀ : Model 3),
      y₀ ∈ (extChartAt (model 3) α).target → ∀ b : OrthonormalBasis (Fin 3) ℝ E3,
      CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b)
    (b₀ : OrthonormalBasis (Fin 3) ℝ E3)
    {α : P.M} {y₀ : Model 3} {b : OrthonormalBasis (Fin 3) ℝ E3}
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b) (p₀ : M) {C₀ : ℝ}
    (henergy : ∀ y, g.inner y (gradFun g f y) (gradFun g f y) ≤ C₀) :
    ∃ c₁ : ℝ, 0 ≤ c₁ ∧ ∀ᶠ n in atTop, ∀ z ∈ parabolicCylinder a.radius,
      shiftedPotential f p₀ ((compatibleSteadyFlow h).phi
          ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹ *
            (shiftedRealCoordinates b τ₀ y₀ z).1)
          ((r17ThreeEquiv M) (Phi.map (co.φ (a.start+n))
            (((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b τ₀ y₀ z).2 :
              SourceDomain Phi (co.φ (a.start+n))) : P.M)))) ≤
        shiftedPotential f p₀ (x (phi (co.φ (a.start+n)))) +
          C₀ * (metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹ * (1 + |τ₀|) +
          c₁ * Real.sqrt ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹) := by
  obtain ⟨H, hH⟩ := cgh_chart_height_bound Phi R bf hsrc htgt co e a
  have hε : (0:ℝ) < (max H 1)⁻¹ := inv_pos.mpr (lt_of_lt_of_le one_pos (le_max_right _ _))
  obtain ⟨c, hc, hosc⟩ := steady_cgh_potential_oscillation h p x Phi R bf hsrc htgt co e hmodel
    A b₀ (ts := -1) (by norm_num) hε
  have hidx : Tendsto (fun n => a.start+n) atTop atTop :=
    tendsto_atTop_mono (fun n => Nat.le_add_left n a.start) tendsto_id
  refine ⟨c, hc, ?_⟩
  filter_upwards [hidx.eventually hosc] with n hn
  intro z hz
  have hr : 0 < (metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹ :=
    inv_pos.mpr (steady_scalar_positive h _)
  have hzo : z ∈ parabolicCylinder a.outer :=
    parabolicCylinder_mono a.radius_pos.le a.radius_lt_outer.le hz
  obtain ⟨hyα, hpt⟩ := cgh_common_chart_point Phi R bf hsrc htgt co α y₀ b a n z hzo
  obtain ⟨q, hq⟩ : ∃ q : SpatialNeckCylinder,
      q = e.symm ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ₀ y₀ z).2) :=
    ⟨_, rfl⟩
  have heq : e q = (extChartAt (model 3) α).symm (shiftedRealCoordinates b τ₀ y₀ z).2 := by
    rw [hq, e.apply_symm_apply]
  have hqH : |q.2| ≤ (max H 1)⁻¹⁻¹ := by
    rw [inv_inv, hq]
    exact (hH z hz).trans (le_max_left _ _)
  rw [hpt, ← heq]
  -- the time of the point
  have ht1 : -1 - (shiftedRealCoordinates b τ₀ y₀ z).1 ≤ |τ₀| := by
    rw [shiftedRealCoordinates_fst]
    have h1 : |z.fst| < a.radius^2 := hz.1
    have h2 : a.radius^2 ≤ 1 := by
      have := a.radius_pos
      have := a.radius_le_one
      nlinarith
    have h3 := (abs_lt.mp h1).1
    have h4 := neg_abs_le τ₀
    linarith
  have hosc' := (abs_le.mp (hn q.1 mark q.2 hqH)).2
  exact compatible_flow_three_step h p₀ hr.le henergy
    ((r17ThreeEquiv M) (Phi.map (co.φ (a.start+n)) (e q)))
    ((r17ThreeEquiv M) (Phi.map (co.φ (a.start+n)) (e (mark, 0)))) (x (phi (co.φ (a.start+n))))
    ht1 (sub_le_iff_le_add'.mp hosc') (by rw [hmark, steady_cgh_basepoint h p x Phi])

/-- The transported source in the CGH source metric, when the drift decays on a set containing
the flowed point. -/
theorem steady_cgh_source_bound_flowed_at (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (p₀ : M) {c B d : ℝ} (hc : 0 < c) (hB : 0 ≤ B) (V : SmoothVectorField M) (S : Set M)
    (hsource : ∀ q ∈ S, Real.sqrt (g.inner q (vectorDrift g f V q) (vectorDrift g f V q)) ≤
      B*(shiftedPotential f p₀ q)^(-(9/16:ℝ)))
    (k : ℕ) (hr : 1 ≤ (metricScalarAt g (x (phi k)))⁻¹)
    (hd : ((metricScalarAt g (x (phi k)))⁻¹)^(15/32:ℝ) ≤ d) (t : ℝ)
    (y : SourceDomain Phi k)
    (hwindow : c*(metricScalarAt g (x (phi k)))⁻¹ ≤
      shiftedPotential f p₀ ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t)
        ((r17ThreeEquiv M) (Phi.map k (y : P.M)))))
    (hmem : (compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t)
        ((r17ThreeEquiv M) (Phi.map k (y : P.M))) ∈ S) :
    Real.sqrt ((supMetric (sourceMetric Phi hsrc htgt k t)).inner y
      (cghSupVector Phi k (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) d V t) y)
      (cghSupVector Phi k (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) d V t) y))
      ≤ B*c^(-(9/16:ℝ))*((metricScalarAt g (x (phi k)))⁻¹)^(-(1/32:ℝ)) := by
  rw [cghSupVector_inner, steadyNormalizedSeq_metric_scalar]
  simpa only [inv_inv] using
    steadyNativeSource_bound_at h p₀ hr hc hB hd V t (Phi.map k (y : P.M)) hwindow S hsource hmem

/-- **The coordinate sources of a common chart tend to zero, from the decay of the drift on
sublevels containing the flowed chart points.** -/
theorem steady_cgh_source_decay_of_sublevel_drift (h : SteadyNoncollapsed3 g f κ) (p : M)
    (x : ℕ → M)
    (hescape : Tendsto (fun n => (riemannianEDistOf g p (x n)).toReal) atTop atTop)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ} (hphi : StrictMono phi)
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
    {α : P.M} {y₀ : Model 3} {b : OrthonormalBasis (Fin 3) ℝ E3}
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b)
    (V : ℕ → SmoothVectorField M) (d : ℕ → ℝ) (p₀ : M) {B : ℝ} (hB : 0 ≤ B) (ρ : ℕ → ℝ)
    (hsource : ∀ k (q : M), shiftedPotential f p₀ q ≤ ρ k →
      Real.sqrt (g.inner q (vectorDrift g f (V k) q) (vectorDrift g f (V k) q)) ≤
        B*(shiftedPotential f p₀ q)^(-(9/16:ℝ)))
    (hd : ∀ k, ((metricScalarAt g (x (phi k)))⁻¹)^(15/32:ℝ) ≤ d k)
    (hsub : ∀ᶠ n in atTop, ∀ z ∈ parabolicCylinder a.radius,
      shiftedPotential f p₀ ((compatibleSteadyFlow h).phi
          ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹ *
            (shiftedRealCoordinates b τ₀ y₀ z).1)
          ((r17ThreeEquiv M) (Phi.map (co.φ (a.start+n))
            (((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b τ₀ y₀ z).2 :
              SourceDomain Phi (co.φ (a.start+n))) : P.M)))) ≤ ρ (co.φ (a.start+n))) :
    ∃ src : ℕ → ℝ, Tendsto src atTop (𝓝 0) ∧ ∀ᶠ n in atTop, ∀ k z,
      z ∈ parabolicCylinder a.radius →
      ‖vectorFamilyEuclidean (fun t => cghSupVector Phi (co.φ (a.start+n))
        (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹)
          (d (co.φ (a.start+n))) (V (co.φ (a.start+n))) t)) (a.center n) b τ₀ y₀ k z‖ ≤ src n := by
  obtain ⟨c, hc, hwin⟩ :=
    steady_cgh_flowed_potential_window h p x hescape hphi Phi R bf hsrc htgt co a p₀
  have hidx : Tendsto (fun n => a.start+n) atTop atTop :=
    tendsto_atTop_mono (fun n => Nat.le_add_left n a.start) tendsto_id
  have hrinf : Tendsto (fun n => (metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹) atTop atTop :=
    (steady_normalization_scale_diverges h p x hescape).comp
      (hphi.tendsto_atTop.comp (co.strictMono.tendsto_atTop.comp hidx))
  have he : Tendsto (fun n => B*c^(-(9/16:ℝ))*
      ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹)^(-(1/32:ℝ))) atTop (𝓝 0) := by
    have hh := ((tendsto_rpow_neg_atTop (by norm_num : (0:ℝ) < 1/32)).comp hrinf).const_mul
      (B*c^(-(9/16:ℝ)))
    simpa only [mul_zero, Function.comp_apply] using hh
  have hsrc0 : Tendsto (fun n => Real.sqrt (9*a.A*(B*c^(-(9/16:ℝ))*
      ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹)^(-(1/32:ℝ)))^2)) atTop (𝓝 0) := by
    have hh := (Real.continuous_sqrt.tendsto _).comp ((he.pow 2).const_mul (9*a.A))
    simpa only [Function.comp_def, ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true, zero_pow,
      mul_zero, Real.sqrt_zero] using hh
  have hro : parabolicCylinder (V := E3) a.radius ⊆ parabolicCylinder a.outer :=
    parabolicCylinder_mono a.radius_pos.le a.radius_lt_outer.le
  refine ⟨_, hsrc0, ?_⟩
  filter_upwards [hrinf.eventually (eventually_ge_atTop 1), hwin, hsub] with n hrn hw hs
  intro j z hz
  have hb := steady_cgh_source_bound_flowed_at h p x Phi hsrc htgt p₀ hc hB
    (V (co.φ (a.start+n))) {q : M | shiftedPotential f p₀ q ≤ ρ (co.φ (a.start+n))}
    (hsource _) (co.φ (a.start+n)) hrn (hd _) (shiftedRealCoordinates b τ₀ y₀ z).1
    ((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b τ₀ y₀ z).2)
    (hw z hz) (hs z hz)
  have hbound := a.bounds n z hz
  have hh := localVectorCoordinates_bound _ (a.center n) b _ (a.chart n z (hro hz)) a.A_pos
    (sq_nonneg _) hbound.1 hbound.2.1 (le_sq_of_sqrt_le hb) j
  simpa only [vectorFamilyEuclidean, complexCoordinateLift, complexModelComponent_apply,
    Complex.norm_real, Real.norm_eq_abs] using hh

/-- **The squared norm of a normalized field through the CGH maps**: the squared norm of the
field at the flowed image of the point, divided by `d²`. -/
theorem steady_cgh_field_inner (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (V : SmoothVectorField M) {d : ℝ} (hd : 0 < d) (k : ℕ) (t : ℝ) (y : SourceDomain Phi k) :
    (supMetric (sourceMetric Phi hsrc htgt k t)).inner y
      (cghSupVector Phi k (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) d V t) y)
      (cghSupVector Phi k (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) d V t) y) =
      (metricFieldNorm g V ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t)
        ((r17ThreeEquiv M) (Phi.map k (y : P.M)))))^2/d^2 := by
  have hr : 0 < (metricScalarAt g (x (phi k)))⁻¹ := inv_pos.mpr (steady_scalar_positive h _)
  rw [cghSupVector_inner, steadyNormalizedSeq_metric_scalar]
  simpa only [inv_inv] using steadyNativeVector_inner h hr hd V t (Phi.map k (y : P.M))

/-- **The normalized fields are bounded in a common chart, from a bound of the fields on
sublevels containing the flowed chart points.** -/
theorem steady_cgh_field_bound_of_sublevel (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
    {α : P.M} {y₀ : Model 3} {b : OrthonormalBasis (Fin 3) ℝ E3}
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b)
    (V : ℕ → SmoothVectorField M) (d : ℕ → ℝ) (hdpos : ∀ k, 0 < d k) (p₀ : M) {C₁ : ℝ}
    (ρ : ℕ → ℝ)
    (hbound : ∀ k (q : M), shiftedPotential f p₀ q ≤ ρ k →
      metricFieldNorm g (V k) q ≤ C₁ * d k)
    (hsub : ∀ᶠ n in atTop, ∀ z ∈ parabolicCylinder a.radius,
      shiftedPotential f p₀ ((compatibleSteadyFlow h).phi
          ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹ *
            (shiftedRealCoordinates b τ₀ y₀ z).1)
          ((r17ThreeEquiv M) (Phi.map (co.φ (a.start+n))
            (((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b τ₀ y₀ z).2 :
              SourceDomain Phi (co.φ (a.start+n))) : P.M)))) ≤ ρ (co.φ (a.start+n))) :
    ∀ᶠ n in atTop, ∀ z ∈ parabolicCylinder a.radius,
      (supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+n))
        (shiftedRealCoordinates b τ₀ y₀ z).1)).inner
        ((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b τ₀ y₀ z).2)
        (cghSupVector Phi (co.φ (a.start+n))
          (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹)
            (d (co.φ (a.start+n))) (V (co.φ (a.start+n))) (shiftedRealCoordinates b τ₀ y₀ z).1)
          ((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b τ₀ y₀ z).2))
        (cghSupVector Phi (co.φ (a.start+n))
          (steadyNativeVector (M := M) h ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹)
            (d (co.φ (a.start+n))) (V (co.φ (a.start+n))) (shiftedRealCoordinates b τ₀ y₀ z).1)
          ((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b τ₀ y₀ z).2)) ≤
        C₁^2 := by
  filter_upwards [hsub] with n hn
  intro z hz
  have hd0 := hdpos (co.φ (a.start+n))
  have hb := hbound _ _ (hn z hz)
  refine (steady_cgh_field_inner h p x Phi hsrc htgt (V (co.φ (a.start+n))) hd0
    (co.φ (a.start+n)) (shiftedRealCoordinates b τ₀ y₀ z).1
    ((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b τ₀ y₀ z).2)).le.trans ?_
  exact (div_le_iff₀ (pow_pos hd0 2)).mpr
    ((pow_le_pow_left₀ (Real.sqrt_nonneg _) hb 2).trans (mul_pow _ _ _).le)

end BryantVerification.VectorTransport
