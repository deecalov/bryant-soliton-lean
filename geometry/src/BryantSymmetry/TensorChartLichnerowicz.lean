import BryantSymmetry.TensorChartLaplacian
import BryantSymmetry.SolitonTensorHeatNaturality
import BryantSymmetry.LocalHeatCoordinates

/-! The Lichnerowicz operator of a covariant two-tensor field in a chart, in the form of a
system for the components.

The operator of the project is

    tensorLichnerowiczAt g A = ΔA - 2 Rm(A) - A(Ric ·, ·) - A(·, Ric ·).

In the chart `α`, with `K0 = chartMatrix α A y`, the inverse metric matrix `P`, the
connection matrices `Γ`, the matrices `chartRm g α y a b = (Rm(∂_a, ∂_p, ∂_b, ∂_q))_{pq}` of
the curvature tensor and the matrix `chartRic g α y` of the accepted Ricci endomorphism of the
chart:

* `chart_curvatureAction`: `Rm(A)_{ab} = tr(Rm_{ab} P K0ᵀ P)`;
* `chart_tensorLichnerowicz`: the components of the operator are
  `jetLaplacian … - 2 tr(Rm_{ab} P K0ᵀ P) - conAct Ric K0`;
* `chart_tensorLichnerowicz_system`: the same in the form

      Σ_{kl} P_{kl} ∂_k ∂_l K0_{ab} + Σ_k Σ_{pq} b_k,(ab),(pq) ∂_k K0_{pq} + Σ_{pq} c_(ab),(pq) K0_{pq},

  with `b = jetFirst P Γ ∂Γ` and `c = lichZero P Γ ∂Γ Rm Ric`: a system with scalar principal
  part, the inverse metric matrix, and with lower order coefficients which are explicit
  polynomials in `P`, `Γ`, `∂Γ`, `Rm`, `Ric`. -/
noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
namespace BryantVerification.TensorChart
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Metric
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RSTensor
open DifferentialGeometry.Tensor.Coordinates
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.EternalFlow
open BryantVerification.VectorTransport BryantVerification.Killing
set_option autoImplicit false
set_option maxHeartbeats 2400000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))
private local instance : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ
local notation "J" => Fin 3 × Fin 3
local notation "Idx" => Fin (Module.finrank ℝ (Model 3))
local notation "e" => localModelBasis

/-- The matrices `(Rm(∂_a, ∂_p, ∂_b, ∂_q))_{pq}` of the curvature tensor in the chart. -/
def chartRm (g : SmoothRiemannianMetric (model 3) M) (α : M) (y : Model 3) (a b : Fin 3) : M3 :=
  fun p q => chartSlots α (metricRm04 g) ![e a, e p, e b, e q] y

/-- The matrix `Ric_a^m` of the Ricci endomorphism in the chart. -/
def chartRic (g : SmoothRiemannianMetric (model 3) M) (α : M) (y : Model 3) : M3 :=
  fun a m => localRicciEndomorphism g α y (e a) m

/-- The coordinates of the orthonormal frame of the library in the chart. -/
def chartFrameMatrix (g : SmoothRiemannianMetric (model 3) M) (α : M) (y : Model 3) :
    Matrix Idx (Fin 3) ℝ :=
  fun j p => localMetricFrameCoordinates g α y j p

omit [T2Space M] [SigmaCompactSpace M] in
theorem chartFrameMatrix_gram (g : SmoothRiemannianMetric (model 3) M) (α : M) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target) :
    (chartFrameMatrix g α y).transpose * chartFrameMatrix g α y =
      (localMetricMatrix g α y)⁻¹ := by
  rw [← local_principal_eq_inverse_metric g α hy]
  ext p q
  rw [Matrix.mul_apply]
  rfl

