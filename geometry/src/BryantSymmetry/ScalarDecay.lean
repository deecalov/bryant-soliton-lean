import BryantSymmetry.ScalarLimitGeometry

/-! Scalar decay from cylindrical limits and bounded soliton displacement.
The proof uses only C⁰ scalar convergence and inverse ball capture. -/
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology ENNReal
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 5000
set_option maxHeartbeats 0

universe u
namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.EternalFlow

attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact PointedFlowData.t2TangentBundle
  PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact

variable {M : Type u} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

theorem steady_no_escaping_scalar_lower_bound (h : SteadyNoncollapsed3 g f kappa)
    (p : M) (x : ℕ → M)
    (hescape : Tendsto (fun i => (riemannianEDistOf g p (x i)).toReal) atTop atTop)
    {eps : ℝ} (heps : 0 < eps) (hlower : ∀ i, eps ≤ metricScalarAt g (x i)) : False := by
  let _ : ConnectedSpace M := h.connected
  let F := steadyPointed h p
  let Y := steadyNormalizedSeq h p x
  have hF := steady_three_kappa h p
  have hQ : ∀ i, 0 < F.S.scalar 0 (x i) := fun i => steadyPointed_scalar_pos h p (x i)
  have hterms (i : ℕ) : IsAncientKappaSolution kappa (Y.term i) :=
    isAncientKappaSolution_curvatureNormalizedFlow F hF 0 (F.S.scalar 0 (x i))
      (hQ i) (by simp) (x i) rfl
  have hbase : ∀ i, PointedFlowScalarAtBase (Y.term i) 1 :=
    terminalCurvatureNormalizedFlowSeq_scalar_base F (steadyPointed_klim h p) x hQ
  obtain ⟨L, phi, hphi, Phi, hL, hLbase, _hKL, hconv, _hcmp⟩ :=
    exists_ancientKappa_fixed_kappa_compactness (fun i => Y.term i) hterms hbase
  let hPhi : PointedCGHMaps Y (L.atTime 0) phi := Phi
  obtain ⟨C0, hC0⟩ := hconv 0 le_rfl
  have hesc : Tendsto (fun i => (riemannianEDistOf (F.S.base.metric 0) p (x i)).toReal)
      atTop atTop := hescape.congr fun i =>
    (congrArg ENNReal.toReal (steadyPointed_edist h p p (x i))).symm
  have hscaled : Tendsto (fun i => Real.sqrt (F.S.scalar 0 (x i)) *
      (riemannianEDistOf (F.S.base.metric 0) p (x i)).toReal) atTop atTop :=
    (steady_scaled_distance_tendsto h p x hescape).congr fun i => congrArg₂ (· * ·)
      (congrArg Real.sqrt (steadyPointed_scalar h p (x i))).symm
      (congrArg ENNReal.toReal (steadyPointed_edist h p p (x i))).symm
  obtain ⟨_, eSource, _⟩ := steady_diffeomorph_euclidean h
  obtain ⟨T, hT, d, hmetric⟩ := exists_cylinder_of_terminalCurvatureNormalizedFlowSeq_limit
    F L (steadyPointed_klim h p) hL (by simp) p x hQ hesc hscaled hphi
      (hPhi.atTime (X := Y) (L := L) (phi := phi) 0) C0 hC0
      ⟨(r17ThreeEquiv M).trans eSource⟩
  obtain ⟨mark, e, _hmark, _hzero, hflow⟩ := exists_marked_normalized_cylinder
    L.S.base.metric T hT d hmetric L.basepoint hLbase
  have hmodel (s : ℝ) (hs : s ≤ 0) : Diffeomorph.pullbackMetricCross (L.S.base.metric s) e =
      scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num)) := by
    apply SmoothRiemannianMetric.ext_inner
    intro z V W
    exact (Diffeomorph.pullbackMetricCross_inner (L.S.base.metric s) e z V W).trans
      ((hflow s hs z.1 z.2 V.1 W.1 V.2 W.2).trans
        (scalarOneShrinkingCylinderMetric_inner s (hs.trans_lt (by norm_num))
          z.1 z.2 V.1 W.1 V.2 W.2).symm)
  have hscalar0 (z : L.M) : metricScalarAt (L.S.base.metric 0) z = 1 := by
    simpa using normalized_cylinder_scalar L.S.base.metric e hmodel 0 le_rfl z
  have hscalarM : metricScalarAt (L.S.base.metric (-1)) L.basepoint = 1 / 2 := by
    have hh := normalized_cylinder_scalar L.S.base.metric e hmodel (-1) (by norm_num) L.basepoint
    norm_num at hh
    exact hh
  obtain ⟨B, hB, hgrad⟩ := steady_three_gradient_bounded h p
  let r := B / Real.sqrt eps + 1
  have hr : 0 < r := by dsimp [r]; positivity
  let P0 := hPhi.atTime (X := Y) (L := L) (phi := phi) 0
  have hcomp0 : RiemannianMetricComplete (L.atTime 0).metric :=
    ⟨hL.complete 0 (by change (0 : ℝ) ≤ 0; exact le_rfl)⟩
  let K := riemannianClosedBallOf (L.atTime 0).metric L.basepoint (2 * r + 1)
  have hK : IsCompact K := hcomp0.closedEBall_isCompact L.basepoint (2 * r + 1)
  have hconv0 : metricSourceConvergesOn P0
      (CanonicalMetricCompactness.canonicalSourceData P0) K 0 := by
    have hc := C0.converges K hK 0
    rwa [funext hC0] at hc
  have hcap := pointed_metric_eventually_inverse_ball_capture (Φ := P0) L.basepoint
    (R := 2 * r + 1) (r := r) (factor := 2) hr.le (by norm_num) (by linarith) hK hconv0
  obtain ⟨k0, hk0⟩ := pointedScalar_uniform_on_compact_of_canonical_domains
    (Phi := P0) C0 hC0 K hK (1 / 8) (by norm_num)
  obtain ⟨CM, hCM⟩ := hconv (-1) (by norm_num)
  let PM := hPhi.atTime (X := Y) (L := L) (phi := phi) (-1)
  obtain ⟨kM, hkM⟩ := pointedScalar_uniform_on_compact_of_canonical_domains
    (Phi := PM) CM hCM {L.basepoint} isCompact_singleton (1 / 8) (by norm_num)
  obtain ⟨k, hcapk, hkge0, hkgeM⟩ :=
    (hcap.and ((eventually_ge_atTop k0).and (eventually_ge_atTop kM))).exists
  let j := phi k
  let Q := F.S.scalar 0 (x j)
  let y := (r17ThreeFlow h).phi (-1 / Q) (x j)
  have hbase0 : P0.map k L.basepoint = x j := P0.basepoint_map k
  have hbaseM : PM.map k L.basepoint = x j := PM.basepoint_map k
  have hdist : y ∈ riemannianClosedBallOf
      (((Y.atZero (I := 𝓡 3)).obj j).metric) (P0.map k L.basepoint) r := by
    rw [hbase0]
    change riemannianEDistOf (((steadyNormalizedSeq h p x).atZero (I := 𝓡 3)).obj j).metric
      (x j) y ≤ ENNReal.ofReal r
    exact (steady_normalized_shift_edist_le h p x hB.le heps hgrad
      (fun i => by rw [steadyPointed_scalar]; exact hlower i) j).trans
      (ENNReal.ofReal_le_ofReal (by dsimp [r]; linarith))
  obtain ⟨_hyt, _hinvSource, hinvBall, hmap⟩ := hcapk.2 y hdist
  let z := (P0.partialDiffeomorph k).symm y
  have hzK : z ∈ K := by
    change riemannianEDistOf (L.atTime 0).metric L.basepoint z ≤ ENNReal.ofReal (2 * r + 1)
    exact hinvBall.trans (ENNReal.ofReal_le_ofReal (by linarith))
  have hzeroScalar := (hk0 k hkge0).2 z hzK
  rw [hmap] at hzeroScalar
  change |(Y.term j).S.scalar 0 y - metricScalarAt (L.S.base.metric 0) z| < 1 / 8 at hzeroScalar
  rw [hscalar0] at hzeroScalar
  have hminusScalar := (hkM k hkgeM).2 L.basepoint (by simp)
  change |(Y.term j).S.scalar (-1) (PM.map k L.basepoint) -
    metricScalarAt (L.S.base.metric (-1)) L.basepoint| < 1 / 8 at hminusScalar
  rw [hbaseM, hscalarM] at hminusScalar
  change |(Y.term j).S.scalar (-1) (x j) - 1 / 2| < 1 / 8 at hminusScalar
  have hshift : (Y.term j).S.scalar (-1) (x j) = (Y.term j).S.scalar 0 y := by
    rw [terminalCurvatureNormalizedFlowSeq_scalar, terminalCurvatureNormalizedFlowSeq_scalar,
      zero_div]
    congr 1
    change (r17ThreeFlow h).solution.scalar (-1 / Q) (x j) =
      metricScalarAt ((r17ThreeFlow h).solution.base.metric 0) y
    rw [(r17ThreeFlow h).scalar_eq_initial_phi, (r17ThreeFlow h).initial]
  rw [hshift] at hminusScalar
  have h1 := (abs_lt.mp hzeroScalar).1
  have h2 := (abs_lt.mp hminusScalar).2
  linarith

