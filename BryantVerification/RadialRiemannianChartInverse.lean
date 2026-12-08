import BryantVerification.RadialRiemannianChartMetric
import BryantVerification.RadialMatrixInverseRegularity

/-! # Inverse coefficients derived from the Riemannian chart metric -/

namespace BryantVerification.GlobalRadialChart

open Set Bundle Manifold
open scoped Topology Manifold ContDiff Bundle

set_option backward.isDefEq.respectTransparency false

variable {N : ℕ} {M : Type*} [TopologicalSpace M] [ChartedSpace (Fin N → ℝ) M]
  [IsManifold 𝓘(ℝ, Fin N → ℝ) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]
  [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
    (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)]

noncomputable def riemannianChartInverse (p : M) (x : Fin N → ℝ) :
    Matrix (Fin N) (Fin N) ℝ := (riemannianChartMetric p x)⁻¹

theorem riemannianChartInverse_contDiffAt (p : M) {x : Fin N → ℝ}
    (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target) (i j : Fin N) :
    ContDiffAt ℝ ∞ (fun y => riemannianChartInverse p y i j) x := by
  apply matrix_inverse_contDiffAt (riemannianChartMetric_contDiffAt p hx)
  exact ((Matrix.isUnit_iff_isUnit_det _).mp (riemannianChartMetric_posDef p hx).isUnit).ne_zero

omit [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
  (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)] in
theorem riemannianChartInverse_symm (p : M) {x : Fin N → ℝ}
    (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target) (i j : Fin N) :
    riemannianChartInverse p x i j = riemannianChartInverse p x j i := by
  simpa only [riemannianChartInverse, star_trivial] using
    (riemannianChartMetric_posDef p hx).inv.1.apply j i

omit [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
  (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)] in
theorem riemannianChartInverse_identity (p : M) {x : Fin N → ℝ}
    (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target) (i j : Fin N) :
    ∑ k, riemannianChartInverse p x i k * riemannianChartMetric p x j k =
      if i = j then 1 else 0 := by
  have h := Matrix.nonsing_inv_mul (riemannianChartMetric p x)
    ((Matrix.isUnit_iff_isUnit_det _).mp (riemannianChartMetric_posDef p hx).isUnit)
  have hij := congrArg (fun A : Matrix (Fin N) (Fin N) ℝ => A i j) h
  simpa only [Matrix.mul_apply, Matrix.one_apply, riemannianChartInverse,
    riemannianChartMetric_symm p x] using hij

omit [IsContMDiffRiemannianBundle 𝓘(ℝ, Fin N → ℝ) ∞ (Fin N → ℝ)
  (fun p : M => TangentSpace 𝓘(ℝ, Fin N → ℝ) p)] in
theorem riemannianChartMetric_positive (p : M) {x : Fin N → ℝ}
    (hx : x ∈ (extChartAt 𝓘(ℝ, Fin N → ℝ) p).target)
    {v : Fin N → ℝ} (hv : v ≠ 0) :
    0 < tensorEvaluation (riemannianChartMetric p x) v v := by
  have h := (riemannianChartMetric_posDef p hx).dotProduct_mulVec_pos hv
  simpa only [dotProduct, Matrix.mulVec, star_trivial, Finset.mul_sum,
    tensorEvaluation, mul_left_comm, mul_assoc] using h

end BryantVerification.GlobalRadialChart
