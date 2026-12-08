import BryantSymmetry.VectorEnergySpace
import BryantSymmetry.LocalDriftCompactness

/-! Pointwise bounds needed to realize the connection-energy completion in local H1. -/
noncomputable section
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators Matrix

namespace BryantVerification.VectorTransport
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Operator
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
set_option maxHeartbeats 1600000

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
local notation "E" => Model 3
private local instance : NeZero (Module.finrank ℝ E) := ⟨by simp [Model]⟩

omit [T2Space M] in
/-- The Hilbert--Schmidt energy controls the derivative in every tangent direction. -/
theorem vector_directional_energy_le (g : SmoothRiemannianMetric (model 3) M)
    (W : SmoothVectorField M) (x : M) (X : TangentSpace (model 3) x) :
    g.inner x ((LeviCivita g) W x X) ((LeviCivita g) W x X) ≤
      g.inner x X X * frobeniusSqGradVector g W x := by
  let e := fun i : Fin (Module.finrank ℝ E) => smoothOrthoFrame g x i x
  have he : ∀ i j, g.inner x (e i) (e j) = if i = j then (1 : ℝ) else 0 :=
    smoothOrthoFrame_orthonormal_at_center g x
  have hexp : X = ∑ i, g.inner x X (e i) • e i := by
    refine SmoothRiemannianMetric.eq_of_inner_eq g (fun Z => ?_)
    rw [g_inner_eq_orthonormal_parseval_sum g x X Z e he, map_sum]
    simp only [sum_apply, map_smul, smul_apply, smul_eq_mul]
  let A := (LeviCivita g) W x
  let Y := A X
  have hXY : g.inner x Y Y = ∑ i, g.inner x X (e i) * g.inner x (A (e i)) Y := by
    change g.inner x (A X) Y = _
    conv_lhs => rw [hexp, map_sum]
    simp only [map_smul, map_sum, sum_apply, smul_apply, smul_eq_mul]
  have hc : (∑ i, g.inner x X (e i) ^ 2) = g.inner x X X := by
    simpa only [pow_two, fun i => g.symm x (e i) X] using
      (g_inner_eq_orthonormal_parseval_sum g x X X e he).symm
  have hd : (∑ i, g.inner x (A (e i)) Y ^ 2) ≤
      frobeniusSqGradVector g W x * g.inner x Y Y := by
    change (∑ i, g.inner x (A (e i)) Y ^ 2) ≤
      (∑ i, g.inner x (A (e i)) (A (e i))) * g.inner x Y Y
    rw [Finset.sum_mul]
    exact Finset.sum_le_sum fun i _ =>
      DifferentialGeometry.Analysis.Laplacian.metric_inner_cauchy_schwarz_sq g x (A (e i)) Y
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ
    (fun i => g.inner x X (e i)) (fun i => g.inner x (A (e i)) Y)
  rw [← hXY, hc] at hcs
  have hbound := hcs.trans (mul_le_mul_of_nonneg_left hd (metric_inner_self_nonneg g x X))
  have hY := metric_inner_self_nonneg g x Y
  have hD : 0 ≤ frobeniusSqGradVector g W x :=
    Finset.sum_nonneg fun _ _ => metric_inner_self_nonneg g x _
  by_cases hz : g.inner x Y Y = 0
  · change g.inner x Y Y ≤ _
    rw [hz]
    exact mul_nonneg (metric_inner_self_nonneg g x X) hD
  · have hp : 0 < g.inner x Y Y := lt_of_le_of_ne hY (Ne.symm hz)
    change g.inner x Y Y ≤ _
    apply le_of_mul_le_mul_right (b := g.inner x Y Y) ?_ hp
    nlinarith only [hbound]

