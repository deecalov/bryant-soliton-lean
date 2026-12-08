import BryantSymmetry.CGHWeakHeatLimit

/-! The weak heat identity of a smooth family with a pointwise source, and its continuity.

`geometric_weak_heat_member` needs the equation at all times and points, with a jointly
smooth source family. Here the equation is assumed only at the points of the open set that
carries the test function, with a source given by its chart coordinates at each point; no
regularity of the source is assumed (it follows from the equation).

* `geometric_weak_heat_member_local`: the weak identity with the source on the right.
* `weak_heat_tendsto`: with fixed data, the weak functional is continuous under pointwise
  bounded convergence of the field on a compact set containing the support.
* `geometric_weak_heat_trial_tendsto`: for smooth families whose chart coordinates converge
  pointwise and boundedly on the compact set, the source integrals converge to the weak
  functional of the limit. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter MeasureTheory
open scoped Manifold ContDiff Topology
universe u

namespace BryantVerification.ParabolicLp
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter BryantVerification.Killing BryantVerification.VectorTransport
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)

section Rough
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))

/-- The coordinate equation at one chart point, for a source given by its coordinates. -/
theorem vectorFamily_canonical_coordinate_PDE_rough (g : ℝ → SmoothRiemannianMetric (model 3) M)
    (U : ℝ → SmoothVectorField M) (α : M) (t : ℝ) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target) (r : Model 3)
    (hpde : HasDerivAt (fun s => U s ((extChartAt (model 3) α).symm y))
      (heatVector (g t) (U t) ((extChartAt (model 3) α).symm y) -
        trivFromE (model 3) α ((extChartAt (model 3) α).symm y) r) t) :
    HasDerivAt (fun s => localVectorCoordinates α (U s) y)
      (canonicalVectorOperator (localMetricMatrix (g t) α y)⁻¹ (localConnectionForm (g t) α)
        (localRicciEndomorphism (g t) α y) (localVectorCoordinates α (U t)) y - r) t := by
  let x := (extChartAt (model 3) α).symm y
  have hb := chartLeviCivitaGoodSet_mem_baseSet (chart_point_good α hy)
  have hd := (hasDerivAt_const t (trivToE (model 3) α x)).clm_apply hpde
  simp only [zero_apply, zero_add] at hd
  change HasDerivAt (fun s => localVectorCoordinates α (U s) y)
    (trivToE (model 3) α x (heatVector (g t) (U t) x - trivFromE (model 3) α x r)) t at hd
  rw [map_sub, trivToE_trivFromE (model 3) α hb] at hd
  change HasDerivAt (fun s => localVectorCoordinates α (U s) y)
    (localVectorCoordinates α (heatVector (g t) (U t)) y - r) t at hd
  rw [local_heatVector_coordinates (g t) α (U t) hy,
    localHeatOperator_eq_canonical (g t) α (U t) hy] at hd
  exact hd

/-- The complex Euclidean system at one point, for a source given by its coordinates. -/
theorem vectorFamily_Euclidean_complex_PDE_rough (g : ℝ → SmoothRiemannianMetric (model 3) M)
    (U : ℝ → SmoothVectorField M)
    (hU : ContMDiff (𝓘(ℝ).prod (model 3)) (model 3).tangent ∞
      (fun p : ℝ × M => (⟨p.2,U p.1 p.2⟩ : TangentBundle (model 3) M)))
    (α : M) (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3) (k : Fin 3) (z : ST3)
    (hy : (shiftedRealCoordinates b τ y₀ z).2 ∈ (extChartAt (model 3) α).target) (r : Model 3)
    (hpde : HasDerivAt
      (fun s => U s ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2))
      (heatVector (g (shiftedRealCoordinates b τ y₀ z).1) (U (shiftedRealCoordinates b τ y₀ z).1)
          ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2) -
        trivFromE (model 3) α ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)
          r) (shiftedRealCoordinates b τ y₀ z).1) :
    let m := fun z : ST3 => g (shiftedRealCoordinates b τ y₀ z).1
    let y := fun z : ST3 => (shiftedRealCoordinates b τ y₀ z).2
    rawHeatSystemOperator b (geometricPrincipal m α y) (geometricFirst m α y) (geometricZero m α y)
      (vectorFamilyEuclidean U α b τ y₀) k z = -((r k : ℝ) : ℂ) := by
  dsimp only
  let p := shiftedRealCoordinates b τ y₀ z
  let m := fun z : ST3 => g (shiftedRealCoordinates b τ y₀ z).1
  let y := fun z : ST3 => (shiftedRealCoordinates b τ y₀ z).2
  let W := fun p : ℝ × Model 3 => localVectorCoordinates α (U p.1) p.2
  let B := fun z j => canonicalConnectionFirst (geometricPrincipal m α y z)
    (localConnectionForm (m z) α (y z)) j
  let C := fun z => canonicalConnectionZero (geometricPrincipal m α y z)
    (localConnectionForm (m z) α) (localRicciEndomorphism (m z) α (y z)) (y z)
  have hu : ContDiffAt ℝ ∞ W p := vectorFamily_coordinates_contDiffAt U hU α p hy
  have hh := complexHeatSystem_coordinate_adapter b τ y₀ (geometricPrincipal m α y) B C W k z hu
  rw [realJointHeatSystem_eq_canonical _ _ _ W p hu] at hh
  have ht := joint_time_hasDerivAt W p (hu.differentiableAt (by simp))
  have hp := vectorFamily_canonical_coordinate_PDE_rough g U α p.1 hy r hpde
  rw [ht.unique hp] at hh
  have hc (v q : Model 3) : (v-q)-v = -q := by abel
  dsimp only [p,m,y,W,geometricPrincipal] at hh
  rw [hc,map_neg] at hh
  exact hh

