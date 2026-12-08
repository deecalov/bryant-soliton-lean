import BryantSymmetry.ChartGeometryNative
import BryantSymmetry.SliceJetBounds
import BryantSymmetry.NormedCommonMetricBounds
import BryantSymmetry.CommonMetricSpatialJets
import BryantSymmetry.HeatEntryEllipticity
import BryantSymmetry.BasisMetricBounds

/-! The hypotheses of the interior estimates for the tensor heat equation from the
convergence of the metrics and the Ricci flow equation of the project.

`ChartMetricFlow U G α` (Part 27) asks for the Ricci flow equation of the coordinate
functions, joint smoothness of their lifts, bounds for the space derivatives of the Gram
matrices along the frame of space-time and bounds for the inverse Gram matrices; the main
theorem of Part 27 asks in addition for uniform ellipticity of the inverse metric matrices.

* `chartGram_flow`: the equation `∂_t (g_t)(v, w) = -2 Ric(g_t)(v, w)` in the form of the
  project (`EternalRicciFlow.equation`) gives `∂_t g_ij = -2 Ric_ij` for the coordinate
  functions of the library.
* `gramL_smooth_of_joint`, `invL_smooth_of_joint`, `jointSmooth_of_metricFamily`: the lifts
  are smooth for families with `chartGramFamilyJointSmoothOn`, in particular for
  `MetricFamilySmoothOn`.
* `gram_sliceJetBdd`, `inv_locBdd`: bounds on compact sets of times and coordinates in the
  format of the accepted modules give the bounds on space-time.
* `ChartMetricFlow.elliptic`: the inverse metric matrices are eventually locally uniformly
  elliptic; this is a consequence of the bound for the Gram matrices, not a hypothesis.
* `chartMetricFlow_of_bounds`, `chartMetricFlow_of_convergence`: `ChartMetricFlow` for a
  sequence of Ricci flows converging to a smooth family in the intrinsic `C^r` norms of the
  library on compact sets, uniformly on compact sets of times.
* `tensorComponent_jet_bounds_of_convergence`: **the interior estimates of all orders for
  the components of solutions of the tensor heat equations along a convergent sequence of
  Ricci flows.** -/
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
namespace BryantVerification.TensorChart
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Metric DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.EternalFlow
open BryantVerification.VectorTransport BryantVerification.Killing
open BryantVerification.ParabolicJets BryantVerification.ParabolicLp
set_option autoImplicit false
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "E3" => EuclideanSpace ℝ (Fin 3)
local notation "ST3" => WithLp 2 (ℝ × E3)
local notation "J" => Fin 3 × Fin 3
local notation "Idx" => Fin (Module.finrank ℝ (Model 3))
private local instance : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))
local notation "T₂" => Tensor0SField (I := model 3) (M := M) (n := ∞) 2

omit [SigmaCompactSpace M] in
/-- **The Ricci flow equation for the coordinate functions of the library.** -/
theorem chartGram_flow (g : ℝ → SmoothRiemannianMetric (model 3) M) (α : M) {t : ℝ}
    {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target)
    (h : ∀ v w : TangentSpace (model 3) ((extChartAt (model 3) α).symm y),
      HasDerivAt (fun s => (g s).inner ((extChartAt (model 3) α).symm y) v w)
        ((-2 : ℝ) * ricciTensor (g t) ((extChartAt (model 3) α).symm y) v w) t) (i j : Idx) :
    HasDerivAt (fun s => chartGramOnE (g s) α i j y) (-2 * chartRicciTensor (g t) α i j y) t := by
  have hx := (mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α _).mpr
    ((extChartAt (model 3) α).map_target hy)
  have h1 := h (chartBasisVecFiber α i _) (chartBasisVecFiber α j _)
  rw [ricciTensor_chartBasisVec_alpha_eq (g t) α i j hx,
    (extChartAt (model 3) α).right_inv hy] at h1
  exact h1

omit [T2Space M] [SigmaCompactSpace M] in
/-- A smooth family of metrics has jointly smooth Gram matrices in every chart. -/
theorem jointSmooth_of_metricFamily {Dt : RealTimeInterval}
    {g : ℝ → SmoothRiemannianMetric (model 3) M} (hg : MetricFamilySmoothOn Dt g) (α : M) :
    chartGramFamilyJointSmoothOn (I := model 3) g α Dt.regular := by
  intro i j t y ht hy
  exact (hg.chartGramOnE_contDiffOn Subset.rfl α i j (t, y) ⟨ht, hy⟩).contDiffAt
    (prod_mem_nhds (Dt.regular_isOpen.mem_nhds ht) (isOpen_interior.mem_nhds hy))

