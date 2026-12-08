import BryantSymmetry.PotentialDrift

noncomputable section
open Bundle Manifold
open scoped Manifold ContDiff
namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry

set_option maxHeartbeats 1000000
set_option backward.isDefEq.respectTransparency false
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  (g : SmoothRiemannianMetric (model 3) M) (f : C^∞⟮model 3,M;ℝ⟯)

/-- The vector heat operator used by the genuine shrinking-cylinder estimate. -/
def vectorHeat (V : SmoothVectorField M) (x : M) : TangentSpace (model 3) x :=
  rawBundleConnLap g (LeviCivita g) V x+ricciSharp g x (V x)

theorem potentialGradient_cov_eq_ricciSharp (hs : gradientRicciSoliton g f 0)
    (x : M) (v : TangentSpace (model 3) x) :
    LeviCivita g (potentialGradientSection g f) x v=ricciSharp g x v := by
  apply SmoothRiemannianMetric.eq_of_inner_eq g
  intro w
  rw [inner_ricciSharp]
  change g.inner x (LeviCivita g (fun y => gradFun g (paperPotential f) y) x v) w=_
  rw [← hessFun_eq_cov_grad g (paperPotential f).contMDiff,paperPotential_hessian g f hs]

/-- This is the geometric cancellation behind the parabolic equation.
Both the bracket and the heat operator are their actual geometric operators. -/
theorem vectorDrift_eq_heat_add_bracket (hs : gradientRicciSoliton g f 0)
    (V : SmoothVectorField M) (x : M) :
    vectorDrift g f V x=vectorHeat g V x+
      VectorField.mlieBracket (model 3) (potentialGradientSection g f) V x := by
  have hbr := (CovariantDerivative.torsion_eq_zero_iff (cov := LeviCivita g)).mp
    (LeviCivita_torsion_eq_zero g)
    ((potentialGradientSection g f).contMDiff.mdifferentiable (by simp) x)
    (V.contMDiff.mdifferentiable (by simp) x)
  rw [potentialGradient_cov_eq_ricciSharp g f hs] at hbr
  unfold vectorDrift vectorHeat
  change rawBundleConnLap g (LeviCivita g) V x+
      LeviCivita g V x (potentialGradientSection g f x)=_
  rw [← hbr]
  abel

theorem negative_potential_bracket_eq_heat_sub_source
    (hs : gradientRicciSoliton g f 0) (V : SmoothVectorField M)
    (Q : ∀ x : M, TangentSpace (model 3) x)
    (hsolve : ∀ x, vectorDrift g f V x=Q x) (x : M) :
    -VectorField.mlieBracket (model 3) (potentialGradientSection g f) V x=
      vectorHeat g V x-Q x := by
  rw [← hsolve x,vectorDrift_eq_heat_add_bracket g f hs]
  abel

end BryantVerification.Killing
