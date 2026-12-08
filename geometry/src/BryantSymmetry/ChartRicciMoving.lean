import BryantSymmetry.ChartMatrixConvergence
import DifferentialGeometry.Geometry.Metric.Family.ChartCurvature.JointSmoothness
import DifferentialGeometry.Geometry.Metric.Family.ChartCurvature.MetricFamilySmoothOn

/-! The Ricci tensor in a chart, and the convergence of the inverse metric matrices and of the
Ricci matrices along moving points of space-time.

`chart_geometry_tendsto` (Part 31) gives the convergence of the matrix fields of metrics
`G n t → g t` at a fixed time and a fixed point of the chart. For the norms of the tensors on
the necks (item (g)) the time and the point move with the index. The convergence of the
coordinate functions of the library is uniform on compact sets of regular times and of the
chart (`common_inverse_metric_jets_converge`, `common_Ricci_jets_converge`), and those of a
smooth family of metrics are continuous in the time and the point together (library:
`chartInvGramOnE_continuousOn`, `chartRicciTensor_joint_contDiffAt`).

* `chartSlots_ricci_native`, `chartMatrix_ricci_native`: the components of the Ricci tensor
  `metricRicci g` in the standard coordinate frame through `chartRicciTensor` of the library;
* `chartMatrix_ricci_eq_of_gram_germ`: they depend only on the germ of the Gram matrix;
* `tendsto_moving_of_uniform`: uniform convergence on `J × K` to a function continuous on
  `J × K` gives the convergence along `(τ n, η n) → (t, y)`;
* `inv_tendsto_moving`, `ricci_tendsto_moving`: the coordinate functions of the library of
  `G n (τ n)` at `η n` converge to those of `g t` at `y`;
* **`localInv_tendsto_moving`**, **`ricciMatrix_tendsto_moving`**: the inverse metric
  matrices and the matrices of the Ricci tensors in the standard coordinate frame. -/
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
namespace BryantVerification.TensorChart
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Metric DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.Tensor.Coordinates
open BryantVerification.UpstreamAdapter BryantVerification.VectorTransport
open BryantVerification.ParabolicJets BryantVerification.ParabolicLp
open BryantVerification.CGHCoordinates
set_option autoImplicit false
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
local notation "Idx" => Fin (Module.finrank ℝ (Model 3))
local notation "e" => localModelBasis
local notation "cmb" => chartModelBasis (Model 3)
private local instance : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩

/-- **Uniform convergence to a continuous function gives the convergence along moving
points.** -/
theorem tendsto_moving_of_uniform {F : ℕ → ℝ → Model 3 → ℝ} {F0 : ℝ → Model 3 → ℝ}
    {J : Set ℝ} {K : Set (Model 3)}
    (hunif : ∀ ε : ℝ, 0 < ε → ∃ N : ℕ, ∀ n ≥ N, ∀ t ∈ J, ∀ y ∈ K, |F n t y - F0 t y| ≤ ε)
    (hcont : ContinuousOn (fun q : ℝ × Model 3 => F0 q.1 q.2) (J ×ˢ K))
    {τ : ℕ → ℝ} {η : ℕ → Model 3} {t : ℝ} {y : Model 3}
    (hτ : Tendsto τ atTop (𝓝 t)) (hη : Tendsto η atTop (𝓝 y))
    (hτJ : ∀ᶠ n in atTop, τ n ∈ J) (hηK : ∀ᶠ n in atTop, η n ∈ K) (htJ : t ∈ J)
    (hyK : y ∈ K) :
    Tendsto (fun n => F n (τ n) (η n)) atTop (𝓝 (F0 t y)) := by
  have hpair : Tendsto (fun n => (τ n, η n)) atTop (𝓝[J ×ˢ K] (t, y)) :=
    tendsto_nhdsWithin_iff.mpr ⟨hτ.prodMk_nhds hη, by
      filter_upwards [hτJ, hηK] with n h1 h2 using ⟨h1, h2⟩⟩
  have hlim : Tendsto (fun n => F0 (τ n) (η n)) atTop (𝓝 (F0 t y)) :=
    (hcont (t, y) ⟨htJ, hyK⟩).tendsto.comp hpair
  have hdiff : Tendsto (fun n => F n (τ n) (η n) - F0 (τ n) (η n)) atTop (𝓝 0) :=
    tendsto_of_forall_abs_le fun ε hε => by
      obtain ⟨N, hN⟩ := hunif ε hε
      obtain ⟨N', hN'⟩ := eventually_atTop.mp (hτJ.and hηK)
      refine ⟨max N N', fun n hn => ?_⟩
      rw [sub_zero]
      exact hN n (le_trans (le_max_left _ _) hn) _ (hN' n (le_trans (le_max_right _ _) hn)).1 _
        (hN' n (le_trans (le_max_right _ _) hn)).2
  have hsum := hdiff.add hlim
  simpa only [sub_add_cancel, zero_add] using hsum

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {N : Type*} [TopologicalSpace N] [ChartedSpace (Model 3) N]
  [IsManifold (model 3) ∞ N] [T2Space N]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))
