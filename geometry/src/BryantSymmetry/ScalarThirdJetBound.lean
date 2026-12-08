import BryantSymmetry.RicciNablaTraceRoundness

/-! Third derivatives of the scalar curvature of the soliton, in the Euclidean charts.

The third covariant derivative of the Ricci tensor is `O(R^(5/2))` (the third spatial jet
of the universal derivative estimates of the library), hence so are the third covariant
derivative of the scalar curvature and the differential of the trace of its Hessian. -/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Roundness
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RicciIdentity
open DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

/-- From `q ≤ c² p²` with `p ≥ 0` and `c ≥ 0`: `√q ≤ c p`. -/
theorem sqrt_le_of_le_sq {q c p : ℝ} (hc : 0 ≤ c) (hp : 0 ≤ p) (h : q ≤ c ^ 2 * p ^ 2) :
    Real.sqrt q ≤ c * p := by
  have h1 := Real.sqrt_le_sqrt (h.trans_eq (by ring : c ^ 2 * p ^ 2 = (c * p) ^ 2))
  rwa [Real.sqrt_sq (mul_nonneg hc hp)] at h1

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

private local instance : NeZero (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3))) := ⟨by simp⟩
private local instance : IsManifold (𝓡 3) 1 M := IsManifold.of_le (n := ∞) (by decide)
private local instance : IsManifold (𝓡 3) 2 M := IsManifold.of_le (n := ∞) (by decide)

/-- The differential of the scalar curvature as a field of one-forms. -/
def scalarDu (G : SmoothRiemannianMetric (𝓡 3) M) :
    Tensor0SField (I := 𝓡 3) (M := M) (n := ∞) 1 :=
  duSec (fun y : M => metricScalarAt G y) (metricScalar_smooth G)

/-- The Hessian of the scalar curvature. -/
def scalarHess (G : SmoothRiemannianMetric (𝓡 3) M) :
    Tensor0SField (I := 𝓡 3) (M := M) (n := ∞) 2 :=
  metricNabla0S G (scalarDu G)

/-- The trace of the Hessian of the scalar curvature, as a field of tensors without
slots. -/
def scalarLapField (G : SmoothRiemannianMetric (𝓡 3) M) :
    Tensor0SField (I := 𝓡 3) (M := M) (n := ∞) 0 :=
  metricTraceFirstTwoField G (scalarHess G)

/-- The norm of the third covariant derivative of the curvature tensor of the soliton flow
is the third spatial jet norm of the library. -/
theorem steadyPointed_mixed_three_zero (h : SteadyNoncollapsed3 g f kappa) (p : M) (t : ℝ)
    (x : M) :
    mixedCurvatureNorm (steadyPointed h p).S 3 0 t x =
      Real.sqrt (normSq0S ((steadyPointed h p).S.base.metric t) x 7
        (nablaKRm04Field (steadyPointed h p).S t 3 x)) := rfl

/-- The square of the norm of the third covariant derivative of the Ricci tensor of the
soliton flow is at most `3⁷` times the square of the third jet norm. -/
theorem steadyPointed_nabla3Ric_normSq_le (h : SteadyNoncollapsed3 g f kappa) (p : M) (t : ℝ)
    (x : M) :
    normSq0S ((steadyPointed h p).S.base.metric t) x 5
        (metricNabla0S ((steadyPointed h p).S.base.metric t)
          (metricNabla0S ((steadyPointed h p).S.base.metric t)
            (metricNabla0S ((steadyPointed h p).S.base.metric t)
              (metricRicci ((steadyPointed h p).S.base.metric t)))) x) ≤
      (3 : ℝ) ^ 7 * mixedCurvatureNorm (steadyPointed h p).S 3 0 t x ^ 2 := by
  have hric := ricTower_normSq_le (steadyPointed h p).S t 3 x
  have hn : (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) : ℝ) = 3 := by simp
  rw [hn] at hric
  rw [steadyPointed_mixed_three_zero, Real.sq_sqrt (normSq0S_nonneg _ _ _ _)]
  exact hric

