import BryantSymmetry.VectorSublevelEstimate
import DifferentialGeometry.Geometry.Metric.Coordinates.InnerExpansion

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1200000

namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Riemannian
open DifferentialGeometry.Analysis.Laplacian
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3, M; ℝ⟯)

/-- The actual metric norm, rather than the background chart norm. -/
def metricFieldNorm (V : SmoothVectorField M) (x : M) : ℝ :=
  Real.sqrt (g.inner x (V x) (V x))

/-- A fixed regular point fixes the coefficient of the homogeneous axial field.
The gauge is deliberately not imposed at the tip, where grad F vanishes. -/
def gradientGaugeCoefficient (q : M) (V : SmoothVectorField M) : ℝ :=
  g.inner q (V q) (potentialGradientSection g f q) /
    g.inner q (potentialGradientSection g f q) (potentialGradientSection g f q)

def gradientGaugeNormalize (q : M) (V : SmoothVectorField M) : SmoothVectorField M :=
  V - gradientGaugeCoefficient g f q V • potentialGradientSection g f

omit [T2Space M] in
theorem gradientGaugeNormalize_orthogonal (q : M)
    (hq : 0 < g.inner q (potentialGradientSection g f q) (potentialGradientSection g f q))
    (V : SmoothVectorField M) :
    g.inner q (gradientGaugeNormalize g f q V q) (potentialGradientSection g f q) = 0 := by
  change g.inner q (V q - gradientGaugeCoefficient g f q V • potentialGradientSection g f q)
    (potentialGradientSection g f q) = 0
  simp only [map_sub, sub_apply, map_smul, smul_apply, smul_eq_mul]
  dsimp [gradientGaugeCoefficient]
  field_simp
  ring

omit [T2Space M] in
theorem gradientGaugeCoefficient_shift (q : M)
    (hq : 0 < g.inner q (potentialGradientSection g f q) (potentialGradientSection g f q))
    (V : SmoothVectorField M) (a : ℝ) :
    gradientGaugeCoefficient g f q (V + a • potentialGradientSection g f) =
      gradientGaugeCoefficient g f q V + a := by
  change (g.inner q (V q + a • potentialGradientSection g f q)
    (potentialGradientSection g f q) / _) = _
  simp only [map_add, add_apply, map_smul, smul_apply, smul_eq_mul]
  dsimp [gradientGaugeCoefficient]
  field_simp

omit [T2Space M] in
theorem gradientGaugeNormalize_shift (q : M)
    (hq : 0 < g.inner q (potentialGradientSection g f q) (potentialGradientSection g f q))
    (V : SmoothVectorField M) (a : ℝ) :
    gradientGaugeNormalize g f q (V + a • potentialGradientSection g f) =
      gradientGaugeNormalize g f q V := by
  unfold gradientGaugeNormalize
  rw [gradientGaugeCoefficient_shift g f q hq]
  module

theorem vectorDrift_sub_potentialGradient
    (hs : gradientRicciSoliton g f 0) (V : SmoothVectorField M) (a : ℝ) (x : M) :
    vectorDrift g f (V - a • potentialGradientSection g f) x = vectorDrift g f V x := by
  have hh := congrFun ((vectorDriftLinearMap g f).map_sub V
    (a • potentialGradientSection g f)) x
  have hm := congrFun ((vectorDriftLinearMap g f).map_smul
    a (potentialGradientSection g f)) x
  change vectorDrift g f (a • potentialGradientSection g f) x =
    a • vectorDrift g f (potentialGradientSection g f) x at hm
  change vectorDrift g f (V - a • potentialGradientSection g f) x =
    vectorDrift g f V x - vectorDrift g f
      (a • potentialGradientSection g f) x at hh
  rw [hh, hm, vectorDrift_potentialGradient hs, smul_zero, sub_zero]

theorem gradientGaugeNormalize_preserves_source
    (hs : gradientRicciSoliton g f 0) (q : M) (V : SmoothVectorField M) (x : M) :
    vectorDrift g f (gradientGaugeNormalize g f q V) x = vectorDrift g f V x :=
  vectorDrift_sub_potentialGradient g f hs V (gradientGaugeCoefficient g f q V) x