theorem steady_scalar_decay (h : SteadyNoncollapsed3 g f kappa) (p : M) :
    ∀ eps : ℝ, 0 < eps → ∃ D : ℝ, 0 < D ∧ ∀ y : M,
      D ≤ (riemannianEDistOf g p y).toReal → metricScalarAt g y ≤ eps := by
  classical
  intro eps heps
  by_contra hnot
  have hpoint (i : ℕ) : ∃ y : M,
      (i : ℝ) + 1 ≤ (riemannianEDistOf g p y).toReal ∧ eps < metricScalarAt g y := by
    have hn : ¬ ∀ y : M, (i : ℝ) + 1 ≤ (riemannianEDistOf g p y).toReal →
        metricScalarAt g y ≤ eps := fun hb => hnot ⟨(i : ℝ) + 1, by positivity, hb⟩
    obtain ⟨y, hy⟩ := not_forall.mp hn
    obtain ⟨hd, hR⟩ := Classical.not_imp.mp hy
    exact ⟨y, hd, lt_of_not_ge hR⟩
  choose x hxD hxR using hpoint
  have hescape : Tendsto (fun i => (riemannianEDistOf g p (x i)).toReal) atTop atTop := by
    apply tendsto_atTop.mpr
    intro A
    obtain ⟨n, hn⟩ := exists_nat_gt A
    filter_upwards [eventually_ge_atTop n] with i hi
    have hni : (n : ℝ) ≤ (i : ℝ) := by exact_mod_cast hi
    linarith [hxD i]
  exact steady_no_escaping_scalar_lower_bound h p x hescape heps (fun i => (hxR i).le)

