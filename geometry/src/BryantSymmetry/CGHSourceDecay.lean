import BryantSymmetry.CGHWeakHeatLimit
import BryantSymmetry.SolitonPotentialWindows
import BryantSymmetry.SteadyAxisEnergy

/-! Decay of the transported sources in the common CGH charts.

The drift of an actual field decays like `u^{-9/16}` in the potential `u`. After the bad-scale
normalization with `d ≥ r^{15/32}` this gives the pointwise bound `B κ^{-9/16} r^{-1/32}` for
the normalized source wherever the flowed potential is at least `κ r`. Backwards in time the
potential along the soliton flow only grows, so for the negative times of the common cylinder
the window condition reduces to the potential at the time-zero chart point. The CGH maps
preserve the metric norm, and in the common chart ellipticity turns the intrinsic bound into a
bound on the coordinate components. As the normalization scales diverge, the coordinate sources
tend to zero uniformly on the working cylinder, and the limit field solves the homogeneous
coordinate heat system of the half-line limit in the weak sense. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.EternalFlow
open BryantVerification.Killing BryantVerification.ParabolicLp BryantVerification.CGHCoordinates
set_option maxHeartbeats 1600000
set_option synthInstance.maxHeartbeats 200000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {τ₀ : ℝ}
variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST" => WithLp 2 (ℝ × E3)

section Native
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

/-- Backwards along the soliton flow the shifted potential does not decrease. -/
theorem compatible_flow_potential_mono (h : SteadyNoncollapsed3 g f κ) (p₀ y : M) {r t : ℝ}
    (hr : 0 ≤ r) (ht : t ≤ 0) :
    shiftedPotential f p₀ y ≤ shiftedPotential f p₀ ((compatibleSteadyFlow h).phi (r*t) y) := by
  have hd := fun s => scaled_shiftedPotential_hasDerivAt (compatibleSteadyFlow h) p₀ y r s
  have ha := antitone_of_hasDerivAt_nonpos hd (fun s => by
    simp only [Pi.zero_apply]
    exact mul_nonpos_of_nonpos_of_nonneg (neg_nonpos.mpr hr) (metric_inner_self_nonneg _ _ _))
  have h0 := ha ht
  simp only [mul_zero] at h0
  rw [(compatibleSteadyFlow h).phi_zero] at h0
  exact h0

/-- The normalized native source is small where the flowed potential is at least `c r`. -/
theorem steadyNativeSource_bound (h : SteadyNoncollapsed3 g f κ) (p₀ : M) {r d c B : ℝ}
    (hr : 1 ≤ r) (hc : 0 < c) (hB : 0 ≤ B) (hd : r^(15/32:ℝ) ≤ d) (V : SmoothVectorField M)
    (t : ℝ) (y : M)
    (hwindow : c*r ≤ shiftedPotential f p₀ ((compatibleSteadyFlow h).phi (r*t) ((r17ThreeEquiv M) y)))
    (hsource : ∀ q : M, Real.sqrt (g.inner q (vectorDrift g f V q) (vectorDrift g f V q)) ≤
      B*(shiftedPotential f p₀ q)^(-(9/16:ℝ))) :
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
  have hs₀ : ∀ q : M, Real.sqrt
      ((Diffeomorph.pullbackMetricCross (r17ThreeMetric g) (r17ThreeEquiv M).symm).inner q
        (vectorDrift (Diffeomorph.pullbackMetricCross (r17ThreeMetric g) (r17ThreeEquiv M).symm)
          ((r17ThreePotential f).comp (r17ThreeEquiv M).symm.toContMDiffMap) V q)
        (vectorDrift (Diffeomorph.pullbackMetricCross (r17ThreeMetric g) (r17ThreeEquiv M).symm)
          ((r17ThreePotential f).comp (r17ThreeEquiv M).symm.toContMDiffMap) V q)) ≤
      B*(shiftedPotential ((r17ThreePotential f).comp (r17ThreeEquiv M).symm.toContMDiffMap)
        p₀ q)^(-(9/16:ℝ)) := by
    intro q
    rw [compatibleSteadyMetric_eq, compatibleSteadyPotential_eq]
    exact hsource q
  exact normalizedSolitonSource_bound (compatibleSteadyFlow h) p₀ hr hc hB hd V t _ hwindow (hs₀ _)

