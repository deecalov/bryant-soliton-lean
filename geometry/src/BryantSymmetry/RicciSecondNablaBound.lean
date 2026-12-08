import BryantSymmetry.RicciNablaBound
import DifferentialGeometry.Geometry.Flow.RicciFlow.Compactness.Bounds.Ricci.Trace

/-! The second covariant derivative of the Ricci tensor of the soliton is `O(R²)`.

The second spatial jet of the universal derivative estimates of the library for ancient
kappa solutions, through the bound of the library for the covariant derivatives of the
Ricci tensor by those of the curvature tensor. Stated in the Euclidean charts of
`r17ThreeMetric`. -/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Roundness
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.Killing BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

private local instance : NeZero (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3))) := ⟨by simp⟩

/-- The norm of the second covariant derivative of the curvature tensor of the soliton flow
is the second spatial jet norm of the library. -/
theorem steadyPointed_mixed_two_zero (h : SteadyNoncollapsed3 g f kappa) (p : M) (t : ℝ)
    (x : M) :
    mixedCurvatureNorm (steadyPointed h p).S 2 0 t x =
      Real.sqrt (normSq0S ((steadyPointed h p).S.base.metric t) x 6
        (nablaKRm04Field (steadyPointed h p).S t 2 x)) := rfl

/-- The square of the norm of the second covariant derivative of the Ricci tensor of the
soliton flow is at most `3⁶` times the square of the second jet norm. -/
theorem steadyPointed_nabla2Ric_normSq_le (h : SteadyNoncollapsed3 g f kappa) (p : M) (t : ℝ)
    (x : M) :
    normSq0S ((steadyPointed h p).S.base.metric t) x 4
        (metricNabla0S ((steadyPointed h p).S.base.metric t)
          (metricNabla0S ((steadyPointed h p).S.base.metric t)
            (metricRicci ((steadyPointed h p).S.base.metric t))) x) ≤
      (3 : ℝ) ^ 6 * mixedCurvatureNorm (steadyPointed h p).S 2 0 t x ^ 2 := by
  have hric := ricTower_normSq_le (steadyPointed h p).S t 2 x
  have hn : (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) : ℝ) = 3 := by simp
  rw [hn] at hric
  rw [steadyPointed_mixed_two_zero, Real.sq_sqrt (normSq0S_nonneg _ _ _ _)]
  exact hric

/-- The second covariant derivative of the Ricci tensor of the soliton, in the Euclidean
charts: `|∇²Ric(A, B, C, D)| ≤ K R² |A| |B| |C| |D|`. -/
theorem steady_three_nabla2Ric_scalar_bound (h : SteadyNoncollapsed3 g f kappa) :
    ∃ K : ℝ, 0 < K ∧ ∀ (x : M) (A B C D : TangentSpace (𝓡 3) x),
      |metricNabla0S (r17ThreeMetric g)
          (metricNabla0S (r17ThreeMetric g) (metricRicci (r17ThreeMetric g))) x
          (vec4 A B C D)| ≤
        K * metricScalarAt g x ^ 2 *
          (Real.sqrt ((r17ThreeMetric g).inner x A A) *
            Real.sqrt ((r17ThreeMetric g).inner x B B) *
            Real.sqrt ((r17ThreeMetric g).inner x C C) *
            Real.sqrt ((r17ThreeMetric g).inner x D D)) := by
  obtain ⟨C₂, hC₂, hjet⟩ := exists_universal_mixed_jet_bound_unconditional 2 0
  refine ⟨27 * C₂, by positivity, fun x A B C D => ?_⟩
  obtain ⟨basis, hON⟩ := exists_orthonormal_basis (I := 𝓡 3) (r17ThreeMetric g) x
  have hR : 0 < metricScalarAt g x := steady_scalar_positive h x
  have hmix := hjet kappa (steadyPointed h x) (steady_three_kappa h x) 0 le_rfl x
  have hw : mixedCurvatureWeight 2 0 = ((2 : ℕ) : ℝ) := by
    simp only [mixedCurvatureWeight]; norm_num
  rw [steadyPointed_scalar, hw, Real.rpow_natCast] at hmix
  have hmix0 : 0 ≤ mixedCurvatureNorm (steadyPointed h x).S 2 0 0 x := Real.sqrt_nonneg _
  have hsq := steadyPointed_nabla2Ric_normSq_le h x 0 x
  rw [steadyPointed_metric_zero] at hsq
  have hnorm : Real.sqrt (normSq0S (r17ThreeMetric g) x 4
      (metricNabla0S (r17ThreeMetric g)
        (metricNabla0S (r17ThreeMetric g) (metricRicci (r17ThreeMetric g))) x)) ≤
      27 * (C₂ * metricScalarAt g x ^ 2) := by
    have h27 : (3 : ℝ) ^ 6 * mixedCurvatureNorm (steadyPointed h x).S 2 0 0 x ^ 2 =
        (27 * mixedCurvatureNorm (steadyPointed h x).S 2 0 0 x) ^ 2 := by ring
    rw [h27] at hsq
    have h1 := Real.sqrt_le_sqrt hsq
    rw [Real.sqrt_sq (by positivity)] at h1
    exact h1.trans (mul_le_mul_of_nonneg_left hmix (by norm_num))
  have habs := abs_apply_le_sqrt_normSq0S (r17ThreeMetric g) x 4 basis hON
    (metricNabla0S (r17ThreeMetric g)
      (metricNabla0S (r17ThreeMetric g) (metricRicci (r17ThreeMetric g))) x) (vec4 A B C D)
  have hprod : (∏ a : Fin 4,
      Real.sqrt ((r17ThreeMetric g).inner x (vec4 A B C D a) (vec4 A B C D a))) =
      Real.sqrt ((r17ThreeMetric g).inner x A A) *
        Real.sqrt ((r17ThreeMetric g).inner x B B) *
        Real.sqrt ((r17ThreeMetric g).inner x C C) *
        Real.sqrt ((r17ThreeMetric g).inner x D D) := by
    rw [Fin.prod_univ_four]
    rfl
  rw [hprod] at habs
  have hnn : 0 ≤ Real.sqrt ((r17ThreeMetric g).inner x A A) *
      Real.sqrt ((r17ThreeMetric g).inner x B B) *
      Real.sqrt ((r17ThreeMetric g).inner x C C) *
      Real.sqrt ((r17ThreeMetric g).inner x D D) := by positivity
  calc _ ≤ Real.sqrt (normSq0S (r17ThreeMetric g) x 4
        (metricNabla0S (r17ThreeMetric g)
          (metricNabla0S (r17ThreeMetric g) (metricRicci (r17ThreeMetric g))) x)) *
        (Real.sqrt ((r17ThreeMetric g).inner x A A) *
          Real.sqrt ((r17ThreeMetric g).inner x B B) *
          Real.sqrt ((r17ThreeMetric g).inner x C C) *
          Real.sqrt ((r17ThreeMetric g).inner x D D)) := habs
    _ ≤ 27 * (C₂ * metricScalarAt g x ^ 2) *
        (Real.sqrt ((r17ThreeMetric g).inner x A A) *
          Real.sqrt ((r17ThreeMetric g).inner x B B) *
          Real.sqrt ((r17ThreeMetric g).inner x C C) *
          Real.sqrt ((r17ThreeMetric g).inner x D D)) :=
      mul_le_mul_of_nonneg_right hnorm hnn
    _ = _ := by ring

end BryantVerification.Roundness
