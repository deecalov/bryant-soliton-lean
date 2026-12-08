import BryantSymmetry.CylindricalAsymptotics

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold Topology ContDiff
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 600000
namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Connection
open DifferentialGeometry.PDE.DeTurck DifferentialGeometry.PDE.RicciFlow.Pullback
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]

abbrev SmoothVectorField (M : Type*) [TopologicalSpace M] [ChartedSpace (Model 3) M]
    [IsManifold (model 3) ∞ M] :=
  Cₛ^∞⟮model 3; Model 3, (TangentSpace (model 3) : M → Type _)⟯

/-- The genuine metric Lie derivative, as a linear map on smooth fields. -/
def killingDeformation (g : SmoothRiemannianMetric (model 3) M) :
    SmoothVectorField M →ₗ[ℝ] pointwiseBilin (M := M) (model 3) where
  toFun := lieDerivMetric g
  map_add' U V := by
    funext x
    ext v w
    exact lieDerivMetric_add_vectorField g U V x v w
  map_smul' a U := by
    funext x
    ext v w
    exact lieDerivMetric_smul_vectorField g a U x v w

/-- This is the kernel of the actual Lie derivative, not a formal replacement. -/
def killingFields (g : SmoothRiemannianMetric (model 3) M) : Submodule ℝ (SmoothVectorField M) :=
  (killingDeformation g).ker

def potentialGradientSection (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) : SmoothVectorField M :=
  ⟨fun x => gradFun g (paperPotential f) x,
    gradFun_contMDiff_total_section g (paperPotential f).contMDiff⟩

def correctedRotation (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (U V : SmoothVectorField M) (a : ℝ) : SmoothVectorField M :=
  U - V - (a / 2) • potentialGradientSection g f

theorem correctedRotation_defect (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (hs : gradientRicciSoliton g f 0)
    (U V : SmoothVectorField M) (a : ℝ) (x : M) (v w : TangentSpace (model 3) x) :
    lieDerivMetric g (correctedRotation g f U V a) x v w =
      lieDerivMetric g U x v w - lieDerivMetric g V x v w - a * ricciTensor g x v w := by
  change killingDeformation g (U - V - (a / 2) • potentialGradientSection g f) x v w = _
  rw [map_sub, map_sub, map_smul]
  change lieDerivMetric g U x v w - lieDerivMetric g V x v w -
    (a / 2) * lieDerivMetric g (potentialGradientSection g f) x v w = _
  rw [show lieDerivMetric g (potentialGradientSection g f) x v w = 2 * ricciTensor g x v w from
    paperPotential_lie_metric g f hs x v w]
  ring

/-- The final algebraic correction; the analytic construction of V and a is a separate obligation. -/
theorem correctedRotation_isKilling (g : SmoothRiemannianMetric (model 3) M)
    (f : C^∞⟮model 3, M; ℝ⟯) (hs : gradientRicciSoliton g f 0)
    (U V : SmoothVectorField M) (a : ℝ)
    (hdefect : ∀ x : M, ∀ v w : TangentSpace (model 3) x,
      lieDerivMetric g U x v w - lieDerivMetric g V x v w = a * ricciTensor g x v w) :
    correctedRotation g f U V a ∈ killingFields g := by
  change killingDeformation g (correctedRotation g f U V a) = 0
  funext x
  ext v w
  change lieDerivMetric g (correctedRotation g f U V a) x v w = 0
  rw [correctedRotation_defect g f hs, hdefect]
  exact sub_self _

end BryantVerification.Killing
