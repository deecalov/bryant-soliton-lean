import BryantSymmetry.CGHConnectionConvergence
import BryantSymmetry.CoefficientJetConversion
import BryantSymmetry.NativeCoefficientGerms

/-! Uniform convergence of the chart jets in the same CGH charts.

The coefficients of the coordinate heat system are fixed linear and algebraic expressions in
the chart jets: the inverse Gram entries with up to two spatial derivatives, the Christoffel
symbols with one, and the Ricci tensor. Equal metric germs give equal jets. The jets of the
metric extensions converge uniformly on compact sets of the chart, uniformly in time, to those
of the half-line limit, by the smooth convergence of the metrics. On a tail of the sequence
the jets of the actual source metrics at the points of a compact set of the common cylinder
are those of the extensions, so they converge uniformly there; the limit jets are
continuous. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
universe u
namespace BryantVerification.CGHCoordinates
open DifferentialGeometry DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Tensor.Coordinates DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood.FiniteHorn
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter BryantVerification.VectorTransport BryantVerification.ParabolicLp
open BryantVerification.Symmetry BryantVerification.Killing
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E" => Model 3
local notation "Idx" => Fin (Module.finrank ℝ E)

/-- The space of chart jets entering the coefficients. -/
abbrev ChartJetSpace :=
  (Idx → Idx → ℝ) × (Fin 3 → Idx → Idx → ℝ) × (Fin 3 → Fin 3 → Idx → Idx → ℝ) ×
    (Idx → Idx → Idx → ℝ) × (Fin 3 → Idx → Idx → Idx → ℝ) × (Idx → Idx → ℝ)

section Jets
variable {M : Type*} [TopologicalSpace M] [ChartedSpace E M] [IsManifold (model 3) ∞ M]

/-- The chart jets of a metric at a chart point: inverse Gram entries with their first and
second spatial derivatives along the local basis, Christoffel symbols with their first
derivatives, and the Ricci tensor. -/
def chartJets (g : SmoothRiemannianMetric (model 3) M) (β : M) (y : E) : ChartJetSpace :=
  (fun r s => chartInvGramOnE g β r s y,
   fun d r s => iteratedFDeriv ℝ 1 (chartInvGramOnE g β r s) y ![localModelBasis d],
   fun d e r s => iteratedFDeriv ℝ 2 (chartInvGramOnE g β r s) y
     ![localModelBasis e, localModelBasis d],
   fun i j k => chartChristoffel g β i j k y,
   fun d i j k => iteratedFDeriv ℝ 1 (chartChristoffel g β i j k) y ![localModelBasis d],
   fun i j => chartRicciTensor g β i j y)

