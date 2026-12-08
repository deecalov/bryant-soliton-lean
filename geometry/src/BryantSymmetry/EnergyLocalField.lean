import BryantSymmetry.ChartScalarPrincipalSystem
import BryantSymmetry.WeightedVectorGreen
import Mathlib.Analysis.Calculus.BumpFunction.FiniteDimension

/-! Local smooth fields of a variational solution and their pointwise drift equation.

The smooth chart representative of Part 13 is cut off inside its chart domain and lifted to a
globally smooth, compactly supported vector field `S` whose chart components are the
representative near a given point (`exists_local_smooth_field`). For chart tests supported in
that neighbourhood the energy pairing of `S` is the energy pairing of the source field `U`
(`local_field_energy_pair`: the weak system with classical derivatives). By the weighted
vector Green identity the drift fields of `S` and `U` have the same weighted pairing with all
such tests, hence coincide on the neighbourhood (`local_field_drift`). -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology BigOperators Matrix ENNReal RealInnerProductSpace
  InnerProductSpace

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Integral.Measure DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.Integral.DivergenceTheorem
open DifferentialGeometry.Analysis.Laplacian.ChartMeasureEquiv
open DifferentialGeometry.Analysis.Sobolev.Euclidean DeGiorgi
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
open BryantVerification.EllipticSystem
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
set_option maxHeartbeats 1000000

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
local notation "Base" => Model 3
local notation "Dim" => Module.finrank ℝ Base
local notation "Euc" => EuclideanSpace ℝ (Fin Dim)
local notation "dvol" g => riemannianVolumeMeasure (I := model 3) (M := M) g
private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩
private local instance : NeZero Dim := ⟨by simp [Model]⟩

/-- The integral of a continuous function with compact support in a chart domain, in the
Euclidean coordinates of the chart. -/
theorem integral_chart_pullback (g : SmoothRiemannianMetric (model 3) M) (α : M) {F : M → ℝ}
    (hF : Continuous F) (hFc : HasCompactSupport F)
    (hFs : tsupport F ⊆ (chartAt Base α).source) :
    ∫ x, F x ∂(dvol g) =
      ∫ z in toEuclidean (E := Base) '' (extChartAt (model 3) α).target,
        chartDensity g α (energyChartPoint α z) * F (energyChartPoint α z) := by
  have he := integral_riemannianVolumeMeasure_eq_euclidean_chartTarget_of_hasCompactSupport
    g α hF hFc hFs
  rw [map_toEuclidean_modelHaar_eq_volume] at he
  exact he