theorem steady_scalar_tendsto_zero_of_escape (h : SteadyNoncollapsed3 g f kappa)
    (p : M) (x : ℕ → M)
    (hescape : Tendsto (fun i => (riemannianEDistOf g p (x i)).toReal) atTop atTop) :
    Tendsto (fun i => metricScalarAt g (x i)) atTop (𝓝 0) := by
  apply Metric.tendsto_nhds.mpr
  intro eps heps
  obtain ⟨D, _hD, hfar⟩ := steady_scalar_decay h p (eps / 2) (by linarith)
  filter_upwards [hescape.eventually (eventually_ge_atTop D)] with i hi
  rw [Real.dist_eq, sub_zero, abs_of_pos (steady_scalar_positive h (x i))]
  exact lt_of_le_of_lt (hfar (x i) hi) (by linarith)

theorem steady_exists_scalar_maximizer_and_critical (h : SteadyNoncollapsed3 g f kappa)
    (p : M) : ∃ q : M, (∀ y : M, metricScalarAt g y ≤ metricScalarAt g q) ∧
      DifferentialGeometry.Geometry.Operator.gradFun g f q = 0 := by
  let _ : ConnectedSpace M := h.connected
  let _ : T2Space (TangentBundle (model 3) M) :=
    BryantVerification.GlobalRadialChart.tangentBundle_t2Space
  let _ : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩
  have hp := steady_scalar_positive h p
  obtain ⟨D, hD, hfar⟩ := steady_scalar_decay h p (metricScalarAt g p / 2) (by linarith)
  let K := riemannianClosedBallOf g p D
  have hK : IsCompact K := h.complete.closedEBall_isCompact p D
  have hpK : p ∈ K := by
    change riemannianEDistOf g p p ≤ ENNReal.ofReal D
    rw [riemannianEDistOf_self]
    exact zero_le
  obtain ⟨q, hqK, hmax⟩ := hK.exists_isMaxOn ⟨p, hpK⟩ (metricScalar_smooth g).continuous.continuousOn
  have hpq : metricScalarAt g p ≤ metricScalarAt g q := hmax hpK
  have hglobal (y : M) : metricScalarAt g y ≤ metricScalarAt g q := by
    by_cases hy : y ∈ K
    · exact hmax hy
    · have hd : D ≤ (riemannianEDistOf g p y).toReal := by
        by_contra hn
        apply hy
        change riemannianEDistOf g p y ≤ ENNReal.ofReal D
        rw [← ENNReal.ofReal_toReal (riemannianEDistOf_ne_top g p y)]
        exact ENNReal.ofReal_le_ofReal (not_le.mp hn).le
      have hb := hfar y hd
      linarith
  refine ⟨q, hglobal, steady_grad_zero_of_scalar_localMax h q ?_⟩
  exact Filter.Eventually.of_forall hglobal

end BryantVerification.Symmetry
