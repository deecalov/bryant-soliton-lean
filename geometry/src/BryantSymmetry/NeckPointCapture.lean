import BryantSymmetry.FlowedTensorNormBound
import BryantSymmetry.SteadyCGHTensor
import DifferentialGeometry.Geometry.Flow.RicciFlow.Compactness.Fields.PointedCutoffs
import DifferentialGeometry.Geometry.Flow.RicciFlow.Perelman.KappaSolutions.AncientMetricMonotonicity
import DifferentialGeometry.Geometry.Flow.RicciFlow.Perelman.KappaSolutions.SpatialNeckCoreCurves

/-! The points of the necks near their central spheres, moved by the soliton flow to the base
points of the accepted sequence, lie in the images of one compact subset of the limit
manifold.

Let `y n = φ_{T n}(q n)`, `T n ≥ 0`, be the base points of the accepted sequence, `q n` the
centres of spatial necks `W n` of quality `δ n → 0`, and `R(y n) ≤ Λ R(q n)` eventually.

* `r17Flow_edist`, `steadyNormalizedSeq_edist_time`: the distance of the `i`-th term of the
  accepted sequence at the time `t` is `√R(x i)` times the distance of `g` between the images
  under the flow map of the time `t/R(x i)`;
* `steadyNormalizedSeq_edist_zero_le`: the distances of a term do not increase in time
  (library: the metrics of an ancient solution with nonnegative curvature operator decrease);
* `flowed_edist_zero_le`: hence the distance at the time zero between `φ_T a` and `φ_T b`,
  `T ≥ 0`, is at most `√R(x i) d_g(a, b)`;
* `neck_point_edist_le`: a point of a neck of height less than one is within
  `(13/12) √2 √(π² + 1)/√R(q)` of its centre (library `SpatialNeckWitness.core_edist_upper`);
* `steady_cgh_ball_capture`: the balls of a fixed radius of the terms at the time zero around
  the base points lie in the images of one compact subset of the limit manifold (library
  `HalfLineMetricConvergenceData.exists_inverse_capture_cutoff_at`);
* **`neck_points_captured`**: there is a compact subset `K` of the limit manifold such that
  eventually every point `φ_{T i}((W i).embedding x)`, `|height x| < 1`, `i = phi (co.φ k)`,
  is `Phi.map (co.φ k) X` with `X ∈ K`. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.TensorChart
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Riemannian DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.PDE.RicciFlow
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open DifferentialGeometry.PDE.RicciFlow.Surgery.Topology
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.EternalFlow
open BryantVerification.Killing BryantVerification.VectorTransport
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
  PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ}
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

/-- The distance of the flow in the Euclidean charts at the time `s` is the distance of `g`
between the images under the flow map. -/
theorem r17Flow_edist (h : SteadyNoncollapsed3 g f κ) (s : ℝ) (a b : M) :
    riemannianEDistOf ((r17ThreeFlow h).solution.base.metric s) a b =
      riemannianEDistOf g ((tensorSequenceFlow h).phi s a) ((tensorSequenceFlow h).phi s b) := by
  have hm := tensorSequenceFlow_native_metric h 1 one_pos s
  have h1 := congrArg (fun G => riemannianEDistOf G a b) hm
  rw [DifferentialGeometry.riemannianEDistOf_pullbackMetricCross, edistOf_scale] at h1
  unfold normalizedSolitonMetric at h1
  rw [edistOf_scale, (tensorSequenceFlow h).metric_pullback,
    ← Diffeomorph.pullbackMetricCross_eq_pullbackMetric,
    DifferentialGeometry.riemannianEDistOf_pullbackMetricCross] at h1
  simp only [inv_one, Real.sqrt_one, ENNReal.ofReal_one, one_mul] at h1
  exact h1.symm

