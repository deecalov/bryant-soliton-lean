import BryantSymmetry.LocalMetricInverse

noncomputable section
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

theorem localMetricMatrix_symmetric (g : SmoothRiemannianMetric (model 3) M) (α : M) (y : Model 3) :
    (localMetricMatrix g α y).IsHermitian := by
  apply Matrix.IsHermitian.ext
  intro i j
  simp only [localMetricMatrix, star_trivial]
  exact g.symm _ _ _

theorem localMetricMatrix_quadratic (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (y v : Model 3) :
    star v ⬝ᵥ (localMetricMatrix g α y).mulVec v =
      g.inner ((extChartAt (model 3) α).symm y)
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) v)
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) v) := by
  let x := (extChartAt (model 3) α).symm y
  have he : trivFromE (model 3) α x v =
      ∑ i, v i • trivFromE (model 3) α x (localModelBasis i) := by
    have hh := congrArg (trivFromE (model 3) α x) (localModelBasis_sum v)
    simpa only [map_sum, map_smul] using hh.symm
  change _ = g.inner x (trivFromE (model 3) α x v) (trivFromE (model 3) α x v)
  rw [he]
  simp only [dotProduct, Matrix.mulVec, Pi.star_apply, star_trivial, map_sum,
    sum_apply, map_smul, smul_apply, smul_eq_mul, Finset.mul_sum]
  conv_rhs => rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro i hi
  apply Finset.sum_congr rfl
  intro j hj
  change v i*(localMetricMatrix g α y i j*v j) = v j*(v i*localMetricMatrix g α y i j)
  ring

theorem localMetricMatrix_posDef (g : SmoothRiemannianMetric (model 3) M) (α : M)
    {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) :
    (localMetricMatrix g α y).PosDef := by
  apply Matrix.PosDef.of_dotProduct_mulVec_pos (localMetricMatrix_symmetric g α y)
  intro v hv
  rw [localMetricMatrix_quadratic]
  let x := (extChartAt (model 3) α).symm y
  have hx := (mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α x).mpr
    ((extChartAt (model 3) α).map_target hy)
  have hb := chartLeviCivitaGoodSet_mem_baseSet hx
  apply g.pos x _
  intro hz
  have hh := congrArg (trivToE (model 3) α x) hz
  rw [trivToE_trivFromE (model 3) α hb, map_zero] at hh
  exact hv hh

end BryantVerification.VectorTransport
