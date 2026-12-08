import BryantSymmetry.TensorFromComponents
import BryantSymmetry.TensorComponentBounds
import BryantSymmetry.LocalMetricPositivity

/-! The norm of a two-tensor in the coordinates of a chart, and its convergence.

* `chartFrameBasis α hx`: the coordinate frame of the chart at `α` at a point of its domain,
  as a basis of the tangent space; `chartFrameBasis_apply`;
* `chart_metricInverseInBasis`: the inverse of `localMetricMatrix g α y` is the inverse of
  the metric in this basis;
* **`normSq0S_chart`**, `metricTensorNorm_sq_chart`: the squared norm of a two-tensor is
  `∑ g^{ik} g^{jl} T_{ij} T_{kl}` with the inverse metric matrix and the components
  `chartMatrix` of the chart;
* **`metricTensorNorm_tendsto_chart`**: for tensor fields `Ts n` and metrics `gs n` on a
  sequence of manifolds whose inverse metric matrices and components in charts converge, at
  one point of the model space, to those of a metric and a tensor field on a manifold, the
  norms at the points with this coordinate converge. -/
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
local notation "M3" => Matrix (Fin 3) (Fin 3) ℝ
local notation "e" => localModelBasis

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M]

/-- The coordinate frame of the chart at `α` at a point of its domain, as a basis of the
tangent space. -/
def chartFrameBasis (α : M) {x : M}
    (hx : x ∈ (trivializationAt (Model 3) (TangentSpace (model 3)) α).baseSet) :
    Module.Basis (Fin 3) ℝ (TangentSpace (model 3) x) :=
  (Pi.basisFun ℝ (Fin 3)).map
    { toFun := fun v => trivFromE (model 3) α x v
      invFun := fun u => trivToE (model 3) α x u
      left_inv := fun v => trivToE_trivFromE (model 3) α hx v
      right_inv := fun u => trivFromE_trivToE (model 3) α hx u
      map_add' := fun v v' => map_add _ v v'
      map_smul' := fun a v => map_smul _ a v }

theorem chartFrameBasis_apply (α : M) {x : M}
    (hx : x ∈ (trivializationAt (Model 3) (TangentSpace (model 3)) α).baseSet) (i : Fin 3) :
    chartFrameBasis α hx i = trivFromE (model 3) α x (e i) := by
  unfold chartFrameBasis
  rw [Module.Basis.map_apply, Pi.basisFun_apply]
  rfl

/-- The inverse of the metric matrix of a chart is the inverse of the metric in the
coordinate frame. -/
theorem chart_metricInverseInBasis (g : SmoothRiemannianMetric (model 3) M) (α : M)
    {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target)
    (hx : (extChartAt (model 3) α).symm y ∈
      (trivializationAt (Model 3) (TangentSpace (model 3)) α).baseSet) :
    MetricInverseInBasis (I := model 3) g ((extChartAt (model 3) α).symm y)
      (chartFrameBasis α hx) (fun i j => (localMetricMatrix g α y)⁻¹ i j) := by
  have hdet : IsUnit (localMetricMatrix g α y).det :=
    (localMetricMatrix_posDef g α hy).det_pos.ne'.isUnit
  intro i j
  constructor
  · have h1 := congrFun (congrFun (Matrix.nonsing_inv_mul _ hdet) i) j
    rw [Matrix.mul_apply, Matrix.one_apply] at h1
    simp only [chartFrameBasis_apply]
    exact h1
  · have h1 := congrFun (congrFun (Matrix.mul_nonsing_inv _ hdet) i) j
    rw [Matrix.mul_apply, Matrix.one_apply] at h1
    simp only [chartFrameBasis_apply]
    exact h1

/-- **The squared norm of a two-tensor in the coordinates of a chart.** -/
theorem normSq0S_chart (g : SmoothRiemannianMetric (model 3) M) (α : M) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target)
    (T : Tensor0SSpace 2 (model 3) ((extChartAt (model 3) α).symm y)) :
    normSq0S (I := model 3) g ((extChartAt (model 3) α).symm y) 2 T =
      ∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, ∑ l : Fin 3,
        (localMetricMatrix g α y)⁻¹ i k * (localMetricMatrix g α y)⁻¹ j l *
          T (vec2 (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (e i))
            (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (e j))) *
          T (vec2 (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (e k))
            (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (e l))) := by
  have hx : (extChartAt (model 3) α).symm y ∈
      (trivializationAt (Model 3) (TangentSpace (model 3)) α).baseSet := by
    have h1 := (extChartAt (model 3) α).map_target hy
    rwa [extChartAt_source] at h1
  have hvec : ∀ a b : Fin 3,
      (fun c : Fin 2 => if c = 0 then chartFrameBasis α hx a else chartFrameBasis α hx b) =
        vec2 (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (e a))
          (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (e b)) := by
    intro a b
    funext c
    fin_cases c
    · exact chartFrameBasis_apply α hx a
    · exact chartFrameBasis_apply α hx b
  rw [normSq0S_two_eq_coord g _ (chartFrameBasis α hx) _
    (chart_metricInverseInBasis g α hy hx) T]
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ =>
    Finset.sum_congr rfl fun k _ => Finset.sum_congr rfl fun l _ => ?_
  rw [hvec, hvec]

