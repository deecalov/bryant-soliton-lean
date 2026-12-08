import BryantSymmetry.LocalMetricPositivity
import BryantSymmetry.LocalHeatCoordinates

/-! Metric and Ricci contractions of vector fields in the analytic chart coordinates.

The genuine contractions `g(U,V)` and `Ric_g(U,V)` are written through the same
coefficient objects that carry the parabolic estimates: `localMetricMatrix`,
`localRicciEndomorphism` and `localVectorCoordinates`. Two elementary limit lemmas
then pass these finite expressions to a limit. -/
noncomputable section
set_option autoImplicit false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature
open BryantVerification.UpstreamAdapter
set_option maxHeartbeats 1000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
private local instance : ∀ x : M, NormedAddCommGroup (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedAddCommGroup (Model 3))
private local instance : ∀ x : M, NormedSpace ℝ (TangentSpace (model 3) x) :=
  fun _ => inferInstanceAs (NormedSpace ℝ (Model 3))

omit [T2Space M] in
/-- The metric matrix represents the genuine bilinear form, not only its quadratic form. -/
theorem localMetricMatrix_bilinear (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (y u v : Model 3) :
    u ⬝ᵥ (localMetricMatrix g α y).mulVec v =
      g.inner ((extChartAt (model 3) α).symm y)
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) u)
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) v) := by
  let x := (extChartAt (model 3) α).symm y
  have he (w : Model 3) : trivFromE (model 3) α x w =
      ∑ i, w i • trivFromE (model 3) α x (localModelBasis i) := by
    have hh := congrArg (trivFromE (model 3) α x) (localModelBasis_sum w)
    simpa only [map_sum, map_smul] using hh.symm
  change _ = g.inner x (trivFromE (model 3) α x u) (trivFromE (model 3) α x v)
  rw [he u, he v]
  simp only [dotProduct, Matrix.mulVec, map_sum, sum_apply, map_smul, smul_apply, smul_eq_mul,
    Finset.mul_sum]
  conv_rhs => rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro i _
  apply Finset.sum_congr rfl
  intro j _
  change u i*(localMetricMatrix g α y i j*v j) = v j*(u i*localMetricMatrix g α y i j)
  ring

/-- The genuine Ricci tensor through the Ricci endomorphism and the metric matrix. -/
theorem localRicci_bilinear (g : SmoothRiemannianMetric (model 3) M) (α : M)
    {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) (u v : Model 3) :
    (localRicciEndomorphism g α y u) ⬝ᵥ (localMetricMatrix g α y).mulVec v =
      ricciTensor g ((extChartAt (model 3) α).symm y)
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) u)
        (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) v) := by
  let x := (extChartAt (model 3) α).symm y
  have hx := (mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α x).mpr
    ((extChartAt (model 3) α).map_target hy)
  have hb := chartLeviCivitaGoodSet_mem_baseSet hx
  rw [localMetricMatrix_bilinear, ← inner_ricciSharp]
  change g.inner x (trivFromE (model 3) α x (trivToE (model 3) α x
    (ricciSharp g x (trivFromE (model 3) α x u)))) _ = _
  rw [trivFromE_trivToE (model 3) α hb]

omit [T2Space M] in
/-- A vector field is recovered from its chart coordinates inside the chart. -/
theorem trivFromE_localVectorCoordinates (α : M) (U : ∀ x : M, TangentSpace (model 3) x)
    {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) :
    trivFromE (model 3) α ((extChartAt (model 3) α).symm y) (localVectorCoordinates α U y) =
      U ((extChartAt (model 3) α).symm y) := by
  have hx := (extChartAt (model 3) α).map_target hy
  have hb := chartLeviCivitaGoodSet_mem_baseSet
    ((mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α _).mpr hx)
  change trivFromE (model 3) α _ (trivToE (model 3) α _ _) = _
  exact trivFromE_trivToE (model 3) α hb _

