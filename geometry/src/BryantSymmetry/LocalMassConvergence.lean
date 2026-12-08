import BryantSymmetry.EnergyLocalField

/-! Local convergence in weighted mass of smooth energy approximants to the local smooth field.

Let `W_n` be compactly supported smooth fields converging in energy to an energy element `V`,
and let `S` be a smooth field whose chart components on an open coordinate set `N` are
representatives of the chart components of `V`. Then for every continuous `η ≥ 0` with compact
support in the image of `N`,

    ∫ η |W_n - S|² exp(-f) → 0.

The integral is written in the chart; the integrand is bounded by a constant times the squares
of the differences of the chart components, whose integrals are the squared `L²` norms of the
chart realization of `W_n - V`, a continuous function of the energy element. -/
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
open DifferentialGeometry.Analysis.Sobolev.Euclidean DeGiorgi
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
set_option maxHeartbeats 1000000

/-- An elementary bound of a product by the sum of the squares. -/
theorem mul_mul_le_half_sq {a c d C : ℝ} (ha : |a| ≤ C) :
    a * c * d ≤ C * ((c ^ 2 + d ^ 2) / 2) := by
  have h1 : a * c * d ≤ |a| * (|c| * |d|) := by
    rw [← abs_mul, ← abs_mul, mul_assoc]
    exact le_abs_self _
  have h2 : |c| * |d| ≤ (c ^ 2 + d ^ 2) / 2 := by
    nlinarith [sq_nonneg (|c| - |d|), sq_abs c, sq_abs d]
  have h3 : 0 ≤ |c| * |d| := mul_nonneg (abs_nonneg c) (abs_nonneg d)
  calc a * c * d ≤ |a| * (|c| * |d|) := h1
    _ ≤ C * (|c| * |d|) := mul_le_mul_of_nonneg_right ha h3
    _ ≤ C * ((c ^ 2 + d ^ 2) / 2) :=
      mul_le_mul_of_nonneg_left h2 ((abs_nonneg a).trans ha)

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
local notation "Base" => Model 3
local notation "Dim" => Module.finrank ℝ Base
local notation "Euc" => EuclideanSpace ℝ (Fin Dim)
local notation "dvol" g => riemannianVolumeMeasure (I := model 3) (M := M) g
private local instance : MeasurableSpace M := borel M
private local instance : BorelSpace M := ⟨rfl⟩
private local instance : NeZero Dim := ⟨by simp [Model]⟩

omit [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M] in
/-- The chart coordinates of a chart point. -/
theorem energyChart_coords_point (α : M) {z : Euc}
    (hz : z ∈ toEuclidean (E := Base) '' (extChartAt (model 3) α).target) :
    toEuclidean ((extChartAt (model 3) α) (energyChartPoint α z)) = z := by
  have hy : (toEuclidean (E := Base)).symm z ∈ (extChartAt (model 3) α).target := by
    obtain ⟨y, hy, rfl⟩ := hz
    simpa using hy
  change toEuclidean ((extChartAt (model 3) α)
    ((extChartAt (model 3) α).symm ((toEuclidean (E := Base)).symm z))) = z
  rw [(extChartAt (model 3) α).right_inv hy, ContinuousLinearEquiv.apply_symm_apply]

omit [T2Space M] [SigmaCompactSpace M] in
theorem energyChartComponent_sub (α : M) (A B : SmoothVectorField M) (k : Fin 3) (z : Euc) :
    energyChartComponent α (A - B) k z =
      energyChartComponent α A k z - energyChartComponent α B k z := by
  simp only [energyChartComponent, localVectorCoordinates, Function.comp_apply, chartESectionRepr,
    ContMDiffSection.coe_sub, Pi.sub_apply, map_sub]