/-- The squared norm of a two-tensor field through the inverse metric matrix and the
components of a chart. -/
theorem metricTensorNorm_sq_chart (g : SmoothRiemannianMetric (model 3) M)
    (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2) (α : M) {y : Model 3}
    (hy : y ∈ (extChartAt (model 3) α).target) :
    metricTensorNorm g A ((extChartAt (model 3) α).symm y) =
      Real.sqrt (∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, ∑ l : Fin 3,
        (localMetricMatrix g α y)⁻¹ i k * (localMetricMatrix g α y)⁻¹ j l *
          chartMatrix α A y i j * chartMatrix α A y k l) := by
  unfold metricTensorNorm
  rw [normSq0S_chart g α hy]
  simp only [chartMatrix_eq_vec2]

section Family
variable {Nf : ℕ → Type*} [∀ n, TopologicalSpace (Nf n)] [∀ n, ChartedSpace (Model 3) (Nf n)]
  [∀ n, IsManifold (model 3) ∞ (Nf n)]

/-- **Convergence of the norms from the convergence of the inverse metric matrices and of
the components in charts.** -/
theorem metricTensorNorm_tendsto_chart (g : SmoothRiemannianMetric (model 3) M)
    (A : Tensor0SField (I := model 3) (M := M) (n := ∞) 2) (α : M)
    (gs : ∀ n, SmoothRiemannianMetric (model 3) (Nf n))
    (Ts : ∀ n, Tensor0SField (I := model 3) (M := Nf n) (n := ∞) 2) (β : ∀ n, Nf n)
    {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target)
    (hyn : ∀ n, y ∈ (extChartAt (model 3) (β n)).target)
    (hinv : Tendsto (fun n => (localMetricMatrix (gs n) (β n) y)⁻¹) atTop
      (𝓝 ((localMetricMatrix g α y)⁻¹)))
    (hcomp : ∀ a b : Fin 3, Tendsto (fun n => chartMatrix (β n) (Ts n) y a b) atTop
      (𝓝 (chartMatrix α A y a b))) :
    Tendsto (fun n => metricTensorNorm (gs n) (Ts n) ((extChartAt (model 3) (β n)).symm y))
      atTop (𝓝 (metricTensorNorm g A ((extChartAt (model 3) α).symm y))) := by
  have hent : ∀ i k : Fin 3, Tendsto (fun n => (localMetricMatrix (gs n) (β n) y)⁻¹ i k) atTop
      (𝓝 ((localMetricMatrix g α y)⁻¹ i k)) := fun i k =>
    ((continuous_id.matrix_elem i k).tendsto _).comp hinv
  rw [metricTensorNorm_sq_chart g A α hy]
  simp only [fun n => metricTensorNorm_sq_chart (gs n) (Ts n) (β n) (hyn n)]
  refine (Real.continuous_sqrt.tendsto _).comp ?_
  exact tendsto_finsetSum _ fun i _ => tendsto_finsetSum _ fun j _ =>
    tendsto_finsetSum _ fun k _ => tendsto_finsetSum _ fun l _ =>
      (((hent i k).mul (hent j l)).mul (hcomp i j)).mul (hcomp k l)

end Family

end BryantVerification.TensorChart
