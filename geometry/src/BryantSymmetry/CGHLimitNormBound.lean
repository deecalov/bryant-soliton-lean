import BryantSymmetry.CGHWeakSphereHeat

/-! A geometric bound of the fields passes to the limit read on the cylinder.

In a common chart of the CGH data the Gram entries of the actual source metrics at a chart
point converge to those of the half-line limit (`cgh_chartGram_tendsto`, from the smooth
convergence of the metrics and the equality of metric germs), hence so do the metric matrices
in the local basis (`cgh_localMetricMatrix_tendsto`). If the chart coordinates of the fields
converge at the point and their squared norms in the source metrics are at most `C`, then the
squared norm of the limit vector in the limit metric is at most `C` (`cgh_limit_inner_le`).

On a manifold carrying the classified shrinking cylinder the squared norm of a vector of the
chart is `2(1-t)|W|² + u²` for its reading `(W, u)` on the cylinder
(`shrinking_inner_cylVector`). Together (`cgh_reading_bound`): the reading of the limit
satisfies `2(1-t)|W|² + u² ≤ C`, which is the bound required by the window estimate. -/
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
open BryantVerification.CylinderGradient
open BryantVerification.ParabolicLp BryantVerification.Killing
open BryantVerification.CGHCoordinates BryantVerification.UpstreamAdapter BryantVerification.Symmetry
open BryantVerification.CylinderVector BryantVerification.Angular
set_option maxHeartbeats 1600000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "E2" => EuclideanSpace ℝ (Fin 2)
local notation "ST" => WithLp 2 (ℝ × E3)
private local instance : Fact (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 2+1) := ⟨by simp⟩
private local instance : ∀ y : SpatialNeckSphere, NormedAddCommGroup (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (EuclideanSpace ℝ (Fin 2)))
private local instance : ∀ y : SpatialNeckSphere, NormedSpace ℝ (TangentSpace (𝓡 2) y) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (EuclideanSpace ℝ (Fin 2)))

/-! ### The metric of the cylinder on the vectors read from a chart -/

section Cylinder

variable {N : Type*} [TopologicalSpace N] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) N]
  [IsManifold I3 ∞ N] [T2Space N]

attribute [local instance] cghSupCharted cghSup_isManifold

variable (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ N)

/-- The inner product of two carried vectors in a metric carried from the cylinder is the
inner product on the cylinder. -/
theorem supMetric_pullback_inner_supPush
    (G : SmoothRiemannianMetric SpatialNeckCylinderModel SpatialNeckCylinder) (x : N)
    (a b : TangentSpace SpatialNeckCylinderModel (e.symm x)) :
    (supMetric (Diffeomorph.pullbackMetricCross G e.symm)).inner x (supPush e x a)
        (supPush e x b) = G.inner (e.symm x) a b := by
  have h1 : ∀ v : TangentSpace SpatialNeckCylinderModel (e.symm x),
      mfderiv (model 3) I3 (cghSupEquiv N) x (supPush e x v) =
        (mfderiv I3 SpatialNeckCylinderModel e.symm x).inverse v := fun v =>
    (diffeomorph_derivative_isInvertible (cghSupEquiv N) x).self_apply_inverse _
  have h2 : ∀ v : TangentSpace SpatialNeckCylinderModel (e.symm x),
      mfderiv I3 SpatialNeckCylinderModel e.symm x
        ((mfderiv I3 SpatialNeckCylinderModel e.symm x).inverse v) = v := fun v =>
    (diffeomorph_derivative_isInvertible e.symm x).self_apply_inverse v
  have hs : (supMetric (Diffeomorph.pullbackMetricCross G e.symm)).inner x (supPush e x a)
      (supPush e x b) =
      (Diffeomorph.pullbackMetricCross G e.symm).inner x
        (mfderiv (model 3) I3 (cghSupEquiv N) x (supPush e x a))
        (mfderiv (model 3) I3 (cghSupEquiv N) x (supPush e x b)) :=
    Diffeomorph.pullbackMetricCross_inner (Diffeomorph.pullbackMetricCross G e.symm)
      (cghSupEquiv N) x _ _
  rw [hs, h1, h1]
  have hr : (Diffeomorph.pullbackMetricCross G e.symm).inner x
      ((mfderiv I3 SpatialNeckCylinderModel e.symm x).inverse a)
      ((mfderiv I3 SpatialNeckCylinderModel e.symm x).inverse b) =
      G.inner (e.symm x)
        (mfderiv I3 SpatialNeckCylinderModel e.symm x
          ((mfderiv I3 SpatialNeckCylinderModel e.symm x).inverse a))
        (mfderiv I3 SpatialNeckCylinderModel e.symm x
          ((mfderiv I3 SpatialNeckCylinderModel e.symm x).inverse b)) :=
    Diffeomorph.pullbackMetricCross_inner G e.symm x _ _
  rw [hr, h2, h2]

