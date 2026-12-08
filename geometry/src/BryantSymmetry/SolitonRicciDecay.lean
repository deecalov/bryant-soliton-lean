import BryantSymmetry.RicciSecondNablaBound
import BryantSymmetry.CurvaturePotentialBounds
import BryantSymmetry.TensorDecayLocal
import DifferentialGeometry.Geometry.Metric.Convergence.Naturality.CrossTensorCovariantDerivative
import DifferentialGeometry.Geometry.Metric.Convergence.CovariantDerivative.Norm.CovariantTwoTensor

/-!
# The Ricci tensor of the soliton decays with weight one in all orders

The accepted derivative estimates of the curvature of the soliton
(`steady_mixed_curvature_potential_bounds`: `|∇^k Rm| ≤ K u^(-1-k/2)` with `u` the shifted
potential) live in the Euclidean charts of `r17ThreeMetric`.  Here they are

* traced to the Ricci tensor in all orders (`steady_three_ricci_jets`, with the bound of the
  library `ricTower_normSq_le` for the covariant derivatives of the Ricci tensor by those of the
  curvature tensor), and
* transported to the charts of the soliton by the identity map, which is an isometry of the two
  structures (`steady_ricci_decay`, with the naturality of the library
  `tensor02CovDerivNormWith_pullbackCross`).

The result is the first input of the weight calculus of Part 83 on the soliton:
`Decay g u univ 1 (metricRicci g)`.
-/

set_option autoImplicit false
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
open BryantVerification.TensorPullback
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

private local instance : NeZero (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3))) := ⟨by simp⟩

/-- The norm of the `k`-th covariant derivative of the curvature tensor of the soliton flow is
the `k`-th spatial jet norm of the library. -/
theorem steadyPointed_mixed_zero (h : SteadyNoncollapsed3 g f kappa) (p : M) (k : ℕ) (t : ℝ)
    (x : M) :
    mixedCurvatureNorm (steadyPointed h p).S k 0 t x =
      Real.sqrt (normSq0S ((steadyPointed h p).S.base.metric t) x (4 + k)
        (nablaKRm04Field (steadyPointed h p).S t k x)) := rfl

/-- **The covariant derivatives of all orders of the Ricci tensor of the soliton, in the
Euclidean charts**: `|∇^k Ric| ≤ K u^(-1-k/2)`. -/
theorem steady_three_ricci_jets (h : SteadyNoncollapsed3 g f kappa) :
    ∃ p : M, (∀ x : M, 1 ≤ shiftedPotential f p x) ∧ ∀ k : ℕ, ∃ K : ℝ, ∀ x : M,
      Real.sqrt (normSq0S (r17ThreeMetric g) x (2 + k)
        (iterCov (I := 𝓡 3) (r17ThreeMetric g) 2 (metricRicci (r17ThreeMetric g)) k x)) ≤
        K * shiftedPotential f p x ^ (-(1 + (k : ℝ) / 2)) := by
  obtain ⟨p, hu, hb⟩ := steady_mixed_curvature_potential_bounds h
  refine ⟨p, hu, fun k => ?_⟩
  obtain ⟨K, _hK, hbound⟩ := hb k 0
  refine ⟨Real.sqrt ((3 : ℝ) ^ ((2 + k) + 2)) * K, fun x => ?_⟩
  have hric := ricTower_normSq_le (steadyPointed h x).S 0 k x
  have hn : (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) : ℝ) = 3 := by simp
  rw [hn, steadyPointed_metric_zero] at hric
  have hmix : mixedCurvatureNorm (steadyPointed h x).S k 0 0 x ≤
      K * shiftedPotential f p x ^ (-(1 + (k : ℝ) / 2 + ((0 : ℕ) : ℝ))) := hbound x
  rw [steadyPointed_mixed_zero, steadyPointed_metric_zero] at hmix
  have he : -(1 + (k : ℝ) / 2 + ((0 : ℕ) : ℝ)) = -(1 + (k : ℝ) / 2) := by simp
  rw [he] at hmix
  have h1 := Real.sqrt_le_sqrt hric
  rw [Real.sqrt_mul (by positivity)] at h1
  change Real.sqrt (normSq0S (r17ThreeMetric g) x (2 + k)
    (ricCovTower (I := 𝓡 3) (r17ThreeMetric g) (r17ThreeMetric g) k x)) ≤ _
  refine h1.trans ?_
  rw [mul_assoc]
  exact mul_le_mul_of_nonneg_left hmix (Real.sqrt_nonneg _)

/-- **The Ricci tensor of the soliton decays with weight one in all orders**, in the charts of
the soliton: `|∇^k Ric| ≤ K u^(-1-k/2)` with `u` a shifted potential, `u ≥ 1`. -/
theorem steady_ricci_decay (h : SteadyNoncollapsed3 g f kappa) :
    ∃ p : M, (∀ x : M, 1 ≤ shiftedPotential f p x) ∧
      Decay g (fun x : M => shiftedPotential f p x) univ 1 (metricRicci g) := by
  obtain ⟨p, hu, hb⟩ := steady_three_ricci_jets h
  refine ⟨p, hu, fun k => ?_⟩
  obtain ⟨K, hK⟩ := hb k
  refine ⟨K, fun x _ => ?_⟩
  obtain ⟨basis, hinv⟩ := exists_identity_basis g x
  obtain ⟨basis3, hinv3⟩ := exists_identity_basis (r17ThreeMetric g) x
  have hcross := tensor02CovDerivNormWith_pullbackCross g g (r17ThreeEquiv M)
    (metricRicci (r17ThreeMetric g)) (metricRicci g)
    (fun y v => metricRicci_cross g (r17ThreeEquiv M) y v) k x
  have h3 := tensor02CovDerivNormWith_eq_iterCov (metricRicci (r17ThreeMetric g))
    (r17ThreeMetric g) k basis3 hinv3
  have h1 := tensor02CovDerivNormWith_eq_iterCov (metricRicci g) g k basis hinv
  have heq : Real.sqrt (normSq0S g x (2 + k)
      (iterCov (I := model 3) g 2 (metricRicci g) k x)) =
      Real.sqrt (normSq0S (r17ThreeMetric g) x (2 + k)
        (iterCov (I := 𝓡 3) (r17ThreeMetric g) 2 (metricRicci (r17ThreeMetric g)) k x)) := by
    rw [← h1, ← h3]
    exact hcross.symm
  rw [heq]
  exact hK x

end BryantVerification.Roundness
