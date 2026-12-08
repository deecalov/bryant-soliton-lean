import BryantSymmetry.PotentialBasics
import DifferentialGeometry.Geometry.Compactness.CheegerGromov.Pointed.Convergence.InverseCapture
import DifferentialGeometry.Geometry.Compactness.CheegerGromov.Pointed.Convergence.Scalar
import DifferentialGeometry.Geometry.Flow.RicciFlow.Perelman.KappaSolutions.TerminalNormalizedCylinder
import DifferentialGeometry.Geometry.Comparison.HopfRinow.Proper

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology ENNReal
set_option backward.isDefEq.respectTransparency false

namespace BryantVerification.Symmetry
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow.Perelman.CanonicalNeighborhood
open DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.EternalFlow

attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

theorem normalized_cylinder_scalar
    {N : Type*} [TopologicalSpace N] [ChartedSpace (EuclideanSpace ℝ (Fin 3)) N]
    [IsManifold (𝓡 3) ∞ N] [T2Space N]
    (g : ℝ → SmoothRiemannianMetric (𝓡 3) N)
    (e : SpatialNeckCylinder ≃ₘ⟮SpatialNeckCylinderModel, 𝓡 3⟯ N)
    (he : ∀ s : ℝ, ∀ hs : s ≤ 0, Diffeomorph.pullbackMetricCross (g s) e =
      scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num)))
    (s : ℝ) (hs : s ≤ 0) (y : N) :
    metricScalarAt (g s) y = 1 / (1 - s) := by
  have hproduct := scalarOneShrinkingCylinderMetric_inner s (hs.trans_lt (by norm_num))
  have hscalar := metricScalarAt_roundCylinder_of_inner_eq
    (scalarOneShrinkingCylinderMetric s (hs.trans_lt (by norm_num)))
    (2 * (1 - s)) (by linarith) hproduct (e.symm y)
  have hpull := metricScalar_cross (g s) e (e.symm y)
  rw [he s hs, e.apply_symm_apply] at hpull
  rw [← hpull, hscalar]
  have hn : 1 - s ≠ 0 := by linarith
  field_simp

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}

attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2
attribute [local instance] PointedRiemannianManifold.topology PointedRiemannianManifold.charted
  PointedRiemannianManifold.smooth PointedRiemannianManifold.t2
  PointedRiemannianManifold.sigmaCompact

theorem steady_three_gradient_bounded (h : SteadyNoncollapsed3 g f kappa) (p : M) :
    ∃ B : ℝ, 0 < B ∧ ∀ x : M,
      Real.sqrt ((r17ThreeMetric g).inner x
        (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)
        (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)) ≤ B := by
  let _ : ConnectedSpace M := h.connected
  obtain ⟨C, hid⟩ := gradientRicciSoliton_hamilton_constant (steady_three_soliton h)
  have hid' (x : M) : metricScalarAt (r17ThreeMetric g) x +
      (r17ThreeMetric g).inner x (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)
        (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) = C := by
    simpa only [zero_mul, sub_zero] using hid x
  have hn : ∀ x : M, 0 ≤ (r17ThreeMetric g).inner x
      (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)
      (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) := by
    intro x
    rcases eq_or_ne (gradFun (r17ThreeMetric g) (r17ThreePotential f) x) 0 with hz | hz
    · rw [hz]; simp
    · exact ((r17ThreeMetric g).pos x _ hz).le
  have hp (x : M) : 0 < metricScalarAt (r17ThreeMetric g) x := by
    rw [r17ThreeMetric_scalar]; exact steady_scalar_positive h x
  have hC : 0 < C := by linarith [hid' p, hn p, hp p]
  refine ⟨Real.sqrt C, Real.sqrt_pos.mpr hC, fun x => ?_⟩
  apply Real.sqrt_le_sqrt
  linarith [hid' x, hp x]

theorem steady_normalized_shift_edist_le (h : SteadyNoncollapsed3 g f kappa)
    (p : M) (x : ℕ → M) {B eps : ℝ} (hB : 0 ≤ B) (heps : 0 < eps)
    (hgrad : ∀ y : M, Real.sqrt ((r17ThreeMetric g).inner y
      (gradFun (r17ThreeMetric g) (r17ThreePotential f) y)
      (gradFun (r17ThreeMetric g) (r17ThreePotential f) y)) ≤ B)
    (hlower : ∀ i, eps ≤ (steadyPointed h p).S.scalar 0 (x i)) (i : ℕ) :
    riemannianEDistOf (((steadyNormalizedSeq h p x).atZero (I := 𝓡 3)).obj i).metric
      (x i) ((r17ThreeFlow h).phi (-1 / (steadyPointed h p).S.scalar 0 (x i)) (x i)) ≤
        ENNReal.ofReal (B / Real.sqrt eps) := by
  let Q := (steadyPointed h p).S.scalar 0 (x i)
  have hQ : 0 < Q := steadyPointed_scalar_pos h p (x i)
  have hsQ : 0 < Real.sqrt Q := Real.sqrt_pos.mpr hQ
  have hsE : 0 < Real.sqrt eps := Real.sqrt_pos.mpr heps
  have ht : edist (0 : ℝ) (-1 / Q) = ENNReal.ofReal (1 / Q) := by
    rw [edist_dist, Real.dist_eq]
    congr 1
    simp only [zero_sub, neg_div, neg_neg, abs_of_pos (one_div_pos.mpr hQ)]
  have hspeed := (r17ThreeFlow h).phi_edist_bound hB hgrad (x i) 0 (-1 / Q)
  rw [(r17ThreeFlow h).phi_zero] at hspeed
  change riemannianEDistOf (r17ThreeMetric g) (x i) _ ≤ _ at hspeed
  rw [ht] at hspeed
  rw [steadyNormalizedSeq_metric_zero, edistOf_scale]
  change ENNReal.ofReal (Real.sqrt Q) * _ ≤ _
  refine le_trans (mul_le_mul_of_nonneg_left hspeed (by positivity)) ?_
  have halg : Real.sqrt Q * (B * (1 / Q)) = B / Real.sqrt Q := by
    have hsq := Real.sq_sqrt hQ.le
    field_simp [hsQ.ne', hQ.ne']
    nlinarith
  calc ENNReal.ofReal (Real.sqrt Q) * (ENNReal.ofReal B * ENNReal.ofReal (1 / Q))
      = ENNReal.ofReal (Real.sqrt Q * (B * (1 / Q))) := by
        rw [ENNReal.ofReal_mul (Real.sqrt_nonneg Q), ENNReal.ofReal_mul hB]
    _ = ENNReal.ofReal (B / Real.sqrt Q) := congrArg ENNReal.ofReal halg
    _ ≤ ENNReal.ofReal (B / Real.sqrt eps) := ENNReal.ofReal_le_ofReal
      (div_le_div_of_nonneg_left hB hsE (Real.sqrt_le_sqrt (hlower i)))

end BryantVerification.Symmetry