/-- **The squared norm of a vector of a chart is `2(1-t)|W|² + u²` for its reading on the
cylinder**, on a manifold carrying the classified shrinking cylinder at the time `t`. -/
theorem shrinking_inner_cylVector (γ : SmoothRiemannianMetric I3 N) {t : ℝ} (ht : t < 1)
    (hmodel : Diffeomorph.pullbackMetricCross γ e = scalarOneShrinkingCylinderMetric t ht)
    (α : N) (y c : Model 3) :
    (supMetric γ).inner ((extChartAt (model 3) α).symm y)
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) c)
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) c) =
      2*(1-t)*roundAngularMetric.inner (e.symm ((extChartAt (model 3) α).symm y)).1
        (cylVector e α y c : E2 × ℝ).1 (cylVector e α y c : E2 × ℝ).1 +
        (cylVector e α y c : E2 × ℝ).2 ^ 2 := by
  have hγ : Diffeomorph.pullbackMetricCross (scalarOneShrinkingCylinderMetric t ht) e.symm = γ :=
    Diffeomorph.pullbackMetricCross_symm_eq_iff.mp hmodel
  rw [← supPush_cylVector e α y c, ← hγ, supMetric_pullback_inner_supPush, sq]
  exact scalarOneShrinkingCylinderMetric_inner t ht
    (e.symm ((extChartAt (model 3) α).symm y)).1 (e.symm ((extChartAt (model 3) α).symm y)).2
    (cylVector e α y c : E2 × ℝ).1 (cylVector e α y c : E2 × ℝ).1
    (cylVector e α y c : E2 × ℝ).2 (cylVector e α y c : E2 × ℝ).2

end Cylinder

/-! ### Convergence of the metric matrices in a common chart -/

attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2 PointedRiemannianManifold.sigmaCompact
attribute [local instance] PointedFlowData.topology PointedFlowData.charted
  PointedFlowData.smooth PointedFlowData.t2 PointedFlowData.sigmaCompact
attribute [local instance] sourceDomTop sourceDomCharted sourceDomSmooth sourceDomT2
  targetDomTop targetDomCharted targetDomSmooth targetDomT2 cghSupCharted cghSup_isManifold

section Limit

variable {τ₀ : ℝ}
variable {X : PointedFlowSeq.{u,0,0} (I := I3)} {P : PointedRiemannianManifold.{u,0,0} I3}
  {phi : ℕ → ℕ} (Phi : PointedCGHMaps X P phi) (R : SmoothRiemannianMetric I3 P.M)
  (bf : BumpFamily Phi) (hsrc : SourceIsSigmaCompact Phi) (htgt : TargetIsSigmaCompact Phi)
  (co : HalfLineMetricConvergenceData Phi R bf hsrc htgt)

