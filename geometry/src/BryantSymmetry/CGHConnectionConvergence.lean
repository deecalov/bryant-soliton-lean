import BryantSymmetry.CGHContractionLimits

/-! Convergence of the connection form in the same CGH charts.

The connection form in a chart is the bilinear map whose coefficients are the Christoffel
symbols of that chart. The smooth convergence of the metrics gives convergence of these
symbols, hence convergence in norm of the connection form. On a tail of the sequence the
connection form of the actual source metrics at a point of the common cylinder is that of
the metric extensions in the fixed chart of the limit manifold, so it converges to the
connection form of the half-line limit `co.gInf`. -/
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
set_option maxHeartbeats 1400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

section Standard
local notation "E" => Model 3
local notation "Idx" => Fin (Module.finrank ℝ E)
variable {M : Type*} [TopologicalSpace M] [ChartedSpace E M] [IsManifold (model 3) ∞ M]
  [T2Space M] [SigmaCompactSpace M]

/-- Intrinsic smooth convergence gives convergence in norm of the actual connection form
at a chart point. -/
theorem standard_connection_form_tendsto
    (R : SmoothRiemannianMetric (model 3) M) (G : ℕ → ℝ → SmoothRiemannianMetric (model 3) M)
    (g : ℝ → SmoothRiemannianMetric (model 3) M) {D : RealTimeInterval}
    (hg : MetricFamilySmoothOn D g) {J : Set ℝ} (hJreg : J ⊆ D.regular) (hJ : IsCompact J)
    (hconv : ∀ K : Set M, IsCompact K → ∀ r : ℕ, ∀ ε : ℝ, 0 < ε →
      ∃ N : ℕ, ∀ n ≥ N, ∀ t ∈ J, metricDerivNormSupOn K r (G n t) (g t) R < ε)
    (α : M) {y : E} (hy : y ∈ (extChartAt (model 3) α).target) {t : ℝ} (ht : t ∈ J) :
    Tendsto (fun n => localConnectionForm (G n t) α y) atTop
      (𝓝 (localConnectionForm (g t) α y)) := by
  have hKy : ({y} : Set E) ⊆ (extChartAt (model 3) α).target := singleton_subset_iff.mpr hy
  have hΓ (i j k : Idx) : Tendsto (fun n => chartChristoffel (G n t) α i j k y) atTop
      (𝓝 (chartChristoffel (g t) α i j k y)) := by
    rw [Metric.tendsto_atTop]
    intro ε hε
    obtain ⟨N,hN⟩ := common_connection_jets_converge R G g hg hJreg hJ hconv α
      (isCompact_singleton (x := y)) hKy i j k 0 (ε/2) (half_pos hε)
    refine ⟨N,fun n hn => ?_⟩
    have hh := hN n hn t ht y rfl
    rw [Real.dist_eq]
    have hle : |chartChristoffel (G n t) α i j k y-chartChristoffel (g t) α i j k y| ≤ ε/2 := by
      simpa only [iteratedFDeriv_zero_eq_comp,Function.comp_apply,← map_sub,
        LinearIsometryEquiv.norm_map,Real.norm_eq_abs] using hh
    linarith
  have hA : Tendsto (fun n => (fun i j k => chartChristoffel (G n t) α i j k y :
      Idx → Idx → Idx → ℝ)) atTop (𝓝 (fun i j k => chartChristoffel (g t) α i j k y)) :=
    tendsto_pi_nhds.mpr fun i => tendsto_pi_nhds.mpr fun j => tendsto_pi_nhds.mpr fun k =>
      hΓ i j k
  have hmap : ∀ A : Idx → Idx → Idx → ℝ, basisBilinearMap A = basisBilinear A := fun _ => rfl
  have hc := (basisBilinearMap.continuous.tendsto _).comp hA
  simp only [Function.comp_def, hmap] at hc
  rw [localConnectionForm_eq_basisBilinear (g t) α hy]
  refine hc.congr fun n => ?_
  exact (localConnectionForm_eq_basisBilinear (G n t) α hy).symm

end Standard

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

/-- The connection form of the extensions converges to that of the half-line limit, in the
fixed chart of the limit manifold. -/
theorem cgh_extended_connection_form_tendsto (hD : X.D = ancientTimeInterval) (α : P.M)
    {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) (t : ℝ) (ht : t < 0) :
    Tendsto (fun n => localConnectionForm
        (supMetric (gSeqExt Phi R bf hsrc htgt (co.φ n) t)) α y) atTop
      (𝓝 (localConnectionForm (supMetric (co.gInf t)) α y)) := by
  have hreg : Iio (0:ℝ) ⊆ X.D.regular := by rw [hD]; exact Subset.rfl
  have hcarrier : X.D.carrier = Iic (0:ℝ) := by rw [hD]; rfl
  have hwin : Icc t t ⊆ X.D.regular := fun s hs => hreg (lt_of_le_of_lt hs.2 ht)
  have hg := co.metricSmooth Phi hcarrier hreg
  obtain ⟨m,hm⟩ := exists_nat_ge (-t)
  have hconv : ∀ K' : Set P.M, IsCompact K' → ∀ r : ℕ, ∀ ε : ℝ, 0 < ε →
      ∃ N : ℕ, ∀ n ≥ N, ∀ s ∈ Icc t t,
        metricDerivNormSupOn K' r (gSeqExt Phi R bf hsrc htgt (co.φ n) s) (co.gInf s) R < ε := by
    intro K' hK' r ε hε
    obtain ⟨N,hN⟩ := (co.convergenceOn m).convergence K' hK' r ε hε
    exact ⟨N,fun n hn s hs => hN n hn s ⟨by linarith [hs.1],by linarith [hs.2]⟩⟩
  exact standard_connection_form_tendsto (supMetric R) _ _ (supMetric_smooth _ hg) hwin
    isCompact_Icc (supMetric_uniform_convergence R _ _ _ hconv) α hy (left_mem_Icc.mpr le_rfl)