/-- The norm of the third covariant derivative of the Ricci tensor of the soliton, in the
Euclidean charts, is at most `C R² √R`. -/
theorem steady_three_nabla3Ric_norm_bound (h : SteadyNoncollapsed3 g f kappa) :
    ∃ C : ℝ, 0 < C ∧ ∀ x : M,
      Real.sqrt (normSq0S (r17ThreeMetric g) x 5
        (metricNabla0S (r17ThreeMetric g)
          (metricNabla0S (r17ThreeMetric g)
            (metricNabla0S (r17ThreeMetric g) (metricRicci (r17ThreeMetric g)))) x)) ≤
        C * (metricScalarAt g x ^ 2 * Real.sqrt (metricScalarAt g x)) := by
  obtain ⟨C₃, hC₃, hjet⟩ := exists_universal_mixed_jet_bound_unconditional 3 0
  refine ⟨81 * C₃, by positivity, fun x => ?_⟩
  have hR : 0 < metricScalarAt g x := steady_scalar_positive h x
  have hmix := hjet kappa (steadyPointed h x) (steady_three_kappa h x) 0 le_rfl x
  have hw : mixedCurvatureWeight 3 0 = ((2 : ℕ) : ℝ) + 1 / 2 := by
    simp only [mixedCurvatureWeight]; norm_num
  rw [steadyPointed_scalar, hw, Real.rpow_add hR, Real.rpow_natCast,
    ← Real.sqrt_eq_rpow] at hmix
  have hmix0 : 0 ≤ mixedCurvatureNorm (steadyPointed h x).S 3 0 0 x := Real.sqrt_nonneg _
  have hsq := steadyPointed_nabla3Ric_normSq_le h x 0 x
  rw [steadyPointed_metric_zero] at hsq
  have hle : normSq0S (r17ThreeMetric g) x 5
      (metricNabla0S (r17ThreeMetric g)
        (metricNabla0S (r17ThreeMetric g)
          (metricNabla0S (r17ThreeMetric g) (metricRicci (r17ThreeMetric g)))) x) ≤
      (81 : ℝ) ^ 2 * mixedCurvatureNorm (steadyPointed h x).S 3 0 0 x ^ 2 := by
    refine hsq.trans (mul_le_mul_of_nonneg_right (by norm_num) (sq_nonneg _))
  calc _ ≤ 81 * mixedCurvatureNorm (steadyPointed h x).S 3 0 0 x :=
        sqrt_le_of_le_sq (by norm_num) hmix0 hle
    _ ≤ 81 * (C₃ * (metricScalarAt g x ^ 2 * Real.sqrt (metricScalarAt g x))) :=
        mul_le_mul_of_nonneg_left hmix (by norm_num)
    _ = _ := by ring

/-- The third covariant derivative of the scalar curvature of the soliton, in the Euclidean
charts: the norm of `∇(∇dR)` is at most `K R² √R`. -/
theorem steady_three_scalar_third_bound (h : SteadyNoncollapsed3 g f kappa) :
    ∃ K : ℝ, 0 < K ∧ ∀ x : M,
      Real.sqrt (normSq0S (r17ThreeMetric g) x 3
        (metricNabla0S (r17ThreeMetric g) (scalarHess (r17ThreeMetric g)) x)) ≤
        K * (metricScalarAt g x ^ 2 * Real.sqrt (metricScalarAt g x)) := by
  obtain ⟨C, hC, hn3⟩ := steady_three_nabla3Ric_norm_bound h
  refine ⟨27 * C, by positivity, fun x => ?_⟩
  have hR : 0 < metricScalarAt g x := steady_scalar_positive h x
  have hA0 : ∀ y : M, metricTraceFirstTwoField (r17ThreeMetric g)
      (metricRicci (r17ThreeMetric g)) y Fin.elim0 = metricScalarAt (r17ThreeMetric g) y := by
    intro y
    rw [metricTraceFirstTwoField_apply, metricTraceFirstTwo0STensor_apply,
      traceFirstTwo_elim0, metricRicci_apply, metricScalarAt_def]
  have h1 := iterCov_zeroTensor_one_eq_duSec (r17ThreeMetric g)
    (metricTraceFirstTwoField (r17ThreeMetric g) (metricRicci (r17ThreeMetric g)))
    (fun y : M => metricScalarAt (r17ThreeMetric g) y)
    (metricScalar_smooth (r17ThreeMetric g)) hA0
  have h3 : iterCov (r17ThreeMetric g) 0
      (metricTraceFirstTwoField (r17ThreeMetric g) (metricRicci (r17ThreeMetric g))) 3 =
      metricNabla0S (r17ThreeMetric g) (scalarHess (r17ThreeMetric g)) := by
    rw [iterCov_succ, iterCov_succ, h1]
    rfl
  have hb := iterCov_metricTrace_normSq_le (r17ThreeMetric g)
    (metricRicci (r17ThreeMetric g)) 3 x
  have hn : (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) : ℝ) = 3 := by simp
  rw [hn] at hb
  have hb' : normSq0S (r17ThreeMetric g) x 3
      (metricNabla0S (r17ThreeMetric g) (scalarHess (r17ThreeMetric g)) x) ≤
      (3 : ℝ) ^ 5 * normSq0S (r17ThreeMetric g) x 5
        (metricNabla0S (r17ThreeMetric g)
          (metricNabla0S (r17ThreeMetric g)
            (metricNabla0S (r17ThreeMetric g) (metricRicci (r17ThreeMetric g)))) x) := by
    rw [← h3]
    exact hb
  have hq0 := Real.sqrt_nonneg (normSq0S (r17ThreeMetric g) x 5
      (metricNabla0S (r17ThreeMetric g)
        (metricNabla0S (r17ThreeMetric g)
          (metricNabla0S (r17ThreeMetric g) (metricRicci (r17ThreeMetric g)))) x))
  have hle : normSq0S (r17ThreeMetric g) x 3
      (metricNabla0S (r17ThreeMetric g) (scalarHess (r17ThreeMetric g)) x) ≤
      (27 : ℝ) ^ 2 * Real.sqrt (normSq0S (r17ThreeMetric g) x 5
        (metricNabla0S (r17ThreeMetric g)
          (metricNabla0S (r17ThreeMetric g)
            (metricNabla0S (r17ThreeMetric g) (metricRicci (r17ThreeMetric g)))) x)) ^ 2 := by
    rw [Real.sq_sqrt (normSq0S_nonneg _ _ _ _)]
    exact hb'.trans (mul_le_mul_of_nonneg_right (by norm_num) (normSq0S_nonneg _ _ _ _))
  calc _ ≤ 27 * Real.sqrt (normSq0S (r17ThreeMetric g) x 5
        (metricNabla0S (r17ThreeMetric g)
          (metricNabla0S (r17ThreeMetric g)
            (metricNabla0S (r17ThreeMetric g) (metricRicci (r17ThreeMetric g)))) x)) :=
        sqrt_le_of_le_sq (by norm_num) hq0 hle
    _ ≤ 27 * (C * (metricScalarAt g x ^ 2 * Real.sqrt (metricScalarAt g x))) :=
        mul_le_mul_of_nonneg_left (hn3 x) (by norm_num)
    _ = _ := by ring

