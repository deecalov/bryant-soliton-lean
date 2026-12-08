import BryantSymmetry.CGHSourceDecay
import BryantSymmetry.CGHAxisBounds
import BryantSymmetry.ScalarPotentialComparison
import BryantSymmetry.LocalAxisCoordinates
import BryantSymmetry.SteadyAxisAsField

/-! The potential window at the points of the common CGH charts, and the decay of the sources
from the decay of the drift alone.

The source bound `steadyNativeSource_bound` needs the potential along the soliton flow to be at
least `c r` at the point in question, `r` the normalization scale. This is now derived:

* the scalar curvature at a chart point is the trace of the Ricci endomorphism in the chart
  (`metricScalarAt_eq_trace_localRicci`), so it is at most three times its norm, which the
  common coefficients bound by `a.S`;
* the scalar curvature of the source metric at a point is `r` times the scalar curvature of
  the soliton at the flowed point (`steady_cgh_source_scalar`);
* the scalar curvature of the soliton is at least `a/u` in the potential `u` normalized at its
  minimum (`steady_scalar_potential_comparison`), and changing the base point of the potential
  changes it by a constant, which is absorbed since the scales diverge.

Hence `steady_cgh_flowed_potential_window`: for every base point there is `c > 0` with
`c r ≤ u` at the flowed chart points, from some index on. With it
`steady_cgh_source_decay_of_drift` gives the decay of the coordinate sources in a common chart
from the decay of the drift `|Q| ≤ B u^{-9/16}` and the normalization `d ≥ r^{15/32}`: no
window hypothesis and no hypothesis on the scales. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Connection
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
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST" => WithLp 2 (ℝ × E3)

/-- A real number whose square root is at most `c` is at most `c²`. -/
theorem le_sq_of_sqrt_le {x c : ℝ} (h : Real.sqrt x ≤ c) : x ≤ c^2 := by
  by_cases hx : 0 ≤ x
  · rw [← Real.sq_sqrt hx]
    exact pow_le_pow_left₀ (Real.sqrt_nonneg _) h 2
  · exact (lt_of_not_ge hx).le.trans (sq_nonneg _)

/-- The trace of an endomorphism of the model space is at most three times its norm. -/
theorem abs_trace_le_three_norm (L : Model 3 →L[ℝ] Model 3) :
    |LinearMap.trace ℝ (Model 3) L.toLinearMap| ≤ 3 * ‖L‖ := by
  have htr : LinearMap.trace ℝ (Model 3) L.toLinearMap =
      ∑ i : Fin 3, L (Pi.single i (1:ℝ)) i := by
    rw [LinearMap.trace_eq_matrix_trace ℝ (Pi.basisFun ℝ (Fin 3))]
    simp [Matrix.trace]
  rw [htr]
  have hterm : ∀ i : Fin 3, |L (Pi.single i (1:ℝ)) i| ≤ ‖L‖ := by
    intro i
    have h1 : ‖(Pi.single i (1:ℝ) : Model 3)‖ ≤ 1 := by
      refine (pi_norm_le_iff_of_nonneg zero_le_one).mpr fun j => ?_
      by_cases hj : j = i
      · subst hj
        simp
      · simp [Pi.single_eq_of_ne hj]
    have h2 : ‖L (Pi.single i (1:ℝ))‖ ≤ ‖L‖ := by
      have := L.le_opNorm (Pi.single i (1:ℝ))
      exact this.trans (mul_le_of_le_one_right (norm_nonneg _) h1)
    have h3 : ‖L (Pi.single i (1:ℝ)) i‖ ≤ ‖L (Pi.single i (1:ℝ))‖ := norm_le_pi_norm _ i
    rw [← Real.norm_eq_abs]
    exact h3.trans h2
  calc |∑ i : Fin 3, L (Pi.single i (1:ℝ)) i| ≤ ∑ i : Fin 3, |L (Pi.single i (1:ℝ)) i| :=
        Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ _i : Fin 3, ‖L‖ := Finset.sum_le_sum fun i _ => hterm i
    _ = 3 * ‖L‖ := by simp

section Trace

variable {N : Type*} [TopologicalSpace N] [ChartedSpace (Model 3) N]
  [IsManifold (model 3) ∞ N] [T2Space N]

