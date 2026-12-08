import BryantSymmetry.GradientDriftCommutation
import BryantSymmetry.PotentialDifferentialBounds

/-! The covariant derivative of the Ricci tensor of the soliton is `O(u^(-3/2))`.

The bound is the first spatial jet of the universal derivative estimates of the library for
ancient kappa solutions, traced once. It is stated in the Euclidean charts of `r17ThreeMetric`,
where those estimates live. -/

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

omit [SigmaCompactSpace M] in
/-- The covariant derivative of the Ricci tensor is the trace of the covariant derivative of
the curvature tensor, so it is bounded by the number of the vectors of an orthonormal basis
times the norm of the latter. -/
theorem abs_nablaRic_le_of_basis {Idx : Type*} [Fintype Idx] [DecidableEq Idx]
    (G : SmoothRiemannianMetric (𝓡 3) M) (x : M)
    (basis : Module.Basis Idx ℝ (TangentSpace (𝓡 3) x))
    (hON : ∀ i j, G.inner x (basis i) (basis j) = if i = j then (1 : ℝ) else 0)
    (A B C : TangentSpace (𝓡 3) x) :
    |metricNabla0S G (metricRicci G) x (vec3 A B C)| ≤
      (Fintype.card Idx : ℝ) *
        Real.sqrt (normSq0S G x 5 (metricNabla0S G (metricRm04 G) x)) *
        (Real.sqrt (G.inner x A A) * Real.sqrt (G.inner x B B) * Real.sqrt (G.inner x C C)) := by
  classical
  have hinv := metricInverseInBasis_identity_of_orthonormal G basis hON
  have htrace : NablaRicTraceAt basis identityInvMetric
      (metricNabla0S G (metricRm04 G) x) (metricNabla0S G (metricRicci G) x) :=
    levi_civita_covariant_ricci_eq_riemann_trace G basis identityInvMetric hinv
  rw [htrace A B C, sum_identityInvMetric]
  refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
  have hterm : ∀ i : Idx,
      |metricNabla0S G (metricRm04 G) x (vec5 A (basis i) B C (basis i))| ≤
        Real.sqrt (normSq0S G x 5 (metricNabla0S G (metricRm04 G) x)) *
          (Real.sqrt (G.inner x A A) * Real.sqrt (G.inner x B B) *
            Real.sqrt (G.inner x C C)) := by
    intro i
    have habs := abs_apply_le_sqrt_normSq0S G x 5 basis hON
      (metricNabla0S G (metricRm04 G) x) (vec5 A (basis i) B C (basis i))
    have hprod : (∏ a : Fin 5,
        Real.sqrt (G.inner x (vec5 A (basis i) B C (basis i) a)
          (vec5 A (basis i) B C (basis i) a))) =
        Real.sqrt (G.inner x A A) * Real.sqrt (G.inner x B B) *
          Real.sqrt (G.inner x C C) := by
      rw [Fin.prod_univ_five]
      change Real.sqrt (G.inner x A A) * Real.sqrt (G.inner x (basis i) (basis i)) *
        Real.sqrt (G.inner x B B) * Real.sqrt (G.inner x C C) *
        Real.sqrt (G.inner x (basis i) (basis i)) = _
      rw [hON i i, if_pos rfl, Real.sqrt_one]
      ring
    rw [hprod] at habs
    exact habs
  calc ∑ i : Idx, |metricNabla0S G (metricRm04 G) x (vec5 A (basis i) B C (basis i))|
      ≤ ∑ _i : Idx, Real.sqrt (normSq0S G x 5 (metricNabla0S G (metricRm04 G) x)) *
          (Real.sqrt (G.inner x A A) * Real.sqrt (G.inner x B B) *
            Real.sqrt (G.inner x C C)) := Finset.sum_le_sum fun i _ => hterm i
    _ = _ := by
        rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
        ring

/-- The norm of the first covariant derivative of the curvature tensor of the soliton flow is
the first spatial jet norm of the library. -/
theorem steadyPointed_mixed_one_zero (h : SteadyNoncollapsed3 g f kappa) (p : M) (t : ℝ)
    (x : M) :
    mixedCurvatureNorm (steadyPointed h p).S 1 0 t x =
      Real.sqrt (normSq0S ((steadyPointed h p).S.base.metric t) x 5
        (metricNabla0S ((steadyPointed h p).S.base.metric t)
          (metricRm04 ((steadyPointed h p).S.base.metric t)) x)) := rfl