/-- The differential of the trace of the Hessian of the scalar curvature of the soliton,
in the Euclidean charts: `|d(tr ∇dR)(D)| ≤ K R² √R |D|`. -/
theorem steady_three_scalarLap_nabla_bound (h : SteadyNoncollapsed3 g f kappa) :
    ∃ K : ℝ, 0 < K ∧ ∀ (x : M) (D : TangentSpace (𝓡 3) x),
      |metricNabla0S (r17ThreeMetric g) (scalarLapField (r17ThreeMetric g)) x
          (fun _ : Fin 1 => D)| ≤
        K * (metricScalarAt g x ^ 2 * Real.sqrt (metricScalarAt g x)) *
          Real.sqrt ((r17ThreeMetric g).inner x D D) := by
  obtain ⟨C, hC, hthird⟩ := steady_three_scalar_third_bound h
  refine ⟨6 * C, by positivity, fun x D => ?_⟩
  have hR : 0 < metricScalarAt g x := steady_scalar_positive h x
  have hb := iterCov_metricTrace_normSq_le (r17ThreeMetric g)
    (scalarHess (r17ThreeMetric g)) 1 x
  have hn : (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) : ℝ) = 3 := by simp
  rw [hn] at hb
  have hb' : normSq0S (r17ThreeMetric g) x 1
      (metricNabla0S (r17ThreeMetric g) (scalarLapField (r17ThreeMetric g)) x) ≤
      (3 : ℝ) ^ 3 * normSq0S (r17ThreeMetric g) x 3
        (metricNabla0S (r17ThreeMetric g) (scalarHess (r17ThreeMetric g)) x) := hb
  have hq0 := Real.sqrt_nonneg (normSq0S (r17ThreeMetric g) x 3
      (metricNabla0S (r17ThreeMetric g) (scalarHess (r17ThreeMetric g)) x))
  have hle : normSq0S (r17ThreeMetric g) x 1
      (metricNabla0S (r17ThreeMetric g) (scalarLapField (r17ThreeMetric g)) x) ≤
      (6 : ℝ) ^ 2 * Real.sqrt (normSq0S (r17ThreeMetric g) x 3
        (metricNabla0S (r17ThreeMetric g) (scalarHess (r17ThreeMetric g)) x)) ^ 2 := by
    rw [Real.sq_sqrt (normSq0S_nonneg _ _ _ _)]
    exact hb'.trans (mul_le_mul_of_nonneg_right (by norm_num) (normSq0S_nonneg _ _ _ _))
  have hsqrt : Real.sqrt (normSq0S (r17ThreeMetric g) x 1
      (metricNabla0S (r17ThreeMetric g) (scalarLapField (r17ThreeMetric g)) x)) ≤
      6 * (C * (metricScalarAt g x ^ 2 * Real.sqrt (metricScalarAt g x))) :=
    (sqrt_le_of_le_sq (by norm_num) hq0 hle).trans
      (mul_le_mul_of_nonneg_left (hthird x) (by norm_num))
  obtain ⟨basis, hON⟩ := exists_orthonormal_basis (I := 𝓡 3) (r17ThreeMetric g) x
  have habs := abs_apply_le_sqrt_normSq0S (r17ThreeMetric g) x 1 basis hON
    (metricNabla0S (r17ThreeMetric g) (scalarLapField (r17ThreeMetric g)) x)
    (fun _ : Fin 1 => D)
  rw [Fin.prod_univ_one] at habs
  exact (habs.trans (mul_le_mul_of_nonneg_right hsqrt (Real.sqrt_nonneg _))).trans
    (le_of_eq (by ring))

end BryantVerification.Roundness