omit [T2Space M] [SigmaCompactSpace M] in
/-- The components of a two-tensor field on two arbitrary coordinate vectors. -/
theorem chartSlots_pair_expand (α : M) (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2)
    (u w : Model 3) (y : Model 3) :
    chartSlots α A ![u, w] y = ∑ p, ∑ q, u p * w q * chartMatrix α A y p q := by
  have hu0 : ∀ v : Model 3, Function.update (![u, w] : Fin 2 → Model 3) 0 v = ![v, w] := by
    intro v
    funext b
    fin_cases b <;> rfl
  have h0 := chartSlots_update_expand α A ![u, w] 0 u y
  simp only [hu0] at h0
  rw [h0]
  refine Finset.sum_congr rfl fun p _ => ?_
  have hu1 : ∀ v : Model 3, Function.update (![e p, w] : Fin 2 → Model 3) 1 v = ![e p, v] := by
    intro v
    funext b
    fin_cases b <;> rfl
  have h1 := chartSlots_update_expand α A ![e p, w] 1 w y
  simp only [hu1] at h1
  rw [h1, Finset.mul_sum]
  exact Finset.sum_congr rfl fun q _ => (mul_assoc _ _ _).symm

omit [SigmaCompactSpace M] in
/-- The components of the curvature tensor with arbitrary vectors in the second and the
fourth slot. -/
theorem chartSlots_rm_expand (g : SmoothRiemannianMetric (model 3) M) (α : M) (a b : Fin 3)
    (u w : Model 3) (y : Model 3) :
    chartSlots α (metricRm04 g) ![e a, u, e b, w] y =
      ∑ p, ∑ q, u p * w q * chartRm g α y a b p q := by
  have hu1 : ∀ v : Model 3,
      Function.update (![e a, u, e b, w] : Fin 4 → Model 3) 1 v = ![e a, v, e b, w] := by
    intro v
    funext c
    fin_cases c <;> rfl
  have h1 := chartSlots_update_expand α (metricRm04 g) ![e a, u, e b, w] 1 u y
  simp only [hu1] at h1
  rw [h1]
  refine Finset.sum_congr rfl fun p _ => ?_
  have hu3 : ∀ v : Model 3,
      Function.update (![e a, e p, e b, w] : Fin 4 → Model 3) 3 v = ![e a, e p, e b, v] := by
    intro v
    funext c
    fin_cases c <;> rfl
  have h3 := chartSlots_update_expand α (metricRm04 g) ![e a, e p, e b, w] 3 w y
  simp only [hu3] at h3
  rw [h3, Finset.mul_sum]
  exact Finset.sum_congr rfl fun q _ => (mul_assoc _ _ _).symm

/-- A sum of products of the entries of two matrices is a trace. -/
theorem sum_mul_eq_trace {κ : Type*} [Fintype κ] (X Y : Matrix κ κ ℝ) :
    ∑ i, ∑ j, X j i * Y j i = Matrix.trace (X * Y.transpose) := by
  simp only [Matrix.trace, Matrix.diag_apply, Matrix.mul_apply, Matrix.transpose_apply]
  exact Finset.sum_comm

