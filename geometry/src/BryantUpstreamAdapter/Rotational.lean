import BryantUpstreamAdapter.Ordinary
import BryantUpstreamAdapter.TensorEquation
import BryantVerification.RadialOrdinaryGlobalChart
import BryantVerification.RadialOrdinaryTipBranch

noncomputable section
open Bundle Manifold
open scoped Manifold ContDiff Bundle

namespace BryantVerification.UpstreamAdapter

open DifferentialGeometry
open DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.Geometry.Curvature
open DifferentialGeometry.Tensor0SBundle
open BryantVerification.GlobalRadialChart

set_option backward.isDefEq.respectTransparency false

attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace

variable {N : ℕ} [Nonempty (Fin N)] {M : Type*} [MetricSpace M] [CompleteSpace M]
  [ChartedSpace (Model N) M] [IsManifold (model N) ∞ M]
  [RiemannianBundle (fun p : M => TangentSpace (model N) p)]
  [IsContMDiffRiemannianBundle (model N) ∞ (Model N)
    (fun p : M => TangentSpace (model N) p)]
  [IsRiemannianManifold (model N) M] [PreconnectedSpace M]

/-- The ordinary R11 geometric inputs give the library's intrinsic steady soliton. -/
theorem ordinary_rotational_steady_adapter
    {p : M} (R : RotationalIsometryFamily (N := N) p) {f : M → ℝ}
    (hsol : IsSteadyGradientRicciSoliton (N := N) f)
    (hinv : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
      ∀ q, f (R.rotation Q q) = f q)
    (hN : 3 ≤ N) (z a : Fin N) (haz : a ≠ z)
    (htip : 0 < tensorEvaluation (riemannianRicciTensor (N := N) p)
      (normalFrameEquiv p (Pi.single z 1)) (normalFrameEquiv p (Pi.single z 1))) :
    DifferentialGeometry.Geometry.gradientRicciSoliton
      (smoothMetric (N := N) (M := M)) ⟨f, hsol.smooth⟩ 0 := by
  have hbranch := (R.tip_ricci_branch_iff hsol hinv hN z a haz).mp htip
  exact ordinary_steady_with_global_chart hsol (R.globalNormalChart hsol hinv hN z a haz hbranch)

/-- The same result as an equation of actual Ricci and covariant-Hessian tensor sections. -/
theorem ordinary_rotational_steady_tensor_equation
    {p : M} (R : RotationalIsometryFamily (N := N) p) {f : M → ℝ}
    (hsol : IsSteadyGradientRicciSoliton (N := N) f)
    (hinv : ∀ Q, (∀ i j, ∑ c, Q c i * Q c j = if i = j then 1 else 0) →
      ∀ q, f (R.rotation Q q) = f q)
    (hN : 3 ≤ N) (z a : Fin N) (haz : a ≠ z)
    (htip : 0 < tensorEvaluation (riemannianRicciTensor (N := N) p)
      (normalFrameEquiv p (Pi.single z 1)) (normalFrameEquiv p (Pi.single z 1))) :
    ∀ (x : M) (v w : TangentSpace (model N) x),
      metricRicciAt (I := model N) (smoothMetric (N := N) (M := M)) x
          (vec2 (I := model N) v w) +
        hessianSec (I := model N) (metricCov (I := model N) (smoothMetric (N := N) (M := M)))
          (metricCov_smooth (I := model N) (smoothMetric (N := N) (M := M)))
          f hsol.smooth x (vec2 (I := model N) v w) = 0 :=
  intrinsic_steady_tensor_equation (smoothMetric (N := N) (M := M)) ⟨f, hsol.smooth⟩
    (ordinary_rotational_steady_adapter R hsol hinv hN z a haz htip)

end BryantVerification.UpstreamAdapter
