import BryantSymmetry.VectorDriftOperator
import DifferentialGeometry.Geometry.Curvature.Bochner.WeitzenbockIdentity
import DifferentialGeometry.Geometry.Curvature.CurvatureOperator.Identities.ContractedBianchi

noncomputable section
open Bundle Manifold Set Filter
open scoped Manifold Topology ContDiff BigOperators
set_option backward.isDefEq.respectTransparency false
set_option maxHeartbeats 600000
namespace BryantVerification.Killing
open DifferentialGeometry DifferentialGeometry.Geometry DifferentialGeometry.Geometry.Operator
open DifferentialGeometry.Geometry.Curvature DifferentialGeometry.Geometry.Connection
open BryantVerification.UpstreamAdapter BryantVerification.Symmetry
attribute [-instance] DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedAddCommGroup
  DifferentialGeometry.Tensor0SBundle.tangentSpaceNormedSpace
variable {M : Type*} [TopologicalSpace M] [ChartedSpace (Model 3) M]
  [IsManifold (model 3) ∞ M] [T2Space M]
  {g : SmoothRiemannianMetric (model 3) M} {f : C^∞⟮model 3, M; ℝ⟯}

theorem paperPotential_laplacian (hs : gradientRicciSoliton g f 0) :
    (ΔG g (paperPotential f) : M → ℝ) = metricScalarAt g := by
  funext x
  change ΔG g ⟨fun y => -(f y), f.contMDiff.neg⟩ x = _
  rw [Δ_g_neg g f.contMDiff]
  have hfMap : (⟨(f : M → ℝ), f.contMDiff⟩ : C^∞⟮model 3, M; ℝ⟯) = f := by ext y; rfl
  rw [hfMap]
  have ht := gradientRicciSoliton_trace hs x
  simp only [mul_zero, zero_div] at ht
  linarith

theorem vectorDrift_potentialGradient (hs : gradientRicciSoliton g f 0) (x : M) :
    vectorDrift g f (potentialGradientSection g f) x = 0 := by
  let _ : NeZero (Module.finrank ℝ (Model 3)) := ⟨by simp [Model]⟩
  let X := potentialGradientSection g f
  have hrough : rawBundleConnLap g (LeviCivita g) X x =
      connLaplacianVector g (fun y => gradFun g (paperPotential f) y) x := rfl
  apply metricFlatLinear_injective g x
  ext w
  rw [metricFlatLinear_apply, map_zero]
  change g.inner x (vectorDrift g f X x) w = 0
  unfold vectorDrift
  change g.inner x (rawBundleConnLap g (LeviCivita g) X x +
    (LeviCivita g) X x (X x)) w = 0
  rw [map_add, add_apply, hrough]
  have hi := laplacian_grad_inner_eq_grad_laplacian_plus_ricci g (paperPotential f).contMDiff x
    (heartOfBochnerInner_holds g (paperPotential f).contMDiff x) w
  have hFMap : (⟨(paperPotential f : M → ℝ), (paperPotential f).contMDiff⟩ :
      C^∞⟮model 3, M; ℝ⟯) = paperPotential f := by ext y; rfl
  rw [hFMap] at hi
  rw [paperPotential_laplacian hs, inner_gradFun] at hi
  have hd := gradientRicciSoliton_differential_scalar hs x w
  rw [differential1FormFun_apply_eq_mvfderiv] at hd
  change (show ℝ from mfderiv (model 3) 𝓘(ℝ, ℝ) (metricScalarAt g) x w) =
    2 * ricciTensor g x (gradFun g f x) w at hd
  have hcov : g.inner x ((LeviCivita g) X x (X x)) w = ricciTensor g x (X x) w := by
    change g.inner x ((LeviCivita g) (fun y => gradFun g (paperPotential f) y) x (X x)) w = _
    rw [← hessFun_eq_cov_grad g (paperPotential f).contMDiff, paperPotential_hessian g f hs]
  rw [hcov]
  have hx : X x = -gradFun g f x := paperPotential_gradient x
  rw [paperPotential_gradient (g := g) (f := f) x] at hi
  rw [hx]
  simp only [map_neg, neg_apply] at hi ⊢
  linarith

theorem correctedRotation_homogeneous (hs : gradientRicciSoliton g f 0)
    (U V : SmoothVectorField M) (a : ℝ)
    (hsolve : ∀ x : M, vectorDrift g f V x = vectorDrift g f U x) :
    ∀ x : M, vectorDrift g f (correctedRotation g f U V a) x = 0 := by
  have hUV : vectorDriftLinearMap g f (U - V) = 0 := funext (vector_correction_homogeneous g f U V hsolve)
  have hX : vectorDriftLinearMap g f (potentialGradientSection g f) = 0 :=
    funext (vectorDrift_potentialGradient hs)
  have hc : vectorDriftLinearMap g f (correctedRotation g f U V a) = 0 := by
    change vectorDriftLinearMap g f (U - V - (a / 2) • potentialGradientSection g f) = 0
    rw [map_sub, map_smul, hUV, hX, smul_zero, sub_self]
  exact fun x => congrFun hc x

end BryantVerification.Killing
