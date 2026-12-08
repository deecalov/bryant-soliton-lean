import BryantSymmetry.LevelScalarEquation
import DifferentialGeometry.Geometry.Operator.Pullback
import DifferentialGeometry.Geometry.Operator.Laplacian.Pullback
import DifferentialGeometry.Geometry.Metric.RicciSoliton.TensorForm

/-! The extrinsic form of Lemma 2.9 of Brendle's paper in the charts of the soliton.

The Laplacian and the Hessian of the scalar curvature are the same in the Euclidean charts
and in the charts of the soliton, so the statement of `steady_three_level_scalar_equation`
holds with the objects of the metric `g` itself. Here `X = ∇F` is the gradient of the paper
potential, `s = |X|²`, `p = ⟨∇R, X⟩`, and the statement is
`|s² (ΔR + p + R²) - s D²R(X, X) - (s R - Ric(X, X)) p| ≤ K R² √R`. -/

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold ContDiff Topology BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 1600000

namespace BryantVerification.Roundness
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle DifferentialGeometry.CheegerGromovCompactness
open DifferentialGeometry.PDE.RicciFlow DifferentialGeometry.PDE.RicciFlow.Perelman.KappaSolutions
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry BryantVerification.Killing
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

/-- The change of sign between the gradient of the potential of the Euclidean charts and
the gradient of the paper potential. -/
theorem level_soliton_real {s L p R Hs ρ B : ℝ}
    (h : |s ^ 2 * (L - -p + R ^ 2) - s * Hs + (s * R - ρ) * -p| ≤ B) :
    |s ^ 2 * (L + p + R ^ 2) - s * Hs - (s * R - ρ) * p| ≤ B := by
  have e : s ^ 2 * (L + p + R ^ 2) - s * Hs - (s * R - ρ) * p =
      s ^ 2 * (L - -p + R ^ 2) - s * Hs + (s * R - ρ) * -p := by ring
  rw [e]
  exact h

variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M] [SigmaCompactSpace M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯} {kappa : ℝ}
attribute [local instance] r17ThreeCharted r17Three_isManifold r17ThreeTangentT2

private local instance : NeZero (Module.finrank ℝ (EuclideanSpace ℝ (Fin 3))) := ⟨by simp⟩
private local instance : IsManifold (model 3) 1 M := IsManifold.of_le (n := ∞) (by decide)
private local instance : IsManifold (𝓡 3) 1 M := IsManifold.of_le (n := ∞) (by decide)
private local instance : IsManifold (𝓡 3) 2 M := IsManifold.of_le (n := ∞) (by decide)

omit [SigmaCompactSpace M] in
/-- The Laplacian of the scalar curvature in the two chart structures. -/
theorem r17_scalar_laplacian (x : M) :
    scalarLapField (r17ThreeMetric g) x Fin.elim0 =
      laplacian (LeviCivita g) g (fun y : M => metricScalarAt g y) x := by
  rw [scalarLapField_apply,
    ← laplacian_levi_eq (r17ThreeMetric g) (metricScalar_smooth (r17ThreeMetric g)) x]
  have hfun : (fun b : M => metricScalarAt (r17ThreeMetric g) b) =
      (fun y : M => metricScalarAt g y) ∘ (r17ThreeEquiv M : M → M) := by
    funext b
    exact r17ThreeMetric_scalar b
  rw [hfun]
  exact laplacian_pullbackCross g (r17ThreeEquiv M)
    ((metricScalar_smooth g).contMDiffAt.of_le
      (ENat.natCast_le_of_coe_top_le_withTop le_rfl 2))

