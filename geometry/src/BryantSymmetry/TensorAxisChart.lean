import BryantSymmetry.TensorAxisNaturality
import BryantSymmetry.TensorChartLimitVectors

/-! The terms of the axis equation in the coordinates of a chart.

* **`covDeriv_one_chart`**: the covariant derivative of a two-tensor field along the vector
  with the coordinates `ζ` in the frame of a chart, on two coordinate vectors, is
  `∑ ζ_l (∂_l T_{ab} - Γ_{la}^m T_{mb} - Γ_{lb}^m T_{am})` with the components `chartMatrix`
  and the connection matrices `chartGamma` (`chartSlots_nabla` of Part 27);
* `ricci_left_chart`, `ricci_right_chart`: the two Ricci terms through the Ricci matrix
  `chartRic`;
* **`tensorAxisDefect_chart`**: the defect of the axis equation on the coordinate frame in
  these terms. -/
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
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))
local notation "T₂" => Tensor0SField (I := model 3) (M := M) (n := ∞) 2

omit [SigmaCompactSpace M] in
/-- **The covariant derivative of a two-tensor field along a vector with given coordinates,
on two coordinate vectors, in the chart.** -/
theorem covDeriv_one_chart (q : SmoothRiemannianMetric (model 3) M) (T : T₂) (α : M)
    {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) (ζ : Model 3) (a b : Fin 3) :
    covDerivOfField q T 1 ((extChartAt (model 3) α).symm y)
        (Fin.cons (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) ζ)
          (vec2 (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (e a))
            (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (e b))) :
          Fin 3 → TangentSpace (model 3) ((extChartAt (model 3) α).symm y)) =
      ∑ l, ζ l * (fderiv ℝ (fun y' => chartMatrix α T y' a b) y (e l) -
        ∑ m, chartGamma q α y l a m * chartMatrix α T y m b -
        ∑ m, chartGamma q α y l b m * chartMatrix α T y a m) := by
  have hslots : (Fin.cons (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) ζ)
      (vec2 (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (e a))
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (e b))) :
      Fin 3 → TangentSpace (model 3) ((extChartAt (model 3) α).symm y)) =
      fun i => trivFromE (model 3) α ((extChartAt (model 3) α).symm y)
        ((Fin.cons ζ ![e a, e b] : Fin 3 → Model 3) i) := by
    funext i
    fin_cases i <;> rfl
  have hfun : chartSlots α T ![e a, e b] = fun y' => chartMatrix α T y' a b := rfl
  have hΓ : ∀ (c m : Fin 3), localConnectionForm q α y ζ (e c) m =
      ∑ l, ζ l * chartGamma q α y l c m := by
    intro c m
    have h1 : localConnectionForm q α y ζ = ∑ l, ζ l • localConnectionForm q α y (e l) := by
      conv_lhs => rw [← localModelBasis_sum ζ]
      rw [map_sum]
      exact Finset.sum_congr rfl fun l _ => map_smul _ _ _
    rw [h1, _root_.sum_apply, Finset.sum_apply]
    exact Finset.sum_congr rfl fun l _ => rfl
  have hD : fderiv ℝ (fun y' => chartMatrix α T y' a b) y ζ =
      ∑ l, ζ l * fderiv ℝ (fun y' => chartMatrix α T y' a b) y (e l) := by
    conv_lhs => rw [← localModelBasis_sum ζ]
    rw [map_sum]
    exact Finset.sum_congr rfl fun l _ => by rw [map_smul, smul_eq_mul]
  have hu0 : ∀ X : Model 3, Function.update (![e a, e b] : Fin 2 → Model 3) 0 X = ![X, e b] := by
    intro X
    funext c
    fin_cases c <;> rfl
  have hu1 : ∀ X : Model 3, Function.update (![e a, e b] : Fin 2 → Model 3) 1 X = ![e a, X] := by
    intro X
    funext c
    fin_cases c <;> rfl
  have hsw : ∀ (Γc : Fin 3 → Fin 3 → ℝ) (Tc : Fin 3 → ℝ),
      (∑ m, (∑ l, ζ l * Γc l m) * Tc m) = ∑ l, ζ l * ∑ m, Γc l m * Tc m := by
    intro Γc Tc
    simp only [Finset.sum_mul, Finset.mul_sum]
    rw [Finset.sum_comm]
    exact Finset.sum_congr rfl fun l _ => Finset.sum_congr rfl fun m _ => by ring
  rw [← metricNabla0S_eq_covDeriv_one, hslots]
  change chartSlots α (metricNabla0S q T) (Fin.cons ζ ![e a, e b]) y = _
  rw [chartSlots_nabla q α T ζ ![e a, e b] hy, Fin.sum_univ_two, hu0, hu1,
    chartSlots_pair_left, chartSlots_pair_right, hfun, hD]
  have e0 : (∑ k, localConnectionForm q α y ζ ((![e a, e b] : Fin 2 → Model 3) 0) k *
      chartSlots α T ![e k, e b] y) =
      ∑ l, ζ l * ∑ m, chartGamma q α y l a m * chartMatrix α T y m b :=
    (Finset.sum_congr rfl fun k _ => by
      rw [show localConnectionForm q α y ζ ((![e a, e b] : Fin 2 → Model 3) 0) k =
        ∑ l, ζ l * chartGamma q α y l a k from hΓ a k]
      rfl).trans
      (hsw (fun l m => chartGamma q α y l a m) (fun m => chartMatrix α T y m b))
  have e1 : (∑ k, localConnectionForm q α y ζ ((![e a, e b] : Fin 2 → Model 3) 1) k *
      chartSlots α T ![e a, e k] y) =
      ∑ l, ζ l * ∑ m, chartGamma q α y l b m * chartMatrix α T y a m :=
    (Finset.sum_congr rfl fun k _ => by
      rw [show localConnectionForm q α y ζ ((![e a, e b] : Fin 2 → Model 3) 1) k =
        ∑ l, ζ l * chartGamma q α y l b k from hΓ b k]
      rfl).trans
      (hsw (fun l m => chartGamma q α y l b m) (fun m => chartMatrix α T y a m))
  rw [e0, e1]
  simp only [mul_sub, Finset.sum_sub_distrib]
  ring