variable (G : ℕ → ℝ → SmoothRiemannianMetric (model 3) M) (α : M) {U : Set ST3}

omit [T2Space M] [SigmaCompactSpace M] in
/-- The lifts of the Gram matrices of jointly smooth families are smooth. -/
theorem gramL_smooth_of_joint {S : Set ℝ}
    (hsm : ∀ n, chartGramFamilyJointSmoothOn (I := model 3) (G n) α S)
    (hU : ∀ z ∈ U, (stCoord z).1 ∈ S ∧ (stCoord z).2 ∈ (extChartAt (model 3) α).target)
    (n : ℕ) (i j : Idx) : ContDiffOn ℝ ∞ (gramL G α n i j) U :=
  lift_contDiffOn_of_contDiffAt fun z hz => hsm n i j (hU z hz).1
    (by rw [(isOpen_extChartAt_target (I := model 3) α).interior_eq]; exact (hU z hz).2)

omit [T2Space M] [SigmaCompactSpace M] in
/-- The lifts of the inverse Gram matrices of jointly smooth families are smooth. -/
theorem invL_smooth_of_joint {S : Set ℝ}
    (hsm : ∀ n, chartGramFamilyJointSmoothOn (I := model 3) (G n) α S)
    (hU : ∀ z ∈ U, (stCoord z).1 ∈ S ∧ (stCoord z).2 ∈ (extChartAt (model 3) α).target)
    (n : ℕ) (i j : Idx) : ContDiffOn ℝ ∞ (invL G α n i j) U :=
  lift_contDiffOn_of_contDiffAt fun z hz =>
    chartInvGramOnE_joint_contDiffAt (G n) α (hsm n) i j (hU z hz).1
      (by rw [(isOpen_extChartAt_target (I := model 3) α).interior_eq]; exact (hU z hz).2)

omit [T2Space M] [SigmaCompactSpace M] in
/-- Bounds for the jets of the Gram matrices on compact sets of times and coordinates give
the bounds for the jets of the time slices on space-time. -/
theorem gram_sliceJetBdd {S : Set ℝ} (hS : IsOpen S)
    (hU : ∀ z ∈ U, (stCoord z).1 ∈ S ∧ (stCoord z).2 ∈ (extChartAt (model 3) α).target)
    (hj : ∀ T : Set ℝ, IsCompact T → T ⊆ S → ∀ K : Set (Model 3), IsCompact K →
      K ⊆ (extChartAt (model 3) α).target → ∀ r : ℕ, ∃ C : ℝ, ∀ᶠ n in atTop, ∀ i j : Idx,
        ∀ t ∈ T, ∀ y ∈ K, ‖iteratedFDeriv ℝ r (chartGramOnE (G n t) α i j) y‖ ≤ C)
    (i j : Idx) : SliceJetBdd U (fun n p => chartGramOnE (G n p.1) α i j p.2) := by
  intro r z₀ hz₀
  obtain ⟨ρ, hρ, T, hT, hTS, K, hK, hKt, hbox⟩ := exists_cylinder_box hS
    (isOpen_extChartAt_target (I := model 3) α) (hU z₀ hz₀).1 (hU z₀ hz₀).2
  obtain ⟨C, hC⟩ := hj T hT hTS K hK hKt r
  exact ⟨ρ, hρ, C, hC.mono fun n hn z hz => hn i j _ (hbox z hz).1 _ (hbox z hz).2⟩

omit [T2Space M] [SigmaCompactSpace M] in
/-- Bounds for the inverse Gram matrices on compact sets of times and coordinates give
eventual local bounds on space-time. -/
theorem inv_locBdd {S : Set ℝ} (hS : IsOpen S)
    (hU : ∀ z ∈ U, (stCoord z).1 ∈ S ∧ (stCoord z).2 ∈ (extChartAt (model 3) α).target)
    (hi : ∀ T : Set ℝ, IsCompact T → T ⊆ S → ∀ K : Set (Model 3), IsCompact K →
      K ⊆ (extChartAt (model 3) α).target → ∃ C : ℝ, ∀ᶠ n in atTop, ∀ i j : Idx,
        ∀ t ∈ T, ∀ y ∈ K, |chartInvGramOnE (G n t) α i j y| ≤ C)
    (i j : Idx) : LocBdd U (fun n => invL G α n i j) := by
  intro z₀ hz₀
  obtain ⟨ρ, hρ, T, hT, hTS, K, hK, hKt, hbox⟩ := exists_cylinder_box hS
    (isOpen_extChartAt_target (I := model 3) α) (hU z₀ hz₀).1 (hU z₀ hz₀).2
  obtain ⟨C, hC⟩ := hi T hT hTS K hK hKt
  refine ⟨ρ, hρ, C, hC.mono fun n hn z hz => ?_⟩
  have h := hn i j _ (hbox z hz).1 _ (hbox z hz).2
  have hl : ‖invL G α n i j (z₀ + z)‖ =
      |chartInvGramOnE (G n (stCoord (z₀ + z)).1) α i j (stCoord (z₀ + z)).2| := by
    unfold invL lift
    rw [Complex.norm_real, Real.norm_eq_abs]
  rw [hl]
  exact h

