import BryantSymmetry.LocalMetricPositivity
import BryantSymmetry.HeatEntryEllipticity
import BryantSymmetry.VectorFamilyEuclideanPDE

noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators Matrix
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter
set_option maxHeartbeats 2400000
set_option synthInstance.maxHeartbeats 200000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))

open BryantVerification.ParabolicLp BryantVerification.Killing
local notation "E3" => EuclideanSpace ℝ (Fin 3)

/-- Ellipticity converts intrinsic C0 control to genuine chart-component control. -/
theorem localVectorCoordinates_bound (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (b : OrthonormalBasis (Fin 3) ℝ E3) (U : SmoothVectorField M)
    {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target)
    {A C : ℝ} (hA : 0 < A) (hC : 0 ≤ C)
    (hg : ∀ i j, |localMetricMatrix g α y i j| ≤ A)
    (hi : ∀ i j, |(localMetricMatrix g α y)⁻¹ i j| ≤ A)
    (he : g.inner ((extChartAt (model 3) α).symm y)
      (U ((extChartAt (model 3) α).symm y)) (U ((extChartAt (model 3) α).symm y)) ≤ C)
    (j : Fin 3) : |localVectorCoordinates α U y j| ≤ Real.sqrt (9*A*C) := by
  classical
  let v := localVectorCoordinates α U y
  let w : E3 := b.repr.symm (WithLp.toLp 2 v)
  have hw (i : Fin 3) : b.repr w i=v i := by simp [w]
  have hquad : inner ℝ w (heatPrincipalLinear b (localMetricMatrix g α y) w) =
      star v ⬝ᵥ (localMetricMatrix g α y).mulVec v := by
    rw [heatPrincipalLinear,Matrix.toLin_apply]
    simp only [inner_sum,inner_smul_right,Matrix.mulVec,dotProduct]
    apply Finset.sum_congr rfl
    intro i _
    change (∑ k, localMetricMatrix g α y i k*b.repr w k)*inner ℝ w (b i) = _
    rw [real_inner_comm,← b.repr_apply_apply]
    simp only [hw,Pi.star_apply,star_trivial,Finset.mul_sum,Finset.sum_mul]
    apply Finset.sum_congr rfl
    intro k _
    ring
  have hx := (extChartAt (model 3) α).map_target hy
  have hb := chartLeviCivitaGoodSet_mem_baseSet
    ((mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α _).mpr hx)
  have hv : trivFromE (model 3) α ((extChartAt (model 3) α).symm y) v =
      U ((extChartAt (model 3) α).symm y) := by
    change trivFromE (model 3) α _ (trivToE (model 3) α _ _) = _
    exact trivFromE_trivToE (model 3) α hb _
  have hlow := (heat_ellipticity_of_entries b _ (localMetricMatrix_posDef g α hy) hA hg hi).1 w
  rw [hquad,localMetricMatrix_quadratic,hv] at hlow
  have hnorm : ‖w‖^2 ≤ 9*A*C := by
    have hh := hlow.trans he
    have hp : 0 < 9*A := by positivity
    have := (div_le_iff₀ hp).mp (show ‖w‖^2/(9*A) ≤ C by simpa only [one_div,div_eq_mul_inv,mul_comm,one_mul] using hh)
    nlinarith only [this]
  have hc : |v j| ≤ ‖w‖ := by
    rw [← hw j,b.repr_apply_apply]
    exact (abs_real_inner_le_norm _ _).trans_eq (by rw [b.orthonormal.norm_eq_one,one_mul])
  have hr : ‖w‖ ≤ Real.sqrt (9*A*C) := by
    nlinarith [Real.sq_sqrt (show 0 ≤ 9*A*C by positivity),Real.sqrt_nonneg (9*A*C),norm_nonneg w]
  exact hc.trans hr

end BryantVerification.VectorTransport