end Native

section CGH
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

/-- The transported source in the CGH source metric, for negative times, with the window
condition at the time-zero point. -/
theorem steady_cgh_source_bound (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (p₀ : M) {c B d : ℝ} (hc : 0 < c) (hB : 0 ≤ B) (V : SmoothVectorField M)
    (hsource : ∀ q : M, Real.sqrt (g.inner q (vectorDrift g f V q) (vectorDrift g f V q)) ≤
      B*(shiftedPotential f p₀ q)^(-(9/16:ℝ)))
    (k : ℕ) (hr : 1 ≤ (metricScalarAt g (x (phi k)))⁻¹)
    (hd : ((metricScalarAt g (x (phi k)))⁻¹)^(15/32:ℝ) ≤ d) {t : ℝ} (ht : t ≤ 0)
    (y : SourceDomain Phi k)
    (hwindow : c*(metricScalarAt g (x (phi k)))⁻¹ ≤
      shiftedPotential f p₀ ((r17ThreeEquiv M) (Phi.map k (y : P.M)))) :
    Real.sqrt ((supMetric (sourceMetric Phi hsrc htgt k t)).inner y
      (cghSupVector Phi k (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) d V t) y)
      (cghSupVector Phi k (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) d V t) y))
      ≤ B*c^(-(9/16:ℝ))*((metricScalarAt g (x (phi k)))⁻¹)^(-(1/32:ℝ)) := by
  rw [cghSupVector_inner, steadyNormalizedSeq_metric_scalar]
  have hw := hwindow.trans (compatible_flow_potential_mono h p₀ _ (zero_le_one.trans hr) ht)
  simpa only [inv_inv] using
    steadyNativeSource_bound h p₀ hr hc hB hd V t (Phi.map k (y : P.M)) hw hsource