/-- Uniform comparison with the metric for the coordinates of an arbitrary fiber value. -/
theorem localVectorCoordinates_norm_sq_le (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (σ : ∀ x : M, TangentSpace (model 3) x) {y : E}
    (hy : y ∈ (extChartAt (model 3) α).target) {A : ℝ} (hA : 0 < A)
    (hg : ∀ i j, |localMetricMatrix g α y i j| ≤ A)
    (hi : ∀ i j, |(localMetricMatrix g α y)⁻¹ i j| ≤ A) :
    ‖localVectorCoordinates α σ y‖ ^ 2 ≤ 9 * A *
      g.inner ((extChartAt (model 3) α).symm y)
        (σ ((extChartAt (model 3) α).symm y)) (σ ((extChartAt (model 3) α).symm y)) := by
  let x := (extChartAt (model 3) α).symm y
  obtain ⟨W, hW⟩ := ContMDiffSection.exists_eq_at (I := model 3) (F := E)
    (V := TangentSpace (model 3)) (n := (⊤ : ℕ∞)) x (σ x)
  have hcoord : localVectorCoordinates α W y = localVectorCoordinates α σ y :=
    congrArg (trivToE (model 3) α x) hW
  have hN := metric_inner_self_nonneg g x (σ x)
  have hn : ‖localVectorCoordinates α σ y‖ ≤ Real.sqrt (9 * A * g.inner x (σ x) (σ x)) := by
    apply (pi_norm_le_iff_of_nonneg (Real.sqrt_nonneg _)).mpr
    intro k
    rw [Real.norm_eq_abs, ← hcoord]
    exact localVectorCoordinates_bound g α (EuclideanSpace.basisFun (Fin 3) ℝ) W hy hA hN
      hg hi (by change g.inner x (W x) (W x) ≤ _; rw [hW]) k
  nlinarith [Real.sq_sqrt (show 0 ≤ 9 * A * g.inner x (σ x) (σ x) by positivity),
    norm_nonneg (localVectorCoordinates α σ y)]

omit [T2Space M] in
theorem localCoordinateFrame_metric_le (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (y v : E) {A : ℝ} (hA : 0 ≤ A)
    (hg : ∀ i j, |localMetricMatrix g α y i j| ≤ A) :
    g.inner ((extChartAt (model 3) α).symm y)
      (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) v)
      (trivFromE (model 3) α ((extChartAt (model 3) α).symm y) v) ≤ 9 * A * ‖v‖ ^ 2 := by
  rw [← localMetricMatrix_quadratic]
  simp only [dotProduct, Matrix.mulVec, Pi.star_apply, star_trivial, Finset.mul_sum]
  calc
    _ ≤ ∑ i : Fin 3, ∑ j : Fin 3, A * ‖v‖ ^ 2 := by
      apply Finset.sum_le_sum
      intro i _
      apply Finset.sum_le_sum
      intro j _
      calc
        _ ≤ |v i * (localMetricMatrix g α y i j * v j)| := le_abs_self _
        _ = |v i| * (|localMetricMatrix g α y i j| * |v j|) := by rw [abs_mul, abs_mul]
        _ ≤ ‖v‖ * (A * ‖v‖) := mul_le_mul
          (by simpa only [Real.norm_eq_abs] using norm_le_pi_norm v i)
          (mul_le_mul (hg i j) (by simpa only [Real.norm_eq_abs] using norm_le_pi_norm v j)
            (abs_nonneg _) hA)
          (mul_nonneg (abs_nonneg _) (abs_nonneg _)) (norm_nonneg _)
        _ = A * ‖v‖ ^ 2 := by ring
    _ = _ := by simp; ring

/-- The ordinary chart derivative is controlled by the genuine connection energy and mass. -/
theorem localVectorCoordinates_fderiv_sq_le (g : SmoothRiemannianMetric (model 3) M) (α : M)
    (W : SmoothVectorField M) {y : E} (hy : y ∈ (extChartAt (model 3) α).target)
    {A : ℝ} (hA : 0 < A) (hg : ∀ i j, |localMetricMatrix g α y i j| ≤ A)
    (hi : ∀ i j, |(localMetricMatrix g α y)⁻¹ i j| ≤ A)
    (hΓ : ‖localConnectionForm g α y‖ ≤ A) (v : E) :
    ‖fderiv ℝ (localVectorCoordinates α W) y v‖ ^ 2 ≤
      162 * A ^ 2 * ‖v‖ ^ 2 * frobeniusSqGradVector g W ((extChartAt (model 3) α).symm y) +
      18 * A ^ 3 * ‖v‖ ^ 2 * g.inner ((extChartAt (model 3) α).symm y)
        (W ((extChartAt (model 3) α).symm y)) (W ((extChartAt (model 3) α).symm y)) := by
  let x := (extChartAt (model 3) α).symm y
  let X := trivFromE (model 3) α x v
  let σ : ∀ z : M, TangentSpace (model 3) z := fun z =>
    (LeviCivita g) W z (trivFromE (model 3) α z v)
  let w := localVectorCoordinates α W y
  let Z := localVectorCoordinates α σ y
  let B := localConnectionForm g α y v w
  have hD : 0 ≤ frobeniusSqGradVector g W x :=
    Finset.sum_nonneg fun _ _ => metric_inner_self_nonneg g x _
  have hN : 0 ≤ g.inner x (W x) (W x) := metric_inner_self_nonneg g x _
  have hZ := localVectorCoordinates_norm_sq_le g α σ hy hA hg hi
  have hdir := vector_directional_energy_le g W x X
  have hX := localCoordinateFrame_metric_le g α y v hA.le hg
  have hZX : ‖Z‖ ^ 2 ≤ 81 * A ^ 2 * ‖v‖ ^ 2 * frobeniusSqGradVector g W x := by
    have h0 := mul_le_mul_of_nonneg_right hX hD
    have h1 := mul_le_mul_of_nonneg_left (hdir.trans h0) (by positivity : 0 ≤ 9 * A)
    change ‖Z‖ ^ 2 ≤ 9 * A * g.inner x ((LeviCivita g) W x X) ((LeviCivita g) W x X) at hZ
    nlinarith only [hZ, h1]
  have hw := localVectorCoordinates_norm_sq_le g α W hy hA hg hi
  have hB : ‖B‖ ≤ A * ‖v‖ * ‖w‖ := by
    calc
      _ ≤ ‖localConnectionForm g α y v‖ * ‖w‖ := (localConnectionForm g α y v).le_opNorm w
      _ ≤ (‖localConnectionForm g α y‖ * ‖v‖) * ‖w‖ :=
        mul_le_mul_of_nonneg_right ((localConnectionForm g α y).le_opNorm v) (norm_nonneg _)
      _ ≤ _ := mul_le_mul_of_nonneg_right
        (mul_le_mul_of_nonneg_right hΓ (norm_nonneg _)) (norm_nonneg _)
  have hBsq := (sq_le_sq₀ (norm_nonneg B) (by positivity : 0 ≤ A * ‖v‖ * ‖w‖)).mpr hB
  have hBnorm : ‖B‖ ^ 2 ≤ 9 * A ^ 3 * ‖v‖ ^ 2 * g.inner x (W x) (W x) := by
    have ht := mul_le_mul_of_nonneg_left hw (by positivity : 0 ≤ A ^ 2 * ‖v‖ ^ 2)
    change ‖w‖ ^ 2 ≤ _ at hw
    nlinarith only [hBsq, ht]
  have hx := (mem_chartLeviCivitaGoodSet_iff_mem_extChartAt_source (I := model 3) α x).mpr
    ((extChartAt (model 3) α).map_target hy)
  have hc := local_leviCivita_coordinates g α W hx W.mdifferentiableAt X
  rw [(extChartAt (model 3) α).right_inv hy,
    trivToE_trivFromE (model 3) α (chartLeviCivitaGoodSet_mem_baseSet hx)] at hc
  have he : fderiv ℝ (localVectorCoordinates α W) y v = Z - B := by
    change Z = fderiv ℝ (localVectorCoordinates α W) y v + B at hc
    exact eq_sub_of_add_eq hc.symm
  have hn : ‖fderiv ℝ (localVectorCoordinates α W) y v‖ ≤ ‖Z‖ + ‖B‖ := by
    rw [he]
    exact norm_sub_le _ _
  have hnsq := (sq_le_sq₀ (norm_nonneg _) (add_nonneg (norm_nonneg _) (norm_nonneg _))).mpr hn
  change ‖fderiv ℝ (localVectorCoordinates α W) y v‖ ^ 2 ≤
    162 * A ^ 2 * ‖v‖ ^ 2 * frobeniusSqGradVector g W x +
      18 * A ^ 3 * ‖v‖ ^ 2 * g.inner x (W x) (W x)
  nlinarith only [hnsq, hZX, hBnorm, sq_nonneg (‖Z‖ - ‖B‖)]

end BryantVerification.VectorTransport