private local instance : ∀ x : N, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : N, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))

omit [SigmaCompactSpace M] in
/-- The components of the Ricci tensor on two vectors of the basis of the library. -/
theorem chartSlots_ricci_native (g : SmoothRiemannianMetric (model 3) M) (α : M) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target) (i j : Idx) :
    chartSlots α (metricRicci g) ![cmb i, cmb j] y = chartRicciTensor g α i j y := by
  obtain ⟨x, hxdef⟩ : ∃ x : M, x = (extChartAt (model 3) α).symm y := ⟨_, rfl⟩
  have hxs : x ∈ (extChartAt (model 3) α).source := by
    rw [hxdef]
    exact (extChartAt (model 3) α).map_target hy
  have hx := (mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α x).mpr hxs
  have he : extChartAt (model 3) α x = y := by
    rw [hxdef]
    exact (extChartAt (model 3) α).right_inv hy
  have h1 : chartSlots α (metricRicci g) ![cmb i, cmb j] y =
      metricRicciAt g x (vec2 (chartBasisVecFiber α i x) (chartBasisVecFiber α j x)) := by
    unfold chartSlots
    rw [← hxdef, metricRicci_apply]
    congr 1
    funext c
    fin_cases c <;> rfl
  rw [h1, metricRicciAt_apply_eq_ricciTensor, ricciTensor_chartBasisVec_alpha_eq g α i j hx, he]