/-- **Local convergence in weighted mass.** -/
theorem local_mass_convergence {g : SmoothRiemannianMetric (model 3) M}
    {f : C^∞⟮model 3, M; ℝ⟯} {κ : ℝ} (h : SteadyNoncollapsed3 g f κ)
    (V : VectorEnergySpace g f) (Wseq : ℕ → VectorEnergyTest g f)
    (hW : Tendsto (fun n => (Wseq n).toEnergy) atTop (𝓝 V))
    (α : M) {Ω : Set Euc} (hΩ : IsOpen Ω) (hc : IsCompact (closure Ω))
    (hs : closure Ω ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target)
    (v : Fin 3 → Euc → ℝ)
    (hev : ∀ k, energyChartRepresentative h α hΩ hc hs V k =ᵐ[volume.restrict Ω] v k)
    (S : SmoothVectorField M) {N : Set Euc} (hNΩ : N ⊆ Ω)
    (hS : ∀ z ∈ N, ∀ k, energyChartComponent α S k z = v k z)
    (η : M → ℝ) (hη : Continuous η) (hηc : HasCompactSupport η) (hη0 : ∀ x, 0 ≤ η x)
    (hηs : tsupport η ⊆ energyChartPoint α '' N) :
    Tendsto (fun n => ∫ x, η x * g.inner x (((Wseq n).field - S) x) (((Wseq n).field - S) x) *
      Real.exp (-f x) ∂(dvol g)) atTop (𝓝 0) := by
  classical
  have hO : IsOpen (toEuclidean (E := Base) '' (extChartAt (model 3) α).target) :=
    (toEuclidean (E := Base)).isOpenMap _ (isOpen_extChartAt_target (I := model 3) α)
  have hNO : N ⊆ toEuclidean (E := Base) '' (extChartAt (model 3) α).target :=
    hNΩ.trans (subset_closure.trans hs)
  have hsrc : tsupport η ⊆ (extChartAt (model 3) α).source := fun x hx => by
    obtain ⟨z, hz, rfl⟩ := hηs hx
    exact energyChartPoint_mem_source α (hNO hz)
  -- the coordinate image of the support of the weight
  have hK : IsCompact ((fun x => toEuclidean ((extChartAt (model 3) α) x)) '' tsupport η) :=
    hηc.image_of_continuousOn (((toEuclidean (E := Base)).continuous.comp_continuousOn
      (continuousOn_extChartAt (I := model 3) α)).mono hsrc)
  have hKN : (fun x => toEuclidean ((extChartAt (model 3) α) x)) '' tsupport η ⊆ N := by
    rintro _ ⟨x, hx, rfl⟩
    obtain ⟨z, hz, rfl⟩ := hηs hx
    show toEuclidean ((extChartAt (model 3) α) (energyChartPoint α z)) ∈ N
    rw [energyChart_coords_point α (hNO hz)]
    exact hz
  have hoff : ∀ z ∈ toEuclidean (E := Base) '' (extChartAt (model 3) α).target,
      z ∉ (fun x => toEuclidean ((extChartAt (model 3) α) x)) '' tsupport η →
      η (energyChartPoint α z) = 0 := fun z hz hzK =>
    image_eq_zero_of_notMem_tsupport fun ht =>
      hzK ⟨energyChartPoint α z, ht, energyChart_coords_point α hz⟩
  have hcp : ContinuousOn (energyChartPoint α)
      (toEuclidean (E := Base) '' (extChartAt (model 3) α).target) := by
    apply (continuousOn_extChartAt_symm (I := model 3) α).comp
      (toEuclidean (E := Base)).symm.continuous.continuousOn
    intro z hz
    obtain ⟨y, hy, rfl⟩ := hz
    simpa using hy
  -- a bound of the coefficients on the compact coordinate image
  have hG : ContinuousOn (fun z => fun k l : Fin 3 => chartEnergyWeight g f α z *
      η (energyChartPoint α z) * localMetricMatrix g α ((toEuclidean (E := Base)).symm z) k l)
      (toEuclidean (E := Base) '' (extChartAt (model 3) α).target) := by
    refine continuousOn_pi.mpr fun k => continuousOn_pi.mpr fun l => ?_
    refine (((chartEnergyWeight_smooth g f α).continuousOn).mul
      (hη.comp_continuousOn hcp)).mul ?_
    intro z hz
    obtain ⟨y, hy, rfl⟩ := hz
    exact ((energy_localMetricMatrix_smoothAt g α k l (by simpa using hy)).comp _
      (toEuclidean (E := Base)).symm.contDiff.contDiffAt).continuousAt.continuousWithinAt
  obtain ⟨Cg, hCg⟩ := hK.exists_bound_of_continuousOn (hG.mono (hKN.trans hNO))
  have hCg' : ∀ z ∈ (fun x => toEuclidean ((extChartAt (model 3) α) x)) '' tsupport η,
      ∀ k l : Fin 3, |chartEnergyWeight g f α z * η (energyChartPoint α z) *
        localMetricMatrix g α ((toEuclidean (E := Base)).symm z) k l| ≤ Cg := by
    intro z hz k l
    have h1 := hCg z hz
    have h2 := norm_le_pi_norm (fun k l : Fin 3 => chartEnergyWeight g f α z *
      η (energyChartPoint α z) * localMetricMatrix g α ((toEuclidean (E := Base)).symm z) k l) k
    have h3 := norm_le_pi_norm (fun l : Fin 3 => chartEnergyWeight g f α z *
      η (energyChartPoint α z) * localMetricMatrix g α ((toEuclidean (E := Base)).symm z) k l) l
    rw [Real.norm_eq_abs] at h3
    exact (h3.trans h2).trans h1
  -- the chart realization of the differences tends to zero
  have hlim : ∀ k, Tendsto (fun n =>
      ‖energyChartRealization h α hΩ hc hs k none ((Wseq n).toEnergy - V)‖ ^ 2) atTop (𝓝 0) := by
    intro k
    have h0 : Tendsto (fun n => (Wseq n).toEnergy - V) atTop (𝓝 0) := by
      simpa using hW.sub_const V
    have h1 := ((energyChartRealization h α hΩ hc hs k none).continuous.tendsto 0).comp h0
    have h2 := ((continuous_norm.tendsto _).comp h1).pow 2
    simpa using h2
  have hrep : ∀ n k,
      (energyChartRealization h α hΩ hc hs k none ((Wseq n).toEnergy - V) : Euc → ℝ)
        =ᵐ[volume.restrict Ω]
      fun z => energyChartComponent α (Wseq n).field k z - v k z := by
    intro n k
    have e1 : energyChartRealization h α hΩ hc hs k none ((Wseq n).toEnergy - V) =
        energyChartJetLp α hΩ hc hs (Wseq n) k none -
          energyChartRealization h α hΩ hc hs k none V := by
      rw [map_sub, energyChartRealization_test]
    rw [e1]
    filter_upwards [Lp.coeFn_sub (energyChartJetLp α hΩ hc hs (Wseq n) k none)
      (energyChartRealization h α hΩ hc hs k none V),
      energyChartJetLp_coeFn α hΩ hc hs (Wseq n) k none, hev k] with z h1 h2 h3
    rw [h1, Pi.sub_apply, h2]
    exact congrArg (fun t => energyChartComponent α (Wseq n).field k z - t) h3
  have hnorm : ∀ n k,
      ‖energyChartRealization h α hΩ hc hs k none ((Wseq n).toEnergy - V)‖ ^ 2 =
        ∫ z in Ω, (energyChartComponent α (Wseq n).field k z - v k z) ^ 2 := by
    intro n k
    rw [← real_inner_self_eq_norm_sq, L2.inner_def]
    refine integral_congr_ae ?_
    filter_upwards [hrep n k] with z hz
    rw [hz, real_inner_self_eq_norm_sq, Real.norm_eq_abs, sq_abs]
  have hsq : ∀ n k, Integrable
      (fun z => (energyChartComponent α (Wseq n).field k z - v k z) ^ 2) (volume.restrict Ω) :=
    fun n k => ((Lp.memLp (energyChartRealization h α hΩ hc hs k none
      ((Wseq n).toEnergy - V))).ae_eq (hrep n k)).integrable_sq
  -- the estimate of the integral for one member of the sequence
  have hbound : ∀ n, ∫ x, η x * g.inner x (((Wseq n).field - S) x) (((Wseq n).field - S) x) *
      Real.exp (-f x) ∂(dvol g) ≤ 3 * max Cg 0 * ∑ k : Fin 3,
        ‖energyChartRealization h α hΩ hc hs k none ((Wseq n).toEnergy - V)‖ ^ 2 := by
    intro n
    have hFc : Continuous (fun x => η x * g.inner x (((Wseq n).field - S) x)
        (((Wseq n).field - S) x) * Real.exp (-f x)) :=
      (hη.mul (Metric.contMDiff_metric_inner g _ _).continuous).mul
        (Real.continuous_exp.comp f.contMDiff.continuous.neg)
    have hFs : tsupport (fun x => η x * g.inner x (((Wseq n).field - S) x)
        (((Wseq n).field - S) x) * Real.exp (-f x)) ⊆ tsupport η :=
      (tsupport_mul_subset_left).trans (tsupport_mul_subset_left)
    have hFcs : HasCompactSupport (fun x => η x * g.inner x (((Wseq n).field - S) x)
        (((Wseq n).field - S) x) * Real.exp (-f x)) :=
      hηc.of_isClosed_subset (isClosed_tsupport _) hFs
    rw [integral_chart_pullback g α hFc hFcs (by
      rw [← extChartAt_source (I := model 3)]
      exact hFs.trans hsrc)]
    have hGi : Integrable (fun z => 3 * max Cg 0 * ∑ k : Fin 3, Ω.indicator
        (fun z => (energyChartComponent α (Wseq n).field k z - v k z) ^ 2) z) volume :=
      (integrable_finsetSum _ fun k _ =>
        (integrable_indicator_iff hΩ.measurableSet).mpr (hsq n k)).const_mul _
    have hG0 : ∀ z, 0 ≤ 3 * max Cg 0 * ∑ k : Fin 3, Ω.indicator
        (fun z => (energyChartComponent α (Wseq n).field k z - v k z) ^ 2) z := fun z =>
      mul_nonneg (mul_nonneg (by norm_num) (le_max_right _ _))
        (Finset.sum_nonneg fun k _ => Set.indicator_nonneg (fun _ _ => sq_nonneg _) _)
    have hpt : ∀ z ∈ toEuclidean (E := Base) '' (extChartAt (model 3) α).target,
        chartDensity g α (energyChartPoint α z) * (η (energyChartPoint α z) *
          g.inner (energyChartPoint α z) (((Wseq n).field - S) (energyChartPoint α z))
            (((Wseq n).field - S) (energyChartPoint α z)) *
          Real.exp (-f (energyChartPoint α z))) ≤
        3 * max Cg 0 * ∑ k : Fin 3, Ω.indicator
          (fun z => (energyChartComponent α (Wseq n).field k z - v k z) ^ 2) z := by
      intro z hz
      by_cases hzK : z ∈ (fun x => toEuclidean ((extChartAt (model 3) α) x)) '' tsupport η
      · have hzN := hKN hzK
        have hcomp : ∀ k, energyChartComponent α ((Wseq n).field - S) k z =
            energyChartComponent α (Wseq n).field k z - v k z := fun k => by
          rw [energyChartComponent_sub, hS z hzN k]
        rw [inner_energyChartPoint g α hz]
        simp only [hcomp, Set.indicator_of_mem (hNΩ hzN)]
        calc chartDensity g α (energyChartPoint α z) * (η (energyChartPoint α z) *
              (∑ k : Fin 3, ∑ l : Fin 3,
                localMetricMatrix g α ((toEuclidean (E := Base)).symm z) k l *
                  (energyChartComponent α (Wseq n).field k z - v k z) *
                  (energyChartComponent α (Wseq n).field l z - v l z)) *
              Real.exp (-f (energyChartPoint α z)))
            = ∑ k : Fin 3, ∑ l : Fin 3, (chartEnergyWeight g f α z * η (energyChartPoint α z) *
                localMetricMatrix g α ((toEuclidean (E := Base)).symm z) k l) *
                (energyChartComponent α (Wseq n).field k z - v k z) *
                (energyChartComponent α (Wseq n).field l z - v l z) := by
              simp only [chartEnergyWeight, Finset.mul_sum, Finset.sum_mul]
              exact Finset.sum_congr rfl fun k _ => Finset.sum_congr rfl fun l _ => by ring
          _ ≤ ∑ k : Fin 3, ∑ l : Fin 3, max Cg 0 *
                (((energyChartComponent α (Wseq n).field k z - v k z) ^ 2 +
                  (energyChartComponent α (Wseq n).field l z - v l z) ^ 2) / 2) :=
              Finset.sum_le_sum fun k _ => Finset.sum_le_sum fun l _ =>
                mul_mul_le_half_sq ((hCg' z hzK k l).trans (le_max_left _ _))
          _ = 3 * max Cg 0 * ∑ k : Fin 3,
                (energyChartComponent α (Wseq n).field k z - v k z) ^ 2 := by
              simp only [Fin.sum_univ_three]
              ring
      · rw [hoff z hz hzK, zero_mul, zero_mul, mul_zero]
        exact hG0 z
    have hnn : ∀ z ∈ toEuclidean (E := Base) '' (extChartAt (model 3) α).target,
        0 ≤ chartDensity g α (energyChartPoint α z) * (η (energyChartPoint α z) *
          g.inner (energyChartPoint α z) (((Wseq n).field - S) (energyChartPoint α z))
            (((Wseq n).field - S) (energyChartPoint α z)) *
          Real.exp (-f (energyChartPoint α z))) := fun z _ =>
      mul_nonneg (Real.sqrt_nonneg _) (mul_nonneg (mul_nonneg (hη0 _)
        (metric_inner_self_nonneg g _ _)) (Real.exp_pos _).le)
    calc _ ≤ ∫ z in toEuclidean (E := Base) '' (extChartAt (model 3) α).target,
            3 * max Cg 0 * ∑ k : Fin 3, Ω.indicator
              (fun z => (energyChartComponent α (Wseq n).field k z - v k z) ^ 2) z :=
          integral_mono_of_nonneg
            ((ae_restrict_mem hO.measurableSet).mono fun z hz => hnn z hz) hGi.integrableOn
            ((ae_restrict_mem hO.measurableSet).mono fun z hz => hpt z hz)
      _ ≤ ∫ z, 3 * max Cg 0 * ∑ k : Fin 3, Ω.indicator
            (fun z => (energyChartComponent α (Wseq n).field k z - v k z) ^ 2) z :=
          setIntegral_le_integral hGi (Eventually.of_forall hG0)
      _ = _ := by
          rw [integral_const_mul, integral_finsetSum _ fun k _ =>
            (integrable_indicator_iff hΩ.measurableSet).mpr (hsq n k)]
          simp only [integral_indicator hΩ.measurableSet, hnorm n]
  have hnn : ∀ n, 0 ≤ ∫ x, η x * g.inner x (((Wseq n).field - S) x)
      (((Wseq n).field - S) x) * Real.exp (-f x) ∂(dvol g) := fun n =>
    integral_nonneg fun x => mul_nonneg (mul_nonneg (hη0 x) (metric_inner_self_nonneg g x _))
      (Real.exp_pos _).le
  refine squeeze_zero hnn hbound ?_
  have hsum := (tendsto_finsetSum (Finset.univ : Finset (Fin 3)) fun k _ => hlim k).const_mul
    (3 * max Cg 0)
  simpa using hsum

end BryantVerification.VectorTransport