/-- The covariant derivative of the Ricci tensor of the soliton, in the Euclidean charts:
`|∇Ric(A, B, C)| ≤ K R^(3/2) |A| |B| |C|`. -/
theorem steady_three_nablaRic_scalar_bound (h : SteadyNoncollapsed3 g f kappa) :
    ∃ K : ℝ, 0 < K ∧ ∀ (x : M) (A B C : TangentSpace (𝓡 3) x),
      |metricNabla0S (r17ThreeMetric g) (metricRicci (r17ThreeMetric g)) x (vec3 A B C)| ≤
        K * (metricScalarAt g x * Real.sqrt (metricScalarAt g x)) *
          (Real.sqrt ((r17ThreeMetric g).inner x A A) *
            Real.sqrt ((r17ThreeMetric g).inner x B B) *
            Real.sqrt ((r17ThreeMetric g).inner x C C)) := by
  obtain ⟨C₁, hC₁, hjet⟩ := exists_universal_mixed_jet_bound_unconditional 1 0
  refine ⟨3 * C₁, by positivity, fun x A B C => ?_⟩
  obtain ⟨basis, hON⟩ := exists_orthonormal_basis (I := 𝓡 3) (r17ThreeMetric g) x
  have hbase := abs_nablaRic_le_of_basis (r17ThreeMetric g) x basis hON A B C
  have hcard : (Fintype.card (Fin (Module.finrank ℝ (TangentSpace (𝓡 3) x))) : ℝ) = 3 := by
    rw [Fintype.card_fin]
    change ((Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) : ℕ) : ℝ) = 3
    simp
  rw [hcard] at hbase
  have hR : 0 < metricScalarAt g x := steady_scalar_positive h x
  have hmix := hjet kappa (steadyPointed h x) (steady_three_kappa h x) 0 le_rfl x
  have hw : mixedCurvatureWeight 1 0 = 1 + 1 / 2 := by
    simp only [mixedCurvatureWeight]; norm_num
  rw [steadyPointed_scalar, hw, Real.rpow_add hR, Real.rpow_one, ← Real.sqrt_eq_rpow] at hmix
  have hnorm : Real.sqrt (normSq0S (r17ThreeMetric g) x 5
      (metricNabla0S (r17ThreeMetric g) (metricRm04 (r17ThreeMetric g)) x)) ≤
      C₁ * (metricScalarAt g x * Real.sqrt (metricScalarAt g x)) := by
    have he := steadyPointed_mixed_one_zero h x 0 x
    rw [steadyPointed_metric_zero] at he
    rw [← he]
    exact hmix
  have hnn : 0 ≤ Real.sqrt ((r17ThreeMetric g).inner x A A) *
      Real.sqrt ((r17ThreeMetric g).inner x B B) *
      Real.sqrt ((r17ThreeMetric g).inner x C C) := by positivity
  calc |metricNabla0S (r17ThreeMetric g) (metricRicci (r17ThreeMetric g)) x (vec3 A B C)|
      ≤ 3 * Real.sqrt (normSq0S (r17ThreeMetric g) x 5
          (metricNabla0S (r17ThreeMetric g) (metricRm04 (r17ThreeMetric g)) x)) *
        (Real.sqrt ((r17ThreeMetric g).inner x A A) *
          Real.sqrt ((r17ThreeMetric g).inner x B B) *
          Real.sqrt ((r17ThreeMetric g).inner x C C)) := hbase
    _ ≤ 3 * (C₁ * (metricScalarAt g x * Real.sqrt (metricScalarAt g x))) *
        (Real.sqrt ((r17ThreeMetric g).inner x A A) *
          Real.sqrt ((r17ThreeMetric g).inner x B B) *
          Real.sqrt ((r17ThreeMetric g).inner x C C)) :=
        mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hnorm (by norm_num)) hnn
    _ = _ := by ring

end BryantVerification.Roundness