/-- On a tail of the sequence the connection form of the actual source metrics at a point
of the common cylinder is that of the metric extensions in the chart of the limit manifold. -/
theorem cgh_connection_form_eventually_ext (α : P.M) (y₀ : Model 3)
    (b : OrthonormalBasis (Fin 3) ℝ (EuclideanSpace ℝ (Fin 3)))
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b)
    (z : ST) (hz : z ∈ parabolicCylinder a.outer) :
    ∀ᶠ n in atTop,
      localConnectionForm (supMetric (sourceMetric Phi hsrc htgt (co.φ (a.start+n))
          (shiftedRealCoordinates b τ₀ y₀ z).1)) (a.center n)
          (shiftedRealCoordinates b τ₀ y₀ z).2 =
        localConnectionForm (supMetric (gSeqExt Phi R bf hsrc htgt (co.φ (a.start+n))
          (shiftedRealCoordinates b τ₀ y₀ z).1)) α (shiftedRealCoordinates b τ₀ y₀ z).2 := by
  let c := shiftedRealCoordinates b τ₀ y₀ z
  obtain ⟨N,hN⟩ := bf.grow_cover {(extChartAt (model 3) α).symm c.2} isCompact_singleton
  refine eventually_atTop.mpr ⟨N,fun n hn => ?_⟩
  have hk : N ≤ co.φ (a.start+n) :=
    (hn.trans (Nat.le_add_left n a.start)).trans (co.strictMono.id_le _)
  have hgrow : (extChartAt (model 3) ((a.center n : SourceDomain Phi (co.φ (a.start+n))) : P.M)).symm
      c.2 ∈ bf.grow (co.φ (a.start+n)) := by
    rw [a.center_val n]
    exact hN _ hk (mem_singleton _)
  have he := cgh_geometric_coefficients_eq Phi R bf hsrc htgt (co.φ (a.start+n)) (a.center n)
    (a.chart n z hz) hgrow c.1
  dsimp only at he
  rw [a.center_val n] at he
  exact he.2.1

/-- Along every subsequence, the connection form of the actual source metrics in the chart
of the common point converges to the connection form of the half-line limit. -/
theorem cgh_connection_form_tendsto (hD : X.D = ancientTimeInterval) (α : P.M) (y₀ : Model 3)
    (b : OrthonormalBasis (Fin 3) ℝ (EuclideanSpace ℝ (Fin 3)))
    (a : CGHCommonCoefficients Phi R bf hsrc htgt co τ₀ α y₀ b) {σ : ℕ → ℕ} (hσ : StrictMono σ)
    (z : ST) (hz : z ∈ parabolicCylinder a.radius) :
    Tendsto (fun n => localConnectionForm (supMetric (sourceMetric Phi hsrc htgt
        (co.φ (a.start+σ n)) (shiftedRealCoordinates b τ₀ y₀ z).1)) (a.center (σ n))
        (shiftedRealCoordinates b τ₀ y₀ z).2) atTop
      (𝓝 (localConnectionForm (supMetric (co.gInf (shiftedRealCoordinates b τ₀ y₀ z).1)) α
        (shiftedRealCoordinates b τ₀ y₀ z).2)) := by
  let c := shiftedRealCoordinates b τ₀ y₀ z
  have hzo : z ∈ parabolicCylinder a.outer :=
    parabolicCylinder_mono a.radius_pos.le a.radius_lt_outer.le hz
  have ht : c.1 < 0 := by
    have h1 := a.time z hz
    rw [hD, ancientTimeInterval_regular] at h1
    exact h1
  have hyα : c.2 ∈ (extChartAt (model 3) α).target :=
    (cgh_common_chart_point Phi R bf hsrc htgt co α y₀ b a 0 z hzo).1
  have hτ : Tendsto (fun n => a.start+σ n) atTop atTop :=
    tendsto_atTop_mono (fun n => (hσ.id_le n).trans (Nat.le_add_left _ _)) tendsto_id
  have hevσ := hσ.tendsto_atTop.eventually
    (cgh_connection_form_eventually_ext Phi R bf hsrc htgt co α y₀ b a z hzo)
  have hlim := (cgh_extended_connection_form_tendsto Phi R bf hsrc htgt co hD α hyα c.1 ht).comp hτ
  refine hlim.congr' ?_
  filter_upwards [hevσ] with n hn
  exact hn.symm

end BryantVerification.CGHCoordinates