omit [SigmaCompactSpace M] in
/-- **A sequence of Ricci flows with bounds for the jets of the Gram matrices and for the
inverse Gram matrices on compact sets of times and coordinates.** -/
theorem chartMetricFlow_of_bounds (hUo : IsOpen U) {S : Set ℝ} (hS : IsOpen S)
    (hU : ∀ z ∈ U, (stCoord z).1 ∈ S ∧ (stCoord z).2 ∈ (extChartAt (model 3) α).target)
    (hsm : ∀ n, chartGramFamilyJointSmoothOn (I := model 3) (G n) α S)
    (hj : ∀ T : Set ℝ, IsCompact T → T ⊆ S → ∀ K : Set (Model 3), IsCompact K →
      K ⊆ (extChartAt (model 3) α).target → ∀ r : ℕ, ∃ C : ℝ, ∀ᶠ n in atTop, ∀ i j : Idx,
        ∀ t ∈ T, ∀ y ∈ K, ‖iteratedFDeriv ℝ r (chartGramOnE (G n t) α i j) y‖ ≤ C)
    (hi : ∀ T : Set ℝ, IsCompact T → T ⊆ S → ∀ K : Set (Model 3), IsCompact K →
      K ⊆ (extChartAt (model 3) α).target → ∃ C : ℝ, ∀ᶠ n in atTop, ∀ i j : Idx,
        ∀ t ∈ T, ∀ y ∈ K, |chartInvGramOnE (G n t) α i j y| ≤ C)
    (hflow : ∀ n, ∀ t ∈ S, ∀ (x : M) (v w : TangentSpace (model 3) x),
      HasDerivAt (fun s => (G n s).inner x v w)
        ((-2 : ℝ) * ricciTensor (G n t) x v w) t) :
    ChartMetricFlow U G α := by
  have hgs := fun n i j => gramL_smooth_of_joint G α hsm hU n i j
  exact
    { target := fun z hz => (hU z hz).2
      gram_smooth := hgs
      inv_smooth := fun n i j => invL_smooth_of_joint G α hsm hU n i j
      gram_bdd := fun i j σ => locBdd_sDl_of_sliceJetBdd hUo (fun n => hgs n i j)
        (gram_sliceJetBdd G α hS hU hj i j) σ
      inv_bdd := fun i j => inv_locBdd G α hS hU hi i j
      flow := fun n i j z hz => chartGram_flow (G n) α (hU z hz).2
        (fun v w => hflow n _ (hU z hz).1 _ v w) i j }

variable {G α}