/-- Equal metric germs give equal chart jets. -/
theorem chartJets_eq_of_germ {N : Type*} [TopologicalSpace N] [ChartedSpace E N]
    [IsManifold (model 3) ∞ N] (g : SmoothRiemannianMetric (model 3) M)
    (h : SmoothRiemannianMetric (model 3) N) (β : M) (β' : N) {y : E}
    (hg : ∀ i j : Idx, chartGramOnE g β i j =ᶠ[𝓝 y] chartGramOnE h β' i j) :
    chartJets g β y = chartJets h β' y := by
  have hi := inverseGram_germ g h β β' hg
  have hc := christoffel_germ g h β β' hg
  have hr := ricci_germ g h β β' hg
  simp only [chartJets, Prod.mk.injEq]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · funext r s
    exact (hi r s).eq_of_nhds
  · funext d r s
    rw [((hi r s).iteratedFDeriv (𝕜 := ℝ) 1).eq_of_nhds]
  · funext d e r s
    rw [((hi r s).iteratedFDeriv (𝕜 := ℝ) 2).eq_of_nhds]
  · funext i j k
    exact (hc i j k).eq_of_nhds
  · funext d i j k
    rw [((hc i j k).iteratedFDeriv (𝕜 := ℝ) 1).eq_of_nhds]
  · funext i j
    exact (hr i j).eq_of_nhds

omit [IsManifold (model 3) ∞ M] in
/-- A multilinear difference evaluated on unit basis vectors. -/
theorem abs_iteratedFDeriv_basis_le {n : ℕ} (A : ContinuousMultilinearMap ℝ (fun _ : Fin n => E) ℝ)
    (m : Fin n → E) (hm : ∀ i, ‖m i‖ = 1) : |A m| ≤ ‖A‖ := by
  have h := A.le_opNorm m
  simp only [hm, Finset.prod_const_one, mul_one] at h
  simpa [Real.norm_eq_abs] using h

variable [T2Space M] [SigmaCompactSpace M]

/-- The chart jets of a sequence of metric families converging smoothly on compact sets,
uniformly on a compact time set, converge uniformly on compact subsets of the chart. -/
theorem chartJets_uniform (R : SmoothRiemannianMetric (model 3) M)
    (G : ℕ → ℝ → SmoothRiemannianMetric (model 3) M) (g : ℝ → SmoothRiemannianMetric (model 3) M)
    {D : RealTimeInterval} (hg : MetricFamilySmoothOn D g) {J : Set ℝ} (hJreg : J ⊆ D.regular)
    (hJ : IsCompact J)
    (hconv : ∀ K : Set M, IsCompact K → ∀ r : ℕ, ∀ ε : ℝ, 0 < ε →
      ∃ N : ℕ, ∀ n ≥ N, ∀ t ∈ J, metricDerivNormSupOn K r (G n t) (g t) R < ε)
    (α : M) {K : Set E} (hK : IsCompact K) (hKt : K ⊆ (extChartAt (model 3) α).target) :
    ∀ ε : ℝ, 0 < ε → ∃ N : ℕ, ∀ n ≥ N, ∀ t ∈ J, ∀ y ∈ K,
      ‖chartJets (G n t) α y - chartJets (g t) α y‖ ≤ ε := by
  intro ε hε
  have hb : ∀ d : Fin 3, ‖localModelBasis d‖ = 1 := norm_localModelBasis
  have ev : ∀ {P : ℕ → Prop}, (∃ N : ℕ, ∀ n ≥ N, P n) → ∀ᶠ n in atTop, P n :=
    fun h => eventually_atTop.mpr h
  have eA0 : ∀ᶠ n in atTop, ∀ i j : Idx, ∀ t ∈ J, ∀ y ∈ K,
      ‖iteratedFDeriv ℝ 0 (chartInvGramOnE (G n t) α i j) y -
        iteratedFDeriv ℝ 0 (chartInvGramOnE (g t) α i j) y‖ ≤ ε := by
    simp only [eventually_all]
    exact fun i j => ev (common_inverse_metric_jets_converge R G g hg hJreg hJ hconv α hK hKt i j 0 ε hε)
  have eA1 : ∀ᶠ n in atTop, ∀ i j : Idx, ∀ t ∈ J, ∀ y ∈ K,
      ‖iteratedFDeriv ℝ 1 (chartInvGramOnE (G n t) α i j) y -
        iteratedFDeriv ℝ 1 (chartInvGramOnE (g t) α i j) y‖ ≤ ε := by
    simp only [eventually_all]
    exact fun i j => ev (common_inverse_metric_jets_converge R G g hg hJreg hJ hconv α hK hKt i j 1 ε hε)
  have eA2 : ∀ᶠ n in atTop, ∀ i j : Idx, ∀ t ∈ J, ∀ y ∈ K,
      ‖iteratedFDeriv ℝ 2 (chartInvGramOnE (G n t) α i j) y -
        iteratedFDeriv ℝ 2 (chartInvGramOnE (g t) α i j) y‖ ≤ ε := by
    simp only [eventually_all]
    exact fun i j => ev (common_inverse_metric_jets_converge R G g hg hJreg hJ hconv α hK hKt i j 2 ε hε)
  have eC0 : ∀ᶠ n in atTop, ∀ i j k : Idx, ∀ t ∈ J, ∀ y ∈ K,
      ‖iteratedFDeriv ℝ 0 (chartChristoffel (G n t) α i j k) y -
        iteratedFDeriv ℝ 0 (chartChristoffel (g t) α i j k) y‖ ≤ ε := by
    simp only [eventually_all]
    exact fun i j k => ev (common_connection_jets_converge R G g hg hJreg hJ hconv α hK hKt i j k 0 ε hε)
  have eC1 : ∀ᶠ n in atTop, ∀ i j k : Idx, ∀ t ∈ J, ∀ y ∈ K,
      ‖iteratedFDeriv ℝ 1 (chartChristoffel (G n t) α i j k) y -
        iteratedFDeriv ℝ 1 (chartChristoffel (g t) α i j k) y‖ ≤ ε := by
    simp only [eventually_all]
    exact fun i j k => ev (common_connection_jets_converge R G g hg hJreg hJ hconv α hK hKt i j k 1 ε hε)
  have eT0 : ∀ᶠ n in atTop, ∀ i j : Idx, ∀ t ∈ J, ∀ y ∈ K,
      ‖iteratedFDeriv ℝ 0 (chartRicciTensor (G n t) α i j) y -
        iteratedFDeriv ℝ 0 (chartRicciTensor (g t) α i j) y‖ ≤ ε := by
    simp only [eventually_all]
    exact fun i j => ev (common_Ricci_jets_converge R G g hg hJreg hJ hconv α hK hKt i j 0 ε hε)
  obtain ⟨N, hN⟩ := eventually_atTop.mp (eA0.and (eA1.and (eA2.and (eC0.and (eC1.and eT0)))))
  refine ⟨N, fun n hn t ht y hy => ?_⟩
  obtain ⟨hA0, hA1, hA2, hC0, hC1, hT0⟩ := hN n hn
  have z0 : ∀ {f g' : E → ℝ}, ‖iteratedFDeriv ℝ 0 f y - iteratedFDeriv ℝ 0 g' y‖ ≤ ε →
      ‖f y - g' y‖ ≤ ε := fun h => by
    simpa only [iteratedFDeriv_zero_eq_comp, Function.comp_apply, ← map_sub,
      LinearIsometryEquiv.norm_map] using h
  have z1 : ∀ {f g' : E → ℝ} (d : Fin 3), ‖iteratedFDeriv ℝ 1 f y - iteratedFDeriv ℝ 1 g' y‖ ≤ ε →
      ‖iteratedFDeriv ℝ 1 f y ![localModelBasis d] -
        iteratedFDeriv ℝ 1 g' y ![localModelBasis d]‖ ≤ ε := fun {f g'} d h => by
    have h2 := abs_iteratedFDeriv_basis_le (iteratedFDeriv ℝ 1 f y - iteratedFDeriv ℝ 1 g' y)
      ![localModelBasis d] (fun i => by fin_cases i; exact hb d)
    rw [Real.norm_eq_abs]
    exact h2.trans h
  have z2 : ∀ {f g' : E → ℝ} (d e : Fin 3),
      ‖iteratedFDeriv ℝ 2 f y - iteratedFDeriv ℝ 2 g' y‖ ≤ ε →
      ‖iteratedFDeriv ℝ 2 f y ![localModelBasis e, localModelBasis d] -
        iteratedFDeriv ℝ 2 g' y ![localModelBasis e, localModelBasis d]‖ ≤ ε :=
      fun {f g'} d e h => by
    have h2 := abs_iteratedFDeriv_basis_le (iteratedFDeriv ℝ 2 f y - iteratedFDeriv ℝ 2 g' y)
      ![localModelBasis e, localModelBasis d] (fun i => by fin_cases i <;> simp [hb])
    rw [Real.norm_eq_abs]
    exact h2.trans h
  have hε0 := hε.le
  refine norm_prod_le_iff.mpr ⟨?_, norm_prod_le_iff.mpr ⟨?_, norm_prod_le_iff.mpr ⟨?_,
    norm_prod_le_iff.mpr ⟨?_, norm_prod_le_iff.mpr ⟨?_, ?_⟩⟩⟩⟩⟩
  · change ‖(fun r s => chartInvGramOnE (G n t) α r s y) -
      (fun r s => chartInvGramOnE (g t) α r s y)‖ ≤ ε
    refine (pi_norm_le_iff_of_nonneg hε0).mpr fun i => (pi_norm_le_iff_of_nonneg hε0).mpr
      fun j => ?_
    exact z0 (hA0 i j t ht y hy)
  · change ‖(fun d r s => iteratedFDeriv ℝ 1 (chartInvGramOnE (G n t) α r s) y
        ![localModelBasis d]) -
      (fun d r s => iteratedFDeriv ℝ 1 (chartInvGramOnE (g t) α r s) y ![localModelBasis d])‖ ≤ ε
    refine (pi_norm_le_iff_of_nonneg hε0).mpr fun d => (pi_norm_le_iff_of_nonneg hε0).mpr
      fun i => (pi_norm_le_iff_of_nonneg hε0).mpr fun j => ?_
    exact z1 d (hA1 i j t ht y hy)
  · change ‖(fun d e r s => iteratedFDeriv ℝ 2 (chartInvGramOnE (G n t) α r s) y
        ![localModelBasis e, localModelBasis d]) -
      (fun d e r s => iteratedFDeriv ℝ 2 (chartInvGramOnE (g t) α r s) y
        ![localModelBasis e, localModelBasis d])‖ ≤ ε
    refine (pi_norm_le_iff_of_nonneg hε0).mpr fun d => (pi_norm_le_iff_of_nonneg hε0).mpr
      fun e => (pi_norm_le_iff_of_nonneg hε0).mpr fun i => (pi_norm_le_iff_of_nonneg hε0).mpr
      fun j => ?_
    exact z2 d e (hA2 i j t ht y hy)
  · change ‖(fun i j k => chartChristoffel (G n t) α i j k y) -
      (fun i j k => chartChristoffel (g t) α i j k y)‖ ≤ ε
    refine (pi_norm_le_iff_of_nonneg hε0).mpr fun i => (pi_norm_le_iff_of_nonneg hε0).mpr
      fun j => (pi_norm_le_iff_of_nonneg hε0).mpr fun k => ?_
    exact z0 (hC0 i j k t ht y hy)
  · change ‖(fun d i j k => iteratedFDeriv ℝ 1 (chartChristoffel (G n t) α i j k) y
        ![localModelBasis d]) -
      (fun d i j k => iteratedFDeriv ℝ 1 (chartChristoffel (g t) α i j k) y
        ![localModelBasis d])‖ ≤ ε
    refine (pi_norm_le_iff_of_nonneg hε0).mpr fun d => (pi_norm_le_iff_of_nonneg hε0).mpr
      fun i => (pi_norm_le_iff_of_nonneg hε0).mpr fun j => (pi_norm_le_iff_of_nonneg hε0).mpr
      fun k => ?_
    exact z1 d (hC1 i j k t ht y hy)
  · change ‖(fun i j => chartRicciTensor (G n t) α i j y) -
      (fun i j => chartRicciTensor (g t) α i j y)‖ ≤ ε
    refine (pi_norm_le_iff_of_nonneg hε0).mpr fun i => (pi_norm_le_iff_of_nonneg hε0).mpr
      fun j => ?_
    exact z0 (hT0 i j t ht y hy)

end Jets

section Continuity
variable {M : Type*} [TopologicalSpace M] [ChartedSpace E M] [IsManifold (model 3) ∞ M]

omit [IsManifold (model 3) ∞ M] in
/-- Evaluation of a continuous family of multilinear maps on fixed vectors is continuous. -/
theorem continuousAt_iteratedFDeriv_eval {n : ℕ} {Q : Type*} [TopologicalSpace Q]
    {F : Q → ContinuousMultilinearMap ℝ (fun _ : Fin n => E) ℝ} {q : Q} (hF : ContinuousAt F q)
    (m : Fin n → E) : ContinuousAt (fun q' => F q' m) q :=
  (continuous_eval_const m).continuousAt.comp hF

/-- The chart jets of a smooth metric family are jointly continuous in time and space on the
regular times and the chart target. -/
theorem chartJets_continuousAt (g : ℝ → SmoothRiemannianMetric (model 3) M) {D : RealTimeInterval}
    (hg : MetricFamilySmoothOn D g) (β : M) {t : ℝ} {y : E} (ht : t ∈ D.regular)
    (hy : y ∈ (extChartAt (model 3) β).target) :
    ContinuousAt (fun p : ℝ × E => chartJets (g p.1) β p.2) (t, y) := by
  have hopen : IsOpen (D.regular ×ˢ (extChartAt (model 3) β).target) :=
    D.regular_isOpen.prod (isOpen_extChartAt_target β)
  have hmem : (t, y) ∈ D.regular ×ˢ (extChartAt (model 3) β).target := ⟨ht, hy⟩
  have hint : interior (extChartAt (model 3) β).target = (extChartAt (model 3) β).target :=
    (isOpen_extChartAt_target β).interior_eq
  have hgram := BryantVerification.CGHCoordinates.metric_smooth_gram_joint g hg β
  have hyi : y ∈ interior (extChartAt (model 3) β).target := by rw [hint]; exact hy
  have hIG : ∀ (r : ℕ) (i j : Idx), ContinuousAt
      (fun p : ℝ × E => iteratedFDeriv ℝ r (chartInvGramOnE (g p.1) β i j) p.2) (t, y) := by
    intro r i j
    have h := (hg.chartInvGramOnE_contDiffOn Subset.rfl β i j).iteratedFDeriv_snd
      (G := fun t y => chartInvGramOnE (g t) β i j y) isOpen_interior r (m := 0) (n := ∞)
      (by simpa only [zero_add] using
        (show (r : WithTop ℕ∞) ≤ ∞ from WithTop.coe_le_coe.mpr le_top))
    rw [hint] at h
    exact (h.continuousOn).continuousAt (hopen.mem_nhds hmem)
  have hCh : ∀ (r : ℕ) (i j k : Idx), ContinuousAt
      (fun p : ℝ × E => iteratedFDeriv ℝ r (chartChristoffel (g p.1) β i j k) p.2) (t, y) := by
    intro r i j k
    have h := (hg.chartChristoffelOnE_contDiffOn Subset.rfl D.regular_isOpen.uniqueDiffOn β i j k
      ).iteratedFDeriv_snd (G := fun t y => chartChristoffel (g t) β i j k y) isOpen_interior r
      (m := 0) (n := ∞)
      (by simpa only [zero_add] using
        (show (r : WithTop ℕ∞) ≤ ∞ from WithTop.coe_le_coe.mpr le_top))
    rw [hint] at h
    exact (h.continuousOn).continuousAt (hopen.mem_nhds hmem)
  have hRT : ∀ i j : Idx, ContinuousAt
      (fun p : ℝ × E => chartRicciTensor (g p.1) β i j p.2) (t, y) := fun i j =>
    (chartRicciTensor_joint_contDiffAt g β hgram i j ht hyi).continuousAt
  have hIG0 : ∀ i j : Idx, ContinuousAt
      (fun p : ℝ × E => chartInvGramOnE (g p.1) β i j p.2) (t, y) := fun i j =>
    (chartInvGramOnE_joint_contDiffAt g β hgram i j ht hyi).continuousAt
  have hCh0 : ∀ i j k : Idx, ContinuousAt
      (fun p : ℝ × E => chartChristoffel (g p.1) β i j k p.2) (t, y) := fun i j k =>
    (chartChristoffel_joint_contDiffAt g β hgram i j k ht hyi).continuousAt
  refine ContinuousAt.prodMk ?_ (ContinuousAt.prodMk ?_ (ContinuousAt.prodMk ?_
    (ContinuousAt.prodMk ?_ (ContinuousAt.prodMk ?_ ?_))))
  · exact continuousAt_pi.mpr fun i => continuousAt_pi.mpr fun j => hIG0 i j
  · exact continuousAt_pi.mpr fun d => continuousAt_pi.mpr fun i => continuousAt_pi.mpr fun j =>
      continuousAt_iteratedFDeriv_eval (hIG 1 i j) _
  · exact continuousAt_pi.mpr fun d => continuousAt_pi.mpr fun e => continuousAt_pi.mpr fun i =>
      continuousAt_pi.mpr fun j => continuousAt_iteratedFDeriv_eval (hIG 2 i j) _
  · exact continuousAt_pi.mpr fun i => continuousAt_pi.mpr fun j => continuousAt_pi.mpr fun k =>
      hCh0 i j k
  · exact continuousAt_pi.mpr fun d => continuousAt_pi.mpr fun i => continuousAt_pi.mpr fun j =>
      continuousAt_pi.mpr fun k => continuousAt_iteratedFDeriv_eval (hCh 1 i j k) _
  · exact continuousAt_pi.mpr fun i => continuousAt_pi.mpr fun j => hRT i j

end Continuity

attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold
local notation "ST" => WithLp 2 (ℝ × EuclideanSpace ℝ (Fin 3))
variable {τ₀ : ℝ}
variable {X : PointedFlowSeq.{u,0,0} (I := I3)} {P : PointedRiemannianManifold.{u,0,0} I3}
  {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi) (R : SmoothRiemannianMetric I3 P.M)
  (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
  (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)

/-- The chart jets of the actual source metrics converge uniformly on compact sets of the
common cylinder to those of the half-line limit. -/
theorem cgh_chartJets_uniform (hD : X.D = ancientTimeInterval) (α : P.M) (y₀ : Model 3)
    (b : OrthonormalBasis (Fin 3) ℝ (EuclideanSpace ℝ (Fin 3)))
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b) {σ : ℕ → ℕ} (hσ : StrictMono σ)
    {K : Set ST} (hK : IsCompact K) (hKr : K ⊆ parabolicCylinder a.radius) :
    TendstoUniformlyOn (fun n z => chartJets (supMetric (sourceMetric Phi hsrc htgt
        (co.φ (a.start+σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1)) (a.center (σ n))
        (shiftedRealCoordinates b τ₀ y₀ z).2)
      (fun z => chartJets (supMetric (co.gInf (shiftedRealCoordinates b τ₀ y₀ z).1)) α
        (shiftedRealCoordinates b τ₀ y₀ z).2) atTop K := by
  have hcrd : Continuous (shiftedRealCoordinates b τ₀ y₀) :=
    continuous_iff_continuousAt.mpr fun w =>
      (shiftedRealCoordinates_hasFDerivAt b τ₀ y₀ w).continuousAt
  have hKt : IsCompact ((fun z => (shiftedRealCoordinates b τ₀ y₀ z).1) '' K) :=
    hK.image (continuous_fst.comp hcrd)
  have hKy : IsCompact ((fun z => (shiftedRealCoordinates b τ₀ y₀ z).2) '' K) :=
    hK.image (continuous_snd.comp hcrd)
  have hzo : ∀ z ∈ K, z ∈ parabolicCylinder a.outer := fun z hz =>
    parabolicCylinder_mono a.radius_pos.le a.radius_lt_outer.le (hKr hz)
  have hKyt : (fun z => (shiftedRealCoordinates b τ₀ y₀ z).2) '' K ⊆
      (extChartAt (model 3) α).target := by
    rintro _ ⟨z, hz, rfl⟩
    exact (cgh_common_chart_point Phi R bf hsrc htgt co α y₀ b a 0 z (hzo z hz)).1
  have hneg : ∀ t ∈ (fun z => (shiftedRealCoordinates b τ₀ y₀ z).1) '' K, t < 0 := by
    rintro _ ⟨z, hz, rfl⟩
    have h1 := a.time z (hKr hz)
    rw [hD, ancientTimeInterval_regular] at h1
    exact h1
  have hreg : Iio (0:ℝ) ⊆ X.D.regular := by rw [hD]; exact Subset.rfl
  have hcarrier : X.D.carrier = Iic (0:ℝ) := by rw [hD]; rfl
  have hg := co.metricSmooth Phi hcarrier hreg
  have hJreg : (fun z => (shiftedRealCoordinates b τ₀ y₀ z).1) '' K ⊆ X.D.regular :=
    fun t ht => hreg (hneg t ht)
  obtain ⟨L, hL⟩ := hKt.bddBelow
  obtain ⟨m, hm⟩ := exists_nat_ge (-L)
  have hconv : ∀ K' : Set P.M, IsCompact K' → ∀ r : ℕ, ∀ ε : ℝ, 0 < ε →
      ∃ N : ℕ, ∀ n ≥ N, ∀ s ∈ (fun z => (shiftedRealCoordinates b τ₀ y₀ z).1) '' K,
        metricDerivNormSupOn K' r (gSeqExt Phi R bf hsrc htgt (co.φ n) s) (co.gInf s) R < ε := by
    intro K' hK' r ε hε
    obtain ⟨N,hN⟩ := (co.convergenceOn m).convergence K' hK' r ε hε
    exact ⟨N, fun n hn s hs => hN n hn s ⟨by linarith [hL hs], (hneg s hs).le⟩⟩
  have hU := chartJets_uniform (supMetric R)
    (fun n t => supMetric (gSeqExt Phi R bf hsrc htgt (co.φ n) t))
    (fun t => supMetric (co.gInf t)) (supMetric_smooth _ hg) hJreg hKt
    (supMetric_uniform_convergence R _ _ _ hconv) α hKy hKyt
  have hSc : IsCompact ((extChartAt (model 3) α).symm ''
      ((fun z => (shiftedRealCoordinates b τ₀ y₀ z).2) '' K)) :=
    hKy.image_of_continuousOn ((continuousOn_extChartAt_symm α).mono hKyt)
  obtain ⟨Ng, hNg⟩ := bf.grow_cover _ hSc
  rw [Metric.tendstoUniformlyOn_iff]
  intro ε hε
  obtain ⟨N, hN⟩ := hU (ε/2) (half_pos hε)
  have hτ : Tendsto (fun n => a.start+σ n) atTop atTop :=
    tendsto_atTop_mono (fun n => (hσ.id_le n).trans (Nat.le_add_left _ _)) tendsto_id
  filter_upwards [hτ.eventually_ge_atTop (max N Ng)] with n hn
  intro z hz
  have hgrow : (extChartAt (model 3) ((a.center (σ n) : SourceDomain Phi (co.φ (a.start+σ n))) :
      P.M)).symm (shiftedRealCoordinates b τ₀ y₀ z).2 ∈ bf.grow (co.φ (a.start+σ n)) := by
    rw [a.center_val (σ n)]
    exact hNg _ ((le_max_right _ _).trans (hn.trans (co.strictMono.id_le _)))
      ⟨_, ⟨z, hz, rfl⟩, rfl⟩
  have hgerm := cgh_metric_coordinate_germ Phi R bf hsrc htgt (co.φ (a.start+σ n))
    (a.center (σ n)) (a.chart (σ n) z (hzo z hz)) hgrow (shiftedRealCoordinates b τ₀ y₀ z).1
  rw [a.center_val (σ n)] at hgerm
  rw [chartJets_eq_of_germ _ _ _ _ hgerm, dist_comm, dist_eq_norm]
  exact lt_of_le_of_lt (hN _ ((le_max_left _ _).trans hn) _ ⟨z, hz, rfl⟩ _ ⟨z, hz, rfl⟩)
    (half_lt_self hε)

/-- The chart jets of the half-line limit are continuous on the common cylinder. -/
theorem cgh_limit_chartJets_continuousOn (hD : X.D = ancientTimeInterval) (α : P.M)
    (y₀ : Model 3) (b : OrthonormalBasis (Fin 3) ℝ (EuclideanSpace ℝ (Fin 3)))
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b) {K : Set ST}
    (hKr : K ⊆ parabolicCylinder a.radius) :
    ContinuousOn (fun z => chartJets (supMetric (co.gInf (shiftedRealCoordinates b τ₀ y₀ z).1))
      α (shiftedRealCoordinates b τ₀ y₀ z).2) K := by
  have hreg : Iio (0:ℝ) ⊆ X.D.regular := by rw [hD]; exact Subset.rfl
  have hcarrier : X.D.carrier = Iic (0:ℝ) := by rw [hD]; rfl
  have hg := supMetric_smooth _ (co.metricSmooth Phi hcarrier hreg)
  intro z hz
  have hzo : z ∈ parabolicCylinder a.outer :=
    parabolicCylinder_mono a.radius_pos.le a.radius_lt_outer.le (hKr hz)
  have hy := (cgh_common_chart_point Phi R bf hsrc htgt co α y₀ b a 0 z hzo).1
  have ht : (shiftedRealCoordinates b τ₀ y₀ z).1 ∈ X.D.regular := a.time z (hKr hz)
  have hcrd : ContinuousAt (shiftedRealCoordinates b τ₀ y₀) z :=
    (shiftedRealCoordinates_hasFDerivAt b τ₀ y₀ z).continuousAt
  exact ((chartJets_continuousAt _ hg α ht hy).comp_of_eq hcrd rfl).continuousWithinAt

end BryantVerification.CGHCoordinates