end Rough

/-- With fixed data the weak functional is continuous under pointwise bounded convergence of
the field on a compact set containing the support of the data. -/
theorem weak_heat_tendsto {K : Set ST3} (hK : IsCompact K) {φ : ST3 → ℝ} (hφ : ContDiff ℝ 1 φ)
    (hφK : tsupport φ ⊆ K) (k : Fin 3)
    (u : ℕ → Fin 3 → ST3 → ℝ) (v : Fin 3 → ST3 → ℝ) (d2 : ST3 → Fin 3 → Fin 3 → ℝ)
    (d1 : ST3 → Fin 3 → Fin 3 → ℝ) (cφ : ST3 → Fin 3 → ℝ)
    (hu : ∀ z ∈ K, ∀ l, Tendsto (fun n => u n l z) atTop (𝓝 (v l z)))
    {Au M2 M1 M0 : ℝ} (hub : ∀ n, ∀ z ∈ K, ∀ l, |u n l z| ≤ Au)
    (hd2b : ∀ z ∈ K, ∀ i j, |d2 z i j| ≤ M2)
    (hd1b : ∀ z ∈ K, ∀ i l, |d1 z i l| ≤ M1)
    (hcb : ∀ z ∈ K, ∀ l, |cφ z l| ≤ M0)
    (h0 : ∀ z, z ∉ K → d2 z = 0 ∧ d1 z = 0 ∧ cφ z = 0)
    (hint : ∀ n, Integrable (fun z => weakHeatIntegrand (fun l => u n l z)
      (fderiv ℝ φ z (heatTimeDirection (V := E3))) (d2 z) (d1 z) (cφ z) k)) :
    Tendsto (fun n => ∫ z, weakHeatIntegrand (fun l => u n l z)
      (fderiv ℝ φ z (heatTimeDirection (V := E3))) (d2 z) (d1 z) (cφ z) k) atTop
      (𝓝 (∫ z, weakHeatIntegrand (fun l => v l z) (fderiv ℝ φ z (heatTimeDirection (V := E3)))
        (d2 z) (d1 z) (cφ z) k)) := by
  have hdt0 : ∀ z, z ∉ K → fderiv ℝ φ z (heatTimeDirection (V := E3)) = 0 := by
    intro z hz
    simp [fderiv_eq_zero_off_tsupport (fun h => hz (hφK h))]
  have hdtc : Continuous (fun z => fderiv ℝ φ z (heatTimeDirection (V := E3))) :=
    (hφ.continuous_fderiv one_ne_zero).clm_apply continuous_const
  obtain ⟨Mt, hMt⟩ := hK.exists_bound_of_continuousOn hdtc.continuousOn
  have hzero : ∀ (w : Fin 3 → ℝ) (dt : ℝ) (e2 : Fin 3 → Fin 3 → ℝ) (e1 : Fin 3 → Fin 3 → ℝ)
      (c : Fin 3 → ℝ), dt = 0 → e2 = 0 → e1 = 0 → c = 0 →
      weakHeatIntegrand w dt e2 e1 c k = 0 := by
    intro w dt e2 e1 c hdt he2 he1 hc0
    subst hdt he2 he1 hc0
    simp [weakHeatIntegrand]
  have hsum9 : ∀ M : ℝ, ∑ i : Fin 3, ∑ j : Fin 3, M = 9 * M := fun M => by
    simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul,
      Nat.cast_ofNat]
    ring
  have hsum3 : ∀ M : ℝ, ∑ l : Fin 3, M = 3 * M := fun M => by
    simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul,
      Nat.cast_ofNat]
  have hbound : ∀ n z, z ∈ K → |weakHeatIntegrand (fun l => u n l z)
      (fderiv ℝ φ z (heatTimeDirection (V := E3))) (d2 z) (d1 z) (cφ z) k| ≤
      Au * Mt + Au * (9 * M2) + 9 * (Au * M1) + 3 * (M0 * Au) := by
    intro n z hz
    have hA : 0 ≤ Au := le_trans (abs_nonneg _) (hub n z hz k)
    have hdt : |fderiv ℝ φ z (heatTimeDirection (V := E3))| ≤ Mt := by
      simpa [Real.norm_eq_abs] using hMt z hz
    have h2 : |∑ i, ∑ j, d2 z i j| ≤ 9 * M2 := by
      calc |∑ i, ∑ j, d2 z i j| ≤ ∑ i, |∑ j, d2 z i j| := Finset.abs_sum_le_sum_abs _ _
        _ ≤ ∑ i : Fin 3, ∑ j : Fin 3, |d2 z i j| :=
            Finset.sum_le_sum fun i _ => Finset.abs_sum_le_sum_abs _ _
        _ ≤ ∑ i : Fin 3, ∑ j : Fin 3, M2 :=
            Finset.sum_le_sum fun i _ => Finset.sum_le_sum fun j _ => hd2b z hz i j
        _ = 9 * M2 := hsum9 M2
    have h1 : |∑ i, ∑ l, u n l z * d1 z i l| ≤ 9 * (Au * M1) := by
      calc |∑ i, ∑ l, u n l z * d1 z i l| ≤ ∑ i, |∑ l, u n l z * d1 z i l| :=
            Finset.abs_sum_le_sum_abs _ _
        _ ≤ ∑ i : Fin 3, ∑ l : Fin 3, |u n l z * d1 z i l| :=
            Finset.sum_le_sum fun i _ => Finset.abs_sum_le_sum_abs _ _
        _ ≤ ∑ i : Fin 3, ∑ l : Fin 3, Au * M1 :=
            Finset.sum_le_sum fun i _ => Finset.sum_le_sum fun l _ => by
              rw [abs_mul]
              exact mul_le_mul (hub n z hz l) (hd1b z hz i l) (abs_nonneg _) hA
        _ = 9 * (Au * M1) := hsum9 _
    have h00 : |∑ l, cφ z l * u n l z| ≤ 3 * (M0 * Au) := by
      calc |∑ l, cφ z l * u n l z| ≤ ∑ l, |cφ z l * u n l z| :=
            Finset.abs_sum_le_sum_abs _ _
        _ ≤ ∑ l : Fin 3, M0 * Au := Finset.sum_le_sum fun l _ => by
              rw [abs_mul]
              exact mul_le_mul (hcb z hz l) (hub n z hz l) (abs_nonneg _)
                (le_trans (abs_nonneg _) (hcb z hz l))
        _ = 3 * (M0 * Au) := hsum3 _
    have ht1 : |u n k z * fderiv ℝ φ z (heatTimeDirection (V := E3))| ≤ Au * Mt := by
      rw [abs_mul]
      exact mul_le_mul (hub n z hz k) hdt (abs_nonneg _) hA
    have ht2 : |u n k z * ∑ i, ∑ j, d2 z i j| ≤ Au * (9 * M2) := by
      rw [abs_mul]
      exact mul_le_mul (hub n z hz k) h2 (abs_nonneg _) hA
    simp only [weakHeatIntegrand]
    have t1 := abs_add_le (u n k z * fderiv ℝ φ z (heatTimeDirection (V := E3)) +
      u n k z * (∑ i, ∑ j, d2 z i j) - ∑ i, ∑ l, u n l z * d1 z i l)
      (∑ l, cφ z l * u n l z)
    have t2 : |u n k z * fderiv ℝ φ z (heatTimeDirection (V := E3)) +
        u n k z * (∑ i, ∑ j, d2 z i j) - ∑ i, ∑ l, u n l z * d1 z i l| ≤
        |u n k z * fderiv ℝ φ z (heatTimeDirection (V := E3)) +
          u n k z * (∑ i, ∑ j, d2 z i j)| + |∑ i, ∑ l, u n l z * d1 z i l| := by
      simpa [sub_eq_add_neg, abs_neg] using abs_add_le
        (u n k z * fderiv ℝ φ z (heatTimeDirection (V := E3)) +
          u n k z * (∑ i, ∑ j, d2 z i j)) (-(∑ i, ∑ l, u n l z * d1 z i l))
    have t3 := abs_add_le (u n k z * fderiv ℝ φ z (heatTimeDirection (V := E3)))
      (u n k z * (∑ i, ∑ j, d2 z i j))
    linarith
  have hKm : MeasurableSet K := hK.isClosed.measurableSet
  have hbint : Integrable (K.indicator fun _ =>
      Au * Mt + Au * (9 * M2) + 9 * (Au * M1) + 3 * (M0 * Au)) :=
    (integrable_indicator_iff hKm).mpr (integrableOn_const hK.measure_lt_top.ne)
  exact tendsto_integral_filter_of_dominated_convergence
    (f := fun z => weakHeatIntegrand (fun l => v l z)
      (fderiv ℝ φ z (heatTimeDirection (V := E3))) (d2 z) (d1 z) (cφ z) k)
    (K.indicator fun _ => Au * Mt + Au * (9 * M2) + 9 * (Au * M1) + 3 * (M0 * Au))
    (Eventually.of_forall fun n => (hint n).aestronglyMeasurable)
    (Eventually.of_forall fun n => Eventually.of_forall fun z => by
      by_cases hz : z ∈ K
      · rw [indicator_of_mem hz, Real.norm_eq_abs]
        exact hbound n z hz
      · rw [indicator_of_notMem hz, norm_le_zero_iff]
        obtain ⟨e2, e1, ec⟩ := h0 z hz
        exact hzero _ _ _ _ _ (hdt0 z hz) e2 e1 ec)
    hbint (Eventually.of_forall fun z => by
      by_cases hz : z ∈ K
      · simp only [weakHeatIntegrand]
        exact (((hu z hz k).mul tendsto_const_nhds).add ((hu z hz k).mul
          tendsto_const_nhds)).sub
          (tendsto_finsetSum _ fun i _ => tendsto_finsetSum _ fun l _ =>
            (hu z hz l).mul tendsto_const_nhds) |>.add
          (tendsto_finsetSum _ fun l _ => tendsto_const_nhds.mul (hu z hz l))
      · obtain ⟨e2, e1, ec⟩ := h0 z hz
        rw [hzero _ _ _ _ _ (hdt0 z hz) e2 e1 ec]
        refine tendsto_const_nhds.congr fun n => ?_
        exact (hzero _ _ _ _ _ (hdt0 z hz) e2 e1 ec).symm)

