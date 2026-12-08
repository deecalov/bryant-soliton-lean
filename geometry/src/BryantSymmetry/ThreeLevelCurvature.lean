import BryantSymmetry.RegularLevelMetric
import DifferentialGeometry.Geometry.Curvature.DimensionThree.RicciReaction

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold Topology ContDiff BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 0
namespace BryantVerification.LevelGeometry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature
open BryantVerification.UpstreamAdapter
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  (g : SmoothRiemannianMetric (model 3) M) (x : M)

theorem scalar_trace_three
    (b : Fin 3 → TangentSpace (model 3) x)
    (hON : ∀ i j, g.inner x (b i) (b j) = if i = j then (1 : ℝ) else 0) :
    metricScalarAt g x = ricciTensor g x (b 0) (b 0) +
      ricciTensor g x (b 1) (b 1) + ricciTensor g x (b 2) (b 2) := by
  have hn : Module.finrank ℝ (Model 3) = 3 := by simp [Model]
  let B : Fin (Module.finrank ℝ (Model 3)) → TangentSpace (model 3) x :=
    fun i => b (Fin.cast hn i)
  have hB : ∀ i j, g.inner x (B i) (B j) = if i = j then (1 : ℝ) else 0 := by
    intro i j
    simpa [B] using hON (Fin.cast hn i) (Fin.cast hn j)
  have htrace := scalarCurv_eq_orthonormal_trace g x B hB
  rw [← metricScalar_eq_scal] at htrace
  have hsum : (∑ i, ricciTensor g x (B i) (B i)) = ∑ i : Fin 3, ricciTensor g x (b i) (b i) := by
    exact Fintype.sum_equiv (finCongr hn) _ _ (fun _ => rfl)
  rw [hsum] at htrace
  simpa [Fin.sum_univ_three, add_assoc] using htrace

theorem tangent_plane_sectional_formula
    (X v w : TangentSpace (model 3) x) (hX : 0 < g.inner x X X)
    (hv : g.inner x v v = 1) (hw : g.inner x w w = 1) (hvw : g.inner x v w = 0)
    (hXv : g.inner x X v = 0) (hXw : g.inner x X w = 0) :
    metricRm04StandardAt g x v w w v =
      metricScalarAt g x / 2 - ricciTensor g x X X / g.inner x X X := by
  let s := Real.sqrt (g.inner x X X)
  have hs : 0 < s := Real.sqrt_pos.mpr hX
  have hsq : s ^ 2 = g.inner x X X := Real.sq_sqrt hX.le
  let n := s⁻¹ • X
  have hn : g.inner x n n = 1 := by
    dsimp [n]
    simp only [map_smul, smul_apply, smul_eq_mul]
    field_simp
    exact hsq.symm
  have hnv : g.inner x n v = 0 := by simp [n, hXv]
  have hnw : g.inner x n w = 0 := by simp [n, hXw]
  have hvn : g.inner x v n = 0 := (g.symm x v n).trans hnv
  have hwn : g.inner x w n = 0 := (g.symm x w n).trans hnw
  have hwv : g.inner x w v = 0 := (g.symm x w v).trans hvw
  have hON : ∀ i j : Fin 3, g.inner x (![n, v, w] i) (![n, v, w] j) =
      if i = j then (1 : ℝ) else 0 := by
    intro i j
    fin_cases i <;> fin_cases j <;> simp [hn, hv, hw, hnv, hnw, hvn, hwn, hvw, hwv]
  have htrace := scalar_trace_three g x ![n, v, w] hON
  change metricScalarAt g x = ricciTensor g x n n + ricciTensor g x v v +
    ricciTensor g x w w at htrace
  have hRic : ricciTensor g x n n = ricciTensor g x X X / g.inner x X X := by
    dsimp [n]
    simp only [map_smul, smul_apply, smul_eq_mul]
    field_simp
    rw [← hsq]
    ring
  rw [hRic] at htrace
  rw [metricRm04StdAt_eq_ricci3 g x (by change Module.finrank ℝ (Model 3) = 3; simp [Model])]
  simp only [hv, hw, hvw, hwv, metricRicciAt_apply_eq_ricciTensor, mul_zero, zero_mul,
    mul_one, one_mul, zero_sub, sub_zero]
  linarith

end BryantVerification.LevelGeometry