/-- The weak heat system of the limit of the actual normalized fields with a vanishing source,
from the decay of the actual drift and the potential window on the chart points. -/
theorem steady_cgh_weak_heat_limit_of_window (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    (hescape : Tendsto (fun n => (riemannianEDistOf g p (x n)).toReal) atTop atTop)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ} (hphi : StrictMono phi)
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
    (α : P.M) (y₀ : Model 3) (b : OrthonormalBasis (Fin 3) ℝ E3)
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b)
    (V : ℕ → SmoothVectorField M) (d : ℕ → ℝ) (p₀ : M) {c B : ℝ} (hc : 0 < c) (hB : 0 ≤ B)
    (hsource : ∀ k (q : M), Real.sqrt (g.inner q (vectorDrift g f (V k) q)
      (vectorDrift g f (V k) q)) ≤ B*(shiftedPotential f p₀ q)^(-(9/16:ℝ)))
    (hd : ∀ k, ((metricScalarAt g (x (phi k)))⁻¹)^(15/32:ℝ) ≤ d k)
    (hwindow : ∀ n, ∀ z ∈ parabolicCylinder a.radius,
      c*(metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹ ≤
        shiftedPotential f p₀ ((r17ThreeEquiv M) (Phi.map (co.φ (a.start+n))
          (((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b τ₀ y₀ z).2 :
            SourceDomain Phi (co.φ (a.start+n))) : P.M))))
    {K : Set ST} (hK : IsCompact K) (hKr : K ⊆ parabolicCylinder a.radius)
    {σ : ℕ → ℕ} (hσ : StrictMono σ) (v : ST → Model 3) {A : ℝ}
    (hvconv : ∀ z ∈ K, Tendsto (fun n => localVectorCoordinates (a.center (σ n))
      (cghSupVector Phi (co.φ (a.start+σ n)) (steadyNativeVector (M := M) h
        ((metricScalarAt g (x (phi (co.φ (a.start+σ n)))))⁻¹) (d (co.φ (a.start+σ n)))
        (V (co.φ (a.start+σ n))) (shiftedRealCoordinates b τ₀ y₀ z).1))
      (shiftedRealCoordinates b τ₀ y₀ z).2) atTop (𝓝 (v z)))
    (hub : ∀ n, ∀ z ∈ K, ‖localVectorCoordinates (a.center (σ n))
      (cghSupVector Phi (co.φ (a.start+σ n)) (steadyNativeVector (M := M) h
        ((metricScalarAt g (x (phi (co.φ (a.start+σ n)))))⁻¹) (d (co.φ (a.start+σ n)))
        (V (co.φ (a.start+σ n))) (shiftedRealCoordinates b τ₀ y₀ z).1))
      (shiftedRealCoordinates b τ₀ y₀ z).2‖ ≤ A)
    {φ : ST → ℝ} (hφ : ContDiff ℝ 2 φ) (hφc : HasCompactSupport φ) (hφK : tsupport φ ⊆ K)
    (k : Fin 3) :
    ∫ z, weakHeatIntegrand (v z) (fderiv ℝ φ z (heatTimeDirection (V := E3)))
      (heatAdjointPrincipal (fun t => supMetric (co.gInf t)) α b τ₀ y₀ φ z)
      (heatAdjointFirst (fun t => supMetric (co.gInf t)) α b τ₀ y₀ φ k z)
      (heatAdjointZero (fun t => supMetric (co.gInf t)) α b τ₀ y₀ φ k z) k = 0 := by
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
  refine steady_cgh_weak_heat_limit h p x Phi R bf hsrc htgt co α y₀ b a V d _ hsrc0 ?_
    hK hKr hσ v hvconv hub hφ hφc hφK k
  filter_upwards [hrinf.eventually (eventually_ge_atTop 1)] with n hrn
  intro j z hz
  have ht : (shiftedRealCoordinates b τ₀ y₀ z).1 ≤ 0 := by
    have h1 := a.time z hz
    change (shiftedRealCoordinates b τ₀ y₀ z).1 ∈ ancientTimeInterval.regular at h1
    rw [ancientTimeInterval_regular] at h1
    exact le_of_lt h1
  have hb := steady_cgh_source_bound h p x Phi hsrc htgt p₀ hc hB (V (co.φ (a.start+n)))
    (hsource _) (co.φ (a.start+n)) hrn (hd _) ht
    ((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b τ₀ y₀ z).2)
    (hwindow n z hz)
  have hbound := a.bounds n z hz
  have he2 : (supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+n))
      (shiftedRealCoordinates b τ₀ y₀ z).1)).inner
      ((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b τ₀ y₀ z).2)
      (cghSupVector Phi (co.φ (a.start+n)) (steadyNativeSource (M := M) h
        ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹) (d (co.φ (a.start+n)))
        (V (co.φ (a.start+n))) (shiftedRealCoordinates b τ₀ y₀ z).1)
        ((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b τ₀ y₀ z).2))
      (cghSupVector Phi (co.φ (a.start+n)) (steadyNativeSource (M := M) h
        ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹) (d (co.φ (a.start+n)))
        (V (co.φ (a.start+n))) (shiftedRealCoordinates b τ₀ y₀ z).1)
        ((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b τ₀ y₀ z).2)) ≤
      (B*c^(-(9/16:ℝ))*((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹)^(-(1/32:ℝ)))^2 := by
    by_cases hx : 0 ≤ (supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+n))
        (shiftedRealCoordinates b τ₀ y₀ z).1)).inner
        ((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b τ₀ y₀ z).2)
        (cghSupVector Phi (co.φ (a.start+n)) (steadyNativeSource (M := M) h
          ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹) (d (co.φ (a.start+n)))
          (V (co.φ (a.start+n))) (shiftedRealCoordinates b τ₀ y₀ z).1)
          ((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b τ₀ y₀ z).2))
        (cghSupVector Phi (co.φ (a.start+n)) (steadyNativeSource (M := M) h
          ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹) (d (co.φ (a.start+n)))
          (V (co.φ (a.start+n))) (shiftedRealCoordinates b τ₀ y₀ z).1)
          ((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b τ₀ y₀ z).2))
    · rw [← Real.sq_sqrt hx]
      exact pow_le_pow_left₀ (Real.sqrt_nonneg _) hb 2
    · exact (lt_of_not_ge hx).le.trans (sq_nonneg _)
  have hh := localVectorCoordinates_bound _ (a.center n) b _ (a.chart n z (hro hz)) a.A_pos
    (sq_nonneg _) hbound.1 hbound.2.1 he2 j
  simpa only [vectorFamilyEuclidean, complexCoordinateLift, complexModelComponent_apply,
    Complex.norm_real, Real.norm_eq_abs] using hh

end CGH

end BryantVerification.VectorTransport