/-- **The Gram entries of the source metrics at a chart point converge** to those of the
half-line limit. -/
theorem cgh_chartGram_tendsto (hD : X.D = ancientTimeInterval) (α : P.M) (y₀ : Model 3)
    (b : OrthonormalBasis (Fin 3) ℝ E3)
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b) {σ : ℕ → ℕ} (hσ : StrictMono σ)
    {z : ST} (hz : z ∈ parabolicCylinder a.radius) {t : ℝ} {Y : Model 3}
    (hsh : shiftedRealCoordinates b τ₀ y₀ z = (t, Y))
    (i j : Fin (Module.finrank ℝ (Model 3))) :
    Tendsto (fun n => chartGramOnE (supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+σ n)) t))
        (a.center (σ n)) i j Y) atTop
      (𝓝 (chartGramOnE (supMetric (co.gInf t)) α i j Y)) := by
  have hzo : z ∈ parabolicCylinder a.outer :=
    parabolicCylinder_mono a.radius_pos.le a.radius_lt_outer.le hz
  have hYα : Y ∈ (extChartAt (model 3) α).target := by
    have h := (cgh_common_chart_point Phi R bf hsrc htgt co α y₀ b a 0 z hzo).1
    rwa [hsh] at h
  have hYn : ∀ n, Y ∈ (extChartAt (model 3) (a.center n)).target := fun n => by
    have h := a.chart n z hzo
    rwa [hsh] at h
  have ht : t < 0 := by
    have h1 := a.time z hz
    rw [hD, ancientTimeInterval_regular, hsh] at h1
    exact h1
  obtain ⟨m, hm⟩ := exists_nat_ge (-t)
  have hconv : ∀ K' : Set P.M, IsCompact K' → ∀ r : ℕ, ∀ ε : ℝ, 0 < ε →
      ∃ N : ℕ, ∀ n ≥ N, ∀ s ∈ ({t} : Set ℝ),
        metricDerivNormSupOn K' r (gSeqExt Phi R bf hsrc htgt (co.φ n) s) (co.gInf s) R < ε := by
    intro K' hK' r ε hε
    obtain ⟨N,hN⟩ := (co.convergenceOn m).convergence K' hK' r ε hε
    refine ⟨N, fun n hn s hs => ?_⟩
    rw [mem_singleton_iff] at hs
    subst hs
    exact hN n hn s ⟨by linarith, ht.le⟩
  have hSc : IsCompact ((extChartAt (model 3) α).symm '' ({Y} : Set (Model 3))) := by
    rw [image_singleton]
    exact isCompact_singleton
  obtain ⟨Ng, hNg⟩ := bf.grow_cover _ hSc
  rw [Metric.tendsto_atTop]
  intro ε hε
  obtain ⟨N, hN⟩ := chartGram_jets_uniform_of_metric_convergence
    (fun n s => supMetric (gSeqExt Phi R bf hsrc htgt (co.φ n) s))
    (fun s => supMetric (co.gInf s)) (supMetric R)
    (supMetric_uniform_convergence R _ _ _ hconv) α i j
    (isCompact_singleton (x := Y)) (singleton_subset_iff.mpr hYα) 0 (half_pos hε)
  have hτ : Tendsto (fun n => a.start+σ n) atTop atTop :=
    tendsto_atTop_mono (fun n => (hσ.id_le n).trans (Nat.le_add_left _ _)) tendsto_id
  obtain ⟨n₀, hn₀⟩ := eventually_atTop.mp (hτ.eventually_ge_atTop (max N Ng))
  refine ⟨n₀, fun n hn => ?_⟩
  have hn' := hn₀ n hn
  have hgrow : (extChartAt (model 3) ((a.center (σ n) : SourceDomain Phi (co.φ (a.start+σ n))) :
      P.M)).symm Y ∈ bf.grow (co.φ (a.start+σ n)) := by
    rw [a.center_val (σ n)]
    exact hNg _ ((le_max_right _ _).trans (hn'.trans (co.strictMono.id_le _))) ⟨Y, rfl, rfl⟩
  have hgerm := cgh_metric_coordinate_germ Phi R bf hsrc htgt (co.φ (a.start+σ n))
    (a.center (σ n)) (hYn (σ n)) hgrow t
  rw [a.center_val (σ n)] at hgerm
  rw [(hgerm i j).eq_of_nhds, Real.dist_eq]
  have h := hN _ ((le_max_left _ _).trans hn') t rfl Y rfl
  have h' : |chartGramOnE (supMetric (gSeqExt Phi R bf hsrc htgt (co.φ (a.start+σ n)) t)) α i j Y -
      chartGramOnE (supMetric (co.gInf t)) α i j Y| ≤ ε/2 := by
    simpa only [iteratedFDeriv_zero_eq_comp, Function.comp_apply, ← map_sub,
      LinearIsometryEquiv.norm_map, Real.norm_eq_abs] using h
  exact lt_of_le_of_lt h' (half_lt_self hε)

/-- **The metric matrices of the source metrics at a chart point converge** to that of the
half-line limit. -/
theorem cgh_localMetricMatrix_tendsto (hD : X.D = ancientTimeInterval) (α : P.M) (y₀ : Model 3)
    (b : OrthonormalBasis (Fin 3) ℝ E3)
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b) {σ : ℕ → ℕ} (hσ : StrictMono σ)
    {z : ST} (hz : z ∈ parabolicCylinder a.radius) {t : ℝ} {Y : Model 3}
    (hsh : shiftedRealCoordinates b τ₀ y₀ z = (t, Y)) (k l : Fin 3) :
    Tendsto (fun n => localMetricMatrix
        (supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+σ n)) t)) (a.center (σ n)) Y k l)
      atTop (𝓝 (localMetricMatrix (supMetric (co.gInf t)) α Y k l)) := by
  have hG := cgh_chartGram_tendsto Phi R bf hsrc htgt co hD α y₀ b a hσ hz hsh
  simp only [localMetricMatrix_native, Matrix.mul_apply, Matrix.transpose_apply]
  exact tendsto_finsetSum _ fun j _ =>
    Tendsto.mul_const _ (tendsto_finsetSum _ fun i _ => Tendsto.const_mul _ (hG i j))