omit [T2Space M] [SigmaCompactSpace M] in
/-- **The inverse metric matrices of a sequence of Ricci flows in a chart are eventually
locally uniformly elliptic.** -/
theorem ChartMetricFlow.elliptic (hU : IsOpen U) (D : ChartMetricFlow U G α) :
    ∀ z₀ ∈ U, ∃ ρ : ℝ, 0 < ρ ∧ ∃ ell : ℝ, 0 < ell ∧ ∀ᶠ n in atTop,
      ∀ z ∈ parabolicCylinder ρ, HeatEllipticLower stdFrame (geoInv (G n) α (z₀ + z)) ell := by
  intro z₀ hz₀
  obtain ⟨ρ₀, hρ₀, -, hsub⟩ := exists_cylinder_subset hU hz₀
  obtain ⟨ρ₁, hρ₁, B, hB, hev⟩ := LocBdd.finite_at (κ := Idx × Idx)
    (F := fun p n => gramL G α n p.1 p.2) (fun p => D.gram_bdd p.1 p.2 []) hz₀
  obtain ⟨c, hcdef⟩ : ∃ c : ℝ, c = (Fintype.card Idx : ℝ)^2 * basisMatrixBound^2 := ⟨_, rfl⟩
  have hc : 0 ≤ c := by
    rw [hcdef]
    positivity
  have hA : 0 < c * B + 1 := by
    have := mul_nonneg hc hB
    linarith
  refine ⟨min ρ₀ ρ₁, lt_min hρ₀ hρ₁, 1/(9*(c * B + 1)), by positivity, ?_⟩
  filter_upwards [hev] with n hn z hz
  have hz0 := cylinder_bounds
    (parabolicCylinder_mono (V := E3) (lt_min hρ₀ hρ₁).le (min_le_left ρ₀ ρ₁) hz)
  have hzU : z₀ + z ∈ U := hsub z hz0.1 hz0.2
  have hz1 := parabolicCylinder_mono (V := E3) (lt_min hρ₀ hρ₁).le (min_le_right ρ₀ ρ₁) hz
  have hy := D.target _ hzU
  have hg : ∀ i j : Idx,
      |chartGramOnE (G n (stCoord (z₀ + z)).1) α i j (stCoord (z₀ + z)).2| ≤ B := by
    intro i j
    have h := hn (i, j) z hz1
    have hl : ‖gramL G α n i j (z₀ + z)‖ =
        |chartGramOnE (G n (stCoord (z₀ + z)).1) α i j (stCoord (z₀ + z)).2| := by
      unfold gramL lift
      rw [Complex.norm_real, Real.norm_eq_abs]
    rw [← hl]
    exact h
  have hent : ∀ k l : Fin 3,
      |localMetricMatrix (G n (stCoord (z₀ + z)).1) α (stCoord (z₀ + z)).2 k l| ≤ c * B + 1 := by
    intro k l
    have h := localMetricMatrix_entry_bound_native (G n (stCoord (z₀ + z)).1) α
      (stCoord (z₀ + z)).2 hB hg k l
    rw [← hcdef] at h
    linarith
  exact heat_inverse_lower_from_upper stdFrame _ (localMetricMatrix_posDef _ α hy)
    (by positivity) (heat_entry_upper stdFrame _ hA.le hent)

omit [SigmaCompactSpace M] in
/-- **Interior estimates of all orders for the tensor heat equation along a sequence of
Ricci flows in a chart**; the ellipticity is not a hypothesis. -/
theorem tensorComponent_jet_bounds_of_chartFlow (hU : IsOpen U)
    (G : ℕ → ℝ → SmoothRiemannianMetric (model 3) M) (A : ℕ → ℝ → T₂) (α : M)
    (D : ChartMetricFlow U G α)
    (hsm : ∀ n ab, ContDiffOn ℝ ∞ (tensorComponent α (A n) ab) U)
    (heq : ∀ n, ∀ z ∈ U,
      ∀ v w : TangentSpace (model 3) ((extChartAt (model 3) α).symm (stCoord z).2),
      HasDerivAt (fun s => A n s ((extChartAt (model 3) α).symm (stCoord z).2) (vec2 v w))
        (tensorLichnerowiczAt (G n (stCoord z).1) (A n (stCoord z).1)
          ((extChartAt (model 3) α).symm (stCoord z).2) v w) (stCoord z).1)
    (hbdd : ∀ ab, LocBdd U (fun n => tensorComponent α (A n) ab))
    (ab : J) (j : ℕ) {K : Set ST3} (hK : IsCompact K) (hKU : K ⊆ U) :
    ∃ B : ℝ, ∀ᶠ n in atTop, ∀ x ∈ K,
      ‖iteratedFDeriv ℝ j (tensorComponent α (A n) ab) x‖ ≤ B :=
  tensorComponent_jet_bounds_of_flow hU G A α D (D.elliptic hU) hsm heq hbdd ab j hK hKU