omit [T2Space M] in
/-- The genuine metric contraction of two fields in chart coordinates. -/
theorem local_inner_coordinates (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (U V : ∀ x : M, TangentSpace (model 3) x)
    {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) :
    g.inner ((extChartAt (model 3) α).symm y) (U ((extChartAt (model 3) α).symm y))
        (V ((extChartAt (model 3) α).symm y)) =
      localVectorCoordinates α U y ⬝ᵥ
        (localMetricMatrix g α y).mulVec (localVectorCoordinates α V y) := by
  rw [localMetricMatrix_bilinear, trivFromE_localVectorCoordinates α U hy,
    trivFromE_localVectorCoordinates α V hy]

/-- The genuine Ricci contraction of two fields in chart coordinates. -/
theorem local_ricci_coordinates (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (U V : ∀ x : M, TangentSpace (model 3) x)
    {y : Model 3} (hy : y ∈ (extChartAt (model 3) α).target) :
    ricciTensor g ((extChartAt (model 3) α).symm y) (U ((extChartAt (model 3) α).symm y))
        (V ((extChartAt (model 3) α).symm y)) =
      localRicciEndomorphism g α y (localVectorCoordinates α U y) ⬝ᵥ
        (localMetricMatrix g α y).mulVec (localVectorCoordinates α V y) := by
  rw [localRicci_bilinear g α hy, trivFromE_localVectorCoordinates α U hy,
    trivFromE_localVectorCoordinates α V hy]

/-- Entrywise convergence of the matrices and convergence of the coordinate vectors
pass to the bilinear contraction. -/
theorem tendsto_dotProduct_mulVec {ι : Type*} {l : Filter ι} {u v : ι → Model 3}
    {m : ι → Matrix (Fin 3) (Fin 3) ℝ} {u₀ v₀ : Model 3} {m₀ : Matrix (Fin 3) (Fin 3) ℝ}
    (hu : Tendsto u l (𝓝 u₀)) (hv : Tendsto v l (𝓝 v₀))
    (hm : ∀ i j, Tendsto (fun n => m n i j) l (𝓝 (m₀ i j))) :
    Tendsto (fun n => u n ⬝ᵥ (m n).mulVec (v n)) l (𝓝 (u₀ ⬝ᵥ m₀.mulVec v₀)) := by
  simp only [dotProduct, Matrix.mulVec]
  refine tendsto_finsetSum _ fun i _ => ?_
  refine ((tendsto_pi_nhds.mp hu) i).mul (tendsto_finsetSum _ fun j _ => ?_)
  exact (hm i j).mul ((tendsto_pi_nhds.mp hv) j)

/-- Uniformly bounded linear maps converging at one vector may be evaluated along a
convergent sequence of vectors. -/
theorem tendsto_bounded_linear_apply {ι : Type*} {l : Filter ι}
    {ρ : ι → Model 3 →L[ℝ] Model 3} {ρ₀ : Model 3 →L[ℝ] Model 3} {u : ι → Model 3}
    {u₀ : Model 3} {S : ℝ} (hb : ∀ᶠ n in l, ‖ρ n‖ ≤ S)
    (hρ : Tendsto (fun n => ρ n u₀) l (𝓝 (ρ₀ u₀))) (hu : Tendsto u l (𝓝 u₀)) :
    Tendsto (fun n => ρ n (u n)) l (𝓝 (ρ₀ u₀)) := by
  have h1 : Tendsto (fun n => ρ n (u n - u₀)) l (𝓝 0) := by
    apply squeeze_zero_norm' (a := fun n => |S| * ‖u n - u₀‖)
    · filter_upwards [hb] with n hn
      exact ((ρ n).le_opNorm _).trans
        (mul_le_mul_of_nonneg_right (hn.trans (le_abs_self S)) (norm_nonneg _))
    · have hh := (tendsto_iff_norm_sub_tendsto_zero.mp hu).const_mul |S|
      simpa only [mul_zero] using hh
  have h2 := h1.add hρ
  simp only [zero_add] at h2
  refine h2.congr fun n => ?_
  rw [map_sub]
  abel

end BryantVerification.VectorTransport
