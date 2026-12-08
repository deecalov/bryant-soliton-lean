import BryantSymmetry.CGHSourceDecay

/-! The decay of the coordinate sources in one common chart, as a statement of its own.

`steady_cgh_weak_heat_limit_of_window` proves the weak heat system of the limit from the decay
of the drift and the potential window on the chart points. Its first half — the coordinate
sources of the normalized fields are bounded on the working cylinder by a sequence tending to
zero — is isolated here (`steady_cgh_source_decay_of_window`), in the form in which the
gluing theorems take it, together with the bound for one index
(`steady_cgh_source_coordinate_bound`) and the uniform bound for every index when all the
normalization scales are at least one (`steady_cgh_source_uniform_of_window`). -/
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

attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

/-- The coordinate components of the transported source of one index, on the working
cylinder of a common chart: the bound `√(9A)·B c^{-9/16} r^{-1/32}` from the decay of the
drift, the normalization `d ≥ r^{15/32}` and the potential window at the chart points, when
the scale `r` of the index is at least one. -/
theorem steady_cgh_source_coordinate_bound (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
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
    (n : ℕ) (hrn : 1 ≤ (metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹)
    (hwindow : ∀ z ∈ parabolicCylinder a.radius,
      c*(metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹ ≤
        shiftedPotential f p₀ ((r17ThreeEquiv M) (Phi.map (co.φ (a.start+n))
          (((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b τ₀ y₀ z).2 :
            SourceDomain Phi (co.φ (a.start+n))) : P.M))))
    (k : Fin 3) (z : ST) (hz : z ∈ parabolicCylinder a.radius) :
    ‖vectorFamilyEuclidean (fun t => cghSupVector Phi (co.φ (a.start+n))
          (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹)
            (d (co.φ (a.start+n))) (V (co.φ (a.start+n))) t)) (a.center n) b τ₀ y₀ k z‖ ≤
      Real.sqrt (9*a.A*(B*c^(-(9/16:ℝ))*((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹)^(-(1/32:ℝ)))^2) := by
  have hro : parabolicCylinder (V := E3) a.radius ⊆ parabolicCylinder a.outer :=
    parabolicCylinder_mono a.radius_pos.le a.radius_lt_outer.le
  have ht : (shiftedRealCoordinates b τ₀ y₀ z).1 ≤ 0 := by
    have h1 := a.time z hz
    change (shiftedRealCoordinates b τ₀ y₀ z).1 ∈ ancientTimeInterval.regular at h1
    rw [ancientTimeInterval_regular] at h1
    exact le_of_lt h1
  have hb := steady_cgh_source_bound h p x Phi hsrc htgt p₀ hc hB (V (co.φ (a.start+n)))
    (hsource _) (co.φ (a.start+n)) hrn (hd _) ht
    ((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b τ₀ y₀ z).2)
    (hwindow z hz)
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
    (sq_nonneg _) hbound.1 hbound.2.1 he2 k
  simpa only [vectorFamilyEuclidean, complexCoordinateLift, complexModelComponent_apply,
    Complex.norm_real, Real.norm_eq_abs] using hh


/-- **Decay of the coordinate sources in a common chart.** From the decay of the actual drift
`|Q| ≤ B u^{-9/16}`, the normalization `d ≥ r^{15/32}` and the potential window `c r ≤ u` at
the time-zero points of the chart, the coordinate components of the transported sources are
bounded on the working cylinder by a sequence tending to zero. -/
theorem steady_cgh_source_decay_of_window (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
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
            SourceDomain Phi (co.φ (a.start+n))) : P.M)))) :
    ∃ src : ℕ → ℝ, Tendsto src atTop (𝓝 0) ∧
      ∀ᶠ n in atTop, ∀ k z, z ∈ parabolicCylinder a.radius →
        ‖vectorFamilyEuclidean (fun t => cghSupVector Phi (co.φ (a.start+n))
          (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹)
            (d (co.φ (a.start+n))) (V (co.φ (a.start+n))) t)) (a.center n) b τ₀ y₀ k z‖ ≤
          src n := by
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
  refine ⟨_, hsrc0, ?_⟩
  filter_upwards [hrinf.eventually (eventually_ge_atTop 1)] with n hrn
  intro j z hz
  exact steady_cgh_source_coordinate_bound h p x Phi R bf hsrc htgt co α y₀ b a V d p₀ hc hB
    hsource hd n hrn (hwindow n) j z hz

/-- **A uniform bound of the coordinate sources in a common chart**, for every index, when all
the normalization scales of the sequence are at least one. -/
theorem steady_cgh_source_uniform_of_window (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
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
    (hr : ∀ k, 1 ≤ (metricScalarAt g (x (phi k)))⁻¹)
    (hwindow : ∀ n, ∀ z ∈ parabolicCylinder a.radius,
      c*(metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹ ≤
        shiftedPotential f p₀ ((r17ThreeEquiv M) (Phi.map (co.φ (a.start+n))
          (((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b τ₀ y₀ z).2 :
            SourceDomain Phi (co.φ (a.start+n))) : P.M)))) :
    ∀ n k z, z ∈ parabolicCylinder a.radius →
      ‖vectorFamilyEuclidean (fun t => cghSupVector Phi (co.φ (a.start+n))
          (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹)
            (d (co.φ (a.start+n))) (V (co.φ (a.start+n))) t)) (a.center n) b τ₀ y₀ k z‖ ≤
        Real.sqrt (9*a.A*(B*c^(-(9/16:ℝ)))^2) := by
  intro n k z hz
  refine (steady_cgh_source_coordinate_bound h p x Phi R bf hsrc htgt co α y₀ b a V d p₀ hc hB
    hsource hd n (hr _) (hwindow n) k z hz).trans (Real.sqrt_le_sqrt ?_)
  have h0 : 0 ≤ B*c^(-(9/16:ℝ)) := mul_nonneg hB (Real.rpow_nonneg hc.le _)
  have h1 : ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹)^(-(1/32:ℝ)) ≤ 1 :=
    Real.rpow_le_one_of_one_le_of_nonpos (hr _) (by norm_num)
  have h2 : 0 ≤ ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹)^(-(1/32:ℝ)) :=
    Real.rpow_nonneg (le_trans zero_le_one (hr _)) _
  have h3 : B*c^(-(9/16:ℝ))*((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹)^(-(1/32:ℝ)) ≤ B*c^(-(9/16:ℝ)) := by
    nlinarith
  have h4 : (B*c^(-(9/16:ℝ))*((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹)^(-(1/32:ℝ)))^2 ≤ (B*c^(-(9/16:ℝ)))^2 :=
    pow_le_pow_left₀ (mul_nonneg h0 h2) h3 2
  have hA := a.A_pos
  exact mul_le_mul_of_nonneg_left h4 (by positivity)

end BryantVerification.VectorTransport