/-- **A sequence of Ricci flows converging to a smooth family of metrics in the intrinsic
norms of the library, uniformly on compact sets of times, is a `ChartMetricFlow` over every
open set of space-time lying over the regular times and a chart.** -/
theorem chartMetricFlow_of_convergence (hUo : IsOpen U)
    (G : ℕ → ℝ → SmoothRiemannianMetric (model 3) M) (α : M)
    (R : SmoothRiemannianMetric (model 3) M) (g : ℝ → SmoothRiemannianMetric (model 3) M)
    {Dt : RealTimeInterval} (hg : MetricFamilySmoothOn Dt g)
    (hG : ∀ n, MetricFamilySmoothOn Dt (G n))
    (hU : ∀ z ∈ U, (stCoord z).1 ∈ Dt.regular ∧
      (stCoord z).2 ∈ (extChartAt (model 3) α).target)
    (hconv : ∀ T : Set ℝ, IsCompact T → T ⊆ Dt.regular → ∀ K : Set M, IsCompact K →
      ∀ r : ℕ, ∀ ε : ℝ, 0 < ε → ∃ N : ℕ, ∀ n ≥ N, ∀ t ∈ T,
        metricDerivNormSupOn K r (G n t) (g t) R < ε)
    (hflow : ∀ n, ∀ t ∈ Dt.regular, ∀ (x : M) (v w : TangentSpace (model 3) x),
      HasDerivAt (fun s => (G n s).inner x v w)
        ((-2 : ℝ) * ricciTensor (G n t) x v w) t) :
    ChartMetricFlow U G α :=
  chartMetricFlow_of_bounds G α hUo Dt.regular_isOpen hU
    (fun n => jointSmooth_of_metricFamily (hG n) α)
    (fun T hT hTS K hK hKt r => by
      obtain ⟨C, -, hC⟩ := eventually_bounded_metric_spatial_jets R G g hg hTS hT
        (hconv T hT hTS) α hK hKt r
      exact ⟨C, hC.mono fun n hn i j t ht y hy => hn r le_rfl i j t ht y hy⟩)
    (fun T hT hTS K hK hKt => by
      obtain ⟨C, -, hC⟩ := normed_eventually_bounded_inverse_metric_entries R G g hg hTS hT
        (hconv T hT hTS) α hK hKt
      exact ⟨C, hC⟩)
    hflow

/-- **Interior estimates of all orders for the components of solutions of the tensor heat
equations along a convergent sequence of Ricci flows.** -/
theorem tensorComponent_jet_bounds_of_convergence (hU : IsOpen U)
    (G : ℕ → ℝ → SmoothRiemannianMetric (model 3) M) (A : ℕ → ℝ → T₂) (α : M)
    (R : SmoothRiemannianMetric (model 3) M) (g : ℝ → SmoothRiemannianMetric (model 3) M)
    {Dt : RealTimeInterval} (hg : MetricFamilySmoothOn Dt g)
    (hG : ∀ n, MetricFamilySmoothOn Dt (G n))
    (hUt : ∀ z ∈ U, (stCoord z).1 ∈ Dt.regular ∧
      (stCoord z).2 ∈ (extChartAt (model 3) α).target)
    (hconv : ∀ T : Set ℝ, IsCompact T → T ⊆ Dt.regular → ∀ K : Set M, IsCompact K →
      ∀ r : ℕ, ∀ ε : ℝ, 0 < ε → ∃ N : ℕ, ∀ n ≥ N, ∀ t ∈ T,
        metricDerivNormSupOn K r (G n t) (g t) R < ε)
    (hflow : ∀ n, ∀ t ∈ Dt.regular, ∀ (x : M) (v w : TangentSpace (model 3) x),
      HasDerivAt (fun s => (G n s).inner x v w)
        ((-2 : ℝ) * ricciTensor (G n t) x v w) t)
    (hsm : ∀ n ab, ContDiffOn ℝ ∞ (tensorComponent α (A n) ab) U)
    (heq : ∀ n, ∀ z ∈ U,
      ∀ v w : TangentSpace (model 3) ((extChartAt (model 3) α).symm (stCoord z).2),
      HasDerivAt (fun s => A n s ((extChartAt (model 3) α).symm (stCoord z).2) (vec2 v w))
        (tensorLichnerowiczAt (G n (stCoord z).1) (A n (stCoord z).1)
          ((extChartAt (model 3) α).symm (stCoord z).2) v w) (stCoord z).1)
    (hbdd : ∀ ab, LocBdd U (fun n => tensorComponent α (A n) ab))
    (ab : J) (j : ℕ) {K : Set ST3} (hK : IsCompact K) (hKU : K ⊆ U) :
    ∃ B : ℝ, ∀ᶠ n in atTop, ∀ x ∈ K,
      ‖iteratedFDeriv ℝ j (tensorComponent α (A n) ab) x‖ ≤ B :=
  tensorComponent_jet_bounds_of_chartFlow hU G A α
    (chartMetricFlow_of_convergence hU G α R g hg hG hUt hconv hflow) hsm heq hbdd ab j hK hKU

end BryantVerification.TensorChart