/-- **A bound of the squared norms of the fields passes to the limit vector.** -/
theorem cgh_limit_inner_le (hD : X.D = ancientTimeInterval) (α : P.M) (y₀ : Model 3)
    (b : OrthonormalBasis (Fin 3) ℝ E3)
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b)
    (U : ∀ k : ℕ, ℝ → SmoothVectorField (SourceDomain Phi k)) {σ : ℕ → ℕ} (hσ : StrictMono σ)
    {z : ST} (hz : z ∈ parabolicCylinder a.radius) {t : ℝ} {Y : Model 3}
    (hsh : shiftedRealCoordinates b τ₀ y₀ z = (t, Y)) {v : Model 3}
    (hconv : Tendsto (fun n => localVectorCoordinates (a.center (σ n))
      (U (co.φ (a.start+σ n)) t) Y) atTop (𝓝 v)) {C : ℝ}
    (hbound : ∀ n, (supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+σ n)) t)).inner
      ((extChartAt (model 3) (a.center (σ n))).symm Y)
      (U (co.φ (a.start+σ n)) t ((extChartAt (model 3) (a.center (σ n))).symm Y))
      (U (co.φ (a.start+σ n)) t ((extChartAt (model 3) (a.center (σ n))).symm Y)) ≤ C) :
    (supMetric (co.gInf t)).inner ((extChartAt (model 3) α).symm Y)
      (trivFromE (model 3) α ((extChartAt (model 3) α).symm Y) v)
      (trivFromE (model 3) α ((extChartAt (model 3) α).symm Y) v) ≤ C := by
  have hzo : z ∈ parabolicCylinder a.outer :=
    parabolicCylinder_mono a.radius_pos.le a.radius_lt_outer.le hz
  have hYn : ∀ n, Y ∈ (extChartAt (model 3) (a.center n)).target := fun n => by
    have h := a.chart n z hzo
    rwa [hsh] at h
  have hL := cgh_localMetricMatrix_tendsto Phi R bf hsrc htgt co hD α y₀ b a hσ hz hsh
  rw [← localMetricMatrix_bilinear]
  have hq : ∀ n, localVectorCoordinates (a.center (σ n)) (U (co.φ (a.start+σ n)) t) Y ⬝ᵥ
      (localMetricMatrix (supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+σ n)) t))
        (a.center (σ n)) Y).mulVec
        (localVectorCoordinates (a.center (σ n)) (U (co.φ (a.start+σ n)) t) Y) ≤ C := by
    intro n
    rw [← local_inner_coordinates _ (a.center (σ n)) (U (co.φ (a.start+σ n)) t)
      (U (co.φ (a.start+σ n)) t) (hYn (σ n))]
    exact hbound n
  have htend : Tendsto (fun n =>
      localVectorCoordinates (a.center (σ n)) (U (co.φ (a.start+σ n)) t) Y ⬝ᵥ
      (localMetricMatrix (supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+σ n)) t))
        (a.center (σ n)) Y).mulVec
        (localVectorCoordinates (a.center (σ n)) (U (co.φ (a.start+σ n)) t) Y)) atTop
      (𝓝 (v ⬝ᵥ (localMetricMatrix (supMetric (co.gInf t)) α Y).mulVec v)) := by
    simp only [dotProduct, Matrix.mulVec]
    exact tendsto_finsetSum _ fun k _ => (tendsto_pi_nhds.mp hconv k).mul
      (tendsto_finsetSum _ fun l _ => (hL k l).mul (tendsto_pi_nhds.mp hconv l))
  exact le_of_tendsto' htend hq