omit [SigmaCompactSpace M] in
/-- The Hessian of the scalar curvature on the gradient of the potential in the two chart
structures. -/
theorem r17_scalar_hessian_gradient (x : M) :
    scalarHess (r17ThreeMetric g) x
        (vec2 (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)
          (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)) =
      hessFun g (fun y : M => metricScalarAt g y) x
        (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) := by
  rw [scalarHess_eq_hessianSec]
  refine (hessianSec_metricCov_eq_hessFun (r17ThreeMetric g)
    (metricScalar_smooth (r17ThreeMetric g)) x
    (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)
    (gradFun (r17ThreeMetric g) (r17ThreePotential f) x)).trans ?_
  let R : C^∞⟮model 3, M; ℝ⟯ := ⟨fun y : M => metricScalarAt g y, metricScalar_smooth g⟩
  have hfun : (fun y : M => metricScalarAt (r17ThreeMetric g) y) =
      ⇑(R.comp (r17ThreeEquiv M).toContMDiffMap) := by
    funext b
    exact r17ThreeMetric_scalar b
  rw [hfun, hessFun_pullbackCross g (r17ThreeEquiv M) R x, r17ThreeEquiv_mfderiv,
    r17_gradient_equiv]
  simp only [map_neg, LinearMap.neg_apply, neg_neg]
  rfl

/-- On a steady gradient soliton `⟨∇R, ∇F⟩ = -2 Ric(∇F, ∇F)` for the paper potential `F`. -/
theorem soliton_scalar_gradient_potential (h : SteadyNoncollapsed3 g f kappa) (x : M) :
    g.inner x (gradFun g (fun y : M => metricScalarAt g y) x) (gradFun g (paperPotential f) x) =
      -(2 * ricciTensor g x (gradFun g (paperPotential f) x)
        (gradFun g (paperPotential f) x)) := by
  have hd := gradientRicciSoliton_differential_scalar h.steady x
    (gradFun g (paperPotential f) x)
  rw [differential1FormFun_apply_eq_mvfderiv] at hd
  have hf : gradFun g f x = -gradFun g (paperPotential f) x := by
    rw [paperPotential_gradient, neg_neg]
  rw [hf] at hd
  simp only [map_neg, neg_apply] at hd
  rw [inner_gradFun]
  refine Eq.trans ?_ (hd.trans (by ring))
  rfl

/-- Lemma 2.9 of the paper in extrinsic form, multiplied by `|∇F|⁴`, in the charts of the
soliton. -/
theorem steady_level_scalar_equation_soliton (h : SteadyNoncollapsed3 g f kappa) :
    ∃ K : ℝ, 0 < K ∧ ∀ x : M,
      |g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) ^ 2 *
            (laplacian (LeviCivita g) g (fun y : M => metricScalarAt g y) x +
              g.inner x (gradFun g (fun y : M => metricScalarAt g y) x)
                (gradFun g (paperPotential f) x) +
              metricScalarAt g x ^ 2) -
          g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) *
            hessFun g (fun y : M => metricScalarAt g y) x
              (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) -
          (g.inner x (gradFun g (paperPotential f) x) (gradFun g (paperPotential f) x) *
                metricScalarAt g x -
              ricciTensor g x (gradFun g (paperPotential f) x)
                (gradFun g (paperPotential f) x)) *
            g.inner x (gradFun g (fun y : M => metricScalarAt g y) x)
              (gradFun g (paperPotential f) x)| ≤
        K * (metricScalarAt g x ^ 2 * Real.sqrt (metricScalarAt g x)) := by
  obtain ⟨K, hK, hE⟩ := steady_three_level_scalar_equation h
  refine ⟨K, hK, fun x => ?_⟩
  have hx := hE x
  have hq : scalarGradField (r17ThreeMetric g) (r17ThreePotential f) x Fin.elim0 =
      -(g.inner x (gradFun g (fun y : M => metricScalarAt g y) x)
        (gradFun g (paperPotential f) x)) := by
    rw [scalarGradField_apply, soliton_scalar_gradient_potential h x, neg_neg,
      ← r17_ricci_gradient (g := g) (f := f) x]
    exact gradientRicciSoliton_differential_scalar (steady_three_soliton h) x _
  rw [r17_scalar_hessian_gradient x, r17_gradient_normSq (g := g) (f := f) x,
    r17_ricci_gradient (g := g) (f := f) x, r17_scalar_laplacian x, hq] at hx
  exact level_soliton_real hx

end BryantVerification.Roundness