omit [T2Space M] [SigmaCompactSpace M] in
/-- The metric at a chart point in the chart components of two fields. -/
theorem inner_energyChartPoint (g : SmoothRiemannianMetric (model 3) M) (α : M) {z : Euc}
    (hz : z ∈ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    (A B : SmoothVectorField M) :
    g.inner (energyChartPoint α z) (A (energyChartPoint α z)) (B (energyChartPoint α z)) =
      ∑ k : Fin 3, ∑ l : Fin 3, localMetricMatrix g α ((toEuclidean (E := Base)).symm z) k l *
        energyChartComponent α A k z * energyChartComponent α B l z := by
  have hy : (toEuclidean (E := Base)).symm z ∈ (extChartAt (model 3) α).target := by
    obtain ⟨y, hy, rfl⟩ := hz
    simpa using hy
  exact energy_localMetricMatrix_bilinear g α hy _ _

omit [SigmaCompactSpace M] in
/-- **A globally smooth field with prescribed chart components near a point.** -/
theorem exists_local_smooth_field (α : M) {Ω : Set Euc} (hΩ : IsOpen Ω)
    (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    (v : Fin 3 → Euc → ℝ) (hv : ∀ k, ContDiffOn ℝ ∞ (v k) Ω) {z₀ : Euc} (hz₀ : z₀ ∈ Ω) :
    ∃ (S : SmoothVectorField M) (r : ℝ), 0 < r ∧ Metric.ball z₀ r ⊆ Ω ∧
      HasCompactSupport (S : ∀ x, TangentSpace (model 3) x) ∧
      ∀ z ∈ Metric.ball z₀ r, ∀ k, energyChartComponent α S k z = v k z := by
  obtain ⟨R, hR, hball⟩ := Metric.isOpen_iff.mp hΩ z₀ hz₀
  have hKΩ : Metric.closedBall z₀ (R / 2) ⊆ Ω :=
    (Metric.closedBall_subset_ball (by linarith)).trans hball
  obtain ⟨χ, hχ, hχc, hχ1, hχΩ, -⟩ := DifferentialGeometry.Analysis.exists_bump_compact
    (isCompact_closedBall z₀ (R / 2)) hΩ hKΩ
  have hψ : ContDiff ℝ ∞ (fun z => χ z • (fun k => v k z : Base)) :=
    DifferentialGeometry.Analysis.contDiff_cutoff_smul hΩ hχ hχΩ (contDiffOn_pi.mpr hv)
  have hψc : HasCompactSupport (fun z => χ z • (fun k => v k z : Base)) := hχc.smul_right
  have hψs : tsupport (fun z => χ z • (fun k => v k z : Base)) ⊆
      toEuclidean (E := Base) '' (extChartAt (model 3) α).target :=
    ((tsupport_smul_subset_left χ _).trans hχΩ).trans (subset_closure.trans hs)
  refine ⟨energyChartTest α hψ hψc hψs, R / 2, by positivity,
    Metric.ball_subset_closedBall.trans hKΩ,
    (energyChartTestSupport_compact α hψc hψs).of_isClosed_subset (isClosed_tsupport _)
      (energyChartTest_tsupport α hψ hψc hψs), fun z hz k => ?_⟩
  have hzΩ : z ∈ Ω := hKΩ (Metric.ball_subset_closedBall hz)
  rw [energyChartTest_coordinates α hψ hψc hψs (hs (subset_closure hzΩ)) k]
  have h1 : χ z = 1 := hχ1.self_of_nhdsSet (Metric.ball_subset_closedBall hz)
  show (χ z • (fun k => v k z : Base)) k = v k z
  rw [h1, one_smul]

/-- **The energy pairing of the local field against chart tests.** If the chart components of
a smooth field agree on an open set with functions satisfying the covariant weak system with
classical derivatives, its energy pairing against chart tests supported there is the energy
pairing of the source field. -/
theorem local_field_energy_pair (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (U S : SmoothVectorField M) (α : M) {Ω : Set Euc}
    (hΩ : IsOpen Ω) (hc : IsCompact (closure Ω))
    (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    (v : Fin 3 → Euc → ℝ)
    (hpde : ∀ ψ : Euc → Base, ContDiff ℝ ∞ ψ → HasCompactSupport ψ → tsupport ψ ⊆ Ω →
      (∫ z in Ω, chartWeakEnergyDensity g f α ψ v
        (fun k m z => fderiv ℝ (v k) z (EuclideanSpace.single m 1)) z) =
      ∫ z in Ω, chartWeakEnergyDensity g f α ψ (energyChartComponent α U)
        (fun k m z => fderiv ℝ (energyChartComponent α U k) z (EuclideanSpace.single m 1)) z)
    {N : Set Euc} (hN : IsOpen N) (hNΩ : N ⊆ Ω)
    (hS : ∀ z ∈ N, ∀ k, energyChartComponent α S k z = v k z)
    {ψ : Euc → Base} (hψ : ContDiff ℝ ∞ ψ) (hψc : HasCompactSupport ψ) (hψN : tsupport ψ ⊆ N) :
    vectorEnergyPair g f S (energyChartTest α hψ hψc
        ((hψN.trans hNΩ).trans (subset_closure.trans hs))) =
      vectorEnergyPair g f U (energyChartTest α hψ hψc
        ((hψN.trans hNΩ).trans (subset_closure.trans hs))) := by
  have hO : IsOpen (toEuclidean (E := Base) '' (extChartAt (model 3) α).target) :=
    (toEuclidean (E := Base)).isOpenMap _ (isOpen_extChartAt_target (I := model 3) α)
  have hψΩ : tsupport ψ ⊆ Ω := hψN.trans hNΩ
  have hL (W : SmoothVectorField M) (k : Fin 3) :
      MemLp (energyChartComponent α W k) 2 (volume.restrict Ω) :=
    chart_smooth_memLp α hΩ hc hs (energyChartComponent_smooth α W k)
  have hLd (W : SmoothVectorField M) (k : Fin 3) (m : Fin Dim) :
      MemLp (fun z => fderiv ℝ (energyChartComponent α W k) z (EuclideanSpace.single m 1)) 2
        (volume.restrict Ω) :=
    chart_smooth_memLp α hΩ hc hs (((energyChartComponent_smooth α W k).fderiv_of_isOpen hO
      (by rw [ENat.coe_top_add_one])).clm_apply contDiffOn_const)
  rw [vectorEnergyPair_chart g f α hΩ hc hs S hψ hψc hψΩ,
    vectorEnergyPair_chart g f α hΩ hc hs U hψ hψc hψΩ,
    chartEnergyPairing_eq_covariant_integral g f α hΩ hc hs hψ _ _ (hL S) (hLd S),
    chartEnergyPairing_eq_covariant_integral g f α hΩ hc hs hψ _ _ (hL U) (hLd U),
    ← hpde ψ hψ hψc hψΩ]
  refine setIntegral_congr_fun hΩ.measurableSet fun z _ => ?_
  by_cases hz : z ∈ tsupport ψ
  · have hzN : z ∈ N := hψN hz
    have hval : ∀ k, energyChartComponent α S k z = v k z := hS z hzN
    have hder : ∀ k m, fderiv ℝ (energyChartComponent α S k) z (EuclideanSpace.single m 1) =
        fderiv ℝ (v k) z (EuclideanSpace.single m 1) := by
      intro k m
      have he : energyChartComponent α S k =ᶠ[𝓝 z] v k := by
        filter_upwards [hN.mem_nhds hzN] with y hy
        exact hS y hy k
      rw [he.fderiv_eq]
    have hcov : chartWeakCovariant g α (energyChartComponent α S)
        (fun k m z => fderiv ℝ (energyChartComponent α S k) z (EuclideanSpace.single m 1)) z =
        chartWeakCovariant g α v
          (fun k m z => fderiv ℝ (v k) z (EuclideanSpace.single m 1)) z := by
      funext i
      funext k
      simp only [chartWeakCovariant, hval, hder]
    unfold chartWeakEnergyDensity
    rw [hcov]
  · rw [chartWeakEnergyDensity_eq_integrand, chartWeakEnergyDensity_eq_integrand,
      chartEnergyIntegrand_zero_off_test g f α ψ _ _ hz,
      chartEnergyIntegrand_zero_off_test g f α ψ _ _ hz]

/-- **The pointwise drift equation of the local field.** If the energy pairings of a smooth
field and of the source field agree against all chart tests supported in an open coordinate
set, their drift fields coincide there. -/
theorem local_field_drift (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (U S : SmoothVectorField M) (α : M) {N : Set Euc}
    (hN : IsOpen N) (hNO : N ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    (hpair : ∀ (ψ : Euc → Base) (hψ : ContDiff ℝ ∞ ψ) (hψc : HasCompactSupport ψ)
      (hψN : tsupport ψ ⊆ N),
      vectorEnergyPair g f S (energyChartTest α hψ hψc (hψN.trans hNO)) =
        vectorEnergyPair g f U (energyChartTest α hψ hψc (hψN.trans hNO)))
    {z : Euc} (hz : z ∈ N) :
    vectorDrift g f S (energyChartPoint α z) = vectorDrift g f U (energyChartPoint α z) := by
  classical
  have hO : IsOpen (toEuclidean (E := Base) '' (extChartAt (model 3) α).target) :=
    (toEuclidean (E := Base)).isOpenMap _ (isOpen_extChartAt_target (I := model 3) α)
  by_contra hne
  have hX : (vectorDriftField g f S - vectorDriftField g f U) (energyChartPoint α z) ≠ 0 := by
    intro h0
    apply hne
    have h1 : vectorDriftField g f S (energyChartPoint α z) -
        vectorDriftField g f U (energyChartPoint α z) = 0 := h0
    rw [vectorDriftField_apply, vectorDriftField_apply] at h1
    exact sub_eq_zero.mp h1
  obtain ⟨η, hηs, hηc, hη, hη01, hηz⟩ := exists_contDiff_tsupport_subset (hN.mem_nhds hz)
  have hψ : ContDiff ℝ ∞ (fun y => η y • (fun k => energyChartComponent α
      (vectorDriftField g f S - vectorDriftField g f U) k y : Base)) :=
    DifferentialGeometry.Analysis.contDiff_cutoff_smul hO hη (hηs.trans hNO)
      (contDiffOn_pi.mpr fun k => energyChartComponent_smooth α _ k)
  have hψc : HasCompactSupport (fun y => η y • (fun k => energyChartComponent α
      (vectorDriftField g f S - vectorDriftField g f U) k y : Base)) := hηc.smul_right
  have hψN : tsupport (fun y => η y • (fun k => energyChartComponent α
      (vectorDriftField g f S - vectorDriftField g f U) k y : Base)) ⊆ N :=
    (tsupport_smul_subset_left η _).trans hηs
  have hΦc : HasCompactSupport
      (energyChartTest α hψ hψc (hψN.trans hNO) : ∀ x, TangentSpace (model 3) x) :=
    (energyChartTestSupport_compact α hψc (hψN.trans hNO)).of_isClosed_subset
      (isClosed_tsupport _) (energyChartTest_tsupport α hψ hψc (hψN.trans hNO))
  -- the weighted pairing of the difference of the drift fields with the test vanishes
  have hint : ∫ x, g.inner x ((vectorDriftField g f S - vectorDriftField g f U) x)
      (energyChartTest α hψ hψc (hψN.trans hNO) x) * Real.exp (-f x) ∂(dvol g) = 0 := by
    have e1 := vectorEnergyPair_eq_neg_drift g f S _ hΦc
    have e2 := vectorEnergyPair_eq_neg_drift g f U _ hΦc
    have e3 := hpair _ hψ hψc hψN
    have i1 := integrable_drift_pairing g f S _ hΦc
    have i2 := integrable_drift_pairing g f U _ hΦc
    have hsub : ∫ x, g.inner x ((vectorDriftField g f S - vectorDriftField g f U) x)
        (energyChartTest α hψ hψc (hψN.trans hNO) x) * Real.exp (-f x) ∂(dvol g) =
        (∫ x, g.inner x (vectorDrift g f S x) (energyChartTest α hψ hψc (hψN.trans hNO) x) *
          Real.exp (-f x) ∂(dvol g)) -
        ∫ x, g.inner x (vectorDrift g f U x) (energyChartTest α hψ hψc (hψN.trans hNO) x) *
          Real.exp (-f x) ∂(dvol g) := by
      rw [← integral_sub i1 i2]
      refine integral_congr_ae (Eventually.of_forall fun x => ?_)
      show g.inner x (vectorDriftField g f S x - vectorDriftField g f U x)
        (energyChartTest α hψ hψc (hψN.trans hNO) x) * Real.exp (-f x) = _
      rw [vectorDriftField_apply, vectorDriftField_apply, map_sub, sub_apply, sub_mul]
    rw [hsub]
    linarith
  -- in the chart the integrand is the bump function times the squared norm
  have hcoord : ∀ y ∈ toEuclidean (E := Base) '' (extChartAt (model 3) α).target,
      g.inner (energyChartPoint α y)
        ((vectorDriftField g f S - vectorDriftField g f U) (energyChartPoint α y))
        (energyChartTest α hψ hψc (hψN.trans hNO) (energyChartPoint α y)) =
      η y * g.inner (energyChartPoint α y)
        ((vectorDriftField g f S - vectorDriftField g f U) (energyChartPoint α y))
        ((vectorDriftField g f S - vectorDriftField g f U) (energyChartPoint α y)) := by
    intro y hy
    rw [inner_energyChartPoint g α hy, inner_energyChartPoint g α hy, Finset.mul_sum]
    refine Finset.sum_congr rfl fun k _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun l _ => ?_
    rw [energyChartTest_coordinates α hψ hψc (hψN.trans hNO) hy l]
    show _ * _ * (η y * energyChartComponent α
      (vectorDriftField g f S - vectorDriftField g f U) l y) = _
    ring
  have hnonneg : ∀ x, 0 ≤ g.inner x ((vectorDriftField g f S - vectorDriftField g f U) x)
      (energyChartTest α hψ hψc (hψN.trans hNO) x) * Real.exp (-f x) := by
    intro x
    refine mul_nonneg ?_ (Real.exp_pos _).le
    by_cases hx : x ∈ (extChartAt (model 3) α).source
    · obtain ⟨y, hy, rfl⟩ : ∃ y ∈ toEuclidean (E := Base) '' (extChartAt (model 3) α).target,
          energyChartPoint α y = x :=
        ⟨toEuclidean ((extChartAt (model 3) α) x),
          ⟨_, (extChartAt (model 3) α).map_source hx, rfl⟩, by
            simp only [energyChartPoint, ContinuousLinearEquiv.symm_apply_apply]
            exact (extChartAt (model 3) α).left_inv hx⟩
      rw [hcoord y hy]
      exact mul_nonneg (hη01 ⟨y, rfl⟩).1 (metric_inner_self_nonneg g _ _)
    · have h0 : energyChartTest α hψ hψc (hψN.trans hNO) x = 0 := by
        by_contra hne0
        exact hx (energyChartTestSupport_source α (hψN.trans hNO)
          (energyChartTest_tsupport α hψ hψc (hψN.trans hNO) (subset_tsupport _ hne0)))
      rw [h0, map_zero]
  have hcont : Continuous (fun x => g.inner x
      ((vectorDriftField g f S - vectorDriftField g f U) x)
      (energyChartTest α hψ hψc (hψN.trans hNO) x) * Real.exp (-f x)) :=
    (Metric.contMDiff_metric_inner g _ _).continuous.mul
      (Real.continuous_exp.comp f.contMDiff.continuous.neg)
  have hcs : HasCompactSupport (fun x => g.inner x
      ((vectorDriftField g f S - vectorDriftField g f U) x)
      (energyChartTest α hψ hψc (hψN.trans hNO) x) * Real.exp (-f x)) := by
    refine hΦc.mono fun x hx => ?_
    rw [Function.mem_support] at hx ⊢
    intro h0
    apply hx
    rw [h0, map_zero, zero_mul]
  have hpos : (fun x => g.inner x ((vectorDriftField g f S - vectorDriftField g f U) x)
      (energyChartTest α hψ hψc (hψN.trans hNO) x) * Real.exp (-f x))
      (energyChartPoint α z) ≠ 0 := by
    show g.inner (energyChartPoint α z) _ _ * Real.exp (-f (energyChartPoint α z)) ≠ 0
    rw [hcoord z (hNO hz), hηz, one_mul]
    exact (mul_pos (g.pos _ _ hX) (Real.exp_pos _)).ne'
  have : (dvol g).IsOpenPosMeasure := riemannianVolumeMeasure_isOpenPosMeasure g
  have hlt := (integral_pos_iff_support_of_nonneg hnonneg
    (Continuous.integrable_of_hasCompactSupport_riemannianVolumeMeasure g hcont hcs)).mpr
    (hcont.isOpen_support.measure_pos _ ⟨_, hpos⟩)
  linarith

end BryantVerification.VectorTransport