omit [SigmaCompactSpace M] in
/-- **The curvature action in the chart.** -/
theorem chart_curvatureAction (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target) (a b : Fin 3) :
    chartMatrix α (curvatureActionField g A) y a b =
      Matrix.trace (chartRm g α y a b * (localMetricMatrix g α y)⁻¹ *
        (chartMatrix α A y).transpose * (localMetricMatrix g α y)⁻¹) := by
  classical
  obtain ⟨x, hxdef⟩ : ∃ x : M, x = (extChartAt (model 3) α).symm y := ⟨_, rfl⟩
  have hxs : x ∈ (extChartAt (model 3) α).source := by
    rw [hxdef]
    exact (extChartAt (model 3) α).map_target hy
  have hx := (mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α x).mpr hxs
  have hb := chartLeviCivitaGoodSet_mem_baseSet hx
  have hB : ∀ i j, g.inner x (smoothOrthoFrameBasis g x i) (smoothOrthoFrameBasis g x j) =
      if i = j then (1 : ℝ) else 0 := by
    intro i j
    simp only [smoothOrthoFrameBasis_apply]
    exact smoothOrthoFrame_orthonormal_at_center g x i j
  have hf : ∀ i, smoothOrthoFrameBasis g x i =
      trivFromE (model 3) α x (localMetricFrameCoordinates g α y i) := by
    intro i
    rw [smoothOrthoFrameBasis_apply]
    unfold localMetricFrameCoordinates
    dsimp only
    rw [← hxdef, trivFromE_trivToE (model 3) α hb]
  have h1 : chartMatrix α (curvatureActionField g A) y a b =
      ∑ i, ∑ j, chartSlots α (metricRm04 g) ![e a, localMetricFrameCoordinates g α y j, e b,
          localMetricFrameCoordinates g α y i] y *
        chartSlots α A ![localMetricFrameCoordinates g α y j,
          localMetricFrameCoordinates g α y i] y := by
    unfold chartMatrix chartSlots
    rw [← hxdef, curvatureActionField_apply g A x (smoothOrthoFrameBasis g x) hB]
    refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
    rw [hf i, hf j, metricRm04_apply]
    congr 1
    congr 1
    funext c
    fin_cases c <;> rfl
  have h2 : ∀ i j, chartSlots α (metricRm04 g) ![e a, localMetricFrameCoordinates g α y j, e b,
      localMetricFrameCoordinates g α y i] y =
      (chartFrameMatrix g α y * chartRm g α y a b * (chartFrameMatrix g α y).transpose) j i := by
    intro i j
    rw [chartSlots_rm_expand]
    simp only [Matrix.mul_apply, Matrix.transpose_apply, Finset.sum_mul]
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun q _ => Finset.sum_congr rfl fun p _ => ?_
    unfold chartFrameMatrix
    ring
  have h3 : ∀ i j, chartSlots α A ![localMetricFrameCoordinates g α y j,
      localMetricFrameCoordinates g α y i] y =
      (chartFrameMatrix g α y * chartMatrix α A y * (chartFrameMatrix g α y).transpose) j i := by
    intro i j
    rw [chartSlots_pair_expand]
    simp only [Matrix.mul_apply, Matrix.transpose_apply, Finset.sum_mul]
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun q _ => Finset.sum_congr rfl fun p _ => ?_
    unfold chartFrameMatrix
    ring
  rw [h1]
  simp only [h2, h3]
  rw [sum_mul_eq_trace, Matrix.transpose_mul, Matrix.transpose_mul, Matrix.transpose_transpose,
    ← chartFrameMatrix_gram g α hy]
  simp only [Matrix.mul_assoc]
  rw [Matrix.trace_mul_comm]
  simp only [Matrix.mul_assoc]

omit [SigmaCompactSpace M] in
/-- The Ricci endomorphism on the coordinate frame. -/
theorem ricciSharp_chart_frame (g : SmoothRiemannianMetric (model 3) M) (α : M) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target) (w : Model 3) :
    ricciSharp g ((extChartAt (model 3) α).symm y)
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) w) =
      trivFromE (model 3) α ((extChartAt (model 3) α).symm y)
        (localRicciEndomorphism g α y w) := by
  have hxs := (extChartAt (model 3) α).map_target hy
  have hx := (mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α _).mpr hxs
  have hb := chartLeviCivitaGoodSet_mem_baseSet hx
  exact (trivFromE_trivToE (model 3) α hb _).symm

