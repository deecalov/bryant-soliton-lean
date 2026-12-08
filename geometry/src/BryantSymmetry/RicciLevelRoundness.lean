import BryantSymmetry.RicciNablaBound
import DifferentialGeometry.Geometry.Curvature.DimensionThree.RicciReaction

/-! The Ricci tensor of the soliton on the tangent planes of the levels of the potential.

For vectors `v, w` orthogonal to the gradient `N` of the potential `F`
`|N|² (Ric(v, w) - (R/2) g(v, w)) = (∇_N Ric)(v, w) - (∇_v Ric)(N, w) - Ric(N, N) g(v, w)`,
by the commutation of the third derivatives of `F` and the formula for the curvature tensor
in dimension three. With `|∇Ric| ≤ K R^(3/2)` this is the pointwise roundness of the Ricci
tensor on the levels, with the rate `u^(-3/2)`. -/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Roundness
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Operator DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.Tensor.RicciIdentity
open DifferentialGeometry.Tensor.RSTensor DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.Killing BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

section Euclidean

attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

private local instance : NeZero (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3))) := ⟨by simp⟩

omit [SigmaCompactSpace M] in
/-- On a steady gradient soliton the antisymmetric part of the covariant derivative of the
Ricci tensor in its first two slots is the curvature tensor with the gradient of the
potential in the last slot. -/
theorem soliton_nablaRic_comm_rm04 {G : SmoothRiemannianMetric (𝓡 3) M}
    {φ : C^∞⟮𝓡 3, M; ℝ⟯} (hs : gradientRicciSoliton G φ 0) (x : M)
    (X Y Z : TangentSpace (𝓡 3) x) :
    metricNabla0S G (metricRicci G) x (vec3 X Y Z) -
        metricNabla0S G (metricRicci G) x (vec3 Y X Z) =
      metricRm04 G x (vec4 X Y Z (gradFun G φ x)) := by
  have hcodazzi := gradientRicciSoliton_nablaRic_comm hs x X Y Z
  have hdu : duSec φ φ.contMDiff x =
      dualToCotangent ((tangentFlatLinearGen G x) (gradFun G φ x)) := by
    change differential1FormFun φ x = _
    exact differential1FormFun_eq_metric_dual_gradientFun G φ x
  rw [hdu] at hcodazzi
  have hLower : Rm04LowersRm13At G x (metricRm13 G x) (metricRm04 G x) :=
    rm04LowersRm13At_of_realizes G (metricCov G) (metricRm13 G) (metricRm04 G)
      (metricCurvatureSections G).rm13Realizes (metricCurvatureSections G).rm04Realizes x
  exact hcodazzi.trans (hLower X Y Z (gradFun G φ x)).symm

omit [SigmaCompactSpace M] in
/-- The curvature tensor in dimension three with one vector `N` in the outer slots and two
vectors orthogonal to it in the inner slots. -/
theorem rm04_normal_tangential (G : SmoothRiemannianMetric (𝓡 3) M) (x : M)
    (N a b : TangentSpace (𝓡 3) x) (ha : G.inner x N a = 0) (hb : G.inner x N b = 0) :
    metricRm04 G x (vec4 N a b N) =
      ricciTensor G x a b * G.inner x N N + ricciTensor G x N N * G.inner x a b -
        metricScalarAt G x / 2 * (G.inner x a b * G.inner x N N) := by
  have hdim : Module.finrank ℝ (TangentSpace (𝓡 3) x) = 3 := by
    change Module.finrank ℝ (EuclideanSpace ℝ (Fin 3)) = 3
    simp
  change metricRm04StandardAt G x N a b N = _
  rw [metricRm04StdAt_eq_ricci3 G x hdim]
  simp only [metricRicciAt_apply_eq_ricciTensor]
  rw [G.symm x a N, ha, hb]
  ring

omit [SigmaCompactSpace M] in
/-- The defect of the Ricci tensor on the plane orthogonal to the gradient of the potential,
through the covariant derivative of the Ricci tensor. -/
theorem soliton_tangential_ricci_identity {G : SmoothRiemannianMetric (𝓡 3) M}
    {φ : C^∞⟮𝓡 3, M; ℝ⟯} (hs : gradientRicciSoliton G φ 0) (x : M)
    (a b : TangentSpace (𝓡 3) x) (ha : G.inner x (gradFun G φ x) a = 0)
    (hb : G.inner x (gradFun G φ x) b = 0) :
    G.inner x (gradFun G φ x) (gradFun G φ x) *
          (ricciTensor G x a b - metricScalarAt G x / 2 * G.inner x a b) +
        ricciTensor G x (gradFun G φ x) (gradFun G φ x) * G.inner x a b =
      metricNabla0S G (metricRicci G) x (vec3 (gradFun G φ x) a b) -
        metricNabla0S G (metricRicci G) x (vec3 a (gradFun G φ x) b) := by
  rw [soliton_nablaRic_comm_rm04 hs x (gradFun G φ x) a b,
    rm04_normal_tangential G x (gradFun G φ x) a b ha hb]
  ring