end BryantVerification.ParabolicLp

namespace BryantVerification.CGHCoordinates
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.CheegerGromovCompactness
open BryantVerification.ParabolicLp BryantVerification.Killing
open BryantVerification.VectorTransport BryantVerification.UpstreamAdapter BryantVerification.Symmetry
set_option maxHeartbeats 1600000
set_option synthInstance.maxHeartbeats 200000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST" => WithLp 2 (ℝ × E3)

section Member
variable {N : Type*} [TopologicalSpace N] [ChartedSpace (Model 3) N] [IsManifold (model 3) ∞ N]
  [T2Space N]

/-- The data of the weak identity are continuous on the open set where the chart
coefficients are smooth. -/
theorem heatAdjoint_continuousOn (G : ℝ → SmoothRiemannianMetric (model 3) N) (α : N)
    {S : Set ℝ} (hgram : chartGramFamilyJointSmoothOn G α S)
    (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3) {Ω : Set ST} (hΩ : IsOpen Ω)
    (hchart : ∀ z ∈ Ω, (shiftedRealCoordinates b τ y₀ z).2 ∈ (extChartAt (model 3) α).target)
    (htime : ∀ z ∈ Ω, (shiftedRealCoordinates b τ y₀ z).1 ∈ S)
    {φ : ST → ℝ} (hφ : ContDiff ℝ 2 φ) (k : Fin 3) :
    (∀ i j, ContinuousOn (fun z => heatAdjointPrincipal G α b τ y₀ φ z i j) Ω) ∧
    (∀ i l, ContinuousOn (fun z => heatAdjointFirst G α b τ y₀ φ k z i l) Ω) ∧
    (∀ l, ContinuousOn (fun z => heatAdjointZero G α b τ y₀ φ k z l) Ω) := by
  have hcrd : ∀ z : ST, ContDiffAt ℝ ∞ (shiftedRealCoordinates b τ y₀) z := fun z =>
    (contDiff_const.add (realSpaceTimeCoordinates b).contDiff).contDiffAt
  have hco := fun z (hz : z ∈ Ω) => geometric_coefficients_smoothAt G α hgram
    (shiftedRealCoordinates b τ y₀) (hcrd z) (htime z hz) (hchart z hz)
  have ha : ∀ i j, ContDiffOn ℝ 2 (fun z => geometricPrincipal
      (fun q => G (shiftedRealCoordinates b τ y₀ q).1) α
      (fun q => (shiftedRealCoordinates b τ y₀ q).2) z i j) Ω := fun i j z hz =>
    (((hco z hz).1 i j).of_le (by decide)).contDiffWithinAt
  have hB : ∀ i l, ContDiffOn ℝ 1 (fun z => geometricFirst
      (fun q => G (shiftedRealCoordinates b τ y₀ q).1) α
      (fun q => (shiftedRealCoordinates b τ y₀ q).2) z i k l) Ω := fun i l z hz =>
    (((hco z hz).2.1 i k l).of_le (by decide)).contDiffWithinAt
  have hC : ∀ l, ContinuousOn (fun z => geometricZero
      (fun q => G (shiftedRealCoordinates b τ y₀ q).1) α
      (fun q => (shiftedRealCoordinates b τ y₀ q).2) z k l) Ω := fun l z hz =>
    ((hco z hz).2.2 k l).continuousAt.continuousWithinAt
  refine ⟨fun i j => ?_, fun i l => ?_, fun l => ?_⟩
  · have hFa := (ha i j).mul hφ.contDiffOn
    have hDFa : ContDiffOn ℝ 1 (fun w => fderiv ℝ (fun w' => geometricPrincipal
        (fun q => G (shiftedRealCoordinates b τ y₀ q).1) α
        (fun q => (shiftedRealCoordinates b τ y₀ q).2) w' i j * φ w') w
        (heatSpaceDirection (b i))) Ω :=
      (hFa.fderiv_of_isOpen hΩ (by norm_num)).clm_apply contDiffOn_const
    exact (hDFa.continuousOn_fderiv_of_isOpen hΩ le_rfl).clm_apply continuousOn_const
  · have hFb := (hB i l).mul (hφ.contDiffOn.of_le (by norm_num))
    exact (hFb.continuousOn_fderiv_of_isOpen hΩ le_rfl).clm_apply continuousOn_const
  · exact (hC l).mul hφ.continuous.continuousOn