omit [T2Space M] in
/-- The coefficient in the fixed-point gauge is controlled by the error in any
other axial gauge. This is the quantitative step preventing arbitrary shifts. -/
theorem gradientGaugeCoefficient_comparison (q : M)
    (hq : 0 < g.inner q (potentialGradientSection g f q) (potentialGradientSection g f q))
    (V : SmoothVectorField M) (a : ℝ) :
    |gradientGaugeCoefficient g f q V - a| ≤
      metricFieldNorm g (V - a • potentialGradientSection g f) q /
        metricFieldNorm g (potentialGradientSection g f) q := by
  let X := potentialGradientSection g f
  have hs : 0 < Real.sqrt (g.inner q (X q) (X q)) := Real.sqrt_pos.mpr hq
  have heq : gradientGaugeCoefficient g f q V - a =
      g.inner q (V q - a • X q) (X q) / g.inner q (X q) (X q) := by
    simp only [gradientGaugeCoefficient, X, map_sub, sub_apply, map_smul, smul_apply, smul_eq_mul]
    field_simp
  have hc := abs_metric_inner_le_sqrt_metric_quadratic g q (V q - a • X q) (X q)
  rw [heq, abs_div, abs_of_pos hq]
  change |g.inner q (V q - a • X q) (X q)| / g.inner q (X q) (X q) ≤
    Real.sqrt (g.inner q (V q - a • X q) (V q - a • X q)) / Real.sqrt (g.inner q (X q) (X q))
  refine (div_le_div_of_nonneg_right hc hq.le).trans_eq ?_
  rw [div_eq_div_iff hq.ne' hs.ne']
  calc
    _ = Real.sqrt (g.inner q (V q - a • X q) (V q - a • X q)) *
        Real.sqrt (g.inner q (X q) (X q)) ^ 2 := by ring
    _ = _ := by rw [Real.sq_sqrt hq.le]

omit [T2Space M] in
/-- A pointwise estimate for the normalized field in terms of any competing
axial representative. All norms use the original metric. -/
theorem gradientGaugeNormalize_comparison (q : M)
    (hq : 0 < g.inner q (potentialGradientSection g f q) (potentialGradientSection g f q))
    (V : SmoothVectorField M) (a : ℝ) (x : M) :
    metricFieldNorm g (gradientGaugeNormalize g f q V) x ≤
      metricFieldNorm g (V - a • potentialGradientSection g f) x +
        metricFieldNorm g (potentialGradientSection g f) x /
          metricFieldNorm g (potentialGradientSection g f) q *
            metricFieldNorm g (V - a • potentialGradientSection g f) q := by
  let X := potentialGradientSection g f
  have heq : gradientGaugeNormalize g f q V x =
      (V - a • X) x + (a - gradientGaugeCoefficient g f q V) • X x := by
    change V x - gradientGaugeCoefficient g f q V • X x =
      (V x - a • X x) + (a - gradientGaugeCoefficient g f q V) • X x
    module
  have ht := sqrt_inner_add_le g x ((V - a • X) x)
    ((a - gradientGaugeCoefficient g f q V) • X x)
  rw [sqrt_inner_smul, abs_sub_comm a] at ht
  have hm := mul_le_mul_of_nonneg_right
    (gradientGaugeCoefficient_comparison g f q hq V a)
    (Real.sqrt_nonneg (g.inner x (X x) (X x)))
  change Real.sqrt (g.inner x (gradientGaugeNormalize g f q V x)
    (gradientGaugeNormalize g f q V x)) ≤ _
  rw [heq]
  apply ht.trans
  change metricFieldNorm g (V - a • X) x +
    |gradientGaugeCoefficient g f q V - a| * metricFieldNorm g X x ≤ _
  have he : metricFieldNorm g (V - a • X) q / metricFieldNorm g X q * metricFieldNorm g X x =
      metricFieldNorm g X x / metricFieldNorm g X q * metricFieldNorm g (V - a • X) q := by ring
  change |gradientGaugeCoefficient g f q V - a| * metricFieldNorm g X x ≤
    metricFieldNorm g (V - a • X) q / metricFieldNorm g X q * metricFieldNorm g X x at hm
  rw [he] at hm
  exact add_le_add le_rfl hm

end BryantVerification.Killing