/-- **The scalar curvature at a chart point is the trace of the Ricci endomorphism in the
chart.** -/
theorem metricScalarAt_eq_trace_localRicci (G : SmoothRiemannianMetric (model 3) N) (α : N)
    {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) :
    metricScalarAt G ((extChartAt (model 3) α).symm y) =
      LinearMap.trace ℝ (Model 3) (localRicciEndomorphism G α y).toLinearMap := by
  have hb := chartLeviCivitaGoodSet_mem_baseSet (chart_point_good α hy)
  have hconj : (localRicciEndomorphism G α y).toLinearMap =
      (((trivializationAt (Model 3) (TangentSpace (model 3)) α).continuousLinearEquivAt ℝ
        ((extChartAt (model 3) α).symm y) hb).toLinearEquiv).conj
        (ricciSharp G ((extChartAt (model 3) α).symm y)).toLinearMap := by
    refine LinearMap.ext fun w => ?_
    rw [LinearEquiv.conj_apply]
    have h1 : ∀ u : TangentSpace (model 3) ((extChartAt (model 3) α).symm y),
        ((trivializationAt (Model 3) (TangentSpace (model 3)) α).continuousLinearEquivAt ℝ
          ((extChartAt (model 3) α).symm y) hb) u =
        trivToE (model 3) α ((extChartAt (model 3) α).symm y) u := fun u =>
      congrFun (Trivialization.coe_continuousLinearEquivAt_eq _ hb) u
    have h2 : ((trivializationAt (Model 3) (TangentSpace (model 3)) α).continuousLinearEquivAt ℝ
          ((extChartAt (model 3) α).symm y) hb).symm w =
        trivFromE (model 3) α ((extChartAt (model 3) α).symm y) w :=
      congrFun (Trivialization.symm_continuousLinearEquivAt_eq _ hb) w
    change trivToE (model 3) α ((extChartAt (model 3) α).symm y)
      (ricciSharp G ((extChartAt (model 3) α).symm y)
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) w)) =
      ((trivializationAt (Model 3) (TangentSpace (model 3)) α).continuousLinearEquivAt ℝ
        ((extChartAt (model 3) α).symm y) hb)
        (ricciSharp G ((extChartAt (model 3) α).symm y)
          (((trivializationAt (Model 3) (TangentSpace (model 3)) α).continuousLinearEquivAt ℝ
            ((extChartAt (model 3) α).symm y) hb).symm w))
    rw [h1, h2]
  rw [metricScalar_eq_trace_ricciSharp, hconj, LinearMap.trace_conj']

/-- The scalar curvature at a chart point is at most three times the norm of the Ricci
endomorphism in the chart. -/
theorem abs_metricScalarAt_le_localRicci (G : SmoothRiemannianMetric (model 3) N) (α : N)
    {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) :
    |metricScalarAt G ((extChartAt (model 3) α).symm y)| ≤ 3 * ‖localRicciEndomorphism G α y‖ := by
  rw [metricScalarAt_eq_trace_localRicci G α hy]
  exact abs_trace_le_three_norm _

end Trace

variable {τ₀ : ℝ}
variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3,M;ℝ⟯} {κ : ℝ}

section Native
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

/-- The scalar curvature of the normalized soliton metric is the scale times the scalar
curvature of the soliton at the flowed point. -/
theorem steadyNativeMetric_scalar (h : SteadyNoncollapsed3 g f κ) {r : ℝ} (hr : 0 < r) (t : ℝ)
    (y : M) :
    metricScalarAt (scaleMetric r⁻¹ (inv_pos.mpr hr)
      ((r17ThreeFlow h).solution.base.metric (r*t))) y =
      r * metricScalarAt g ((compatibleSteadyFlow h).phi (r*t) ((r17ThreeEquiv M) y)) := by
  have hR₀ : ∀ z : M, metricScalarAt
      (Diffeomorph.pullbackMetricCross (r17ThreeMetric g) (r17ThreeEquiv M).symm) z =
      metricScalarAt g z := by
    intro z
    rw [compatibleSteadyMetric_eq]
  rw [← compatibleSteadyFlow_metric h r hr t, metricScalar_cross, normalizedSolitonMetric_scalar,
    hR₀]

end Native

section CGH
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

/-- **The scalar curvature of the source metric**: the normalization scale times the scalar
curvature of the soliton at the point reached by the soliton flow. -/
theorem steady_cgh_source_scalar (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (k : ℕ) (t : ℝ) (y : SourceDomain Phi k) :
    metricScalarAt (supMetric (sourceMetric Phi hsrc htgt k t)) y =
      (metricScalarAt g (x (phi k)))⁻¹ * metricScalarAt g
        ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t)
          ((r17ThreeEquiv M) (Phi.map k (y : P.M)))) := by
  rw [cghSupMetric_scalar, steadyNormalizedSeq_metric_scalar]
  simpa only [inv_inv] using steadyNativeMetric_scalar h
    (inv_pos.mpr (steady_scalar_positive h (x (phi k)))) t (Phi.map k (y : P.M))