/-- The same defect for the soliton in the Euclidean charts is `O(R^(3/2))`. -/
theorem steady_three_tangential_defect (h : SteadyNoncollapsed3 g f kappa) :
    ∃ K : ℝ, 0 < K ∧ ∀ (x : M) (a b : TangentSpace (𝓡 3) x),
      (r17ThreeMetric g).inner x (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) a = 0 →
      (r17ThreeMetric g).inner x (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) b = 0 →
      |(r17ThreeMetric g).inner x (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)
            (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) *
          (ricciTensor (r17ThreeMetric g) x a b -
            metricScalarAt (r17ThreeMetric g) x / 2 * (r17ThreeMetric g).inner x a b) +
        ricciTensor (r17ThreeMetric g) x (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)
            (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) *
          (r17ThreeMetric g).inner x a b| ≤
        K * (metricScalarAt g x * Real.sqrt (metricScalarAt g x)) *
          (Real.sqrt ((r17ThreeMetric g).inner x
              (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)
              (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)) *
            Real.sqrt ((r17ThreeMetric g).inner x a a) *
            Real.sqrt ((r17ThreeMetric g).inner x b b)) := by
  obtain ⟨K, hK, hbound⟩ := steady_three_nablaRic_scalar_bound h
  refine ⟨2 * K, by positivity, fun x a b ha hb => ?_⟩
  rw [soliton_tangential_ricci_identity (steady_three_soliton h) x a b ha hb]
  have h1 := hbound x (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) a b
  have h2 := hbound x a (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) b
  refine (abs_sub _ _).trans ?_
  have e : K * (metricScalarAt g x * Real.sqrt (metricScalarAt g x)) *
      (Real.sqrt ((r17ThreeMetric g).inner x a a) *
        Real.sqrt ((r17ThreeMetric g).inner x
          (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)
          (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)) *
        Real.sqrt ((r17ThreeMetric g).inner x b b)) =
      K * (metricScalarAt g x * Real.sqrt (metricScalarAt g x)) *
      (Real.sqrt ((r17ThreeMetric g).inner x
          (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)
          (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)) *
        Real.sqrt ((r17ThreeMetric g).inner x a a) *
        Real.sqrt ((r17ThreeMetric g).inner x b b)) := by ring
  rw [e] at h2
  linarith

omit [SigmaCompactSpace M] in
/-- The metric of the Euclidean charts on the images of two vectors. -/
theorem r17_inner_equiv (x : M) (v w : TangentSpace (model 3) x) :
    (r17ThreeMetric g).inner x (r17EuclideanEquiv v) (r17EuclideanEquiv w) =
      g.inner x v w := by
  rw [r17ThreeMetric_inner, r17EuclideanEquiv.symm_apply_apply,
    r17EuclideanEquiv.symm_apply_apply]

omit [SigmaCompactSpace M] in
/-- The Ricci tensor of the Euclidean charts on the images of two vectors. -/
theorem r17_ricci_equiv (x : M) (v w : TangentSpace (model 3) x) :
    ricciTensor (r17ThreeMetric g) x (r17EuclideanEquiv v) (r17EuclideanEquiv w) =
      ricciTensor g x v w := by
  rw [ricciTensor_cross, r17ThreeEquiv_mfderiv]
  change ricciTensor g x (r17EuclideanEquiv.symm (r17EuclideanEquiv v))
    (r17EuclideanEquiv.symm (r17EuclideanEquiv w)) = _
  rw [r17EuclideanEquiv.symm_apply_apply, r17EuclideanEquiv.symm_apply_apply]

omit [SigmaCompactSpace M] in
/-- The gradient of the potential of the Euclidean charts is the image of minus the gradient
of the paper potential. -/
theorem r17_gradient_equiv (x : M) :
    gradFun (r17ThreeMetric g) (r17ThreePotential f) x =
      r17EuclideanEquiv (-(gradFun g (paperPotential f) x)) := by
  apply r17EuclideanEquiv.symm.injective
  rw [r17Three_gradient, r17EuclideanEquiv.symm_apply_apply, paperPotential_gradient, neg_neg]

/-- The defect of the Ricci tensor on the tangent planes of the levels, in the charts of the
soliton: for `v, w` orthogonal to `N = ∇F`
`| |N|² (Ric(v, w) - (R/2) g(v, w)) + Ric(N, N) g(v, w) | ≤ K R^(3/2) |N| |v| |w|`. -/
theorem steady_tangential_defect (h : SteadyNoncollapsed3 g f kappa) :
    ∃ K : ℝ, 0 < K ∧ ∀ (x : M) (v w : TangentSpace (model 3) x),
      g.inner x (gradFun g (paperPotential f) x) v = 0 →
      g.inner x (gradFun g (paperPotential f) x) w = 0 →
      |g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) *
          (ricciTensor g x v w - metricScalarAt g x / 2 * g.inner x v w) +
        ricciTensor g x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) *
          g.inner x v w| ≤
        K * (metricScalarAt g x * Real.sqrt (metricScalarAt g x)) *
          (Real.sqrt (g.inner x (gradFun g (paperPotential f) x)
              (gradFun g (paperPotential f) x)) *
            Real.sqrt (g.inner x v v) * Real.sqrt (g.inner x w w)) := by
  obtain ⟨K, hK, hbound⟩ := steady_three_tangential_defect h
  refine ⟨K, hK, fun x v w hv hw => ?_⟩
  have hb := hbound x (r17EuclideanEquiv v) (r17EuclideanEquiv w)
  rw [r17_gradient_equiv] at hb
  simp only [r17_inner_equiv, r17_ricci_equiv, r17ThreeMetric_scalar, map_neg, neg_apply,
    neg_neg, neg_eq_zero] at hb
  exact hb hv hw

end Euclidean

end BryantVerification.Roundness