/-- **The weak heat identity of a smooth family with a pointwise source.** The equation is
assumed only on the open set carrying the test function, and the source is given by its
chart coordinates at each point. -/
theorem geometric_weak_heat_member_local (G : ℝ → SmoothRiemannianMetric (model 3) N) (α : N)
    {S : Set ℝ} (hgram : chartGramFamilyJointSmoothOn G α S) (U : ℝ → SmoothVectorField N)
    (hU : ContMDiff (𝓘(ℝ).prod (model 3)) (model 3).tangent ∞
      (fun p : ℝ × N => (⟨p.2, U p.1 p.2⟩ : TangentBundle (model 3) N)))
    (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3) {Ω : Set ST} (hΩ : IsOpen Ω)
    (hchart : ∀ z ∈ Ω, (shiftedRealCoordinates b τ y₀ z).2 ∈ (extChartAt (model 3) α).target)
    (htime : ∀ z ∈ Ω, (shiftedRealCoordinates b τ y₀ z).1 ∈ S)
    (R : ST → Model 3)
    (hpde : ∀ z ∈ Ω, HasDerivAt
      (fun s => U s ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2))
      (heatVector (G (shiftedRealCoordinates b τ y₀ z).1) (U (shiftedRealCoordinates b τ y₀ z).1)
          ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2) -
        trivFromE (model 3) α ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)
          (R z)) (shiftedRealCoordinates b τ y₀ z).1)
    {φ : ST → ℝ} (hφ : ContDiff ℝ 2 φ) (hφc : HasCompactSupport φ) (hφΩ : tsupport φ ⊆ Ω)
    (k : Fin 3) :
    Integrable (fun z => weakHeatIntegrand
      (fun l => localVectorCoordinates α (U (shiftedRealCoordinates b τ y₀ z).1)
        (shiftedRealCoordinates b τ y₀ z).2 l)
      (fderiv ℝ φ z (heatTimeDirection (V := E3))) (heatAdjointPrincipal G α b τ y₀ φ z)
      (heatAdjointFirst G α b τ y₀ φ k z) (heatAdjointZero G α b τ y₀ φ k z) k) ∧
    Integrable (fun z => R z k * φ z) ∧
    ∫ z, weakHeatIntegrand
      (fun l => localVectorCoordinates α (U (shiftedRealCoordinates b τ y₀ z).1)
        (shiftedRealCoordinates b τ y₀ z).2 l)
      (fderiv ℝ φ z (heatTimeDirection (V := E3))) (heatAdjointPrincipal G α b τ y₀ φ z)
      (heatAdjointFirst G α b τ y₀ φ k z) (heatAdjointZero G α b τ y₀ φ k z) k =
      ∫ z, R z k * φ z := by
  have hcrd : ∀ z : ST, ContDiffAt ℝ ∞ (shiftedRealCoordinates b τ y₀) z := fun z =>
    (contDiff_const.add (realSpaceTimeCoordinates b).contDiff).contDiffAt
  have hW : ∀ z ∈ Ω, ∀ l : Fin 3, ContDiffAt ℝ ∞ (fun w => localVectorCoordinates α
      (U (shiftedRealCoordinates b τ y₀ w).1) (shiftedRealCoordinates b τ y₀ w).2 l) z := by
    intro z hz l
    have h0 := (vectorFamily_coordinates_contDiffAt U hU α (shiftedRealCoordinates b τ y₀ z)
      (hchart z hz)).comp z (hcrd z)
    exact contDiffAt_pi.1 h0 l
  have hco := fun z (hz : z ∈ Ω) => geometric_coefficients_smoothAt G α hgram
    (shiftedRealCoordinates b τ y₀) (hcrd z) (htime z hz) (hchart z hz)
  -- the real equation with the given source
  have hreal : ∀ z ∈ Ω, ∀ k' : Fin 3,
      fderiv ℝ (fun w => localVectorCoordinates α (U (shiftedRealCoordinates b τ y₀ w).1)
        (shiftedRealCoordinates b τ y₀ w).2 k') z (heatTimeDirection (V := E3)) =
      (∑ i, ∑ j, geometricPrincipal (fun q => G (shiftedRealCoordinates b τ y₀ q).1) α
          (fun q => (shiftedRealCoordinates b τ y₀ q).2) z i j *
        fderiv ℝ (fun w => fderiv ℝ (fun w' => localVectorCoordinates α
          (U (shiftedRealCoordinates b τ y₀ w').1) (shiftedRealCoordinates b τ y₀ w').2 k') w
          (heatSpaceDirection (b j))) z (heatSpaceDirection (b i))) +
      (∑ i, ∑ l, geometricFirst (fun q => G (shiftedRealCoordinates b τ y₀ q).1) α
          (fun q => (shiftedRealCoordinates b τ y₀ q).2) z i k' l *
        fderiv ℝ (fun w => localVectorCoordinates α (U (shiftedRealCoordinates b τ y₀ w).1)
          (shiftedRealCoordinates b τ y₀ w).2 l) z (heatSpaceDirection (b i))) +
      (∑ l, geometricZero (fun q => G (shiftedRealCoordinates b τ y₀ q).1) α
          (fun q => (shiftedRealCoordinates b τ y₀ q).2) z k' l *
        localVectorCoordinates α (U (shiftedRealCoordinates b τ y₀ z).1)
          (shiftedRealCoordinates b τ y₀ z).2 l) - R z k' := by
    intro z hz k'
    have hc := vectorFamily_Euclidean_complex_PDE_rough G U hU α b τ y₀ k' z (hchart z hz) (R z)
      (hpde z hz)
    simp only [vectorFamilyEuclidean_eq_coe] at hc
    exact real_heat_of_raw b _ _ _
      (fun l z => localVectorCoordinates α (U (shiftedRealCoordinates b τ y₀ z).1)
        (shiftedRealCoordinates b τ y₀ z).2 l)
      (fun l z => R z l) (fun l => (hW z hz l).of_le (by decide)) k' hc
  -- the source as a continuous function on the open set
  let qc : Fin 3 → ST → ℝ := fun k' z =>
    (∑ i, ∑ j, geometricPrincipal (fun q => G (shiftedRealCoordinates b τ y₀ q).1) α
        (fun q => (shiftedRealCoordinates b τ y₀ q).2) z i j *
      fderiv ℝ (fun w => fderiv ℝ (fun w' => localVectorCoordinates α
        (U (shiftedRealCoordinates b τ y₀ w').1) (shiftedRealCoordinates b τ y₀ w').2 k') w
        (heatSpaceDirection (b j))) z (heatSpaceDirection (b i))) +
    (∑ i, ∑ l, geometricFirst (fun q => G (shiftedRealCoordinates b τ y₀ q).1) α
        (fun q => (shiftedRealCoordinates b τ y₀ q).2) z i k' l *
      fderiv ℝ (fun w => localVectorCoordinates α (U (shiftedRealCoordinates b τ y₀ w).1)
        (shiftedRealCoordinates b τ y₀ w).2 l) z (heatSpaceDirection (b i))) +
    (∑ l, geometricZero (fun q => G (shiftedRealCoordinates b τ y₀ q).1) α
        (fun q => (shiftedRealCoordinates b τ y₀ q).2) z k' l *
      localVectorCoordinates α (U (shiftedRealCoordinates b τ y₀ z).1)
        (shiftedRealCoordinates b τ y₀ z).2 l) -
    fderiv ℝ (fun w => localVectorCoordinates α (U (shiftedRealCoordinates b τ y₀ w).1)
      (shiftedRealCoordinates b τ y₀ w).2 k') z (heatTimeDirection (V := E3))
  have hqR : ∀ z ∈ Ω, ∀ k', qc k' z = R z k' := by
    intro z hz k'
    have h := hreal z hz k'
    simp only [qc]
    linarith
  have hqc : ∀ k', ContinuousOn (qc k') Ω := by
    intro k' z hz
    have hd1 : ∀ (l : Fin 3) (v : ST), ContDiffAt ℝ ∞ (fun w => fderiv ℝ
        (fun w' => localVectorCoordinates α (U (shiftedRealCoordinates b τ y₀ w').1)
          (shiftedRealCoordinates b τ y₀ w').2 l) w v) z := fun l v =>
      ((hW z hz l).fderiv_right (m := ∞) (by simp)).clm_apply contDiffAt_const
    have hd2 : ∀ (v₁ v₂ : ST), ContDiffAt ℝ ∞ (fun w => fderiv ℝ (fun w' => fderiv ℝ
        (fun w'' => localVectorCoordinates α (U (shiftedRealCoordinates b τ y₀ w'').1)
          (shiftedRealCoordinates b τ y₀ w'').2 k') w' v₁) w v₂) z := fun v₁ v₂ =>
      ((hd1 k' v₁).fderiv_right (m := ∞) (by simp)).clm_apply contDiffAt_const
    have h2 : ContDiffAt ℝ ∞ (fun z => ∑ i, ∑ j, geometricPrincipal
        (fun q => G (shiftedRealCoordinates b τ y₀ q).1) α
        (fun q => (shiftedRealCoordinates b τ y₀ q).2) z i j *
        fderiv ℝ (fun w => fderiv ℝ (fun w' => localVectorCoordinates α
          (U (shiftedRealCoordinates b τ y₀ w').1) (shiftedRealCoordinates b τ y₀ w').2 k') w
          (heatSpaceDirection (b j))) z (heatSpaceDirection (b i))) z :=
      ContDiffAt.sum fun i _ => ContDiffAt.sum fun j _ => ((hco z hz).1 i j).mul (hd2 _ _)
    have h1 : ContDiffAt ℝ ∞ (fun z => ∑ i, ∑ l, geometricFirst
        (fun q => G (shiftedRealCoordinates b τ y₀ q).1) α
        (fun q => (shiftedRealCoordinates b τ y₀ q).2) z i k' l *
        fderiv ℝ (fun w => localVectorCoordinates α (U (shiftedRealCoordinates b τ y₀ w).1)
          (shiftedRealCoordinates b τ y₀ w).2 l) z (heatSpaceDirection (b i))) z :=
      ContDiffAt.sum fun i _ => ContDiffAt.sum fun l _ => ((hco z hz).2.1 i k' l).mul (hd1 _ _)
    have h0 : ContDiffAt ℝ ∞ (fun z => ∑ l, geometricZero
        (fun q => G (shiftedRealCoordinates b τ y₀ q).1) α
        (fun q => (shiftedRealCoordinates b τ y₀ q).2) z k' l *
        localVectorCoordinates α (U (shiftedRealCoordinates b τ y₀ z).1)
          (shiftedRealCoordinates b τ y₀ z).2 l) z :=
      ContDiffAt.sum fun l _ => ((hco z hz).2.2 k' l).mul (hW z hz l)
    exact (((h2.add h1).add h0).sub (hd1 k' _)).continuousAt.continuousWithinAt
  have hid := weak_heat_identity b hΩ
    (fun l z => localVectorCoordinates α (U (shiftedRealCoordinates b τ y₀ z).1)
      (shiftedRealCoordinates b τ y₀ z).2 l)
    (geometricPrincipal (fun q => G (shiftedRealCoordinates b τ y₀ q).1) α
      (fun q => (shiftedRealCoordinates b τ y₀ q).2))
    (geometricFirst (fun q => G (shiftedRealCoordinates b τ y₀ q).1) α
      (fun q => (shiftedRealCoordinates b τ y₀ q).2))
    (geometricZero (fun q => G (shiftedRealCoordinates b τ y₀ q).1) α
      (fun q => (shiftedRealCoordinates b τ y₀ q).2))
    qc
    (fun l z hz => ((hW z hz l).of_le (by decide)).contDiffWithinAt)
    (fun i j z hz => (((hco z hz).1 i j).of_le (by decide)).contDiffWithinAt)
    (fun i k l z hz => (((hco z hz).2.1 i k l).of_le (by decide)).contDiffWithinAt)
    (fun k l z hz => ((hco z hz).2.2 k l).continuousAt.continuousWithinAt)
    hqc
    (fun z hz k' => by
      simp only [qc]
      ring)
    hφ hφc hφΩ k
  have heq : ∀ z, qc k z * φ z = R z k * φ z := by
    intro z
    by_cases hz : z ∈ Ω
    · rw [hqR z hz k]
    · have hφz : φ z = 0 := image_eq_zero_of_notMem_tsupport (fun h => hz (hφΩ h))
      rw [hφz, mul_zero, mul_zero]
  have hqi : Integrable (fun z => qc k z * φ z) :=
    integrable_of_vanishing_off hΩ hφc hφΩ ((hqc k).mul hφ.continuous.continuousOn)
      (fun z hz => by simp [image_eq_zero_of_notMem_tsupport hz])
  exact ⟨hid.1, hqi.congr (Eventually.of_forall heq),
    hid.2.trans (integral_congr_ae (Eventually.of_forall heq))⟩

/-- **Continuity of the weak functional along smooth families.** Smooth families solving the
vector heat equation with pointwise sources on the open set, whose chart coordinates converge
pointwise and boundedly on a compact set containing the support of the test function: the
source integrals converge to the weak functional of the limit. -/
theorem geometric_weak_heat_trial_tendsto (G : ℝ → SmoothRiemannianMetric (model 3) N) (α : N)
    {S : Set ℝ} (hgram : chartGramFamilyJointSmoothOn G α S)
    (U : ℕ → ℝ → SmoothVectorField N)
    (hU : ∀ n, ContMDiff (𝓘(ℝ).prod (model 3)) (model 3).tangent ∞
      (fun p : ℝ × N => (⟨p.2, U n p.1 p.2⟩ : TangentBundle (model 3) N)))
    (b : OrthonormalBasis (Fin 3) ℝ E3) (τ : ℝ) (y₀ : Model 3) {Ω : Set ST} (hΩ : IsOpen Ω)
    (hchart : ∀ z ∈ Ω, (shiftedRealCoordinates b τ y₀ z).2 ∈ (extChartAt (model 3) α).target)
    (htime : ∀ z ∈ Ω, (shiftedRealCoordinates b τ y₀ z).1 ∈ S)
    (R : ℕ → ST → Model 3)
    (hpde : ∀ n, ∀ z ∈ Ω, HasDerivAt
      (fun s => U n s ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2))
      (heatVector (G (shiftedRealCoordinates b τ y₀ z).1)
          (U n (shiftedRealCoordinates b τ y₀ z).1)
          ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2) -
        trivFromE (model 3) α ((extChartAt (model 3) α).symm (shiftedRealCoordinates b τ y₀ z).2)
          (R n z)) (shiftedRealCoordinates b τ y₀ z).1)
    {K : Set ST} (hK : IsCompact K) (hKΩ : K ⊆ Ω) (v : ST → Model 3) {A : ℝ}
    (hconv : ∀ z ∈ K, Tendsto (fun n => localVectorCoordinates α
      (U n (shiftedRealCoordinates b τ y₀ z).1) (shiftedRealCoordinates b τ y₀ z).2)
      atTop (𝓝 (v z)))
    (hub : ∀ n, ∀ z ∈ K, ‖localVectorCoordinates α (U n (shiftedRealCoordinates b τ y₀ z).1)
      (shiftedRealCoordinates b τ y₀ z).2‖ ≤ A)
    {φ : ST → ℝ} (hφ : ContDiff ℝ 2 φ) (hφc : HasCompactSupport φ) (hφK : tsupport φ ⊆ K)
    (k : Fin 3) :
    Tendsto (fun n => ∫ z, R n z k * φ z) atTop
      (𝓝 (∫ z, weakHeatIntegrand (v z) (fderiv ℝ φ z (heatTimeDirection (V := E3)))
        (heatAdjointPrincipal G α b τ y₀ φ z) (heatAdjointFirst G α b τ y₀ φ k z)
        (heatAdjointZero G α b τ y₀ φ k z) k)) := by
  have hmem := fun n => geometric_weak_heat_member_local G α hgram (U n) (hU n) b τ y₀ hΩ hchart
    htime (R n) (hpde n) hφ hφc (hφK.trans hKΩ) k
  obtain ⟨hc2, hc1, hc0⟩ := heatAdjoint_continuousOn G α hgram b τ y₀ hΩ hchart htime hφ k
  -- bounds of the data on the compact set
  have hbd : ∀ {f : ST → ℝ}, ContinuousOn f Ω → ∃ C, ∀ z ∈ K, |f z| ≤ C := by
    intro f hf
    obtain ⟨C, hC⟩ := hK.exists_bound_of_continuousOn (hf.mono hKΩ)
    exact ⟨C, fun z hz => by simpa [Real.norm_eq_abs] using hC z hz⟩
  have hs2 : ContinuousOn (fun z => ∑ i, ∑ j, |heatAdjointPrincipal G α b τ y₀ φ z i j|) Ω :=
    continuousOn_finsetSum _ fun i _ => continuousOn_finsetSum _ fun j _ => (hc2 i j).abs
  have hs1 : ContinuousOn (fun z => ∑ i, ∑ l, |heatAdjointFirst G α b τ y₀ φ k z i l|) Ω :=
    continuousOn_finsetSum _ fun i _ => continuousOn_finsetSum _ fun l _ => (hc1 i l).abs
  have hs0 : ContinuousOn (fun z => ∑ l, |heatAdjointZero G α b τ y₀ φ k z l|) Ω :=
    continuousOn_finsetSum _ fun l _ => (hc0 l).abs
  obtain ⟨M2, hM2⟩ := hbd hs2
  obtain ⟨M1, hM1⟩ := hbd hs1
  obtain ⟨M0, hM0⟩ := hbd hs0
  have hle2 : ∀ z ∈ K, ∀ i j, |heatAdjointPrincipal G α b τ y₀ φ z i j| ≤ M2 := by
    intro z hz i j
    have h1 : |heatAdjointPrincipal G α b τ y₀ φ z i j| ≤
        ∑ j', |heatAdjointPrincipal G α b τ y₀ φ z i j'| :=
      Finset.single_le_sum (f := fun j' => |heatAdjointPrincipal G α b τ y₀ φ z i j'|)
        (fun _ _ => abs_nonneg _) (Finset.mem_univ j)
    have h2 : (∑ j', |heatAdjointPrincipal G α b τ y₀ φ z i j'|) ≤
        ∑ i', ∑ j', |heatAdjointPrincipal G α b τ y₀ φ z i' j'| :=
      Finset.single_le_sum (f := fun i' => ∑ j', |heatAdjointPrincipal G α b τ y₀ φ z i' j'|)
        (fun _ _ => Finset.sum_nonneg fun _ _ => abs_nonneg _) (Finset.mem_univ i)
    exact (h1.trans h2).trans ((le_abs_self _).trans (hM2 z hz))
  have hle1 : ∀ z ∈ K, ∀ i l, |heatAdjointFirst G α b τ y₀ φ k z i l| ≤ M1 := by
    intro z hz i l
    have h1 : |heatAdjointFirst G α b τ y₀ φ k z i l| ≤
        ∑ l', |heatAdjointFirst G α b τ y₀ φ k z i l'| :=
      Finset.single_le_sum (f := fun l' => |heatAdjointFirst G α b τ y₀ φ k z i l'|)
        (fun _ _ => abs_nonneg _) (Finset.mem_univ l)
    have h2 : (∑ l', |heatAdjointFirst G α b τ y₀ φ k z i l'|) ≤
        ∑ i', ∑ l', |heatAdjointFirst G α b τ y₀ φ k z i' l'| :=
      Finset.single_le_sum (f := fun i' => ∑ l', |heatAdjointFirst G α b τ y₀ φ k z i' l'|)
        (fun _ _ => Finset.sum_nonneg fun _ _ => abs_nonneg _) (Finset.mem_univ i)
    exact (h1.trans h2).trans ((le_abs_self _).trans (hM1 z hz))
  have hle0 : ∀ z ∈ K, ∀ l, |heatAdjointZero G α b τ y₀ φ k z l| ≤ M0 := by
    intro z hz l
    have h1 : |heatAdjointZero G α b τ y₀ φ k z l| ≤
        ∑ l', |heatAdjointZero G α b τ y₀ φ k z l'| :=
      Finset.single_le_sum (f := fun l' => |heatAdjointZero G α b τ y₀ φ k z l'|)
        (fun _ _ => abs_nonneg _) (Finset.mem_univ l)
    exact h1.trans ((le_abs_self _).trans (hM0 z hz))
  have hlim := weak_heat_tendsto hK (hφ.of_le (by norm_num)) hφK k
    (fun n l z => localVectorCoordinates α (U n (shiftedRealCoordinates b τ y₀ z).1)
      (shiftedRealCoordinates b τ y₀ z).2 l)
    (fun l z => v z l)
    (fun z => heatAdjointPrincipal G α b τ y₀ φ z)
    (fun z => heatAdjointFirst G α b τ y₀ φ k z)
    (fun z => heatAdjointZero G α b τ y₀ φ k z)
    (fun z hz l => tendsto_pi_nhds.1 (hconv z hz) l)
    (Au := A) (M2 := M2) (M1 := M1) (M0 := M0)
    (fun n z hz l => (abs_component_le _ l).trans (hub n z hz))
    hle2 hle1 hle0
    (fun z hz => by
      have hz' : z ∉ tsupport φ := fun h => hz (hφK h)
      refine ⟨?_, ?_, ?_⟩
      · funext i j
        exact (weak_data_zero_off hz' _ _ _).1
      · funext i l
        exact (weak_data_zero_off hz' _ _ 0).2.1
      · funext l
        simp [heatAdjointZero, image_eq_zero_of_notMem_tsupport hz'])
    (fun n => (hmem n).1)
  exact hlim.congr fun n => (hmem n).2.2

end Member

end BryantVerification.CGHCoordinates