omit [SigmaCompactSpace M] in
/-- **The matrix of the Ricci tensor in the standard coordinate frame through the Ricci
tensor of the library.** -/
theorem chartMatrix_ricci_native (g : SmoothRiemannianMetric (model 3) M) (α : M) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target) (a b : Fin 3) :
    chartMatrix α (metricRicci g) y a b =
      ∑ i, ∑ j, ((cmb).repr (e a) i * (cmb).repr (e b) j) * chartRicciTensor g α i j y := by
  have hu0 : ∀ (v0 v1 w : Model 3),
      Function.update (![v0, v1] : Fin 2 → Model 3) 0 w = ![w, v1] := by
    intro v0 v1 w
    funext c
    fin_cases c <;> rfl
  have hu1 : ∀ (v0 v1 w : Model 3),
      Function.update (![v0, v1] : Fin 2 → Model 3) 1 w = ![v0, w] := by
    intro v0 v1 w
    funext c
    fin_cases c <;> rfl
  change chartSlots α (metricRicci g) ![e a, e b] y = _
  have s0 := chartSlots_update_native α (metricRicci g) ![e a, e b] 0 (e a) y
  simp only [hu0] at s0
  rw [s0]
  refine Finset.sum_congr rfl fun i _ => ?_
  have s1 := chartSlots_update_native α (metricRicci g) ![cmb i, e b] 1 (e b) y
  simp only [hu1] at s1
  rw [s1, Finset.mul_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [chartSlots_ricci_native g α hy i j]
  ring

omit [SigmaCompactSpace M] in
/-- The matrix of the Ricci tensor depends only on the germ of the Gram matrix in the
chart. -/
theorem chartMatrix_ricci_eq_of_gram_germ (g : SmoothRiemannianMetric (model 3) M)
    (h : SmoothRiemannianMetric (model 3) N) (α : M) (β : N) {y : Model 3}
    (hα : y ∈ (extChartAt (model 3) α).target) (hβ : y ∈ (extChartAt (model 3) β).target)
    (hg : ∀ i j : Idx, chartGramOnE g α i j =ᶠ[𝓝 y] chartGramOnE h β i j) (a b : Fin 3) :
    chartMatrix α (metricRicci g) y a b = chartMatrix β (metricRicci h) y a b := by
  rw [chartMatrix_ricci_native g α hα a b, chartMatrix_ricci_native h β hβ a b]
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
  rw [(ricci_germ g h α β hg i j).eq_of_nhds]

section Moving
variable (R : SmoothRiemannianMetric (model 3) M)
  (G : ℕ → ℝ → SmoothRiemannianMetric (model 3) M) (g : ℝ → SmoothRiemannianMetric (model 3) M)
  {Dt : RealTimeInterval} (hg : MetricFamilySmoothOn Dt g)
  (hconv : ∀ T : Set ℝ, IsCompact T → T ⊆ Dt.regular → ∀ K : Set M, IsCompact K →
    ∀ r : ℕ, ∀ ε : ℝ, 0 < ε → ∃ N : ℕ, ∀ n ≥ N, ∀ t ∈ T,
      metricDerivNormSupOn K r (G n t) (g t) R < ε)
  (α : M) {J : Set ℝ} (hJ : IsCompact J) {O : Set ℝ} (hO : IsOpen O) (hJO : J ⊆ O)
  (hOreg : O ⊆ Dt.regular)
  {K : Set (Model 3)} (hK : IsCompact K) (hKt : K ⊆ (extChartAt (model 3) α).target)
  {τ : ℕ → ℝ} {η : ℕ → Model 3} {t : ℝ} {y : Model 3}
  (hτ : Tendsto τ atTop (𝓝 t)) (hη : Tendsto η atTop (𝓝 y))
  (hτJ : ∀ᶠ n in atTop, τ n ∈ J) (hηK : ∀ᶠ n in atTop, η n ∈ K) (htJ : t ∈ J) (hyK : y ∈ K)
include R hg hconv hJ hJO hOreg hK hKt hτ hη hτJ hηK htJ hyK

omit hO in
/-- The inverse Gram matrices of the library along moving points. -/
theorem inv_tendsto_moving (i j : Idx) :
    Tendsto (fun n => chartInvGramOnE (G n (τ n)) α i j (η n)) atTop
      (𝓝 (chartInvGramOnE (g t) α i j y)) := by
  refine tendsto_moving_of_uniform (F := fun n s z => chartInvGramOnE (G n s) α i j z)
    (F0 := fun s z => chartInvGramOnE (g s) α i j z) (J := J) (K := K) ?_ ?_ hτ hη hτJ hηK
    htJ hyK
  · intro ε hε
    obtain ⟨N, hN⟩ := common_inverse_metric_jets_converge R G g hg (hJO.trans hOreg) hJ
      (hconv _ hJ (hJO.trans hOreg)) α hK hKt i j 0 ε hε
    exact ⟨N, fun n hn s hs z hz => abs_sub_le_of_jet_zero (hN n hn s hs z hz)⟩
  · have hc := hg.chartInvGramOnE_continuousOn (hJO.trans hOreg) α i j
    refine hc.mono (prod_mono subset_rfl ?_)
    rw [(isOpen_extChartAt_target (I := model 3) α).interior_eq]
    exact hKt

include hO in
/-- The Ricci tensors of the library along moving points. -/
theorem ricci_tendsto_moving (i j : Idx) :
    Tendsto (fun n => chartRicciTensor (G n (τ n)) α i j (η n)) atTop
      (𝓝 (chartRicciTensor (g t) α i j y)) := by
  refine tendsto_moving_of_uniform (F := fun n s z => chartRicciTensor (G n s) α i j z)
    (F0 := fun s z => chartRicciTensor (g s) α i j z) (J := J) (K := K) ?_ ?_ hτ hη hτJ hηK
    htJ hyK
  · intro ε hε
    obtain ⟨N, hN⟩ := common_Ricci_jets_converge R G g hg (hJO.trans hOreg) hJ
      (hconv _ hJ (hJO.trans hOreg)) α hK hKt i j 0 ε hε
    exact ⟨N, fun n hn s hs z hz => abs_sub_le_of_jet_zero (hN n hn s hs z hz)⟩
  · have hGs : chartGramFamilyJointSmoothOn (I := model 3) g α O := by
      intro a b s₀ y₀ hs hy0
      exact (hg.chartGramOnE_contDiffOn hOreg α a b).contDiffAt
        ((hO.prod isOpen_interior).mem_nhds ⟨hs, hy0⟩)
    intro q hq
    have hq2 : q.2 ∈ interior (extChartAt (model 3) α).target := by
      rw [(isOpen_extChartAt_target (I := model 3) α).interior_eq]
      exact hKt hq.2
    exact (chartRicciTensor_joint_contDiffAt (I := model 3) g α hGs i j (hJO hq.1)
      hq2).continuousAt.continuousWithinAt

omit hO in
/-- **The inverse metric matrices in the standard coordinate frame along moving points.** -/
theorem localInv_tendsto_moving :
    Tendsto (fun n => (localMetricMatrix (G n (τ n)) α (η n))⁻¹) atTop
      (𝓝 ((localMetricMatrix (g t) α y)⁻¹)) := by
  have hi := inv_tendsto_moving R G g hg hconv α hJ hJO hOreg hK hKt hτ hη hτJ hηK htJ hyK
  refine tendsto_pi_nhds.mpr fun a => tendsto_pi_nhds.mpr fun b => ?_
  have hev : (fun n => ∑ b', (∑ a', basisColumns a a' *
      chartInvGramOnE (G n (τ n)) α a' b' (η n)) * basisColumns b b') =ᶠ[atTop]
      fun n => (localMetricMatrix (G n (τ n)) α (η n))⁻¹ a b := by
    filter_upwards [hηK] with n hn
    exact (geoInv_native _ α (hKt hn) a b).symm
  rw [geoInv_native _ α (hKt hyK) a b]
  refine Tendsto.congr' hev ?_
  exact tendsto_finsetSum _ fun b' _ =>
    (tendsto_finsetSum _ fun a' _ => (hi a' b').const_mul _).mul_const _

include hO in
/-- **The matrices of the Ricci tensors in the standard coordinate frame along moving
points.** -/
theorem ricciMatrix_tendsto_moving (a b : Fin 3) :
    Tendsto (fun n => chartMatrix α (metricRicci (G n (τ n))) (η n) a b) atTop
      (𝓝 (chartMatrix α (metricRicci (g t)) y a b)) := by
  have hr := ricci_tendsto_moving R G g hg hconv α hJ hO hJO hOreg hK hKt hτ hη hτJ hηK htJ hyK
  have hev : (fun n => ∑ i, ∑ j, ((cmb).repr (e a) i * (cmb).repr (e b) j) *
      chartRicciTensor (G n (τ n)) α i j (η n)) =ᶠ[atTop]
      fun n => chartMatrix α (metricRicci (G n (τ n))) (η n) a b := by
    filter_upwards [hηK] with n hn
    exact (chartMatrix_ricci_native _ α (hKt hn) a b).symm
  rw [chartMatrix_ricci_native _ α (hKt hyK) a b]
  refine Tendsto.congr' hev ?_
  exact tendsto_finsetSum _ fun i _ => tendsto_finsetSum _ fun j _ => (hr i j).const_mul _

end Moving

end BryantVerification.TensorChart