/-- **The distance of a term of the accepted sequence at the time `t`.** -/
theorem steadyNormalizedSeq_edist_time (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    (i : ℕ) (t : ℝ) (a b : M) :
    riemannianEDistOf (((steadyNormalizedSeq h p x).term i).S.base.metric t) a b =
      ENNReal.ofReal (Real.sqrt (metricScalarAt g (x i))) *
        riemannianEDistOf g ((tensorSequenceFlow h).phi ((metricScalarAt g (x i))⁻¹ * t) a)
          ((tensorSequenceFlow h).phi ((metricScalarAt g (x i))⁻¹ * t) b) := by
  have h1 := r17Flow_edist h ((metricScalarAt g (x i))⁻¹ * t) a b
  rw [steadyNormalizedSeq_metric_all_time, edistOf_scale, steadyPointed_scalar]
  exact congrArg (fun d => ENNReal.ofReal (Real.sqrt (metricScalarAt g (x i))) * d) h1

/-- **The distances of a term of the accepted sequence do not increase in time.** -/
theorem steadyNormalizedSeq_edist_zero_le (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M)
    (i : ℕ) {t : ℝ} (ht : t ≤ 0) (a b : M) :
    riemannianEDistOf (((steadyNormalizedSeq h p x).term i).S.base.metric 0) a b ≤
      riemannianEDistOf (((steadyNormalizedSeq h p x).term i).S.base.metric t) a b := by
  apply edistOf_mono
  intro z v
  rw [steadyNormalizedSeq_metric_all_time, steadyNormalizedSeq_metric_all_time,
    scaleMetric_inner, scaleMetric_inner]
  refine mul_le_mul_of_nonneg_left ?_ (steadyPointed_scalar_pos h p (x i)).le
  exact IsAncientKappaSolution.metric_inner_le (steady_three_kappa h p)
    (mul_le_mul_of_nonneg_left ht (inv_nonneg.mpr (steadyPointed_scalar_pos h p (x i)).le))
    (mul_zero _).le z v

/-- **The distance at the time zero between the images under the flow map of a nonnegative
time.** -/
theorem flowed_edist_zero_le (h : SteadyNoncollapsed3 g f κ) (p : M) (x : ℕ → M) (i : ℕ)
    {T : ℝ} (hT : 0 ≤ T) (a b a' : M) (ha : a' = (tensorSequenceFlow h).phi T a) :
    riemannianEDistOf (((steadyNormalizedSeq h p x).term i).S.base.metric 0)
        a' ((tensorSequenceFlow h).phi T b) ≤
      ENNReal.ofReal (Real.sqrt (metricScalarAt g (x i))) * riemannianEDistOf g a b := by
  subst ha
  have hρ : 0 < metricScalarAt g (x i) := steady_scalar_positive h _
  have h1 := steadyNormalizedSeq_edist_zero_le h p x i
    (t := -(metricScalarAt g (x i) * T)) (by have := mul_nonneg hρ.le hT; linarith)
    ((tensorSequenceFlow h).phi T a) ((tensorSequenceFlow h).phi T b)
  rw [steadyNormalizedSeq_edist_time h p x i (-(metricScalarAt g (x i) * T))] at h1
  have htime : (metricScalarAt g (x i))⁻¹ * -(metricScalarAt g (x i) * T) = -T := by
    field_simp
  rw [htime, ← (tensorSequenceFlow h).phi_symm T, Diffeomorph.symm_apply_apply,
    Diffeomorph.symm_apply_apply] at h1
  exact h1

/-- **A point of a neck of height less than one is within a fixed multiple of the scale of the
neck of its centre.** -/
theorem neck_point_edist_le {mark : SpatialNeckSphere} {q : M} {δ : ℝ}
    (W : SpatialNeckWitness (r17ThreeMetric g) mark q δ)
    (hsmall : δ ≤ spatialNeckControlEpsilon) (hδ1 : δ ≤ 1) (x : spatialNeckBuffer δ)
    (hx : |x.val.2| < 1) :
    riemannianEDistOf g q (W.embedding x) ≤
      ENNReal.ofReal (13/12 * Real.sqrt 2 * Real.sqrt (Real.pi ^ 2 + 1) /
        Real.sqrt (metricScalarAt g q)) := by
  have hinv : 1 ≤ δ⁻¹ := (one_le_inv₀ W.epsilon_pos).mpr hδ1
  have hxa := abs_lt.mp hx
  have hxc : x ∈ spatialNeckClosedCore δ := by
    change -δ⁻¹ ≤ x.1.2 ∧ x.1.2 ≤ δ⁻¹
    constructor <;> linarith
  have hc := spatialNeckCentralDomain_subset_core δ W.epsilon_pos
    (spatialNeckCentralPoint_mem δ W.epsilon_pos mark)
  have hb := W.core_edist_upper hsmall (spatialNeckCentralPoint δ W.epsilon_pos mark) x hc hxc
  rw [W.marked] at hb
  have hed : riemannianEDistOf (r17ThreeMetric g) q (W.embedding x) =
      riemannianEDistOf g q (W.embedding x) :=
    DifferentialGeometry.riemannianEDistOf_pullbackMetricCross g (r17ThreeEquiv M) q
      (W.embedding x)
  rw [hed] at hb
  refine hb.trans (ENNReal.ofReal_le_ofReal ?_)
  unfold spatialNeckScale
  rw [r17ThreeMetric_scalar]
  have hsq : Real.sqrt (Real.pi ^ 2 +
      (x.val.2 - (spatialNeckCentralPoint δ W.epsilon_pos mark).val.2) ^ 2) ≤
      Real.sqrt (Real.pi ^ 2 + 1) := by
    apply Real.sqrt_le_sqrt
    have h0 : (spatialNeckCentralPoint δ W.epsilon_pos mark).val.2 = 0 := rfl
    rw [h0, sub_zero]
    nlinarith
  have hs : 0 ≤ 13/12 * (Real.sqrt 2 / Real.sqrt (metricScalarAt g q)) := by positivity
  calc 13/12 * (Real.sqrt 2 / Real.sqrt (metricScalarAt g q)) *
        Real.sqrt (Real.pi ^ 2 +
          (x.val.2 - (spatialNeckCentralPoint δ W.epsilon_pos mark).val.2) ^ 2)
      ≤ 13/12 * (Real.sqrt 2 / Real.sqrt (metricScalarAt g q)) *
        Real.sqrt (Real.pi ^ 2 + 1) := mul_le_mul_of_nonneg_left hsq hs
    _ = 13/12 * Real.sqrt 2 * Real.sqrt (Real.pi ^ 2 + 1) /
        Real.sqrt (metricScalarAt g q) := by ring

variable (h : SteadyNoncollapsed3 g f κ) (p : M) (y : ℕ → M)
  {P : PointedRiemannianManifold.{u,0,0} I3} {phi : ℕ → ℕ}
  (Phi : PointedCGHMaps (steadyNormalizedSeq h p y) P phi)
  {R₀ : SmoothRiemannianMetric I3 P.M} {bf : BumpFamily Phi}
  {hsrc : SourceIsSigmaCompact Phi} {htgt : TargetIsSigmaCompact Phi}
  (co : HalfLineMetricConvergenceData Phi R₀ bf hsrc htgt)

/-- **The balls of a fixed radius at the time zero around the base points lie in the images
of one compact subset of the limit manifold.** -/
theorem steady_cgh_ball_capture
    (hcomplete : MetricComplete ({ P with metric := co.gInf 0 } : PointedRiemannianManifold I3))
    {ρ : ℝ} (hρ : 0 ≤ ρ) :
    ∃ K : Set P.M, IsCompact K ∧ ∀ᶠ k in atTop, ∀ w : M,
      riemannianEDistOf (((steadyNormalizedSeq h p y).term (phi (co.φ k))).S.base.metric 0)
        (y (phi (co.φ k))) w ≤ ENNReal.ofReal ρ →
      ∃ X ∈ K, Phi.map (co.φ k) X = w := by
  have : NeZero (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3))) := ⟨by simp⟩
  obtain ⟨fc, -, -, hev⟩ := co.exists_inverse_capture_cutoff_at Phi (le_refl (0:ℝ)) hcomplete
    P.basepoint ∅ isCompact_empty hρ one_pos
  refine ⟨tsupport fc, fc.hasCompactSupport.isCompact, hev.mono fun k hk w hw => ?_⟩
  have hbase : Phi.map (co.φ k) P.basepoint = y (phi (co.φ k)) := Phi.basepoint_map (co.φ k)
  obtain ⟨-, -, hmap, hone⟩ := hk.2 w (by
    change riemannianEDistOf _ (Phi.map (co.φ k) P.basepoint) w ≤ ENNReal.ofReal ρ
    rw [hbase]
    exact hw)
  refine ⟨_, subset_tsupport _ ?_, hmap⟩
  rw [Function.mem_support, hone]
  exact one_ne_zero