/-- **The reading of the limit on the cylinder is bounded by the bound of the fields.** On a
limit carrying the classified shrinking cylinder, if the coordinates of the fields converge at
a point of the working cylinder of a common chart and their squared norms in the source
metrics are at most `C`, then the reading `(W, u)` of the limit vector on the cylinder
satisfies `2(1-t)|W|² + u² ≤ C`. -/
theorem cgh_reading_bound (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, I3⟯ P.M)
    (hD : X.D = ancientTimeInterval)
    (hmodel : ∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (co.gInf s) e =
      scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num)))
    (α : P.M) (y₀ : Model 3) (b : OrthonormalBasis (Fin 3) ℝ E3)
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b)
    (U : ∀ k : ℕ, ℝ → SmoothVectorField (SourceDomain Phi k)) {σ : ℕ → ℕ} (hσ : StrictMono σ)
    {z : ST} (hz : z ∈ parabolicCylinder a.radius) {t : ℝ} {Y : Model 3}
    (hsh : shiftedRealCoordinates b τ₀ y₀ z = (t, Y)) {v : Model 3}
    (hconv : Tendsto (fun n => localVectorCoordinates (a.center (σ n))
      (U (co.φ (a.start+σ n)) t) Y) atTop (𝓝 v)) {C : ℝ}
    (hbound : ∀ n, (supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+σ n)) t)).inner
      ((extChartAt (model 3) (a.center (σ n))).symm Y)
      (U (co.φ (a.start+σ n)) t ((extChartAt (model 3) (a.center (σ n))).symm Y))
      (U (co.φ (a.start+σ n)) t ((extChartAt (model 3) (a.center (σ n))).symm Y)) ≤ C) :
    2*(1-t)*roundAngularMetric.inner (e.symm ((extChartAt (model 3) α).symm Y)).1
        (cylVector e α Y v : E2 × ℝ).1 (cylVector e α Y v : E2 × ℝ).1 +
      (cylVector e α Y v : E2 × ℝ).2 ^ 2 ≤ C := by
  have ht : t < 0 := by
    have h1 := a.time z hz
    rw [hD, ancientTimeInterval_regular, hsh] at h1
    exact h1
  rw [← shrinking_inner_cylVector e (co.gInf t) (ht.trans one_pos) (hmodel t ht.le) α Y v]
  exact cgh_limit_inner_le Phi R bf hsrc htgt co hD α y₀ b a U hσ hz hsh hconv hbound

end Limit

end BryantVerification.VectorTransport
