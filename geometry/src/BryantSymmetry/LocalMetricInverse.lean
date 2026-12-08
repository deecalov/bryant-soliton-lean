import BryantSymmetry.LocalConnectionTrace
import BryantSymmetry.LocalTraceAlgebra

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter
set_option maxHeartbeats 2400000
set_option synthInstance.maxHeartbeats 200000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))

def localMetricMatrix (g : SmoothRiemannianMetric (model 3) M) (α : M) (y : Model 3) :
    Matrix (Fin 3) (Fin 3) ℝ :=
  let x := (extChartAt (model 3) α).symm y
  fun i j => g.inner x (trivFromE (model 3) α x (localModelBasis i))
    (trivFromE (model 3) α x (localModelBasis j))

def localOrthoCoordinateMatrix (g : SmoothRiemannianMetric (model 3) M) (α : M) (y : Model 3) :
    Matrix (Fin 3) (Fin 3) ℝ :=
  fun i j => localMetricFrameCoordinates g α y (modelIndexEquiv 3 i) j

omit [T2Space M] in
theorem localCoordinateFrame_sum (α : M) {x : M}
    (hx : x ∈ (trivializationAt (Model 3) (TangentSpace (model 3)) α).baseSet)
    (v : TangentSpace (model 3) x) :
    (∑ j, (trivToE (model 3) α x v) j • trivFromE (model 3) α x (localModelBasis j)) = v := by
  have hh := congrArg (trivFromE (model 3) α x) (localModelBasis_sum (trivToE (model 3) α x v))
  simpa only [map_sum, map_smul, trivFromE_trivToE (model 3) α hx] using hh

omit [T2Space M] in
theorem local_metric_orthonormal_matrix (g : SmoothRiemannianMetric (model 3) M) (α : M)
    {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) :
    localOrthoCoordinateMatrix g α y * localMetricMatrix g α y *
      (localOrthoCoordinateMatrix g α y).transpose = 1 := by
  let x := (extChartAt (model 3) α).symm y
  let C := localOrthoCoordinateMatrix g α y
  let G := localMetricMatrix g α y
  let E (i : Fin 3) := smoothOrthoFrame (I := model 3) g x (modelIndexEquiv 3 i) x
  have hx := (mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α x).mpr
    ((extChartAt (model 3) α).map_target hy)
  have hb := chartLeviCivitaGoodSet_mem_baseSet hx
  have hE (i : Fin 3) : E i =
      ∑ j, C i j • trivFromE (model 3) α x (localModelBasis j) :=
    (localCoordinateFrame_sum α hb (E i)).symm
  have heq (i j : Fin 3) : (C*G*C.transpose) i j = g.inner x (E i) (E j) := by
    rw [Matrix.mul_apply]
    simp_rw [Matrix.mul_apply, Matrix.transpose_apply, Finset.sum_mul]
    rw [Finset.sum_comm, hE i, hE j]
    simp only [map_sum, sum_apply, map_smul, smul_apply, smul_eq_mul, Finset.mul_sum]
    conv_rhs => rw [Finset.sum_comm]
    apply Finset.sum_congr rfl
    intro k hk
    apply Finset.sum_congr rfl
    intro l hl
    change (C i k*G k l)*C j l = C j l*(C i k*G k l)
    ring
  let : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩
  apply Matrix.ext
  intro i j
  rw [heq]
  have hh := smoothOrthoFrame_orthonormal_at_center (I := model 3) g x
    (modelIndexEquiv 3 i) (modelIndexEquiv 3 j)
  simpa only [Matrix.one_apply, Equiv.apply_eq_iff_eq] using hh

omit [T2Space M] in
theorem local_principal_eq_inverse_metric (g : SmoothRiemannianMetric (model 3) M) (α : M)
    {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) :
    connectionPrincipalMatrix (localMetricFrameCoordinates g α y) = (localMetricMatrix g α y)⁻¹ := by
  let C := localOrthoCoordinateMatrix g α y
  let G := localMetricMatrix g α y
  have hA : connectionPrincipalMatrix (localMetricFrameCoordinates g α y) = C.transpose*C := by
    apply Matrix.ext
    intro i j
    change (∑ a, localMetricFrameCoordinates g α y a i*localMetricFrameCoordinates g α y a j) =
      ∑ a : Fin 3, localMetricFrameCoordinates g α y (modelIndexEquiv 3 a) i*
        localMetricFrameCoordinates g α y (modelIndexEquiv 3 a) j
    exact (Equiv.sum_comp (modelIndexEquiv 3)
      (fun a => localMetricFrameCoordinates g α y a i*localMetricFrameCoordinates g α y a j)).symm
  have hright : C*(G*C.transpose)=1 := by
    rw [← Matrix.mul_assoc]
    exact local_metric_orthonormal_matrix g α hy
  have hleft := (mul_eq_one_comm).mp hright
  rw [Matrix.mul_assoc, ← hA] at hleft
  exact (Matrix.inv_eq_right_inv hleft).symm

end BryantVerification.VectorTransport