/-- **The points of the necks near the central spheres, moved by the flow to the base points,
lie in the images of one compact subset of the limit manifold.** -/
theorem neck_points_captured (hphi : StrictMono phi)
    (hcomplete : MetricComplete ({ P with metric := co.gInf 0 } : PointedRiemannianManifold I3))
    (q : ℕ → M) (T : ℕ → ℝ) (hT : ∀ n, 0 ≤ T n)
    (hy : ∀ n, y n = (tensorSequenceFlow h).phi (T n) (q n)) {Λ : ℝ} (hΛ : 0 ≤ Λ)
    (hratio : ∀ᶠ n in atTop, metricScalarAt g (y n) ≤ Λ * metricScalarAt g (q n))
    {δ : ℕ → ℝ} (hδ : Tendsto δ atTop (𝓝 0)) (mark : ℕ → SpatialNeckSphere)
    (W : ∀ n, SpatialNeckWitness (r17ThreeMetric g) (mark n) (q n) (δ n)) :
    ∃ K : Set P.M, IsCompact K ∧ ∀ᶠ k in atTop,
      ∀ x : spatialNeckBuffer (δ (phi (co.φ k))), |x.val.2| < 1 →
        ∃ X ∈ K, Phi.map (co.φ k) X =
          (tensorSequenceFlow h).phi (T (phi (co.φ k))) ((W (phi (co.φ k))).embedding x) := by
  obtain ⟨K, hK, hcap⟩ := steady_cgh_ball_capture h p y Phi co hcomplete
    (ρ := 13/12 * Real.sqrt 2 * Real.sqrt (Real.pi ^ 2 + 1) * Real.sqrt Λ) (by positivity)
  have hidx : Tendsto (fun k => phi (co.φ k)) atTop atTop :=
    hphi.tendsto_atTop.comp co.strictMono.tendsto_atTop
  refine ⟨K, hK, ?_⟩
  filter_upwards [hcap, hidx.eventually hratio,
    hidx.eventually (hδ.eventually (Iic_mem_nhds spatialNeckControlEpsilon_pos)),
    hidx.eventually (hδ.eventually (Iic_mem_nhds one_pos))] with k hk hr hs h1 x hx
  apply hk
  have hRq : 0 < metricScalarAt g (q (phi (co.φ k))) := steady_scalar_positive h _
  have hneck := neck_point_edist_le (W (phi (co.φ k))) hs h1 x hx
  have hflow := flowed_edist_zero_le h p y (phi (co.φ k)) (hT (phi (co.φ k)))
    (q (phi (co.φ k))) ((W (phi (co.φ k))).embedding x) (y (phi (co.φ k)))
    (hy (phi (co.φ k)))
  have hsq : Real.sqrt (metricScalarAt g (y (phi (co.φ k)))) ≤
      Real.sqrt Λ * Real.sqrt (metricScalarAt g (q (phi (co.φ k)))) := by
    rw [← Real.sqrt_mul hΛ]
    exact Real.sqrt_le_sqrt hr
  have hsq0 : 0 < Real.sqrt (metricScalarAt g (q (phi (co.φ k)))) := Real.sqrt_pos.mpr hRq
  have hD : 0 ≤ 13/12 * Real.sqrt 2 * Real.sqrt (Real.pi ^ 2 + 1) := by positivity
  calc riemannianEDistOf (((steadyNormalizedSeq h p y).term (phi (co.φ k))).S.base.metric 0)
        (y (phi (co.φ k)))
        ((tensorSequenceFlow h).phi (T (phi (co.φ k))) ((W (phi (co.φ k))).embedding x))
      ≤ ENNReal.ofReal (Real.sqrt (metricScalarAt g (y (phi (co.φ k))))) *
        riemannianEDistOf g (q (phi (co.φ k))) ((W (phi (co.φ k))).embedding x) := hflow
    _ ≤ ENNReal.ofReal (Real.sqrt (metricScalarAt g (y (phi (co.φ k))))) *
        ENNReal.ofReal (13/12 * Real.sqrt 2 * Real.sqrt (Real.pi ^ 2 + 1) /
          Real.sqrt (metricScalarAt g (q (phi (co.φ k))))) := mul_le_mul' le_rfl hneck
    _ = ENNReal.ofReal (Real.sqrt (metricScalarAt g (y (phi (co.φ k)))) *
        (13/12 * Real.sqrt 2 * Real.sqrt (Real.pi ^ 2 + 1) /
          Real.sqrt (metricScalarAt g (q (phi (co.φ k)))))) :=
      (ENNReal.ofReal_mul (Real.sqrt_nonneg _)).symm
    _ ≤ ENNReal.ofReal (13/12 * Real.sqrt 2 * Real.sqrt (Real.pi ^ 2 + 1) * Real.sqrt Λ) := by
      apply ENNReal.ofReal_le_ofReal
      rw [mul_div_assoc', div_le_iff₀ hsq0]
      nlinarith [mul_le_mul_of_nonneg_left hsq hD]

end BryantVerification.TensorChart