omit [SigmaCompactSpace M] in
/-- **The Lichnerowicz operator in the chart as an operator on jets.** -/
theorem chart_tensorLichnerowicz (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target) (a b : Fin 3) :
    tensorLichnerowiczAt g A ((extChartAt (model 3) α).symm y)
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (e a))
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (e b)) =
      jetLaplacian (localMetricMatrix g α y)⁻¹ (chartGamma g α y) (chartGammaD1 g α y)
          (chartMatrix α A y) (chartD1 α A y) (chartD2 α A y) a b -
        2 * Matrix.trace (chartRm g α y a b * (localMetricMatrix g α y)⁻¹ *
          (chartMatrix α A y).transpose * (localMetricMatrix g α y)⁻¹) -
        conAct (chartRic g α y) (chartMatrix α A y) a b := by
  have hpair : ∀ (T : Tensor0SField (I := model 3) (M := M) (n := ∞) 2) (u w : Model 3),
      T ((extChartAt (model 3) α).symm y)
        (vec2 (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) u)
          (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) w)) =
        chartSlots α T ![u, w] y := by
    intro T u w
    unfold chartSlots
    congr 1
    funext c
    fin_cases c <;> rfl
  unfold tensorLichnerowiczAt
  rw [ricciSharp_chart_frame g α hy, ricciSharp_chart_frame g α hy, hpair, hpair, hpair, hpair]
  have hl : chartSlots α (roughLap0SField g A) ![e a, e b] y =
      chartMatrix α (roughLap0SField g A) y a b := rfl
  have hc : chartSlots α (curvatureActionField g A) ![e a, e b] y =
      chartMatrix α (curvatureActionField g A) y a b := rfl
  rw [hl, hc, chartMatrix_roughLap g α A hy, chart_curvatureAction g α A hy]
  -- the two Ricci terms
  have hu0 : ∀ v : Model 3, Function.update
      (![localRicciEndomorphism g α y (e a), e b] : Fin 2 → Model 3) 0 v = ![v, e b] := by
    intro v
    funext c
    fin_cases c <;> rfl
  have hu1 : ∀ v : Model 3, Function.update
      (![e a, localRicciEndomorphism g α y (e b)] : Fin 2 → Model 3) 1 v = ![e a, v] := by
    intro v
    funext c
    fin_cases c <;> rfl
  have h0 := chartSlots_update_expand α A ![localRicciEndomorphism g α y (e a), e b] 0
    (localRicciEndomorphism g α y (e a)) y
  have h1 := chartSlots_update_expand α A ![e a, localRicciEndomorphism g α y (e b)] 1
    (localRicciEndomorphism g α y (e b)) y
  simp only [hu0] at h0
  simp only [hu1] at h1
  rw [h0, h1, conAct_apply]
  have e0 : ∑ m, localRicciEndomorphism g α y (e a) m * chartSlots α A ![e m, e b] y =
      ∑ m, chartRic g α y a m * chartMatrix α A y m b := rfl
  have e1 : ∑ m, localRicciEndomorphism g α y (e b) m * chartSlots α A ![e a, e m] y =
      ∑ m, chartRic g α y b m * chartMatrix α A y a m := rfl
  rw [e0, e1]
  ring

omit [SigmaCompactSpace M] in
/-- **The Lichnerowicz operator in the chart in the form of a system for the components.** -/
theorem chart_tensorLichnerowicz_system (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target) (ab : J) :
    tensorLichnerowiczAt g A ((extChartAt (model 3) α).symm y)
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (e ab.1))
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (e ab.2)) =
      (∑ k, ∑ l, (localMetricMatrix g α y)⁻¹ k l * chartD2 α A y k l ab.1 ab.2) +
        (∑ k, ∑ pq : J, jetFirst (localMetricMatrix g α y)⁻¹ (chartGamma g α y)
          (chartGammaD1 g α y) k ab pq * chartD1 α A y k pq.1 pq.2) +
        ∑ pq : J, lichZero (localMetricMatrix g α y)⁻¹ (chartGamma g α y) (chartGammaD1 g α y)
          (chartRm g α y) (chartRic g α y) ab pq * chartMatrix α A y pq.1 pq.2 := by
  rw [chart_tensorLichnerowicz g α A hy]
  exact lich_jet_system _ _ _ _ _ _ _ _ ab

end BryantVerification.TensorChart