omit [SigmaCompactSpace M] in
/-- The Ricci term in the first slot through the Ricci matrix of the chart. -/
theorem ricci_left_chart (q : SmoothRiemannianMetric (model 3) M) (T : T₂) (α : M)
    {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) (a b : Fin 3) :
    T ((extChartAt (model 3) α).symm y)
        (vec2 (ricciSharp q ((extChartAt (model 3) α).symm y)
            (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (e a)))
          (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (e b))) =
      ∑ m, chartRic q α y a m * chartMatrix α T y m b := by
  rw [ricciSharp_chart_frame q α hy (e a)]
  have h1 : T ((extChartAt (model 3) α).symm y)
      (vec2 (trivFromE (model 3) α ((extChartAt (model 3) α).symm y)
          (localRicciEndomorphism q α y (e a)))
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (e b))) =
      chartSlots α T ![localRicciEndomorphism q α y (e a), e b] y := by
    unfold chartSlots
    congr 1
    funext c
    fin_cases c <;> rfl
  rw [h1, chartSlots_pair_left]
  rfl

omit [SigmaCompactSpace M] in
/-- The Ricci term in the second slot through the Ricci matrix of the chart. -/
theorem ricci_right_chart (q : SmoothRiemannianMetric (model 3) M) (T : T₂) (α : M)
    {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) (a b : Fin 3) :
    T ((extChartAt (model 3) α).symm y)
        (vec2 (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (e a))
          (ricciSharp q ((extChartAt (model 3) α).symm y)
            (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (e b)))) =
      ∑ m, chartRic q α y b m * chartMatrix α T y a m := by
  rw [ricciSharp_chart_frame q α hy (e b)]
  have h1 : T ((extChartAt (model 3) α).symm y)
      (vec2 (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (e a))
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm y)
          (localRicciEndomorphism q α y (e b)))) =
      chartSlots α T ![e a, localRicciEndomorphism q α y (e b)] y := by
    unfold chartSlots
    congr 1
    funext c
    fin_cases c <;> rfl
  rw [h1, chartSlots_pair_right]
  rfl

omit [SigmaCompactSpace M] in
/-- **The defect of the axis equation on the coordinate frame, in the chart.** -/
theorem tensorAxisDefect_chart (q : SmoothRiemannianMetric (model 3) M) (T : T₂) (c : ℝ)
    (α : M) {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) (ζ : Model 3)
    (a b : Fin 3) :
    tensorAxisDefect q T c ((extChartAt (model 3) α).symm y)
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) ζ)
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (e a))
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (e b)) =
      (∑ l, ζ l * (fderiv ℝ (fun y' => chartMatrix α T y' a b) y (e l) -
        ∑ m, chartGamma q α y l a m * chartMatrix α T y m b -
        ∑ m, chartGamma q α y l b m * chartMatrix α T y a m)) +
      c * (tensorLichnerowiczAt q T ((extChartAt (model 3) α).symm y)
          (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (e a))
          (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (e b)) +
        (∑ m, chartRic q α y a m * chartMatrix α T y m b) +
        ∑ m, chartRic q α y b m * chartMatrix α T y a m) := by
  unfold tensorAxisDefect
  rw [covDeriv_one_chart q T α hy ζ a b, ricci_left_chart q T α hy a b,
    ricci_right_chart q T α hy a b, ← tensorLichnerowiczAt_eq_gen]

end BryantVerification.TensorChart