/-- **The potential window at the chart points.** For every base point of the potential there
is `c > 0` such that, from some index on, at every point of the working cylinder of a common
chart the potential at the point reached by the soliton flow is at least `c` times the
normalization scale. -/
theorem steady_cgh_flowed_potential_window (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    (hescape : Tendsto (fun n => (riemannianEDistOf g p (x n)).toReal) atTop atTop)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ} (hphi : StrictMono phi)
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
    {α : P.M} {y₀ : Model 3} {b : OrthonormalBasis (Fin 3) ℝ E3}
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b) (p₀ : M) :
    ∃ c : ℝ, 0 < c ∧ ∀ᶠ n in atTop, ∀ z ∈ parabolicCylinder a.radius,
      c * (metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹ ≤
        shiftedPotential f p₀ ((compatibleSteadyFlow h).phi
          ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹ *
            (shiftedRealCoordinates b τ₀ y₀ z).1)
          ((r17ThreeEquiv M) (Phi.map (co.φ (a.start+n))
            (((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b τ₀ y₀ z).2 :
              SourceDomain Phi (co.φ (a.start+n))) : P.M)))) := by
  obtain ⟨pm, a₁, b₁, ha₁, -, hu1, hcmp⟩ := steady_scalar_potential_comparison h
  have hshift : ∀ q : M, shiftedPotential f p₀ q =
      shiftedPotential f pm q - (paperPotential f p₀ - paperPotential f pm) := by
    intro q
    change paperPotential f q + (1 - paperPotential f p₀) =
      paperPotential f q + (1 - paperPotential f pm) - (paperPotential f p₀ - paperPotential f pm)
    ring
  have hidx : Tendsto (fun n => a.start+n) atTop atTop :=
    tendsto_atTop_mono (fun n => Nat.le_add_left n a.start) tendsto_id
  have hrinf : Tendsto (fun n => (metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹) atTop atTop :=
    (steady_normalization_scale_diverges h p x hescape).comp
      (hphi.tendsto_atTop.comp (co.strictMono.tendsto_atTop.comp hidx))
  have hS := a.S_pos
  refine ⟨a₁/(6*a.S), by positivity, ?_⟩
  filter_upwards [hrinf.eventually (eventually_ge_atTop
    (6*a.S*|paperPotential f p₀ - paperPotential f pm|/a₁))] with n hn
  intro z hz
  have hr0 : 0 < (metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹ :=
    inv_pos.mpr (steady_scalar_positive h _)
  have hro : parabolicCylinder (V := E3) a.radius ⊆ parabolicCylinder a.outer :=
    parabolicCylinder_mono a.radius_pos.le a.radius_lt_outer.le
  have hchart := a.chart n z (hro hz)
  have hbound := a.bounds n z hz
  have hsc := steady_cgh_source_scalar h p x Phi hsrc htgt (co.φ (a.start+n))
    (shiftedRealCoordinates b τ₀ y₀ z).1
    ((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b τ₀ y₀ z).2)
  have hle : metricScalarAt (supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+n))
      (shiftedRealCoordinates b τ₀ y₀ z).1))
      ((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b τ₀ y₀ z).2) ≤ 3*a.S :=
    (le_abs_self _).trans ((abs_metricScalarAt_le_localRicci _ (a.center n) hchart).trans
      (mul_le_mul_of_nonneg_left hbound.2.2.2.2 (by norm_num)))
  rw [hsc] at hle
  generalize (compatibleSteadyFlow h).phi
    ((metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹ * (shiftedRealCoordinates b τ₀ y₀ z).1)
    ((r17ThreeEquiv M) (Phi.map (co.φ (a.start+n))
      (((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b τ₀ y₀ z).2 :
        SourceDomain Phi (co.φ (a.start+n))) : P.M))) = w at hle ⊢
  generalize (metricScalarAt g (x (phi (co.φ (a.start+n)))))⁻¹ = r at hn hr0 hle ⊢
  have hupos : 0 < shiftedPotential f pm w := lt_of_lt_of_le zero_lt_one (hu1 w)
  have h1 : a₁ ≤ metricScalarAt g w * shiftedPotential f pm w := (div_le_iff₀ hupos).mp (hcmp w).1
  have h2 : a₁ * r ≤ 3*a.S * shiftedPotential f pm w := by
    calc a₁ * r ≤ (metricScalarAt g w * shiftedPotential f pm w) * r :=
          mul_le_mul_of_nonneg_right h1 hr0.le
      _ = (r * metricScalarAt g w) * shiftedPotential f pm w := by ring
      _ ≤ 3*a.S * shiftedPotential f pm w := mul_le_mul_of_nonneg_right hle hupos.le
  have h4 : 6*a.S*|paperPotential f p₀ - paperPotential f pm| ≤ r * a₁ := (div_le_iff₀ ha₁).mp hn
  have h5 := mul_le_mul_of_nonneg_left (le_abs_self (paperPotential f p₀ - paperPotential f pm))
    (by positivity : (0:ℝ) ≤ 6*a.S)
  rw [hshift, div_mul_eq_mul_div, div_le_iff₀ (by positivity)]
  nlinarith

/-- The transported source in the CGH source metric, with the window condition at the point
reached by the soliton flow at the time in question. -/
theorem steady_cgh_source_bound_flowed (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (p₀ : M) {c B d : ℝ} (hc : 0 < c) (hB : 0 ≤ B) (V : SmoothVectorField M)
    (hsource : ∀ q : M, Real.sqrt (g.inner q (vectorDrift g f V q) (vectorDrift g f V q)) ≤
      B*(shiftedPotential f p₀ q)^(-(9/16:ℝ)))
    (k : ℕ) (hr : 1 ≤ (metricScalarAt g (x (phi k)))⁻¹)
    (hd : ((metricScalarAt g (x (phi k)))⁻¹)^(15/32:ℝ) ≤ d) (t : ℝ)
    (y : SourceDomain Phi k)
    (hwindow : c*(metricScalarAt g (x (phi k)))⁻¹ ≤
      shiftedPotential f p₀ ((compatibleSteadyFlow h).phi ((metricScalarAt g (x (phi k)))⁻¹ * t)
        ((r17ThreeEquiv M) (Phi.map k (y : P.M))))) :
    Real.sqrt ((supMetric (sourceMetric Phi hsrc htgt k t)).inner y
      (cghSupVector Phi k (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) d V t) y)
      (cghSupVector Phi k (steadyNativeSource (M := M) h ((metricScalarAt g (x (phi k)))⁻¹) d V t) y))
      ≤ B*c^(-(9/16:ℝ))*((metricScalarAt g (x (phi k)))⁻¹)^(-(1/32:ℝ)) := by
  rw [cghSupVector_inner, steadyNormalizedSeq_metric_scalar]
  simpa only [inv_inv] using
    steadyNativeSource_bound h p₀ hr hc hB hd V t (Phi.map k (y : P.M)) hwindow hsource

/-- **The coordinate sources of a common chart tend to zero, from the decay of the drift
alone.** The drift of the fields decays like `u^{-9/16}` in the potential with any base point,
and `d ≥ r^{15/32}`. Then the coordinate sources of the normalized fields in a common chart
are bounded, from some index on, by a sequence tending to zero. No potential window and no
lower bound of the scales are assumed. -/
theorem steady_cgh_source_decay_of_drift (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    (hescape : Tendsto (fun n => (riemannianEDistOf g p (x n)).toReal) atTop atTop)
    {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ} (hphi : StrictMono phi)
    (Phi : PointedCGHMaps (steadyNormalizedSeq h p x) P phi)
    (R : SmoothRiemannianMetric I3 P.M) (bf : BumpFamily Phi)
    (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
    (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)
    {α : P.M} {y₀ : Model 3} {b : OrthonormalBasis (Fin 3) ℝ E3}
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b)
    (V : ℕ → SmoothVectorField M) (d : ℕ → ℝ) (p₀ : M) {B : ℝ} (hB : 0 ≤ B)
    (hsource : ∀ k (q : M), Real.sqrt (g.inner q (vectorDrift g f (V k) q)
      (vectorDrift g f (V k) q)) ≤ B*(shiftedPotential f p₀ q)^(-(9/16:ℝ)))
    (hd : ∀ k, ((metricScalarAt g (x (phi k)))⁻¹)^(15/32:ℝ) ≤ d k) :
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
  filter_upwards [hrinf.eventually (eventually_ge_atTop 1), hwin] with n hrn hw
  intro j z hz
  have hb := steady_cgh_source_bound_flowed h p x Phi hsrc htgt p₀ hc hB (V (co.φ (a.start+n)))
    (hsource _) (co.φ (a.start+n)) hrn (hd _) (shiftedRealCoordinates b τ₀ y₀ z).1
    ((extChartAt (model 3) (a.center n)).symm (shiftedRealCoordinates b τ₀ y₀ z).2)
    (hw z hz)
  have hbound := a.bounds n z hz
  have hh := localVectorCoordinates_bound _ (a.center n) b _ (a.chart n z (hro hz)) a.A_pos
    (sq_nonneg _) hbound.1 hbound.2.1 (le_sq_of_sqrt_le hb) j
  simpa only [vectorFamilyEuclidean, complexCoordinateLift, complexModelComponent_apply,
    Complex.norm_real, Real.norm_eq_abs] using hh

end CGH

end BryantVerification.VectorTransport
